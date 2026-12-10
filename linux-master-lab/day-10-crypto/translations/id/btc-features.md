# ₿ Bitcoin — Daftar Fitur Kriptografi Lengkap

## 1. Kriptografi Kunci

### 1.1 Kurva Eliptik: secp256k1
- Persamaan kurva: **y² = x³ + 7**
- Prime field 256-bit: p = 2²⁵⁶ − 2³² − 977
- Kunci privat: sembarang integer 256-bit dalam [1, n-1]
- Kunci publik: private_key × G (perkalian titik, satu arah)

### 1.2 Kunci Compressed vs Uncompressed
- **Uncompressed**: 65 byte = prefiks `04` + X (32 byte) + Y (32 byte)
- **Compressed**: 33 byte = prefiks `02` atau `03` + X (32 byte)
- Dompet modern selalu menggunakan kunci compressed

### 1.3 Format Kunci Privat
| Format | Deskripsi |
|---|---|
| Raw hex | 64 karakter hex, 32 byte |
| WIF | Base58Check encoded, dimulai `5`, `K`, atau `L` |
| WIF-compressed | Dengan flag kompresi, dimulai `K` atau `L` |

---

## 2. Derivasi Alamat

### 2.1 Alamat P2PKH (Legacy, dimulai `1`)
```
1. Kunci privat → secp256k1 → Kunci publik (33 byte compressed)
2. SHA-256(kunci publik) = 32 byte
3. RIPEMD-160(langkah 2) = 20 byte [= Hash160]
4. Tambah byte versi: 0x00 (mainnet)
5. Double SHA-256 → 4 byte pertama = checksum
6. Base58Check encode → alamat (dimulai 1)
```

### 2.2 Alamat P2SH (Multisig, dimulai `3`)
```
1. Tulis redeem script (mis. 2-of-3 multisig)
2. SHA-256(script) → RIPEMD-160 = 20 byte
3. Byte versi 0x05, checksum, Base58Check encode
```

### 2.3 Bech32 / SegWit (dimulai `bc1q`)
- BIP173: Encoding Bech32 dengan deteksi error BCH
- P2WPKH: `bc1q` + program witness 20 byte

### 2.4 Taproot / Bech32m (dimulai `bc1p`)
- BIP341: Taproot dengan tanda tangan Schnorr

---

## 3. Penandatanganan Transaksi

### 3.1 ECDSA
- `z = SHA256(SHA256(tx))`
- Tanda tangan DER: `(r, s)` — ~71 byte
- Deterministic k (RFC 6979)

### 3.2 Tanda Tangan Schnorr (Taproot, BIP340)
- 64 byte flat (vs DER ECDSA 71 byte)
- Agregasi kunci: MuSig2
- Verifikasi batch

---

## 4. Hashing di Bitcoin

| Kasus Penggunaan | Algoritma |
|---|---|
| TXID | SHA-256(SHA-256(tx_bytes)) |
| Hash blok | SHA-256(SHA-256(block_header)) |
| Alamat dari pubkey | SHA-256 → RIPEMD-160 |
| Node Merkle tree | SHA-256(SHA-256(kiri + kanan)) |

---

## 5. BIP Penting

| BIP | Judul | Fitur |
|---|---|---|
| BIP32 | HD Wallets | HMAC-SHA512 |
| BIP39 | Mnemonic | PBKDF2-HMAC-SHA512 |
| BIP340 | Schnorr | 64-byte, batch verify |
| BIP341 | Taproot | Schnorr + MAST |
