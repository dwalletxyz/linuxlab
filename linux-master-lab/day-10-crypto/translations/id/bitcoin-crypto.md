# ₿ Tumpukan Kriptografi Bitcoin

## Kurva Eliptik: secp256k1

Bitcoin menggunakan kurva **secp256k1** yang didefinisikan oleh: y² = x³ + 7 atas prime field 256-bit.

- Kunci privat: 32 byte acak (integer 256-bit)
- Kunci publik: titik pada kurva (compressed = 33 byte, uncompressed = 65 byte)
- Pembuatan kunci: `private_key × G = public_key` (G = titik generator, satu arah)

```bash
# Buat kunci privat EC secp256k1
openssl ecparam -name secp256k1 -genkey -noout -out btc-private.pem

# Ekstrak kunci publik
openssl ec -in btc-private.pem -pubout -out btc-public.pem

# Lihat byte kunci mentah
openssl ec -in btc-private.pem -text -noout
```

---

## Langkah-Langkah Derivasi Alamat Bitcoin

```
Kunci Privat (256-bit acak)
        ↓  perkalian secp256k1
Kunci Publik (compressed 33 byte)
        ↓  SHA-256
Hash SHA-256
        ↓  RIPEMD-160
Hash Kunci Publik (20 byte)   ← "Hash160"
        ↓  Tambah version byte (0x00 = mainnet)
Payload Berversi
        ↓  SHA-256 dua kali → ambil 4 byte pertama = checksum
Payload Berversi + Checksum (25 byte)
        ↓  Enkoding Base58Check
Alamat Bitcoin  (dimulai dengan 1...)
```

---

## Hashing di Bitcoin

| Kasus Penggunaan | Algoritma |
|---|---|
| ID Transaksi (TXID) | SHA-256(SHA-256(tx_bytes)) |
| Hash blok | SHA-256(SHA-256(block_header)) |
| Alamat dari pubkey | SHA-256 lalu RIPEMD-160 |
| Node Merkle tree | SHA-256(SHA-256(kiri + kanan)) |
| Hash script (P2SH) | SHA-256 lalu RIPEMD-160 |

---

## Tanda Tangan Digital di Bitcoin

Bitcoin menggunakan **ECDSA** (Elliptic Curve Digital Signature Algorithm):

1. Hash transaksi: `z = SHA-256(SHA-256(tx))`
2. Pilih nonce acak `k`
3. Hitung `R = k × G`, gunakan R.x sebagai `r`
4. Hitung `s = k⁻¹(z + r × kunci_privat) mod n`
5. Tanda tangan = `(r, s)` yang dikodekan sebagai DER

```bash
# Tanda tangani pesan dengan kunci EC
openssl dgst -sha256 -sign btc-private.pem -out sig.der message.txt

# Verifikasi
openssl dgst -sha256 -verify btc-public.pem -signature sig.der message.txt
```

---

## BIP Penting (Terkait Kriptografi)

| BIP | Judul | Fitur Kriptografi |
|---|---|---|
| BIP32 | Dompet HD | Derivasi kunci HMAC-SHA512 |
| BIP39 | Frasa mnemonic | PBKDF2-HMAC-SHA512 |
| BIP340 | Tanda tangan Schnorr | 64-byte flat, verifikasi batch |
| BIP341 | Taproot | Schnorr + MAST |
| BIP350 | Bech32m | Enkoding Taproot |
