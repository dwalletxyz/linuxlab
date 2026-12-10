# Solana — Panduan Belajar Laboratorium Menengah

> **Sumber:** Dokumentasi Solana — https://solana.com/docs (PDA, SPL Token, Transaksi Berversi, Program Ed25519)

Panduan ini mencakup primitif kriptografi Solana: Program Derived Address,
tata letak biner SPL Token Mint, konstruksi transaksi berversi (v0), dan
penandatanganan Ed25519 dengan tata letak precompile native, semuanya dengan
byte nyata dari hasil menjalankan laboratorium.

---

## Berkas dan Peta Dokumentasi

| Berkas | Deskripsi | Referensi Dokumentasi |
|--------|-----------|------------------------|
| `pda-derive.sh` | SHA256(seed ‖ bump ‖ program_id ‖ "ProgramDerivedAddress"), pencarian bump, pemeriksaan off-curve | Solana Docs — Program Derived Addresses |
| `spl-token.sh` | Tata letak Borsh akun Mint (82 byte), COption, pack/unpack struct, konsep ATA | Solana Docs — SPL Token Program |
| `versioned-tx.sh` | Konstruksi pesan v0: awalan versi, compact-u16, header, akun, instruksi, ALT | Solana Docs — Versioned Transactions |
| `ed25519-verify.sh` | Sign+verify Ed25519 dengan openssl, uji gangguan, tata letak data instruksi Ed25519Program | Solana Docs — Ed25519 Program |

```bash
# Run in this order — simplest first
bash solana/ed25519-verify.sh   # core Ed25519 sign/verify
bash solana/pda-derive.sh       # the off-curve search loop
bash solana/spl-token.sh        # binary account layout
bash solana/versioned-tx.sh     # full v0 transaction assembly
```

Prasyarat: `openssl` 3.x (dukungan Ed25519 di `genpkey`), `python3` 3.10+,
dan hanya `struct`/`hashlib` dari stdlib untuk pekerjaan tata letak biner.

---

## Tanda Tangan Ed25519

Setiap pasangan kunci dompet Solana adalah pasangan kunci **Ed25519**: kurva
Twisted Edwards atas GF(2²⁵⁵−19), dengan penandatanganan deterministik — nonce
diturunkan dari kunci + pesan (SHA-512 secara internal), sehingga kunci dan
pesan yang sama selalu menghasilkan tanda tangan yang sama, berbeda dengan
ECDSA secp256k1 yang membutuhkan `k` acak yang aman.

Dari eksekusi `ed25519-verify.sh`:

```
Public key (32 bytes): 14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message: 'Authorize transfer of 50 SOL'

Signature (64 bytes):
587d6d58feaf2460f095e91b428decc9ea2759b1075f2e4f5a96b2bed8cea590
3bea188a0f7426ffa8e33ef3caf9b36bfcd7ed5f5ee537cdfa30641a4bf9b109

✅ Verified
Tampered message → ❌ verification fails (one bit is enough)
```

Keanehan openssl: Ed25519 harus ditandatangani dengan `pkeyutl -sign -rawin`.
Tanpa `-rawin`, openssl melakukan pre-hash input, dan Ed25519 sudah meng-hash
pesan secara internal — tanda tangan yang di-pre-hash salah semata-mata.

```bash
# Generate and use an Ed25519 keypair
openssl genpkey -algorithm ed25519 -out ed-priv.pem
openssl pkey -in ed-priv.pem -pubout -out ed-pub.pem

# Sign raw message bytes (no pre-hash)
openssl pkeyutl -sign -inkey ed-priv.pem -rawin -in msg.txt -out sig.bin
openssl pkeyutl -verify -pubin -inkey ed-pub.pem -rawin -in msg.txt -sigfile sig.bin
```

### Tata Letak Data Instruksi Ed25519Program

Program `Ed25519SigVerify111...111` Solana adalah **precompile native** —
ia berjalan di runtime Solana (Rust), bukan sebagai bytecode BPF, sehingga
verifikasi tanda tangan tidak memakan komputasi BPF. Data instruksi adalah
header 16 byte yang diikuti (atau menunjuk ke) tanda tangan, kunci publik,
dan pesan:

```
Header (16 bytes): 01ff1000ffff5000ffff70001c00ffff
Signature (64 B):  587d6d58feaf2460f095e91b428decc9...
Pubkey  (32 B):    14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message (28 B):     417574686f72697a65207472616e73666572206f6620353020534f4c
Total: 140 bytes
```

Field header:

| Field | Nilai Demo | Arti |
|-------|------------|------|
| num_signatures | 1 | berapa banyak tanda tangan yang diverifikasi |
| padding | 0xff | tidak terpakai |
| sig_offset | 16 | tanda tangan dimulai tepat setelah header |
| sig_ix_index | 0xffff | data berada di instruksi **ini** |
| pubkey_offset | 80 | setelah header (16) + tanda tangan (64) |
| pubkey_ix_index | 0xffff | instruksi ini |
| msg_offset | 112 | setelah header + sig + pubkey |
| msg_size | 28 | panjang pesan |
| msg_ix_index | 0xffff | instruksi ini |

`0xffff` sebagai indeks ix berarti "dalam instruksi yang sama ini"; indeks
lain menunjuk ke data instruksi lain, dan begitulah verifikasi batch beberapa
tanda tangan dalam satu transaksi bekerja. Jika ada satu verifikasi yang gagal,
seluruh transaksi gagal.

---

## Program Derived Address (PDA)

PDA adalah alamat akun deterministik **tanpa kunci privat** — sengaja
dibuat sebagai titik off-curve, sehingga tidak ada tanda tangan Ed25519 yang
pernah bisa mengesahkannya. Hanya program pemiliknya yang bisa bertindak,
melalui `invoke_signed` dengan seed asli.

```
PDA = SHA256(seed_1 ‖ seed_2 ‖ ... ‖ bump ‖ program_id ‖ b"ProgramDerivedAddress")
```

Pencarian **bump seed** dimulai dari 255 dan berkurang hingga hash bukan
titik Ed25519 yang valid:

```
bump=255: 7f805b9ddcfbb223348de2a0876ef58f...  on_curve=False
✅ Off-curve point found at bump=255 (typical — 1–2 tries)

PDA: 7f805b9ddcfbb223348de2a0876ef58f80f4e0caf5acc71fa0d78fb0b854ee97
```

Bump disimpan dan digunakan ulang — tidak ada pencarian ulang saat runtime.
Pemeriksaan kurva di laboratorium ini adalah aproksimasi demonstrasi; Solana
produksi menggunakan `CompressedEdwardsY::decompress()` dari
`curve25519-dalek` untuk uji off-curve penuh.

### Associated Token Account (ATA)

ATA adalah akun token kanonik untuk pasangan (dompet, mint), sebuah PDA yang
diturunkan oleh program ATA dengan seed:

```
seeds = [ wallet_address (32 B), token_program_id (32 B), mint_address (32 B) ]
pda   = find_program_address(seeds, ata_program_id)
```

Setiap dompet karenanya punya tepat satu akun kanonik per jenis token —
pengirim tidak perlu bertanya "akun mana yang kamu pakai?"

---

## Tata Letak Akun SPL Token Mint

Data akun Solana adalah biner mentah yang diserialisasi dengan **Borsh**.
Ekosistem token memiliki tiga jenis akun: Mint (menggambarkan token), Token
(saldo per pemilik), dan dompet (akun sistem yang memegang SOL).

Akun Mint tepat **82 byte**:

| Offset | Byte | Field | Catatan |
|--------|------|-------|---------|
| 0 | 4 | tag mint_authority | COption: `01000000` = Some, `00000000` = None |
| 4 | 32 | pubkey mint_authority | pubkey ed25519, nol jika None |
| 36 | 8 | supply | u64 little-endian |
| 44 | 1 | decimals | u8 (6 = mirip USDC) |
| 45 | 1 | is_initialized | bool |
| 46 | 4 | tag freeze_authority | diskriminan COption |
| 50 | 32 | pubkey freeze_authority | nol jika None |

Perhatikan bahwa **COption** memakai diskriminan u32 Borsh 4 byte, bukan tag
`Option` Rust 1 byte.

Dari eksekusi `spl-token.sh` (mint authority
`4906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9`,
supply 1.000.000.000.000 unit mentah, decimals 6):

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

Terdeserialisasi: supply dalam unit mentah; bagi dengan 10^decimals untuk
jumlah yang terbaca manusia (1.000.000.000.000 / 10⁶ = 1.000.000,00 token).
Akun token (jenis saldo per dompet) berukuran 165 byte.

---

## Transaksi Berversi (v0) dan compact-u16

Solana punya dua format pesan. Pesan **Legacy** langsung dimulai dengan header
3 byte. Pesan **Versioned** dimulai dengan `0x80 | version`, sehingga pesan
v0 dimulai dengan byte `0x80`. Versi 0 menambahkan daftar Address Lookup
Table (ALT) di akhir.

```
0x80 = 1000 0000 → high bit: versioned; low 7 bits: version 0
```

### compact-u16

Bilangan bulat panjang variabel Solana untuk panjang array:

| Nilai | Pengkodean |
|-------|------------|
| 0 | `00` |
| 127 | `7f` |
| 128 | `8001` |
| 255 | `ff01` |
| 300 | `ac02` |

Satu byte untuk 0–127; dua byte (dengan bit lanjutan) untuk 128–16383.
Sebagian besar list pendek, jadi ini menghemat satu byte pada kasus umum.

### Perakitan Pesan v0

Dari `versioned-tx.sh` — pesan dengan 1 tanda tangan, 2 akun, 1 instruksi:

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

Byte instruksi pertama adalah **indeks program id** ke dalam array akun pesan,
lalu daftar indeks akun compact-u16, lalu panjang data compact-u16 + data.
Blockhash berasal dari ~150 blok terakhir; transaksi kedaluwarsa (sekitar 90
detik) jika tidak disertakan tepat waktu.

**Address Lookup Table**: satu alamat tabel 32 byte mewakili hingga 256 akun,
sehingga transaksi DeFi besar dapat mereferensikan banyak akun protokol tanpa
melebihi batas ukuran paket UDP 1232 byte.

```
First byte of the assembled transaction: 0x80
✅ Verified: versioned message, v0
```

---

## Pendekatan Ethereum vs Solana

| Perhatian | Ethereum | Solana |
|-----------|----------|--------|
| Algoritma tanda tangan | secp256k1 / ECDSA | Ed25519 / EdDSA |
| Penandatanganan deterministik | Tidak (perlu k acak aman) | Ya (nonce dari kunci+pesan) |
| Akun milik program | mapping storage dalam kontrak | PDA (alamat turunan off-curve) |
| Standar token | ERC-20 (kode kontrak) | SPL Token (program native, state biner) |
| Serialisasi tx | RLP | Borsh + compact-u16 |
| Verifikasi tanda tangan | ecrecover di EVM | precompile Ed25519, native |

---

## Poin-Poin Kunci

- PDA off-curve secara konstruksi: `SHA256(seed ‖ bump ‖ program_id ‖
  "ProgramDerivedAddress")`, bump dicari dari 255 turun.
- Program mengesahkan PDA dengan `invoke_signed` + bump seed tersimpan;
  tidak ada kunci privat untuk sebuah PDA.
- ATA memberi setiap pasangan (dompet, mint) tepat satu akun token kanonik.
- Akun Mint adalah blob Borsh tetap 82 byte; COption adalah diskriminan 4 byte;
  supply dalam unit mentah atas 10^decimals.
- v0 = byte pertama `0x80`; compact-u16 mengodekan 0–127 dalam satu byte.
- ALT menampung hingga 256 akun di balik satu referensi 32 byte, menjaga
  pesan di bawah batas 1232 byte.
- Ed25519 deterministik; openssl memerlukan `-rawin`; precompile
  Ed25519Program memverifikasi lewat offset, dengan `0xffff` berarti
  "instruksi ini".

---

## Referensi

- Dokumentasi Solana — https://solana.com/docs (Program Derived Addresses, SPL
  Token, Versioned Transactions, Ed25519 Program)
- Sumber SPL Token Program — https://github.com/solana-labs/solana-program-library
- Spesifikasi Borsh — https://borsh.io
- RFC 8032 — Ed25519 (Edwards-Curve Digital Signature Algorithm)
