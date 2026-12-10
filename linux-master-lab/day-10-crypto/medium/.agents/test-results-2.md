# Medium Lab — Test Results (Iteration 2, Review-Fix Verification)

Fixes applied for the four findings in `.agents/review.md` (first iteration, no
`review-2.json` existed at fix time):

1. **Shebang + `set -euo pipefail`** on every `.sh` script in `bitcoin/`,
   `ethereum/`, `solana/` (12 scripts; review counted 11). Expected-failure
   commands (tamper-detection verifies) wrapped with `|| true` and commented.
2. **EIP-712 double-hashing** in `ethereum/eip712-sign.sh`: signing switched
   from `openssl dgst -sha256 -sign` (which pre-hashes) to
   `openssl pkeyutl -sign -rawin` on the 32-byte final hash; verification
   likewise uses `pkeyutl -verify -rawin` against the same raw hash. The signed
   bytes are the raw EIP-712 final hash, no extra digest. Comments updated.
3. **`bitcoin/hd-wallet.sh` compressed pubkey**: step 3 now computes the real
   secp256k1 point multiplication (pure-Python double-and-add, ~15 lines;
   pycryptodome on this machine has no secp256k1 curve) of the BIP32 test-vector
   master private key, prints the compressed pubkey `02/03 || x`, and its
   hash160 (BIP32 fingerprint). Step 4's normal-child m/0 derivation now uses
   that real pubkey instead of a formula-only placeholder. The pubkey was
   independently cross-checked against openssl by reconstructing a
   RFC5915 ECPrivateKey PEM from the same scalar: openssl returns the identical
   compressed pubkey `0208456cb2...e88c8a4c8`.
4. **`ethereum/keystore.sh` real encryption**: AES-128-CTR
   (`Cryptodome.Cipher.AES` + `Cryptodome.Util.Counter`, key = derived_key[:16],
   generated IV) over the 32-byte private key; `mac = keccak256(dk[16:32] ||
   ciphertext)` via `Cryptodome.Hash.keccak`. JSON now contains real
   ciphertext and MAC hex. New step 6 re-derives the key from the passphrase,
   MAC-checks, and decrypts (recovered key matches). New step 7 flips one
   ciphertext byte and shows the MAC rejects it (wrapped for `set -e`).
   `ethereum/README.md` contains no stub references, so no doc change needed.

## What was run

Every script in the medium lab was executed with `bash <script>` and its full
output captured (`.agents/runs/<chain>_<name>.sh.out`). Environment:
OpenSSL 3.6.5, python3 with pycryptodome (`Cryptodome` namespace).

| Script | Exit | Result | Key checks |
|---|---|---|---|
| `bitcoin/bip39-mnemonic.sh` | 0 | PASS | word indices + PBKDF2 test vector check in output |
| `bitcoin/hd-wallet.sh` | 0 | PASS | master priv → real compressed pubkey `0208456cb247fa452d3e5d5264dfb77802049d23b52ea6c230e932f19e88c8a4c8` (matches openssl cross-check) → hash160 fingerprint → hardened m/0' child + normal m/0 child derived from that pubkey |
| `bitcoin/merkle-tree.sh` | 0 | PASS | double-SHA256 Merkle levels print, no set -e breakage |
| `bitcoin/script-types.sh` | 0 | PASS | P2PKH/P2SH/P2WPKH address construction, openssl calls all succeed |
| `ethereum/abi-encode.sh` | 0 | PASS | selector + static/dynamic ABI encoding |
| `ethereum/eip712-sign.sh` | 0 | PASS | typeHash/domainSeparator/hashStruct/0x1901 built; `pkeyutl -sign -rawin` signs raw 32-byte hash; `pkeyutl -verify -rawin` → "Signature Verified Successfully" against the SAME raw hash; "✅ Signature verified against the raw EIP-712 hash!" |
| `ethereum/keystore.sh` | 0 | PASS | real ciphertext `963d…d71d` + MAC hex in JSON; step 6 MAC ✅ match and recovered private key matches original; step 7 single-byte tamper → "✅ REJECTED — keystore MAC catches single-byte tampering"; tampered decrypt yields a *different* key, as expected |
| `ethereum/rlp-encode.sh` | 0 | PASS | 5-rule RLP, EIP-155 signing hash |
| `solana/ed25519-verify.sh` | 0 | PASS | sign `-rawin` OK; verify "✅ Signature Verified Successfully"; tamper (50→51 SOL) → "✅ Signature Verification Failure (tampered message correctly rejected)" — the expected-failure verify is wrapped with `|| true` so set -e does not kill the demo |
| `solana/pda-derive.sh` | 0 | PASS | PDA bump search + on-curve check |
| `solana/spl-token.sh` | 0 | PASS | 82-byte Mint Borsh layout, ed25519 mint authority |
| `solana/versioned-tx.sh` | 0 | PASS | 0x80 versioned prefix, compact-u16, internal assertion passes |

## Result

**12/12 scripts pass (exit 0, no set -euo pipefail breakage).** All four review
findings fixed and verified by execution. Raw outputs are in
`.agents/runs/` for the reviewer to inspect.
