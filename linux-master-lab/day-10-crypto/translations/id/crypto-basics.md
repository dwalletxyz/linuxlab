# 🔑 Dasar-Dasar Kriptografi — Alat Linux

## 1. Hashing

Fungsi hash mengambil input sembarang dan mengembalikan digest dengan panjang tetap.
Sifat-sifat: deterministik, satu arah, efek avalanche (perubahan 1 bit → output yang sama sekali berbeda).

| Algoritma | Panjang Output | Perintah Linux |
|---|---|---|
| MD5 | 128-bit / 32 karakter hex | `echo -n 'text' \| md5sum` |
| SHA-1 | 160-bit / 40 karakter hex | `echo -n 'text' \| sha1sum` |
| SHA-256 | 256-bit / 64 karakter hex | `echo -n 'text' \| sha256sum` |
| SHA-512 | 512-bit / 128 karakter hex | `echo -n 'text' \| sha512sum` |
| RIPEMD-160 | 160-bit / 40 karakter hex | `openssl dgst -ripemd160` |
| keccak-256 | 256-bit / 64 karakter hex | Digunakan Ethereum (bukan SHA3-256!) |

```bash
# Hash sebuah string
echo -n 'hello' | sha256sum

# Hash file dan verifikasi integritas
sha256sum /path/to/file > file.sha256
sha256sum -c file.sha256
```

---

## 2. Encoding (BUKAN enkripsi)

Encoding adalah transformasi yang dapat dibalik tanpa kunci rahasia — mengubah format, bukan kerahasiaan.

| Encoding | Tujuan | Perintah Linux |
|---|---|---|
| Base64 | Transport teks aman-biner | `echo -n 'text' \| base64` |
| Hex (xxd) | Periksa byte | `echo -n 'AB' \| xxd -p` |
| URL encode | HTTP query strings | `python3 -c "import urllib.parse; print(urllib.parse.quote('a b'))"` |
| ROT13 | Caesar cipher (geser 13) | `echo 'text' \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` |

```bash
# Perjalanan pulang-pergi Base64
echo -n 'Kali Linux' | base64 | base64 -d

# Hex dump
echo -n 'hello' | xxd
echo -n 'hello' | xxd -p        # hanya hex biasa
```

---

## 3. Enkripsi Simetris

Kunci yang sama mengenkripsi dan mendekripsi. Cepat. Digunakan untuk data massal.

```bash
# Enkripsi file dengan AES-256-CBC
openssl enc -aes-256-cbc -pbkdf2 -in plaintext.txt -out encrypted.bin

# Dekripsi
openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -out decrypted.txt

# Buat kunci acak 256-bit (hex)
openssl rand -hex 32
```

---

## 4. Enkripsi Asimetris / Kriptografi Kunci Publik

Dua kunci: **kunci privat** (dirahasiakan) dan **kunci publik** (dibagikan bebas).
- Enkripsi dengan kunci publik → hanya kunci privat yang bisa mendekripsi
- Tanda tangani dengan kunci privat → siapapun dengan kunci publik bisa memverifikasi

```bash
# Buat pasangan kunci RSA 2048-bit
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem

# Enkripsi
openssl rsautl -encrypt -pubin -inkey public.pem -in msg.txt -out msg.enc

# Dekripsi
openssl rsautl -decrypt -inkey private.pem -in msg.enc -out msg.txt

# Tanda tangan
openssl dgst -sha256 -sign private.pem -out sig.bin msg.txt

# Verifikasi
openssl dgst -sha256 -verify public.pem -signature sig.bin msg.txt
```

---

## 5. Poin-Poin Utama

- **Hash** = sidik jari, satu arah, tanpa kunci
- **Encoding** = perubahan format, tidak ada rahasia, sepenuhnya reversibel
- **Simetris** = satu kunci rahasia bersama, cepat
- **Asimetris** = pasangan kunci, lebih lambat, digunakan untuk tanda tangan dan pertukaran kunci
- **secp256k1** = kurva eliptik yang digunakan oleh Bitcoin dan Ethereum
- **ed25519** = kurva eliptik yang digunakan oleh Solana (lebih cepat, tanda tangan lebih kecil)
