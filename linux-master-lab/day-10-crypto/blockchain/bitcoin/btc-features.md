# ₿ Bitcoin — Full Cryptographic Features List

## 1. Key Cryptography

### 1.1 Elliptic Curve: secp256k1
- Curve equation: **y² = x³ + 7** (Weierstrass form)
- 256-bit prime field: p = 2²⁵⁶ − 2³² − 977
- Generator point G has order n (also 256-bit prime)
- Private key: any 256-bit integer in [1, n-1]
- Public key: private_key × G (point multiplication, one-way)

### 1.2 Compressed vs Uncompressed Keys
- **Uncompressed**: 65 bytes = `04` prefix + 32-byte X + 32-byte Y
- **Compressed**: 33 bytes = `02` or `03` prefix + 32-byte X (Y derived)
- Modern wallets always use compressed keys

### 1.3 Private Key Formats
| Format | Description |
|---|---|
| Raw hex | 64 hex characters, 32 bytes |
| WIF (Wallet Import Format) | Base58Check encoded, starts with `5`, `K`, or `L` |
| WIF-compressed | Same with compression flag, starts with `K` or `L` |

---

## 2. Address Derivation

### 2.1 P2PKH Address (Legacy, starts with `1`)
```
1. Private key → secp256k1 → Public key (33 bytes compressed)
2. SHA-256(public key) = 32 bytes
3. RIPEMD-160(step 2) = 20 bytes  [= Hash160 / pubKeyHash]
4. Prepend version byte: 0x00 (mainnet) or 0x6F (testnet)
5. Double SHA-256 of step 4 → first 4 bytes = checksum
6. Append checksum to step 4 (25 bytes total)
7. Base58Check encode → address (26–34 chars, starts with 1)
```

### 2.2 P2SH Address (Multisig, starts with `3`)
```
1. Write a redeem script (e.g., 2-of-3 multisig)
2. SHA-256(redeem script) → RIPEMD-160 → script hash (20 bytes)
3. Prepend version byte: 0x05 (mainnet)
4. Add checksum (double SHA-256), Base58Check encode
```

### 2.3 Bech32 / SegWit (Native SegWit, starts with `bc1q`)
- BIP173: Bech32 encoding with BCH error detection
- P2WPKH: `bc1q` + 20-byte witness program
- P2WSH: `bc1q` + 32-byte witness program
- Character set: `qpzry9x8gf2tvdw0s3jn54khce6mua7l`

### 2.4 Bech32m / Taproot (starts with `bc1p`)
- BIP341/350: Taproot with Schnorr signatures
- Uses tweaked internal public key as 32-byte witness program

---

## 3. Transaction Signing

### 3.1 ECDSA (Classic)
- Signing: `z = SHA256d(tx_sighash)` → ECDSA sign with private key → `(r, s)` pair
- DER encoding: signatures packed as `30 || len || 02 || len(r) || r || 02 || len(s) || s`
- Signature hash types: SIGHASH_ALL, SIGHASH_NONE, SIGHASH_SINGLE, SIGHASH_ANYONECANPAY
- Deterministic k (RFC 6979): eliminates random nonce, prevents k-reuse attacks

### 3.2 Schnorr Signatures (Taproot, BIP340)
- Simpler math: `s = k + H(R || P || m) × d`
- 64 bytes flat (vs 71-byte DER ECDSA)
- **Key aggregation**: MuSig2 allows n-of-n signing where the aggregate key looks like a single key
- **Batch verification**: verify multiple signatures together faster than individually

### 3.3 Taproot (BIP341)
- Combines Schnorr + MAST (Merkelized Alternative Script Trees)
- Happy path: single Schnorr signature (private, looks like P2PK)
- Fallback: reveal script branches from Merkle tree
- Privacy: unused script branches are never revealed on-chain

---

## 4. Block Structure Cryptography

### 4.1 Block Header Hashing (Proof of Work)
```
Block Header (80 bytes):
  - Version (4 bytes)
  - Previous block hash (32 bytes)   ← SHA256d of previous header
  - Merkle root (32 bytes)
  - Timestamp (4 bytes)
  - Bits/Target (4 bytes)
  - Nonce (4 bytes)

Block Hash = SHA-256(SHA-256(header))
Requirement: hash < target (leading zero bits)
```

### 4.2 Merkle Tree
- All transaction IDs (TXIDs) are double-SHA-256 hashed
- Pairs of hashes are concatenated and hashed again, up the tree
- Merkle root (32 bytes) is included in block header
- Allows Simplified Payment Verification (SPV) with Merkle proofs

### 4.3 TXID Calculation
```
TXID = SHA-256(SHA-256(raw_transaction_bytes))
Displayed in little-endian byte order
```

---

## 5. Lightning Network Cryptography

The Lightning Network (layer 2) uses additional cryptographic constructs:

| Feature | Mechanism |
|---|---|
| Payment channels | 2-of-2 multisig + timelocks |
| Revocation | Revocation keys derived via ECDH |
| Onion routing | Sphinx packet format (layered ECDH + ChaCha20-Poly1305) |
| HTLCs | Hash Time Locked Contracts (SHA-256 preimage reveal) |
| Payment proofs | Schnorr / ECDSA receipt signatures |

---

## 6. Bitcoin Improvement Proposals (Crypto-Relevant BIPs)

| BIP | Title | Crypto Feature |
|---|---|---|
| BIP32 | HD Wallets | HMAC-SHA512 key derivation tree |
| BIP39 | Mnemonic phrases | PBKDF2-HMAC-SHA512 from entropy |
| BIP44 | Multi-account wallets | BIP32 derivation path standard |
| BIP141 | SegWit | Witness data, new script types |
| BIP173 | Bech32 encoding | BCH error detection codes |
| BIP340 | Schnorr signatures | 64-byte flat sigs, batch verify |
| BIP341 | Taproot | Schnorr + MAST script tree |
| BIP350 | Bech32m | Updated encoding for Taproot |

---

## 7. HD Wallet Key Derivation (BIP32)

```
Master seed (from BIP39 mnemonic)
        ↓  HMAC-SHA512
Master private key (32 bytes) + Master chain code (32 bytes)
        ↓  Child key derivation
m / purpose' / coin_type' / account' / change / index

Example path for Bitcoin:
m/44'/0'/0'/0/0   ← first receiving address
m/44'/0'/0'/1/0   ← first change address
```

Child key derivation:
- **Normal child**: HMAC-SHA512(parent_pubkey || index)
- **Hardened child**: HMAC-SHA512(0x00 || parent_privkey || index') — cannot derive from pubkey alone
