# ◎ Solana Cryptographic Stack

## Elliptic Curve: Ed25519 (Curve25519)

Solana uses **Ed25519** — a different curve family from Bitcoin/Ethereum.

| Property | Value |
|---|---|
| Curve | Twisted Edwards form of Curve25519 |
| Field | 255-bit prime: 2²⁵⁵ − 19 |
| Key size | 32-byte private key (seed), 32-byte public key |
| Signature size | 64 bytes |
| Algorithm | EdDSA (Edwards-curve Digital Signature Algorithm) |

Advantages over secp256k1 / ECDSA:
- **Deterministic** — no random nonce (no Sony PS3-style k-reuse vulnerability)
- **Faster** — batch verification is efficient
- **Smaller** — 64-byte signatures vs 71-byte DER ECDSA
- **Secure against timing attacks** — constant-time by design

---

## Key Generation

A Solana **keypair** = 64 bytes = 32-byte seed (private) + 32-byte public key.

```bash
# Generate ed25519 keypair with OpenSSL
openssl genpkey -algorithm ed25519 -out sol-private.pem
openssl pkey -in sol-private.pem -pubout -out sol-public.pem

# View keys
openssl pkey -in sol-private.pem -text -noout
openssl pkey -in sol-public.pem -pubin -text -noout

# Using solana-keygen CLI (if installed)
solana-keygen new --outfile ~/solana-keypair.json
solana-keygen pubkey ~/solana-keypair.json

# Generate a vanity address (starts with specific prefix)
solana-keygen grind --starts-with abc:1
```

---

## Solana Address Format

A Solana address is simply the **base58-encoded 32-byte public key**.

```
Ed25519 Public Key (32 bytes)
        ↓  Base58 encoding (Bitcoin's alphabet)
Solana Address  (32–44 characters, typically 43–44)
```

Base58 alphabet: `123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz`
(omits: 0, O, I, l to avoid visual ambiguity)

```bash
# Base58 encode with python
python3 -c "
import base58, os
key_bytes = os.urandom(32)
address = base58.b58encode(key_bytes).decode()
print('Address:', address)
print('Length:', len(address))
"
```

---

## Digital Signatures: EdDSA

```bash
# Sign a message with Ed25519
openssl pkeyutl -sign \
  -inkey sol-private.pem \
  -out signature.bin \
  -rawin \
  -in message.txt

# Verify the signature
openssl pkeyutl -verify \
  -pubin -inkey sol-public.pem \
  -sigfile signature.bin \
  -rawin \
  -in message.txt

# View signature bytes
xxd signature.bin
```

> Ed25519 signatures do NOT require a hash pre-step — the algorithm hashes internally using SHA-512.

---

## Hashing in Solana

| Use Case | Algorithm |
|---|---|
| Transaction signatures | SHA-512 (internal to Ed25519) |
| Program Derived Addresses (PDAs) | SHA-256 |
| Block hash | SHA-256 of previous entries |
| Account data hash | SHA-256 |
| Vote hash | SHA-256 |

### Program Derived Addresses (PDAs)

PDAs are deterministic addresses with **no private key** — they live off the Ed25519 curve.

```python
# Derive a PDA (conceptual, using solders or solana-py)
import hashlib

def find_pda(seeds: list[bytes], program_id: bytes) -> bytes:
    nonce = 255
    while nonce >= 0:
        seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
        candidate = hashlib.sha256(seed_data).digest()
        # Check if it's off the Ed25519 curve (simplified)
        if not is_on_curve(candidate):
            return candidate, nonce
        nonce -= 1
```

---

## Solana Programs & Accounts

Unlike Ethereum's contract-centric model, Solana separates **code** (programs) from **state** (accounts):

- Programs are stateless and deployed to program accounts
- State is stored in separate data accounts owned by programs
- Cross-program invocation (CPI) allows programs to call other programs
- All writes require the account owner's signature or PDA authority

---

## SPL Token Standard

The Solana Program Library (SPL) token standard uses PDAs extensively:

```
Token Mint Account (defines the token)
        ↓
Associated Token Account (ATA) address derived via:
  PDA([wallet_address, TOKEN_PROGRAM_ID, mint_address], ASSOCIATED_TOKEN_PROGRAM_ID)
        ↓
Token balance stored in the ATA
```

---

## Comparison: BTC vs ETH vs SOL Crypto

| Feature | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| Curve | secp256k1 | secp256k1 | Ed25519 (Curve25519) |
| Signature | ECDSA | ECDSA | EdDSA |
| Address hash | SHA-256 + RIPEMD-160 | keccak-256 | None (pubkey = address) |
| Encoding | Base58Check | Hex (0x prefix) | Base58 |
| Key size | 32-byte priv, 33-byte pub | 32-byte priv, 64-byte pub | 32-byte seed, 32-byte pub |
| Sig size | ~71 bytes (DER) | 65 bytes (r,s,v) | 64 bytes |
| Deterministic sig | Yes (RFC 6979) | Depends on impl | Yes (always) |
| Smart contracts | Limited (Script) | Turing-complete (EVM) | Turing-complete (BPF) |
| Consensus crypto | SHA-256 (PoW) | BLS12-381 (PoS) | SHA-256 + VDF (PoH) |
