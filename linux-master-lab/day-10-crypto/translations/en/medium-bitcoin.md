# Bitcoin — Medium Lab Study Guide

> **Source:** Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5 (Wallets), Ch. 6 (Transactions), Ch. 7 (Advanced Transactions and Scripting), Ch. 9 (The Blockchain)

This guide walks through the four Bitcoin scripts of the medium lab and the
UTXO deep dive, with the real hex and addresses a lab run produces.

---

## Files and Chapter Map

| File | Description | Book Chapter |
|------|-------------|-------------|
| `bip39-mnemonic.sh` | BIP39 entropy → checksum → 11-bit chunking → word indices → PBKDF2 seed | Ch. 5 — Mnemonic Code Words |
| `hd-wallet.sh` | HMAC-SHA512 master key derivation, hardened vs normal child keys, BIP44 path | Ch. 5 — HD Wallets (BIP-32/BIP-44) |
| `script-types.sh` | P2PKH (1...), P2SH (3...), P2WPKH (bc1q...) address construction | Ch. 7 — Advanced Transactions and Scripting |
| `merkle-tree.sh` | double-SHA256 Merkle tree, duplicate-leaf rule, SPV proof concept | Ch. 9 — The Blockchain (Merkle Trees) |
| `utxo-model.md` | UTXO deep dive: inputs, outputs, fees, change, comparison to Ethereum accounts | Ch. 6 — Transactions |

```bash
# Run in this order — bip39 produces the seed hd-wallet consumes
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh
```

---

## BIP39 Mnemonic Generation

A BIP39 mnemonic is a human-readable backup for a wallet seed. The pipeline:

1. Generate 128 bits of entropy (16 random bytes → 12 words; 256 bits → 24 words).
2. Compute `SHA256(entropy)` and take the first `ENT/32` bits (4 bits for
   128-bit entropy) as the checksum.
3. Concatenate entropy bits + checksum bits → 132 bits.
4. Split into 12 groups of 11 bits; each 11-bit group is an index (0–2047)
   into the 2048-word BIP39 wordlist.
5. Stretch the mnemonic into a 512-bit seed with
   `PBKDF2-HMAC-SHA512(mnemonic, passphrase, 2048 iterations)`.

From a lab run of `bip39-mnemonic.sh`:

```
Entropy (hex, 128 bits):  43cdeea6e5dc45c8be49c3d87f2316b7
SHA256(entropy):          1d814ce7eb701750672006d9318f565d...
Checksum (first 4 bits):  0001

Word  1: bits=01000011110  → index= 542
Word  2: bits=01101111011  → index= 891
Word  3: bits=10101001101  → index=1357
...12 words total (each word encodes 11 bits of the 132)
```

The official BIP39 test vector the script verifies:

```
Mnemonic: abandon abandon abandon abandon abandon abandon
          abandon abandon abandon abandon abandon about
Password: (empty)
PBKDF2-SHA512 seed (64 bytes):
5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc1
9a5ac40b389cd370d086206dec8aa6c43daea6690f20ad3d8d48b2d2ce9e38e4
```

The 4 checksum bits make up roughly 1/33 of the entropy, so a mistyped
word is detected with high probability at restore time. The passphrase
(often called the "25th word") adds a second secret that is never written
down with the mnemonic.

---

## BIP32 HD Wallet Derivation

A single 64-byte seed generates an entire tree of key pairs. The core
primitive is HMAC-SHA512:

```
I = HMAC-SHA512(key = chain_code, data = parent_key_material || index)
IL (left 32 bytes) = child private key
IR (right 32 bytes) = child chain code
```

The master key is bootstrapped with a fixed HMAC key:

```
I = HMAC-SHA512(key = 'Bitcoin seed', data = seed)
```

From `hd-wallet.sh`, using the BIP39 test vector seed above:

```
Master private key (IL): ce200fc53474d209adbba6b9b4696a2bc3fb507bfb97ab8f7422aaff29ef459c
Master chain code (IR):  69174b4beb0ad18a6e9eed6c8fcb0f97689fde5262741d2726653e8dfa63a323
Compressed pubkey:       0208456cb247fa452d3e5d5264dfb77802049d23b52ea6c230e932f19e88c8a4c8
hash160(pubkey):         31295dee8f890dad76dfc347ede49002aa6b4c1e
```

### Hardened vs Normal Derivation

| Derivation | Index range | HMAC data | Derivable from parent public key? |
|---|---|---|---|
| Normal | 0 … 2³¹−1 | `pubkey (33 bytes) || index` | Yes |
| Hardened | 2³¹ … 2³²−1 | `0x00 || privkey (32 bytes) || index` | No |

The `0x00` prefix pads the 32-byte private key to the 33-byte width of a
compressed public key, so the two data formats are unambiguous. Hardened
keys protect the parent: a leaked extended public key (pubkey + chain code)
can derive normal children but not hardened ones, so hardened levels are
where the tree's security boundary sits.

### BIP44 Paths

```
m / purpose' / coin_type' / account' / change / address_index
m / 44'      / 0'         / 0'       / 0      / 0
```

- `44'` — BIP44 purpose
- `0'` — coin type 0 = Bitcoin mainnet
- `0'` — account 0
- `0` — change: 0 = receive addresses, 1 = change addresses
- `0` — address index 0

Wallets like Electrum, Ledger, and Trezor restore an entire wallet from the
seed by replaying this path deterministically.

---

## Script Types: P2PKH, P2SH, P2WPKH

Bitcoin's Script is a stack-based, intentionally non-Turing-complete
language. Locking scripts (`scriptPubKey`) commit to spending conditions;
unlocking scripts (`scriptSig`/witness) satisfy them.

From a `script-types.sh` run, all from one keypair:

```
Compressed public key: 024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf54
```

### P2PKH — Pay to Public Key Hash

```
scriptPubKey = OP_DUP OP_HASH160 <hash160(pubkey)> OP_EQUALVERIFY OP_CHECKSIG
hex: 76a914d2ebe57d8bc5fe5751c45babb3d535fe26116f8288ac

hash160 = RIPEMD160(SHA256(pubkey)) = d2ebe57d8bc5fe5751c45babb3d535fe26116f82
Address = Base58Check(0x00 || hash160) = 1LEFVf6gvK84YeuBAxDdGtgFR6gozxxXZ3
```

The version byte `0x00` produces the leading `1`.

### P2SH — Pay to Script Hash (BIP16)

P2SH commits to the *hash of a redeem script*, hiding the conditions until
spend time (multisig is the classic use):

```
Redeem script (1-of-1 multisig):
5121024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf5451ae
  OP_1 (0x51) <pubkey> OP_1 (0x51) OP_CHECKMULTISIG (0xae)

hash160(redeemScript) = a6b3de95d8e2620425c1a51fc210932176b8147d
scriptPubKey: a914a6b3de95d8e2620425c1a51fc210932176b8147d87
Address = Base58Check(0x05 || hash160) = 3GtTZwLrVTggntUsZWbzRPCj3txSui7Mm1
```

The version byte `0x05` produces the leading `3`.

### P2WPKH — Pay to Witness Public Key Hash (SegWit, BIP141)

```
scriptPubKey = OP_0 <20-byte witness program>
hex: 0014d2ebe57d8bc5fe5751c45babb3d535fe26116f82
```

`0x00` is the witness version, `0x14` pushes the 20-byte hash160. Bech32
encoding (BIP173) turns this into a `bc1q...` address via 5-bit group
conversion and a BCH checksum over the `bc` human-readable part. SegWit
moves the signature data into a separate witness field, which fixes
transaction malleability and discounts witness bytes in the weight
calculation (see the UTXO section below).

---

## Merkle Trees and SPV Proofs

Every block header carries a 32-byte Merkle root committing to all
transactions. Each internal node is:

```
node = SHA256(SHA256(left || right))
```

**Odd-level rule:** when a level has an odd node count, the last node is
duplicated. This Satoshi-client rule was the source of CVE-2012-2459
(Merkle tree malleability), so SPV clients must also verify TXID uniqueness.

From `merkle-tree.sh` (5 leaves, two duplicate events):

```
Level 1: b848364e57d18acd...  94f482e7a33133b6...  1a8d7b67833ca467...
Level 2: 7ed712814b3876463ae3a583777f2b7cd17fd8f8838e73eb5c81b5ff1ca37a9d
         fe766c04d834cd050976f729154cd64d0886910520382a7fd96844ebfcfe0297
MERKLE ROOT: dd37c8850d658b39db71aa00d1e8354c952c6070aebfcdc46d095de074bf9c73
```

The SPV proof for TXID 2 needs only 3 sibling hashes — `O(log2 N)`, about
12 hashes for a 4096-transaction block. An SPV client (BIP37, and the
block filters of BIP157/158) verifies transaction inclusion against the
Merkle root in the 80-byte block header without downloading the block.

---

## UTXO Model — Worked Examples

> Mastering Bitcoin Ch. 6. Full treatment in `medium/bitcoin/utxo-model.md`.

Bitcoin has no accounts or balances — only unspent transaction outputs
(UTXOs), each an indivisible chunk of satoshis locked to a script. A wallet
balance is the sum of UTXOs its keys can spend.

### 3-Input, 2-Output Transaction

Alice sends 0.75 BTC to Bob from three owned UTXOs:

| UTXO | txid | vout | Value (satoshis) |
|------|------|------|------------------|
| A | `aa1234...` | 0 | 30,000,000 (0.30 BTC) |
| B | `bb5678...` | 1 | 25,000,000 (0.25 BTC) |
| C | `cc9abc...` | 0 | 22,000,000 (0.22 BTC) |
| **Total in** | | | **77,000,000 (0.77 BTC)** |

| Output | Recipient | Value (satoshis) |
|--------|-----------|------------------|
| 0 | Bob (payment) | 75,000,000 (0.75 BTC) |
| 1 | Alice (change) | 1,800,000 (0.018 BTC) |
| **Total out** | | **76,800,000 (0.768 BTC)** |

```
fee = sum(inputs) − sum(outputs)
fee = 77,000,000 − 76,800,000
fee = 200,000 satoshis (0.002 BTC)
```

The fee is implicit — there is no fee field in the raw transaction. Miners
collect whatever the inputs exceed the outputs by. A transaction is invalid
if outputs exceed inputs.

### Change and Coin Selection

A UTXO cannot be partially spent, so Alice spends all 0.77 BTC and sends
herself 0.018 BTC as change to a fresh HD change address. Wallet coin
selection trades off fee size (fewer inputs = smaller tx = lower fee)
against privacy (combining UTXOs publicly links them to one owner).

### Coinbase Maturity

The block's first transaction (coinbase) has no input and mints the block
subsidy (3.125 BTC after the 2024 halving) plus all fees. Its outputs
cannot be spent until 100 more blocks confirm, protecting against
reorg-related double-spend of newly minted coins.

### UTXO vs Account Model

| Aspect | Bitcoin (UTXO) | Ethereum (Account) |
|--------|---------------|-------------------|
| Fundamental unit | Unspent output | Account balance |
| Parallelism | Easy — UTXOs independent | Hard — shared state |
| Privacy | Better — many addresses natural | Worse — one address reused |
| Double-spend prevention | UTXO spent once | Nonce prevents replay |
| Light client proof | Merkle inclusion proof | State trie proof |

### SegWit Transaction Weight

Since BIP141 (2017), size is measured in weight, not bytes:

```
weight = base_size × 4 + witness_size × 1
```

A simple P2WPKH send: base ~41 bytes (weight 164) + witness ~107 bytes
(weight 107) = 271 vbytes, versus ~192 bytes for legacy P2PKH. Witness
data counts at ¼ weight, which is why SegWit cut effective fees for its
users and raised effective block capacity to ~1.7–2 MB.

---

## Key Takeaways

- 128 bits entropy + 4 checksum bits = 132 bits = 12 × 11-bit word indices.
- HMAC-SHA512 with the literal key `'Bitcoin seed'` bootstraps the BIP32
  master key; the chain code is the one-way tweak.
- Hardened (`i ≥ 2³¹`) children cannot be derived from a parent public
  key; normal children can.
- P2PKH/P2SH/P2WPKH differ only in *what* the script commits to: pubkey
  hash, redeem-script hash, or witness program.
- Merkle trees use double-SHA256 and duplicate the last node on odd levels.
- Fees are implicit: `fee = sum(inputs) − sum(outputs)`.
- Weight `= base × 4 + witness × 1` under SegWit.

---

## References

- Mastering Bitcoin, 3rd ed., Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- BIP-32, BIP-39, BIP-44 — https://github.com/bitcoin/bips
- BIP-141 (SegWit), BIP-173 (Bech32) — https://github.com/bitcoin/bips
- CVE-2012-2459 — Merkle tree malleability background
