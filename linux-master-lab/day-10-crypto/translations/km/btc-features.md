# Bitcoin — បញ្ជីលក្ខណៈគ្រីបតូ

---

## Key

**secp256k1:** y² = x³ + 7 លើ prime field 256-bit

| ទម្រង់ | ទំហំ | ព័ត៌មាន |
|---|---|---|
| Private key | 32 bytes | integer ចៃដន្យ |
| Public (compressed) | 33 bytes | 02/03 + X |
| Public (uncompressed) | 65 bytes | 04 + X + Y |
| WIF | 51 chars | Base58Check |

---

## Address Types

| Type | Prefix | Hash |
|---|---|---|
| P2PKH (Legacy) | 1... | SHA-256 → RIPEMD-160 |
| P2SH (Multisig) | 3... | script → SHA-256 → RIPEMD-160 |
| P2WPKH (SegWit) | bc1q... | Bech32 |
| P2TR (Taproot) | bc1p... | Bech32m |

**P2PKH ជំហាន:**
```
pubkey → SHA-256 → RIPEMD-160 (20B)
       → + 0x00 version
       → + double-SHA256 checksum (4B)
       → Base58Check → address
```

---

## Signature

**ECDSA:**
```
z = SHA256(SHA256(tx))
sign(z, privkey) → (r, s) DER ~71 bytes
deterministic k via RFC 6979
```

**Schnorr (BIP340/Taproot):**
```
sign → 64 bytes flat
supports: key aggregation (MuSig2), batch verify
```

---

## Block Hashing (Proof of Work)

```
Block Hash = SHA-256(SHA-256(80-byte header))
Requirement: hash < difficulty target
```

---

## Merkle Tree

```
TXID_1  TXID_2  TXID_3  TXID_4
  └──────┘          └──────┘
  hash(1+2)       hash(3+4)
       └──────────────┘
           Merkle Root
```
ប្រើ SHA-256(SHA-256(left + right)) នៅគ្រប់កម្រិត

---

## HD Wallet (BIP32/BIP39)

```
Mnemonic (BIP39)
    ↓  PBKDF2-HMAC-SHA512
Master seed
    ↓  HMAC-SHA512
Master key + chain code
    ↓  child derivation
m/44'/0'/0'/0/0  (first Bitcoin address)
```

---

## BIP Reference

| BIP | លក្ខណៈ |
|---|---|
| BIP32 | HMAC-SHA512 HD keys |
| BIP39 | PBKDF2 mnemonic |
| BIP340 | Schnorr 64B |
| BIP341 | Taproot: Schnorr + MAST |
| BIP350 | Bech32m Taproot encoding |
