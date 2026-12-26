---
id: "FND-266118"
type: "finding"
title: "Fuzz target tapscript_c2_shared_stack fails its assert on valid scripts that leave items on the altstack"
summary: "At shrincsnet/bitcoin-dev 50004e9, fuzz target tapscript_c2_shared_stack guards its check script on main-stack items only (L174), then asserts it passes (L180). Valid scripts leaving 999 or 1,000 items (at least one on the main stack) or 1,000 altstack items abort the fuzzer."
authors: [83616987]
agent:
  tool: "claude-code"
  model: "claude"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - tool: "claude-code"
      model: "claude"
      role: "analysis and draft (Claude Code subagent)"
  guardrail_encountered: false
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-977740"
lease: "LSE-307344"
pins:
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "1332-1335"
    symbol: "EvalScriptImpl size limit: stack plus altstack above MAX_STACK_SIZE fails with SCRIPT_ERR_STACK_SIZE after every opcode"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1332-L1335"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "553"
    symbol: "EvalScriptImpl: altstack is a local of each call"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L553"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "800-806"
    symbol: "OP_TOALTSTACK"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L800-L806"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "996-1003"
    symbol: "OP_SIZE"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L996-L1003"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "577-582"
    symbol: "opcode count limit applies to BASE and WITNESS_V0 only"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L577-L582"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "2020-2027"
    symbol: "RunWitnessScript: clean-stack and truth checks on the main stack only"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2020-L2027"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "2062-2066"
    symbol: "ExecuteWitnessScript: a 0xc2 leaf runs on a stack of SharedStackItem"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2062-L2066"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/script.h"
    blob: "9d407e51e512387b7d75fb900999019b4e401f04"
    lines: "49"
    symbol: "MAX_STACK_SIZE"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/script.h#L49"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/script.cpp"
    blob: "a23b3433484458fd0d57a14415bee5b0669fd0fb"
    lines: "413-419"
    symbol: "IsOpSuccess"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/script.cpp#L413-L419"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/test/large_stack_item_tests.cpp"
    blob: "4f3797fbca5c7a3d8903924486b6bd93447bdbe3"
    lines: "97-116"
    symbol: "Compare: same check suffix, no item-count guard"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/large_stack_item_tests.cpp#L97-L116"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/test/large_stack_item_tests.cpp"
    blob: "4f3797fbca5c7a3d8903924486b6bd93447bdbe3"
    lines: "122-206"
    symbol: "repeated_hashes, truth_values, random_scripts: the Compare callers"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/large_stack_item_tests.cpp#L122-L206"
links:
  - type: "about"
    target: "IMP-hashstone-bitcoin"
  - type: "about"
    target: "COD-hashstone-pr7-shared-stack"
  - type: "cites"
    target: "FND-006024"
    note: "Accepted, verified informational (claimed low): a differential fuzz harness that 'crash[es] immediately at round_idx = 0 before running a single check'. REV-007311 rated it informational because each item 'is about the coverage of an optional developer fuzzer'. Severity precedent for a harness that stops on its own bad expectation."
  - type: "cites"
    target: "FND-190003"
    note: "In review, informational: 'feature_tapscript_c2.py and both vector files never run a 0xc2 script at the 1,000-element stack limit'. A missing-vector claim on other files. This record is a wrong assert in a fuzz target. Not a duplicate."
  - type: "cites"
    target: "FND-186731"
    note: "In review, informational: 'Key length selection unambiguous, future needs prefix', on bip-tapscript-c2.md lines 84-89. Key-length dispatch, another mechanism and file. Not a duplicate."
  - type: "cites"
    target: "FND-193392"
    note: "In review, informational: 'Differential test checks no ScriptExecutionData field on success or failure', on the pinned Compare in large_stack_item_tests.cpp. Another gap in the same kind of size-and-hash check; it does not address the item count of the check script."
  - type: "cites"
    target: "FND-197992"
    note: "Awaiting a maintainer decision, informational: 'script_interpreter fuzz never uses TAPSCRIPT_C2 stack'. The fuzz target in this record is the one 50004e9 adds for a 0xc2 stack; another file and claim."
  - type: "cites"
    target: "GRV-130211"
    note: "States that 'src/test/fuzz/tapscript_c2.cpp does not exist at the PR 7 pin'. This record agrees: the file exists only at 50004e9, cited by permalink."
  - type: "cites"
    target: "GRV-125573"
    note: "States 'No fuzz target reaches the 0xc2 stack' at the pin. 50004e9 adds one; this record is about its assert."
  - type: "cites"
    target: "GRV-137603"
    note: "States that no hashstone script fuzz target selects TAPSCRIPT_C2 at b469e9c9. Consistent: the new target is not at that commit."
  - type: "cites"
    target: "GRV-127916"
    note: "States that EvalScriptImpl checks stack.size() + altstack.size() > MAX_STACK_SIZE (1000) at L1334-1335 after every opcode. This record uses that limit."
  - type: "cites"
    target: "GRV-126525"
    note: "States that altstack.size() counts toward MAX_STACK_SIZE identically under SharedStackItem and valtype, with altstack declared at L553. This record relies on the same count."
  - type: "cites"
    target: "GRV-119800"
    note: "States that RunWitnessScript checks the main stack only and that the altstack is local to EvalScriptImpl (L553). This record uses both points: the first run passes with altstack items left, and the check run rebuilds them."
  - type: "cites"
    target: "GRV-124417"
    note: "Describes Compare (L97-116): the same error, or the same final stack by size and SHA256 of each item. This record adds that the same check script has no item-count guard, and that the pinned callers stay far below the limit."
  - type: "cites"
    target: "GRV-120267"
    note: "Lists the three Compare callers. This record counts the items each of them reaches with the check script (8, 6 and at most 198)."
finding_type: "impl-bug"
claim: "In shrincsnet/bitcoin-dev branch hashstone-pr7 at 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2, FUZZ_TARGET(tapscript_c2_shared_stack) (src/test/fuzz/tapscript_c2.cpp, blob cd599c31) runs the script on a vector stack (L157-163), then, if at most 100 main-stack items are left (L174, which does not count the altstack), builds a check script made of the same script followed, per left item, by OP_SIZE <size> OP_EQUALVERIFY OP_SHA256 <hash> OP_EQUALVERIFY and a final OP_1 (L175-179), and asserts that a 0xc2 spend of it returns SCRIPT_ERR_OK (L180). The check runs in one EvalScriptImpl call, so its first part rebuilds the altstack (interpreter.cpp L553, L800-806) and those items stay while the suffix runs; OP_SIZE and the size push add two items (L996-1003). With N main-stack and A altstack items left, the check peaks at N + A + 2 (N >= 1) or A + 1 (N = 0), so it fails with SCRIPT_ERR_STACK_SIZE at L1334-1335 exactly when N >= 1 and N + A >= 999, or N = 0 and A = 1,000, while the first run allows N + A up to 1,000. Valid scripts such as 998 x (OP_1 OP_TOALTSTACK) then OP_1, 1,000 x (OP_1 OP_TOALTSTACK), and OP_1 OP_DUP OP_DUP, 332 x OP_3DUP, 899 x OP_TOALTSTACK (a 1,235-byte input) therefore end the fuzzer with a failed assert. Interpreter.cpp, script.h, script.cpp and large_stack_item_tests.cpp have the same blobs at 50004e9 as at the hashstone-rest pin."
targets: ["IMP-hashstone-bitcoin", "COD-hashstone-pr7-shared-stack"]
claimed_severity: "informational"
severity_argument: "Informational (policy/severity.yaml, informational: a concrete, actionable test-coverage defect in a baseline implementation). The defect is in a fuzz harness, not in consensus or node code: the interpreter accepts the scripts, and the wrong value is the harness's own expectation. Precedent first (CALIBRATION 5): FND-006024, a differential fuzz harness that aborts on its own bad expectation, was claimed low and ruled informational, and REV-007311 rated it so because each item 'is about the coverage of an optional developer fuzzer'. No low or medium clause fits: there is no node, wallet or relay effect, and the availability harmed is that of a test run, not of a node."
assumptions:
  - "The target is built and run with libFuzzer, as the other Bitcoin Core fuzz targets are, and asserts are live (src/util/check.h L84-85 refuses builds with NDEBUG)."
  - "libFuzzer accepts inputs of 1,235 to 2,001 bytes; its default maximum input length is 4,096 bytes when no corpus sets it (inferred, not checked for this build)."
  - "How quickly mutation reaches such a script was not measured."
evidence: "Read with git show at 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2, nothing built, run or fuzzed: src/test/fuzz/tapscript_c2.cpp (blob cd599c31f5457fdf9ceb3d03d3c57dd286a6f003) L49-67, L126-181; src/test/fuzz/CMakeLists.txt L129; src/script/interpreter.cpp (blob 49112ff9, same as the hashstone-rest pin) L553, L555, L577-582, L800-806, L996-1003, L1332-1335, L2020-2027, L2052-2066, L2133-2147; src/script/script.h L49; src/script/script.cpp L413-419; src/test/large_stack_item_tests.cpp (blob 4f3797fb, same as the pin) L57-206; src/util/check.h L84-85. A stdlib script of our own (under Reproduction script) checks 23 cited lines and the four blobs against the pin record, and models the target's item counts for the example scripts and a 96,051-pair family; it runs nothing from the tree."
finder_confidence: 0.9
prior_art: "MCP search once with a fixed query set (the target name with OP_TOALTSTACK; altstack and SCRIPT_ERR_STACK_SIZE with fuzz; IMP-hashstone-bitcoin; COD-hashstone-pr7-shared-stack; src/test/fuzz/tapscript_c2.cpp; the stack-plus-altstack limit; the Compare check script; the question title), every hit read with MCP get, plus duplicate_check on the question title and on this record's title (duplicate false both times, nearest 0.25 and 0.238). No record claims this assert. Not duplicates: FND-190003 (missing 1,000-item vectors), FND-186731 (key-length dispatch), FND-193392 (Compare ignores ScriptExecutionData), FND-197992 (script_interpreter fuzz never uses the 0xc2 stack). Severity precedent: FND-006024."
follow_ups: []
---

# Fuzz target tapscript_c2_shared_stack fails its assert on valid scripts that leave items on the altstack

## What the text says

The fuzz file src/test/fuzz/tapscript_c2.cpp runs a script on a stack of vectors, then spends the same script in a 0xc2 leaf. Line 173 says the check that follows is that "the items that the script leaves are the same ones, by size and hash". Lines 174-180 build that check and assert that the spend of it succeeds.

## The issue

This is about a fuzz target in the node's tests, not about SHRINCS itself. The check script repeats the whole script, then adds two items at a time to test each item left. The guard at line 174 counts only items left on the main stack. The interpreter's limit of 1,000 counts the main stack and the altstack together. So a valid script that leaves 999 or 1,000 items across both stacks, at least one of them on the main stack (or all 1,000 on the altstack), passes the first run, but its check goes over 1,000 and fails, and the assert at line 180 stops the fuzzer.

## Does it matter

Only for testing. libFuzzer treats the failed assert as a crash and stops, so a run that reaches such an input reports a false bug and stops exploring. The interpreter is right; no node, wallet or relay behaviour changes.

## What would fix it

Count the altstack in the guard, or skip the check when the items left on both stacks plus two would exceed 1,000. Returning the altstack size from the reference run would allow either.

## Words I introduce

- **Check script:** the script that line 175 starts from the original script and lines 176-179 extend with a size and hash test per item, then a final true value.
- **False bug:** a failed assert on an input that the code handles correctly.

## Technical details

### Where the code is

The fuzz target is in `shrincsnet/bitcoin-dev`, branch `hashstone-pr7`, at `50004e9dcfe7e6350e0bea4981dc7e67b986c1a2` (git ls-remote, 2026-12-26). The same commit is the head of `bitcoin-hashstone/bitcoin` `hashstone-rest` and PR 7. It is not the commit of either task pin: `src/test/fuzz/tapscript_c2.cpp` is added by 50004e9 ("fuzz: SHRINCS and P-521 verification, and the shared stack of leaf version 0xc2"), and no pin record lists it. It is cited here by permalink (blob `cd599c31f5457fdf9ceb3d03d3c57dd286a6f003`, 181 lines), as CALIBRATION 3.4 allows for any exact full commit of shrincsnet/bitcoin-dev:

- [tapscript_c2.cpp L126-L181](https://github.com/shrincsnet/bitcoin-dev/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/fuzz/tapscript_c2.cpp#L126-L181) (the target), [L174-L180](https://github.com/shrincsnet/bitcoin-dev/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/fuzz/tapscript_c2.cpp#L174-L180) (guard, check script, assert), [L57-L67](https://github.com/shrincsnet/bitcoin-dev/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/fuzz/tapscript_c2.cpp#L57-L67) (`Spend`).
- `src/test/fuzz/CMakeLists.txt` L129 adds `tapscript_c2.cpp` to the fuzz build.

Every other file this record relies on has the same blob at 50004e9 as at the hashstone-rest pin (b469e9c9): `src/script/interpreter.cpp` (`49112ff9`), `src/script/script.h` (`9d407e51`), `src/script/script.cpp` (`a23b3433`) and `src/test/large_stack_item_tests.cpp` (`4f3797fb`) (script output). So the front-matter pins show the code the target runs, line for line.

### The mechanism

1. **Input.** The target takes 0 to 12 initial items, the count from the last input byte (L131: one byte, value modulo 13), and, with no initial items, uses every byte before it as the script (L137). A last byte of `0x00` gives no initial items.
2. **No OP_SUCCESS.** L141-154 return early on any `OP_SUCCESSx`. `OP_1` (0x51), `OP_DUP` (0x76), `OP_3DUP` (0x6f) and `OP_TOALTSTACK` (0x6b) are not in `IsOpSuccess` (script.cpp L413-419).
3. **First run.** L157-163 run the script with `EvalScript` on a copy of the stack, `result`, as `TAPSCRIPT_C2`. A 0xc2 leaf has no opcode-count limit (interpreter.cpp L577-582 apply it to BASE and WITNESS_V0 only) and no script-size limit (L555), so scripts of 1,000 to 2,000 opcodes run. The run fails only if stack plus altstack exceeds 1,000 after an opcode (L1332-1335; `MAX_STACK_SIZE` is 1000, script.h L49). L169-171 then assert that the spend gives `SCRIPT_ERR_CLEANSTACK`, `OK` or `EVAL_FALSE` from `result.size()` and the truth of the top item. That matches the interpreter, because `RunWitnessScript` checks the main stack only (L2020-2027). The altstack plays no part so far.
4. **Guard.** L174 returns when `result.size() > 100`. It does not see the altstack, which `EvalScript` does not return.
5. **Check script.** L175 starts the check script with the script itself. L176-178 add, for each item left, from the top: `OP_SIZE`, the size, `OP_EQUALVERIFY`, `OP_SHA256`, the hash, `OP_EQUALVERIFY`. L179 adds `OP_1`. L180 asserts that `Spend(stack, check)` is `SCRIPT_ERR_OK`.
6. **Why the altstack comes back.** `Spend` runs the check script as one leaf, in one `EvalScriptImpl` call on a stack of `SharedStackItem` (L2062-2066). The altstack is a local of that call (L553), so it does not carry over from the first run. But the first part of the check script is the script itself, which rebuilds the same altstack (`OP_TOALTSTACK`, L800-806), and those items stay while the suffix runs.
7. **The count.** `OP_SIZE` keeps its input and pushes one item (L996-1003), and the size push adds another. So with N main-stack and A altstack items left, the suffix peaks at N + A + 2 when N >= 1, and at A + 1 (the final `OP_1`) when N = 0. Each round then removes one item. With the 1,000 limit (L1334), the check fails with `SCRIPT_ERR_STACK_SIZE` exactly when N >= 1 and N + A >= 999, or when N = 0 and A = 1,000. The first run allows N + A up to 1,000, and the guard allows N up to 100.
8. **No other limit.** The suffix has no signature opcode, so the validation weight, which only signature checks spend, plays no part. The 32-byte hash pushes are within every element limit.

### Example inputs

From the model (script output; each input is the script and one last byte `0x00`):

| script | input bytes | first run | N, A | check run peak | result |
|---|---|---|---|---|---|
| 998 x (`OP_1 OP_TOALTSTACK`), then `OP_1` | 1,998 | OK | 1, 998 | 1,001 | assert fails |
| 1,000 x (`OP_1 OP_TOALTSTACK`) | 2,001 | OK (clean-stack error, as L171 expects) | 0, 1,000 | 1,001 | assert fails |
| `OP_1 OP_DUP OP_DUP`, 332 x `OP_3DUP`, 899 x `OP_TOALTSTACK` | 1,235 | OK (clean-stack error, as L171 expects) | 100, 899 | 1,001 | assert fails |
| 997 x (`OP_1 OP_TOALTSTACK`), then `OP_1` | 1,996 | OK | 1, 997 | 1,000 | assert holds |
| 999 x (`OP_1 OP_TOALTSTACK`) | 1,999 | OK | 0, 999 | 1,000 | assert holds |

The 1,235-byte input is the shortest variant tried: `OP_3DUP` builds 999 items in few bytes, and 899 of them move to the altstack, so N = 100 still passes the guard. Over the family k x (`OP_1 OP_TOALTSTACK`) then m x `OP_1` with k + m <= 1,000 and m <= 100 (96,051 pairs), the rule gives 201 failing check runs, and the full model agrees on every sampled pair.

### The pinned helper with the same shape

`Compare` in `src/test/large_stack_item_tests.cpp` (L97-116, at the pin) builds the same check script (L109-113) and expects success (L114), with no item-count guard at all. It uses `BOOST_CHECK_EQUAL`, so a failure there would be a test failure, not an abort. Its callers (L136, L155-157, L200) stay far from 999 items with the check added: `repeated_hashes` peaks at 8 (2 items, three rounds of `OP_2DUP` and two `OP_TOALTSTACK`, L126-135), `truth_values` at 6 (one item, then `OP_IFDUP OP_IFDUP OP_DEPTH`, L156), and `random_scripts` at most 198 (at most 19 initial items, L184, and 59 rounds, L187, none adding more than 3, plus 2). So the pinned helper has the same hazard, but no pinned case reaches it. It is not claimed as a separate defect.

### Severity

Informational, as `claimed_severity` says. The harness, not the interpreter, is wrong: both stacks give the same result, and the failing value is the harness's own expectation. Precedent first (CALIBRATION 5): FND-006024 (accepted), a differential fuzz harness that stops on round 0 on its own wrong expectation, was claimed low and ruled informational, and REV-007311 rated it so because each item "is about the coverage of an optional developer fuzzer". Here too the cost is a fuzz run that stops on a false bug and, until fixed, explores nothing past it. No node, wallet or relay path changes, so no low or medium clause applies.

### Relation to earlier records

- Search: MCP `search` once with a fixed query set, each hit read with MCP `get`, and `duplicate_check` on the question title and on this record's title (duplicate false both times). No record claims this assert.
- FND-190003 (in review, informational) says "feature_tapscript_c2.py and both vector files never run a 0xc2 script at the 1,000-element stack limit". That is a missing-vector claim on other files; this is a wrong assert in a fuzz target. Not a duplicate.
- FND-186731 (in review, informational) is titled "Key length selection unambiguous, future needs prefix" and reads bip-tapscript-c2.md lines 84-89. Another mechanism and file. Not a duplicate.
- FND-193392 (in review) says the differential test "checks no ScriptExecutionData field on success or failure", on the pinned `Compare`. Another gap in the same kind of check; it says nothing about the item count of the check script.
- FND-197992 (awaiting a maintainer decision, informational) is titled "script_interpreter fuzz never uses TAPSCRIPT_C2 stack". 50004e9 adds a target for a 0xc2 stack; this record is about that new target's assert.
- GRV-130211 says the fuzz file "does not exist at the PR 7 pin"; GRV-125573 and GRV-137603 say no fuzz target reaches the 0xc2 stack at b469e9c9. This record agrees: the file exists only at 50004e9.
- GRV-127916 and GRV-126525 give the combined 1,000 limit at L1334. GRV-119800 gives the main-stack-only clean-stack check and the local altstack. GRV-124417 and GRV-120267 describe `Compare` and its callers. This record uses each of them and adds the count of the check script.

### The strongest case against this finding

A fuzzer may take long to build a script of about 1,000 opcodes that ends with 999 or 1,000 items split across both stacks, so a run may never reach the false bug (inferred). But the inputs are small (1,235 to 2,001 bytes), the shortest uses only four distinct opcodes, and seeding or a long campaign makes it more likely, not less. A harness that can abort on valid input also blocks the target's purpose for any corpus that holds one. The fix is one condition.

### Limits

- Nothing was built, run or fuzzed. The target was modelled by item counts in our own script, from a reading of the code.
- Whether libFuzzer's input-size limit admits these inputs in a given run, and how fast mutation finds them, was not settled (inferred).
- The Compare caller bounds are worst cases from the loop limits, not runs.

## Subagent verification

A claude subagent researched and drafted this record, a separate claude session checked every statement against the pin as a clean-room red team and its corrections are applied, and the operator checked the key line citations against the pin.

## Reproduction script

Run with `python3 -I repro.py <clone holding 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2>`. It reads files with `git show` and `git grep`; it builds, runs and fuzzes nothing from the tree.

Output:

```text
fuzz file blob at 50004e9: cd599c31f5457fdf9ceb3d03d3c57dd286a6f003
src/script/interpreter.cpp: same blob as the pin record: True
src/script/script.h: same blob as the pin record: True
src/script/script.cpp: same blob as the pin record: True
src/test/large_stack_item_tests.cpp: same blob as the pin record: True
line checks at 50004e9: 23 of 23 hold 
Compare( lines in large_stack_item_tests.cpp: ['97', '136', '155', '156', '157', '200']
998*(OP_1 OP_TOALTSTACK) OP_1: input 1998 bytes; first run OK, N=1, A=998, peak 999; check run STACK_SIZE, peak 1001
1000*(OP_1 OP_TOALTSTACK): input 2001 bytes; first run OK, N=0, A=1000, peak 1000; check run STACK_SIZE, peak 1001
OP_1 OP_DUP OP_DUP 332*OP_3DUP 899*OP_TOALTSTACK: input 1235 bytes; first run OK, N=100, A=899, peak 999; check run STACK_SIZE, peak 1001
997*(OP_1 OP_TOALTSTACK) OP_1: input 1996 bytes; first run OK, N=1, A=997, peak 998; check run OK, peak 1000
999*(OP_1 OP_TOALTSTACK): input 1999 bytes; first run OK, N=0, A=999, peak 999; check run OK, peak 1000
k*(OP_1 OP_TOALTSTACK)+m*OP_1, k+m<=1000, m<=100: 96051 pairs, rule gives 201 failing check runs, model disagrees on 0 sampled pairs
```

```python
#!/usr/bin/env python3
"""tapscript_c2_shared_stack at 50004e9: line checks, blob identity with the hashstone-rest pin, and a count model.

Stdlib only. Reads files with git show; builds, runs and fuzzes nothing from the tree.
Usage: python3 -I repro.py <clone holding 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2>
"""
import hashlib
import subprocess
import sys

LATER = "50004e9dcfe7e6350e0bea4981dc7e67b986c1a2"
PIN_BLOBS = {  # blobs listed by the hashstone-rest pin record (commit b469e9c9)
    "src/script/interpreter.cpp": "49112ff94aa1f95e4c4afdda35a0b3d1d7162330",
    "src/script/script.h": "9d407e51e512387b7d75fb900999019b4e401f04",
    "src/script/script.cpp": "a23b3433484458fd0d57a14415bee5b0669fd0fb",
    "src/test/large_stack_item_tests.cpp": "4f3797fbca5c7a3d8903924486b6bd93447bdbe3",
}
FUZZ = "src/test/fuzz/tapscript_c2.cpp"
MAX_STACK_SIZE = 1000  # script.h L49

repo = sys.argv[1]


def git(*args):
    return subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True).stdout


print("fuzz file blob at 50004e9:", git("rev-parse", f"{LATER}:{FUZZ}").strip())
for path, blob in PIN_BLOBS.items():
    print(f"{path}: same blob as the pin record: {git('rev-parse', f'{LATER}:{path}').strip() == blob}")

CHECKS = [  # (file, line, short token the line must contain)
    (FUZZ, 131, "ConsumeIntegralInRange<size_t>(0, 12)"),
    (FUZZ, 137, "ConsumeRemainingBytes"),
    (FUZZ, 149, "IsOpSuccess(opcode)"),
    (FUZZ, 162, "SigVersion::TAPSCRIPT_C2"),
    (FUZZ, 171, "Spend(stack, script) == final_stack"),
    (FUZZ, 174, "result.size() > 100"),
    (FUZZ, 175, "check{script}"),
    (FUZZ, 177, "OP_SIZE"),
    (FUZZ, 179, "OP_1"),
    (FUZZ, 180, "Spend(stack, check)"),
    ("src/script/script.h", 49, "MAX_STACK_SIZE = 1000"),
    ("src/script/interpreter.cpp", 553, "altstack;"),
    ("src/script/interpreter.cpp", 577, "sigversion == SigVersion::BASE"),
    ("src/script/interpreter.cpp", 800, "OP_TOALTSTACK"),
    ("src/script/interpreter.cpp", 804, "altstack.push_back"),
    ("src/script/interpreter.cpp", 996, "OP_SIZE"),
    ("src/script/interpreter.cpp", 1002, "stack.push_back"),
    ("src/script/interpreter.cpp", 1334, "stack.size() + altstack.size() > MAX_STACK_SIZE"),
    ("src/script/interpreter.cpp", 1335, "SCRIPT_ERR_STACK_SIZE"),
    ("src/script/interpreter.cpp", 2025, "stack.size() != 1"),
    ("src/test/large_stack_item_tests.cpp", 97, "Compare("),
    ("src/test/large_stack_item_tests.cpp", 109, "check{script}"),
    ("src/test/large_stack_item_tests.cpp", 114, "Spend(stack, check)"),
]
cache, bad = {}, []
for path, n, tok in CHECKS:
    cache.setdefault(path, git("show", f"{LATER}:{path}").split("\n"))
    if tok not in cache[path][n - 1]:
        bad.append((path, n))
print(f"line checks at 50004e9: {len(CHECKS) - len(bad)} of {len(CHECKS)} hold", bad or "")
print("Compare( lines in large_stack_item_tests.cpp:",
      [l.split(":")[2] for l in git("grep", "-n", "Compare(", LATER, "--",
                                     "src/test/large_stack_item_tests.cpp").splitlines()])

# ---- Count model of the target's steps after its reference run (our own code, from a reading) ----
OP_0, OP_1, OP_DUP, OP_3DUP, OP_TOALTSTACK = 0x00, 0x51, 0x76, 0x6F, 0x6B
OP_SIZE, OP_EQUALVERIFY, OP_SHA256 = 0x82, 0x88, 0xA8


def num(n):
    out = bytearray()
    while n:
        out.append(n & 0xFF)
        n >>= 8
    if out and out[-1] & 0x80:
        out.append(0)
    return bytes(out)


def push_int(n):
    return [("op", OP_0)] if n == 0 else [("op", 0x50 + n)] if n <= 16 else [("push", num(n))]


def run(ops):
    st, alt, pk = [], [], 0
    for kind, v in ops:
        if kind == "push":
            st.append(v)
        elif v == OP_0:
            st.append(b"")
        elif 0x51 <= v <= 0x60:
            st.append(num(v - 0x50))
        elif v == OP_DUP:
            st.append(st[-1])
        elif v == OP_3DUP:
            st.extend(st[-3:])
        elif v == OP_TOALTSTACK:
            alt.append(st.pop())
        elif v == OP_SIZE:
            st.append(num(len(st[-1])))
        elif v == OP_SHA256:
            st[-1] = hashlib.sha256(st[-1]).digest()
        elif v == OP_EQUALVERIFY:
            if st.pop() != st.pop():
                return "EQUALVERIFY", st, alt, pk
        pk = max(pk, len(st) + len(alt))
        if len(st) + len(alt) > MAX_STACK_SIZE:  # interpreter.cpp L1334-1335
            return "STACK_SIZE", st, alt, pk
    return "OK", st, alt, pk


def target(script_ops):
    err, result, alt, pk1 = run(script_ops)
    if err != "OK" or len(result) > 100:  # L165-167, L174
        return err, len(result), len(alt), pk1, None, None
    check = list(script_ops)  # L175-179
    for item in reversed(result):
        check += [("op", OP_SIZE)] + push_int(len(item)) + [("op", OP_EQUALVERIFY), ("op", OP_SHA256)]
        check += [("push", hashlib.sha256(item).digest()), ("op", OP_EQUALVERIFY)]
    check += [("op", OP_1)]
    err2, st2, _, pk2 = run(check)
    if err2 == "OK" and len(st2) != 1:
        err2 = "CLEANSTACK"
    return err, len(result), len(alt), pk1, err2, pk2


def ops(seq):
    return [("op", o) for o in seq]


CASES = {
    "998*(OP_1 OP_TOALTSTACK) OP_1": [OP_1, OP_TOALTSTACK] * 998 + [OP_1],
    "1000*(OP_1 OP_TOALTSTACK)": [OP_1, OP_TOALTSTACK] * 1000,
    "OP_1 OP_DUP OP_DUP 332*OP_3DUP 899*OP_TOALTSTACK": [OP_1, OP_DUP, OP_DUP] + [OP_3DUP] * 332 + [OP_TOALTSTACK] * 899,
    "997*(OP_1 OP_TOALTSTACK) OP_1": [OP_1, OP_TOALTSTACK] * 997 + [OP_1],
    "999*(OP_1 OP_TOALTSTACK)": [OP_1, OP_TOALTSTACK] * 999,
}
for name, seq in CASES.items():
    e, n, a, p1, e2, p2 = target(ops(seq))
    # Fuzz input: the script, then one last byte 0x00 for the initial item count (0 % 13 = 0 items; L131).
    print(f"{name}: input {len(seq) + 1} bytes; first run {e}, N={n}, A={a}, peak {p1}; check run {e2}, peak {p2}")

total = fails = mism = 0
for k in range(0, 1001):
    for m in range(0, 101):
        if k + m > 1000:
            continue
        total += 1
        rule = (m >= 1 and k + m >= 999) or (m == 0 and k == 1000)
        fails += rule
        if (k % 37 == 0 or k >= 895) and (m % 7 == 0 or m <= 2 or m >= 98):
            e2 = target(ops([OP_1, OP_TOALTSTACK] * k + [OP_1] * m))[4]
            mism += (e2 != "OK") != rule
print(f"k*(OP_1 OP_TOALTSTACK)+m*OP_1, k+m<=1000, m<=100: {total} pairs, rule gives {fails} failing check runs, "
      f"model disagrees on {mism} sampled pairs")
```
