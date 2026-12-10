# ₿ Pile Cryptographique de Bitcoin

## Courbe Elliptique : secp256k1

Bitcoin utilise la courbe **secp256k1** définie par : y² = x³ + 7 sur un corps de nombres premiers de 256 bits.

- Clé privée : 32 octets aléatoires (entier 256 bits)
- Clé publique : point sur la courbe (compressée = 33 octets, non compressée = 65 octets)
- Génération de clé : `clé_privée × G = clé_publique` (G = point générateur, opération unidirectionnelle)

```bash
# Générer une clé privée EC secp256k1
openssl ecparam -name secp256k1 -genkey -noout -out btc-private.pem

# Extraire la clé publique
openssl ec -in btc-private.pem -pubout -out btc-public.pem

# Afficher les octets bruts de la clé
openssl ec -in btc-private.pem -text -noout
```

---

## Étapes de Dérivation d'une Adresse Bitcoin

```
Clé Privée (256 bits aléatoires)
        ↓  multiplication secp256k1
Clé Publique (33 octets compressée)
        ↓  SHA-256
Hachage SHA-256
        ↓  RIPEMD-160
Hachage de Clé Publique (20 octets)   ← "Hash160"
        ↓  Ajout d'un octet de version (0x00 = mainnet)
Charge utile versionnée
        ↓  Double SHA-256 → 4 premiers octets = somme de contrôle
Charge utile versionnée + Somme de contrôle (25 octets)
        ↓  Encodage Base58Check
Adresse Bitcoin  (commence par 1...)
```

---

## Hachage dans Bitcoin

| Cas d'utilisation | Algorithme |
|---|---|
| ID de transaction (TXID) | SHA-256(SHA-256(tx_bytes)) |
| Hachage de bloc | SHA-256(SHA-256(block_header)) |
| Adresse depuis pubkey | SHA-256 puis RIPEMD-160 |
| Nœuds de l'arbre Merkle | SHA-256(SHA-256(gauche + droite)) |
| Hachage de script (P2SH) | SHA-256 puis RIPEMD-160 |

---

## Signatures Numériques dans Bitcoin

Bitcoin utilise **ECDSA** (Algorithme de Signature Numérique à Courbe Elliptique) :

1. Hacher la transaction : `z = SHA-256(SHA-256(tx))`
2. Choisir un nonce aléatoire `k`
3. Calculer `R = k × G`, utiliser R.x comme `r`
4. Calculer `s = k⁻¹(z + r × clé_privée) mod n`
5. Signature = `(r, s)` encodé en DER

```bash
# Signer un message avec une clé EC
openssl dgst -sha256 -sign btc-private.pem -out sig.der message.txt

# Vérifier
openssl dgst -sha256 -verify btc-public.pem -signature sig.der message.txt
```

---

## BIP Importants (Liés à la Cryptographie)

| BIP | Titre | Fonctionnalité Cryptographique |
|---|---|---|
| BIP32 | Portefeuilles HD | Arbre de dérivation de clés HMAC-SHA512 |
| BIP39 | Phrases mnémoniques | PBKDF2-HMAC-SHA512 |
| BIP340 | Signatures Schnorr | 64 octets plat, vérification par lot |
| BIP341 | Taproot | Schnorr + MAST |
| BIP350 | Bech32m | Encodage Taproot |
