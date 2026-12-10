# Ethereum — ស្ថាបត្យកម្មគ្រីបតូ

---

## Elliptic Curve: secp256k1 (ដូច Bitcoin)

Ethereum ប្រើ curve ដូចគ្នា ប៉ុន្តែទាញ address ខុសគ្នា។

---

## ជំហាន: ទាញ Ethereum Address

```
Private Key (256-bit)
    ↓  secp256k1 × G
Public Key (64 bytes, គ្មាន prefix 0x04)
    ↓  keccak-256
Hash 32 bytes
    ↓  យក 20 bytes ចុងក្រោយ
Raw address (20 bytes)
    ↓  បន្ថែម 0x
Ethereum Address (0x + 40 hex)
```

> **សំខាន់:** keccak-256 ≠ SHA3-256 (padding ខុស → លទ្ធផលខុស!)

---

## Hash ក្នុង Ethereum

| ករណីប្រើ | Algorithm |
|---|---|
| Address ពី pubkey | keccak-256(64B pubkey) |
| Transaction hash | keccak-256(RLP tx) |
| Block hash | keccak-256(RLP header) |
| Storage slot | keccak-256(key ++ slot) |
| Event topic | keccak-256(event sig) |
| Function selector | keccak-256(fn sig) → 4 bytes |

```bash
python3 -c "
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(b'hello')
print(k.hexdigest())
"
```

---

## EIP-55: Checksum Address

lowercase address → keccak-256 → nibble ≥ 8 → uppercase

---

## EIP-191: Personal Sign

```
prefix = "\x19Ethereum Signed Message:\n" + len(msg)
hash   = keccak-256(prefix + message)
sig    = ECDSA(hash, private_key) → (r, s, v) = 65 bytes
```

**v** = 27 ឬ 28 (recovery byte)

---

## EIP-712: Typed Data Sign

```
hash = keccak-256("\x19\x01" + domain_sep + struct_hash)
```

ប្រើក្នុង DeFi, NFT, DEX

---

## Transaction Types

| Type | EIP | លក្ខណៈ |
|---|---|---|
| Legacy | — | gasPrice |
| Type 1 | EIP-2930 | access list |
| Type 2 | EIP-1559 | maxFeePerGas |
| Type 3 | EIP-4844 | blob data |

---

## Ethereum 2.0 — PoS

Validators ប្រើ **BLS12-381** (ខុសពី secp256k1):
- Public key: 48 bytes
- Signature: 96 bytes
- Aggregate hundreds → ONE signature
