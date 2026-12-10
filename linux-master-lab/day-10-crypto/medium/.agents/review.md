# Medium Blockchain Cryptography Lab

This lab provides medium-depth implementations of Bitcoin, Ethereum, and Solana cryptographic primitives derived from *Mastering Bitcoin*, *Mastering Ethereum*, and the Solana documentation. It covers 11 shell scripts and 4 markdown reference files, organized by chain. The cryptographic operations are real (using `openssl` and `pycryptodome`), not toy stand-ins. Three scripts were fully tested by a prior step; all others were smoke-tested and exited with code 0.

**Watch for:**
- All 11 scripts use `#!/bin/bash`, not `#!/usr/bin/env bash`, and none include `set -euo pipefail` — **confirmed** across every script in the medium directory.
- `eip712-sign.sh` applies an extra SHA-256 pass when signing (openssl `dgst -sha256 -sign` hashes the input again), so the actual signed bytes are SHA256(EIP-712 hash) rather than the raw EIP-712 hash. The comment acknowledges this, but the script still produces a structurally incorrect signed output — **confirmed**.
- `hd-wallet.sh` generates a *fresh* secp256k1 key for the compressed pubkey step instead of deriving the master public key from the BIP32 test-vector seed — **confirmed**.
- `keystore.sh` leaves the `ciphertext` and `mac` fields as literal placeholder strings in the JSON output — **confirmed**.

**Verdict**: NEEDS_CHANGES

---

## High-level view

Every script uses `#!/bin/bash` hardcoded rather than `#!/usr/bin/env bash`, and none set `set -euo pipefail`. This means scripts fail silently when any command in a pipeline or subshell exits with an error, and they will break on systems where `bash` is not at `/bin/bash`. The fix is a two-line header change across all 11 scripts.

The Bitcoin section accurately implements BIP39 entropy-to-index chunking, PBKDF2-SHA512 seed derivation (verified against the official test vector), hardened BIP32 child derivation, `hash160`-based address construction for P2PKH/P2SH, and double-SHA256 Merkle tree building with the duplicate-last-leaf rule. The main gap is in `hd-wallet.sh`, which demonstrates a fresh randomly generated keypair for the compressed public key step rather than the master public key computed from the test-vector seed.

The Ethereum section uses `pycryptodome`'s `Cryptodome.Hash.keccak` throughout — keccak256 is correct everywhere, never conflated with `hashlib.sha3_256`. The RLP implementation covers all five rules from the Yellow Paper correctly, including the integer-0-as-empty-string edge case. The EIP-712 script builds the hash correctly (typeHash, domainSeparator, hashStruct, 0x1901 prefix) but then signs `SHA256(hash)` via `openssl dgst -sha256 -sign` rather than the raw 32-byte hash. The keystore script generates a structurally correct JSON but leaves the `ciphertext` and `mac` fields as human-readable placeholder strings, which would confuse learners reading the output.

The Solana section is the strongest part of the lab. Ed25519 sign/verify uses `-rawin` correctly and the Ed25519Program struct format was fixed before testing (`'<BBHHHHHHH'` with 9 unsigned shorts). PDA derivation implements the actual on-curve check using Ed25519 field arithmetic and explicitly disclaims that production code uses `curve25519-dalek`. The SPL Token Mint layout is exactly 82 bytes with correct Borsh `COption` discriminants. The versioned-tx script produces the right `0x80` prefix with compact-u16 encoding and passes its own assertion.

The markdown files are well-written reference material with worked numeric examples (the UTXO transaction example, the EIP-155 v-formula walkthrough, the EIP-2718 type table) and book chapter citations on every file.

---

<details>
<summary>Issues (4)</summary>

1. **Missing `#!/usr/bin/env bash` and `set -euo pipefail`** — All 11 scripts use `#!/bin/bash` and have no error-exit guard. Any failed `openssl` call, missing `python3` import, or empty variable substitution will silently produce wrong output or partial results instead of failing loudly. Replace the shebang with `#!/usr/bin/env bash` and add `set -euo pipefail` on line 2 of every script.

2. **EIP-712 double-hashing in `eip712-sign.sh`** — `openssl dgst -sha256 -sign` applies SHA-256 to its input before ECDSA signing, so the script signs `secp256k1_sign(SHA256(EIP712_hash))` instead of `secp256k1_sign(EIP712_hash)`. The EIP-712 final hash is already 32 bytes; Ethereum wallets sign it directly with no additional digest. The comment in the script acknowledges this but dismisses it. For a lab teaching EIP-712 signing mechanics, the gap between demonstrated and actual behavior is a learning liability. Use `openssl pkeyutl -sign` with `-rawin` to sign the hash file directly, or switch to a Python secp256k1 binding (e.g. `coincurve`).

3. **`hd-wallet.sh` uses a fresh random key for the compressed pubkey step** — Step 3 runs `openssl ecparam ... -genkey` and derives a compressed pubkey from that *new* key rather than from `MASTER_PRIV_HEX`. The printed compressed pubkey is unrelated to the BIP32 test-vector master key shown in steps 1 and 2, breaking the narrative continuity. A learner following the walkthrough will see a master private key and then a compressed pubkey that does not correspond to it. The fix requires either a secp256k1 Python binding to perform the point multiplication, or documenting clearly (at the step heading, not buried in a comment) that the two are disconnected demo fragments.

4. **Keystore JSON placeholder fields in `keystore.sh`** — The output JSON contains `"ciphertext": "placeholder_ciphertext_field"` and `"mac": "placeholder_mac_keccak256(dk[16:32] || ciphertext)"` as literal strings. The script correctly derives the scrypt key and generates the IV, so the missing step is running AES-128-CTR on the private key bytes and computing the HMAC. A learner trying to understand how the keystore MAC protects against tampered ciphertext will not be able to reason from the output. The script should complete the encryption with `pycryptodome`'s `AES` and compute the real MAC, or at minimum add a note in the JSON output itself flagging these as intentional stubs.

</details>

---

<details>
<summary>Details</summary>

## Shebang and error-exit posture

Every script in the `medium/` directory uses `#!/bin/bash` and omits `set -euo pipefail`. The absence of `set -e` means that if `openssl ecparam` or any Python invocation fails (missing dependency, permission error, bad argument), the script continues executing and may print partial or empty output without signaling failure. `set -u` would catch cases like an empty `COMPRESSED_PUB` or `MASTER_PRIV_HEX` being silently passed as an empty argument to Python. `set -o pipefail` matters for the patterns like `openssl ... | xxd -p | tr -d '\n'` used throughout.

The `#!/usr/bin/env bash` form is portable across Linux distributions and macOS (where `bash` may not be at `/bin/bash` or may be version 3.2). The hardcoded path is a low-risk issue on the target platform but inconsistent with best practice.

## EIP-712 signing gap in `eip712-sign.sh`

The hash construction in steps 2–5 is correct: typeHash, domainSeparator, hashStruct, and the final `keccak256(0x1901 || domainSeparator || hashStruct)` are all built properly. The break is at step 6, where the script writes the 32-byte hash to `/tmp/eip712-hash.bin` and then signs it with:

```bash
openssl dgst -sha256 -sign "$DIR/eip712-key.pem" \
  -out "$DIR/eip712-sig.der" /tmp/eip712-hash.bin
```

`openssl dgst -sha256` applies SHA-256 to the file contents before passing to ECDSA, so the signed digest is `SHA256(EIP712_final_hash)`. Real Ethereum wallets and libraries like `eth_account` sign the raw 32-byte hash without an additional digest. The script's own comment says "in production Ethereum wallets sign the 32-byte hash directly (no additional hashing) using secp256k1 lib" — this is accurate, but the script then proceeds to do the double-hash anyway. Because the verification step uses the same `openssl dgst -sha256 -verify` path, the round-trip passes, which masks the discrepancy. The signed bytes are architecturally wrong for EIP-712.

## HD wallet public key break in `hd-wallet.sh`

Steps 1 and 2 correctly use the BIP39 official test vector seed and derive the master private key and chain code via `HMAC-SHA512(key=b'Bitcoin seed', data=seed)`. Step 3 is supposed to show the compressed public key for that master key, but instead runs:

```bash
openssl ecparam -name secp256k1 -genkey -noout -out "$TMP_KEY"
COMPRESSED_PUB=$(openssl ec -in "$TMP_KEY" ...)
```

This generates a brand-new random key unrelated to the test vector. The printout labels it "Demo compressed pubkey" with the master private key still visible two lines above, which is confusing without explanation at the step heading. The root cause is that converting a raw 32-byte private key scalar to a compressed secp256k1 pubkey requires point multiplication on the curve, and the script avoids pulling in a library for that. The disconnect should be called out explicitly in the step heading, not only in a buried Python comment.

## Keystore incomplete encryption in `keystore.sh`

The script derives a 32-byte scrypt key with correct parameters (n=1024 for demo speed, r=8, p=1), generates a random 16-byte IV, and sets up all the keystore JSON structure. It then writes:

```json
"ciphertext": "placeholder_ciphertext_field",
"mac": "placeholder_mac_keccak256(dk[16:32] || ciphertext)"
```

The MAC field for a keystore v3 file is `keccak256(derived_key[16:32] || ciphertext)`. Because the ciphertext placeholder is a string, any learner trying to verify the MAC formula against their own computation will get a different result. `pycryptodome` provides `AES` with CTR mode; completing the encryption takes about 5 lines. Without it, the most security-relevant part of the keystore spec (MAC tamper-detection) is untestable from this script's output.

## keccak256 handling

All five Ethereum scripts import from `Cryptodome.Hash import keccak` and use `keccak.new(digest_bits=256)`. No script uses `hashlib.sha3_256`. The README and inline comments consistently explain the keccak/SHA3 distinction. The top-level README's Notes section explicitly says "All scripts use pycryptodome for real keccak256 (not hashlib.sha3_256)" — a correct and useful callout. The prerequisite table also lists the pycryptodome check command.

## BIP39 word list handling in `bip39-mnemonic.sh`

The script inlines only the first 10 words (indices 0–9) and prints `[index NNN — requires full BIP39 wordlist]` for all higher indices. It then verifies the official BIP39 test vector seed using PBKDF2 against an expected prefix (`5eb00bbd...`), which is a real algorithmic check. The approach correctly avoids embedding the full 2048-word list in the script and links to the canonical source. The test vector verification is confirmed passing per the test-results.

## Test coverage

Three scripts were tested in full with output verification: `merkle-tree.sh`, `abi-encode.sh`, and `ed25519-verify.sh`. Eight others were smoke-tested (exit code 0 and key output checks). No scripts were left untested. The test notes include one confirmed bug fix (the `ed25519-verify.sh` struct format `'<BBHHHHHHH'` with 9 unsigned shorts replacing an earlier signed short). The test results explicitly name the fix that was applied, which is good evidence the fix is in the current code — confirmed by reading the script.

</details>

---

<details>
<summary>File map</summary>

| File | What changed |
|------|-------------|
| `README.md` | Top-level index with prerequisite table, directory structure, learning goals table, and quick-start commands |
| `bitcoin/README.md` | Bitcoin section index with book chapter citations for each script |
| `bitcoin/bip39-mnemonic.sh` | BIP39 entropy-to-word-index algorithm, 10-word inline demo subset, PBKDF2 test vector check |
| `bitcoin/hd-wallet.sh` | HMAC-SHA512 BIP32 master key derivation, hardened child at m/0', BIP44 path explanation |
| `bitcoin/script-types.sh` | P2PKH, P2SH, P2WPKH address construction from secp256k1 keypair |
| `bitcoin/merkle-tree.sh` | Double-SHA256 Merkle tree from 5 TXIDs, duplicate-leaf rule, SPV proof concept |
| `bitcoin/utxo-model.md` | UTXO deep dive with worked 3-input 2-output example, fee calculation, SegWit weight |
| `ethereum/README.md` | Ethereum section index with keccak/SHA3 distinction, book citations |
| `ethereum/keystore.sh` | secp256k1 → keccak256 → EIP-55 → scrypt KDF → keystore JSON (ciphertext/MAC stubs) |
| `ethereum/rlp-encode.sh` | Full 5-rule RLP implementation, legacy tx encoding, EIP-155 signing hash |
| `ethereum/eip712-sign.sh` | EIP-712 typeHash/domainSeparator/hashStruct pipeline, openssl sign/verify (double-hash gap) |
| `ethereum/abi-encode.sh` | Function selector, static ABI encoding (address/uint256), dynamic string encoding |
| `ethereum/tx-structure.md` | Legacy vs EIP-1559 fields, v formula, ecrecover, EIP-2718 typed envelope |
| `solana/README.md` | Solana section index with Ethereum/Solana comparison table |
| `solana/pda-derive.sh` | SHA256 PDA derivation with bump search and Ed25519 on-curve check |
| `solana/spl-token.sh` | 82-byte Mint account Borsh layout, COption discriminants, serialize/deserialize |
| `solana/versioned-tx.sh` | v0 message construction with compact-u16, header, accounts, instructions, ALTs |
| `solana/ed25519-verify.sh` | Ed25519 sign/verify/tamper with openssl -rawin, Ed25519Program instruction layout |

Full diff: `git diff main -- linux-master-lab/day-10-crypto/medium/`

</details>
