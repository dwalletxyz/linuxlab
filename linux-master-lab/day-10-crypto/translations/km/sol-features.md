# ◎ Solana — បញ្ជីលក្ខណៈគ្រីបតូពេញលេញ

## ១. Cryptography Key: Ed25519

### ១.១ Curve: Ed25519 (Twisted Edwards form of Curve25519)
- Field prime: GF(2²⁵⁵ − 19)
- Private key (seed): 32 bytes ចៃដន្យ
- Public key: 32 bytes (compressed point)
- Security level: ~128-bit

### ១.២ ទម្រង់ Key
| ទម្រង់ | ទំហំ | ការពិពណ៌នា |
|---|---|---|
| Seed (private) | 32 bytes | Entropy ចៃដន្យ |
| Keypair (JSON) | 64 bytes | Seed + public key |
| Public key | 32 bytes | ចំណុចលើ Ed25519 curve |
| Address (base58) | 32–44 chars | Base58 of 32-byte public key |

---

## ២. Address

### ២.១ Solana Address = Base58(public key)
```
Ed25519 Public Key (32 bytes)
        ↓  Bitcoin-alphabet Base58
Solana Address (43–44 characters)
```
- **គ្មាន hashing**, **គ្មាន checksum**, **គ្មាន version byte**
- Address **គឺ** public key ផ្ទាល់

### ២.២ Base58 Alphabet
`123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz`
(លុប: 0, O, I, l)

---

## ៣. Digital Signatures: EdDSA

### ៣.១ Algorithm
```
1. Nonce: r = SHA-512(private_seed_half2 || message)
2. R = r × B
3. S = (r + SHA-512(R || public_key || message) × private_key) mod l
4. Signature = R (32 bytes) + S (32 bytes) = 64 bytes
```

**លក្ខណៈ​:**
- **Deterministic**: nonce ដូចគ្នា + message ដូចគ្នា → signature ដូចគ្នា
- **Faster batch verification**

---

## ៤. Program Derived Addresses (PDAs)

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
# PDA valid = off Ed25519 curve (គ្មាន private key)
```

**PDA patterns ទូទៅ:**
| Pattern | Seeds | ករណីប្រើ |
|---|---|---|
| ATA | [wallet, token_program, mint] | Token storage |
| NFT Metadata | ["metadata", program, mint] | NFT metadata |

---

## ៥. Proof of History (PoH)

VDF (Verifiable Delay Function) ដែល SHA-256 sequential:
```
hash_0 = SHA-256(initial_value)
hash_1 = SHA-256(hash_0)
...ជាច្រើន sequences...
```
- **ការបង្ហាញ**: ពេលវេលាបានកន្លងផ្ទៀងផ្ទាត់បាន
- **Generation**: sequential (parallelization impossible)
- **Verification**: parallel (លឿន)

---

## ៦. ការប្រៀបធៀបពេញលេញ: BTC vs ETH vs SOL

| លក្ខណៈ | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| Curve | secp256k1 | secp256k1 | Ed25519 |
| Sig algorithm | ECDSA | ECDSA | EdDSA |
| Address hash | SHA-256+RIPEMD-160 | keccak-256 | គ្មាន |
| Encoding | Base58Check | Hex (0x) | Base58 |
| Sig size | ~71 bytes | 65 bytes | 64 bytes |
| Deterministic | Yes (RFC 6979) | Impl-dependent | Always |
| Smart contracts | Script (limited) | EVM (Turing) | BPF (Turing) |
| Throughput | ~7 TPS | ~15 TPS | ~65,000 TPS |
