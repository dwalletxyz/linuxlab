# ◎ Solana — Full Cryptographic Features List

## 1. Key Cryptography: Ed25519

### 1.1 Curve: Ed25519 (Twisted Edwards form of Curve25519)
- Full name: Edwards25519 — defined over GF(2²⁵⁵ − 19)
- Curve equation: −x² + y² = 1 − (121665/121666)x²y²
- Base point order: 2²⁵² + 27742317777372353535851937790883648493
- Private key (seed): 32 random bytes
- Public key: 32 bytes (compressed point on curve, always fits in 32 bytes)
- Security level: ~128-bit (equivalent to ~3072-bit RSA)

### 1.2 Key Formats
| Format | Size | Description |
|---|---|---|
| Seed (private) | 32 bytes | Random entropy, the actual secret |
| Keypair (JSON) | 64 bytes | Seed + public key concatenated |
| Public key | 32 bytes | Point on Ed25519 curve |
| Address (base58) | 32–44 chars | Base58 of the 32-byte public key |

### 1.3 solana-keygen Formats
```bash
# JSON keypair array format: [b1, b2, ..., b64]
# First 32 bytes: private seed
# Last 32 bytes: public key
cat ~/solana-keypair.json | python3 -c "
import json, sys, base64
data = json.load(sys.stdin)
priv = bytes(data[:32])
pub  = bytes(data[32:])
print('Private (hex):', priv.hex())
print('Public  (hex):', pub.hex())
"
```

---

## 2. Address System

### 2.1 Solana Address = Base58(public key)
```
Ed25519 Public Key (32 bytes)
        ↓  Bitcoin-alphabet Base58 encoding
Solana Address (43–44 characters typically)
```

No hashing, no checksum step, no version byte — the address IS the public key.
This enables on-chain public key recovery without additional computation.

### 2.2 Base58 Alphabet
`123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz`
- 58 characters (0, O, I, l omitted)
- Same alphabet as Bitcoin (but no checksum for Solana)

### 2.3 Vanity Addresses
```bash
# Generate address starting with "Sol"
solana-keygen grind --starts-with Sol:1

# Multiple prefixes
solana-keygen grind --starts-with abc:1 --starts-with def:1
```

---

## 3. Digital Signatures: EdDSA

### 3.1 Signature Algorithm
EdDSA on Ed25519 with SHA-512 internally:
```
1. Nonce: r = SHA-512(private_seed_second_half || message)
2. R = r × B (base point multiplication)
3. S = (r + SHA-512(R || public_key || message) × private_key) mod l
4. Signature = R (32 bytes) + S (32 bytes) = 64 bytes
```

Key properties:
- **Deterministic**: same key + same message always gives same signature (no random nonce)
- **No k-reuse vulnerability**: the nonce r is derived deterministically from the key and message
- **Faster batch verification**: verify many signatures simultaneously using curve properties

### 3.2 Multi-Signature Support
Solana supports native multi-sig via multiple signers on a single transaction:
```
Transaction can require signatures from accounts [A, B, C]
Threshold: all 3 must sign (or any subset, depending on program logic)
```

### 3.3 Nonce-Based Transactions (Durable Nonces)
- Replaces the recent blockhash with a durable nonce account
- Allows pre-signing transactions for later submission
- Uses a system program-owned account to store the nonce value

---

## 4. Program Derived Addresses (PDAs)

PDAs are deterministic addresses with **no corresponding private key** — they cannot sign independently.

### 4.1 Derivation
```python
import hashlib

def find_program_address(seeds: list[bytes], program_id: bytes):
    for nonce in range(255, -1, -1):
        seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
        hash_result = hashlib.sha256(seed_data).digest()
        # Valid PDA must be OFF the Ed25519 curve
        if not is_on_ed25519_curve(hash_result):
            return hash_result, nonce
    raise Exception("Could not find valid PDA")
```

### 4.2 Common PDA Patterns
| Pattern | Seeds | Use Case |
|---|---|---|
| Associated Token Account | [wallet, token_program, mint] | Per-user token storage |
| Metadata account (Metaplex) | ["metadata", program, mint] | NFT metadata |
| Escrow account | ["escrow", user, id] | Trade escrow |
| Config account | ["config", program] | Program configuration |

---

## 5. SPL Token Cryptography

The Solana Program Library (SPL) token standard:

### 5.1 Token Mint Account
- Authority: secp256k1 or Ed25519 keypair controls minting
- Freeze authority: can freeze token accounts
- Decimals: defines smallest unit (like wei for ETH)

### 5.2 Associated Token Accounts (ATAs)
```
ATA address = PDA([
    wallet_address,          (32 bytes)
    TOKEN_PROGRAM_ID,        (32 bytes)
    mint_address             (32 bytes)
], ASSOCIATED_TOKEN_PROGRAM_ID)
```
Every wallet has one canonical ATA per token type.

### 5.3 Token-2022 (New Token Standard)
Extensions with cryptographic features:
| Extension | Crypto Used |
|---|---|
| Transfer hooks | PDA-gated callbacks |
| Confidential transfers | ElGamal encryption + ZK proofs |
| Permanent delegate | Authority signature check |
| Non-transferable | Soulbound enforcement |

---

## 6. Proof of History (PoH)

Solana's unique consensus innovation:

### 6.1 Verifiable Delay Function (VDF)
```
hash_0 = SHA-256(initial_value)
hash_1 = SHA-256(hash_0)
hash_2 = SHA-256(hash_1)
...
hash_n = SHA-256(hash_{n-1})
```
- Each hash is the SHA-256 of the previous one
- Transactions are mixed in by inserting their hash at a specific sequence number
- Proves that time passed between events (SHA-256 cannot be parallelized for sequential hashing)
- Validators can verify the sequence quickly in parallel, but it must be generated sequentially

### 6.2 PoH + PoS Integration
- Leader schedule determined by stake weight
- Each leader generates PoH sequence during their slot
- Other validators verify and vote on the sequence
- Tower BFT (Byzantine Fault Tolerant) consensus built on top

---

## 7. Solana Program (Smart Contract) Security

### 7.1 Sysvar: Clock, Rent, SlotHashes
- **SlotHashes**: recent 512 slot hashes, used as entropy source
- **Clock**: slot, epoch, unix_timestamp for time-based logic
- Programs must validate these carefully (oracle manipulation risks)

### 7.2 Account Ownership Checks
Every account has an owner program. Security patterns:
```rust
// Always verify account ownership
if account.owner != expected_program_id {
    return Err(ProgramError::IncorrectProgramId);
}

// Verify signer authority
if !authority.is_signer {
    return Err(ProgramError::MissingRequiredSignature);
}
```

---

## 8. Comparison Summary: Bitcoin vs Ethereum vs Solana

| Feature | Bitcoin (BTC) | Ethereum (ETH) | Solana (SOL) |
|---|---|---|---|
| Curve | secp256k1 | secp256k1 | Ed25519 |
| Sig algorithm | ECDSA | ECDSA | EdDSA |
| Address hash | SHA256+RIPEMD160 | keccak-256 | None |
| Address encoding | Base58Check | Hex (0x) | Base58 |
| Sig size | ~71 bytes | 65 bytes | 64 bytes |
| Deterministic | Yes (RFC 6979) | Impl-dependent | Always |
| Batch verify | No | No | Yes |
| Consensus crypto | SHA-256 PoW | BLS12-381 PoS | SHA-256 VDF + PoS |
| Smart contracts | Stack-based Script | EVM (Turing) | BPF (Turing) |
| PDAs / CREATE2 | No | CREATE2 | PDAs |
| Throughput | ~7 TPS | ~15 TPS | ~65,000 TPS |
