# Ξ Ethereum — Liste complète des fonctionnalités cryptographiques

## 1. Dérivation d'adresse
```
Clé privée → secp256k1 × G → Clé publique non compressée(64B, sans 0x04)
           → keccak-256(32B) → 20 derniers octets → 0x+40 hex
```
> ⚠️ **keccak-256 ≠ SHA3-256** (remplissage différent, résultats différents !)

### Adresse à somme de contrôle EIP-55
- adresse en minuscules → keccak-256 → nibble ≥ 8 → majuscule

---

## 2. Utilisations de keccak-256

| Cas d'utilisation | Algorithme |
|---|---|
| Adresse depuis pubkey | keccak-256(64 octets pubkey) → 20 derniers octets |
| Hash de transaction | keccak-256(tx encodée en RLP) |
| Hash de bloc | keccak-256(en-tête encodé en RLP) |
| Emplacement de stockage | keccak-256(key ++ slot) |
| Sujet d'événement | keccak-256(chaîne de signature d'événement) |
| Sélecteur de fonction | 4 premiers octets de keccak-256(signature) |

---

## 3. Signature de transaction

| Type | EIP | Caractéristique |
|---|---|---|
| Legacy (type 0) | — | gasPrice |
| Type 1 | EIP-2930 | Listes d'accès |
| Type 2 | EIP-1559 | maxFeePerGas |
| Type 3 | EIP-4844 | Données Blob |

```
z = keccak-256(rlp_encoded_tx)
sign(z, clé_privée) → (r, s, v)   65 octets
v = chainId × 2 + 35/36 (EIP-155)
```

---

## 4. Signature de message

### EIP-191
```
Préfixe : "\x19Ethereum Signed Message:\n" + longueur(message)
Hachage : keccak-256(préfixe + message)
```

### EIP-712
```
Hachage final = keccak-256("\x19\x01" + séparateur_domaine + hash_struct)
```

---

## 5. Ethereum 2.0 (PoS)
- Signatures de validateurs : courbe **BLS12-381**
- Clé publique 48 octets, signature 96 octets
- Des centaines de signatures agrégées en une seule

---

## 6. EIP importants

| EIP | Titre | Fonctionnalité |
|---|---|---|
| EIP-55 | Adresse à checksum | keccak-256 |
| EIP-155 | Protection contre le rejeu | chainId |
| EIP-191 | Signature personnelle | Signature de message |
| EIP-712 | Données structurées typées | Signature structurée |
| EIP-4337 | Abstraction de compte | Abstraction de signature |
