# ₿ Bitcoin Cryptographic Stack

## Elliptic Curve: secp256k1

Bitcoin uses the **secp256k1** curve defined by: y² = x³ + 7 over a 256-bit prime field.

- Private key: 32 random bytes (256-bit integer)
- Public key: point on the curve (compressed = 33 bytes, uncompressed = 65 bytes)
- Key generation: `private_key × G = public_key` (G = generator point, one-way)

```bash
# Generate a secp256k1 EC private key
openssl ecparam -name secp256k1 -genkey -noout -out btc-private.pem

# Extract the public key
openssl ec -in btc-private.pem -pubout -out btc-public.pem

# View the raw key bytes
openssl ec -in btc-private.pem -text -noout
```

---

## Bitcoin Address Derivation Steps

```
Private Key (256-bit random)
        ↓  secp256k1 multiplication
Public Key (compressed 33 bytes or uncompressed 65 bytes)
        ↓  SHA-256
SHA-256 hash
        ↓  RIPEMD-160
Public Key Hash (20 bytes = 160 bits)   ← "Hash160"
        ↓  Add version byte (0x00 for mainnet)
Versioned Payload
        ↓  SHA-256 twice → take first 4 bytes as checksum
Versioned Payload + Checksum (25 bytes)
        ↓  Base58Check encoding
Bitcoin Address  (starts with 1...)
```

### Key commands involved:
```bash
# SHA-256
echo -n 'data' | sha256sum

# RIPEMD-160 via openssl
echo -n 'data' | openssl dgst -ripemd160

# Base58 encode (requires python or custom tool)
python3 -c "
import hashlib, base58
data = bytes.fromhex('00' + 'your_pubkey_hash_hex')
checksum = hashlib.sha256(hashlib.sha256(data).digest()).digest()[:4]
print(base58.b58encode(data + checksum).decode())
"
```

---

## Hashing in Bitcoin

| Use Case | Algorithm |
|---|---|
| Transaction ID (TXID) | SHA-256(SHA-256(tx_bytes)) |
| Block hash | SHA-256(SHA-256(block_header)) |
| Address from pubkey | SHA-256 then RIPEMD-160 |
| Merkle tree nodes | SHA-256(SHA-256(left + right)) |
| Script hash (P2SH) | SHA-256 then RIPEMD-160 |

---

## Digital Signatures in Bitcoin

Bitcoin uses **ECDSA** (Elliptic Curve Digital Signature Algorithm):

1. Hash the transaction: `z = SHA-256(SHA-256(tx))`
2. Pick random nonce `k`
3. Compute `R = k × G`, use R.x as `r`
4. Compute `s = k⁻¹(z + r × private_key) mod n`
5. Signature = `(r, s)` encoded as DER

```bash
# Sign a message with EC key
openssl dgst -sha256 -sign btc-private.pem -out sig.der message.txt

# Verify
openssl dgst -sha256 -verify btc-public.pem -signature sig.der message.txt
```

> ⚠️ Bitcoin's ECDSA is deterministic (RFC 6979) in modern implementations — the nonce k is derived from the private key + message, eliminating the random nonce vulnerability.

---

## Segregated Witness (SegWit) & Bech32

SegWit (BIP141) moves signatures outside the transaction body. Bech32 addresses start with `bc1`.

Bech32 uses: `qpzry9x8gf2tvdw0s3jn54khce6mua7l` as its character set (32 alphanumeric chars).

---

## Script & Smart Contract Basics

Bitcoin's scripting language is stack-based and intentionally limited (not Turing-complete).

Common script types:
- **P2PKH** (Pay to Public Key Hash) — most common, `OP_DUP OP_HASH160 <pubKeyHash> OP_EQUALVERIFY OP_CHECKSIG`
- **P2SH** (Pay to Script Hash) — multisig wallets
- **P2WPKH** (Pay to Witness Public Key Hash) — SegWit
- **P2TR** (Pay to Taproot) — latest, uses Schnorr signatures
