# Solana — ស្ថាបត្យកម្មគ្រីបតូ

---

## Elliptic Curve: Ed25519

| លក្ខណៈ | ព័ត៌មាន |
|---|---|
| Curve | Twisted Edwards of Curve25519 |
| Field | 2²⁵⁵ − 19 |
| Private key | 32 bytes (seed) |
| Public key | 32 bytes |
| Signature | 64 bytes (deterministic) |
| Algorithm | EdDSA |

**គុណសម្បត្តិ vs secp256k1:**
- Deterministic — គ្មាន random nonce
- លឿន — batch verify មានប្រសិទ្ធភាព
- Signature តូច — 64 bytes (ECDSA DER ~71 bytes)
- ធន់ timing attacks

---

## ការបង្កើត Keypair

```bash
openssl genpkey -algorithm ed25519 -out sol-priv.pem
openssl pkey -in sol-priv.pem -pubout -out sol-pub.pem
openssl pkey -in sol-priv.pem -text -noout
```

ប្រសិនបើ Solana CLI ត្រូវបានដំឡើង:

```bash
solana-keygen new --outfile ~/keypair.json
solana-keygen pubkey ~/keypair.json
```

---

## Solana Address = Base58(public key)

```
Ed25519 Public Key (32 bytes)
    ↓  Base58 encode
Solana Address (43-44 chars)
```

**ខុសពី Bitcoin/Ethereum:**
- Bitcoin → SHA-256 + RIPEMD-160 + Base58Check
- Ethereum → keccak-256 tail + 0x hex
- Solana → **គ្មាន hash** — address IS the public key

---

## Signature: EdDSA

```
r = SHA-512(seed_half2 || message)
R = r × B
S = (r + SHA-512(R || pubkey || msg) × privkey) mod l
Signature = R(32) + S(32) = 64 bytes
```

**Deterministic** — input ដូចគ្នា → signature ដូចគ្នាជានិច្ច

```bash
openssl pkeyutl -sign -inkey sol-priv.pem \
  -out sig.bin -rawin -in msg.txt

openssl pkeyutl -verify -pubin -inkey sol-pub.pem \
  -sigfile sig.bin -rawin -in msg.txt
```

---

## Program Derived Addresses (PDA)

Address deterministic ដែល **គ្មាន private key**:

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) \
            + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
```

---

## Proof of History (PoH)

SHA-256 sequential chain (VDF):

```
hash_0 = SHA-256(initial_value)
hash_1 = SHA-256(hash_0)
hash_2 = SHA-256(hash_1)  ...
```

- Generation: sequential (parallelization impossible)
- Verification: parallel (fast)

---

## ការប្រៀបធៀប: BTC vs ETH vs SOL

| លក្ខណៈ | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| Curve | secp256k1 | secp256k1 | Ed25519 |
| Sig | ECDSA | ECDSA | EdDSA |
| Address hash | SHA256+RMD160 | keccak-256 | None |
| Encoding | Base58Check | Hex 0x | Base58 |
| Sig size | ~71B | 65B | 64B |
| Deterministic | RFC 6979 | Impl-dep | Always |
