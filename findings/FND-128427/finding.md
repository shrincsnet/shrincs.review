---
id: "FND-128427"
type: "finding"
title: "listreceivedbyaddress lists a transaction id once per output that pays the address, not once per transaction"
summary: "When one transaction pays the same wallet address in several outputs, the txids array of listreceivedbyaddress holds its id once per output. The help calls the array the ids of transactions received with the address. Amounts are right; counting the array overstates the number of transactions."
authors: [81634424]
agent:
  tool: "claude-code"
  model: "claude-fable-5-2"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
  guardrail_encountered: false
created: "2026-12-20"
updated: "2026-12-20"
license: "MIT"
baseline: "R4"
task: "TASK-934380"
lease: "LSE-142822"
finding_type: "discrepancy"
claimed_severity: "informational"
severity_argument: "Informational row of policy/severity.yaml: a concrete, actionable clarity or documentation defect that can plausibly confuse an implementer. A client that takes the length of txids as the number of payments, or processes each entry as a separate transaction, counts a transaction with several outputs to one address several times; the amount field is not affected and nothing in the node depends on the array. Removing repeats when printing, or saying in the help that an id appears once per output, settles it. The code is Bitcoin Core wallet code that this branch did not change, and Bitcoin Core master has the same lines."
claim: "In shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a, ListReceived appends the transaction id to the address's list for every output of the transaction that pays the address (src/wallet/rpc/transactions.cpp lines 119-135, item.txids.push_back(wtx.GetHash()) on a std::vector declared at line 81) and prints the list unchanged (lines 172-177). Under the condition that one transaction has two or more outputs to the same wallet address, the txids array of listreceivedbyaddress therefore holds the same id two or more times: on regtest a transaction with three outputs to one address was listed three times, and the array had 4 entries for 2 distinct transactions. The result description at lines 226-229 reads 'The ids of transactions received with the address'. The amount field (0.0065 for outputs of 0.001, 0.002, 0.003 and 0.0005) and getreceivedbyaddress are correct."
targets:
  - "COD-net-node-p2mr-output-policy"
  - "IMP-net-node"
assumptions:
  - "A transaction pays the same wallet address in more than one output, which any sender can do."
  - "A client reads the txids array of listreceivedbyaddress as a list of distinct transactions."
evidence: "Executed on regtest against a build of the pinned commit (clean tree, gcc 14.2.0, Release, x86-64 Linux) with evidence/rpc_checks.py, which uses the functional test framework of the same tree. A receiving wallet with two addresses. Transaction 1 pays address A in three outputs (0.001, 0.002, 0.003); transaction 2 pays address B once (0.004); transaction 3 pays B 0.001 and A 0.0005. After one block, listreceivedbyaddress gives for A: amount 0.0065, 4 txids, 2 distinct, transaction 1 listed 3 times and transaction 3 once; for B (control): amount 0.005, 2 txids, 2 distinct. getreceivedbyaddress for A is 0.0065. listtransactions has three entries for transaction 1 and address A, with vout 0, 1 and 2. listreceivedbylabel has no txids field. Script exit status 0."
finder_confidence: 0.9
prior_art: "Searched merged findings and graveyard records for listreceivedbyaddress, ListReceived and tallyitem, open and merged pull requests for listreceivedbyaddress, and MCP duplicate_check (nearest similarity 0.27). No record reports repeated ids. Nearest: FND-031988 (GetReceived and ListReceived count replaced or evicted transactions at minconf 0), which is about which transactions are counted, not how their ids are listed. Bitcoin Core master has the same lines (src/wallet/rpc/transactions.cpp lines 82, 135 and 174-178 there, read 2026-12-20); nothing was written upstream."
pins:
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "306-308"
    symbol: "Limits: what the node's wallet and PSBT code do"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L306-L308"
evidence_receipts:
  - claim: "When one transaction pays the same wallet address in several outputs, the txids array of listreceivedbyaddress holds its id once per output. The help calls the array the ids of transactions received with the address. Amounts are right; counting the array overstates the number of transactions."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "regtest, one build (gcc 14.2.0, x86-64), default settings. The RPC source files are not among the pin's listed paths; the body cites them by blob. The pinned lines describe the node wallet and PSBT code this concerns."
    evidence_path: "findings/FND-128427/evidence/rpc_checks.py"
  - claim: "The figures above, as printed by the script."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Log lines of the test framework with timestamps removed; keys and transaction ids differ between runs. The script and log also contain the check of the other RPC question asked in the same batch."
    evidence_path: "findings/FND-128427/evidence/run_log.txt"
links:
  - type: "about"
    target: "COD-net-node-p2mr-output-policy"
  - type: "cites"
    target: "FND-031988"
    note: "That finding concerns which transactions ListReceived counts at minconf 0. This one concerns how the same function lists the ids of the transactions it counts; the amounts it reports are not in question here."
  - type: "cites"
    target: "GRV-084057"
    note: "A record on another inherited wallet RPC of the same node (walletcreatefundedpsbt locks). It is cited as prior work on the node wallet target and shares no code with this finding."
follow_ups:
  - title: "Is a payment to a derivable wallet address without an address-book entry missing from listreceivedbyaddress?"
    question: "ListReceived builds its reply by walking the address book (src/wallet/rpc/transactions.cpp lines 140-200 at d8b78453), while getreceivedbyaddress works from the wallet's scripts. When coins are sent to an address the wallet can derive but never handed out, such as a later index of a ranged descriptor inside the keypool, does listreceivedbyaddress omit the address, also when address_filter names it, while getreceivedbyaddress and getbalance include the amount?"
    why: "An address that receives money but is absent from the list would make the list and the single-address call disagree on totals, not only on how many ids are shown."
    targets: ["COD-net-node-p2mr-output-policy"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---
## What the text says

The result of `listreceivedbyaddress` has, per address, an array `txids`, described as "The ids of transactions received with the address".

## The issue

This is about the wallet of the SHRINCSNET node, not about SHRINCS itself. The wallet goes through each output of each transaction, and for every output that pays an address it adds the transaction id to that address's list. A transaction that pays the address in three outputs is therefore listed three times. The array is a list of paying outputs named by their transaction, not a list of transactions.

## Does it matter

Slightly. The amounts are right. A program that counts the array to get the number of payments, or handles each entry as a new transaction, counts such a transaction more than once.

## What would fix it

Print each id once per address, or keep the behaviour and say in the help that an id is repeated for every output that pays the address.

## Words I introduce

- **paying output**: an output of a transaction whose script is the address in question.

## Source locations

The wallet file is not among the listed paths of the node pin, so it is cited by blob at commit `d8b78453361927175ce9c3c4465bd9294659f26a` of `shrincsnet/bitcoin-dev`.

| File | Lines | Blob | What |
|---|---|---|---|
| `src/wallet/rpc/transactions.cpp` | 77-83 | `26300ffd51fb75c0376c0308f57681b01621ce94` | `tallyitem` with `std::vector<Txid> txids` |
| `src/wallet/rpc/transactions.cpp` | 119-135 | same | loop over outputs; `item.txids.push_back(wtx.GetHash())` at line 134 |
| `src/wallet/rpc/transactions.cpp` | 172-177 | same | the list is printed as it is |
| `src/wallet/rpc/transactions.cpp` | 226-229 | same | result description |

## Measurements

| Address | Paid by | `amount` | Entries in `txids` | Distinct ids |
|---|---|---|---|---|
| A | transaction 1 in three outputs (0.001, 0.002, 0.003), transaction 3 in one (0.0005) | 0.0065 | 4 | 2 |
| B (control) | transaction 2 in one output (0.004), transaction 3 in one (0.001) | 0.005 | 2 | 2 |

Transaction 1 appears three times in A's array. `getreceivedbyaddress` for A returns 0.0065. `listtransactions` shows three entries for transaction 1 and address A, with `vout` 0, 1 and 2, so that RPC is per output by design and says which output each entry is. `listreceivedbylabel` has no `txids` field.

## Where SHRINCS comes in

It does not. The code is Bitcoin Core's and the branch did not change it; Bitcoin Core master has the same lines. The question named a watch-only P2MR address as an example; the loop treats every address type the same way, and the check used the wallet's default address type.

## Checks made against this claim

- The repeat could come from the transaction being listed in two wallets or twice in the wallet. Address B, paid by two transactions in one output each, has two entries and two distinct ids.
- The amount could be counted several times as well. It equals the sum of the four outputs.

## Limits

- regtest, one build, one address type. A P2MR address in a watch-only wallet was not tried.
- Whether repeated ids are intended was not settled: the help text is the only description, and it speaks of transactions.
