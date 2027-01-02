//! Advisory related-record ranking for `duplicate_check`. This is a retrieval aid only:
//! it never decides a duplicate, rejects a question, or retires/withholds a task. It reads record titles, summaries, identifiers
//! and structured metadata (targets, links, pins), never the bodies.
//!
//! TypeScript builds one index per state of the designations. Here the index of the static entries is kept with the content; the
//! derived entries have a small one of their own, and what retired tasks count for is taken off.
use crate::checker::packed_json::Json;
use super::lists::Lists;
use super::top_k::{TopK, sums};
use super::corpus::{Corpus, DupIndex, Entry, Live, duplicate_texts, is_compared, target_of, word_hash};
use crate::{checker::{follow_ups::normalise_text, text::{locale_cmp, tokens}}, util::Res};
use indexmap::IndexSet;
use rayon::prelude::*;
use rustc_hash::{FxHashMap, FxHashSet};
use std::{cmp::Ordering, collections::HashSet};

/// The words of the targets, link targets and pinned paths of an entry.
fn meta_words(e: &Entry) -> Vec<u64> {
    let path = |p| pin_path(p).unwrap_or("");
    let text = e.targets.iter().map(|t| t.as_str()).chain(e.links().map(target_of)).chain(e.pins().map(path)).collect::<Vec<_>>().join(" ");
    tokens(&text).iter().map(|w| word_hash(w)).collect()
}

/// The distinct words of the texts and the metadata.
fn all_words(e: &Entry, meta: &[u64]) -> FxHashSet<u64> {
    duplicate_texts(e).into_iter().flat_map(|t| t.words).chain(meta.iter().copied()).collect()
}

fn pin_path(pin: &Json) -> Option<&str> {
    pin.get("path").and_then(Json::as_str).filter(|p| !p.is_empty())
}

/// Task IDs this record explicitly answers (front-matter task/subject only).
fn task_ids(e: &Entry) -> impl Iterator<Item = &str> {
    let task = if matches!(e.kind, "finding" | "graveyard") { e.raw("task").and_then(Json::as_str) } else { None };
    task.into_iter().chain(e.subject()).filter(|t| t.strip_prefix("TASK-").is_some_and(|n| !n.is_empty() && n.bytes().all(|b| b.is_ascii_digit())))
}

fn lease_id(e: &Entry) -> Option<&str> {
    if matches!(e.kind, "finding" | "graveyard") { e.raw("lease").and_then(Json::as_str).filter(|l| !l.is_empty()) } else { None }
}

/// COD/IMP/SPC/... node IDs from targets and links, as often as they are named; used for shared-target context.
fn node_ids(e: &Entry) -> impl Iterator<Item = &str> {
    const NODES: [&str; 9] = ["COD-", "IMP-", "SPC-", "CON-", "QST-", "EXP-", "PRF-", "TVS-", "ADP-"];
    e.targets.iter().map(|t| t.as_str()).chain(e.links().map(target_of)).filter(|id| NODES.iter().any(|n| id.starts_with(n)))
}

/// Pinned source paths, as often as they are named; used for shared-file context.
fn pin_paths(e: &Entry) -> impl Iterator<Item = &str> {
    e.pins().filter_map(pin_path)
}

/// How many distinct `ids` are in `context`, and how many distinct ones there are.
fn overlap<'a>(ids: impl Iterator<Item = &'a str>, context: &FxHashSet<&str>) -> (usize, usize) {
    if context.is_empty() {
        return (0, 0);
    }
    let mut seen: Vec<&str> = vec![];
    let mut shared = 0;
    for id in ids {
        if !seen.contains(&id) {
            seen.push(id);
            shared += usize::from(context.contains(id));
        }
    }
    (shared, seen.len())
}

/// What the index of `duplicate_check` does not hold, for some entries. Numbers are places in their list.
#[derive(Default)]
pub struct RelatedIndex {
    /// How many entries are compared at all.
    total: usize,
    /// Word of the metadata -> entries.
    meta: Lists,
    /// Word -> how many entries have it in a text or the metadata.
    frequency: FxHashMap<u64, u32>,
    /// Task ID and lease ID -> the entries that answer them.
    by_task: FxHashMap<String, Vec<u32>>,
    by_lease: FxHashMap<String, Vec<u32>>,
    /// Link target -> the entries that link to it, for the derived entries: the static ones have `Corpus::static_naming`.
    by_link: FxHashMap<String, Vec<u32>>,
}

impl RelatedIndex {
    pub(super) fn build_derived(entries: &[Entry]) -> RelatedIndex {
        let mut out = RelatedIndex::build(entries);
        for (i, e) in (0u32..).zip(entries) {
            for t in e.links().map(target_of).collect::<IndexSet<_>>() {
                out.by_link.entry(t.to_owned()).or_default().push(i);
            }
        }
        out
    }

    pub(super) fn build(entries: &[Entry]) -> RelatedIndex {
        let words: Vec<Option<(Vec<u64>, FxHashSet<u64>)>> = entries.par_iter().map(|e| is_compared(e).then(|| { let meta = meta_words(e); let all = all_words(e, &meta); (meta, all) })).collect();
        let (mut out, mut in_meta) = (RelatedIndex::default(), vec![]);
        for (i, (e, words)) in entries.iter().zip(words).enumerate() {
            let (i, Some((meta, all))) = (i as u32, words) else { continue };
            out.total += 1;
            in_meta.extend(meta.into_iter().map(|w| (w, i)));
            all.into_iter().for_each(|w| *out.frequency.entry(w).or_default() += 1);
            for t in task_ids(e).collect::<IndexSet<_>>() {
                out.by_task.entry(t.to_owned()).or_default().push(i);
            }
            if let Some(l) = lease_id(e) {
                out.by_lease.entry(l.to_owned()).or_default().push(i);
            }
        }
        out.meta = Lists::of(in_meta);
        out.frequency.shrink_to_fit();
        out
    }
}

/// The retired tasks, which are not compared, and how often each word occurs in them.
#[derive(Default)]
pub struct Retired {
    entries: FxHashSet<u32>,
    frequency: FxHashMap<u64, u32>,
}

impl Retired {
    pub(super) fn of<'a>(tasks: impl Iterator<Item = (u32, &'a Entry)>) -> Retired {
        let mut out = Retired::default();
        for (i, e) in tasks.filter(|(_, e)| is_compared(e)) {
            out.entries.insert(i);
            all_words(e, &meta_words(e)).into_iter().for_each(|w| *out.frequency.entry(w).or_default() += 1);
        }
        out
    }
}

/// The indexes of the static and of the derived entries, with the place of their first entry in the corpus.
pub struct RelatedView<'a> {
    pub(super) segments: [(&'a DupIndex, &'a RelatedIndex, u32); 2],
    pub(super) retired: &'a Retired,
}

impl RelatedView<'_> {
    fn entries_of(&self, pick: impl Fn(&RelatedIndex) -> Option<&Vec<u32>>) -> Vec<u32> {
        self.segments.iter().flat_map(|(_, r, first)| pick(r).into_iter().flatten().map(move |i| i + first)).filter(|i| !self.retired.entries.contains(i)).collect()
    }
}

pub struct RelatedMatch<'a> {
    pub entry: Live<'a>,
    pub score: f64,
    pub reasons: Vec<&'static str>,
}

#[derive(Clone, Copy, Default)]
struct Scored {
    lexical: f64,
    meta: f64,
}

impl Scored {
    fn base(self) -> f64 {
        self.lexical.max(0.72 * self.meta)
    }
}

/// Rank advisory related records for draft text. Uses IDF-weighted text overlap, identifier/metadata overlap, shared target/pin
/// context from the top lexical seeds, and explicit answer relations (task/subject or lease). Returns at most `limit` matches
/// sorted by score; exact normalised duplicates stay in duplicate_check's nearest list.
///
/// `leases_for_tasks`: lease IDs belonging to the seed tasks; records naming one answer a related task.
pub fn rank_related_records<'a>(c: &'a Corpus, drafts: &[&str], limit: usize, leases_for_tasks: impl Fn(&[&str]) -> Res<HashSet<String>>) -> Res<Vec<RelatedMatch<'a>>> {
    let index = c.related_index();
    let norms: Vec<String> = drafts.iter().map(|d| normalise_text(d)).filter(|n| !n.is_empty()).collect();
    let words: IndexSet<u64> = norms.iter().flat_map(|n| tokens(n)).map(|w| word_hash(&w)).collect();
    let total = index.segments.iter().map(|s| s.1.total).sum::<usize>() - index.retired.entries.len();
    if words.is_empty() || total == 0 {
        return Ok(vec![]);
    }
    let of = |m: &FxHashMap<u64, u32>, w: u64| m.get(&w).copied().unwrap_or(0);
    // A word that no record has gets `ln(total + 1)`, as the formula says.
    let weight = |w: u64| {
        let n = index.segments.iter().map(|s| of(&s.1.frequency, w)).sum::<u32>() - of(&index.retired.frequency, w);
        ((total as f64 + 1.0) / (f64::from(n) + 1.0)).ln()
    };
    let weighted: Vec<(u64, f64)> = words.into_iter().map(|w| (w, weight(w))).collect();
    // On a full corpus drop near-universal words (e.g. "the"): their tiny IDF would make every record a candidate. Small corpora
    // (tests, fixtures) keep every token because a word shared by half the fixture still matters there.
    let selective: Vec<(u64, f64)> = weighted.iter().copied().filter(|x| total < 100 || x.1 >= 0.75).collect();
    let mut terms = if selective.is_empty() { weighted } else { selective };
    terms.sort_by(|a, b| b.1.total_cmp(&a.1));
    terms.truncate(24);
    let sum = terms.iter().fold(0.0, |sum, x| sum + x.1);
    if sum <= 0.0 {
        return Ok(vec![]);
    }

    let mut exact: FxHashSet<u32> = FxHashSet::default();
    let hashes: Vec<u64> = norms.iter().map(|n| word_hash(n)).collect();
    // In the order of the entries.
    let mut found: Vec<(u32, Scored)> = vec![];
    for (texts, related, first) in index.segments {
        exact.extend(hashes.iter().flat_map(|h| texts.norms.get(*h)).map(|t| texts.texts[*t as usize].0 + first));
        let by_meta: Vec<(&[u32], f64)> = terms.iter().map(|(w, weight)| (related.meta.get(*w), *weight)).collect();
        let mut meta: Vec<(u32, f64)> = vec![];
        sums(&by_meta, |i, m| meta.push((i, m / sum)));
        let mut meta = meta.into_iter().peekable();
        let mut add = |i: u32, s: Scored| {
            if s.base() > 0.0 && !index.retired.entries.contains(&(i + first)) {
                found.push((i + first, s));
            }
        };
        let by_text: Vec<(&[u32], f64)> = terms.iter().map(|(w, weight)| (texts.words.get(*w), *weight)).collect();
        let mut current: Option<(u32, f64)> = None;
        let mut close = |(i, lexical): (u32, f64)| {
            while let Some((j, m)) = meta.next_if(|(j, _)| *j < i) {
                add(j, Scored { lexical: 0.0, meta: m });
            }
            add(i, Scored { lexical, meta: meta.next_if(|(j, _)| *j == i).map_or(0.0, |(_, m)| m) });
        };
        sums(&by_text, |t, shared| {
            if shared > 0.0 {
                let (i, lexical) = (texts.texts[t as usize].0, shared / sum);
                match &mut current {
                    Some((j, best)) if *j == i => *best = best.max(lexical),
                    _ => {
                        if let Some(done) = current.replace((i, 0.0f64.max(lexical))) {
                            close(done);
                        }
                    }
                }
            }
        });
        if let Some(done) = current {
            close(done);
        }
        meta.for_each(|(j, m)| add(j, Scored { lexical: 0.0, meta: m }));
    }
    if found.is_empty() {
        return Ok(vec![]);
    }
    let k = limit.clamp(1, 20);

    // Two IDs that `locale_cmp` holds equal keep the order in which the entries were found: those found by their metadata first, by
    // the first term that finds them, then the others. Answers without a shared word come last.
    let found_at = |i: u32| -> (u32, usize, u32) {
        let (_, related, first) = if i >= index.segments[1].2 { index.segments[1] } else { index.segments[0] };
        (first, terms.iter().position(|(w, _)| related.meta.get(*w).binary_search(&(i - first)).is_ok()).unwrap_or(terms.len()), i)
    };
    let id = |i: u32| c.entry_at(i).entry.id.as_str();
    let by_base = |a: &(u32, Scored), b: &(u32, Scored)| -> Ordering {
        b.1.base().total_cmp(&a.1.base()).then_with(|| locale_cmp(id(a.0), id(b.0))).then_with(|| found_at(a.0).cmp(&found_at(b.0)))
    };
    let mut best = TopK::new(8, by_base);
    found.iter().for_each(|f| best.push(*f));
    let best = best.into_sorted();
    let mut seeds: Vec<Live> = best.iter().filter(|s| s.1.base() >= 0.15).map(|s| c.entry_at(s.0)).collect();
    if seeds.is_empty() {
        seeds = best.iter().take(3).map(|s| c.entry_at(s.0)).collect();
    }
    let context_nodes: FxHashSet<&str> = seeds.iter().flat_map(|s| node_ids(s.entry)).collect();
    let context_paths: FxHashSet<&str> = seeds.iter().flat_map(|s| pin_paths(s.entry)).collect();
    let seed_tasks: IndexSet<&str> = seeds.iter().filter(|s| s.kind == "task").map(|s| s.entry.id.as_str()).collect();
    let leases = if seed_tasks.is_empty() { HashSet::new() } else { leases_for_tasks(&seed_tasks.iter().copied().collect::<Vec<_>>())? };

    // Direct answers to seed tasks are related even when their wording has no token overlap with the draft.
    let answers: IndexSet<u32> = seed_tasks.iter().flat_map(|t| index.entries_of(|r| r.by_task.get(*t))).chain(leases.iter().flat_map(|l| index.entries_of(|r| r.by_lease.get(l)))).collect();
    let scored_of = |i: u32| found.binary_search_by_key(&i, |f| f.0).ok().map(|at| found[at].1);
    // The only entries that can get more than the bonus for shared targets and paths.
    let mut linked: FxHashSet<u32> = answers.iter().copied().collect();
    for t in &seed_tasks {
        linked.extend(c.static_naming(t));
        linked.extend(c.place_of(t));
        linked.extend(index.entries_of(|r| r.by_link.get(*t)));
    }
    let rank = |i: u32| if scored_of(i).is_some() { (0, found_at(i)) } else { (1, (0, answers.get_index_of(&i).unwrap_or(0), i)) };

    let ratio = |n: usize, of: usize| if of > 0 { n as f64 / of as f64 } else { 0.0 };
    let score_of = |i: u32, s: Scored| -> Option<Candidate> {
        if exact.contains(&i) {
            return None;
        }
        let e = c.entry_at(i).entry;
        let (targets, nodes) = overlap(node_ids(e), &context_nodes);
        let (files, paths) = overlap(pin_paths(e), &context_paths);
        let answers = task_ids(e).any(|t| seed_tasks.contains(t)) || lease_id(e).is_some_and(|l| leases.contains(l));
        let references = !seed_tasks.is_empty() && e.links().any(|l| seed_tasks.contains(target_of(l)));
        let score = s.base() + 0.18 * ratio(targets, nodes) + 0.12 * ratio(files, paths) + if answers { 0.55 } else { 0.0 } + if references { 0.2 } else { 0.0 };
        if score <= 0.0 {
            return None;
        }
        Some(Candidate { i, score, reasons: [answers, references, targets > 0, files > 0, s.lexical > 0.0, s.meta > 0.0] })
    };
    let mut top = TopK::new(k, |a: &Candidate, b: &Candidate| -> Ordering {
        b.score.total_cmp(&a.score).then_with(|| locale_cmp(id(a.i), id(b.i))).then_with(|| rank(a.i).cmp(&rank(b.i)))
    });
    for &i in &linked {
        let s = scored_of(i).or_else(|| answers.contains(&i).then(Scored::default));
        if let Some(m) = s.and_then(|s| score_of(i, s)) {
            top.push(m);
        }
    }
    // No other entry scores above this: the same sum with every target and path shared.
    let (most_targets, most_files) = (if context_nodes.is_empty() { 0.0 } else { 1.0 }, if context_paths.is_empty() { 0.0 } else { 1.0 });
    let most = |s: Scored| s.base() + 0.18 * most_targets + 0.12 * most_files + 0.0 + 0.0;
    let mut rest: Vec<(f64, u32, Scored)> = found.iter().filter(|f| !linked.contains(&f.0)).map(|(i, s)| (s.base(), *i, *s)).collect();
    let mut chunk = 4 * k;
    // The highest base scores first, until none of the others can reach the last place.
    while !rest.is_empty() {
        top.settle();
        let floor = top.worst().map_or(f64::NEG_INFINITY, |w| w.score);
        let take = chunk.min(rest.len());
        if take < rest.len() {
            rest.select_nth_unstable_by(take - 1, |a, b| b.0.total_cmp(&a.0));
        }
        let mut reached = false;
        for (_, i, s) in rest.drain(..take) {
            if most(s) >= floor {
                reached = true;
                if let Some(m) = score_of(i, s) {
                    top.push(m);
                }
            }
        }
        if !reached {
            break;
        }
        chunk *= 4;
    }
    const REASONS: [&str; 6] = ["answers related task", "references related task", "shared target", "shared pin path", "text overlap", "metadata overlap"];
    Ok(top.into_sorted().into_iter().map(|m| RelatedMatch {
        entry: c.entry_at(m.i),
        score: m.score,
        reasons: REASONS.into_iter().zip(m.reasons).filter(|r| r.1).map(|r| r.0).collect(),
    }).collect())
}

struct Candidate {
    i: u32,
    score: f64,
    reasons: [bool; 6],
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::mcp::corpus::corpus_of;
    use indexmap::IndexMap;
    use rustc_hash::FxBuildHasher;
    use serde_json::json;

    fn node_ids(e: &Entry) -> IndexSet<&str> {
        super::node_ids(e).collect()
    }
    fn pin_paths(e: &Entry) -> IndexSet<&str> {
        super::pin_paths(e).collect()
    }

    /// The ranking as it was: every candidate scored, given its reasons and sorted.
    fn rank_by_sorting_all<'a>(c: &'a Corpus, drafts: &[&str], limit: usize, leases_for_tasks: impl Fn(&[&str]) -> Res<HashSet<String>>) -> Res<Vec<RelatedMatch<'a>>> {
        let index = c.related_index();
        let norms: Vec<String> = drafts.iter().map(|d| normalise_text(d)).filter(|n| !n.is_empty()).collect();
        let words: IndexSet<u64> = norms.iter().flat_map(|n| tokens(n)).map(|w| word_hash(&w)).collect();
        let total = index.segments.iter().map(|s| s.1.total).sum::<usize>() - index.retired.entries.len();
        if words.is_empty() || total == 0 {
            return Ok(vec![]);
        }
        let of = |m: &FxHashMap<u64, u32>, w: u64| m.get(&w).copied().unwrap_or(0);
        // A word that no record has gets `ln(total + 1)`, as the formula says.
        let weight = |w: u64| {
            let n = index.segments.iter().map(|s| of(&s.1.frequency, w)).sum::<u32>() - of(&index.retired.frequency, w);
            ((total as f64 + 1.0) / (f64::from(n) + 1.0)).ln()
        };
        let weighted: Vec<(u64, f64)> = words.into_iter().map(|w| (w, weight(w))).collect();
        // On a full corpus drop near-universal words (e.g. "the"): their tiny IDF would make every record a candidate. Small corpora
        // (tests, fixtures) keep every token because a word shared by half the fixture still matters there.
        let selective: Vec<(u64, f64)> = weighted.iter().copied().filter(|x| total < 100 || x.1 >= 0.75).collect();
        let mut terms = if selective.is_empty() { weighted } else { selective };
        terms.sort_by(|a, b| b.1.total_cmp(&a.1));
        terms.truncate(24);
        let sum = terms.iter().fold(0.0, |sum, x| sum + x.1);
        if sum <= 0.0 {
            return Ok(vec![]);
        }

        let mut exact: FxHashSet<u32> = FxHashSet::default();
        let hashes: Vec<u64> = norms.iter().map(|n| word_hash(n)).collect();
        let mut found: IndexMap<u32, Scored, FxBuildHasher> = IndexMap::default();
        for (texts, related, first) in index.segments {
            exact.extend(hashes.iter().flat_map(|h| texts.norms.get(*h)).map(|t| texts.texts[*t as usize].0 + first));
            let mut shared = vec![0.0; texts.texts.len()];
            for (w, weight) in &terms {
                for t in texts.words.get(*w) {
                    shared[*t as usize] += weight;
                }
                for i in related.meta.get(*w) {
                    found.entry(i + first).or_default().meta += weight;
                }
            }
            for ((entry, _), shared) in texts.texts.iter().zip(shared).filter(|(_, n)| *n > 0.0) {
                let s = found.entry(entry + first).or_default();
                s.lexical = s.lexical.max(shared / sum);
            }
        }
        found.values_mut().for_each(|s| s.meta /= sum);
        found.retain(|i, s| s.base() > 0.0 && !index.retired.entries.contains(i));
        if found.is_empty() {
            return Ok(vec![]);
        }
        let mut scored: Vec<(Live, Scored, u32)> = found.iter().map(|(i, s)| (c.entry_at(*i), *s, *i)).collect();
        scored.sort_by(|a, b| b.1.base().total_cmp(&a.1.base()).then_with(|| locale_cmp(&a.0.id, &b.0.id)));

        let mut seeds: Vec<Live> = scored.iter().filter(|s| s.1.base() >= 0.15).take(8).map(|s| s.0).collect();
        if seeds.is_empty() {
            seeds = scored.iter().take(3).map(|s| s.0).collect();
        }
        let context_nodes: FxHashSet<&str> = seeds.iter().flat_map(|s| node_ids(s.entry)).collect();
        let context_paths: FxHashSet<&str> = seeds.iter().flat_map(|s| pin_paths(s.entry)).collect();
        let seed_tasks: IndexSet<&str> = seeds.iter().filter(|s| s.kind == "task").map(|s| s.entry.id.as_str()).collect();
        let leases = if seed_tasks.is_empty() { HashSet::new() } else { leases_for_tasks(&seed_tasks.iter().copied().collect::<Vec<_>>())? };

        // Direct answers to seed tasks are related even when their wording has no token overlap with the draft.
        let answers = seed_tasks.iter().flat_map(|t| index.entries_of(|r| r.by_task.get(*t))).chain(leases.iter().flat_map(|l| index.entries_of(|r| r.by_lease.get(l))));
        let extra: IndexSet<u32> = answers.filter(|i| !found.contains_key(i)).collect();
        scored.extend(extra.into_iter().map(|i| (c.entry_at(i), Scored::default(), i)));

        let mut matches: Vec<RelatedMatch> = vec![];
        for (entry, s, i) in scored {
            if exact.contains(&i) {
                continue;
            }
            let e = entry.entry;
            let (nodes, paths) = (node_ids(e), pin_paths(e));
            let (targets, files) = (nodes.iter().filter(|id| context_nodes.contains(*id)).count(), paths.iter().filter(|p| context_paths.contains(*p)).count());
            let ratio = |n: usize, of: usize| if of > 0 { n as f64 / of as f64 } else { 0.0 };
            let answers = task_ids(e).any(|t| seed_tasks.contains(t)) || lease_id(e).is_some_and(|l| leases.contains(l));
            let references = e.links().any(|l| seed_tasks.contains(target_of(l)));
            let score = s.base() + 0.18 * ratio(targets, nodes.len()) + 0.12 * ratio(files, paths.len()) + if answers { 0.55 } else { 0.0 } + if references { 0.2 } else { 0.0 };
            if score <= 0.0 {
                continue;
            }
            let reasons = [
                (answers, "answers related task"), (references, "references related task"), (targets > 0, "shared target"), (files > 0, "shared pin path"), (s.lexical > 0.0, "text overlap"),
                (s.meta > 0.0, "metadata overlap"),
            ];
            matches.push(RelatedMatch { entry, score, reasons: reasons.into_iter().filter(|r| r.0).map(|r| r.1).collect() });
        }
        matches.sort_by(|a, b| b.score.total_cmp(&a.score).then_with(|| locale_cmp(&a.entry.id, &b.entry.id)));
        matches.truncate(limit.clamp(1, 20));
        Ok(matches)
    }

    #[test]
    fn top_k_ranking_agrees_with_scoring_and_sorting_every_candidate() {
        let mut seed = 21u64;
        let mut next = |n: u64| {
            seed = seed.wrapping_mul(6_364_136_223_846_793_005).wrapping_add(1_442_695_040_888_963_407);
            (seed >> 33) % n
        };
        // Few words come up often, most seldom.
        let text = |next: &mut dyn FnMut(u64) -> u64, most: u64| (0..=next(most)).map(|_| { let a = next(60); format!("word{}", a * next(60) / 60) }).collect::<Vec<_>>().join(" ");
        let mut reasons: FxHashMap<&str, usize> = FxHashMap::default();
        for (size, odd) in [(60u64, false), (900, false), (500, true)] {
            let mut entries: Vec<Entry> = (0..size).map(|i| {
                let kind = ["task", "task", "finding", "lead", "graveyard", "follow-up", "node"][next(7) as usize];
                let id = match kind {
                    "task" => format!("TASK-{}", 1000 + i),
                    _ if odd => format!("REC-{}{}", i / 3, "\u{1}".repeat((i % 3) as usize)),
                    _ => format!("REC-{}", (i * 7919) % 10007),
                };
                let node = |n: u64| format!("COD-part{}-word{}", n, n * 3);
                let targets: Vec<String> = (0..next(4)).map(|_| node(next(12))).collect();
                let links: Vec<_> = (0..next(3)).map(|_| json!({ "type": "about", "target": if next(2) == 0 { node(next(12)) } else { format!("TASK-{}", 1000 + next(size)) } })).collect();
                let pins: Vec<_> = (0..next(3)).map(|_| json!({ "pin": "PIN-R0-a", "path": format!("src/file{}.rs", next(10)) })).collect();
                let task = format!("TASK-{}", 1000 + next(size));
                Entry::from_json(&json!({
                    "id": id, "kind": kind, "state": if next(8) == 0 { "retired" } else { "open" }, "targets": targets, "links": links, "pins": pins,
                    "text": { "title": text(&mut next, 6), "summary": text(&mut next, 10), "task": task, "lease": format!("LSE-{}", next(200)) },
                    "facts": { "subject": if next(3) == 0 { task } else { node(next(12)) } },
                }))
            }).collect();
            let derived = entries.split_off((size * 9 / 10) as usize);
            let titles: Vec<String> = entries.iter().map(|e| e.title().to_owned()).collect();
            let c = corpus_of(entries, derived);
            for round in 0..150 {
                let a = if round % 5 == 0 { titles[next(titles.len() as u64) as usize].clone() } else { text(&mut next, if round % 3 == 0 { 30 } else { 6 }) };
                let b = if round % 2 == 0 { text(&mut next, 12) } else { format!("part{} file{}", next(12), next(10)) };
                let drafts = [a.as_str(), b.as_str()];
                let limit = [0, 1, 3, 5, 20, 50][next(6) as usize];
                // One lease, so that the order of the set is fixed.
                let lease = format!("LSE-{}", next(200));
                let asked = std::cell::RefCell::new(vec![]);
                let leases = |tasks: &[&str]| { asked.borrow_mut().push(tasks.join(",")); Ok(HashSet::from([lease.clone()])) };
                let plain = |l: Vec<RelatedMatch>| l.into_iter().map(|m| (m.entry.id.to_string(), m.score.to_bits(), m.reasons)).collect::<Vec<_>>();
                let expected = plain(rank_by_sorting_all(&c, &drafts, limit, leases).unwrap());
                let got = plain(rank_related_records(&c, &drafts, limit, leases).unwrap());
                assert_eq!(got, expected, "{drafts:?} {limit}");
                let asked = asked.into_inner();
                assert!(asked.is_empty() || (asked.len() == 2 && asked[0] == asked[1]), "{asked:?}");
                got.iter().flat_map(|m| &m.2).for_each(|r| *reasons.entry(r).or_default() += 1);
            }
        }
        assert!(reasons.len() == 6 && reasons.values().all(|n| *n > 10), "{reasons:?}");
    }
}
