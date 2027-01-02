//! The stored questions and focus entries that a new question repeats, found through an index of their words. Before, each new
//! question read every stored one and compared itself with all of them, once for each item of a batch.
//!
//! `implementer_entries` only grows: the ID, kind, text and time of a row never change. The index holds the rows in the order of
//! their `rowid` and takes in new ones when it is next asked. What can change (`round_task`, a rejection) is read from the tables
//! for the few rows that match.
use crate::{
    checker::follow_ups::{FollowUpPolicy, PreparedSimilarity},
    context::Ctx,
    js,
    questions::split,
    util::Res,
};
use parking_lot::Mutex;
use rayon::prelude::*;
use rustc_hash::{FxHashMap, FxHashSet};

/// More new rows than this are prepared with the writer given back.
const INLINE: usize = 64;

/// By `rowid`: the index on `kind` would have every row read and sorted.
const ROWS: &str = "FROM implementer_entries NOT INDEXED WHERE kind IN ('question', 'focus')";

#[derive(Default)]
struct Kept(Mutex<Index>);

#[derive(Default)]
struct Index {
    /// The `rowid` of each entry, ascending.
    rowids: Vec<i64>,
    /// A hash of the ID and text of each entry: tells whether the rows up to one are still those that were read.
    marks: Vec<u64>,
    /// The number of each word.
    words: FxHashMap<Box<str>, u32>,
    /// By word: the texts with it, ascending.
    by_word: Vec<Vec<u32>>,
    /// Normalised text -> the texts equal to it.
    by_norm: FxHashMap<Box<str>, Vec<u32>>,
    /// The words of each text, ascending. Text `2 * i` is the title of entry `i`, `2 * i + 1` its question.
    texts: Vec<Box<[u32]>>,
    /// Texts with letters or digits but no word.
    wordless: Vec<u32>,
}

fn mark(id: &str, body: &str) -> u64 {
    let mut h = std::hash::DefaultHasher::new();
    std::hash::Hash::hash(&(id, body), &mut h);
    std::hash::Hasher::finish(&h)
}

struct Row {
    rowid: i64,
    mark: u64,
    texts: [PreparedSimilarity; 2],
}

fn prepare(rows: &[(i64, String, String)]) -> Vec<Row> {
    let one = |(rowid, id, body): &(i64, String, String)| {
        let (t, q) = split(body);
        Row { rowid: *rowid, mark: mark(id, body), texts: [PreparedSimilarity::new(t), PreparedSimilarity::new(q)] }
    };
    if rows.len() > INLINE { rows.par_iter().map(one).collect() } else { rows.iter().map(one).collect() }
}

fn shared_words(a: &[u32], b: &[u32]) -> usize {
    let (mut i, mut j, mut n) = (0, 0, 0);
    while i < a.len() && j < b.len() {
        match a[i].cmp(&b[j]) {
            std::cmp::Ordering::Less => i += 1,
            std::cmp::Ordering::Greater => j += 1,
            std::cmp::Ordering::Equal => (i, j, n) = (i + 1, j + 1, n + 1),
        }
    }
    n
}

impl Index {
    fn end(&self) -> i64 {
        self.rowids.last().copied().unwrap_or(i64::MIN)
    }

    fn state(&self) -> (usize, i64, Option<u64>) {
        (self.rowids.len(), self.end(), self.marks.last().copied())
    }

    fn extend(&mut self, rows: Vec<Row>) {
        for row in rows {
            self.rowids.push(row.rowid);
            self.marks.push(row.mark);
            for t in row.texts {
                let at = self.texts.len() as u32;
                let mut words: Box<[u32]> = t.tokens().iter().map(|w| {
                    if let Some(id) = self.words.get(w.as_str()) {
                        return *id;
                    }
                    let id = self.by_word.len() as u32;
                    self.by_word.push(vec![]);
                    self.words.insert(w.as_str().into(), id);
                    id
                }).collect();
                words.sort_unstable();
                words.iter().for_each(|w| self.by_word[*w as usize].push(at));
                if !t.is_empty() {
                    if words.is_empty() {
                        self.wordless.push(at);
                    }
                    match self.by_norm.get_mut(t.norm()) {
                        Some(l) => l.push(at),
                        None => drop(self.by_norm.insert(t.norm().into(), vec![at])),
                    }
                }
                self.texts.push(words);
            }
        }
    }

    /// The `rowid`s among the first `upto` entries of those that one of `wanted` matches, by `PreparedSimilarity::matches`.
    fn matching(&self, wanted: &[PreparedSimilarity; 2], p: &FollowUpPolicy, upto: usize) -> Vec<i64> {
        let mut found = vec![];
        wanted.iter().for_each(|w| self.matching_one(w, p, &mut found));
        let mut out: Vec<i64> = found.into_iter().map(|t| t as usize / 2).filter(|i| *i < upto).map(|i| self.rowids[i]).collect();
        out.sort_unstable();
        out.dedup();
        out
    }

    fn matching_one(&self, wanted: &PreparedSimilarity, p: &FollowUpPolicy, out: &mut Vec<u32>) {
        if wanted.is_empty() {
            return;
        }
        out.extend(self.by_norm.get(wanted.norm()).into_iter().flatten());
        let n = wanted.tokens().len();
        if (n as f64) < p.min_tokens {
            return;
        }
        let mut mine: Vec<u32> = wanted.tokens().iter().filter_map(|w| self.words.get(w.as_str()).copied()).collect();
        mine.sort_unstable();
        let enough = |shared: usize, m: usize| shared as f64 / (n + m - shared) as f64 >= p.similarity;
        let long = |m: usize| (m as f64) >= p.min_tokens;
        if n == 0 {
            // Two texts without words are alike; one without words shares nothing with the others.
            if 1.0 >= p.similarity {
                out.extend(&self.wordless);
            }
        }
        if 0.0 >= p.similarity {
            // Texts without a word in common can match too.
            for (t, words) in (0u32..).zip(&self.texts) {
                let m = words.len();
                if n + m > 0 && long(m) && (m > 0 || self.wordless.binary_search(&t).is_ok()) && enough(shared_words(&mine, words), m) {
                    out.push(t);
                }
            }
            return;
        }
        // The rarest words first. A text in none of the lists so far shares at most the words that are left.
        let mut rarest: Vec<&[u32]> = mine.iter().map(|w| self.by_word[*w as usize].as_slice()).collect();
        rarest.sort_unstable_by_key(|l| l.len());
        let mut seen = FxHashSet::default();
        for (i, list) in rarest.iter().enumerate() {
            let most = rarest.len() - i;
            if !enough(most, most) {
                break;
            }
            for &t in *list {
                let words = &self.texts[t as usize];
                let m = words.len();
                if long(m) && enough(most.min(m), m) && seen.insert(t) && enough(shared_words(&mine, words), m) {
                    out.push(t);
                }
            }
        }
    }

    /// How many of the indexed entries this connection sees, when they are the same rows. A reader can hold an older state, with
    /// only the first of them. Only committed rows are indexed and none is changed or removed, so the first and the last tell.
    fn seen_by(&self, ctx: &Ctx, max: i64) -> Res<Option<usize>> {
        let upto = self.rowids.partition_point(|r| *r <= max);
        if upto == 0 {
            return Ok((self.rowids.is_empty() || max == i64::MIN).then_some(0));
        }
        if self.rowids[upto - 1] != max && upto < self.rowids.len() {
            return Ok(None);
        }
        for i in [0, upto - 1] {
            let row = ctx.db.get::<(String, String)>(&format!("SELECT id, body {ROWS} AND rowid = ?"), [self.rowids[i]])?;
            if row.is_none_or(|(id, body)| mark(&id, &body) != self.marks[i]) {
                return Ok(None);
            }
        }
        Ok(Some(upto))
    }
}

/// The `rowid`s of the question and focus entries, rejected ones included, whose title or question `title` or `question` repeats.
fn matching_rowids(ctx: &Ctx, wanted: &[PreparedSimilarity; 2], p: &FollowUpPolicy) -> Res<Vec<i64>> {
    let kept = ctx.app.state.get(Kept::default);
    let read = |after: i64| ctx.db.all::<(i64, String, String)>(&format!("SELECT rowid, id, body {ROWS} AND rowid > ? ORDER BY rowid"), [after]);
    let direct = |rows: &[Row]| -> Vec<i64> {
        rows.iter().filter(|r| r.texts.iter().any(|t| wanted.iter().any(|w| w.matches_prepared(t, p)))).map(|r| r.rowid).collect()
    };
    let mut waited = false;
    loop {
        let max = ctx.db.get::<i64>(&format!("SELECT rowid {ROWS} ORDER BY rowid DESC LIMIT 1"), [])?.unwrap_or(i64::MIN);
        let mut index = kept.0.lock();
        let seen = index.seen_by(ctx, max)?;
        if let Some(upto) = seen && index.rowids[..upto].last().copied().unwrap_or(i64::MIN) == max {
            return Ok(index.matching(wanted, p, upto));
        }
        // Rows after those held here are new; anything else is another database or a rebuilt one.
        let grows = seen == Some(index.rowids.len());
        let rows = read(if grows { index.end() } else { i64::MIN })?;
        if ctx.db.in_transaction() {
            // What a transaction wrote may be rolled back: it is indexed once committed.
            let before = index.state();
            let prepared = prepare(&rows);
            if grows && before.0 > 0 {
                let mut out = index.matching(wanted, p, before.0);
                drop(index);
                out.extend(direct(&prepared));
                let kept = kept.clone();
                ctx.db.after_commit(move || {
                    let mut index = kept.0.lock();
                    if index.state() == before {
                        index.extend(prepared);
                    }
                });
                return Ok(out);
            }
            drop(index);
            let mut built = Index::default();
            built.extend(prepared);
            let out = built.matching(wanted, p, built.rowids.len());
            let kept = kept.clone();
            ctx.db.after_commit(move || {
                let mut index = kept.0.lock();
                if index.state() == before {
                    *index = built;
                }
            });
            return Ok(out);
        }
        if rows.len() <= INLINE || waited {
            if !grows {
                *index = Index::default();
            }
            index.extend(prepare(&rows));
            return Ok(index.matching(wanted, p, index.rowids.len()));
        }
        let before = index.state();
        drop(index);
        if grows && before.0 > 0 {
            let prepared = ctx.db.compute_released(|| prepare(&rows))?;
            let mut index = kept.0.lock();
            if index.state() == before {
                index.extend(prepared);
            }
        } else {
            let built = ctx.db.compute_released(|| {
                let mut built = Index::default();
                built.extend(prepare(&rows));
                built
            })?;
            let mut index = kept.0.lock();
            if index.state() == before {
                *index = built;
            }
        }
        // Look again at what the database holds now, this time without giving the writer back.
        waited = true;
    }
}

/// The question and focus entries that repeat `title` or `question` and were not rejected, with their `round_task`, oldest first.
pub(crate) fn repeated_entries(ctx: &Ctx, title: &str, question: &str, p: &FollowUpPolicy) -> Res<Vec<(String, Option<String>)>> {
    let wanted = [title, question].map(PreparedSimilarity::new);
    if wanted.iter().all(PreparedSimilarity::is_empty) {
        return Ok(vec![]);
    }
    let rowids = matching_rowids(ctx, &wanted, p)?;
    if rowids.is_empty() {
        return Ok(vec![]);
    }
    ctx.db.all(
        "SELECT e.id, e.round_task FROM implementer_entries e
         WHERE e.rowid IN (SELECT value FROM json_each(?)) AND e.kind IN ('question', 'focus')
           AND NOT EXISTS (SELECT 1 FROM question_reviews qr WHERE qr.question = e.id AND qr.decision = 'rejected')
         ORDER BY e.at, e.id",
        [js::stringify(&serde_json::json!(rowids))],
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        checker::{follow_ups::{follow_up_policy, similar}, policy::Policy},
        context::{ApiConfig, ApiSecrets, App, CallError, Content, DiskLoader, Flags, Host, Outbound},
        db::{Db, open_db},
        questions::duplicate_of,
        replenish::sourced_duplicate_of,
        util::Error,
    };
    use rusqlite::params;
    use serde_json::{Value, json};
    use std::sync::Arc;

    struct Clock;
    impl Host for Clock {
        fn now(&self) -> i64 { 1_797_300_000_000 }
        fn random(&self) -> f64 { 0.0 }
        fn random_bytes(&self, n: usize) -> Vec<u8> { vec![0; n] }
    }
    struct NoOutbound;
    impl Outbound for NoOutbound {
        fn call(&self, _: &str, _: &str, _: &[Value]) -> Result<Value, CallError> { unreachable!() }
    }

    fn app(similarity: f64, min_tokens: f64) -> Arc<App> {
        let policy = Policy(json!({ "rates": { "follow_ups": { "similarity": similarity, "min_tokens": min_tokens } } }));
        let content = Content { policy: Arc::new(policy), governance: Default::default(), repo: None, repo_root: "test".into() };
        Arc::new(App::new(Box::new(Clock), Box::new(NoOutbound), Box::new(DiskLoader), ApiConfig::default(), ApiSecrets::default(), Flags::default(), content))
    }

    struct Gen {
        seed: u64,
        texts: Vec<Vec<String>>,
        made: usize,
    }
    impl Gen {
        fn new(seed: u64) -> Gen {
            Gen { seed, texts: vec![], made: 0 }
        }
        fn next(&mut self, n: usize) -> usize {
            self.seed = self.seed.wrapping_mul(6_364_136_223_846_793_005).wrapping_add(1_442_695_040_888_963_407);
            (self.seed >> 33) as usize % n
        }
        /// Often an earlier text with a few words changed, sometimes one without words.
        fn text(&mut self) -> String {
            match self.next(20) {
                0 => return ["", "?!", "a b", "A-B", "x y z"][self.next(5)].into(),
                1 => return "État ﬁnal counter".into(),
                _ => {}
            }
            let mut words: Vec<String> = if !self.texts.is_empty() && self.next(3) > 0 {
                let i = self.next(self.texts.len());
                self.texts[i].clone()
            } else {
                (0..2 + self.next(10)).map(|_| format!("word{}", self.next(50))).collect()
            };
            for _ in 0..self.next(3) {
                let at = self.next(words.len());
                words[at] = format!("Word{}", self.next(50));
            }
            self.texts.push(words.clone());
            words.join(" ")
        }
        fn store(&mut self, ctx: &Ctx) -> String {
            self.made += 1;
            let id = format!("ASK-{:06}", (self.made * 7919) % 100_000);
            let kind = ["question", "question", "focus", "note"][self.next(4)];
            let body = if self.next(8) == 0 { self.text() } else { format!("{}\n\n{}", self.text(), self.text()) };
            // Times out of step with the order of storing, and often equal.
            let at = format!("2026-12-{:02}T00:00:00.000Z", 1 + self.next(20));
            let task = (self.next(2) == 0).then(|| format!("TASK-{}", self.made));
            if let Some(task) = &task {
                let state = ["open", "done", "retired"][self.next(3)];
                ctx.db.run("INSERT INTO tasks (id, kind, title, scope, skill_track, min_tier, slots, points_basis, deliverable, base_state, available_at, imported_at)
                            VALUES (?, 'lead-research', 't', 's', 'general', 'T1', 1, 'by-outcome', 'd', ?, ?, ?)", params![task, state, at, at]).unwrap();
            }
            ctx.db.run("INSERT INTO implementer_entries (id, kind, subject, author, version, body, round_task, at) VALUES (?, ?, 'general', 1, 1, ?, ?, ?)", params![id, kind, body, task, at]).unwrap();
            if self.next(6) == 0 {
                ctx.db.run("INSERT INTO question_reviews (question, decision, queued_at) VALUES (?, 'rejected', ?)", params![id, at]).unwrap();
            }
            id
        }
    }

    /// What comparing every stored entry finds, as both checks did.
    fn by_comparing_all(ctx: &Ctx, title: &str, question: &str) -> Vec<(String, Option<String>)> {
        let p = follow_up_policy(&ctx.policy);
        ctx.db.all::<(String, String, Option<String>)>(
            "SELECT e.id, e.body, e.round_task FROM implementer_entries e
             WHERE e.kind IN ('question', 'focus')
               AND NOT EXISTS (SELECT 1 FROM question_reviews qr WHERE qr.question = e.id AND qr.decision = 'rejected')
             ORDER BY e.at, e.id",
            [],
        ).unwrap().into_iter().filter(|(_, body, _)| {
            let (t, q) = split(body);
            [t, q].iter().any(|s| similar(title, s, &p) || similar(question, s, &p))
        }).map(|(id, _, task)| (id, task)).collect()
    }

    fn agree(ctx: &Ctx, g: &mut Gen) -> bool {
        let (title, question) = (g.text(), g.text());
        let all = by_comparing_all(ctx, &title, &question);
        assert_eq!(repeated_entries(ctx, &title, &question, &follow_up_policy(&ctx.policy)).unwrap(), all, "{title:?} {question:?}");
        let except = all.first().filter(|_| g.next(2) == 0).map(|e| e.0.as_str());
        let open = all.iter().find(|(id, task)| {
            Some(id.as_str()) != except && !task.as_ref().is_some_and(|t| matches!(ctx.db.get::<String>("SELECT base_state FROM tasks WHERE id = ?", [t]).unwrap().as_deref(), Some("done" | "retired")))
        });
        assert_eq!(duplicate_of(ctx, &title, &question, except).unwrap().as_ref(), open.map(|e| &e.0));
        assert_eq!(sourced_duplicate_of(ctx, &title, &question).unwrap().as_ref(), all.first().map(|e| &e.0));
        !all.is_empty()
    }

    #[test]
    fn the_index_finds_what_comparing_every_entry_finds() {
        for (similarity, min_tokens) in [(0.8, 3.0), (0.5, 2.0), (1.0, 3.0), (0.3, 0.0), (0.0, 0.0), (0.0, 4.0)] {
            let app = app(similarity, min_tokens);
            let db = open_db(None).unwrap();
            let ctx = app.ctx(Db::hold(&db));
            let mut g = Gen::new(17);
            assert!(!agree(&ctx, &mut g));
            let mut found = 0;
            // A large first batch, then single entries, then another large batch.
            for batch in [150, 1, 1, 5, 100, 1] {
                (0..batch).for_each(|_| drop(g.store(&ctx)));
                found += (0..25).filter(|_| agree(&ctx, &mut g)).count();
            }
            assert!(found > 20, "{similarity}: {found}");
            // What changes after an entry was indexed.
            ctx.db.run("UPDATE tasks SET base_state = 'open'", []).unwrap();
            ctx.db.run("UPDATE question_reviews SET decision = 'approved'", []).unwrap();
            ctx.db.run("UPDATE implementer_entries SET round_task = NULL WHERE rowid % 2 = 0", []).unwrap();
            (0..25).for_each(|_| { agree(&ctx, &mut g); });
        }
    }

    #[test]
    fn rolled_back_and_replaced_rows_are_not_found() {
        let app = app(0.8, 3.0);
        let db = open_db(None).unwrap();
        let ctx = app.ctx(Db::hold(&db));
        let store = |ctx: &Ctx, id: &str, body: &str| {
            ctx.db.run("INSERT INTO implementer_entries (id, kind, subject, author, version, body, at) VALUES (?, 'question', 'general', 1, 1, ?, '2026-12-01')", [id, body]).unwrap();
        };
        let find = |ctx: &Ctx, t: &str| sourced_duplicate_of(ctx, t, "").unwrap();
        let (one, two) = ("alpha bravo charlie delta", "echo foxtrot golf hotel");
        let undone = |id: &str| {
            let r: Res = ctx.db.tx(|| {
                store(&ctx, id, one);
                assert_eq!(find(&ctx, one).as_deref(), Some(id));
                Err(Error::Internal("undo".into()))
            });
            assert!(r.is_err());
            assert_eq!(find(&ctx, one), None);
        };
        // Cold inside a transaction, then warm.
        undone("ASK-2");
        store(&ctx, "ASK-2", two);
        assert_eq!((find(&ctx, one), find(&ctx, two).as_deref()), (None, Some("ASK-2")));
        undone("ASK-3");
        store(&ctx, "ASK-3", "india juliet kilo lima");
        assert!(find(&ctx, "india juliet kilo lima").is_some());

        // Another database under the same app, shorter and then as long.
        let other = open_db(None).unwrap();
        let o = app.ctx(Db::hold(&other));
        assert_eq!(find(&o, two), None);
        store(&o, "ASK-2", one);
        assert_eq!((find(&o, two), find(&o, one).as_deref()), (None, Some("ASK-2")));
        assert_eq!((find(&ctx, one), find(&ctx, two).as_deref()), (None, Some("ASK-2")));
        store(&o, "ASK-3", "india juliet kilo lima");
        assert_eq!((find(&o, two), find(&o, one).as_deref()), (None, Some("ASK-2")));
    }
}
