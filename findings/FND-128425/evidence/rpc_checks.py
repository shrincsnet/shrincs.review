#!/usr/bin/env python3
"""Two RPC checks on shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a (regtest).
  J  joinpsbts: which locktime and transaction version the joined PSBT gets
  R  listreceivedbyaddress: the txids array when one transaction pays the same address in several outputs
Run: python3 rpc_checks.py --configfile=<build>/test/config.ini   (with <source>/test/functional on PYTHONPATH)"""
from test_framework.authproxy import JSONRPCException
from test_framework.messages import COutPoint, CTransaction, CTxIn, CTxInWitness, CTxOut, from_hex
from test_framework.script import CScript, OP_CHECKLOCKTIMEVERIFY, OP_DROP, OP_TRUE
from test_framework.address import script_to_p2wsh
from test_framework.test_framework import BitcoinTestFramework
from test_framework.util import assert_equal


class RpcChecks(BitcoinTestFramework):
    def set_test_params(self):
        self.num_nodes = 1
        self.setup_clean_chain = True

    def skip_test_if_missing_module(self):
        self.skip_if_no_wallet()

    def run_test(self):
        node = self.nodes[0]
        node.createwallet("w")
        w = node.get_wallet_rpc("w")
        self.generatetoaddress(node, 6, w.getnewaddress())
        self.generate(node, 100)
        utxos = w.listunspent()

        self.log.info("== J. joinpsbts")
        def psbt(u, locktime, version):
            raw = node.createrawtransaction([{"txid": u["txid"], "vout": u["vout"], "sequence": 0xfffffffe}], [{w.getnewaddress(): 1}], locktime)
            tx = from_hex(CTransaction(), raw)
            tx.version = version
            return node.converttopsbt(tx.serialize().hex(), False, False, 0)
        cases = [("locktime 0 with locktime 850000", [(0, 2), (850000, 2)]),
                 ("locktime 850000 with locktime 0", [(850000, 2), (0, 2)]),
                 ("locktime 500 with 600 with 700", [(500, 2), (600, 2), (700, 2)]),
                 ("height 100 with time 1700000000 (different kinds)", [(100, 2), (1700000000, 2)]),
                 ("version 2 with version 3", [(0, 2), (0, 3)]),
                 ("version 3 with version 2", [(0, 3), (0, 2)]),
                 ("version 1 with version 2", [(0, 1), (0, 2)]),
                 ("equal parts (control)", [(600, 2), (600, 2)])]
        for name, parts in cases:
            ps = [psbt(utxos[i], lt, ver) for i, (lt, ver) in enumerate(parts)]
            try:
                j = node.joinpsbts(ps)
                d = node.decodepsbt(j)
                tx = d.get("tx") or {}
                self.log.info(f"   {name}: parts {parts} -> joined locktime {tx.get('locktime')}, version {tx.get('version')}, inputs {len(tx.get('vin', []))}, outputs {len(tx.get('vout', []))}")
            except JSONRPCException as e:
                self.log.info(f"   {name}: parts {parts} -> error {e.error['message']}")

        self.log.info("== J0. default PSBTs (psbt_version 2) are refused")
        try:
            node.joinpsbts([node.createpsbt([{"txid": utxos[0]["txid"], "vout": utxos[0]["vout"]}], [{w.getnewaddress(): 1}]),
                            node.createpsbt([{"txid": utxos[1]["txid"], "vout": utxos[1]["vout"]}], [{w.getnewaddress(): 1}])])
            self.log.info("   accepted")
        except JSONRPCException as e:
            self.log.info(f"   error: {e.error['message']}")

        self.log.info("== J2. a part that needs an absolute locktime (script: 100 CHECKLOCKTIMEVERIFY DROP TRUE)")
        cltv = CScript([100, OP_CHECKLOCKTIMEVERIFY, OP_DROP, OP_TRUE])
        cltv_txid = w.sendtoaddress(script_to_p2wsh(cltv), 1)
        self.generate(node, 1)
        cltv_vout = next(o["n"] for o in w.gettransaction(cltv_txid, True, True)["decoded"]["vout"] if o["scriptPubKey"]["hex"] == "0020" + __import__("hashlib").sha256(bytes(cltv)).hexdigest())
        self.log.info(f"   chain height {node.getblockcount()}; the script needs a transaction locktime of at least 100")
        free = [u for u in w.listunspent() if u["amount"] > 40 and u["txid"] != cltv_txid]
        def raw_psbt(inp, locktime, version, amount=0.5):
            raw = node.createrawtransaction([{"txid": inp[0], "vout": inp[1], "sequence": 0xfffffffe}], [{w.getnewaddress(): amount}], locktime)
            tx = from_hex(CTransaction(), raw)
            tx.version = version
            return node.converttopsbt(tx.serialize().hex(), False, False, 0)
        def rebuild(dec):
            tx = CTransaction()
            tx.version = dec["version"]
            tx.nLockTime = dec["locktime"]
            for i in dec["vin"]:
                tx.vin.append(CTxIn(COutPoint(int(i["txid"], 16), i["vout"]), b"", i["sequence"]))
            for o in dec["vout"]:
                tx.vout.append(CTxOut(int(round(float(o["value"]) * 100_000_000)), bytes.fromhex(o["scriptPubKey"]["hex"])))
            return tx
        def finish_and_test(tx, label):
            signed = from_hex(CTransaction(), w.signrawtransactionwithwallet(tx.serialize().hex())["hex"])
            signed.wit.vtxinwit += [CTxInWitness() for _ in range(len(signed.vin) - len(signed.wit.vtxinwit))]
            for n, i in enumerate(signed.vin):
                if i.prevout.hash == int(cltv_txid, 16):
                    signed.wit.vtxinwit[n].scriptWitness.stack = [bytes(cltv)]
            r = node.testmempoolaccept([signed.serialize().hex()], 0)[0]
            self.log.info(f"   {label}: locktime {tx.nLockTime} -> allowed {r['allowed']}" + ("" if r["allowed"] else f", reject-reason {r.get('reject-reason')}"))
            return r["allowed"]
        pa = raw_psbt((free[0]["txid"], free[0]["vout"]), 0, 2)
        pb = raw_psbt((cltv_txid, cltv_vout), 100, 2)
        alone = rebuild(node.decodepsbt(pb)["tx"])
        ok_alone = finish_and_test(alone, "the locktime part on its own")
        joined = rebuild(node.decodepsbt(node.joinpsbts([pa, pb]))["tx"])
        ok_joined = finish_and_test(joined, "joinpsbts result (part with locktime 0 + part with locktime 100)")
        fixed = rebuild(node.decodepsbt(node.joinpsbts([pa, pb]))["tx"])
        fixed.nLockTime = 100
        ok_fixed = finish_and_test(fixed, "control: same join with the higher locktime set by hand")
        self.log.info(f"   RESULT J2: alone {ok_alone}, joined {ok_joined}, joined with higher locktime {ok_fixed}")
        assert ok_alone and ok_fixed

        self.log.info("== J3. a version 2 part spending an unconfirmed version 2 output, joined with a version 3 part")
        ptxid = w.sendtoaddress(w.getnewaddress(), 2)
        pdec = w.gettransaction(ptxid, True, True)["decoded"]
        pvout = next(o["n"] for o in pdec["vout"] if abs(float(o["value"]) - 2) < 1e-9)
        self.log.info(f"   unconfirmed parent version {pdec['version']}")
        def process(p, label):
            r = w.walletprocesspsbt(p)
            if not r["complete"]:
                self.log.info(f"   {label}: wallet did not complete it")
                return None
            hx = r.get("hex") or node.finalizepsbt(r["psbt"])["hex"]
            d = node.decoderawtransaction(hx)
            t = node.testmempoolaccept([hx], 0)[0]
            self.log.info(f"   {label}: version {d['version']} -> allowed {t['allowed']}" + ("" if t["allowed"] else f", reject-reason {t.get('reject-reason')}"))
            return t["allowed"]
        free2 = [u for u in w.listunspent(1) if u["amount"] > 40 and (u["txid"], u["vout"]) != (free[0]["txid"], free[0]["vout"])]
        pc = raw_psbt((ptxid, pvout), 0, 2)
        pd = raw_psbt((free2[0]["txid"], free2[0]["vout"]), 0, 3)
        a2 = process(pc, "version 2 part on its own")
        a3 = process(pd, "version 3 part on its own")
        aj = process(node.joinpsbts([pc, pd]), "joinpsbts result")
        self.log.info(f"   RESULT J3: version 2 part {a2}, version 3 part {a3}, joined {aj}")
        self.generate(node, 1)

        self.log.info("== R. listreceivedbyaddress")
        node.createwallet("recv")
        r = node.get_wallet_rpc("recv")
        addr = r.getnewaddress()
        other = r.getnewaddress()
        spk = bytes.fromhex(r.getaddressinfo(addr)["scriptPubKey"])
        spk2 = bytes.fromhex(r.getaddressinfo(other)["scriptPubKey"])
        def pay(outs):
            u = max(w.listunspent(), key=lambda x: x["amount"])
            raw = node.createrawtransaction([{"txid": u["txid"], "vout": u["vout"]}], [])
            tx = from_hex(CTransaction(), raw)
            total = int(u["amount"] * 100_000_000)
            for s, v in outs:
                tx.vout.append(CTxOut(v, s))
            tx.vout.append(CTxOut(total - sum(v for _, v in outs) - 10_000, bytes.fromhex(w.getaddressinfo(w.getnewaddress())["scriptPubKey"])))
            signed = w.signrawtransactionwithwallet(tx.serialize().hex())
            return node.sendrawtransaction(signed["hex"])
        t3 = pay([(spk, 100_000), (spk, 200_000), (spk, 300_000)])       # three outputs to one address
        t1 = pay([(spk2, 400_000)])                                       # control: one output
        t2 = pay([(spk2, 100_000), (spk, 50_000)])                        # one output to each
        self.generate(node, 1)
        res = {x["address"]: x for x in r.listreceivedbyaddress(0, True)}
        for name, a in (("address paid by three outputs of one transaction and one output of another", addr), ("control address", other)):
            x = res[a]
            self.log.info(f"   {name}: amount {x['amount']}, txids listed {len(x['txids'])}, distinct {len(set(x['txids']))}")
            for t in sorted(set(x["txids"])):
                self.log.info(f"      {t[:16]}... listed {x['txids'].count(t)} time(s)")
        lab = r.listreceivedbylabel(0, True)
        self.log.info(f"   listreceivedbylabel has a txids field: {any('txids' in x for x in lab)}; entries {[(x['label'], str(x['amount'])) for x in lab]}")
        dup = res[addr]["txids"].count(t3)
        self.log.info(f"   RESULT R: the three-output transaction is listed {dup} time(s) for its address")
        lt = [x for x in r.listtransactions("*", 100) if x["txid"] == t3 and x["address"] == addr]
        self.log.info(f"   listtransactions entries for that transaction and address: {len(lt)}, vout values {sorted(x['vout'] for x in lt)}")
        self.log.info(f"   getreceivedbyaddress: {r.getreceivedbyaddress(addr)} (three outputs 0.006 plus 0.0005)")


if __name__ == "__main__":
    RpcChecks(__file__).main()
