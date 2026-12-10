# 🔐 Hari 10 — Lab Kriptografi & Blockchain

## Gambaran Umum

Modul ini mencakup alat kriptografi Linux klasik sekaligus pendalaman fondasi kriptografi dari tiga jaringan blockchain utama: **Bitcoin**, **Ethereum**, dan **Solana**.

---

## 📁 Struktur Direktori

```
day-10-crypto/
├── README.md                   ← File ini
├── exercise.sh                 ← Pemeriksa latihan (10 tugas)
├── notes/                      ← Catatan referensi
├── hashes/                     ← Demo algoritma hash
├── keys/                       ← Pembuatan keypair
├── blockchain/
│   ├── bitcoin/                ← Script & dok Bitcoin
│   ├── ethereum/               ← Script & dok Ethereum
│   └── solana/                 ← Script & dok Solana
├── challenges/                 ← 3 tantangan CTF
├── tools/                      ← Hash identifier & encode/decode
└── translations/               ← Terjemahan dalam 6 bahasa
```

---

## 🚀 Mulai Cepat

```bash
bash exercise.sh                              # 10 tugas bernilai
bash menu.sh                                  # Menu lengkap Hari 10
bash blockchain/bitcoin/btc-address.sh        # Demo alamat Bitcoin
bash blockchain/ethereum/eth-address.sh       # Demo alamat Ethereum
bash blockchain/solana/sol-keygen.sh          # Demo keypair Solana
bash challenges/challenge-01-hash-crack.sh   # Tantangan crack hash
```

---

## 🎯 Tujuan Pembelajaran

| Topik | Perintah |
|---|---|
| Hashing | md5sum, sha1sum, sha256sum, sha512sum |
| Encoding | base64, xxd, printf |
| Enkripsi simetris | openssl enc |
| Enkripsi asimetris | openssl genrsa, openssl ec, openssl genpkey |
| Tanda tangan digital | openssl dgst -sign / -verify |
| Bitcoin | secp256k1, ECDSA, SHA256, RIPEMD160, Base58Check |
| Ethereum | secp256k1, ECDSA, keccak256, EIP-191 |
| Solana | ed25519, Curve25519, keypair base58 |
