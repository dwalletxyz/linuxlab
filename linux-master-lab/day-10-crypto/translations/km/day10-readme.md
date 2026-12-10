# 🔐 ថ្ងៃទី ១០ — ห้อง Lab គ្រីបតូ និង Blockchain

## ទិដ្ឋភាពទូទៅ

Module នេះគ្របដណ្តប់ឧបករណ៍គ្រីបតូ Linux បែបបុរាណ រួមជាមួយការស្វែងយល់ស៊ីជម្រៅ
អំពីមូលដ្ឋានគ្រឹះគ្រីបតូនៃ blockchain networks ធំៗបី​: **Bitcoin**, **Ethereum**, និង **Solana**។

---

## 📁 រចនាសម្ព័ន្ធ

```
day-10-crypto/
├── README.md                   ← ឯកសារនេះ
├── exercise.sh                 ← ការត្រួតពិនិត្យ (១០ ការងារ)
├── notes/                      ← កំណត់ចំណាំ
├── hashes/                     ← Demo hash
├── keys/                       ← ការបង្កើត key
├── blockchain/
│   ├── bitcoin/                ← Bitcoin scripts & docs
│   ├── ethereum/               ← Ethereum scripts & docs
│   └── solana/                 ← Solana scripts & docs
├── challenges/                 ← CTF challenges ៣
├── tools/                      ← ឧបករណ៍ (hash identifier, encode/decode)
└── translations/               ← ការបកប្រែ ៦ ភាសា
```

---

## 🚀 ចាប់ផ្តើមរហ័ស

```bash
# Exercise (១០ ការងារ, រក្សាទុកពិន្ទុ)
bash exercise.sh

# Menu ពេញលេញ
bash menu.sh

# Demo Blockchain
bash blockchain/bitcoin/btc-address.sh
bash blockchain/ethereum/eth-address.sh
bash blockchain/solana/sol-keygen.sh
```

---

## 🎯 គោលដៅសិក្សា

| ប្រធានបទ | ពាក្យបញ្ជា |
|---|---|
| Hashing | md5sum, sha1sum, sha256sum, sha512sum |
| Encoding | base64, xxd, printf |
| Symmetric crypto | openssl enc |
| Asymmetric crypto | openssl genrsa, openssl ec, openssl genpkey |
| Digital signatures | openssl dgst -sign / -verify |
| Bitcoin | secp256k1, ECDSA, SHA256, RIPEMD160, Base58Check |
| Ethereum | secp256k1, ECDSA, keccak256, EIP-191 |
| Solana | ed25519, Curve25519, base58 keypairs |
