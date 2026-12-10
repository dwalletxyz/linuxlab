# មើលទូទៅ Lab គ្រីបតូ Blockchain កម្រិត Medium — មគ្គុទ្ទេសក៍សិក្សា

> **ប្រភព:** Mastering Bitcoin (Andreas M. Antonopoulos), Mastering Ethereum (Antonopoulos & Gavin Wood), Solana Documentation (https://solana.com/docs)

មគ្គុទ្ទេសក៍នេះគ្របដណ្តប់ lab medium ទាំងមុខ: វាស្ថានលើអ្វី របៀបរត់ និង
script នីមួយៗបង្រៀនអ្វី។ Lab medium ស្ថិតនៅចន្លោះ lab អ្នកចាប់ផ្តើម
(`../blockchain/`) និង lab កម្រិតកាន់តែខ្ពស់ (`../advanced/`)។ គំនិតគ្រប់យើងនៅទីនេះ
យកមកពីជំពូក canonical នៃប្រភពទាំងបីខាងលើ។

---

## លក្ខខណ្ឌជាមុនសិន

| ឧបករណ៍ | កំណែត្រូវការ | ពិនិត្យ |
|------|-----------------|-------|
| openssl | 3.x | `openssl version` |
| python3 | 3.10+ | `python3 --version` |
| pycryptodome | any | `python3 -c "from Cryptodome.Hash import keccak"` |
| base58 (Python) | any | `python3 -c "import base58"` |

Script ទាំងអស់រត់ offline។ គ្មានការតភ្ជាប់បណ្តាញ គ្មាន chain state គ្មាន testnet
funds — key, signature និង hash គ្រប់គ្នា generate នៅក្នុងម៉ាស៊ីនក្នុង subdirectory
`generated/` នៅជិត script។

```bash
# Verify all prerequisites in one go
openssl version
python3 --version
python3 -c "from Cryptodome.Hash import keccak; print('pycryptodome OK')"
python3 -c "import base58; print('base58 OK')"
```

---

## ផែនទី Directory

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

## គោលដៅសិក្សា

| គំនិត | Script | ជំពូកសៀវភៅ / Docs |
|---------|--------|---------------------|
| BIP39 mnemonic entropy → words | `bitcoin/bip39-mnemonic.sh` | MB Ch. 5 — Mnemonic Code Words |
| BIP32 HD wallet key derivation | `bitcoin/hd-wallet.sh` | MB Ch. 5 — HD Wallets |
| Bitcoin script types (P2PKH/P2SH/P2WPKH) | `bitcoin/script-types.sh` | MB Ch. 7 — Transactions |
| ការសាងសង់ Merkle tree របស់ Bitcoin | `bitcoin/merkle-tree.sh` | MB Ch. 9 — The Blockchain |
| UTXO model, fees និង SegWit weight | `bitcoin/utxo-model.md` | MB Ch. 6 — Transactions |
| Ethereum keystore + EIP-55 checksum | `ethereum/keystore.sh` | ME Ch. 5 — Keys, Addresses |
| RLP encoding + EIP-155 replay protection | `ethereum/rlp-encode.sh` | ME Appendix B, Ch. 5 |
| រចនាសម្ព័ន្ធ field នៃ Ethereum transaction | `ethereum/tx-structure.md` | ME Ch. 5 — Digital Signatures |
| EIP-712 typed data signing | `ethereum/eip712-sign.sh` | ME Ch. 5 — EIP-712 |
| ABI calldata encoding | `ethereum/abi-encode.sh` | ME Ch. 8 — Smart Contracts |
| Solana PDA derivation + bump seed | `solana/pda-derive.sh` | Solana Docs — PDAs |
| SPL Token Mint account layout | `solana/spl-token.sh` | Solana Docs — SPL Token |
| Versioned transaction (v0) construction | `solana/versioned-tx.sh` | Solana Docs — Versioned Tx |
| Ed25519 signing + precompile layout | `solana/ed25519-verify.sh` | Solana Docs — Ed25519 Program |

គ្រប់ជួរគឺជា feedback loop ពេញលេញមួយ: អានជំពូក រត់ script អាន
hex output និងផ្ទៀងផ្ទាត់វាទៅនឹងការពិពណ៌នា algorithm របស់សៀវភៅ។

---

## របៀបរត់ Lab

រត់ script របស់ chain នីមួយៗតាមលំដាប់។ Bitcoin មុនគេ: `bip39-mnemonic.sh`
បង្កើត seed vocabulary ដែល `hd-wallet.sh` ប្រើ ដូច្នេះលំដាប់
សំខាន់សម្រាប់ narrative ទោះបី script ទាំងអស់ self-contained ក៏ដោយ។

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

ឯកសារ `.md` ស៊ីជម្រៅ (deep dive) ពីរ (`bitcoin/utxo-model.md` និង
`ethereum/tx-structure.md`) គឺជាការអាន មិនមែន script — បើកវាម៉ាកៗ
នៅពេលរត់។

ចំណាំពីការរត់ពេញលេញមួយ:

- `bip39-mnemonic.sh` ផ្ទៀងផ្ទាត់ BIP39 test vector ផ្លូវការ
  (`abandon × 11 + about` → seed 64-byte ចាប់ផ្តើមដោយ `5eb00bbd...`) ហើយ
  បោះពុម្ពលទ្ធផល PBKDF2។
- `hd-wallet.sh` ប្រើ seed test vector ដូចគ្នា វា derive master key BIP32
  `ce200fc53474d209...` ហើយដើរ path `m/44'/0'/0'/0/0`។
- `script-types.sh` សង់ address P2PKH (`1LEFVf6gvK84Y...`) address P2SH
  (`3GtTZwLrVTgg...`) និង witness program P2WPKH ពី keypair តែមួយ។
- `merkle-tree.sh` សង់ tree 5-leaf (ចំនួនសេស → ច្បាប់ duplicate-last-node)
  ហើយបោះពុម្ព root `dd37c8850d658b39...`។
- script Ethereum នីមួយៗបញ្ចប់ដោយជំហានផ្ទៀងផ្ទាត់: MAC round-trip សម្រាប់
  keystore, signature verify សម្រាប់ EIP-712 និង byte-count checks សម្រាប់
  RLP និង ABI។
- script Solana បញ្ចប់ដោយ tamper tests (Ed25519 បដិសេធសារខុស) និង
  ការពិនិត្យ structural (byte ដំបូង `0x80` សម្រាប់ v0 message)។

---

## អ្វីដែល "Medium" បន្ថែមលើ Lab អ្នកចាប់ផ្តើម

Lab អ្នកចាប់ផ្តើម (`../blockchain/`) គ្របដណ្តប់ primitives ដាច់ដោយឡែក:
hash string មួយ, generate secp256k1 key មួយ, sign message មួយ, base58-encode
payload មួយ។ Lab medium ផ្គុំ primitives ទាំងនោះទៅជា structures ដែល wallet
និង node ពិតប្រាកដប្រើ:

- **Wallets**: BIP39 mnemonics និង BIP32 HD derivation — យន្តការនៅពីក្រោយ
  ពាក្យ backup 12/24 ពាក្យ។
- **Addresses**: ការសាងសង់ P2PKH/P2SH/P2WPKH script ពេញលេញ និង
  keccak256 → EIP-55 Ethereum checksum address។
- **Transactions**: legacy transactions ដែល RLP-encode, EIP-155 replay
  protection, EIP-1559 dynamic fees និងទម្រង់ v0 message របស់ Solana។
- **Verification**: Merkle trees និង SPV proofs (light client ទុកចិត្តដោយគ្មាន
  block ពេញលេញដូចម្តេច) និង Ed25519 precompile layout (Solana ផ្ទៀងផ្ទាត់
  signature ជាមូលដ្ឋានដូចម្តេច)។
- **Binary formats**: ABI calldata, SPL Mint accounts ដែល Borsh-serialize
  និង compact-u16 — encodings ដែលអ្នកឃើញនៅក្នុង block explorer និង tx hex dumps។

សង្ខេប: lab អ្នកចាប់ផ្តើមឆ្លើយថា "hash និង signature គឺជាអ្វី?" ហើយ
lab medium ឆ្លើយថា "Bitcoin, Ethereum និង Solana ប្រើវាដោយរបៀបណា?"

---

## Lab កម្រិតខ្ពស់នឹងគ្របដណ្តប់អ្វីខ្លះ

Lab កម្រិតខ្ពស់ (`../advanced/`) បន្តទិសដៅ:

- **Bitcoin Taproot** — Schnorr signatures, MAST, key-path និង script-path spending។
- **Ethereum state trie** — រចនាសម្ព័ន្ធ Merkle Patricia Trie និង MPT inclusion proofs។
- **Solana account compression** — Merkle tree state, concurrent merkle trees។
- **Cross-chain bridges** — threshold signature schemes និង trust models របស់វា។

---

## បញ្ជីត្រួតពិនិត្យសិក្សា

- [ ] ពន្យល់ពីមូលហេតុ 128 bits នៃ entropy បង្កើត BIP39 words ចំនួន 12 ពេញលេញ។
- [ ] Derive hardened child key ពី master key ហើយពន្យល់ថាហេតុអ្វី prefix `0x00`
      ខុសគ្នារវាង hardened និង normal derivation។
- [ ] សង់ P2PKH address ពី public key ហើយផ្ទៀងផ្ទាត់ version byte។
- [ ] ដើរ Merkle tree 5-leaf ហើយពន្យល់ច្បាប់ duplicate-last-node។
- [ ] គណនាការផ្ទេរ transaction fee ពី inputs និង outputs ដោយគ្មាន fee field។
- [ ] បង្កើត EIP-55 checksummed address ហើយពន្យល់ច្បាប់ keccak256។
- [ ] RLP-encode legacy transaction ហើយរក EIP-155 chainId fields។
- [ ] ពោល Formula `v` របស់ EIP-155 និង term នីមួយៗ ការពារអ្វី។
- [ ] ប្រមូល EIP-712 signing hash ពី typeHash + domainSeparator។
- [ ] ABI-encode `transfer(address,uint256)` ហើយរាប់ 68 bytes។
- [ ] Derive PDA, ពន្យល់ bump seed និងហេតុអ្វីវាត្រូវ off-curve។
- [ ] Decode SPL Mint account 82 bytes field ដោយ field។
- [ ] ពន្យល់ compact-u16 និងហេតុអ្វី Solana ប្រើវាសម្រាប់ប្រវែង array។

---

## ឯកសារយោង

- Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5, 8, Appendix B
- Solana Documentation — https://solana.com/docs
- BIP-39, BIP-32, BIP-44, BIP-141, BIP-173 — https://github.com/bitcoin/bips
- EIP-55, EIP-155, EIP-1559, EIP-2718, EIP-712 — https://eips.ethereum.org
