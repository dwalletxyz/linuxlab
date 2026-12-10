# Fix verification pass — medium blockchain lab (iteration 2)

This pass re-reviews the medium Bitcoin/Ethereum/Solana lab after the coder addressed the four blocking findings from iteration 1 (`.agents/review.md`). No scripts were re-run as suites; the verification is based on reading the changed files plus the full execution evidence in `.agents/test-results-2.md` and `.agents/runs/*.out`. One narrow spot-check was run (the BIP32 master pubkey derivation in `hd-wallet.sh`) because the claimed output warranted independent confirmation; it reproduced the script's result exactly.

**Watch for:**
- Nothing blocking. All four findings are resolved in code and corroborated by recorded execution output.

**Verdict**: APPROVED

---

## High-level view

The error-exit posture is fixed across all 12 scripts (the iteration-1 review said 11; the actual count in the three chain directories is 12, all with `#!/usr/bin/env bash` and `set -euo pipefail` on line 2). The intentionally-failing verifications (tamper tests in `ed25519-verify.sh`, the MAC-rejection capture in `eip712-sign.sh`) are wrapped with `|| true`, and each wrapper is followed by an explicit outcome check that calls `exit 1` on the wrong result.

`eip712-sign.sh` now signs the raw 32-byte EIP-712 final hash with `openssl pkeyutl -sign -rawin` and verifies with `pkeyutl -verify -rawin` against the same hash bytes. The step text explicitly contrasts this with the old `dgst -sha256 -sign` path, which turned the review finding into a teaching point. The recorded run shows the round-trip verifying against the raw hash.

`hd-wallet.sh` step 3 now performs the real secp256k1 scalar multiplication of the BIP32 test-vector master private key in pure Python (double-and-add, since the installed pycryptodome lacks the curve), prints the resulting compressed pubkey and its hash160 fingerprint, and step 4's normal-child m/0 derivation consumes that real pubkey instead of a placeholder. The run output's claimed pubkey `0208456cb2…e88c8a4c8` was independently recomputed from the embedded seed and matches; the run notes also record an openssl cross-check via an RFC5915 PEM reconstruction that returned the identical key.

`keystore.sh` completes the web3 secret-storage v3 pipeline: real AES-128-CTR over the 32-byte private key (key = derived_key[:16], random IV), `mac = keccak256(dk[16:32] || ciphertext)`, real ciphertext and MAC hex in the JSON. New step 6 re-derives the scrypt key, MAC-checks, and decrypts to the original key; step 7 flips one ciphertext byte and shows the MAC rejecting it while the tampered decrypt yields a different key. The ethereum README never contained a stub mention, so no doc change was needed, and its keystore.sh description matches the completed behavior.

<details>
<summary>Issues (1)</summary>

1. **Iteration-1 script count off by one** — the original review and the fix list say 11 scripts; the chain directories contain 12 (4 per chain). All 12 carry the shebang/`set -euo pipefail` fix and all 12 were executed per the test evidence, so nothing is affected; this is a bookkeeping note for future passes, no action required.

</details>

---

<details>
<summary>Details</summary>

## Shebang and error-exit fix

Every script under `bitcoin/`, `ethereum/`, and `solana/` opens with `#!/usr/bin/env bash` followed by `set -euo pipefail`. The two places where a non-zero exit is expected are handled correctly rather than blanket-suppressed: `ed25519-verify.sh` captures the tampered-message verify into a variable with `|| true` and then prints the expected failure, and `eip712-sign.sh` does the same for its verify, then greps the captured output for the success string and `exit 1`s if absent. The successful paths are unwrapped, so a real openssl or python failure now aborts the script. The recorded runs show all 12 scripts exiting 0 under the new strictness without spurious aborts.

## EIP-712 raw-hash signing

Step 6 signs `/tmp/eip712-hash.bin` (the 32-byte `keccak256(0x1901 || domainSeparator || hashStruct)`) using `openssl pkeyutl -sign -rawin`, which signs the input bytes without an additional digest. Step 7 extracts the public key to PEM and verifies with `pkeyutl -verify -rawin` against the same file, so the signed bytes are exactly the EIP-712 digest, matching wallet behavior. The output text calls out the old double-hash path as wrong for EIP-712, which directly addresses the finding's concern about the gap being acknowledged but not fixed. The recorded run (`ethereum_eip712-sign.sh.out`) ends with "Signature verified against the raw EIP-712 hash!". The fixed `/tmp` path is a pre-existing pattern carried over unchanged and out of scope for this pass.

## HD wallet real pubkey derivation

The script embeds the official BIP39 "abandon × 11 + about" seed, derives the BIP32 master private key via HMAC-SHA512 with key `Bitcoin seed`, and step 3 performs the actual point multiplication `priv * G` on secp256k1 using a small double-and-add implementation with modular inverses via `pow(..., -1, P)`. It prints the compressed 33-byte pubkey and its hash160 (the BIP32 extended-key fingerprint), then passes the real pubkey into step 4's normal-child derivation so `data = compressed_pubkey || index` uses genuine parent-key bytes. Spot-check: recomputing the master key and pubkey from the embedded seed independently reproduces the run output exactly (`ce200fc5…` priv, `0208456cb247fa452d3e5d5264dfb77802049d23b52ea6c230e932f19e88c8a4c8` compressed pub), and the test notes record an independent openssl cross-check with the same result. The narrative is now continuous from seed to children, the exact gap the original finding flagged.

## Keystore real encryption and MAC

`keystore.sh` now encrypts the 32-byte private key with AES-128-CTR using the first 16 bytes of the scrypt-derived key and a random 16-byte IV, computes `mac = keccak256(derived_key[16:32] || ciphertext)` with `Cryptodome.Hash.keccak`, and emits the full v3 JSON with real ciphertext/MAC hex. Step 6 re-derives the key from the passphrase, confirms the MAC matches, and decrypts to the original private key. Step 7 flips one bit of `ciphertext[5]`, shows the MAC rejecting it, and shows the tampered decrypt producing a different key — the exact tamper-detection lesson the original finding asked for. The recorded output (`ethereum_keystore.sh.out`) shows all three outcomes. The ethereum README's script description ("secp256k1 key → keccak256 → EIP-55 address → scrypt KDF → keystore JSON") contains no stub reference, consistent with the completed behavior; the prior "stub" wording existed only in the iteration-1 review's own file map, not in the README, so no doc edit was required.

## Test evidence

All 12 scripts were executed by the coder with full captured outputs in `.agents/runs/` and results summarized in `.agents/test-results-2.md`: every script exit 0, with the EIP-712 raw-hash verify, keystore MAC round-trip and tamper rejection, and hd-wallet real-pubkey outputs all present in the captured text. The outputs are consistent with the current file contents.

</details>

<details>
<summary>File map</summary>

| File | Verification focus |
|------|--------------------|
| All 12 `*.sh` under `bitcoin/`, `ethereum/`, `solana/` | `#!/usr/bin/env bash` + `set -euo pipefail` headers; expected-failure commands wrapped with explicit outcome checks |
| `ethereum/eip712-sign.sh` | Signing switched to `pkeyutl -sign -rawin` on the raw 32-byte hash; verify on same bytes; teaching note on the old double-hash path |
| `bitcoin/hd-wallet.sh` | Real secp256k1 point multiplication for master compressed pubkey; fingerprint; real-pubkey-based m/0 derivation |
| `ethereum/keystore.sh` | Real AES-128-CTR encryption, keccak256 MAC, decrypt/verify step, single-byte tamper rejection step |
| `.agents/test-results-2.md`, `.agents/runs/*.out` | Execution evidence for all 12 scripts |

Full change set: `git diff` against base in the medium lab directory.
</details>
