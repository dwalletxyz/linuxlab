# Laboratorium Kriptografi Blockchain Tingkat Menengah — Panduan Belajar

> **Sumber:** Mastering Bitcoin (Andreas M. Antonopoulos), Mastering Ethereum (Antonopoulos & Gavin Wood), Dokumentasi Solana (https://solana.com/docs)

Panduan ini mencakup seluruh laboratorium menengah: apa saja yang menjadi
dasarnya, cara menjalankannya, dan apa yang diajarkan oleh setiap skrip.
Laboratorium menengah berada di antara laboratorium pemula (`../blockchain/`)
dan laboratorium lanjutan (`../advanced/`). Setiap konsep di sini diambil
dari bab kanonik salah satu dari tiga sumber di atas.

---

## Prasyarat

| Alat | Versi yang Diperlukan | Pemeriksaan |
|------|-----------------------|-------------|
| openssl | 3.x | `openssl version` |
| python3 | 3.10+ | `python3 --version` |
| pycryptodome | sembarang versi | `python3 -c "from Cryptodome.Hash import keccak"` |
| base58 (Python) | sembarang versi | `python3 -c "import base58"` |

Semua skrip berjalan secara offline. Tidak ada koneksi jaringan, tidak ada
status rantai, tidak ada dana testnet — setiap kunci, tanda tangan, dan hash
dibuat secara lokal di subdirektori `generated/` di samping skrip-skrip tersebut.

```bash
# Verify all prerequisites in one go
openssl version
python3 --version
python3 -c "from Cryptodome.Hash import keccak; print('pycryptodome OK')"
python3 -c "import base58; print('base58 OK')"
```

---

## Peta Direktori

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

## Tujuan Pembelajaran

| Konsep | Skrip | Bab Buku / Dokumentasi |
|--------|-------|------------------------|
| Entropi BIP39 → kata mnemonik | `bitcoin/bip39-mnemonic.sh` | MB Ch. 5 — Mnemonic Code Words |
| Derivasi kunci dompet HD BIP32 | `bitcoin/hd-wallet.sh` | MB Ch. 5 — HD Wallets |
| Jenis skrip Bitcoin (P2PKH/P2SH/P2WPKH) | `bitcoin/script-types.sh` | MB Ch. 7 — Transactions |
| Konstruksi pohon Merkle Bitcoin | `bitcoin/merkle-tree.sh` | MB Ch. 9 — The Blockchain |
| Model UTXO, biaya, dan bobot SegWit | `bitcoin/utxo-model.md` | MB Ch. 6 — Transactions |
| Keystore Ethereum + checksum EIP-55 | `ethereum/keystore.sh` | ME Ch. 5 — Keys, Addresses |
| Pengkodean RLP + perlindungan replay EIP-155 | `ethereum/rlp-encode.sh` | ME Appendix B, Ch. 5 |
| Struktur field transaksi Ethereum | `ethereum/tx-structure.md` | ME Ch. 5 — Digital Signatures |
| Penandatanganan data bertipe EIP-712 | `ethereum/eip712-sign.sh` | ME Ch. 5 — EIP-712 |
| Pengkodean calldata ABI | `ethereum/abi-encode.sh` | ME Ch. 8 — Smart Contracts |
| Derivasi PDA Solana + bump seed | `solana/pda-derive.sh` | Solana Docs — PDAs |
| Tata letak akun SPL Token Mint | `solana/spl-token.sh` | Solana Docs — SPL Token |
| Konstruksi transaksi berversi (v0) | `solana/versioned-tx.sh` | Solana Docs — Versioned Tx |
| Penandatanganan Ed25519 + tata letak precompile | `solana/ed25519-verify.sh` | Solana Docs — Ed25519 Program |

Setiap baris adalah siklus umpan balik penuh: baca babnya, jalankan skrip,
baca keluaran hex, dan verifikasikan terhadap deskripsi algoritma dalam buku.

---

## Cara Menjalankan Laboratorium

Jalankan skrip setiap rantai secara berurutan. Bitcoin terlebih dahulu:
`bip39-mnemonic.sh` menghasilkan kosakata benih yang dikonsumsi oleh
`hd-wallet.sh`, sehingga urutan penting untuk narasi meskipun skrip-skrip
tersebut bersifat mandiri.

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

Dua pendalaman `.md` (`bitcoin/utxo-model.md` dan `ethereum/tx-structure.md`)
adalah bahan bacaan, bukan skrip — buka keduanya bersamaan dengan eksekusi skrip.

Catatan dari satu kali menjalankan penuh:

- `bip39-mnemonic.sh` memverifikasi vektor uji resmi BIP39
  (`abandon × 11 + about` → benih 64 byte yang dimulai `5eb00bbd...`) dan
  mencetak hasil PBKDF2.
- `hd-wallet.sh` menggunakan benih vektor uji yang sama, menurunkan kunci
  utama BIP32 `ce200fc53474d209...`, dan menelusuri jalur `m/44'/0'/0'/0/0`.
- `script-types.sh` membangun alamat P2PKH (`1LEFVf6gvK84Y...`), alamat P2SH
  (`3GtTZwLrVTgg...`), dan program witness P2WPKH dari satu pasang kunci.
- `merkle-tree.sh` membangun pohon dengan 5 daun (jumlah ganjil → aturan
  duplikasi node terakhir) dan mencetak akar `dd37c8850d658b39...`.
- Skrip Ethereum masing-masing diakhiri dengan langkah verifikasi: batas MAC
  untuk keystore, verifikasi tanda tangan untuk EIP-712, dan pemeriksaan
  jumlah byte untuk RLP dan ABI.
- Skrip Solana diakhiri dengan uji gangguan (penolakan pesan salah Ed25519)
  dan pemeriksaan struktural (byte pertama `0x80` untuk pesan v0).

---

## Apa yang Ditambahkan Level "Menengah" Dibanding Laboratorium Pemula

Laboratorium pemula (`../blockchain/`) mencakup primitif secara terpisah:
meng-hash sebuah string, membuat kunci secp256k1, menandatangani pesan,
mengkodekan payload dalam base58. Laboratorium menengah merangkai primitif
tersebut menjadi struktur yang benar-benar digunakan oleh dompet dan node:

- **Dompet**: mnemonik BIP39 dan derivasi HD BIP32 — mekanisme di balik
  frasa cadangan 12/24 kata.
- **Alamat**: konstruksi penuh skrip P2PKH/P2SH/P2WPKH, dan alamat Ethereum
  dengan checksum keccak256 → EIP-55.
- **Transaksi**: transaksi legacy yang dikodekan RLP, perlindungan replay
  EIP-155, biaya dinamis EIP-1559, dan format pesan v0 Solana.
- **Verifikasi**: pohon Merkle dan bukti SPV (cara klien ringan mempercayai
  tanpa mengunduh blok penuh), dan tata letak precompile Ed25519 (cara Solana
  memverifikasi tanda tangan secara native).
- **Format biner**: calldata ABI, akun SPL Mint yang diserialisasi Borsh, dan
  compact-u16 — pengkodean yang terlihat di block explorer dan hex dump transaksi.

Singkatnya: laboratorium pemula menjawab "apa itu hash dan tanda tangan?" dan
laboratorium menengah menjawab "bagaimana Bitcoin, Ethereum, dan Solana
benar-benar menggunakannya?"

---

## Apa yang Akan Dicakup Laboratorium Lanjutan

Laboratorium lanjutan (`../advanced/`) melanjutkan trajektori ini:

- **Bitcoin Taproot** — tanda tangan Schnorr, MAST, pengeluaran jalur kunci vs jalur skrip.
- **Trie state Ethereum** — struktur Merkle Patricia Trie dan bukti inklusi MPT.
- **Kompresi akun Solana** — state pohon Merkle, pohon Merkle konkuren.
- **Jembatan lintas rantai** — skema tanda tangan ambang batas dan model kepercayaannya.

---

## Daftar Periksa Studi

- [ ] Jelaskan mengapa 128 bit entropi menghasilkan tepat 12 kata BIP39.
- [ ] Turunkan kunci anak yang diperkuat dari kunci utama dan jelaskan mengapa
      awalan `0x00` berbeda antara derivasi diperkuat dan normal.
- [ ] Bangun alamat P2PKH dari kunci publik dan verifikasikan byte versi.
- [ ] Telusuri pohon Merkle dengan 5 daun dan jelaskan aturan duplikasi node terakhir.
- [ ] Hitung biaya transaksi dari input dan output tanpa field biaya.
- [ ] Hasilkan alamat EIP-55 dengan checksum dan jelaskan aturan keccak256.
- [ ] Kodekan RLP untuk transaksi legacy dan temukan field chainId EIP-155.
- [ ] Nyatakan rumus `v` EIP-155 dan apa yang dilindungi oleh setiap suku.
- [ ] Rakit hash penandatanganan EIP-712 dari typeHash + domainSeparator.
- [ ] Kodekan ABI untuk `transfer(address,uint256)` dan hitung 68 byte-nya.
- [ ] Turunkan sebuah PDA, jelaskan bump seed, dan mengapa harus berada di luar kurva.
- [ ] Dekode akun SPL Mint 82 byte field demi field.
- [ ] Jelaskan compact-u16 dan mengapa Solana menggunakannya untuk panjang array.

---

## Referensi

- Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5, 8, Appendix B
- Dokumentasi Solana — https://solana.com/docs
- BIP-39, BIP-32, BIP-44, BIP-141, BIP-173 — https://github.com/bitcoin/bips
- EIP-55, EIP-155, EIP-1559, EIP-2718, EIP-712 — https://eips.ethereum.org
