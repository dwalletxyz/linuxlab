# 📋 Aide-mémoire Linux Master Lab — Français

## Navigation
```bash
pwd                    # Afficher le répertoire courant
ls -lahtr              # Lister tous les fichiers
cd /path               # Changer de répertoire
cd -                   # Revenir au répertoire précédent
tree -La 2             # Affichage arborescent
```

## Opérations sur les fichiers
```bash
cat file               # Afficher un fichier
head -20 file          # 20 premières lignes
tail -f file           # Suivre un fichier en direct
cp -r src dst          # Copier récursivement
mv old new             # Déplacer/renommer
rm -rf dir             # Supprimer un répertoire
```

## Hachage & Encodage
```bash
md5sum file                       # Hash MD5
sha256sum file                    # Hash SHA256
echo -n 'texte' | md5sum          # Hacher une chaîne
echo 'texte' | base64             # Encoder en Base64
echo 'dGV4dGU=' | base64 -d      # Décoder Base64
echo -n 'AB' | xxd -p            # Encoder en hex
openssl rand -base64 32           # Mot de passe aléatoire
echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m'  # ROT13
```

## Blockchain
```bash
# Bitcoin — clé secp256k1
openssl ecparam -name secp256k1 -genkey -noout -out btc.pem

# Ethereum — keccak-256
python3 -c "from Cryptodome.Hash import keccak; k=keccak.new(digest_bits=256); k.update(b'text'); print(k.hexdigest())"

# Solana — clé ed25519
openssl genpkey -algorithm ed25519 -out sol.pem
```

## Chiffrement
```bash
openssl enc -aes-256-cbc -pbkdf2 -in plain.txt -out cipher.bin  # Chiffrer
openssl enc -aes-256-cbc -pbkdf2 -d -in cipher.bin -out plain.txt  # Déchiffrer
openssl genrsa -out rsa.pem 2048  # Générer clé RSA
```

## Référence des longueurs de hash
| Longueur | Algorithme |
|--------|-----------|
| 32 hex | MD5 |
| 40 hex | SHA-1 / RIPEMD-160 |
| 64 hex | SHA-256 / keccak-256 |
| 128 hex | SHA-512 |
| 42 caractères (0x...) | Adresse Ethereum |
| 26-34 caractères (Base58) | Adresse Bitcoin P2PKH |
| 43-44 caractères (Base58) | Adresse Solana |
