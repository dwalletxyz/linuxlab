# ₿ Bitcoin — Cryptographic Features

## What is Bitcoin?

Bitcoin (BTC) is the first decentralized cryptocurrency, launched in 2009 by Satoshi Nakamoto.
It uses a Proof-of-Work consensus mechanism and a UTXO (Unspent Transaction Output) model.

---

## Core Cryptographic Primitives

| Primitive | Algorithm | Purpose |
|---|---|---|
| Key generation | secp256k1 ECDSA | Wallet private/public keys |
| Address derivation | SHA-256 + RIPEMD-160 | Compress pubkey to 20 bytes |
| Address encoding | Base58Check | Human-readable, error-detected |
| Transaction signing | ECDSA (RFC 6979) | Authorize spending |
| Block hashing | Double SHA-256 | Proof of work target |
| Merkle tree | Double SHA-256 | Transaction integrity in a block |
| Schnorr signatures | BIP340 (Taproot) | Multi-sig aggregation |
| P2SH / P2WSH | SHA-256 | Redeem script hashing |

---

## Scripts and Demos

| File | Description |
|---|---|
| `btc-address.sh` | Derive a Bitcoin address step by step |
| `btc-tx-sign.sh` | Conceptual transaction signing walkthrough |
| `btc-features.md` | Comprehensive features list |

---

## Quick Commands

```bash
# Generate a secp256k1 private key
openssl ecparam -name secp256k1 -genkey -noout -out btc-key.pem

# View private key hex
openssl ec -in btc-key.pem -text -noout 2>/dev/null | grep -A 4 "priv:"

# SHA-256 of a string (used in block hashing)
echo -n "block header data" | sha256sum

# Double SHA-256 (how Bitcoin hashes transactions)
echo -n "tx data" | sha256sum | awk '{print $1}' | xxd -r -p | sha256sum

# RIPEMD-160 (used in address derivation)
echo -n "pubkey bytes" | openssl dgst -ripemd160
```

---

## Run the Demo

```bash
bash btc-address.sh
bash btc-tx-sign.sh
```
