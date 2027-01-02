// sign_psbt (ShrincsSigner, 0xc2 mux leaves) timing: n inputs of a fallback wallet for ANOTHER SHRINCS key,
// each spending output 0 of its own padded previous tx. The signer signs nothing, yet runs psbt_prevouts per input.
use bdk_wallet::bitcoin::secp256k1::Secp256k1;
use bdk_wallet::bitcoin::{absolute, transaction, Amount, FeeRate, OutPoint, Psbt, ScriptBuf, Transaction, TxIn, TxOut};
use bdk_wallet::shrincs::{self, MemoryStateStore, ShrincsSigner, Structure};
use bdk_wallet::test_utils::*;
use std::time::Instant;
const TPRV: &str = "tprv8ZgxMBicQKsPdy6LMhUtFHAgpocR8GC6QmwMSFpZs7h6Eziw3SpThFfczTDh5rW2krkqffa11UpX3XkeTTB2FvzZKWXqPY54Y6Rq4AQ5R8L";
fn seed(tag: u8) -> [u8; 48] { core::array::from_fn(|i| (i as u8).wrapping_mul(17) ^ tag) }
fn main() {
    let secp = Secp256k1::new();
    let mut signer = ShrincsSigner::generate(&seed(10), Structure::unbalanced(8), MemoryStateStore::new()).unwrap();
    let (_, other_pk) = shrincs::scheme::keygen(&seed(11), Structure::unbalanced(8)).unwrap();
    let ext = shrincs::fallback_descriptor(format!("{TPRV}/86'/1'/0'/0/*"), &other_pk);
    let int = shrincs::fallback_descriptor(format!("{TPRV}/86'/1'/0'/1/*"), &other_pk);
    let mut w = get_funded_wallet(&ext, &int).0;
    let mut b = w.build_tx();
    b.add_recipient(ScriptBuf::from_hex("0014c692ecf13534982a9a2834565cbd37add8027140").unwrap(), Amount::from_sat(20_000))
     .fee_rate(FeeRate::from_sat_per_vb(1).unwrap());
    let base: Psbt = b.finish().unwrap();
    let tmpl = base.inputs[0].clone();
    assert!(!tmpl.tap_scripts.is_empty(), "template has no tap_scripts");
    let spent = tmpl.witness_utxo.clone().unwrap();
    for (n, pad) in [(200usize, 100_000usize), (400, 50_000), (800, 25_000), (1600, 12_500)] {
        for wu in [true, false] {
            let mut p = base.clone();
            p.unsigned_tx.input.clear(); p.inputs.clear();
            for i in 0..n {
                let prev = Transaction { version: transaction::Version::TWO, lock_time: absolute::LockTime::from_consensus(i as u32),
                    input: vec![TxIn::default()],
                    output: vec![spent.clone(), TxOut { value: Amount::from_sat(1), script_pubkey: ScriptBuf::from(vec![0x6a; pad]) }] };
                p.unsigned_tx.input.push(TxIn { previous_output: OutPoint { txid: prev.compute_txid(), vout: 0 }, ..Default::default() });
                let mut inp = tmpl.clone();
                inp.non_witness_utxo = Some(prev);
                if !wu { inp.witness_utxo = None; }
                p.inputs.push(inp);
            }
            let sz = p.serialize().len();
            let t = Instant::now();
            let s = signer.sign_psbt(&mut p, &secp).unwrap();
            println!("n={n:5} pad={pad:6} witness_utxo={wu:5} psbt_bytes={sz:10} signed={:3} sign_psbt {:8.3} s", s.len(), t.elapsed().as_secs_f64());
        }
    }
}
