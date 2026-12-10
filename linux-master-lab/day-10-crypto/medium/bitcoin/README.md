# Bitcoin — Medium Lab

> **Source:** Mastering Bitcoin by Andreas M. Antonopoulos

This section builds on the beginner Bitcoin scripts, introducing HD wallets, BIP39 mnemonics, script types, Merkle tree construction, and the UTXO model in depth.

---

## Files

| File | Description | Book Chapter |
|------|-------------|-------------|
| `bip39-mnemonic.sh` | BIP39 entropy → checksum → 11-bit chunking → word indices → PBKDF2 seed | Ch. 5 — Mnemonic Code Words |
| `hd-wallet.sh` | HMAC-SHA512 master key derivation, hardened vs normal child keys, BIP44 path | Ch. 5 — HD Wallets (BIP-32/BIP-44) |
| `script-types.sh` | P2PKH (1...), P2SH (3...), P2WPKH (bc1q...) address construction | Ch. 7 — Advanced Transactions and Scripting |
| `merkle-tree.sh` | Double-SHA256 Merkle tree, duplicate-leaf rule, SPV proof concept | Ch. 9 — The Blockchain (Merkle Trees) |
| `utxo-model.md` | UTXO deep dive: inputs, outputs, fees, change, comparison to Ethereum accounts | Ch. 6 — Transactions |

---

## Key Cryptographic Concepts

### HD Wallets (BIP32/BIP44)
A single 64-byte seed generates an infinite tree of key pairs via HMAC-SHA512. The chain code acts as a one-way tweak so child keys cannot derive the parent. Hardened derivation (`i ≥ 2^31`) gives additional security by preventing a leaked child key from compromising siblings.

### BIP39 Mnemonic Codes
Human-readable backups for HD wallet seeds. 128 bits of entropy + 4 checksum bits = 132 bits → 12 groups of 11 bits → 12 indices into the 2048-word wordlist. The mnemonic is then stretched into a 512-bit seed via PBKDF2-HMAC-SHA512 (2048 iterations).

### Bitcoin Script Types
Bitcoin's scripting language (`Script`) is stack-based and intentionally not Turing-complete. The three core address types differ in how they commit to the spending conditions:
- **P2PKH**: directly commits to a public key hash
- **P2SH**: commits to a redeem script hash (conditions hidden until spend time)
- **P2WPKH**: SegWit version — moves the witness (signature) data outside the base transaction

### Merkle Trees
Every Bitcoin block header contains a 32-byte Merkle root committing to all transactions. Building the tree uses double-SHA256 at every level. When the node count is odd, the last node is duplicated (Bitcoin protocol rule, source of CVE-2012-2459).

### UTXO Model
Bitcoin has no accounts or balances — only unspent outputs. Wallets sum all UTXOs owned by their keys. Fees are implicit: `fee = sum(inputs) - sum(outputs)`.

---

## Recommended Running Order

```bash
bash bip39-mnemonic.sh   # start here — generates the seed used by hd-wallet.sh
bash hd-wallet.sh        # derives keys from the BIP39 test vector
bash script-types.sh     # constructs addresses from a generated keypair
bash merkle-tree.sh      # builds a Merkle tree from hardcoded TXIDs
# utxo-model.md is a markdown reference — open in a viewer
```

---

## Prerequisites

- `openssl` 3.x
- `python3` 3.10+
- `python3 -c "import base58"` (base58 package installed)
