//! The first few of many candidates, and sums over the lists of an index, without sorting or storing every candidate.
use std::cmp::Ordering;

/// The first `k` of the items pushed, in the order of `cmp`. `cmp` must be a total order: the result is then what sorting all of
/// them and cutting the list gives.
pub(super) struct TopK<T, F> {
    k: usize,
    items: Vec<T>,
    /// Whether `items[k - 1]` is known to come after every other item kept.
    cut: bool,
    cmp: F,
}

impl<T, F: Fn(&T, &T) -> Ordering> TopK<T, F> {
    pub(super) fn new(k: usize, cmp: F) -> Self {
        TopK { k, items: Vec::with_capacity(k.min(64)), cut: false, cmp }
    }

    /// An item that every item still to be kept has to come before; None while there is room or nothing was cut off yet.
    pub(super) fn worst(&self) -> Option<&T> {
        if self.cut { self.items.get(self.k - 1) } else { None }
    }

    pub(super) fn push(&mut self, item: T) {
        if self.k == 0 || self.worst().is_some_and(|w| (self.cmp)(&item, w) != Ordering::Less) {
            return;
        }
        self.items.push(item);
        if self.items.len() >= self.k.saturating_mul(2).max(16) {
            self.items.select_nth_unstable_by(self.k - 1, &self.cmp);
            self.items.truncate(self.k);
            self.cut = true;
        }
    }

    /// Drops what cannot be among the first `k`, so that `worst` is known.
    pub(super) fn settle(&mut self) {
        if self.k > 0 && self.items.len() >= self.k {
            self.items.select_nth_unstable_by(self.k - 1, &self.cmp);
            self.items.truncate(self.k);
            self.cut = true;
        }
    }

    pub(super) fn into_sorted(mut self) -> Vec<T> {
        if self.items.len() > self.k {
            self.items.select_nth_unstable_by(self.k, &self.cmp);
            self.items.truncate(self.k);
        }
        self.items.sort_unstable_by(&self.cmp);
        self.items
    }
}

/// Calls `f` with each number that is in one of the ascending `lists`, in ascending order, and the sum of the weights of the lists
/// it is in. The weights of one number are added in the order of the lists, starting from zero.
pub(super) fn sums<W: Copy + Default + std::ops::AddAssign>(lists: &[(&[u32], W)], f: impl FnMut(u32, W)) {
    let total: usize = lists.iter().map(|l| l.0.len()).sum();
    let low = lists.iter().filter_map(|l| l.0.first()).min().copied().unwrap_or(0);
    let high = lists.iter().filter_map(|l| l.0.last()).max().copied().unwrap_or(0);
    if total == 0 {
        return;
    }
    let span = (high - low) as usize + 1;
    if total.saturating_mul(16) < span { sparse(lists, total, f) } else { dense(lists, low, span, f) }
}

/// Few numbers over a wide range: only those are held.
fn sparse<W: Copy + Default + std::ops::AddAssign>(lists: &[(&[u32], W)], total: usize, mut f: impl FnMut(u32, W)) {
    let mut all: Vec<(u32, u32)> = Vec::with_capacity(total);
    for (l, (numbers, _)) in (0u32..).zip(lists) {
        all.extend(numbers.iter().map(|n| (*n, l)));
    }
    all.sort_unstable();
    for same in all.chunk_by(|a, b| a.0 == b.0) {
        let mut sum = W::default();
        same.iter().for_each(|(_, l)| sum += lists[*l as usize].1);
        f(same[0].0, sum);
    }
}

/// Many numbers: one place for each number of the range, and a bit that says it was used.
fn dense<W: Copy + Default + std::ops::AddAssign>(lists: &[(&[u32], W)], low: u32, span: usize, mut f: impl FnMut(u32, W)) {
    let mut sum = vec![W::default(); span];
    let mut used = vec![0u64; span.div_ceil(64)];
    for (numbers, w) in lists {
        for n in *numbers {
            let i = (n - low) as usize;
            sum[i] += *w;
            used[i / 64] |= 1 << (i % 64);
        }
    }
    for (block, mut bits) in used.into_iter().enumerate() {
        while bits != 0 {
            let i = block * 64 + bits.trailing_zeros() as usize;
            bits &= bits - 1;
            f(low + i as u32, sum[i]);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::collections::BTreeMap;

    fn random(mut seed: u64) -> impl FnMut(u64) -> u64 {
        move |n| {
            seed = seed.wrapping_mul(6_364_136_223_846_793_005).wrapping_add(1_442_695_040_888_963_407);
            (seed >> 33) % n
        }
    }

    #[test]
    fn top_k_keeps_what_a_stable_sort_keeps() {
        let mut next = random(3);
        for round in 0..400 {
            let items: Vec<(u64, usize)> = (0..next(300) as usize).map(|i| (next(1 + round % 40), i)).collect();
            let k = [0, 1, 2, 5, 8, 20, 100, 400, usize::MAX][next(9) as usize];
            let mut expected = items.clone();
            expected.sort_by_key(|a| std::cmp::Reverse(a.0));
            expected.truncate(k);
            let mut top = TopK::new(k, |a: &(u64, usize), b: &(u64, usize)| b.0.cmp(&a.0).then(a.1.cmp(&b.1)));
            for (i, item) in items.into_iter().enumerate() {
                top.push(item);
                if round % 3 == 0 && i % 7 == 0 {
                    top.settle();
                }
            }
            assert_eq!(top.into_sorted(), expected, "k = {k}");
        }
    }

    #[test]
    fn both_ways_of_summing_add_in_the_order_of_the_lists() {
        let mut next = random(5);
        for span in [50, 5_000, 1_000_000] {
            let lists: Vec<(Vec<u32>, f64)> = (0..12).map(|_| {
                let mut l: Vec<u32> = (0..next(200)).map(|_| 7 + next(span) as u32).collect();
                l.sort_unstable();
                (l, 0.1 + next(1000) as f64 / 77.0)
            }).collect();
            let lists: Vec<(&[u32], f64)> = lists.iter().map(|(l, w)| (l.as_slice(), *w)).collect();
            let mut expected = BTreeMap::<u32, f64>::new();
            lists.iter().for_each(|(l, w)| l.iter().for_each(|n| *expected.entry(*n).or_default() += w));
            let expected: Vec<(u32, u64)> = expected.into_iter().map(|(n, s)| (n, s.to_bits())).collect();
            let (mut a, mut b, mut c) = (vec![], vec![], vec![]);
            sums(&lists, |n, s: f64| a.push((n, s.to_bits())));
            sparse(&lists, 0, |n, s: f64| b.push((n, s.to_bits())));
            dense(&lists, 7, span as usize, |n, s: f64| c.push((n, s.to_bits())));
            assert_eq!((&a, &b, &c), (&expected, &expected, &expected));
        }
        sums::<u32>(&[(&[], 1)], |_, _| panic!("no numbers"));
    }
}
