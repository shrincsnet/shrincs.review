// SPDX-License-Identifier: MIT
//
// Thin Rust harness for PIN-R4-net-wallet (shrincsnet/bdk-dev@88a2202a, crates/shrincs).
// Calls bdk_shrincs::internals::{wots_tw_message_to_indexes, wots_tw_pubkey_from_sig, Hasher}
// directly from the unmodified pinned crate.
//
// Line protocol on stdin:
//   CTX <pk_seed_hex:32> <layer:u8> <tree_address:u64> <keypair_index:u32> <sig_hex:1120>
//   ROW <id> <message_hex:32>
//   CTRL_SIGBIT <id> <message_hex:32> <chain_idx:0..34>

use bdk_shrincs::internals::{
    wots_tw_message_to_indexes, wots_tw_pubkey_from_sig, Hasher, WOTS_TW_CHAINS_SIZE,
    WOTS_TW_CHAIN_COUNT,
};
use std::io::{self, BufRead, Write};

fn parse_hex(s: &str) -> Vec<u8> {
    assert_eq!(s.len() % 2, 0, "odd hex length");
    (0..s.len() / 2)
        .map(|i| u8::from_str_radix(&s[2 * i..2 * i + 2], 16).expect("valid hex"))
        .collect()
}

fn parse_arr<const L: usize>(s: &str) -> [u8; L] {
    let v = parse_hex(s);
    let mut out = [0u8; L];
    out.copy_from_slice(&v);
    out
}

fn to_hex(bytes: &[u8]) -> String {
    let mut s = String::with_capacity(bytes.len() * 2);
    for b in bytes {
        s.push_str(&format!("{:02x}", b));
    }
    s
}

fn main() {
    let stdin = io::stdin();
    let mut out = io::stdout().lock();

    let mut hasher: Option<Hasher> = None;
    let mut layer: u8 = 0;
    let mut tree_address: u64 = 0;
    let mut keypair_index: u32 = 0;
    let mut fixed_sig: Vec<u8> = Vec::new();

    for line_res in stdin.lock().lines() {
        let line = line_res.expect("read stdin");
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let parts: Vec<&str> = trimmed.split_whitespace().collect();
        match parts[0] {
            "CTX" => {
                let pk_seed = parse_arr::<16>(parts[1]);
                layer = parts[2].parse().expect("layer");
                tree_address = parts[3].parse().expect("tree_address");
                keypair_index = parts[4].parse().expect("keypair_index");
                fixed_sig = parse_hex(parts[5]);
                assert_eq!(fixed_sig.len(), WOTS_TW_CHAINS_SIZE);
                hasher = Some(Hasher::new(&pk_seed));
            }
            "ROW" => {
                let h = hasher.as_ref().expect("CTX before ROW");
                let vid = parts[1];
                let msg = parse_arr::<16>(parts[2]);
                let indexes = wots_tw_message_to_indexes(&msg);
                let pk = wots_tw_pubkey_from_sig(
                    h,
                    &fixed_sig,
                    &msg,
                    layer,
                    tree_address,
                    keypair_index,
                );
                let idx_str: Vec<String> = indexes.iter().map(|x| x.to_string()).collect();
                writeln!(
                    out,
                    "{{\"cmd\":\"ROW\",\"id\":\"{}\",\"indexes\":[{}],\"wots_pk\":\"{}\"}}",
                    vid,
                    idx_str.join(","),
                    to_hex(&pk)
                )
                .expect("write stdout");
            }
            "CTRL_SIGBIT" => {
                let h = hasher.as_ref().expect("CTX before CTRL_SIGBIT");
                let vid = parts[1];
                let msg = parse_arr::<16>(parts[2]);
                let chain_idx: usize = parts[3].parse().expect("chain_idx");
                assert!(chain_idx < WOTS_TW_CHAIN_COUNT);
                let mut mut_sig = fixed_sig.clone();
                mut_sig[chain_idx * 16] ^= 0x01;
                let pk = wots_tw_pubkey_from_sig(
                    h,
                    &mut_sig,
                    &msg,
                    layer,
                    tree_address,
                    keypair_index,
                );
                writeln!(
                    out,
                    "{{\"chain\":{},\"cmd\":\"CTRL_SIGBIT\",\"id\":\"{}\",\"wots_pk\":\"{}\"}}",
                    chain_idx,
                    vid,
                    to_hex(&pk)
                )
                .expect("write stdout");
            }
            other => panic!("unknown command: {}", other),
        }
    }
}
