# Day 10 — Blockchain Cryptography Lab: Medium Level

This lab extends the beginner blockchain scripts with deeper cryptographic concepts drawn from three canonical sources:
- **Mastering Bitcoin** by Andreas M. Antonopoulos
- **Mastering Ethereum** by Andreas M. Antonopoulos & Gavin Wood
- **Solana Documentation** (https://solana.com/docs)

It assumes familiarity with the beginner lab (`../blockchain/`) and covers the algorithms behind real wallet implementations.

---

## Prerequisites

| Tool | Required Version | Check |
|------|-----------------|-------|
| openssl | 3.x | `openssl version` |
| python3 | 3.10+ | `python3 --version` |
| pycryptodome | any | `python3 -c "from Cryptodome.Hash import keccak"` |
| base58 (Python) | any | `python3 -c "import base58"` |

---

## Directory Structure

```
medium/
├── README.md                   ← this file
├── bitcoin/
│   ├── README.md
│   ├── bip39-mnemonic.sh       ← BIP39: entropy → checksum → words → PBKDF2 seed
│   ├── hd-wallet.sh            ← BIP32: HMAC-SHA512 master key + child derivation
│   ├── script-types.sh         ← P2PKH / P2SH / P2WPKH address construction
│   ├── merkle-tree.sh          ← Double-SHA256 Merkle tree + SPV proof concept
│   └── utxo-model.md           ← UTXO deep dive with worked numeric examples
├── ethereum/
│   ├── README.md
│   ├── keystore.sh             ← secp256k1 → keccak256 → EIP-55 → keystore JSON
│   ├── rlp-encode.sh           ← RLP encoding rules + full legacy tx encoding
│   ├── tx-structure.md         ← Legacy/EIP-1559 fields, v formula, EIP-2718
│   ├── eip712-sign.sh          ← EIP-712 typeHash + domainSeparator + signing
│   └── abi-encode.sh           ← Function selector + ABI calldata encoding
└── solana/
    ├── README.md
    ├── pda-derive.sh           ← SHA256 PDA derivation + bump seed search
    ├── spl-token.sh            ← 82-byte Mint account Borsh layout
    ├── versioned-tx.sh         ← v0 transaction construction (compact-u16, ALTs)
    └── ed25519-verify.sh       ← Ed25519 sign/verify + Solana precompile layout
```

---

## Quick Start

Run each chain's scripts in order:

```bash
# Bitcoin
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh

# Ethereum
bash ethereum/keystore.sh
bash ethereum/rlp-encode.sh
bash ethereum/eip712-sign.sh
bash ethereum/abi-encode.sh

# Solana
bash solana/ed25519-verify.sh
bash solana/pda-derive.sh
bash solana/spl-token.sh
bash solana/versioned-tx.sh
```

---

## Learning Goals

| Concept | Script | Book / Docs Chapter |
|---------|--------|---------------------|
| BIP39 mnemonic entropy → words | `bitcoin/bip39-mnemonic.sh` | MB Ch. 5 — Mnemonic Code Words |
| BIP32 HD wallet key derivation | `bitcoin/hd-wallet.sh` | MB Ch. 5 — HD Wallets |
| Bitcoin script types (P2PKH/P2SH/P2WPKH) | `bitcoin/script-types.sh` | MB Ch. 7 — Transactions |
| Bitcoin Merkle tree construction | `bitcoin/merkle-tree.sh` | MB Ch. 9 — The Blockchain |
| UTXO model, fees, and SegWit weight | `bitcoin/utxo-model.md` | MB Ch. 6 — Transactions |
| Ethereum keystore + EIP-55 checksum | `ethereum/keystore.sh` | ME Ch. 5 — Keys, Addresses |
| RLP encoding + EIP-155 replay protection | `ethereum/rlp-encode.sh` | ME Appendix B, Ch. 5 |
| Ethereum transaction field structure | `ethereum/tx-structure.md` | ME Ch. 5 — Digital Signatures |
| EIP-712 typed data signing | `ethereum/eip712-sign.sh` | ME Ch. 5 — EIP-712 |
| ABI calldata encoding | `ethereum/abi-encode.sh` | ME Ch. 8 — Smart Contracts |
| Solana PDA derivation + bump seed | `solana/pda-derive.sh` | Solana Docs — PDAs |
| SPL Token Mint account layout | `solana/spl-token.sh` | Solana Docs — SPL Token |
| Versioned transaction (v0) construction | `solana/versioned-tx.sh` | Solana Docs — Versioned Tx |
| Ed25519 signing + precompile layout | `solana/ed25519-verify.sh` | Solana Docs — Ed25519 Program |

---

## What's Next

The **advanced lab** (`../advanced/`) will cover:
- Bitcoin Taproot (Schnorr signatures, MAST, key-path vs script-path spending)
- Ethereum state trie (Merkle Patricia Trie, MPT proofs)
- Solana account compression (Merkle tree state, concurrent trees)
- Cross-chain bridges and threshold signature schemes

---

## Notes

- All scripts use `pycryptodome` for real keccak256 (not `hashlib.sha3_256`).
- No network connections are made — everything runs offline from generated keys.
- Generated files (keys, signatures) are stored in each chain's `generated/` subdirectory.
