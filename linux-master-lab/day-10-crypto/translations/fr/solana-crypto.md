# ◎ Pile Cryptographique de Solana

## Courbe Elliptique : Ed25519 (Curve25519)

Solana utilise **Ed25519** — une famille de courbes différente de Bitcoin/Ethereum.

| Propriété | Valeur |
|---|---|
| Courbe | Forme d'Edwards tordue de Curve25519 |
| Corps | Nombre premier de 255 bits : 2²⁵⁵ − 19 |
| Taille de clé | 32 octets privés, 32 octets publics |
| Taille de signature | 64 octets |
| Algorithme | EdDSA |

Avantages par rapport à secp256k1 :
- **Déterministe** — pas de nonce aléatoire (pas de vulnérabilité de réutilisation de k)
- **Plus rapide** — vérification par lot efficace
- **Plus compact** — signatures de 64 octets vs ~71 octets DER ECDSA
- **Résistant aux attaques temporelles** (conception en temps constant)

---

## Génération de Paire de Clés

```bash
# Générer une paire de clés ed25519 avec OpenSSL
openssl genpkey -algorithm ed25519 -out sol-private.pem
openssl pkey -in sol-private.pem -pubout -out sol-public.pem

# Si la CLI Solana est installée
solana-keygen new --outfile ~/solana-keypair.json
solana-keygen pubkey ~/solana-keypair.json
```

---

## Format d'Adresse Solana

Une adresse Solana est simplement la **clé publique de 32 octets** encodée en Base58.

```
Clé Publique Ed25519 (32 octets)
        ↓  Encodage Base58
Adresse Solana  (généralement 43–44 caractères)
```

Contrairement à Bitcoin (hachage + somme de contrôle) et Ethereum (queue keccak), l'adresse Solana **est** la clé publique elle-même, sans étape de hachage.

---

## Adresses Dérivées de Programme (PDA)

Les PDA sont des adresses déterministes **sans clé privée** correspondante — elles ne peuvent pas signer de manière indépendante :

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
```

---

## Preuve d'Histoire (PoH)

L'innovation de consensus unique de Solana — une VDF (Fonction à Délai Vérifiable) basée sur SHA-256 :
```
hash_0 = SHA-256(valeur_initiale)
hash_1 = SHA-256(hash_0)
hash_2 = SHA-256(hash_1)
...
```
Prouve que du temps s'est écoulé entre les événements. La génération est séquentielle (non parallélisable), mais la vérification peut se faire en parallèle.

---

## Comparaison : BTC vs ETH vs SOL

| Fonctionnalité | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| Courbe | secp256k1 | secp256k1 | Ed25519 |
| Signature | ECDSA | ECDSA | EdDSA |
| Hachage d'adresse | SHA-256 + RIPEMD-160 | keccak-256 | Aucun |
| Encodage | Base58Check | Hex (0x) | Base58 |
| Taille de signature | ~71 octets | 65 octets | 64 octets |
| Déterministe | Oui (RFC 6979) | Dépend de l'impl. | Toujours |
