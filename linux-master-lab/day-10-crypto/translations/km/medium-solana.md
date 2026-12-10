# Solana — មគ្គុទ្ទេសក៍សិក្សា Lab Medium

> **ប្រភព:** Solana Documentation — https://solana.com/docs (PDAs, SPL Token, Versioned Transactions, Ed25519 Program)

មគ្គុទ្ទេសក៍នេះគ្របដណ្តប់ primitives គ្រីបតូរបស់ Solana: Program Derived
Addresses, ប្លង់ binary SPL Token Mint, ការសង់ versioned (v0) transaction
និង Ed25519 signing ជាមួយប្លង់ native precompile ព្រមទាំង bytes ពិតប្រាកដ
ពីការរត់ lab។

---

## ឯកសារ និងផែនទី Docs

| ឯកសារ | ការពិពណ៌នា | ឯកសារយោង Docs |
|------|-------------|---------------|
| `pda-derive.sh` | SHA256(seeds ‖ bump ‖ program_id ‖ "ProgramDerivedAddress"), bump search, ការពិនិត្យ off-curve | Solana Docs — Program Derived Addresses |
| `spl-token.sh` | ប្លង់ Borsh នៃ Mint account (82 bytes), COption, struct pack/unpack, គំនិត ATA | Solana Docs — SPL Token Program |
| `versioned-tx.sh` | ការសង់ v0 message: version prefix, compact-u16, header, accounts, instructions, ALTs | Solana Docs — Versioned Transactions |
| `ed25519-verify.sh` | Ed25519 sign+verify ជាមួយ openssl, tamper test, ប្លង់ instruction data នៃ Ed25519Program | Solana Docs — Ed25519 Program |

```bash
# Run in this order — simplest first
bash solana/ed25519-verify.sh   # core Ed25519 sign/verify
bash solana/pda-derive.sh       # the off-curve search loop
bash solana/spl-token.sh        # binary account layout
bash solana/versioned-tx.sh     # full v0 transaction assembly
```

លក្ខខណ្ឌជាមុនសិន: `openssl` 3.x (ការគាំទ្រ Ed25519 ក្នុង `genpkey`),
`python3` 3.10+ និងតែ stdlib `struct`/`hashlib` សម្រាប់ការងារប្លង់
binary។

---

## Ed25519 Signatures

Keypair wallet របស់ Solana គ្រប់តួ គឺជា **Ed25519** key pair: Twisted
Edwards curve លើ GF(2²⁵⁵−19) ដែលមាន deterministic signing — nonce derive
ពី key + message (SHA-512 ខាងក្នុង) ដូច្នេះ key និង message ដូចគ្នា
បង្កើត signature ដូចគ្នារាល់ពេល ផ្ទុយទៅនឹង secp256k1 ECDSA ដែលត្រូវការ
`k` ចៃដន្យសុវត្ថិភាព។

ពីការរត់ `ed25519-verify.sh`:

```
Public key (32 bytes): 14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message: 'Authorize transfer of 50 SOL'

Signature (64 bytes):
587d6d58feaf2460f095e91b428decc9ea2759b1075f2e4f5a96b2bed8cea590
3bea188a0f7426ffa8e33ef3caf9b36bfcd7ed5f5ee537cdfa30641a4bf9b109

✅ Verified
Tampered message → ❌ verification fails (one bit is enough)
```

quirk របស់ openssl: Ed25519 ត្រូវ sign ដោយ `pkeyutl -sign -rawin`។
ដោយគ្មាន `-rawin` openssl pre-hash input ហើយ Ed25519 hash message
ខាងក្នុងរួចហើយ — signature ដែល pre-hashed គឺខុសដាច់ខាត។

```bash
# Generate and use an Ed25519 keypair
openssl genpkey -algorithm ed25519 -out ed-priv.pem
openssl pkey -in ed-priv.pem -pubout -out ed-pub.pem

# Sign raw message bytes (no pre-hash)
openssl pkeyutl -sign -inkey ed-priv.pem -rawin -in msg.txt -out sig.bin
openssl pkeyutl -verify -pubin -inkey ed-pub.pem -rawin -in msg.txt -sigfile sig.bin
```

### ប្លង់ Instruction Data នៃ Ed25519Program

Program `Ed25519SigVerify111...111` របស់ Solana គឺជា **native precompile**
— វារត់ក្នុង Solana runtime (Rust) មិនមែនជា BPF bytecode ទេ ដូច្នេះ
ការផ្ទៀងផ្ទាត់ signature មិនចំណាយ BPF compute។ Instruction data គឺ
header 16-byte តាមពីក្រោយដោយ (ឬចង្អុលទៅ) signature, pubkey និង message:

```
Header (16 bytes): 01ff1000ffff5000ffff70001c00ffff
Signature (64 B):  587d6d58feaf2460f095e91b428decc9...
Pubkey  (32 B):    14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message (28 B):     417574686f72697a65207472616e73666572206f6620353020534f4c
Total: 140 bytes
```

Fields នៃ header:

| Field | តម្លៃ demo | អត្ថន័យ |
|-------|-----------|---------|
| num_signatures | 1 | ចំនួន signatures ត្រូវផ្ទៀងផ្ទាត់ |
| padding | 0xff | មិនប្រើ |
| sig_offset | 16 | signature ចាប់ផ្តើមបន្ទាប់ពី header |
| sig_ix_index | 0xffff | ទិន្នន័យនៅក្នុង instruction **នេះ** |
| pubkey_offset | 80 | បន្ទាប់ពី header (16) + signature (64) |
| pubkey_ix_index | 0xffff | instruction នេះ |
| msg_offset | 112 | បន្ទាប់ពី header + sig + pubkey |
| msg_size | 28 | ប្រវែង message |
| msg_ix_index | 0xffff | instruction នេះ |

`0xffff` ជា ix index មានន័យថា "ក្នុង instruction ដូចគ្នានេះ"; index ផ្សេង
ទៀតចង្អុលទៅទិន្នន័យនៃ instruction ផ្សេងទៀត ដែលជារបៀប batch verification
នៃ signatures ច្រើនក្នុង transaction តែមួយ។ បើការផ្ទៀងផ្ទាត់ណាមួយបរាជ័យ
transaction ទាំងមូលបរាជ័យ។

---

## Program Derived Addresses (PDAs)

PDA គឺជា address នៃ account deterministic ដែល **គ្មាន private key** —
វាជាចំណុច off-curve ដោយចេតនា ដូច្នេះគ្មាន Ed25519 signature ណាអាច
authorize វាបានឡើយ។ មានតែ program ម្ចាស់ប៉ុណ្ណោះអាចធ្វើសម្រាប់វា
តាម `invoke_signed` ជាមួយ seeds ដើម។

```
PDA = SHA256(seed_1 ‖ seed_2 ‖ ... ‖ bump ‖ program_id ‖ b"ProgramDerivedAddress")
```

ការស្វែងរក **bump seed** ចាប់ផ្តើមពី 255 ហើយថយចុះរហូតដល់ hash
មិនមែនជា Ed25519 point ត្រឹមត្រូវ:

```
bump=255: 7f805b9ddcfbb223348de2a0876ef58f...  on_curve=False
✅ Off-curve point found at bump=255 (typical — 1–2 tries)

PDA: 7f805b9ddcfbb223348de2a0876ef58f80f4e0caf5acc71fa0d78fb0b854ee97
```

bump ត្រូវ store ហើយប្រើឡើងវិញ — គ្មានការស្វែងរកឡើងវិញនៅ runtime
ទេ។ ការពិនិត្យ curve ក្នុង lab គឺជាការបញ្ចុះបញ្ចាប approximated;
production Solana ប្រើ `CompressedEdwardsY::decompress()` របស់
`curve25519-dalek` សម្រាប់ការពិនិត្យ off-curve ពេញលេញ។

### Associated Token Accounts (ATAs)

ATA គឺជា token account canonical សម្រាប់គូ (wallet, mint) — PDA មួយ
ដែល derive ដោយ ATA program ជាមួយ seeds:

```
seeds = [ wallet_address (32 B), token_program_id (32 B), mint_address (32 B) ]
pda   = find_program_address(seeds, ata_program_id)
```

ដូច្នេះ wallet គ្រប់តួមាន token account canonical តែមួយគត់ក្នុងប្រភេទ
token មួយ — អ្នកផ្ទេរមិនដែលត្រូវសួរថា "អ្នកប្រើ account ណា?" ទេ។

---

## ប្លង់ SPL Token Mint Account

ទិន្នន័យ account របស់ Solana គឺ raw binary serialize ដោយ **Borsh**។
ecosystem token មានប្រភេទ account បី: Mint (ពិពណ៌នា token), Token
(balance សម្រាប់ម្ចាស់ម្នាក់) និង wallet (system account កាន់ SOL)។

Mint account គឺ **82 bytes** គត់:

| Offset | Bytes | Field | ចំណាំ |
|--------|-------|-------|-------|
| 0 | 4 | mint_authority tag | COption: `01000000` = Some, `00000000` = None |
| 4 | 32 | mint_authority pubkey | ed25519 pubkey, zeros បើ None |
| 36 | 8 | supply | u64 little-endian |
| 44 | 1 | decimals | u8 (6 = ដូច USDC) |
| 45 | 1 | is_initialized | bool |
| 46 | 4 | freeze_authority tag | ដ្យានិនៃ COption |
| 50 | 32 | freeze_authority pubkey | zeros បើ None |

សូមកត់សម្គាល់ **COption** ប្រើ discriminant u32 Borsh 4-byte មិនមែន
tag `Option` របស់ Rust 1-byte ទេ។

ពីការរត់ `spl-token.sh` (mint authority
`4906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9`,
supply 1,000,000,000,000 raw units, decimals 6):

```
Binary Mint account (82 bytes):
010000004906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9
0010a5d4e8000000060100000000000000000000000000000000000000000000000000
00000000000000

  [0:4]   01000000        tag = Some
  [4:36]  4906bb92...     mint_authority pubkey
  [36:44] 0010a5d4e8000000  supply = 1,000,000,000,000 raw units
  [44]    06              decimals = 6
  [45]    01              is_initialized = True
  [46:50] 00000000        freeze_authority = None
```

Deserialize រួច: supply គឺជា raw units; ចែកដោយ 10^decimals សម្រាប់
ចំនួនអានដោយមនុស្ស (1,000,000,000,000 / 10⁶ = 1,000,000.00 tokens)។
Token accounts (ប្រភេទ balance សម្រាប់ wallet) គឺ 165 bytes។

---

## Versioned Transactions (v0) និង compact-u16

Solana មានទម្រង់ message ពីរ។ **Legacy** messages ចាប់ផ្តើមដោយ
header 3-byte ដោយផ្ទាល់។ **Versioned** messages ចាប់ផ្តើមដោយ
`0x80 | version` ដូច្នេះ v0 messages ចាប់ផ្តើមដោយ byte `0x80`។
Version 0 បន្ថែមបញ្ជី Address Lookup Table (ALT) នៅចុងបញ្ចប់។

```
0x80 = 1000 0000 → high bit: versioned; low 7 bits: version 0
```

### compact-u16

Integer ប្រវែងអាចប្តូររបស់ Solana សម្រាប់ប្រវែង array:

| តម្លៃ | Encoding |
|-------|----------|
| 0 | `00` |
| 127 | `7f` |
| 128 | `8001` |
| 255 | `ff01` |
| 300 | `ac02` |

Byte តែមួយសម្រាប់ 0–127; bytes ពីរ (ជាមួយ continuation bit) សម្រាប់
128–16383។ Lists ភាគច្រើនខ្លី ដូច្នេះវាសន្សំ byte មួយក្នុងករណីទូទៅ។

### ការប្រមូល v0 Message

ពី `versioned-tx.sh` — message មាន 1-signature, 2-account, 1-instruction:

```
Version prefix:     80                  ← 0x80 | 0
Message header:     010001              ← 1 signer, 0 readonly-signed,
                                          1 readonly-unsigned
Accounts:           02 000102... 000000...   ← compact-u16 count + keys
Blockhash:          5012105b1954fc68a57054beb4c17000b75869a9be4ffc60841c6d7336d9a22e
Instruction:        01 02 00 0c 02 0000006400000000000000
                    program_id_index=1 (System Program)
                    accounts count=2
                    data length=12
                    data: 020000006400000000000000  ← discriminant 2 (Transfer),
                          lamports = 100
ALT count:          00                  ← no tables in this simple tx
```

Instruction byte ដំបូង គឺជា **program id index** ចូលទៅក្នុង accounts array
នៃ message បន្ទាប់មកបញ្ជី account-index compact-u16 បន្ទាប់មកប្រវែង
ទិន្នន័យ compact-u16 + data។ Blockhash មកពី ~150 blocks ចុងក្រោយ;
transaction ផុតកំណត់ (ប្រហែល 90 វិនាទី) បើមិនត្រូវបញ្ចូលទាន់ពេល។

**Address Lookup Tables**: address តារាង 32-byte មួយ ជំនួស accounts
រហូតដល់ 256 ដូច្នេះ DeFi transactions ធំៗ អាចយោង accounts protocol
ច្រើនដោយមិនលើសកំណត់ packet UDP 1232-byte។

```
First byte of the assembled transaction: 0x80
✅ Verified: versioned message, v0
```

---

## វិធីសាស្ត្រ Ethereum ទល់នឹង Solana

| ចំណុចអំពី | Ethereum | Solana |
|---------|----------|--------|
| Algorithm signature | secp256k1 / ECDSA | Ed25519 / EdDSA |
| Deterministic signing | ទេ (ត្រូវការ k ចៃដន្យសុវត្ថិភាព) | បាន (nonce ពី key+message) |
| Accounts ដែល program កាន់ | Storage mapping ក្នុង contract | PDA (address derive off-curve) |
| ស្តង់ដារ token | ERC-20 (contract code) | SPL Token (native program, binary state) |
| Tx serialization | RLP | Borsh + compact-u16 |
| ការផ្ទៀងផ្ទាត់ signature | ecrecover ក្នុង EVM | Ed25519 precompile, native |

---

## ចំណុចសំខាន់

- PDAs off-curve ដោយការសាងសង់: `SHA256(seeds ‖ bump ‖ program_id ‖
  "ProgramDerivedAddress")`, bump ស្វែងរកពី 255 ចុះក្រោយ។
- Programs authorize PDAs ដោយ `invoke_signed` + bump seed ដែល store; គ្មាន
  private key សម្រាប់ PDA ទេ។
- ATAs ផ្តល់ (wallet, mint) គ្រប់គូ នូវ token account canonical តែមួយ។
- Mint account គឺ blob Borsh 82-byte ថេរ; COption ជា discriminant 4-byte;
  supply ជា raw units លើ 10^decimals។
- v0 = byte ដំបូង `0x80`; compact-u16 encode 0–127 ក្នុង byte មួយ។
- ALTs ចង accounts រហូតដល់ 256 ពីក្រោយ reference 32-byte មួយ ដាក់
  messages ក្រោមកំណត់ 1232-byte។
- Ed25519 deterministic; openssl ត្រូវការ `-rawin`; Ed25519Program
  precompile ផ្ទៀងផ្ទាត់តាម offsets ដោយ `0xffff` មានន័យថា "instruction នេះ"។

---

## ឯកសារយោង

- Solana Docs — https://solana.com/docs (Program Derived Addresses, SPL
  Token, Versioned Transactions, Ed25519 Program)
- SPL Token Program source — https://github.com/solana-labs/solana-program-library
- Borsh specification — https://borsh.io
- RFC 8032 — Ed25519 (Edwards-Curve Digital Signature Algorithm)
