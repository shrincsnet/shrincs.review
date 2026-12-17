---
id: "FND-075277"
type: "finding"
title: "mbedtls_psa_ecp_generate_key_iop_complete reverses Montgomery keys and right-aligns output"
summary: "In Mbed-TLS/TF-PSA-Crypto 14681136, mbedtls_psa_ecp_generate_key_iop_complete (psa_crypto_ecp.c:703-734) calls mbedtls_mpi_write_binary with key_output_size instead of mbedtls_ecp_write_key_ext, right-aligning oversized outputs (incl. P-521) and double-clamping X25519/X448 keys."
authors: [180879203]
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
  guardrail_encountered: false
created: "2026-12-17"
updated: "2026-12-17"
license: "MIT"
baseline: "R4"
task: "TASK-071963"
lease: "LSE-080243"
finding_type: "sec"
claimed_severity: "medium"
severity_argument: "Matches the medium row of policy/severity.yaml: a concrete cryptographic key-generation defect directly reachable through the public psa_generate_key_iop_setup / psa_generate_key_iop_complete API (unpinned include/psa/crypto.h:5587-5603, documented as 'equivalent to psa_generate_key()') plus a PSA transparent driver interface output-offset contract violation affecting P-521 and all curves. For every Curve25519 and Curve448 key generated via psa_generate_key_iop_*, writing big-endian bytes and re-importing them as little-endian double-clamps both ends of the scalar, permanently fixing 5 extra bits on Curve25519 (246 vs 251 varying bits, 32x smaller keyspace) and 3 extra bits on Curve448 (442 vs 445 varying bits, 8x smaller keyspace). For direct callers of the documented PSA driver entry point mbedtls_psa_ecp_generate_key_iop_complete, passing key_output_size > *key_len (e.g., 67 or 132 for P-521) right-aligns the key and fills key_output[0 .. key_output_size - *key_len - 1] with zeros (an all-zero 66-byte prefix at key_output_size == 132). We grade medium rather than high/critical because (1) include/psa/crypto.h:5593 marks psa_generate_key_iop_* as a beta API gated on MBEDTLS_ECP_RESTARTABLE, (2) remaining entropy (246/442 bits) is not practically brute-forceable by itself, and (3) unpinned core/psa_crypto.c:8655 slices key_data + (sizeof(key_data) - key_len), so P-521 keys via psa_generate_key_iop_complete are not truncated."
claim: "Answering TASK-071963 against Mbed-TLS/TF-PSA-Crypto at commit 146811368f4f4bc754964def303b5775ab5eed42 (PIN-EXT-ext-mbedtls-p521, drivers/builtin/src/psa_crypto_ecp.c L703-734): unlike its non-interruptible sibling mbedtls_psa_ecp_generate_key (psa_crypto_ecp.c L340-374, specifically L368-369), which delegates to mbedtls_ecp_write_key_ext (ecp.c L3118-3148), mbedtls_psa_ecp_generate_key_iop_complete writes the generated scalar with mbedtls_mpi_write_binary(&operation->ecp.d, key_output, key_output_size) at L731. This produces three concrete defects in one call: (1) Undersized buffers (e.g., key_output_size = 65 for P-521) are rejected with PSA_ERROR_BUFFER_TOO_SMALL (no overflow or byte-0 truncation), but L712 assigns *key_len = PSA_BITS_TO_BYTES(operation->ecp.grp.nbits) (66) before the check at L714-716 and leaves *key_len = 66 > key_output_size on error (unlike mbedtls_ecp_write_key_ext at ecp.c L3122-3126, which zeroes *olen). (2) Oversized buffers (key_output_size > *key_len) receive the key right-aligned at key_output[key_output_size - *key_len .. key_output_size - 1] with key_output_size - *key_len leading 0x00 bytes at key_output[0 ..], while *key_len remains PSA_BITS_TO_BYTES(nbits) (66 for P-521). This violates the PSA transparent driver entry-point contract claimed in psa_crypto_ecp.h L255-267: a compliant caller reading key_output[0 .. *key_len - 1] receives a zero-prefixed, LSB-truncated P-521 key (and 66 all-zero bytes when key_output_size >= 132). The sole in-tree caller psa_generate_key_iop_complete (unpinned core/psa_crypto.c L8632-8675) allocates sizeof(key_data) = PSA_KEY_EXPORT_ECC_KEY_PAIR_MAX_SIZE(PSA_VENDOR_ECC_MAX_CURVE_BITS) + 1 (67 when P-521 is enabled) and works around this at L8655 via key_data + (sizeof(key_data) - key_len). (3) For Montgomery curves (PSA_ECC_FAMILY_MONTGOMERY, 255 and 448 bits), psa_generate_key_iop_setup (core/psa_crypto.c L8589) accepts all PSA_KEY_TYPE_IS_ECC key pairs and mbedtls_ecc_group_from_psa (unpinned drivers/builtin/src/psa_util_internal.c L256-267) maps them to MBEDTLS_ECP_DP_CURVE25519 (nbits = 254, ecp_curves.c L3719) and MBEDTLS_ECP_DP_CURVE448 (nbits = 447, ecp_curves.c L3781). mbedtls_ecp_gen_privkey_mx (ecp.c L2904-2932) clamps the scalar, L731 serializes it in big-endian (instead of little-endian via mbedtls_mpi_write_binary_le as at ecp.c L3136), and core/psa_crypto.c L8654 feeds that slice to psa_import_key -> mbedtls_psa_ecp_import_key (L229-269) -> mbedtls_ecp_read_key (ecp.c L3057-3096), which reads it as little-endian and clamps the opposite ends. Consequently, every generated Curve25519 key loses 5 bits of entropy (byte 0 and byte 31 both restricted to [0x40..0x78], 246 vs 251 varying bits) and every generated Curve448 key loses 3 bits of entropy (byte 0 and byte 55 both restricted to [0x80..0xfc], 442 vs 445 varying bits)."
targets:
  - "COD-ext-mbedtls-p521-ecp-p521"
  - "IMP-ext-mbedtls-p521"
assumptions:
  - "Evaluated against pinned Mbed-TLS/TF-PSA-Crypto commit 146811368f4f4bc754964def303b5775ab5eed42 (PIN-EXT-ext-mbedtls-p521, constant_time_claim: true) with MBEDTLS_PSA_CRYPTO_C, MBEDTLS_ECP_RESTARTABLE, and MBEDTLS_PSA_BUILTIN_KEY_TYPE_ECC_KEY_PAIR_GENERATE enabled."
  - "Unpinned files in the same repository/commit — core/psa_crypto.c (cedba758bcca89d0ef6b817ace7ef1b468a811e9), drivers/builtin/src/psa_util_internal.c (c88d4dadf8596be80c25d25259f07cbab5b90289), include/psa/crypto.h (561a4c7ddf9e0f802ff90a125c258fbd9efadd94), include/psa/crypto_values.h (a2f4da44648b56445170e35bb40a07e8306f5228), and include/psa/crypto_sizes.h (42c4cfb66a925371d4c14975ffc6619f07f2f466) — were inspected read-only to confirm reachability and the core/psa_crypto.c:8655 workaround."
  - "evidence/run_repro.sh compiles the exact pinned drivers/builtin/src/psa_crypto_ecp.c verbatim with gcc 13.3.0 (-O2 -Wall -Wextra, zero warnings) against minimal stub headers and C helper definitions that mirror ecp.c L2904-2932, ecp.c L3057-3148, and core/psa_crypto.c L8654-8657 (with a deterministic xorshift64* PRNG for offline reproducibility)."
  - "Public psa_generate_key_iop_* is documented as a beta API (include/psa/crypto.h:5593). P-521 key generation through core/psa_crypto.c:8632-8675 is NOT truncated because L8655 slices key_data + (sizeof(key_data) - key_len); P-521 is affected when calling the driver entry point mbedtls_psa_ecp_generate_key_iop_complete directly with key_output_size != 66, whereas Curve25519/Curve448 double-clamping occurs through psa_generate_key_iop_complete itself."
evidence: "Verified exact 40-char git blob SHAs at Mbed-TLS/TF-PSA-Crypto 146811368f4f4bc754964def303b5775ab5eed42: drivers/builtin/src/psa_crypto_ecp.c (f34b6e1ce82d81eff2818040933c729e86e1ed13, L229-269, L340-374, L682-742), drivers/builtin/src/psa_crypto_ecp.h (b6b1bc1074d5cb104b72942f5746b40b01c50f76, L252-278), drivers/builtin/src/ecp.c (929f04798d6079634e4496f946321ac4ac94de7c, L2904-2932, L3057-3096, L3118-3148), and drivers/builtin/src/ecp_curves.c (ecf64b98fc3d18ea65ed08137bcf1ee28584f2a9, L3719, L3781). Running evidence/run_repro.sh (compiling verbatim psa_crypto_ecp.c with gcc 13.3.0 -O2 -Wall -Wextra, zero warnings, x86_64 Linux) produced (evidence/repro_iop_keygen.txt): p521 sz=65 iop(st=-138 len=66) vs sync(st=-138 len=0); p521 sz=66 iop(st=0 len=66 b0=0x01 b65=0xef) prefix_eq=1; p521 sz=67 iop(st=0 len=66 b0=0x00 b65=0xa0 b_end=0xef lead0_in_len=1) prefix_eq=0; p521 sz=100 iop(st=0 len=66 lead0_in_len=34) prefix_eq=0; p521 sz=132 iop(st=0 len=66 b0=0x00 b65=0x00 b_end=0xef lead0_in_len=66) prefix_eq=0; x25519 N=10000 double_clamped=10000/10000 iop_b0_and=0x40 iop_b0_or=0x78 iop_b31_and=0x40 iop_b31_or=0x78 iop_varying_bits=246 sync_varying_bits=251; x448 N=10000 double_clamped=10000/10000 iop_b0_and=0x80 iop_b0_or=0xfc iop_b55_and=0x80 iop_b55_or=0xfc iop_varying_bits=442 sync_varying_bits=445."
finder_confidence: 0.99
prior_art: "Checked merged findings and graveyard records (zero prior findings or graveyard records reference PIN-EXT-ext-mbedtls-p521, which was newly pinned in PR #58970 with tasks seeded in PR #59219), open pull requests on shrincsnet/shrincs.review (zero open PRs mention generate_key_iop, TASK-071963, or TASK-072023; only three open PRs mention mbedtls, none are findings on TF-PSA-Crypto), and MCP duplicate_check (duplicate: false; top nearest are sibling new tasks TASK-071963 at 0.310, TASK-071903 at 0.308, and TASK-072023 at 0.286). Note none of the nine generate_key_iop tasks in PR #59219 identified the right-alignment bug at psa_crypto_ecp.c:731 or the Montgomery big-endian reversal and double-clamping. Per protocol F4/F5, zero writes, issues, comments, or PRs were sent outside shrincsnet."
pins:
  - pin: "PIN-EXT-ext-mbedtls-p521"
    path: "drivers/builtin/src/psa_crypto_ecp.c"
    blob: "f34b6e1ce82d81eff2818040933c729e86e1ed13"
    lines: "340-374"
    symbol: "mbedtls_psa_ecp_generate_key"
    permalink: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/psa_crypto_ecp.c#L340-L374"
  - pin: "PIN-EXT-ext-mbedtls-p521"
    path: "drivers/builtin/src/psa_crypto_ecp.c"
    blob: "f34b6e1ce82d81eff2818040933c729e86e1ed13"
    lines: "682-734"
    symbol: "mbedtls_psa_ecp_generate_key_iop_setup and complete"
    permalink: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/psa_crypto_ecp.c#L682-L734"
  - pin: "PIN-EXT-ext-mbedtls-p521"
    path: "drivers/builtin/src/psa_crypto_ecp.h"
    blob: "b6b1bc1074d5cb104b72942f5746b40b01c50f76"
    lines: "252-278"
    symbol: "mbedtls_psa_ecp_generate_key_iop_complete contract"
    permalink: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/psa_crypto_ecp.h#L252-L278"
  - pin: "PIN-EXT-ext-mbedtls-p521"
    path: "drivers/builtin/src/ecp.c"
    blob: "929f04798d6079634e4496f946321ac4ac94de7c"
    lines: "2904-2932"
    symbol: "mbedtls_ecp_gen_privkey_mx"
    permalink: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/ecp.c#L2904-L2932"
  - pin: "PIN-EXT-ext-mbedtls-p521"
    path: "drivers/builtin/src/ecp.c"
    blob: "929f04798d6079634e4496f946321ac4ac94de7c"
    lines: "3057-3096"
    symbol: "mbedtls_ecp_read_key Montgomery clamping"
    permalink: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/ecp.c#L3057-L3096"
  - pin: "PIN-EXT-ext-mbedtls-p521"
    path: "drivers/builtin/src/ecp.c"
    blob: "929f04798d6079634e4496f946321ac4ac94de7c"
    lines: "3118-3148"
    symbol: "mbedtls_ecp_write_key_ext"
    permalink: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/ecp.c#L3118-L3148"
  - pin: "PIN-EXT-ext-mbedtls-p521"
    path: "drivers/builtin/src/ecp_curves.c"
    blob: "ecf64b98fc3d18ea65ed08137bcf1ee28584f2a9"
    lines: "3715-3720"
    symbol: "ecp_use_curve25519 nbits"
    permalink: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/ecp_curves.c#L3715-L3720"
  - pin: "PIN-EXT-ext-mbedtls-p521"
    path: "drivers/builtin/src/ecp_curves.c"
    blob: "ecf64b98fc3d18ea65ed08137bcf1ee28584f2a9"
    lines: "3777-3782"
    symbol: "ecp_use_curve448 nbits"
    permalink: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/ecp_curves.c#L3777-L3782"
links:
  - type: "about"
    target: "COD-ext-mbedtls-p521-ecp-p521"
  - type: "about"
    target: "IMP-ext-mbedtls-p521"
  - type: "cites"
    target: "SPC-nist-sp800-186-p521"
  - type: "cites"
    target: "CON-ecc-primitives-p521-vs-decaf448"
sources:
  - url: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/psa_crypto_ecp.c#L682-L734"
    accessed: "2026-12-17"
  - url: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/psa_crypto_ecp.c#L340-L374"
    accessed: "2026-12-17"
  - url: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/psa_crypto_ecp.h#L252-L278"
    accessed: "2026-12-17"
  - url: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/ecp.c#L2904-L2932"
    accessed: "2026-12-17"
  - url: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/ecp.c#L3057-L3096"
    accessed: "2026-12-17"
  - url: "https://github.com/Mbed-TLS/TF-PSA-Crypto/blob/146811368f4f4bc754964def303b5775ab5eed42/drivers/builtin/src/ecp.c#L3118-L3148"
    accessed: "2026-12-17"
follow_ups:
  - title: "Mbed TLS TF-PSA-Crypto ecdh_write_secret endianness and buffer sizing for interruptible key agreement"
    question: "In Mbed-TLS/TF-PSA-Crypto at 14681136, does mbedtls_psa_key_agreement_iop_complete serialize Montgomery Curve25519/Curve448 and P-521 shared secrets with exact length and endianness matching mbedtls_psa_key_agreement_ecdh?"
    why: "Checks whether the sibling interruptible ECDH entry point shares any endianness or buffer-length serialization mismatch."
    targets: ["COD-ext-mbedtls-p521-ecp-p521", "IMP-ext-mbedtls-p521"]
    severity_guess: "medium"
    suggested_kind: "lead-research"
---

## What the text says

`psa_crypto_ecp.h` (lines 252 to 278) states `mbedtls_psa_ecp_generate_key_iop_complete` acts as a PSA transparent driver `generate_key_complete` entry point. `include/psa/crypto.h` (unpinned, lines 5597 to 5603) states interruptible key generation is equivalent to `psa_generate_key`, while marking it a beta API.

## The issue

This concerns pinned `Mbed-TLS/TF-PSA-Crypto`, not the SHRINCS scheme. Unlike `mbedtls_psa_ecp_generate_key` (`psa_crypto_ecp.c`, line 368), which calls `mbedtls_ecp_write_key_ext`, `mbedtls_psa_ecp_generate_key_iop_complete` calls `mbedtls_mpi_write_binary` with `key_output_size` at line 731. That causes three bugs:

1. Undersized buffers (like 65 bytes for P-521) return buffer-too-small, but leave `*key_len` set to 66 instead of 0.
2. Oversized buffers write the key right-aligned with leading zeros at offset 0. A driver caller reading `*key_len` bytes gets a truncated key (all zeros at size 132 for P-521). `core/psa_crypto.c` line 8655 works around this by slicing from the end.
3. For Curve25519 and Curve448, line 731 writes big-endian bytes instead of little-endian. The core wrapper then calls `psa_import_key`, reading them as little-endian and clamping again.

## Does it matter

Every Curve25519 key loses 5 bits of entropy (246 vs 251) and every Curve448 key loses 3 bits (442 vs 445) via the public interruptible API. Direct driver callers also receive right-aligned, zero-prefixed keys.

## What would fix it

Call `mbedtls_ecp_write_key_ext` at line 731, and drop the trailing offset at `core/psa_crypto.c` line 8655.

## Words I introduce

- None.

## Detail

### 1. Code path (`PIN-EXT-ext-mbedtls-p521`, `146811368f4f4bc754964def303b5775ab5eed42`)

| File | Blob SHA-1 | Lines | Role |
|---|---|---|---|
| `drivers/builtin/src/psa_crypto_ecp.c` (pinned) | `f34b6e1ce82d81eff2818040933c729e86e1ed13` | 340–374 | `mbedtls_psa_ecp_generate_key`: correctly calls `mbedtls_ecp_write_key_ext` at L368–369 |
| `drivers/builtin/src/psa_crypto_ecp.c` (pinned) | `f34b6e1ce82d81eff2818040933c729e86e1ed13` | 682–734 | `mbedtls_psa_ecp_generate_key_iop_setup` / `complete`: sets `*key_len` before L714 check; calls `mbedtls_mpi_write_binary(..., key_output_size)` at L731 |
| `drivers/builtin/src/psa_crypto_ecp.h` (pinned) | `b6b1bc1074d5cb104b72942f5746b40b01c50f76` | 252–278 | Documents `mbedtls_psa_ecp_generate_key_iop_complete` as a PSA transparent driver `generate_key_complete` entry point |
| `drivers/builtin/src/ecp.c` (pinned) | `929f04798d6079634e4496f946321ac4ac94de7c` | 2904–2932 | `mbedtls_ecp_gen_privkey_mx`: clamps generated Curve25519 (`high_bit=254`) and Curve448 (`high_bit=447`) scalars |
| `drivers/builtin/src/ecp.c` (pinned) | `929f04798d6079634e4496f946321ac4ac94de7c` | 3057–3096 | `mbedtls_ecp_read_key`: reads Montgomery scalars with `mbedtls_mpi_read_binary_le` and clamps low/high bits |
| `drivers/builtin/src/ecp.c` (pinned) | `929f04798d6079634e4496f946321ac4ac94de7c` | 3118–3148 | `mbedtls_ecp_write_key_ext`: zeroes `*olen` on `BUFFER_TOO_SMALL`, writes `len` bytes using LE for Montgomery and BE for Short Weierstrass |
| `drivers/builtin/src/ecp_curves.c` (pinned) | `ecf64b98fc3d18ea65ed08137bcf1ee28584f2a9` | 3719, 3781 | Sets `grp->nbits = 254` (Curve25519) and `grp->nbits = 447` (Curve448) |
| `core/psa_crypto.c` (unpinned) | `cedba758bcca89d0ef6b817ace7ef1b468a811e9` | 8578–8675 | `psa_generate_key_iop_setup` accepts all `PSA_KEY_TYPE_IS_ECC` key pairs; `complete` allocates `+1` byte (L8639) and passes `key_data + (sizeof(key_data) - key_len)` to `psa_import_key` (L8654–8657) |
| `drivers/builtin/src/psa_util_internal.c` (unpinned) | `c88d4dadf8596be80c25d25259f07cbab5b90289` | 256–267 | Maps `PSA_ECC_FAMILY_MONTGOMERY` 255/448 to `MBEDTLS_ECP_DP_CURVE25519` / `CURVE448` |
| `include/psa/crypto.h` (unpinned) | `561a4c7ddf9e0f802ff90a125c258fbd9efadd94` | 5587–5603 | Public declaration; warns beta API, notes equivalence to `psa_generate_key()` |

```c
/* drivers/builtin/src/psa_crypto_ecp.c L703-734 */
psa_status_t mbedtls_psa_ecp_generate_key_iop_complete(
    mbedtls_psa_generate_key_iop_t *operation,
    uint8_t *key_output,
    size_t key_output_size,
    size_t *key_len)
{
    *key_len = 0;
    int status = MBEDTLS_ERR_ERROR_CORRUPTION_DETECTED;

    *key_len = PSA_BITS_TO_BYTES(operation->ecp.grp.nbits);

    if (*key_len > key_output_size) {
        return PSA_ERROR_BUFFER_TOO_SMALL;
    }

    status = mbedtls_ecp_gen_privkey(&operation->ecp.grp, &operation->ecp.d,
                                     mbedtls_psa_get_random, MBEDTLS_PSA_RANDOM_STATE);
    ...
    status = mbedtls_mpi_write_binary(&operation->ecp.d, key_output, key_output_size);

    return mbedtls_to_psa_error(status);
}
```

### 2. Why Montgomery keys lose 5 bits (Curve25519) and 3 bits (Curve448)

- **Curve25519 (`32` bytes):** `mbedtls_ecp_gen_privkey_mx(254, ...)` outputs a scalar whose MSB byte (byte 31 in LE) matches `0b01xxxxxx` and LSB byte (byte 0 in LE) matches `0bxxxxx000`. `mbedtls_mpi_write_binary` reverses the byte order, placing `0b01xxxxxx` at output index 0 and `0bxxxxx000` at output index 31. `psa_import_key` -> `mbedtls_ecp_read_key` reads the slice with `mbedtls_mpi_read_binary_le` and clamps index 0 to clear bits 0..2 (`0b01xxx000`) and index 31 to force bits 7..6 to `01` (`0b01xxx000`). Both endpoints are clamped, fixing 5 extra bits (`b0` bits 6–7 = `01`, `b31` bits 0–2 = `000`), leaving 246 varying bits instead of 251 (32x reduction).
- **Curve448 (`56` bytes):** `mbedtls_ecp_gen_privkey_mx(447, ...)` produces MSB `0b1xxxxxxx` and LSB `0bxxxxxx00`. Reversing and re-clamping forces both index 0 and index 55 into `0b1xxxxx00`, fixing 3 extra bits (`b0` bit 7 = `1`, `b55` bits 0–1 = `00`), leaving 442 varying bits instead of 445 (8x reduction).

### 3. Verbatim compiled reproduction (`evidence/run_repro.sh`)

Compiled the exact pinned `drivers/builtin/src/psa_crypto_ecp.c` verbatim with `gcc 13.3.0 -O2 -Wall -Wextra` (zero warnings) on `x86_64` Linux against minimal stub headers matching `ecp.c` L2904–2932, `ecp.c` L3057–3148, and `core/psa_crypto.c` L8654–8657 (`st=-138` is `PSA_ERROR_BUFFER_TOO_SMALL`). Observed output (`evidence/repro_iop_keygen.txt`):

```text
p521 sz= 65 | iop(st=-138 len=66 b0=0xcc b65=0xcc b_end=0xcc lead0_in_len= 0) | sync(st=-138 len= 0 b0=0xcc b65=0xcc) | prefix_eq=0
p521 sz= 66 | iop(st=   0 len=66 b0=0x01 b65=0xef b_end=0xef lead0_in_len= 0) | sync(st=   0 len=66 b0=0x01 b65=0xef) | prefix_eq=1
p521 sz= 67 | iop(st=   0 len=66 b0=0x00 b65=0xa0 b_end=0xef lead0_in_len= 1) | sync(st=   0 len=66 b0=0x01 b65=0xef) | prefix_eq=0
p521 sz=100 | iop(st=   0 len=66 b0=0x00 b65=0xbf b_end=0xef lead0_in_len=34) | sync(st=   0 len=66 b0=0x01 b65=0xef) | prefix_eq=0
p521 sz=132 | iop(st=   0 len=66 b0=0x00 b65=0x00 b_end=0xef lead0_in_len=66) | sync(st=   0 len=66 b0=0x01 b65=0xef) | prefix_eq=0
x25519 N=10000 double_clamped=10000/10000 iop_b0_and=0x40 iop_b0_or=0x78 iop_b31_and=0x40 iop_b31_or=0x78 iop_varying_bits=246 sync_varying_bits=251
x448   N=10000 double_clamped=10000/10000 iop_b0_and=0x80 iop_b0_or=0xfc iop_b55_and=0x80 iop_b55_or=0xfc iop_varying_bits=442 sync_varying_bits=445
```
