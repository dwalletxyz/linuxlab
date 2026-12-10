# Ξ Ethereum — បញ្ជីលក្ខណៈគ្រីបតូពេញលេញ

## ១. Cryptography Key

### ១.១ Elliptic Curve: secp256k1
- Curve ដូចគ្នា, key generation ដូចគ្នា ទៅនឹង Bitcoin
- Private key: 32 bytes ចៃដន្យ
- Public key: 64 bytes (uncompressed, មិនមាន prefix 0x04)
- HD wallets: BIP32/BIP44 (path: m/44'/60'/0'/0/index)

### ១.២ ការទាញ Address (ខុសពី Bitcoin)
```
1. Private key → secp256k1 × G → Public key (64 bytes)
2. keccak-256(public key bytes) = 32 bytes
3. យក 20 bytes ចុងក្រោយ → Raw address
4. បន្ថែម 0x → Ethereum address (42 chars)
```

### ១.៣ EIP-55 Checksum Address
- lowercase address → keccak-256 → ប្រើ nibbles ដើម្បីជ្រើស upper/lower case
- ផ្ទៀងផ្ទាត់ built-in typo ដោយគ្មានការផ្លាស់ប្តូរ address value

---

## ២. keccak-256 Hashing

> ⚠️ **keccak-256 ≠ SHA3-256** — Ethereum ប្រើ original Keccak algorithm (padding ខុស)!

| ករណីប្រើ | Input | Output |
|---|---|---|
| Address ពី pubkey | 64-byte uncompressed public key | 32-byte hash → 20 bytes ចុងក្រោយ |
| Transaction hash | RLP-encoded tx | 32-byte tx hash |
| Block hash | RLP-encoded block header | 32-byte block hash |
| Storage slot | abi.encode(key, slot_index) | 32-byte location |
| Event topic | Event signature string | 32-byte topic |
| Function selector | Function signature | 4 bytes ដំបូង |

---

## ៣. ការ Sign Transaction

### ៣.១ Transaction Types
| Type | EIP | លក្ខណៈ |
|---|---|---|
| Legacy (type 0) | pre-EIP2718 | gasPrice |
| type 1 | EIP-2930 | Access lists |
| type 2 | EIP-1559 | maxFeePerGas |
| type 3 | EIP-4844 | Blob data (L2) |

### ៣.២ ដំណើរការ Sign ECDSA
```
1. RLP-encode transaction fields
2. z = keccak-256(rlp_encoded_tx)
3. Sign z ជាមួយ ECDSA
4. Signature = (r, s, v) — 65 bytes
   r = 32 bytes, s = 32 bytes, v = 1 byte
```

---

## ៤. ការ Sign Message

### ៤.១ EIP-191
```
Prefix: "\x19Ethereum Signed Message:\n" + ប្រវែង(message)
Hash:   keccak-256(prefix + message)
```

### ៤.២ EIP-712
```
Final hash = keccak-256("\x19\x01" + domain_separator + struct_hash)
```

---

## ៥. Ethereum 2.0 — PoS

- Validators ប្រើ **BLS12-381** curve (ខុសពី secp256k1)
- Public key: 48 bytes; Signature: 96 bytes
- Signatures ជាច្រើន aggregate ជា signature តែមួយ

---

## ៦. EIP សំខាន់

| EIP | ចំណងជើង | លក្ខណៈ |
|---|---|---|
| EIP-55 | Checksum address | keccak-256 |
| EIP-155 | Replay protection | chainId |
| EIP-191 | Personal sign | Message signing |
| EIP-712 | Typed data sign | Structured data |
| EIP-4337 | Account abstraction | Signature abstraction |
| EIP-4844 | Proto-Danksharding | KZG polynomial commitments |
