# Ξ Ethereum — Cryptographic Features

## What is Ethereum?

Ethereum (ETH) is a decentralized, Turing-complete smart contract platform launched in 2015 by Vitalik Buterin.
Since September 2022 (The Merge), it uses Proof-of-Stake consensus.

---

## Core Cryptographic Primitives

| Primitive | Algorithm | Purpose |
|---|---|---|
| Key generation | secp256k1 ECDSA | Wallet private/public keys |
| Address derivation | keccak-256 | Last 20 bytes of pubkey hash |
| Checksum address | EIP-55 | Mixed-case hex checksum |
| Transaction signing | ECDSA | Authorize transactions |
| Data hashing | keccak-256 | Storage slots, event topics |
| Personal sign | EIP-191 | Sign arbitrary messages |
| Typed data sign | EIP-712 | Structured data signing |
| Validator signing | BLS12-381 | PoS attestation aggregation |

---

## Critical: keccak-256 ≠ SHA3-256

Ethereum uses `keccak-256` — the **original Keccak** algorithm as submitted to the SHA-3 competition.
NIST standardized a **different padding** scheme, making SHA3-256 ≠ keccak-256.

Using SHA3-256 instead of keccak-256 is a common mistake and will produce wrong addresses.

---

## Scripts and Demos

| File | Description |
|---|---|
| `eth-address.sh` | Derive an Ethereum address step by step |
| `eth-sign.sh` | EIP-191 personal_sign demonstration |
| `eth-features.md` | Comprehensive features list |

---

## Quick Commands

```bash
# Generate secp256k1 key (same curve as Bitcoin)
openssl ecparam -name secp256k1 -genkey -noout -out eth-key.pem

# keccak-256 hash (requires python pycryptodome or pysha3)
python3 -c "
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(b'hello')
print(k.hexdigest())
"

# Or with web3.py
python3 -c "from web3 import Web3; print(Web3.keccak(text='hello').hex())"
```

---

## Run the Demos

```bash
bash eth-address.sh
bash eth-sign.sh
```
