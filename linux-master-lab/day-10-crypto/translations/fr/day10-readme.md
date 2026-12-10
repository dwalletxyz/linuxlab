# 🔐 Jour 10 — Lab Cryptographie & Blockchain

## Aperçu général

Ce module couvre les outils de cryptographie Linux classiques ainsi qu'une plongée en profondeur dans les fondements cryptographiques des trois principaux réseaux blockchain : **Bitcoin**, **Ethereum** et **Solana**.

---

## 📁 Structure des répertoires

```
day-10-crypto/
├── exercise.sh       ← Exercice noté (10 tâches)
├── notes/            ← Notes de référence
├── hashes/           ← Démos des algorithmes de hachage
├── keys/             ← Génération de paires de clés
├── blockchain/
│   ├── bitcoin/      ← Scripts & docs Bitcoin
│   ├── ethereum/     ← Scripts & docs Ethereum
│   └── solana/       ← Scripts & docs Solana
├── challenges/       ← 3 défis CTF
├── tools/            ← Identificateur de hash & outil encode/decode
└── translations/     ← Traductions en 6 langues
```

---

## 🚀 Démarrage rapide

```bash
bash exercise.sh                             # Exercice noté
bash menu.sh                                 # Menu complet Jour 10
bash blockchain/bitcoin/btc-address.sh       # Dérivation d'adresse Bitcoin
bash blockchain/ethereum/eth-address.sh      # Dérivation d'adresse Ethereum
bash blockchain/solana/sol-keygen.sh         # Génération de paire de clés Solana
```

---

## 🎯 Objectifs d'apprentissage

| Sujet | Commandes |
|---|---|
| Hachage | md5sum, sha1sum, sha256sum, sha512sum |
| Encodage | base64, xxd, printf |
| Chiffrement symétrique | openssl enc |
| Chiffrement asymétrique | openssl genrsa, openssl ec, openssl genpkey |
| Signatures numériques | openssl dgst -sign / -verify |
| Bitcoin | secp256k1, ECDSA, SHA256, RIPEMD160, Base58Check |
| Ethereum | secp256k1, ECDSA, keccak256, EIP-191 |
| Solana | ed25519, Curve25519, paires de clés base58 |
