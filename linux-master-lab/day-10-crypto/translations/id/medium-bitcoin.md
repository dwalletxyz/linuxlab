# Bitcoin — Panduan Belajar Laboratorium Menengah

> **Sumber:** Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5 (Dompet), Ch. 6 (Transaksi), Ch. 7 (Transaksi Lanjutan dan Scripting), Ch. 9 (Blockchain)

Panduan ini menelusuri empat skrip Bitcoin dari laboratorium menengah dan
pendalaman model UTXO, dengan hex nyata dan alamat yang dihasilkan saat
menjalankan laboratorium.

---

## Berkas dan Peta Bab

| Berkas | Deskripsi | Bab Buku |
|--------|-----------|----------|
| `bip39-mnemonic.sh` | BIP39: entropi → checksum → pengelompokan 11-bit → indeks kata → benih PBKDF2 | Ch. 5 — Mnemonic Code Words |
| `hd-wallet.sh` | Derivasi kunci utama HMAC-SHA512, kunci anak diperkuat vs normal, jalur BIP44 | Ch. 5 — HD Wallets (BIP-32/BIP-44) |
| `script-types.sh` | Konstruksi alamat P2PKH (1...), P2SH (3...), P2WPKH (bc1q...) | Ch. 7 — Advanced Transactions and Scripting |
| `merkle-tree.sh` | Pohon Merkle double-SHA256, aturan duplikasi daun, konsep bukti SPV | Ch. 9 — The Blockchain (Merkle Trees) |
| `utxo-model.md` | Pendalaman model UTXO: input, output, biaya, kembalian, perbandingan dengan akun Ethereum | Ch. 6 — Transactions |

```bash
# Run in this order — bip39 produces the seed hd-wallet consumes
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh
```

---

## Pembuatan Mnemonik BIP39

Mnemonik BIP39 adalah cadangan yang dapat dibaca manusia untuk benih dompet.
Pipeline-nya:

1. Hasilkan 128 bit entropi (16 byte acak → 12 kata; 256 bit → 24 kata).
2. Hitung `SHA256(entropi)` dan ambil `ENT/32` bit pertama (4 bit untuk
   entropi 128-bit) sebagai checksum.
3. Gabungkan bit entropi + bit checksum → 132 bit.
4. Bagi menjadi 12 kelompok 11 bit; setiap kelompok 11 bit adalah indeks (0–2047)
   ke dalam daftar 2048 kata BIP39.
5. Regangkan mnemonik menjadi benih 512-bit dengan
   `PBKDF2-HMAC-SHA512(mnemonik, kata_sandi, 2048 iterasi)`.

Dari eksekusi `bip39-mnemonic.sh`:

```
Entropy (hex, 128 bits):  43cdeea6e5dc45c8be49c3d87f2316b7
SHA256(entropy):          1d814ce7eb701750672006d9318f565d...
Checksum (first 4 bits):  0001

Word  1: bits=01000011110  → index= 542
Word  2: bits=01101111011  → index= 891
Word  3: bits=10101001101  → index=1357
...12 words total (each word encodes 11 bits of the 132)
```

Vektor uji resmi BIP39 yang diverifikasi skrip:

```
Mnemonic: abandon abandon abandon abandon abandon abandon
          abandon abandon abandon abandon abandon about
Password: (empty)
PBKDF2-SHA512 seed (64 bytes):
5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc1
9a5ac40b389cd370d086206dec8aa6c43daea6690f20ad3d8d48b2d2ce9e38e4
```

Keempat bit checksum merupakan sekitar 1/33 dari entropi, sehingga kata yang
salah ketik terdeteksi dengan probabilitas tinggi saat pemulihan. Kata sandi
(sering disebut "kata ke-25") menambahkan rahasia kedua yang tidak pernah
dituliskan bersama mnemonik.

---

## Derivasi Dompet HD BIP32

Satu benih 64 byte menghasilkan seluruh pohon pasangan kunci. Primitif inti
adalah HMAC-SHA512:

```
I = HMAC-SHA512(key = chain_code, data = parent_key_material || index)
IL (left 32 bytes) = child private key
IR (right 32 bytes) = child chain code
```

Kunci utama diinisialisasi dengan kunci HMAC tetap:

```
I = HMAC-SHA512(key = 'Bitcoin seed', data = seed)
```

Dari `hd-wallet.sh`, menggunakan benih vektor uji BIP39:

```
Master private key (IL): ce200fc53474d209adbba6b9b4696a2bc3fb507bfb97ab8f7422aaff29ef459c
Master chain code (IR):  69174b4beb0ad18a6e9eed6c8fcb0f97689fde5262741d2726653e8dfa63a323
Compressed pubkey:       0208456cb247fa452d3e5d5264dfb77802049d23b52ea6c230e932f19e88c8a4c8
hash160(pubkey):         31295dee8f890dad76dfc347ede49002aa6b4c1e
```

### Derivasi Diperkuat vs Normal

| Derivasi | Rentang indeks | Data HMAC | Dapat diturunkan dari kunci publik induk? |
|---|---|---|---|
| Normal | 0 … 2³¹−1 | `pubkey (33 byte) \|\| index` | Ya |
| Diperkuat | 2³¹ … 2³²−1 | `0x00 \|\| privkey (32 byte) \|\| index` | Tidak |

Awalan `0x00` melapisi kunci privat 32 byte ke lebar 33 byte dari kunci
publik terkompresi, sehingga kedua format data tidak ambigu. Kunci yang
diperkuat melindungi induk: kunci publik yang diperluas yang bocor (pubkey +
kode rantai) dapat menurunkan anak normal tetapi tidak yang diperkuat, sehingga
tingkat diperkuat adalah tempat batas keamanan pohon berada.

### Jalur BIP44

```
m / purpose' / coin_type' / account' / change / address_index
m / 44'      / 0'         / 0'       / 0      / 0
```

- `44'` — tujuan BIP44
- `0'` — tipe koin 0 = Bitcoin mainnet
- `0'` — akun 0
- `0` — kembalian: 0 = alamat penerima, 1 = alamat kembalian
- `0` — indeks alamat 0

Dompet seperti Electrum, Ledger, dan Trezor memulihkan seluruh dompet dari
benih dengan mengulangi jalur ini secara deterministik.

---

## Jenis Skrip: P2PKH, P2SH, P2WPKH

Script Bitcoin adalah bahasa berbasis tumpukan, sengaja bukan Turing-lengkap.
Skrip pengunci (`scriptPubKey`) berkomitmen pada kondisi pengeluaran; skrip
pembuka kunci (`scriptSig`/witness) memenuhinya.

Dari eksekusi `script-types.sh`, semuanya dari satu pasang kunci:

```
Compressed public key: 024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf54
```

### P2PKH — Bayar ke Hash Kunci Publik

```
scriptPubKey = OP_DUP OP_HASH160 <hash160(pubkey)> OP_EQUALVERIFY OP_CHECKSIG
hex: 76a914d2ebe57d8bc5fe5751c45babb3d535fe26116f8288ac

hash160 = RIPEMD160(SHA256(pubkey)) = d2ebe57d8bc5fe5751c45babb3d535fe26116f82
Address = Base58Check(0x00 || hash160) = 1LEFVf6gvK84YeuBAxDdGtgFR6gozxxXZ3
```

Byte versi `0x00` menghasilkan awalan `1`.

### P2SH — Bayar ke Hash Skrip (BIP16)

P2SH berkomitmen pada *hash dari redeem script*, menyembunyikan kondisi hingga
waktu pengeluaran (multisig adalah penggunaan klasik):

```
Redeem script (1-of-1 multisig):
5121024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf5451ae
  OP_1 (0x51) <pubkey> OP_1 (0x51) OP_CHECKMULTISIG (0xae)

hash160(redeemScript) = a6b3de95d8e2620425c1a51fc210932176b8147d
scriptPubKey: a914a6b3de95d8e2620425c1a51fc210932176b8147d87
Address = Base58Check(0x05 || hash160) = 3GtTZwLrVTggntUsZWbzRPCj3txSui7Mm1
```

Byte versi `0x05` menghasilkan awalan `3`.

### P2WPKH — Bayar ke Hash Kunci Publik Witness (SegWit, BIP141)

```
scriptPubKey = OP_0 <20-byte witness program>
hex: 0014d2ebe57d8bc5fe5751c45babb3d535fe26116f82
```

`0x00` adalah versi witness, `0x14` mendorong hash160 20 byte. Pengkodean
Bech32 (BIP173) mengubah ini menjadi alamat `bc1q...` melalui konversi
kelompok 5-bit dan checksum BCH atas bagian yang dapat dibaca `bc`. SegWit
memindahkan data tanda tangan ke field witness terpisah, yang memperbaiki
maleabilitas transaksi dan mendiskon byte witness dalam perhitungan bobot
(lihat bagian UTXO di bawah).

---

## Pohon Merkle dan Bukti SPV

Setiap header blok membawa akar Merkle 32 byte yang berkomitmen pada semua
transaksi. Setiap node internal adalah:

```
node = SHA256(SHA256(left || right))
```

**Aturan level ganjil:** ketika sebuah level memiliki jumlah node ganjil,
node terakhir diduplikasi. Aturan klien Satoshi ini adalah sumber CVE-2012-2459
(maleabilitas pohon Merkle), sehingga klien SPV juga harus memverifikasi
keunikan TXID.

Dari `merkle-tree.sh` (5 daun, dua kejadian duplikasi):

```
Level 1: b848364e57d18acd...  94f482e7a33133b6...  1a8d7b67833ca467...
Level 2: 7ed712814b3876463ae3a583777f2b7cd17fd8f8838e73eb5c81b5ff1ca37a9d
         fe766c04d834cd050976f729154cd64d0886910520382a7fd96844ebfcfe0297
MERKLE ROOT: dd37c8850d658b39db71aa00d1e8354c952c6070aebfcdc46d095de074bf9c73
```

Bukti SPV untuk TXID 2 hanya membutuhkan 3 hash saudara — `O(log2 N)`, sekitar
12 hash untuk blok 4096 transaksi. Klien SPV (BIP37, dan filter blok
BIP157/158) memverifikasi inklusi transaksi terhadap akar Merkle di header
blok 80 byte tanpa mengunduh blok.

---

## Model UTXO — Contoh Nyata

> Mastering Bitcoin Ch. 6. Pembahasan lengkap di `medium/bitcoin/utxo-model.md`.

Bitcoin tidak memiliki akun atau saldo — hanya keluaran transaksi yang belum
digunakan (UTXO), masing-masing merupakan potongan satoshi yang tidak dapat
dibagi, dikunci pada sebuah skrip. Saldo dompet adalah jumlah UTXO yang dapat
digunakan oleh kunci-kuncinya.

### Transaksi 3 Input, 2 Output

Alice mengirim 0,75 BTC ke Bob dari tiga UTXO yang dimilikinya:

| UTXO | txid | vout | Nilai (satoshi) |
|------|------|------|-----------------|
| A | `aa1234...` | 0 | 30.000.000 (0,30 BTC) |
| B | `bb5678...` | 1 | 25.000.000 (0,25 BTC) |
| C | `cc9abc...` | 0 | 22.000.000 (0,22 BTC) |
| **Total masuk** | | | **77.000.000 (0,77 BTC)** |

| Keluaran | Penerima | Nilai (satoshi) |
|----------|----------|-----------------|
| 0 | Bob (pembayaran) | 75.000.000 (0,75 BTC) |
| 1 | Alice (kembalian) | 1.800.000 (0,018 BTC) |
| **Total keluar** | | **76.800.000 (0,768 BTC)** |

```
fee = sum(inputs) − sum(outputs)
fee = 77,000,000 − 76,800,000
fee = 200,000 satoshis (0.002 BTC)
```

Biaya bersifat implisit — tidak ada field biaya dalam transaksi mentah. Penambang
mengumpulkan berapa pun kelebihan input atas output. Transaksi tidak valid jika
output melebihi input.

### Kembalian dan Pemilihan Koin

UTXO tidak dapat digunakan sebagian, sehingga Alice menggunakan seluruh 0,77 BTC
dan mengirimkan 0,018 BTC kepada dirinya sendiri sebagai kembalian ke alamat
kembalian HD yang baru. Pemilihan koin dompet membuat trade-off antara ukuran
biaya (lebih sedikit input = transaksi lebih kecil = biaya lebih rendah) dan
privasi (menggabungkan UTXO secara publik menghubungkannya ke satu pemilik).

### Kematangan Coinbase

Transaksi pertama blok (coinbase) tidak memiliki input dan mencetak subsidi blok
(3,125 BTC setelah halving 2024) ditambah semua biaya. Outputnya tidak dapat
digunakan hingga 100 blok lagi terkonfirmasi, melindungi dari double-spend
koin yang baru dicetak terkait reorg.

### UTXO vs Model Akun

| Aspek | Bitcoin (UTXO) | Ethereum (Akun) |
|-------|---------------|-----------------|
| Unit dasar | Keluaran yang belum digunakan | Saldo akun |
| Paralelisme | Mudah — UTXO independen | Sulit — status bersama |
| Privasi | Lebih baik — banyak alamat natural | Lebih buruk — satu alamat digunakan ulang |
| Pencegahan double-spend | UTXO digunakan sekali | Nonce mencegah replay |
| Bukti klien ringan | Bukti inklusi Merkle | Bukti trie state |

### Bobot Transaksi SegWit

Sejak BIP141 (2017), ukuran diukur dalam bobot, bukan byte:

```
weight = base_size × 4 + witness_size × 1
```

Pengiriman P2WPKH sederhana: basis ~41 byte (bobot 164) + witness ~107 byte
(bobot 107) = 271 vbyte, dibandingkan ~192 byte untuk P2PKH legacy. Data
witness dihitung ¼ bobot, itulah mengapa SegWit memotong biaya efektif bagi
penggunanya dan meningkatkan kapasitas blok efektif menjadi ~1,7–2 MB.

---

## Poin-Poin Kunci

- 128 bit entropi + 4 bit checksum = 132 bit = 12 × indeks kata 11-bit.
- HMAC-SHA512 dengan kunci literal `'Bitcoin seed'` menginisialisasi kunci utama
  BIP32; kode rantai adalah penyesuaian satu arah.
- Anak diperkuat (`i ≥ 2³¹`) tidak dapat diturunkan dari kunci publik induk;
  anak normal bisa.
- P2PKH/P2SH/P2WPKH berbeda hanya pada *apa* yang dikomitkan skrip: hash pubkey,
  hash redeem-script, atau program witness.
- Pohon Merkle menggunakan double-SHA256 dan menduplikasi node terakhir pada level ganjil.
- Biaya bersifat implisit: `fee = sum(inputs) − sum(outputs)`.
- Bobot `= base × 4 + witness × 1` di bawah SegWit.

---

## Referensi

- Mastering Bitcoin, edisi ke-3, Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- BIP-32, BIP-39, BIP-44 — https://github.com/bitcoin/bips
- BIP-141 (SegWit), BIP-173 (Bech32) — https://github.com/bitcoin/bips
- CVE-2012-2459 — Latar belakang maleabilitas pohon Merkle
