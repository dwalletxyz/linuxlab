# Ξ Tumpukan Kriptografi Ethereum

## Kurva Eliptik: secp256k1 (sama dengan Bitcoin)

Ethereum menggunakan **kurva yang sama** dengan Bitcoin (secp256k1), tetapi menurunkan alamat secara berbeda.

---

## Langkah-Langkah Derivasi Alamat Ethereum

```
Kunci Privat (256-bit acak)
        ↓  perkalian secp256k1
Kunci Publik tidak terkompresi (64 byte, tanpa awalan 0x04)
        ↓  keccak-256 (BUKAN SHA3-256!)
Hash keccak-256 (32 byte)
        ↓  Ambil 20 byte terakhir
Alamat Mentah (20 byte)
        ↓  Tambah awalan 0x
Alamat Ethereum  (0x + 40 karakter hex)
```

> ⚠️ Penting: Ethereum menggunakan **keccak-256**, yang berbeda dari SHA3-256 (padding berbeda)!

---

## Hashing di Ethereum

| Kasus Penggunaan | Algoritma |
|---|---|
| Alamat dari pubkey | keccak-256 dari byte pubkey |
| Hash transaksi | keccak-256 dari tx yang dikodekan RLP |
| Hash blok | keccak-256 dari header yang dikodekan RLP |
| Slot penyimpanan | keccak-256(kunci pemetaan ++ indeks slot) |
| Topik event | keccak-256 dari string tanda tangan event |

---

## EIP-191: Personal Sign

Saat dApp meminta "Sign Message", ia menggunakan EIP-191:
```
Awalan: "\x19Ethereum Signed Message:\n" + panjang(pesan)
Hash:   keccak-256(awalan + pesan)
Tanda tangan: ECDSA(hash, kunci_privat) → (r, s, v)
```
Awalan ini mencegah transaksi ditandatangani sebagai pesan biasa (serangan replay lintas protokol).

---

## EIP-712: Penandatanganan Data Terstruktur

Standar untuk menandatangani data terstruktur, banyak digunakan di DeFi:
```
Tanda tangan akhir = keccak-256("\x19\x01" + pemisah_domain + hash_struct)
```

---

## Ethereum 2.0 — Proof of Stake

Sejak The Merge (September 2022), Ethereum menggunakan tanda tangan **BLS12-381** untuk validator:
- Kunci publik: 48 byte
- Tanda tangan: 96 byte
- Ratusan tanda tangan validator dapat digabungkan menjadi SATU tanda tangan
