# 🔐 Day 10 — Cryptography & Blockchain Lab

## Overview

This module covers classical Linux cryptography tools alongside a deep dive into the cryptographic foundations of three major blockchain networks: **Bitcoin**, **Ethereum**, and **Solana**.

---

## 📁 Directory Structure

```
day-10-crypto/
├── README.md                   ← This file
├── exercise.sh                 ← Interactive exercise checker (10 tasks)
│
├── notes/
│   ├── crypto-basics.md        ← Hashing, encoding, symmetric/asymmetric
│   ├── bitcoin-crypto.md       ← Bitcoin's cryptographic stack
│   ├── ethereum-crypto.md      ← Ethereum keys, addresses, EVM signing
│   └── solana-crypto.md        ← Solana's ed25519 / keypair model
│
├── hashes/
│   ├── hash-demo.sh            ← Live demo: MD5, SHA1, SHA256, SHA512
│   ├── rainbow-table-demo.sh   ← Why salting matters
│   └── sample-hashes.txt       ← Known hashes to identify/crack
│
├── keys/
│   ├── generate-rsa.sh         ← RSA keypair generation with openssl
│   ├── generate-ec.sh          ← EC keypair (secp256k1 — Bitcoin/Ethereum curve)
│   ├── generate-ed25519.sh     ← Ed25519 keypair (Solana curve)
│   └── sign-verify.sh          ← Sign a message, verify signature
│
├── blockchain/
│   ├── bitcoin/
│   │   ├── README.md           ← Bitcoin crypto feature overview
│   │   ├── btc-address.sh      ← Derive a Bitcoin address from a private key
│   │   ├── btc-tx-sign.sh      ← Demonstrate transaction signing concept
│   │   └── btc-features.md     ← Full Bitcoin cryptographic features list
│   │
│   ├── ethereum/
│   │   ├── README.md           ← Ethereum crypto feature overview
│   │   ├── eth-address.sh      ← Derive an Ethereum address (keccak256)
│   │   ├── eth-sign.sh         ← EIP-191 personal_sign demo
│   │   └── eth-features.md     ← Full Ethereum cryptographic features list
│   │
│   └── solana/
│       ├── README.md           ← Solana crypto feature overview
│       ├── sol-keygen.sh       ← Generate a Solana keypair (ed25519)
│       ├── sol-sign.sh         ← Sign a message with ed25519
│       └── sol-features.md     ← Full Solana cryptographic features list
│
├── challenges/
│   ├── challenge-01-hash-crack.sh   ← Crack a salted hash challenge
│   ├── challenge-02-decode.sh       ← Multi-layer encoding decode challenge
│   └── challenge-03-blockchain.sh   ← Identify crypto primitives from blockchain data
│
├── tools/
│   ├── hash-identifier.sh      ← Guess hash type by length/format
│   ├── encode-decode.sh        ← Base64, hex, URL encode/decode toolkit
│   └── crypto-cheatsheet.md    ← Quick reference for all commands
│
└── workspace/                  ← Temporary files created during exercises
```

---

## 🚀 Quick Start

```bash
# Run the interactive exercise (10 graded tasks)
bash exercise.sh

# Explore the blockchain demos
bash blockchain/bitcoin/btc-address.sh
bash blockchain/ethereum/eth-address.sh
bash blockchain/solana/sol-keygen.sh

# Try the challenges
bash challenges/challenge-01-hash-crack.sh
```

---

## 🎯 Learning Goals

| Topic | Commands Covered |
|---|---|
| Hashing | md5sum, sha1sum, sha256sum, sha512sum |
| Encoding | base64, xxd, printf |
| Symmetric crypto | openssl enc |
| Asymmetric crypto | openssl genrsa, openssl ec, openssl genpkey |
| Digital signatures | openssl dgst -sign / -verify |
| Bitcoin | secp256k1, ECDSA, SHA256, RIPEMD160, Base58Check |
| Ethereum | secp256k1, ECDSA, keccak256, EIP-191 |
| Solana | ed25519, Curve25519, base58 keypairs |

---

## 📊 Scoring

Run `bash exercise.sh` to earn up to **10 points** toward your overall lab score.
Score is saved automatically to `progress.json`.
