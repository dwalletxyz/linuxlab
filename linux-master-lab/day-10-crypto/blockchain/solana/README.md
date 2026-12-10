# ◎ Solana — Cryptographic Features

## What is Solana?

Solana (SOL) is a high-performance blockchain launched in 2020 by Anatoly Yakovenko.
It achieves high throughput through Proof of History (PoH) combined with Proof of Stake (PoS).

---

## Core Cryptographic Primitives

| Primitive | Algorithm | Purpose |
|---|---|---|
| Key generation | Ed25519 (Curve25519) | Wallet keypairs |
| Address format | Base58(public key) | Human-readable address |
| Transaction signing | EdDSA | Authorize transactions |
| Program Derived Addresses | SHA-256 (off-curve) | Deterministic program accounts |
| Block hashing | SHA-256 | Ledger integrity |
| Proof of History | SHA-256 (sequential VDF) | Verifiable delay function |
| SPL Token accounts | PDA derivation | Token account locations |

---

## Why Ed25519 Instead of secp256k1?

| Property | secp256k1 (BTC/ETH) | Ed25519 (Solana) |
|---|---|---|
| Signature size | ~71 bytes (DER) | 64 bytes (fixed) |
| Signing speed | Slower | ~2–4x faster |
| Deterministic | Optional (RFC 6979) | Always deterministic |
| Batch verify | No | Yes (very efficient) |
| Timing attacks | Vulnerable without mitigations | Resistant by design |

---

## Scripts and Demos

| File | Description |
|---|---|
| `sol-keygen.sh` | Generate Solana keypair (Ed25519) |
| `sol-sign.sh` | Sign and verify a message with Ed25519 |
| `sol-features.md` | Comprehensive features list |

---

## Quick Commands

```bash
# Generate Ed25519 keypair with OpenSSL
openssl genpkey -algorithm ed25519 -out sol-priv.pem
openssl pkey -in sol-priv.pem -pubout -out sol-pub.pem

# Sign
openssl pkeyutl -sign -inkey sol-priv.pem -out sig.bin -rawin -in message.txt

# Verify
openssl pkeyutl -verify -pubin -inkey sol-pub.pem -sigfile sig.bin -rawin -in message.txt

# If solana CLI is installed
solana-keygen new --outfile keypair.json
solana-keygen pubkey keypair.json
```

---

## Run the Demos

```bash
bash sol-keygen.sh
bash sol-sign.sh
```
