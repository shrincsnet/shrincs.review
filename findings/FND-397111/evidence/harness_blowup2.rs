use bdk_wallet::bitcoin::{absolute, transaction, Amount, FeeRate, OutPoint, Psbt, ScriptBuf, Transaction, TxIn, TxOut};
use bdk_wallet::p2mr::{self, p521};
use bdk_wallet::shrincs::{MemoryStateStore, ShrincsSigner, Structure};
use bdk_wallet::test_utils::*;
use std::time::Instant;

fn base() -> Psbt {
    let signer = ShrincsSigner::generate(&[5u8;48], Structure::unbalanced(8), MemoryStateStore::new()).unwrap();
    let key = p521::SecretKey::from_seed(b"ecc leaf");
    let d = p2mr::pqc_and_ecc_descriptor(&signer.public_key(), &key.public_key());
    let (mut w, _) = get_funded_wallet_single(&d);
    let mut b = w.build_tx();
    b.add_recipient(ScriptBuf::from_hex("0014c692ecf13534982a9a2834565cbd37add8027140").unwrap(), Amount::from_sat(20_000))
     .fee_rate(FeeRate::from_sat_per_vb(5).unwrap());
    b.p2mr_ecc_spend();
    b.finish().unwrap()
}

fn make(base: &Psbt, n: usize, pad: usize, witness_utxo: bool) -> Psbt {
    let tmpl = base.inputs[0].clone();
    let spent = tmpl.witness_utxo.clone().unwrap();
    let mut psbt = base.clone();
    psbt.unsigned_tx.input.clear();
    psbt.inputs.clear();
    for i in 0..n {
        let prev = Transaction { version: transaction::Version::TWO, lock_time: absolute::LockTime::from_consensus(i as u32),
            input: vec![TxIn::default()],
            output: vec![spent.clone(), TxOut { value: Amount::from_sat(1), script_pubkey: ScriptBuf::from(vec![0x6a; pad]) }] };
        psbt.unsigned_tx.input.push(TxIn { previous_output: OutPoint { txid: prev.compute_txid(), vout: 0 }, ..Default::default() });
        let mut inp = tmpl.clone();
        inp.non_witness_utxo = Some(prev);
        if !witness_utxo { inp.witness_utxo = None; }
        psbt.inputs.push(inp);
    }
    psbt
}

fn main(){
    let key = p521::SecretKey::from_seed(b"ecc leaf");
    let b = base();
    for (n,pad) in [(200usize,100_000usize),(400,50_000),(800,25_000),(1600,12_500)] {
        for wu in [true,false] {
            let mut p = make(&b, n, pad, wu);
            let sz = p.serialize().len();
            let t = Instant::now();
            let s = p2mr::sign_p521(&mut p, &key, None, &[0; 32]).unwrap();
            println!("n={n:5} pad={pad:6} witness_utxo={wu:5} psbt_bytes={sz:10} signed={:5} sign_p521 {:8.3} s", s.len(), t.elapsed().as_secs_f64());
        }
    }
}
