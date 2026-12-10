# ₿ Bitcoin — Liste complète des fonctionnalités cryptographiques

## 1. Cryptographie des clés

### 1.1 Courbe elliptique : secp256k1
- Équation de courbe : **y² = x³ + 7**
- Corps de nombres premiers 256 bits : p = 2²⁵⁶ − 2³² − 977
- Clé privée : entier 256 bits quelconque dans [1, n-1]
- Clé publique : private_key × G (multiplication de point, unidirectionnel)

### 1.2 Clés compressées vs non compressées
- **Non compressée** : 65 octets = `04` + X(32) + Y(32)
- **Compressée** : 33 octets = `02`/`03` + X(32)
- Les portefeuilles modernes utilisent toujours les clés compressées

### 1.3 Formats de clé privée
| Format | Description |
|---|---|
| Raw hex | 64 caractères hex, 32 octets |
| WIF | Base58Check, commence par `5`, `K` ou `L` |
| WIF-compressé | Commence par `K` ou `L` |

---

## 2. Dérivation d'adresse

### 2.1 P2PKH (commence par `1`)
```
Clé privée → secp256k1 → Clé publique(33B compressée)
           → SHA-256 → RIPEMD-160(20B) = Hash160
           → Octet de version 0x00 + double SHA-256 checksum(4B)
           → Base58Check → adresse
```

### 2.2 P2SH (commence par `3`)
- Script de rachat → SHA-256 → RIPEMD-160
- Octet de version 0x05 + Base58Check

### 2.3 Bech32 SegWit (commence par `bc1q`)
- BIP173 : Bech32 avec détection d'erreur BCH
- P2WPKH/P2WSH

### 2.4 Taproot Bech32m (commence par `bc1p`)
- BIP341 : Schnorr + MAST

---

## 3. Signature de transaction

### 3.1 ECDSA
- `z = SHA256(SHA256(tx))` → (r, s) encodé DER
- k déterministe (RFC 6979)

### 3.2 Schnorr (BIP340)
- Format plat 64 octets
- Agrégation de clés (MuSig2), vérification par lot

---

## 4. Utilisations du hachage

| Cas d'utilisation | Algorithme |
|---|---|
| Hachage de bloc (PoW) | SHA-256(SHA-256(header)) |
| TXID | SHA-256(SHA-256(tx)) |
| Dérivation d'adresse | SHA-256 → RIPEMD-160 |
| Arbre de Merkle | SHA-256(SHA-256(gauche+droite)) |

---

## 5. BIP importants

| BIP | Titre | Fonctionnalité |
|---|---|---|
| BIP32 | Portefeuilles HD | HMAC-SHA512 |
| BIP39 | Phrases mnémoniques | PBKDF2-HMAC-SHA512 |
| BIP340 | Signatures Schnorr | 64 octets |
| BIP341 | Taproot | Schnorr + MAST |
