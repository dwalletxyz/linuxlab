# Ξ Pile Cryptographique d'Ethereum

## Courbe Elliptique : secp256k1 (identique à Bitcoin)

Ethereum utilise la **même courbe** que Bitcoin (secp256k1) mais dérive les adresses différemment.

---

## Étapes de Dérivation d'une Adresse Ethereum

```
Clé Privée (256 bits aléatoires)
        ↓  multiplication secp256k1
Clé Publique non compressée (64 octets, sans préfixe 0x04)
        ↓  keccak-256 (PAS SHA3-256 !)
Hachage keccak-256 (32 octets)
        ↓  Prendre les 20 derniers octets
Adresse brute (20 octets)
        ↓  Ajouter le préfixe 0x
Adresse Ethereum  (0x + 40 caractères hex)
```

> ⚠️ Important : Ethereum utilise **keccak-256**, qui est différent de SHA3-256 standardisé par le NIST (remplissage différent, résultats différents) !

---

## Hachage dans Ethereum

| Cas d'utilisation | Algorithme |
|---|---|
| Adresse depuis pubkey | keccak-256 des octets de la clé publique |
| Hachage de transaction | keccak-256 de la tx encodée en RLP |
| Hachage de bloc | keccak-256 de l'en-tête encodé en RLP |
| Emplacement de stockage | keccak-256(clé de mapping ++ index de slot) |
| Sujet d'événement | keccak-256 de la chaîne de signature d'événement |

---

## EIP-191 : Signature Personnelle

Lorsqu'une dApp demande de «signer un message», elle utilise EIP-191 :
```
Préfixe : "\x19Ethereum Signed Message:\n" + longueur(message)
Hachage : keccak-256(préfixe + message)
Signature : ECDSA(hachage, clé_privée) → (r, s, v)
```
Ce préfixe empêche de signer des transactions comme de simples messages (prévention des attaques de rejeu inter-protocoles).

---

## EIP-712 : Signature de Données Structurées Typées

Standard pour signer des données structurées, largement utilisé en DeFi :
```
Hachage final = keccak-256("\x19\x01" + séparateur_de_domaine + hachage_de_struct)
```

---

## Ethereum 2.0 — Preuve d'Enjeu (PoS)

Depuis The Merge (septembre 2022), Ethereum utilise des signatures **BLS12-381** pour les attestations de validateurs :
- Clé publique : 48 octets
- Signature : 96 octets
- Des centaines de signatures de validateurs peuvent être agrégées en **UNE seule signature**
