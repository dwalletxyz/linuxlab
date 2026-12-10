# Ξ ស្ថាបត្យកម្មគ្រីបតូ Ethereum

## Elliptic Curve: secp256k1 (ដូច Bitcoin)

Ethereum ប្រើ **curve ដូចគ្នា** ទៅនឹង Bitcoin (secp256k1) ប៉ុន្តែទាញ address ខុសគ្នា។

```bash
# បង្កើត EC key សម្រាប់ Ethereum
openssl ecparam -name secp256k1 -genkey -noout -out eth-private.pem
openssl ec -in eth-private.pem -pubout -out eth-public.pem
```

---

## ជំហាននៃការទាញ Ethereum Address

```
Private Key (256-bit ចៃដន្យ)
        ↓  secp256k1 multiplication
Public Key ដោយមិន compress (64 bytes, មិនមាន prefix 0x04)
        ↓  keccak-256 (មិនមែន SHA3-256!)
keccak-256 hash (32 bytes)
        ↓  យក 20 bytes ចុងក្រោយ
Raw Address (20 bytes)
        ↓  បន្ថែម prefix 0x
Ethereum Address  (0x + 40 តួ hex)
```

> ⚠️ សំខាន់​: Ethereum ប្រើ **keccak-256** ដែលខុសពី SHA3-256 (ការ padding ខុសគ្នា)!

---

## ការ Hash ក្នុង Ethereum

| ករណីប្រើ | Algorithm |
|---|---|
| Address ពី pubkey | keccak-256 នៃ pubkey bytes |
| Transaction hash | keccak-256 នៃ RLP-encoded tx |
| Block hash | keccak-256 នៃ RLP-encoded header |
| Storage slot | keccak-256(mapping key ++ slot) |
| Event topic | keccak-256 នៃ event signature |

---

## EIP-191​: Personal Sign

នៅពេល dApp សុំអោយ "Sign Message" វាប្រើ EIP-191​:
```
Prefix: "\x19Ethereum Signed Message:\n" + ប្រវែង(message)
Hash:   keccak-256(prefix + message)
Sign:   ECDSA(hash, private_key) → (r, s, v)
```
Prefix ការពារ​ transaction ពីការត្រូវចុះហត្ថលេខាជា message។

---

## EIP-712​: ការ Sign ទិន្នន័យមានរចនាសម្ព័ន្ធ

```
Signature = ECDSA(keccak-256("\x19\x01" + domain_separator + struct_hash))
```
ប្រើយ៉ាងទូលំទូលាយក្នុង DeFi, NFT marketplace, DEX。

---

## Ethereum 2.0 — Proof of Stake

ចាប់ពី The Merge (ខែកញ្ញា ២០២២) Ethereum ប្រើ **BLS12-381** signatures សម្រាប់ validators​:
- Public key​: ៤៨ bytes
- Signature​: ៩៦ bytes
- Signatures រាប់រយអាច aggregate ជា signature តែមួយ
