//! Reproducer and control tests for FND-000991 against shrincsnet/bdk-dev
//! at PIN-R1-net-wallet commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab.
//!
//! Run by copying this file to `tests/state_register_audit.rs` inside a clean
//! checkout of `shrincsnet/bdk-dev` at `88a2202a87c4cce92db474c5c0c4997ada2d4cab`
//! and executing:
//!   cargo test --test state_register_audit -- --nocapture --test-threads=1

use std::collections::BTreeMap;
use std::fs;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Barrier};
use std::thread;
use std::time::Duration;

use bdk_wallet::shrincs::{
    FileStateStore, FileStateStoreError, KeyState, PublicKey, StateStore, Structure,
};

fn key_for(i: u32) -> PublicKey {
    let mut b = [0u8; 48];
    b[..4].copy_from_slice(&i.to_be_bytes());
    PublicKey::from_bytes(b)
}

/// Control 1: Concurrent `register` calls on a local POSIX filesystem are
/// serialized by the per-key `.lock` file (`OpenOptions::create_new(true)`).
#[test]
fn control_concurrent_register_serialized() {
    let dir = tempfile::tempdir().unwrap();
    let threads = 8usize;
    let trials = 100u32;

    for trial in 0..trials {
        let key = key_for(10_000 + trial);
        let barrier = Arc::new(Barrier::new(threads));
        let handles: Vec<_> = (0..threads)
            .map(|_| {
                let p = dir.path().to_path_buf();
                let b = Arc::clone(&barrier);
                thread::spawn(move || {
                    let mut store = FileStateStore::open(&p).unwrap();
                    b.wait();
                    store.register(&key)
                })
            })
            .collect();

        let mut oks = 0usize;
        let mut locked = 0usize;
        let mut already = 0usize;
        for h in handles {
            match h.join().unwrap() {
                Ok(()) => oks += 1,
                Err(FileStateStoreError::Locked(_)) => locked += 1,
                Err(FileStateStoreError::AlreadyRegistered) => already += 1,
                Err(e) => panic!("unexpected error: {e:?}"),
            }
        }
        assert_eq!(oks, 1);
        assert_eq!(locked + already, threads - 1);
        let store = FileStateStore::open(dir.path()).unwrap();
        assert_eq!(store.state(&key).unwrap(), Some(KeyState::Next(0)));
    }
    println!(
        "CONTROL_1_PASS: {trials} trials x {threads} threads -> strictly 1 Ok, 0 resets"
    );
}

/// Control 2: Once a key has a nonzero state record on a local POSIX filesystem,
/// concurrent `register` calls never reset it during `reserve`.
#[test]
fn control_register_vs_reserve_monotonic() {
    let dir = tempfile::tempdir().unwrap();
    let key = key_for(20_000);
    let structure = Structure::balanced(10).unwrap();
    let mut store = FileStateStore::open(dir.path()).unwrap();
    store.register(&key).unwrap();
    assert_eq!(store.reserve(&key, structure).unwrap(), Some(0));

    let stop = Arc::new(AtomicBool::new(false));
    let stop_reg = Arc::clone(&stop);
    let p_reg = dir.path().to_path_buf();
    let reg_thread = thread::spawn(move || {
        let mut s = FileStateStore::open(&p_reg).unwrap();
        let (mut attempts, mut locked, mut already, mut oks) = (0usize, 0usize, 0usize, 0usize);
        while !stop_reg.load(Ordering::Relaxed) {
            attempts += 1;
            match s.register(&key) {
                Ok(()) => oks += 1,
                Err(FileStateStoreError::Locked(_)) => locked += 1,
                Err(FileStateStoreError::AlreadyRegistered) => already += 1,
                Err(e) => panic!("unexpected error: {e:?}"),
            }
        }
        (attempts, locked, already, oks)
    });

    for expected in 1..150u64 {
        loop {
            match store.reserve(&key, structure) {
                Ok(Some(c)) => {
                    assert_eq!(c, expected);
                    break;
                }
                Err(FileStateStoreError::Locked(_)) => continue,
                other => panic!("unexpected reserve: {other:?}"),
            }
        }
    }
    stop.store(true, Ordering::Relaxed);
    let (attempts, locked, already, oks) = reg_thread.join().unwrap();
    assert_eq!(oks, 0);
    assert_eq!(store.state(&key).unwrap(), Some(KeyState::Next(150)));
    println!(
        "CONTROL_2_PASS: 149 monotonic reserves under {attempts} concurrent register calls (locked={locked}, already={already}, ok={oks})"
    );
}

/// Defect reproducer: Concurrent `register` and `mark_exhausted` on an
/// unregistered key breaks linearizability. In every linearizable ordering of
/// {register(k), mark_exhausted(k)}, the final state must be `Exhausted`.
/// Instead, `mark_exhausted` returns `Ok(())` while leaving `<key>.state`
/// unlocked at `Next(0)`, allowing subsequent `reserve` to return `Some(0)`.
#[test]
fn repro_register_vs_mark_exhausted_commits_unlocked_next_0() {
    let dir = tempfile::tempdir().unwrap();
    let trials = 200u32;
    let mut counts: BTreeMap<String, usize> = BTreeMap::new();
    let mut exh_ok_unlocked_next0 = 0usize;

    for trial in 0..trials {
        let key = key_for(30_000 + trial);
        let barrier = Arc::new(Barrier::new(2));

        let p1 = dir.path().to_path_buf();
        let b1 = Arc::clone(&barrier);
        let t_reg = thread::spawn(move || {
            let mut s = FileStateStore::open(&p1).unwrap();
            b1.wait();
            s.register(&key)
        });

        let p2 = dir.path().to_path_buf();
        let b2 = Arc::clone(&barrier);
        let delay_us = if trial < 100 {
            0
        } else {
            ((trial - 100) % 20) as u64 * 10
        };
        let t_exh = thread::spawn(move || {
            let mut s = FileStateStore::open(&p2).unwrap();
            b2.wait();
            if delay_us > 0 {
                thread::sleep(Duration::from_micros(delay_us));
            }
            s.mark_exhausted(&key)
        });

        let r_reg = t_reg.join().unwrap();
        let r_exh = t_exh.join().unwrap();

        let lock_exists = dir.path().join(format!("{key}.lock")).exists();
        let raw = fs::read_to_string(dir.path().join(format!("{key}.state")))
            .unwrap_or_else(|e| format!("<err:{e}>"));
        let mut check = FileStateStore::open(dir.path()).unwrap();
        let st = check.state(&key);

        let reg_tag = match &r_reg {
            Ok(()) => "Reg:Ok".to_string(),
            Err(FileStateStoreError::AlreadyRegistered) => "Reg:AlreadyReg".to_string(),
            Err(FileStateStoreError::Locked(_)) => "Reg:Locked".to_string(),
            Err(FileStateStoreError::Corrupt(_)) => "Reg:Corrupt".to_string(),
            Err(FileStateStoreError::Io(e)) => format!("Reg:Io({:?})", e.kind()),
        };
        let exh_tag = match &r_exh {
            Ok(()) => "Exh:Ok".to_string(),
            Err(FileStateStoreError::Io(e)) => format!("Exh:Io({:?})", e.kind()),
            Err(e) => format!("Exh:Other({e})"),
        };
        let st_tag = match &st {
            Ok(Some(KeyState::Next(0))) => "State:Next(0)".to_string(),
            Ok(Some(KeyState::Exhausted)) => "State:Exhausted".to_string(),
            Ok(other) => format!("State:{other:?}"),
            Err(FileStateStoreError::Corrupt(_)) => format!("State:Corrupt({raw:?})"),
            Err(e) => format!("State:Err({e})"),
        };

        let bucket = format!("{reg_tag} | {exh_tag} | {st_tag} | lock={lock_exists}");
        *counts.entry(bucket).or_insert(0) += 1;

        if r_exh.is_ok() && matches!(st, Ok(Some(KeyState::Next(0)))) && !lock_exists {
            exh_ok_unlocked_next0 += 1;
            let c = check.reserve(&key, Structure::unbalanced(4)).unwrap();
            assert_eq!(
                c,
                Some(0),
                "unlocked Next(0) after mark_exhausted Ok(()) handed out counter 0"
            );
        }
    }

    println!(
        "REPRO_RESULTS ({trials} trials, exh_ok_unlocked_next0={exh_ok_unlocked_next0}):"
    );
    for (k, v) in &counts {
        println!("  {v:4}x  {k}");
    }
    assert!(
        exh_ok_unlocked_next0 > 0,
        "expected violation where mark_exhausted returned Ok(()) yet store remained unlocked at Next(0)"
    );
}
