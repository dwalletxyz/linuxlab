# Bitcoin — មគ្គុទ្ទេសក៍សិក្សា Lab Medium

> **ប្រភព:** Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5 (Wallets), Ch. 6 (Transactions), Ch. 7 (Advanced Transactions and Scripting), Ch. 9 (The Blockchain)

មគ្គុទ្ទេសក៍នេះធ្វើដំណើរតាម script Bitcoin ទាំងបួនរបស់ lab medium និង
UTXO deep dive ព្រមទាំង hex និង addresses ពិតប្រាកដដែលការរត់ lab បង្កើត។

---

## ឯកសារ និងផែនទីជំពូក

| ឯកសារ | ការពិពណ៌នា | ជំពូកសៀវភៅ |
|------|-------------|-------------|
| `bip39-mnemonic.sh` | BIP39 entropy → checksum → 11-bit chunking → word indices → PBKDF2 seed | Ch. 5 — Mnemonic Code Words |
| `hd-wallet.sh` | HMAC-SHA512 master key derivation, hardened vs normal child keys, BIP44 path | Ch. 5 — HD Wallets (BIP-32/BIP-44) |
| `script-types.sh` | ការសង់ address P2PKH (1...), P2SH (3...), P2WPKH (bc1q...) | Ch. 7 — Advanced Transactions and Scripting |
| `merkle-tree.sh` | double-SHA256 Merkle tree, duplicate-leaf rule, គំនិត SPV proof | Ch. 9 — The Blockchain (Merkle Trees) |
| `utxo-model.md` | UTXO deep dive: inputs, outputs, fees, change, ប្រៀបធៀបនឹង Ethereum accounts | Ch. 6 — Transactions |

```bash
# Run in this order — bip39 produces the seed hd-wallet consumes
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh
```

---

## ការបង្កើត BIP39 Mnemonic

BIP39 mnemonic គឺជា backup អានបានដោយមនុស្សសម្រាប់ wallet seed។ Pipeline មានដូចតទៅ:

1. Generate 128 bits នៃ entropy (16 bytes ចៃដន្យ → 12 words; 256 bits → 24 words)។
2. គណនា `SHA256(entropy)` ហើយយក `ENT/32` bits ដំបូង (4 bits សម្រាប់
   entropy 128-bit) ជា checksum។
3. ភ្ជាប់ entropy bits + checksum bits → 132 bits។
4. បែងចែកទៅ 12 ក្រុម នីមួយៗ 11 bits; ក្រុម 11-bit នីមួយៗ ជា index (0–2047)
   ចូលទៅ BIP39 wordlist នៃ 2048 ពាក្យ។
5. ទាញ mnemonic ទៅជា seed 512-bit ជាមួយ
   `PBKDF2-HMAC-SHA512(mnemonic, passphrase, 2048 iterations)`។

ពីការរត់ `bip39-mnemonic.sh`:

```
Entropy (hex, 128 bits):  43cdeea6e5dc45c8be49c3d87f2316b7
SHA256(entropy):          1d814ce7eb701750672006d9318f565d...
Checksum (first 4 bits):  0001

Word  1: bits=01000011110  → index= 542
Word  2: bits=01101111011  → index= 891
Word  3: bits=10101001101  → index=1357
...12 words total (each word encodes 11 bits of the 132)
```

BIP39 test vector ផ្លូវការដែល script ផ្ទៀងផ្ទាត់:

```
Mnemonic: abandon abandon abandon abandon abandon abandon
          abandon abandon abandon abandon abandon about
Password: (empty)
PBKDF2-SHA512 seed (64 bytes):
5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc1
9a5ac40b389cd370d086206dec8aa6c43daea6690f20ad3d8d48b2d2ce9e38e4
```

Checksum bits 4 បង្កើតបានប្រហែល 1/33 នៃ entropy ដូច្នេះពាក្យវាយខុស
ត្រូវបានរកឃើញដោយប្រហាក់ប្រហែលខ្ពស់នៅពេល restore។ Passphrase
(តែងហៅថា "25th word") បន្ថែម secret ទីពីរដែលមិនដែលសរសេរ
ចុះជាមួយ mnemonic ទេ។

---

## BIP32 HD Wallet Derivation

Seed 64-byte តែមួយ generate ឈ្មោះ tree នៃ key pairs ទាំងមូល។ គ្រឿង primitive ចម្បងគឺ HMAC-SHA512:

```
I = HMAC-SHA512(key = chain_code, data = parent_key_material || index)
IL (left 32 bytes) = child private key
IR (right 32 bytes) = child chain code
```

Master key ចាប់ផ្តើមឡើងដោយ HMAC key ថេរ:

```
I = HMAC-SHA512(key = 'Bitcoin seed', data = seed)
```

ពី `hd-wallet.sh` ដោយប្រើ BIP39 test vector seed ខាងលើ:

```
Master private key (IL): ce200fc53474d209adbba6b9b4696a2bc3fb507bfb97ab8f7422aaff29ef459c
Master chain code (IR):  69174b4beb0ad18a6e9eed6c8fcb0f97689fde5262741d2726653e8dfa63a323
Compressed pubkey:       0208456cb247fa452d3e5d5264dfb77802049d23b52ea6c230e932f19e88c8a4c8
hash160(pubkey):         31295dee8f890dad76dfc347ede49002aa6b4c1e
```

### Hardened vs Normal Derivation

| Derivation | ជួរ index | ទិន្នន័យ HMAC | Derive បានពី parent public key? |
|---|---|---|---|
| Normal | 0 … 2³¹−1 | `pubkey (33 bytes) || index` | បាន |
| Hardened | 2³¹ … 2³²−1 | `0x00 || privkey (32 bytes) || index` | មិនបាន |

Prefix `0x00` ធ្វើ padding private key 32-byte ទៅទំហំ 33-byte នៃ
compressed public key ដូច្នេះទម្រង់ទិន្នន័យទាំងពីរគ្មាន ambiguity។ Hardened
keys ការពារ parent: extended public key រូក (pubkey + chain code) ដែលលេច
ចេញអាច derive normal children បានតែ hardened មិនបាន ដូច្នេះកម្រិត hardened
ជាកន្លែងដែលព្រំដែនសុវត្ថិភាពនៃ tree ស្ថិត។

### BIP44 Paths

```
m / purpose' / coin_type' / account' / change / address_index
m / 44'      / 0'         / 0'       / 0      / 0
```

- `44'` — បំណង BIP44 purpose
- `0'` — coin type 0 = Bitcoin mainnet
- `0'` — account 0
- `0` — change: 0 = receive addresses, 1 = change addresses
- `0` — address index 0

Wallets ដូចជា Electrum, Ledger និង Trezor restore wallet ទាំងមូលពី
seed ដោយ replay path នេះតាម deterministic។

---

## ប្រភេទ Script: P2PKH, P2SH, P2WPKH

Script របស់ Bitcoin គឺជា ភាសា stack-based មិន Turing-complete ដោយចេតនា។
Locking scripts (`scriptPubKey`) ប្តេជ្ញាលើលក្ខខណ្ឌចំណាយ; unlocking
scripts (`scriptSig`/witness) បំពេញវា។

ពីការរត់ `script-types.sh` ទាំងអស់ពី keypair តែមួយ:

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

Version byte `0x00` បង្កើត `1` នៅដើម។

### P2SH — Pay to Script Hash (BIP16)

P2SH ប្តេជ្ញាលើ *hash នៃ redeem script* បំភ្លឺលក្ខខណ្ឌរហូតដល់ពេល
ចំណាយ (multisig ជាការប្រើ classic):

```
Redeem script (1-of-1 multisig):
5121024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf5451ae
  OP_1 (0x51) <pubkey> OP_1 (0x51) OP_CHECKMULTISIG (0xae)

hash160(redeemScript) = a6b3de95d8e2620425c1a51fc210932176b8147d
scriptPubKey: a914a6b3de95d8e2620425c1a51fc210932176b8147d87
Address = Base58Check(0x05 || hash160) = 3GtTZwLrVTggntUsZWbzRPCj3txSui7Mm1
```

Version byte `0x05` បង្កើត `3` នៅដើម។

### P2WPKH — Pay to Witness Public Key Hash (SegWit, BIP141)

```
scriptPubKey = OP_0 <20-byte witness program>
hex: 0014d2ebe57d8bc5fe5751c45babb3d535fe26116f82
```

`0x00` ជា witness version, `0x14` push hash160 នៃ 20-byte។ Bech32
encoding (BIP173) បំលែងវាទៅជា address `bc1q...` តាមរយៈការបំលែង
5-bit group និង checksum BCH លើ human-readable part `bc`។ SegWit
យកទិន្នន័យ signature ទៅទីតាំង witness ដាច់ដោយឡែក ដែលកែ
transaction malleability និង discount bytes witness នៅក្នុងការគណនា
weight (សូមមើលផ្នែក UTXO ខាងក្រោម)។

---

## Merkle Trees និង SPV Proofs

Block header គ្រប់តួមាន Merkle root 32-byte ប្តេជ្ញាលើ transactions
ទាំងអស់។ Internal node នីមួយៗគឺ:

```
node = SHA256(SHA256(left || right))
```

**ច្បាប់ Odd-level:** ពេល level មានចំនួន node សេស node ចុងក្រោយ
ត្រូវ duplicate។ ច្បាប់ Satoshi-client នេះជាប្រភពនៃ CVE-2012-2459
(Merkle tree malleability) ដូច្នេះ SPV clients ត្រូវផ្ទៀងផ្ទាត់
TXID uniqueness ដែរ។

ពី `merkle-tree.sh` (5 leaves, duplicate ពីរដង):

```
Level 1: b848364e57d18acd...  94f482e7a33133b6...  1a8d7b67833ca467...
Level 2: 7ed712814b3876463ae3a583777f2b7cd17fd8f8838e73eb5c81b5ff1ca37a9d
         fe766c04d834cd050976f729154cd64d0886910520382a7fd96844ebfcfe0297
MERKLE ROOT: dd37c8850d658b39db71aa00d1e8354c952c6070aebfcdc46d095de074bf9c73
```

SPV proof សម្រាប់ TXID 2 ត្រូវការ sibling hashes 3 តែប៉ុណ្ណោះ —
`O(log2 N)` ប្រហែល 12 hashes សម្រាប់ block មាន 4096 transactions។ SPV
client (BIP37 និង block filters នៃ BIP157/158) ផ្ទៀងផ្ទាត់ការរួមបញ្ចូល
transaction ទៅនឹង Merkle root ក្នុង block header 80-byte ដោយមិនចាំបាច់
download block។

---

## UTXO Model — គុណគំរូលេខ (Worked Examples)

> Mastering Bitcoin Ch. 6។ ការពិពណ៌នាពេញលេញនៅ `medium/bitcoin/utxo-model.md`។

Bitcoin គ្មាន accounts ឬ balances — មានតែ unspent transaction outputs
(UTXOs) នីមួយៗជាភាគ satoshis មិនអាចបំបែកបាន lock ទៅ script។ Balance
wallet គឺជាផលបូកនៃ UTXOs ដែល keys របស់វាចំណាយបាន។

### Transaction មាន 3-Input, 2-Output

Alice ផ្ទេ 0.75 BTC ទៅ Bob ពី UTXOs បីដែលនាងកាន់:

| UTXO | txid | vout | តម្លៃ (satoshis) |
|------|------|------|------------------|
| A | `aa1234...` | 0 | 30,000,000 (0.30 BTC) |
| B | `bb5678...` | 1 | 25,000,000 (0.25 BTC) |
| C | `cc9abc...` | 0 | 22,000,000 (0.22 BTC) |
| **សរុបចូល** | | | **77,000,000 (0.77 BTC)** |

| Output | អ្នកទទួល | តម្លៃ (satoshis) |
|--------|-----------|------------------|
| 0 | Bob (ការទូទាត់) | 75,000,000 (0.75 BTC) |
| 1 | Alice (change) | 1,800,000 (0.018 BTC) |
| **សរុបចេញ** | | **76,800,000 (0.768 BTC)** |

```
fee = sum(inputs) − sum(outputs)
fee = 77,000,000 − 76,800,000
fee = 200,000 satoshis (0.002 BTC)
```

fee ជាបែប implicit — គ្មាន fee field នៅក្នុង raw transaction ទេ។ Miners
យកអ្វីដែល inputs លើស outputs។ Transaction មិនត្រឹមត្រូវប្រសិនបើ
outputs លើស inputs។

### Change និង Coin Selection

UTXO មិនអាចចំណាយបំណែកបានទេ ដូច្នេះ Alice ចំណាយ 0.77 BTC ទាំងអស់
ហើយផ្ទេ 0.018 BTC ទៅខ្លួននាងជា change ទៅ HD change address ថ្មី។ Coin
selection របស់ wallet ដាក់តុល្យភាព ទំហំ fee (inputs តិច = tx តូច = fee ទាប)
ទល់នឹង privacy (ការបញ្ចូល UTXOs ភ្ជាប់ពួកវាជាម្ចាស់តែមួយជាសាធារណៈ)។

### Coinbase Maturity

Transaction ដំបូងនៃ block (coinbase) គ្មាន input ហើយ mint block subsidy
(3.125 BTC ក្រោយ halving ឆ្នាំ 2024) បូក fees ទាំងអស់។ Outputs របស់វា
មិនអាចចំណាយបានរហូតដល់ 100 blocks បញ្ជាក់បន្ថែមទៀត ដើម្បីការពារ
double-spend ដែលទាក់ទង reorg នៃ coins ដែលទើយ mint។

### UTXO vs Account Model

| ទស្សនៈ | Bitcoin (UTXO) | Ethereum (Account) |
|--------|---------------|-------------------|
| ខ្នាតគ្រឹះ | Unspent output | Account balance |
| ភាពស្របគ្នា (parallelism) | ងាយ — UTXOs ឯករាជ្យ | ពិបាក — shared state |
| Privacy | ល្អជាង — addresses ជាច្រើនធម្មតា | អាក្រក់ជាង — address តែមួយប្រើឡើងវិញ |
| ការការពារ double-spend | UTXO ចំណាយម្តង | Nonce ការពារ replay |
| សិក្ខា proof សម្រាប់ light client | Merkle inclusion proof | State trie proof |

### SegWit Transaction Weight

ចាប់តាំងពី BIP141 (2017) ទំហំត្រូវវាស់ជា weight មិនមែន bytes:

```
weight = base_size × 4 + witness_size × 1
```

ការផ្ទេ P2WPKH សាមញ្ញ: base ~41 bytes (weight 164) + witness ~107 bytes
(weight 107) = 271 vbytes ទល់នឹង ~192 bytes សម្រាប់ P2PKH legacy។ ទិន្នន័យ
Witness រាប់ ¼ weight ដែលជាហេតុដែល SegWit កាត់ fee មានប្រសិទ្ធភាពសម្រាប់
អ្នកប្រើរបស់វាហើយដាក់ block capacity មានប្រសិទ្ធភាពឡើង ~1.7–2 MB។

---

## ចំណុចសំខាន់

- 128 bits entropy + 4 checksum bits = 132 bits = 12 × word indices 11-bit។
- HMAC-SHA512 ដែលមាន key literal `'Bitcoin seed'` ចាប់ផ្តើម master key
  BIP32; chain code ជា one-way tweak។
- Hardened (`i ≥ 2³¹`) children មិនអាច derive ពី parent public
  key បានទេ; normal children អាច។
- P2PKH/P2SH/P2WPKH ខុសគ្នាតែនៅ *អ្វី* ដែល script ប្តេជ្ញា: pubkey
  hash, redeem-script hash ឬ witness program។
- Merkle trees ប្រើ double-SHA256 ហើយ duplicate node ចុងក្រោយនៅ levels សេស។
- Fees ជាបែប implicit: `fee = sum(inputs) − sum(outputs)`។
- Weight `= base × 4 + witness × 1` ក្រោម SegWit។

---

## ឯកសារយោង

- Mastering Bitcoin, 3rd ed., Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- BIP-32, BIP-39, BIP-44 — https://github.com/bitcoin/bips
- BIP-141 (SegWit), BIP-173 (Bech32) — https://github.com/bitcoin/bips
- CVE-2012-2459 — Merkle tree malleability background
