# Solana — បញ្ជីលក្ខណៈគ្រីបតូ

---

## Key: Ed25519

| លក្ខណៈ | ព័ត៌មាន |
|---|---|
| Curve | Ed25519 (Twisted Edwards) |
| Field | 2²⁵⁵ − 19 |
| Private | 32 bytes seed |
| Public | 32 bytes |
| Signature | 64 bytes |
| Algorithm | EdDSA |
| Deterministic | Always |

---

## Address

```
Public Key (32 bytes)
    ↓  Base58 encode
Solana Address (43-44 chars)
```

- **គ្មាន hash** — address IS the public key
- Base58 alphabet (no 0, O, I, l)

---

## EdDSA Signature

```
r = SHA-512(seed_half2 || msg)
R = r × B
S = (r + H(R||pubkey||msg) × privkey) mod l
Sig = R(32B) + S(32B) = 64 bytes
```

**Batch verification** — verify ជាច្រើន signatures ក្នុងពេលតែមួយ

---

## Program Derived Addresses (PDA)

```python
import hashlib
seed_data = (
    b"".join(seeds)
    + bytes([nonce])
    + program_id
    + b"ProgramDerivedAddress"
)
pda = hashlib.sha256(seed_data).digest()
# valid PDA = off Ed25519 curve (no private key)
```

**PDA ទូទៅ:**

| Pattern | Seeds |
|---|---|
| Token account (ATA) | wallet + token_program + mint |
| NFT metadata | "metadata" + program + mint |

---

## Proof of History (PoH)

```
h0 = SHA-256(seed)
h1 = SHA-256(h0)
h2 = SHA-256(h1)
...  sequential, cannot parallelize
```

Transactions inserted at specific sequence points → proves ordering.

---

## SPL Token

```
Mint Account (defines token)
    ↓  PDA([wallet, TOKEN_PROG, mint], ASSOC_TOKEN_PROG)
Associated Token Account (ATA)
    ↓  holds balance
```

---

## ការប្រៀបធៀបពេញ

| លក្ខណៈ | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| Curve | secp256k1 | secp256k1 | Ed25519 |
| Sig | ECDSA | ECDSA | EdDSA |
| Addr hash | SHA256+RMD160 | keccak-256 | None |
| Encoding | Base58Check | Hex 0x | Base58 |
| Sig size | ~71B | 65B | 64B |
| Smart contract | Script | EVM | BPF |
| TPS | ~7 | ~15 | ~65,000 |
