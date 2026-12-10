# ◎ Solana — Liste complète des fonctionnalités cryptographiques

## 1. Cryptographie des clés : Ed25519

| Propriété | Valeur |
|---|---|
| Courbe | Forme d'Edwards tordue de Curve25519 |
| Nombre premier | 2²⁵⁵ − 19 |
| Clé privée | 32 octets (graine) |
| Clé publique | 32 octets |
| Signature | 64 octets (déterministe) |

---

## 2. Format d'adresse
```
Clé publique Ed25519 (32 octets) → Encodage Base58 → 43~44 caractères
```
- Pas de hachage, pas de somme de contrôle
- L'adresse est la clé publique elle-même

---

## 3. Signature EdDSA

```
r = SHA-512(moitié2_seed || message)
R = r × B
S = (r + SHA-512(R || pubkey || message) × privkey) mod l
Signature = R(32 octets) + S(32 octets) = 64 octets
```

Propriétés :
- **Déterministe** (pas de nonce aléatoire)
- **Vérification par lot** efficace
- **Résistant aux attaques temporelles**

---

## 4. Adresses dérivées de programme (PDA)

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
# PDA valide = en dehors de la courbe Ed25519 (pas de clé privée)
```

---

## 5. Preuve d'Histoire (PoH)

VDF (Fonction à Délai Vérifiable) basée sur SHA-256 :
```
hash_0 = SHA-256(valeur_initiale)
hash_1 = SHA-256(hash_0)
...
```
- Génération : séquentielle (non parallélisable)
- Vérification : parallèle (très rapide)

---

## 6. Comparaison complète : BTC vs ETH vs SOL

| Fonctionnalité | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| Courbe | secp256k1 | secp256k1 | Ed25519 |
| Signature | ECDSA | ECDSA | EdDSA |
| Hash d'adresse | SHA-256+RIPEMD-160 | keccak-256 | Aucun |
| Encodage | Base58Check | Hex (0x) | Base58 |
| Taille signature | ~71 octets | 65 octets | 64 octets |
| Déterministe | Oui (RFC 6979) | Dépend impl. | Toujours |
| Débit | ~7 TPS | ~15 TPS | ~65 000 TPS |
