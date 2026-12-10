# 🔑 Fondamentaux de la Cryptographie — Outils Linux

## 1. Hachage (Hashing)

Une fonction de hachage prend une entrée quelconque et retourne un condensé de longueur fixe.
Propriétés : déterministe (même entrée → même sortie), unidirectionnel (irréversible), effet avalanche (1 bit modifié → sortie radicalement différente).

| Algorithme | Longueur de sortie | Commande Linux |
|---|---|---|
| MD5 | 128 bits / 32 caractères hex | `echo -n 'text' \| md5sum` |
| SHA-1 | 160 bits / 40 caractères hex | `echo -n 'text' \| sha1sum` |
| SHA-256 | 256 bits / 64 caractères hex | `echo -n 'text' \| sha256sum` |
| SHA-512 | 512 bits / 128 caractères hex | `echo -n 'text' \| sha512sum` |
| RIPEMD-160 | 160 bits / 40 caractères hex | `openssl dgst -ripemd160` |
| keccak-256 | 256 bits / 64 caractères hex | Utilisé par Ethereum (pas SHA3-256 !) |

```bash
# Hacher une chaîne
echo -n 'hello' | sha256sum

# Hacher un fichier et vérifier l'intégrité
sha256sum /path/to/file > file.sha256
sha256sum -c file.sha256
```

---

## 2. Encodage (PAS du chiffrement)

L'encodage est une transformation réversible sans clé secrète — il change le format, pas la confidentialité.

| Encodage | Objectif | Commande Linux |
|---|---|---|
| Base64 | Transport de texte sûr pour le binaire | `echo -n 'text' \| base64` |
| Hex (xxd) | Inspection des octets | `echo -n 'AB' \| xxd -p` |
| URL encode | Chaînes de requête HTTP | `python3 -c "import urllib.parse; print(urllib.parse.quote('a b'))"` |
| ROT13 | Chiffre de César (décalage de 13) | `echo 'text' \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` |

```bash
# Aller-retour Base64
echo -n 'Kali Linux' | base64 | base64 -d

# Dump hexadécimal
echo -n 'hello' | xxd
echo -n 'hello' | xxd -p        # hex brut uniquement
```

---

## 3. Chiffrement Symétrique

La même clé chiffre et déchiffre. Rapide. Utilisé pour les données volumineuses.

```bash
# Chiffrer un fichier avec AES-256-CBC
openssl enc -aes-256-cbc -pbkdf2 -in plaintext.txt -out encrypted.bin

# Déchiffrer
openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -out decrypted.txt

# Générer une clé aléatoire de 256 bits (hex)
openssl rand -hex 32
```

---

## 4. Chiffrement Asymétrique / Cryptographie à Clé Publique

Deux clés : **clé privée** (gardée secrète) et **clé publique** (partagée librement).
- Chiffrer avec la clé publique → seule la clé privée peut déchiffrer
- Signer avec la clé privée → toute personne possédant la clé publique peut vérifier

```bash
# Générer une paire de clés RSA 2048 bits
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem

# Chiffrer
openssl rsautl -encrypt -pubin -inkey public.pem -in msg.txt -out msg.enc

# Déchiffrer
openssl rsautl -decrypt -inkey private.pem -in msg.enc -out msg.txt

# Signer
openssl dgst -sha256 -sign private.pem -out sig.bin msg.txt

# Vérifier
openssl dgst -sha256 -verify public.pem -signature sig.bin msg.txt
```

---

## 5. Points Essentiels

- **Hash** = empreinte digitale, unidirectionnel, sans clé
- **Encodage** = changement de format, sans secret, entièrement réversible
- **Symétrique** = une clé secrète partagée, rapide
- **Asymétrique** = paire de clés, plus lent, utilisé pour les signatures et l'échange de clés
- **secp256k1** = courbe elliptique utilisée par Bitcoin et Ethereum
- **ed25519** = courbe elliptique utilisée par Solana (plus rapide, signatures plus petites)
