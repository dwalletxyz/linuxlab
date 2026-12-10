# 🔑 Cryptography Basics — Linux Tools

## 1. Hashing

A hash function takes arbitrary input and returns a fixed-length digest.
Properties: deterministic, one-way, avalanche effect (1-bit change → completely different output).

| Algorithm | Output Length | Linux Command |
|---|---|---|
| MD5 | 128-bit / 32 hex chars | `echo -n 'text' \| md5sum` |
| SHA-1 | 160-bit / 40 hex chars | `echo -n 'text' \| sha1sum` |
| SHA-256 | 256-bit / 64 hex chars | `echo -n 'text' \| sha256sum` |
| SHA-512 | 512-bit / 128 hex chars | `echo -n 'text' \| sha512sum` |
| RIPEMD-160 | 160-bit / 40 hex chars | `openssl dgst -ripemd160` |
| keccak-256 | 256-bit / 64 hex chars | Used by Ethereum (not SHA3-256!) |

```bash
# Hash a string
echo -n 'hello' | sha256sum

# Hash a file and verify integrity
sha256sum /path/to/file > file.sha256
sha256sum -c file.sha256
```

---

## 2. Encoding (NOT encryption)

Encoding is reversible transformation with no secret key — it changes format, not secrecy.

| Encoding | Purpose | Linux Command |
|---|---|---|
| Base64 | Binary-safe text transport | `echo -n 'text' \| base64` |
| Hex (xxd) | Inspect bytes | `echo -n 'AB' \| xxd -p` |
| URL encode | HTTP query strings | `python3 -c "import urllib.parse; print(urllib.parse.quote('a b'))"` |
| ROT13 | Caesar cipher (shift 13) | `echo 'text' \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` |

```bash
# Base64 round-trip
echo -n 'Kali Linux' | base64 | base64 -d

# Hex dump
echo -n 'hello' | xxd
echo -n 'hello' | xxd -p        # plain hex only
```

---

## 3. Symmetric Encryption

Same key encrypts and decrypts. Fast. Used for bulk data.

```bash
# Encrypt a file with AES-256-CBC
openssl enc -aes-256-cbc -pbkdf2 -in plaintext.txt -out encrypted.bin

# Decrypt
openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -out decrypted.txt

# Generate a random 256-bit key (hex)
openssl rand -hex 32
```

---

## 4. Asymmetric Encryption / Public-Key Cryptography

Two keys: **private key** (kept secret) and **public key** (shared freely).
- Encrypt with public key → only private key can decrypt
- Sign with private key → anyone with public key can verify

```bash
# Generate RSA 2048-bit keypair
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem

# Encrypt
openssl rsautl -encrypt -pubin -inkey public.pem -in msg.txt -out msg.enc

# Decrypt
openssl rsautl -decrypt -inkey private.pem -in msg.enc -out msg.txt

# Sign
openssl dgst -sha256 -sign private.pem -out sig.bin msg.txt

# Verify
openssl dgst -sha256 -verify public.pem -signature sig.bin msg.txt
```

---

## 5. Key Takeaways

- **Hash** = fingerprint, one-way, no key
- **Encoding** = format change, no secret, fully reversible
- **Symmetric** = one shared secret key, fast
- **Asymmetric** = key pair, slower, used for signatures and key exchange
- **secp256k1** = elliptic curve used by Bitcoin and Ethereum
- **ed25519** = elliptic curve used by Solana (faster, smaller signatures)
