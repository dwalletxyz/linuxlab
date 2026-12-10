# ₿ Bitcoin — បញ្ជីលក្ខណៈគ្រីបតូពេញលេញ

## ១. Cryptography Key

### ១.១ Elliptic Curve: secp256k1
- សមីការ curve: **y² = x³ + 7**
- Prime field 256-bit: p = 2²⁵⁶ − 2³² − 977
- Private key: integer 256-bit ណាមួយក្នុង [1, n-1]
- Public key: private_key × G (point multiplication, ដំណើរការតែមួយទិស)

### ១.២ Compressed vs Uncompressed Keys
- **Uncompressed**: 65 bytes = prefix `04` + X (32 bytes) + Y (32 bytes)
- **Compressed**: 33 bytes = prefix `02` ឬ `03` + X (32 bytes)
- Wallets ទំនើបប្រើ compressed keys តែប៉ុណ្ណោះ

### ១.៣ ទម្រង់ Private Key
| ទម្រង់ | ការពិពណ៌នា |
|---|---|
| Raw hex | 64 hex chars, 32 bytes |
| WIF | Base58Check encoded, ចាប់ផ្តើមដោយ `5`, `K`, ឬ `L` |
| WIF-compressed | ជាមួយ compression flag, ចាប់ផ្តើម `K` ឬ `L` |

---

## ២. ការទាញ Address

### ២.១ P2PKH Address (Legacy, ចាប់ផ្តើមដោយ `1`)
```
1. Private key → secp256k1 → Public key (33 bytes compressed)
2. SHA-256(public key) = 32 bytes
3. RIPEMD-160(ជំហាន 2) = 20 bytes  [= Hash160]
4. បន្ថែម version byte: 0x00 (mainnet)
5. Double SHA-256 → 4 bytes ដំបូង = checksum
6. Base58Check encode → address (ចាប់ពី 1)
```

### ២.២ P2SH Address (Multisig, ចាប់ផ្តើមដោយ `3`)
```
1. សរសេរ redeem script (ឧ. 2-of-3 multisig)
2. SHA-256(script) → RIPEMD-160 → script hash (20 bytes)
3. Version byte 0x05, checksum, Base58Check encode
```

### ២.៣ Bech32 / SegWit (ចាប់ផ្តើមដោយ `bc1q`)
- BIP173: Bech32 encoding ជាមួយ BCH error detection
- P2WPKH: `bc1q` + witness program 20 bytes
- P2WSH: `bc1q` + witness program 32 bytes

### ២.៤ Taproot (ចាប់ផ្តើមដោយ `bc1p`)
- BIP341: Taproot ជាមួយ Schnorr signatures
- Bech32m encoding

---

## ៣. ការ Sign Transaction

### ៣.១ ECDSA
- `z = SHA256d(tx_sighash)`
- Signature (DER encoded): `(r, s)` — ~71 bytes
- SIGHASH types: ALL, NONE, SINGLE, ANYONECANPAY
- Deterministic k (RFC 6979): ការ nonce ចៃដន្យ → ការ nonce deterministic

### ៣.២ Schnorr Signatures (Taproot, BIP340)
- 64 bytes flat (vs DER ECDSA 71 bytes)
- **Key aggregation**: MuSig2 — n-of-n signing មើលទៅដូច single key
- **Batch verification**: verify signatures ច្រើនក្នុងពេលតែមួយ

---

## ៤. រចនាសម្ព័ន្ធ Block

### ៤.១ Block Header Hashing (Proof of Work)
```
Block Hash = SHA-256(SHA-256(header 80 bytes))
Requirement: hash < target (leading zero bits)
```

### ៤.២ Merkle Tree
- TXIDs ដែល hash double-SHA-256
- Pairs ត្រូវ concatenate និង hash រហូតទៅ root
- Merkle root (32 bytes) ស្ថិតក្នុង block header
- SPV (Simplified Payment Verification) ជាមួយ Merkle proofs

---

## ៥. BIP សំខាន់

| BIP | ចំណងជើង | លក្ខណៈ |
|---|---|---|
| BIP32 | HD Wallets | HMAC-SHA512 key derivation tree |
| BIP39 | Mnemonic phrases | PBKDF2-HMAC-SHA512 |
| BIP141 | SegWit | Witness data |
| BIP340 | Schnorr signatures | 64-byte flat |
| BIP341 | Taproot | Schnorr + MAST |
