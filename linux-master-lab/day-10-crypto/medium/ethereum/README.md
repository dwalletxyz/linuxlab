# Ethereum — Medium Lab

> **Source:** Mastering Ethereum by Andreas M. Antonopoulos & Gavin Wood

This section extends the beginner Ethereum scripts with keystore file generation, RLP encoding, ABI calldata construction, EIP-712 typed signing, and a deep-dive into transaction structure.

---

## Files

| File | Description | Book Chapter |
|------|-------------|-------------|
| `keystore.sh` | secp256k1 key → keccak256 → EIP-55 address → scrypt KDF → keystore JSON | Ch. 5 — Keys, Addresses |
| `rlp-encode.sh` | RLP encoding rules implemented in Python, encodes a full legacy tx, signing hash | Appendix B — RLP Encoding |
| `tx-structure.md` | Legacy vs EIP-1559 tx fields, v formula, ecrecover, typed envelope (EIP-2718) | Ch. 5 — Digital Signatures |
| `eip712-sign.sh` | EIP-712 typeHash, domainSeparator, hashStruct, 0x1901 prefix, openssl signing | Ch. 5 — EIP-712 Typed Data |
| `abi-encode.sh` | Function selector (keccak256), static ABI encoding (address, uint256), dynamic (string) | Ch. 8 — Smart Contracts |

---

## Key Cryptographic Concepts

### keccak256 vs SHA3-256
Ethereum uses **keccak256** — the original NIST submission before the SHA-3 standard changed the domain separation constant. `hashlib.sha3_256` in Python produces SHA3-256, which gives **different output** for the same input. This lab uses `pycryptodome`'s `Cryptodome.Hash.keccak` for correct keccak256.

### RLP (Recursive Length Prefix)
Ethereum's universal serialization format. Only two types: byte strings and lists. No schema needed — the type tag is embedded in the first byte of each encoded item. Integer 0 encodes as the empty string (0x80), not 0x00.

### ABI Encoding
The binary format for function calls sent to smart contracts. The first 4 bytes are the function selector (keccak256 of the canonical signature). Static types (address, uint256) are padded to 32 bytes. Dynamic types (string, bytes) use head/tail encoding with offset pointers.

### EIP-712 Typed Signing
Structured data signing that makes transactions human-readable in wallet UIs. Each type has a `typeHash` = keccak256(type_string). The final hash is `keccak256(0x1901 || domainSeparator || hashStruct)`. The domain separator binds the signature to a specific application and chain.

### Keystore (Web3 Secret Storage)
Encrypted private key storage. The private key is encrypted with AES-128-CTR, the encryption key is derived from a user password using scrypt (n=262144 for production), and a MAC protects against tampering. The address stored is EIP-55 mixed-case checksummed.

---

## Recommended Running Order

```bash
bash keystore.sh      # generates a keypair and shows keystore JSON structure
bash rlp-encode.sh    # encodes a legacy transaction with RLP
bash eip712-sign.sh   # builds and signs an EIP-712 typed data hash
bash abi-encode.sh    # constructs ERC-20 transfer() calldata
# tx-structure.md is a markdown reference — open in a viewer
```

---

## Prerequisites

- `openssl` 3.x
- `python3` 3.10+
- `python3 -c "from Cryptodome.Hash import keccak"` (pycryptodome installed)
