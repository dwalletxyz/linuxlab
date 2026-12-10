# Ξ Ethereum — Full Cryptographic Features List

## 1. Key Cryptography

### 1.1 Elliptic Curve: secp256k1 (same as Bitcoin)
- Same curve, same key generation as Bitcoin
- Private key: 32 random bytes
- Public key: 64 bytes (uncompressed, without 04 prefix — Ethereum always uses uncompressed)
- Key derivation: ECDH, HD wallets via BIP32/BIP44 (path: m/44'/60'/0'/0/index)

### 1.2 Address Derivation (Different from Bitcoin)
```
1. Private key → secp256k1 × G → Public key (64 bytes, no prefix)
2. keccak-256(public key bytes) = 32 bytes
3. Take the LAST 20 bytes → Raw address
4. Prepend 0x → Ethereum address (42 chars total)
```

### 1.3 EIP-55 Checksum Address
- Lowercase address string → keccak-256 → use nibbles to decide upper/lower case
- If hash nibble ≥ 8 → uppercase the character; else → lowercase
- Provides built-in typo detection without changing the address value

---

## 2. Hashing: keccak-256

Ethereum uses keccak-256 for essentially everything:

| Use Case | Input | Output |
|---|---|---|
| Address from pubkey | 64-byte uncompressed public key | 32-byte hash → take last 20 bytes |
| Transaction hash | RLP-encoded transaction | 32-byte tx hash |
| Block hash | RLP-encoded block header | 32-byte block hash |
| Storage slot | abi.encode(key, slot_index) | 32-byte storage location |
| Event topic | Event signature string | 32-byte topic hash |
| EIP-712 | Structured typed data encoding | 32-byte signing hash |
| Function selector | Function signature string | First 4 bytes of keccak hash |

```bash
# Function selector example
# keccak256("transfer(address,uint256)") → first 4 bytes
python3 -c "
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(b'transfer(address,uint256)')
print('Full hash:    ', k.hexdigest())
print('Selector (4b):', k.hexdigest()[:8])
"
```

---

## 3. Transaction Signing

### 3.1 Transaction Types
| Type | EIP | Features |
|---|---|---|
| Legacy (type 0) | Pre-EIP-2718 | gasPrice field |
| EIP-2930 (type 1) | EIP-2930 | Access lists |
| EIP-1559 (type 2) | EIP-1559 | maxFeePerGas + maxPriorityFeePerGas |
| EIP-4844 (type 3) | EIP-4844 | Blob data for L2 rollups |

### 3.2 ECDSA Signing Process
```
1. RLP-encode the transaction fields
2. z = keccak-256(rlp_encoded_tx)
3. Sign z with ECDSA using private key
4. Signature = (r, s, v) — 65 bytes total
   r = 32 bytes, s = 32 bytes, v = 1 byte (27 or 28, or chain-adjusted)
```

### 3.3 Replay Protection (EIP-155)
- v = chainId × 2 + 35 (or 36) prevents replaying a transaction on another chain
- Ethereum mainnet chainId = 1

### 3.4 Signature Recovery
- From `(r, s, v)` and the hash, the public key (and therefore address) can be recovered
- This is how `ecrecover()` works in Solidity
- Used for gasless transactions, meta-transactions (EIP-2771)

---

## 4. Message Signing

### 4.1 EIP-191: Personal Sign
```
Prefix: "\x19Ethereum Signed Message:\n" + str(len(message))
Hash:   keccak-256(prefix + message)
Sign:   ECDSA(hash, private_key) → (r, s, v)
```
The prefix prevents transactions from being signed as messages (cross-protocol replay attack prevention).

### 4.2 EIP-712: Typed Structured Data
```
1. Define type hash:   keccak-256(TypeString)
2. Hash each field:    keccak-256(abi.encode(type_hash, ...field_values))
3. Domain separator:   keccak-256(domainTypeHash || encodedDomainValues)
4. Final hash:         keccak-256("\x19\x01" + domain_separator + struct_hash)
5. Sign the final hash with ECDSA
```

---

## 5. Smart Contract Cryptography

### 5.1 ABI Encoding
Calldata and storage use ABI (Application Binary Interface) encoding:
- Fixed types: padded to 32 bytes
- Dynamic types: offset pointer + length + data
- Function calls: 4-byte selector + encoded parameters

### 5.2 Storage Slot Layout
```
Mapping value location: keccak-256(abi.encode(key, slot))
Struct fields:          base_slot + field_offset
Dynamic arrays:         keccak-256(slot) + index
```

### 5.3 CREATE2 Address Derivation
```
address = keccak-256(0xff || deployer_address || salt || keccak-256(initcode))
                    → last 20 bytes
```
Allows predicting a contract's address before deployment.

---

## 6. Ethereum 2.0 / Proof of Stake Cryptography

### 6.1 BLS12-381 Signatures (Validators)
- Different curve from secp256k1 — chosen for signature aggregation efficiency
- 48-byte public keys, 96-byte signatures
- Hundreds of validator signatures aggregated into ONE signature (BLS aggregation)
- Used for attestations, block proposals, sync committee

### 6.2 Validator Keys
- **Signing key**: BLS12-381 private key (signs attestations, blocks)
- **Withdrawal key**: secp256k1 (controls ETH withdrawal — the wallet key)
- Separation allows hot signing key with cold withdrawal key

### 6.3 Verifiable Random Function (VRF)
- Used to shuffle validators into committees
- Based on BLS signatures over the RANDAO beacon chain value

---

## 7. Layer 2 / Rollup Cryptography

| L2 Type | Mechanism | Crypto Used |
|---|---|---|
| Optimistic Rollup | Fraud proofs | Re-execute EVM, keccak-256 |
| ZK-Rollup | Validity proofs | zk-SNARKs (Groth16, PLONK) |
| Validium | Off-chain data + ZK | zk-SNARKs + data availability |
| State channels | Multi-sig + timelock | ECDSA + hash locks |

### Zero-Knowledge Proofs (zk-SNARKs)
- Prove computation was done correctly without revealing inputs
- Ethereum uses zk-SNARKs for: ZK-Rollups (zkSync, StarkNet, Polygon zkEVM)
- Pairing-friendly curves: BN254 (alt_bn128), BLS12-381
- EIP-196/197: Precompiles for elliptic curve operations on BN254

---

## 8. Ethereum Improvement Proposals (Crypto-Relevant EIPs)

| EIP | Title | Crypto Feature |
|---|---|---|
| EIP-55 | Mixed-case address checksum | keccak-256 checksum |
| EIP-155 | Simple Replay Attack Protection | chainId in v |
| EIP-191 | Signed Data Standard | Personal message signing |
| EIP-712 | Typed Structured Data | Structured data signing |
| EIP-1271 | Contract Signature Validation | isValidSignature() |
| EIP-2098 | Compact Signature Representation | 64-byte compact sig |
| EIP-2718 | Typed Transaction Envelope | Multiple tx types |
| EIP-4337 | Account Abstraction | Signature abstraction |
| EIP-4844 | Proto-Danksharding | KZG polynomial commitments |
