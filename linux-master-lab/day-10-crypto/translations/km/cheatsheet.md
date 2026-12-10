# 📋 សន្លឹកជំនួយ Linux Master Lab — ភាសាខ្មែរ

## ការរុករក (Navigation)
```bash
pwd                    # បង្ហាញ directory បច្ចុប្បន្ន
ls -lahtr              # បង្ហាញ files ទាំងអស់
cd /path               # ប្តូរ directory
cd -                   # ទៅ directory មុន
tree -La 2             # មើលជា tree
```

## ប្រតិបត្តិការ Files
```bash
cat file               # បង្ហាញ file
head -20 file          # ១០ បន្ទាត់ដំបូង
tail -f file           # តាមដាន file live
cp -r src dst          # copy recursive
mv old new             # ផ្លាស់ប្តូរ
rm -rf dir             # លុប directory
```

## ការ Hash និង Encoding
```bash
md5sum file                       # MD5 hash
sha256sum file                    # SHA256 hash
echo -n 'text' | md5sum           # hash string
echo 'text' | base64              # Encode Base64
echo 'dGV4dA==' | base64 -d      # Decode Base64
echo -n 'text' | xxd -p          # Hex encode
openssl rand -base64 32           # Password ចៃដន្យ
echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m'  # ROT13
```

## Blockchain (Bitcoin / Ethereum / Solana)
```bash
# Bitcoin — secp256k1 key
openssl ecparam -name secp256k1 -genkey -noout -out btc.pem

# Ethereum — keccak-256 (pycryptodome)
python3 -c "from Cryptodome.Hash import keccak; k=keccak.new(digest_bits=256); k.update(b'text'); print(k.hexdigest())"

# Solana — ed25519 key
openssl genpkey -algorithm ed25519 -out sol.pem

# Solana address (base58 of pubkey)
python3 -c "import base58; print(base58.b58encode(bytes.fromhex('YOUR_PUBKEY_HEX')).decode())"
```

## ការ Encrypt
```bash
# Encrypt ជាមួយ AES-256
openssl enc -aes-256-cbc -pbkdf2 -in plain.txt -out cipher.bin

# Decrypt
openssl enc -aes-256-cbc -pbkdf2 -d -in cipher.bin -out plain.txt

# RSA keypair
openssl genrsa -out rsa.pem 2048
openssl rsa -in rsa.pem -pubout -out rsa-pub.pem
```

## ការ Sign / Verify
```bash
# Sign
openssl dgst -sha256 -sign private.pem -out sig.bin msg.txt
# Verify
openssl dgst -sha256 -verify public.pem -signature sig.bin msg.txt

# Ed25519 Sign (Solana)
openssl pkeyutl -sign -inkey sol.pem -out sig.bin -rawin -in msg.txt
# Ed25519 Verify
openssl pkeyutl -verify -pubin -inkey sol-pub.pem -sigfile sig.bin -rawin -in msg.txt
```

## ប្រវែង Hash សំខាន់
| ប្រវែង | Algorithm |
|--------|-----------|
| 32 hex | MD5 |
| 40 hex | SHA-1 / RIPEMD-160 |
| 64 hex | SHA-256 / keccak-256 |
| 128 hex | SHA-512 |
| 42 chars (0x...) | Ethereum address |
| 26-34 chars (Base58) | Bitcoin P2PKH |
| 43-44 chars (Base58) | Solana address |
