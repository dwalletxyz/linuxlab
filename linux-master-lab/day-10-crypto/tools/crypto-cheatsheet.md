# 🔐 Cryptography Cheatsheet — Day 10

## Hashing

```bash
# MD5 (128-bit / 32 hex) — broken, avoid for security
echo -n 'text' | md5sum | awk '{print $1}'
md5sum file.txt

# SHA-1 (160-bit / 40 hex) — deprecated for new use
echo -n 'text' | sha1sum | awk '{print $1}'

# SHA-256 (256-bit / 64 hex) — standard, used by Bitcoin
echo -n 'text' | sha256sum | awk '{print $1}'

# SHA-512 (512-bit / 128 hex)
echo -n 'text' | sha512sum | awk '{print $1}'

# RIPEMD-160 (160-bit / 40 hex) — used in Bitcoin address derivation
echo -n 'text' | openssl dgst -ripemd160 | awk '{print $2}'

# Double SHA-256 (Bitcoin's SHA256d)
echo -n 'data' | sha256sum | awk '{print $1}' | xxd -r -p | sha256sum

# Hash a file and verify
sha256sum file.txt > file.sha256
sha256sum -c file.sha256
```

---

## Encoding / Decoding

```bash
# Base64 encode / decode
echo -n 'Hello' | base64
echo 'SGVsbG8=' | base64 -d

# Multi-level decode
echo 'dGVzdA==' | base64 -d | base64 -d

# Hex encode / decode
echo -n 'AB' | xxd -p                  # → 4142
echo '4142' | xxd -r -p               # → AB

# Full hex dump
echo -n 'hello' | xxd
echo -n 'hello' | xxd -b              # binary representation

# ROT13
echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m'

# URL encode / decode (Python)
python3 -c "import urllib.parse; print(urllib.parse.quote('a b/c'))"
python3 -c "import urllib.parse; print(urllib.parse.unquote('a%20b%2Fc'))"
```

---

## Symmetric Encryption (OpenSSL)

```bash
# Encrypt with AES-256-CBC
openssl enc -aes-256-cbc -pbkdf2 -in plain.txt -out cipher.bin

# Decrypt
openssl enc -aes-256-cbc -pbkdf2 -d -in cipher.bin -out plain.txt

# Generate random key (hex)
openssl rand -hex 32          # 256-bit key
openssl rand -hex 16          # 128-bit key
openssl rand -base64 32       # base64 encoded random bytes
```

---

## Asymmetric Keys (OpenSSL)

```bash
# RSA
openssl genrsa -out rsa.pem 2048
openssl rsa -in rsa.pem -pubout -out rsa-pub.pem
openssl rsa -in rsa.pem -text -noout

# secp256k1 — Bitcoin / Ethereum curve
openssl ecparam -name secp256k1 -genkey -noout -out ec.pem
openssl ec -in ec.pem -pubout -out ec-pub.pem
openssl ec -in ec.pem -text -noout

# Ed25519 — Solana curve
openssl genpkey -algorithm ed25519 -out ed.pem
openssl pkey -in ed.pem -pubout -out ed-pub.pem
openssl pkey -in ed.pem -text -noout
```

---

## Signing & Verification

```bash
# RSA / ECDSA sign (SHA-256)
openssl dgst -sha256 -sign private.pem -out sig.bin message.txt

# RSA / ECDSA verify
openssl dgst -sha256 -verify public.pem -signature sig.bin message.txt

# Ed25519 sign (no pre-hash — algorithm hashes internally)
openssl pkeyutl -sign -inkey ed.pem -out sig.bin -rawin -in message.txt

# Ed25519 verify
openssl pkeyutl -verify -pubin -inkey ed-pub.pem -sigfile sig.bin -rawin -in message.txt

# View DER signature bytes
xxd sig.bin | head -5
```

---

## Bitcoin Cryptography

```bash
# Generate secp256k1 keypair
openssl ecparam -name secp256k1 -genkey -noout -out btc.pem
openssl ec -in btc.pem -pubout -out btc-pub.pem

# SHA-256 → RIPEMD-160 (Hash160 = pubkey hash for address)
echo -n 'pubkey_data' | sha256sum | awk '{print $1}' | xxd -r -p | openssl dgst -ripemd160

# Double SHA-256 checksum
echo -n 'payload' | sha256sum | awk '{print $1}' | xxd -r -p | sha256sum

# Base58Check encode (needs python base58)
python3 -c "import base58; print(base58.b58encode(bytes.fromhex('00<hash160><checksum>')).decode())"

# Address types:
#   P2PKH  : starts with 1   (Base58Check, version=0x00)
#   P2SH   : starts with 3   (Base58Check, version=0x05)
#   P2WPKH : starts with bc1q (Bech32)
#   P2TR   : starts with bc1p (Bech32m, Taproot)
```

---

## Ethereum Cryptography

```bash
# keccak-256 (NOT SHA3-256!)
python3 -c "
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(b'text')
print(k.hexdigest())
"
# or: python3 -c "from web3 import Web3; print(Web3.keccak(text='text').hex())"

# Derive Ethereum address from private key
#   1. secp256k1 → uncompressed public key (64 bytes, no 04 prefix)
#   2. keccak-256(pubkey_bytes) → 32 bytes
#   3. Take last 20 bytes → 0x + 40 hex chars

# EIP-55 checksum address
python3 -c "from eth_utils import to_checksum_address; print(to_checksum_address('0x...'))"

# Function selector (first 4 bytes of keccak hash of signature)
python3 -c "
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(b'transfer(address,uint256)')
print(k.hexdigest()[:8])  # → a9059cbb
"
```

---

## Solana Cryptography

```bash
# Generate Ed25519 keypair
openssl genpkey -algorithm ed25519 -out sol.pem
openssl pkey -in sol.pem -pubout -out sol-pub.pem

# Extract raw 32-byte public key (last 32 bytes of DER)
openssl pkey -in sol-pub.pem -pubin -outform DER | xxd -p | tr -d '\n' | tail -c 64

# Base58 encode → Solana address
python3 -c "import base58; print(base58.b58encode(bytes.fromhex('<32byte_pubkey_hex>')).decode())"

# Sign (no pre-hash for Ed25519)
openssl pkeyutl -sign -inkey sol.pem -out sig.bin -rawin -in message.txt

# Verify
openssl pkeyutl -verify -pubin -inkey sol-pub.pem -sigfile sig.bin -rawin -in message.txt

# If solana CLI installed
solana-keygen new --outfile keypair.json
solana-keygen pubkey keypair.json
solana-keygen verify <PUBKEY> keypair.json
```

---

## Hash Length Quick Reference

| Length | Algorithm |
|--------|-----------|
| 32 hex chars (128 bits) | MD5 |
| 40 hex chars (160 bits) | SHA-1, RIPEMD-160 |
| 56 hex chars (224 bits) | SHA-224 |
| 64 hex chars (256 bits) | SHA-256, keccak-256 |
| 96 hex chars (384 bits) | SHA-384 |
| 128 hex chars (512 bits) | SHA-512 |

---

## Blockchain Address Quick Reference

| Prefix / Pattern | Chain | Type |
|---|---|---|
| `1...` (Base58, 25–34 chars) | Bitcoin | P2PKH (Legacy) |
| `3...` (Base58, 25–34 chars) | Bitcoin | P2SH (Multisig) |
| `bc1q...` (Bech32) | Bitcoin | P2WPKH (SegWit) |
| `bc1p...` (Bech32m) | Bitcoin | P2TR (Taproot) |
| `0x...` (42 hex chars) | Ethereum / EVM chains | Externally owned account |
| 43–44 Base58 chars | Solana | Ed25519 public key |

---

## Tools in This Lab

```bash
bash hashes/hash-demo.sh              # live hash algorithm demo
bash hashes/rainbow-table-demo.sh     # why salting matters
bash keys/generate-rsa.sh             # RSA keypair demo
bash keys/generate-ec.sh              # secp256k1 keypair (BTC/ETH)
bash keys/generate-ed25519.sh         # Ed25519 keypair (Solana)
bash keys/sign-verify.sh              # all three curves side-by-side

bash blockchain/bitcoin/btc-address.sh      # Bitcoin address derivation
bash blockchain/bitcoin/btc-tx-sign.sh      # Bitcoin tx signing walkthrough
bash blockchain/ethereum/eth-address.sh     # Ethereum address derivation
bash blockchain/ethereum/eth-sign.sh        # EIP-191 personal sign demo
bash blockchain/solana/sol-keygen.sh        # Solana keypair generation
bash blockchain/solana/sol-sign.sh          # Ed25519 sign/verify demo

bash challenges/challenge-01-hash-crack.sh  # Crack hashes from wordlist
bash challenges/challenge-02-decode.sh      # Multi-layer encoding challenge
bash challenges/challenge-03-blockchain.sh  # Identify blockchain primitives

bash tools/hash-identifier.sh <hash>        # Identify a hash type
bash tools/encode-decode.sh                 # Interactive encode/decode menu
bash exercise.sh                            # 10-task graded exercise
```
