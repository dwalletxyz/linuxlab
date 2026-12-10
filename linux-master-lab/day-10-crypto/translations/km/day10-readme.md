# ថ្ងៃទី ១០ — គ្រីបតូ និង Blockchain

---

## ទិដ្ឋភាពទូទៅ

Module នេះគ្របដណ្តប់:
- ឧបករណ៍ Linux cryptography (hashing, encoding, signing)
- Blockchain 3 ប្រភេទ: **Bitcoin**, **Ethereum**, **Solana**

---

## រចនាសម្ព័ន្ធ

```
day-10-crypto/
├── exercise.sh          ← 10 ការងារ, save ពិន្ទុ
├── menu.sh              ← menu ពេញ
├── notes/               ← កំណត់ចំណាំ 4 ឯកសារ
├── hashes/              ← hash demos
├── keys/                ← key generation demos
├── blockchain/
│   ├── bitcoin/         ← Bitcoin scripts + docs
│   ├── ethereum/        ← Ethereum scripts + docs
│   └── solana/          ← Solana scripts + docs
├── challenges/          ← challenge 3 ឯកសារ
├── tools/               ← hash-identifier, encode-decode
└── translations/        ← 6 ភាសា
```

---

## ចាប់ផ្តើម

```bash
# Exercise ប្រចាំថ្ងៃ
bash exercise.sh

# Menu ពេញ
bash menu.sh

# Demo
bash blockchain/bitcoin/btc-address.sh
bash blockchain/ethereum/eth-address.sh
bash blockchain/solana/sol-keygen.sh
```

---

## គោលដៅ

| ប្រធានបទ | ពាក្យបញ្ជា |
|---|---|
| Hashing | md5sum sha256sum sha512sum |
| Encoding | base64 xxd |
| Symmetric | openssl enc |
| Asymmetric | openssl genrsa, ec, genpkey |
| Signing | openssl dgst, pkeyutl |
| Bitcoin | secp256k1, ECDSA, Base58Check |
| Ethereum | keccak256, EIP-191, EIP-712 |
| Solana | ed25519, EdDSA, Base58 |

---

## ពិន្ទុ

- Exercise.sh → 10 points → save to progress.json
- Challenges → practice extra
