# Bitcoin — ស្ថាបត្យកម្មគ្រីបតូ

---

## Elliptic Curve: secp256k1

**សមីការ:** y² = x³ + 7

| លក្ខណៈ | ព័ត៌មាន |
|---|---|
| Field | 256-bit prime |
| Private key | 32 bytes ចៃដន្យ |
| Public key compressed | 33 bytes |
| Public key uncompressed | 65 bytes |
| ការបង្កើត | private × G = public (one-way) |

```bash
openssl ecparam -name secp256k1 -genkey -noout -out btc-priv.pem
openssl ec -in btc-priv.pem -pubout -out btc-pub.pem
openssl ec -in btc-priv.pem -text -noout
```

---

## ជំហាន: ទាញ Bitcoin Address

```
Private Key (256-bit)
    ↓  secp256k1 × G
Public Key (33 bytes compressed)
    ↓  SHA-256
SHA-256 hash (32 bytes)
    ↓  RIPEMD-160
Hash160 (20 bytes)
    ↓  + version 0x00 + checksum (4 bytes)
25 bytes payload
    ↓  Base58Check encode
Bitcoin Address (ចាប់ 1...)
```

---

## Hash ក្នុង Bitcoin

| ករណីប្រើ | Algorithm |
|---|---|
| Transaction ID | SHA-256(SHA-256(tx)) |
| Block hash | SHA-256(SHA-256(header)) |
| Address | SHA-256 → RIPEMD-160 |
| Merkle tree | SHA-256(SHA-256(L + R)) |

---

## Signature: ECDSA

```
z = SHA-256(SHA-256(tx))
sign(z, private_key) → (r, s) DER ~71 bytes
```

**Deterministic k** (RFC 6979) — គ្មាន random nonce

```bash
openssl dgst -sha256 -sign btc-priv.pem -out sig.der msg.txt
openssl dgst -sha256 -verify btc-pub.pem -signature sig.der msg.txt
```

---

## Schnorr / Taproot (BIP340/BIP341)

- Signature **64 bytes** (flat, vs DER 71 bytes)
- Key aggregation: MuSig2
- Batch verification

---

## BIP សំខាន់

| BIP | លក្ខណៈ |
|---|---|
| BIP32 | HD Wallet — HMAC-SHA512 |
| BIP39 | Mnemonic — PBKDF2-HMAC-SHA512 |
| BIP340 | Schnorr 64-byte |
| BIP341 | Taproot: Schnorr + MAST |
