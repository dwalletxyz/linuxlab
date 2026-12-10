# ◎ ស្ថាបត្យកម្មគ្រីបតូ Solana

## Elliptic Curve​: Ed25519 (Curve25519)

Solana ប្រើ **Ed25519** — family curve ខុសពី Bitcoin/Ethereum។

| លក្ខណៈ | តម្លៃ |
|---|---|
| Curve | Twisted Edwards form of Curve25519 |
| Field | 255-bit prime: 2²⁵⁵ − 19 |
| ទំហំ key | Private 32 bytes, Public 32 bytes |
| ទំហំ signature | 64 bytes |
| Algorithm | EdDSA |

គុណសម្បត្តិ​:
- **Deterministic** — គ្មាន random nonce
- **លឿន** — batch verification មានប្រសិទ្ធភាព
- **តូច** — 64-byte signature (secp256k1 DER ~71 bytes)
- **ធន់ Timing attacks**

---

## ការបង្កើត Keypair

```bash
# បង្កើត ed25519 keypair ជាមួយ OpenSSL
openssl genpkey -algorithm ed25519 -out sol-private.pem
openssl pkey -in sol-private.pem -pubout -out sol-public.pem

# ប្រសិនបើ solana CLI ត្រូវបានដំឡើង
solana-keygen new --outfile ~/solana-keypair.json
solana-keygen pubkey ~/solana-keypair.json
```

---

## Solana Address Format

Address Solana = **public key 32 bytes** ដែល encode ដោយ Base58។

```
Ed25519 Public Key (32 bytes)
        ↓  Base58 encoding
Solana Address  (43–44 តួ)
```

ខុសពី Bitcoin (hash + checksum) និង Ethereum (keccak tail) — address Solana **គឺ** public key ផ្ទាល់ (គ្មាន hash)។

---

## Program Derived Addresses (PDAs)

PDAs ជា addresses ដែលប្រើ deterministic ហើយ **គ្មាន private key**​:

```python
# ទាញ PDA
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
```

---

## ការ Hash ក្នុង Solana

| ករណីប្រើ | Algorithm |
|---|---|
| Transaction signatures | SHA-512 (ក្នុង Ed25519) |
| Program Derived Addresses | SHA-256 |
| Block hash | SHA-256 |
| Proof of History (VDF) | SHA-256 ជាច្រើន sequential |

---

## ការប្រៀបធៀប​: BTC vs ETH vs SOL

| លក្ខណៈ | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| Curve | secp256k1 | secp256k1 | Ed25519 |
| Signature | ECDSA | ECDSA | EdDSA |
| Address hash | SHA-256 + RIPEMD-160 | keccak-256 | គ្មាន |
| Encoding | Base58Check | Hex (0x) | Base58 |
| ទំហំ Signature | ~71 bytes | 65 bytes | 64 bytes |
| Deterministic | បាទ (RFC 6979) | អាស្រ័យ | តែងតែ |
