# ₿ ស្ថាបត្យកម្មគ្រីបតូ Bitcoin

## Elliptic Curve: secp256k1

Bitcoin ប្រើ curve **secp256k1** ដែលកំណត់ដោយ​: y² = x³ + 7 លើ prime field 256-bit។

- Private key​: ៣២ bytes ចៃដន្យ (integer 256-bit)
- Public key​: ចំណុចលើ curve (compressed = ៣៣ bytes, uncompressed = ៦៥ bytes)
- ការបង្កើត key​: `private_key × G = public_key` (G = generator point, ដំណើរការតែមួយទិស)

```bash
# បង្កើត secp256k1 EC private key
openssl ecparam -name secp256k1 -genkey -noout -out btc-private.pem

# ដក public key
openssl ec -in btc-private.pem -pubout -out btc-public.pem

# មើល bytes នៃ key
openssl ec -in btc-private.pem -text -noout
```

---

## ជំហាននៃការទាញ Bitcoin Address

```
Private Key (256-bit ចៃដន្យ)
        ↓  secp256k1 multiplication
Public Key (compressed 33 bytes)
        ↓  SHA-256
SHA-256 hash
        ↓  RIPEMD-160
Public Key Hash (20 bytes)   ← "Hash160"
        ↓  បន្ថែម version byte (0x00 = mainnet)
Versioned Payload
        ↓  SHA-256 ពីរដង → យក 4 bytes ដំបូង = checksum
Versioned Payload + Checksum (25 bytes)
        ↓  Base58Check encoding
Bitcoin Address  (ចាប់ផ្តើមដោយ 1...)
```

---

## ការ Hash ក្នុង Bitcoin

| ករណីប្រើ | Algorithm |
|---|---|
| Transaction ID (TXID) | SHA-256(SHA-256(tx_bytes)) |
| Block hash | SHA-256(SHA-256(block_header)) |
| Address ពី pubkey | SHA-256 រួច RIPEMD-160 |
| Merkle tree | SHA-256(SHA-256(left + right)) |
| Script hash (P2SH) | SHA-256 រួច RIPEMD-160 |

---

## ữữSignature ឌីជីថល ក្នុង Bitcoin

Bitcoin ប្រើ **ECDSA** (Elliptic Curve Digital Signature Algorithm)​:

១. Hash transaction​: `z = SHA-256(SHA-256(tx))`
២. ជ្រើស nonce ចៃដន្យ `k`
៣. គណនា `R = k × G`, ប្រើ R.x ជា `r`
៤. គណនា `s = k⁻¹(z + r × private_key) mod n`
៥. Signature = `(r, s)`

```bash
# Sign message ជាមួយ EC key
openssl dgst -sha256 -sign btc-private.pem -out sig.der message.txt

# Verify
openssl dgst -sha256 -verify btc-public.pem -signature sig.der message.txt
```

---

## BIP សំខាន់ (ទាក់ទងនឹងគ្រីបតូ)

| BIP | ចំណងជើង | លក្ខណៈ |
|---|---|---|
| BIP32 | HD Wallets | HMAC-SHA512 key derivation |
| BIP39 | Mnemonic phrases | PBKDF2-HMAC-SHA512 |
| BIP340 | Schnorr signatures | 64-byte flat, batch verify |
| BIP341 | Taproot | Schnorr + MAST |
| BIP350 | Bech32m | Taproot encoding |
