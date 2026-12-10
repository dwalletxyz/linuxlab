# Medium-Level Blockchain Cryptography Lab — Study Guide

> **Sources:** Mastering Bitcoin (Andreas M. Antonopoulos), Mastering Ethereum (Antonopoulos & Gavin Wood), Solana Documentation (https://solana.com/docs)

This guide covers the whole medium lab: what it builds on, how to run it, and
what each script teaches. The medium lab sits between the beginner lab
(`../blockchain/`) and the advanced lab (`../advanced/`). Every concept here is
drawn from a canonical chapter of one of the three sources above.

---

## Prerequisites

| Tool | Required Version | Check |
|------|-----------------|-------|
| openssl | 3.x | `openssl version` |
| python3 | 3.10+ | `python3 --version` |
| pycryptodome | any | `python3 -c "from Cryptodome.Hash import keccak"` |
| base58 (Python) | any | `python3 -c "import base58"` |

All scripts run offline. No network connection, no chain state, no testnet
funds — every key, signature, and hash is generated locally in a `generated/`
subdirectory next to the scripts.

```bash
# Verify all prerequisites in one go
openssl version
python3 --version
python3 -c "from Cryptodome.Hash import keccak; print('pycryptodome OK')"
python3 -c "import base58; print('base58 OK')"
```

---

## Directory Map

```
medium/
├── README.md                   ← lab index
├── bitcoin/
│   ├── bip39-mnemonic.sh       ← BIP39: entropy → checksum → words → PBKDF2 seed
│   ├── hd-wallet.sh            ← BIP32: HMAC-SHA512 master key + child derivation
│   ├── script-types.sh         ← P2PKH / P2SH / P2WPKH address construction
│   ├── merkle-tree.sh          ← double-SHA256 Merkle tree + SPV proof concept
│   └── utxo-model.md           ← UTXO deep dive with worked numeric examples
├── ethereum/
│   ├── keystore.sh             ← secp256k1 → keccak256 → EIP-55 → keystore JSON
│   ├── rlp-encode.sh           ← RLP rules + full legacy tx encoding
│   ├── tx-structure.md         ← legacy/EIP-1559 fields, v formula, EIP-2718
│   ├── eip712-sign.sh          ← EIP-712 typeHash + domainSeparator + signing
│   └── abi-encode.sh           ← function selector + ABI calldata encoding
└── solana/
    ├── pda-derive.sh           ← SHA256 PDA derivation + bump seed search
    ├── spl-token.sh            ← 82-byte Mint account Borsh layout
    ├── versioned-tx.sh         ← v0 message construction (compact-u16, ALTs)
    └── ed25519-verify.sh       ← Ed25519 sign/verify + Solana precompile layout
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

Each row is a full feedback loop: read the chapter, run the script, read the
hex output, and verify it against the book's description of the algorithm.

---

## How to Run the Lab

Run each chain's scripts in order. Bitcoin first: `bip39-mnemonic.sh`
produces the seed vocabulary that `hd-wallet.sh` consumes, so the order
matters for the narrative even though the scripts are self-contained.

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

The two `.md` deep dives (`bitcoin/utxo-model.md` and
`ethereum/tx-structure.md`) are reading, not scripts — open them alongside
the runs.

Notes from a full run:

- `bip39-mnemonic.sh` verifies the official BIP39 test vector
  (`abandon × 11 + about` → the 64-byte seed starting `5eb00bbd...`) and
  prints the PBKDF2 result.
- `hd-wallet.sh` uses that same test vector seed, derives the BIP32 master
  key `ce200fc53474d209...`, and walks path `m/44'/0'/0'/0/0`.
- `script-types.sh` builds a P2PKH address (`1LEFVf6gvK84Y...`), a P2SH
  address (`3GtTZwLrVTgg...`), and a P2WPKH witness program from one keypair.
- `merkle-tree.sh` builds a 5-leaf tree (odd count → duplicate-last-node
  rule) and prints the root `dd37c8850d658b39...`.
- The Ethereum scripts each end with a verification step: MAC round-trip for
  the keystore, signature verify for EIP-712, and byte-count checks for
  RLP and ABI.
- The Solana scripts end with tamper tests (Ed25519 wrong-message rejection)
  and a structural check (first byte `0x80` for a v0 message).

---

## What "Medium" Adds Over the Beginner Lab

The beginner lab (`../blockchain/`) covers the primitives in isolation: hash a
string, generate a secp256k1 key, sign a message, base58-encode a payload.
The medium lab assembles those primitives into the structures real wallets
and nodes actually use:

- **Wallets**: BIP39 mnemonics and BIP32 HD derivation — the mechanism
  behind the 12/24-word backup phrase.
- **Addresses**: full P2PKH/P2SH/P2WPKH script construction, and the
  keccak256 → EIP-55 Ethereum checksum address.
- **Transactions**: RLP-encoded legacy transactions, EIP-155 replay
  protection, EIP-1559 dynamic fees, and Solana's v0 message format.
- **Verification**: Merkle trees and SPV proofs (how light clients trust
  without full blocks), and the Ed25519 precompile layout (how Solana
  verifies signatures natively).
- **Binary formats**: ABI calldata, Borsh-serialized SPL Mint accounts, and
  compact-u16 — the encodings you see in block explorers and tx hex dumps.

In short: the beginner lab answers "what is a hash and a signature?" and the
medium lab answers "how do Bitcoin, Ethereum, and Solana actually use them?"

---

## What the Advanced Lab Will Cover

The advanced lab (`../advanced/`) continues the trajectory:

- **Bitcoin Taproot** — Schnorr signatures, MAST, key-path vs script-path spending.
- **Ethereum state trie** — Merkle Patricia Trie structure and MPT inclusion proofs.
- **Solana account compression** — Merkle tree state, concurrent merkle trees.
- **Cross-chain bridges** — threshold signature schemes and their trust models.

---

## Study Checklist

- [ ] Explain why 128 bits of entropy produces exactly 12 BIP39 words.
- [ ] Derive a hardened child key from a master key and state why the `0x00`
      prefix differs between hardened and normal derivation.
- [ ] Build a P2PKH address from a public key and verify the version byte.
- [ ] Walk a 5-leaf Merkle tree and explain the duplicate-last-node rule.
- [ ] Compute a transaction fee from inputs and outputs with no fee field.
- [ ] Produce an EIP-55 checksummed address and explain the keccak256 rule.
- [ ] RLP-encode a legacy transaction and locate the EIP-155 chainId fields.
- [ ] State the EIP-155 `v` formula and what each term protects against.
- [ ] Assemble an EIP-712 signing hash from typeHash + domainSeparator.
- [ ] ABI-encode `transfer(address,uint256)` and count the 68 bytes.
- [ ] Derive a PDA, explain the bump seed, and why it must be off-curve.
- [ ] Decode an 82-byte SPL Mint account field by field.
- [ ] Explain compact-u16 and why Solana uses it for array lengths.

---

## References

- Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5, 8, Appendix B
- Solana Documentation — https://solana.com/docs
- BIP-39, BIP-32, BIP-44, BIP-141, BIP-173 — https://github.com/bitcoin/bips
- EIP-55, EIP-155, EIP-1559, EIP-2718, EIP-712 — https://eips.ethereum.org
