//! `POST /api/v1/questions/assist` (ADR 0041, owner request of 2027-01-02): a rough note becomes a question that its author reads and
//! corrects before sending it. Step `look` says what the note seems to mean and finds records on it. Step `word` says which of them
//! answer it, and words the question. The search comes between the two: everyday words find the wrong records, and the model puts
//! the note into the words of the records first.
//!
//! Anybody who signs in may call it. The note, the records and what the model says are data that nobody vouches for: of the model's
//! answer only known fields go out, cut to length, and only with records that the search found here. Nothing is stored or logged, not
//! even an error with a part of the text. `question_intake::reserve_assist` counts the calls and the money, in memory.
//!
//! The model thinks for up to `MODEL_TIME`. An import waits until nobody has the content before it (`mcp::corpus::refresh_after_import`),
//! and every search waits for the import. So the request holds nothing meanwhile, neither content nor connection: it ends as one that
//! waits for the corpus does (`Ctx::wait_for`), and starts over when the answer is there.
use crate::{
    app::still_building,
    checker::{
        envelope::{envelope, new_boundary},
        frontmatter::has_forbidden_chars,
        packed_json::Json,
        text::{locale_cmp, neutralize, tokens},
    },
    context::{CallError, Ctx},
    js,
    latch::Latch,
    mcp::corpus::{Corpus, Live, corpus, is_ascii_ident, is_search_stopword, pin_of, record_id_query, target_of},
    question_intake::{AssistSpend, AssistStep, DraftCard, INJECTION_CUE_RE, reserve_assist, standing_of, validate_draft_card},
    questions::{QUESTION_MAX, TITLE_MAX, WHY_MAX, check_question_targets_exist, targets_of},
    util::{Error, Object, Res, invalid},
};
use indexmap::{IndexMap, IndexSet};
use regex::Regex;
use serde_json::{Value, json};
use std::{
    cmp::Ordering,
    sync::{Arc, LazyLock, OnceLock},
    time::{Duration, Instant},
};

/// How long the API waits for the model. The function gives up after 38 s, and then says what it cost.
const MODEL_TIME: Duration = Duration::from_secs(42);
/// How long the whole request may wait (`app::patience`): less than the connection lives without an answer (`server::IDLE`).
pub const PATIENCE: Duration = Duration::from_secs(50);

const NOTE_MAX: usize = 2_000;
const CORRECTION_MAX: usize = 600;
const MEANS_MAX: usize = 400;
const PHRASES_MAX: usize = 5;
const PHRASE_MAX: usize = 80;
/// One sentence, or one thing to check.
const LINE_MAX: usize = 300;
const OPTION_MAX: usize = 100;
const ANSWERS_MAX: usize = 3;
const TARGETS_MAX: usize = 20;
/// What a question can be about: a part of a text or of code, an implementation, a concept, a pinned source, a record.
const TARGET_KINDS: [&str; 7] = ["SPC-", "COD-", "IMP-", "CON-", "PIN-", "FND-", "GRV-"];
/// More of them make the model think longer, until it runs out of tokens without an answer.
const RECORDS_MAX: usize = 8;
/// Records that one ranked list adds, and the weight of its first place: 1/4, then 1/5 and so on. One that two searches find comes first.
const PER_LIST: usize = 8;
const FIRST_PLACE: usize = 4;
const RECORD_TITLE_MAX: usize = 220;
const RECORD_TEXT_MAX: usize = 600;
/// The first records go to the model with more of their text: the answer is often not in the summary.
const DETAILED: usize = 4;
const DETAIL_MAX: usize = 1_200;
const ABOUT_MAX: usize = 4;

/// The request, checked.
struct Asked {
    step: AssistStep,
    note: String,
    correction: Option<String>,
    means: Option<String>,
    search: Vec<String>,
    previous: Option<Value>,
    targets: Vec<String>,
}

/// What lives with the request (`TaskRequest::assist`): however often that starts over, the model is asked and paid for once.
#[derive(Default)]
pub struct Kept {
    /// When the request came here first.
    pub began: OnceLock<Instant>,
    open: OnceLock<Arc<Open>>,
}

/// A request that asked the model, and how it goes on.
struct Open {
    asked: Asked,
    /// Step `word`: what its search found. Step `look` searches with the answer.
    found: Vec<Found>,
    left_today: i64,
    /// The answer, null when there is none, and how many calls the person has left now.
    answer: OnceLock<(Value, i64)>,
}

pub fn assist(ctx: &Ctx, person: i64, body: &Object, kept: &Kept) -> Res<Value> {
    let began = *kept.began.get_or_init(Instant::now);
    if kept.open.get().is_none() {
        let (asked, answered) = ask(ctx, person, body, began)?;
        let _ = kept.open.set(asked);
        ctx.wait_for(answered)?;
    }
    let open = kept.open.get().expect("set above");
    // No answer in time is no answer.
    let none = (Value::Null, open.left_today);
    let (answer, left_today) = open.answer.get().unwrap_or(&none);
    let boundary = new_boundary(ctx);
    let mut out = match open.asked.step {
        AssistStep::Look => look(ctx, &open.asked, answer, &boundary)?,
        AssistStep::Word => word(ctx, open, answer, &boundary)?,
    };
    out["stored"] = false.into();
    out["boundary"] = boundary.into();
    out["left_today"] = (*left_today).into();
    Ok(out)
}

/// Checks the request, puts its money aside and asks the model, on a thread of its own: there is one for each place that
/// `reserve_assist` gives. The latch opens when the answer is there, or will never come.
fn ask(ctx: &Ctx, person: i64, body: &Object, began: Instant) -> Res<(Arc<Open>, Arc<Latch>)> {
    let standing = standing_of(ctx, person)?;
    let asked = read(ctx, body)?;
    // Before anything is counted: while another request builds the corpus this one waits, and then starts over. Step `look` needs it
    // only later, but must not pay for an answer that nobody can use.
    let corpus = corpus(ctx)?;
    // The answer would come after the request has ended: paid for and lost.
    if began.elapsed() > PATIENCE - MODEL_TIME {
        return Err(still_building().into());
    }
    // A call that the model refused does not count for the day, but costs a search.
    let per_min = ctx.policy.rate("contributor_mutations_per_minute", 30.0);
    ctx.app.limiter.lock().take(&format!("assist:{person}"), per_min, per_min / 60_000.0, ctx.now(), "contributor-mutations")?;
    let spend = reserve_assist(ctx, &standing, asked.step)?;
    let (found, payload) = match asked.step {
        AssistStep::Look => (vec![], json!({ "mode": "question-look", "note": asked.note, "correction": asked.correction, "targets": asked.targets })),
        AssistStep::Word => {
            let found = ctx.db.released(|| Ok(find(&corpus, &asked, &asked.search)))?;
            let payload = json!({
                "mode": "question-word", "note": asked.note, "means": asked.means, "correction": asked.correction, "previous": asked.previous, "targets": asked.targets,
                "records": found.iter().map(Found::for_model).collect::<Vec<_>>(), "current_baseline": corpus.baseline_current,
            });
            (found, payload)
        }
    };

    struct Opens(Arc<Latch>);
    impl Drop for Opens {
        fn drop(&mut self) {
            self.0.open();
        }
    }
    let function = ctx.flags.auto_review.as_ref().and_then(|v| v.get("functionName")?.as_str()).filter(|s| !s.is_empty()).map(str::to_owned);
    let answered = Arc::<Latch>::default();
    let open = Arc::new(Open { asked, found, left_today: spend.left_today, answer: OnceLock::new() });
    let (app, kept, opens) = (ctx.app.clone(), open.clone(), Opens(answered.clone()));
    let _ = std::thread::Builder::new().name("question-assist".into()).spawn(move || {
        let _opens = opens;
        let answer = match function {
            Some(function) => app.outbound.call_until("autoReview", "call", &[function.into(), payload], Instant::now() + MODEL_TIME),
            None => Err(CallError::NotPorted("no function")),
        };
        let _ = kept.answer.set(settle(spend, answer));
    });
    Ok((open, answered))
}

/// The answer, or null when there is none, and what the person has left. Its cost is what the function says. Without that all that was put aside
/// counts: an answer that never came may have been paid for.
fn settle(mut spend: AssistSpend, answer: Result<Value, CallError>) -> (Value, i64) {
    let answer = match answer {
        Ok(answer) => {
            match answer.get("cost_micros").and_then(Value::as_f64).map(|micros| micros.ceil() as i64) {
                Some(0) if answer.get("engine").is_some_and(|e| e == "plain") => spend.undo(),
                Some(micros) => spend.settle(micros),
                None => {}
            }
            answer
        }
        Err(e) => {
            if never_ran(&e) {
                spend.undo();
            }
            Value::Null
        }
    };
    (answer, spend.left_today)
}

/// Whether the function cannot have run: there is none, or Lambda had no place for it.
fn never_ran(e: &CallError) -> bool {
    match e {
        CallError::NotPorted(_) => true,
        CallError::Other(e) => e.get("name").is_some_and(|n| n == "TooManyRequestsException") || e.pointer("/$metadata/httpStatusCode").is_some_and(|s| *s == 429),
        CallError::Api(_) | CallError::Pending => false,
    }
}

fn look(ctx: &Ctx, asked: &Asked, answer: &Value, boundary: &str) -> Res<Value> {
    let on_topic = answer.get("on_topic").and_then(Value::as_str).filter(|t| matches!(*t, "yes" | "no" | "unclear"));
    let means = line(answer.get("means"), MEANS_MAX);
    // Without a meaning there is nothing to confirm, unless the note is about something else.
    let understood = on_topic.filter(|t| means.is_some() || *t == "no");
    let (means, topic_reason, search) = match understood {
        Some(_) => (means, line(answer.get("topic_reason"), LINE_MAX), lines(answer.get("search"), PHRASES_MAX, PHRASE_MAX)),
        None => (None, None, vec![]),
    };
    let found = match corpus(ctx) {
        Ok(corpus) => ctx.db.released(|| Ok(find(&corpus, asked, &search)))?,
        // An import makes it anew, and the time is over. The meaning is paid for and goes out alone: step `word` searches again.
        Err(Error::Api(_)) if ctx.waited_out => vec![],
        Err(e) => return Err(e),
    };
    let records: Vec<Value> = found.iter().map(|e| {
        json!({ "id": e.id, "kind": e.kind, "state": e.state, "title": envelope(ctx, &e.title, &e.id, None, Some(boundary)), "href": e.href() })
    }).collect();
    Ok(json!({
        "step": "look", "engine": engine(understood.is_some()), "means": means, "on_topic": understood.unwrap_or("unclear"), "topic_reason": topic_reason,
        "search": search, "records": records,
    }))
}

fn word(ctx: &Ctx, Open { asked, found, .. }: &Open, answer: &Value, boundary: &str) -> Res<Value> {
    let mut answers: IndexMap<&str, (bool, Value)> = IndexMap::new();
    for a in list(answer.get("answers")) {
        let record = a.get("id").and_then(Value::as_str).and_then(|id| found.iter().find(|e| e.id == id));
        if let (Some(e), Some(says)) = (record, line(a.get("says"), LINE_MAX)) {
            let covers = if a.get("covers").and_then(Value::as_str) == Some("all") { "all" } else { "part" };
            answers.entry(&e.id).or_insert_with(|| (e.is_digest(), json!({
                "id": e.id, "href": e.href(), "state": e.state, "title": envelope(ctx, &e.title, &e.id, None, Some(boundary)), "covers": covers, "says": says,
            })));
        }
    }
    answers.sort_by(|_, a, _, b| a.0.cmp(&b.0));
    let answers: Vec<Value> = answers.into_values().take(ANSWERS_MAX).map(|a| a.1).collect();

    // `validate_draft_card` judges these, so they go to it with whatever it refuses.
    let s = answer.get("suggestion").unwrap_or(&Value::Null);
    let card = said(s.get("title"), TITLE_MAX).zip(said(s.get("question"), QUESTION_MAX)).map(|(title, question)| {
        // What the person named stays. The model may add what the search found, and what that is about.
        let mut targets = asked.targets.clone();
        for t in list(s.get("targets")).iter().filter_map(Value::as_str) {
            let known = TARGET_KINDS.iter().any(|k| t.starts_with(k)) && found.iter().any(|e| e.id == t || e.about.iter().any(|a| a == t));
            let t = t.to_owned();
            if known && targets.len() < TARGETS_MAX && !targets.contains(&t) && check_question_targets_exist(ctx, std::slice::from_ref(&t), None).is_ok() {
                targets.push(t);
            }
        }
        DraftCard { title, question, why: said(s.get("why"), WHY_MAX), targets }
    });
    let problem = card.as_ref().map(|card| validate_draft_card(ctx, card)).filter(|(valid, ..)| !valid)
        .map(|(_, reason, near_duplicate)| json!({ "reason": reason, "near_duplicate": near_duplicate }));
    let ask_back = line(answer.pointer("/ask_back/question"), LINE_MAX).zip(Some(lines(answer.pointer("/ask_back/options"), 3, OPTION_MAX)))
        .filter(|(_, options)| options.len() >= 2).map(|(question, options)| json!({ "question": question, "options": options }));
    Ok(json!({
        "step": "word", "engine": engine(card.is_some() || !answers.is_empty() || ask_back.is_some()), "answers": answers,
        "suggestion": card, "added": lines(answer.get("added"), 3, LINE_MAX), "ask_back": ask_back, "problem": problem,
    }))
}

fn engine(model: bool) -> &'static str {
    if model { "model" } else { "plain" }
}

// ---- the search -------------------------------------------------------------------------------------------------------

/// A record that the search found, apart from the corpus.
struct Found {
    id: String,
    kind: &'static str,
    state: Option<String>,
    baseline: Option<String>,
    title: String,
    text: String,
    detail: Option<String>,
    /// What it examined: targets and pins that a question can be about too.
    about: Vec<String>,
}

impl Found {
    fn of(corpus: &Corpus, e: &Live, detailed: bool) -> Found {
        // Anybody can write a record, and a person sees less in it than a model.
        let cut = |text: &str, max: usize| js::slice(&neutralize(&visible(&js::slice(js::trim(text), 0, 4 * max))), 0, max).into_owned();
        let first = |fields: [&'static str; 2], max: usize| fields.into_iter().map(|f| cut(e.text(f), max)).find(|t| !t.is_empty());
        // Many records name what they are about in a link only. The pins say which software or document it is, so two targets go first
        // and leave them room.
        let links = e.links().filter(|l| l.get("type").and_then(Json::as_str) == Some("about")).map(target_of);
        let known = |id: &&str| corpus.get(id).is_some_and(|e| e.kind == "pin" || counts(corpus, &e));
        let targets: IndexSet<&str> = e.targets.iter().map(|t| t.as_str()).chain(links).filter(known).collect();
        let about: IndexSet<&str> = targets.iter().copied().take(2).chain(e.pins().map(pin_of).filter(known)).chain(targets.iter().copied().skip(2)).collect();
        Found {
            id: e.id.to_string(), kind: e.kind, state: e.state.map(str::to_owned), baseline: e.baseline.map(|b| b.to_string()), title: visible(e.title()),
            text: first(["summary", "claim"], RECORD_TEXT_MAX).unwrap_or_default(),
            detail: if detailed { first([if e.kind == "graveyard" { "where_it_broke" } else { "body" }, "body"], DETAIL_MAX) } else { None },
            about: about.into_iter().take(ABOUT_MAX).map(str::to_owned).collect(),
        }
    }
    fn for_model(&self) -> Value {
        let mut out = json!({
            "id": self.id, "kind": self.kind, "state": self.state, "baseline": self.baseline, "title": js::slice(&neutralize(&self.title), 0, RECORD_TITLE_MAX),
            "text": self.text, "about": self.about,
        });
        if let Some(detail) = &self.detail {
            out["detail"] = detail.as_str().into();
        }
        out
    }
    fn is_digest(&self) -> bool {
        self.id.starts_with("DIG-")
    }
    fn href(&self) -> String {
        let page = match self.kind { "finding" => "findings", _ if self.id.starts_with("QST-") => "questions", _ => "node" };
        format!("/{page}/{}/", self.id)
    }
}

/// Records on the note: a ranked list for each phrase, one for the words of the note and one of the records that are named, merged by
/// reciprocal rank. Digests come last: a record of its own says more about one question.
fn find(corpus: &Corpus, asked: &Asked, phrases: &[String]) -> Vec<Found> {
    let mut lists: Vec<Vec<Live>> = phrases.iter().map(|p| best(corpus, &words_of(p))).collect();
    // The search reads sixteen words.
    let words: Vec<String> = words_of(&asked.note).into_iter().filter(|w| !is_search_stopword(w)).collect();
    lists.push(best(corpus, &words));
    let parts = phrases.iter().chain([&asked.note]).flat_map(|t| t.split(|c: char| !c.is_ascii_alphanumeric() && !matches!(c, '-' | '.')));
    let named = asked.targets.iter().map(String::as_str).chain(parts.filter_map(|w| record_id_query(w.trim_end_matches('.'))));
    lists.push(named.filter_map(|id| corpus.get_case_insensitive(id)).filter(|e| counts(corpus, e)).take(PER_LIST).collect());

    let mut merged: IndexMap<&str, (f64, Live)> = IndexMap::new();
    for list in lists {
        for (rank, e) in list.into_iter().enumerate() {
            merged.entry(e.entry.id.as_str()).or_insert((0.0, e)).0 += 1.0 / (rank + FIRST_PLACE) as f64;
        }
    }
    let mut merged: Vec<(f64, Live)> = merged.into_values().collect();
    merged.sort_by(|a, b| b.0.total_cmp(&a.0));
    merged.truncate(RECORDS_MAX);
    merged.sort_by_key(|(_, e)| e.id.starts_with("DIG-"));
    merged.iter().enumerate().map(|(n, (_, e))| Found::of(corpus, e, n < DETAILED)).collect()
}

/// The words to search for. A compound one (`sf_root`) counts as a whole too: the word index holds it. As the `raw` text of `Corpus::scores`
/// it would be looked for in every record, which takes all cores for a second.
fn words_of(text: &str) -> Vec<String> {
    let whole = text.split_whitespace().map(|w| w.trim_matches(|c: char| !c.is_ascii_alphanumeric()).to_ascii_lowercase()).filter(|w| is_ascii_ident(w));
    whole.chain(tokens(text)).collect()
}

fn best<'a>(corpus: &'a Corpus, words: &[String]) -> Vec<Live<'a>> {
    let mut hits = corpus.index_scores(words);
    hits.retain(|(_, e)| counts(corpus, e));
    let order = |a: &(u32, Live), b: &(u32, Live)| -> Ordering { b.0.cmp(&a.0).then_with(|| locale_cmp(&a.1.id, &b.1.id)) };
    // A common word hits most of the corpus.
    if hits.len() > PER_LIST {
        hits.select_nth_unstable_by(PER_LIST, order);
        hits.truncate(PER_LIST);
    }
    hits.sort_by(order);
    hits.into_iter().map(|(_, e)| e).collect()
}

/// Whether a record may answer somebody: one that was withdrawn, refuted or replaced would mislead them.
fn counts(corpus: &Corpus, e: &Live) -> bool {
    matches!(e.kind, "finding" | "graveyard" | "node")
        && !e.is_derived()
        && !corpus.is_withdrawn(e)
        && !matches!(e.state, Some("withdrawn" | "refuted" | "duplicate" | "deprecated" | "rejected" | "redacted" | "superseded-by-finding"))
}

// ---- text that comes in ------------------------------------------------------------------------------------------------

fn read(ctx: &Ctx, body: &Object) -> Res<Asked> {
    let (step, fields): (_, &[&str]) = match body.get("step").and_then(Value::as_str) {
        Some("look") => (AssistStep::Look, &["step", "note", "correction", "targets"]),
        Some("word") => (AssistStep::Word, &["step", "note", "correction", "targets", "means", "search", "previous"]),
        _ => return invalid("step: \"look\" or \"word\""),
    };
    if body.keys().any(|k| !fields.contains(&k.as_str())) {
        return invalid(format!("unknown field: this step takes {}", fields.join(", ")));
    }
    let Some(note) = text(body.get("note"), "note", NOTE_MAX)? else { return invalid("note: required") };
    let search = match body.get("search") {
        None | Some(Value::Null) => vec![],
        Some(Value::Array(phrases)) if phrases.len() <= PHRASES_MAX => {
            phrases.iter().map(|p| text(Some(p), "search", PHRASE_MAX)).collect::<Res<Vec<_>>>()?.into_iter().flatten().collect()
        }
        _ => return invalid(format!("search: up to {PHRASES_MAX} short phrases")),
    };
    let previous = match body.get("previous") {
        None | Some(Value::Null) => None,
        Some(Value::Object(p)) if p.keys().all(|k| matches!(k.as_str(), "title" | "question")) => {
            Some(json!({ "title": text(p.get("title"), "previous.title", TITLE_MAX)?, "question": text(p.get("question"), "previous.question", QUESTION_MAX)? }))
        }
        _ => return invalid("previous: title and question"),
    };
    let targets = targets_of(body.get("targets"))?;
    check_question_targets_exist(ctx, &targets, None)?;
    Ok(Asked {
        step, note, correction: text(body.get("correction"), "correction", CORRECTION_MAX)?, means: text(body.get("means"), "means", MEANS_MAX)?, search, previous, targets,
    })
}

/// A text of the request without what nobody can see in it. None when it is missing or empty.
fn text(v: Option<&Value>, field: &str, max: usize) -> Res<Option<String>> {
    match v {
        None | Some(Value::Null) => Ok(None),
        Some(Value::String(s)) if js::len(js::trim(s)) <= max => Ok(Some(visible(js::trim(s))).filter(|t| !js::trim(t).is_empty())),
        _ => invalid(format!("{field}: text of at most {max} characters")),
    }
}

/// Without control, invisible and bidirectional characters, and without the tag characters and variation selectors that hide text from a
/// person but not from a model.
fn visible(s: &str) -> String {
    let hidden = |c: char| matches!(c, '\u{80}'..='\u{9f}' | '\u{ad}' | '\u{fe00}'..='\u{fe0f}' | '\u{e0000}'..='\u{e0fff}');
    s.chars().filter(|c| !hidden(*c) && !has_forbidden_chars(c.encode_utf8(&mut [0; 4]))).collect()
}

// ---- text of the model -------------------------------------------------------------------------------------------------

fn list(v: Option<&Value>) -> &[Value] {
    v.and_then(Value::as_array).map_or(&[], |l| &l[..l.len().min(20)])
}

/// One line of at most `max` characters, without web addresses. None when nothing is left.
fn said(v: Option<&Value>, max: usize) -> Option<String> {
    // Cut twice: a reply can have any length.
    let text = visible(&js::slice(v?.as_str()?, 0, 4 * max));
    let text = text.split_whitespace().filter(|w| !is_address(w)).collect::<Vec<_>>().join(" ");
    Some(js::trim(&js::slice(&text, 0, max)).to_owned()).filter(|t| !t.is_empty())
}

/// Whether a word holds a web or mail address, also without its scheme. File names stay (`src/wallet.cpp`, `bip-shrincs.md`).
fn is_address(word: &str) -> bool {
    static ADDRESS: LazyLock<Regex> = LazyLock::new(|| Regex::new(concat!(
        r"(?i)://|www\.|\b(?:h(?:tt|xx)ps?|ftp|mailto|javascript):\S|\bdata:\w+/|\w@\w",
        r"|\w\.(?:com|org|net|edu|gov|info|biz|io|co|dev|app|xyz|ai|gg|ly|site|online|click|review|example|eu|uk|de|fr|nl|ch|ru|cn)(?:$|[^\w.]|\.(?:$|\W))",
    )).unwrap());
    // A host before a path. In a path of a repository the first part has no dot, unless it is a file.
    static HOST: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"(?:^|[^\w./-])(?:[\w-]+\.)+(\p{L}{2,})(?::\d+)?/").unwrap());
    // Browsers take these for a dot and a slash.
    let word = word.replace(['\u{3002}', '\u{ff0e}', '\u{ff61}'], ".").replace(['\u{2044}', '\u{2215}', '\u{ff0f}'], "/");
    ADDRESS.is_match(&word) || HOST.captures_iter(&word).any(|c| !matches!(&c[1], "cpp" | "hpp" | "json" | "yaml" | "toml" | "txt" | "js" | "ts" | "mediawiki"))
}

/// `said` for a text that nothing else checks: none that carries marks of a prompt or an order to a model.
fn line(v: Option<&Value>, max: usize) -> Option<String> {
    said(v, max).filter(|t| !INJECTION_CUE_RE.is_match(t))
}
fn lines(v: Option<&Value>, count: usize, max: usize) -> Vec<String> {
    let mut out: Vec<String> = vec![];
    for t in list(v).iter().filter_map(|t| line(Some(t), max)) {
        if out.len() < count && !out.contains(&t) {
            out.push(t);
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn addresses_go_and_file_names_stay() {
        for word in [
            "https://a.example/x", "www.a.example", "(WWW.a.example)", "https:\u{2044}\u{2044}a.example", "http:/a.example", "hxxps:a.example", "mailto:x", "data:text/html,x", "javascript:alert(1)",
            "evil.example/claim", "(evil.example/claim),", "shrincs-review.zip/login", "a.example:8080/x", "a\u{3002}example/x", "b\u{fc}cher.de/x", "evil.example", "bitcoin.org.", "GitHub.com,", "see:evil.com?x=1",
            "help@a.example", "<x.y@z>",
        ] {
            assert!(is_address(word), "{word}");
        }
        for word in [
            "wallet.cpp", "src/wallet/wallet.cpp", "wallet.cpp/wallet.h", "bip-shrincs.md", "docs/bip-shrincs.md#L20", "impl/shrincs.py", "bitcoin.conf", "main.rs", "state.json.", "and/or", "e.g.", "i.e./e.g.",
            "0.5/2", "v1.2/v1.3", "R4", "sf_root", "SIGHASH_ALL|ANYONECANPAY", "WalletModel::send", "hash(x,", "ctx.combine", "32-byte", "data:", "@", "key@", "FND-000001.",
        ] {
            assert!(!is_address(word), "{word}");
        }
    }

    #[test]
    fn compound_words_are_looked_for_whole() {
        assert_eq!(words_of("sf_root"), ["sf_root", "root"]);
        assert_eq!(words_of("Does `OP_CHECKSIGADD` bind (EUF-CMA)?"), ["op_checksigadd", "euf-cma", "does", "checksigadd", "bind", "euf", "cma"]);
        assert_eq!(words_of("P-521"), ["p-521", "521"]);
        assert_eq!(words_of("src/wallet.cpp \u{e9}-x"), ["src", "wallet", "cpp"]);
    }
}
