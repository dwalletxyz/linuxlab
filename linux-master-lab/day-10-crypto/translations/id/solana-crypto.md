# ◎ Tumpukan Kriptografi Solana

## Kurva Eliptik: Ed25519 (Curve25519)

Solana menggunakan **Ed25519** — keluarga kurva yang berbeda dari Bitcoin/Ethereum.

| Properti | Nilai |
|---|---|
| Kurva | Bentuk Twisted Edwards dari Curve25519 |
| Field | 255-bit prima: 2²⁵⁵ − 19 |
| Ukuran kunci | 32 byte privat, 32 byte publik |
| Ukuran tanda tangan | 64 byte |
| Algoritma | EdDSA |

Keunggulan dibanding secp256k1:
- **Deterministik** — tanpa nonce acak (tidak ada kerentanan reuse-k)
- **Lebih cepat** — verifikasi batch efisien
- **Lebih kecil** — tanda tangan 64 byte vs ~71 byte DER ECDSA
- **Tahan serangan timing**

---

## Pembuatan Keypair

```bash
# Buat keypair ed25519 dengan OpenSSL
openssl genpkey -algorithm ed25519 -out sol-private.pem
openssl pkey -in sol-private.pem -pubout -out sol-public.pem

# Jika Solana CLI terpasang
solana-keygen new --outfile ~/solana-keypair.json
solana-keygen pubkey ~/solana-keypair.json
```

---

## Format Alamat Solana

Alamat Solana adalah **kunci publik 32 byte** yang dikodekan Base58.

```
Kunci Publik Ed25519 (32 byte)
        ↓  Enkoding Base58
Alamat Solana  (43–44 karakter)
```

Berbeda dari Bitcoin (hash + checksum) dan Ethereum (ekor keccak) — alamat Solana **adalah** kunci publik itu sendiri.

---

## Program Derived Addresses (PDA)

PDA adalah alamat deterministik **tanpa kunci privat** — tidak bisa menandatangani secara mandiri:

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
```

---

## Proof of History (PoH)

Inovasi unik Solana — Verifiable Delay Function (VDF) berbasis SHA-256:
```
hash_0 = SHA-256(nilai_awal)
hash_1 = SHA-256(hash_0)
hash_2 = SHA-256(hash_1)
...
```
Membuktikan bahwa waktu telah berlalu antar-event. Tidak bisa diparalelkan saat dibuat, tapi bisa diverifikasi secara paralel.

---

## Perbandingan: BTC vs ETH vs SOL

| Fitur | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| Kurva | secp256k1 | secp256k1 | Ed25519 |
| Tanda tangan | ECDSA | ECDSA | EdDSA |
| Hash alamat | SHA-256 + RIPEMD-160 | keccak-256 | Tidak ada |
| Enkoding | Base58Check | Hex (0x) | Base58 |
| Ukuran tanda tangan | ~71 byte | 65 byte | 64 byte |
| Deterministik | Ya (RFC 6979) | Tergantung impl. | Selalu |
