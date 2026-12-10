# ◎ Solana — Daftar Fitur Kriptografi Lengkap

## 1. Kriptografi Kunci: Ed25519

### 1.1 Kurva Ed25519
- Bilangan prima: 2²⁵⁵ − 19
- Kunci privat (seed): 32 byte acak
- Kunci publik: 32 byte (selalu 32 byte)
- Keamanan: ~128-bit

### 1.2 Format Keypair
| Format | Ukuran | Deskripsi |
|---|---|---|
| Seed | 32 byte | Rahasia acak |
| Keypair JSON | 64 byte | Seed + kunci publik |
| Kunci publik | 32 byte | Titik pada kurva Ed25519 |
| Alamat (base58) | 43–44 char | Base58 dari 32-byte pubkey |

---

## 2. Format Alamat

```
Kunci Publik Ed25519 (32 byte)
        ↓  Enkoding Base58 (alfabet Bitcoin)
Alamat Solana (43–44 karakter)
```
- Tanpa hashing, tanpa checksum, tanpa byte versi
- Alamat **adalah** kunci publik itu sendiri

---

## 3. Tanda Tangan Digital: EdDSA

```
1. Nonce: r = SHA-512(half2_seed || pesan)
2. R = r × B (basis)
3. S = (r + SHA-512(R || pubkey || pesan) × privkey) mod l
4. Tanda tangan = R (32 byte) + S (32 byte) = 64 byte
```

Sifat:
- **Deterministik** — tidak ada nonce acak
- **Verifikasi batch** yang efisien
- **Tahan serangan timing**

---

## 4. Program Derived Addresses (PDA)

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
# PDA valid = berada di luar kurva Ed25519 (tidak ada kunci privat)
```

---

## 5. Proof of History (PoH)

VDF (Fungsi Penundaan Terverifikasi) berbasis SHA-256:
```
hash_0 = SHA-256(nilai_awal)
hash_1 = SHA-256(hash_0)
...urutan SHA-256 yang panjang...
```
- Membuktikan bahwa waktu telah berlalu
- Pembuatan: sequential (tidak bisa diparalelkan)
- Verifikasi: paralel (sangat cepat)

---

## 6. Perbandingan Lengkap: BTC vs ETH vs SOL

| Fitur | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| Kurva | secp256k1 | secp256k1 | Ed25519 |
| Tanda tangan | ECDSA | ECDSA | EdDSA |
| Hash alamat | SHA-256+RIPEMD-160 | keccak-256 | Tidak ada |
| Enkoding | Base58Check | Hex (0x) | Base58 |
| Ukuran tanda tangan | ~71 byte | 65 byte | 64 byte |
| Deterministik | Ya (RFC 6979) | Impl-dependent | Selalu |
| Smart contract | Script terbatas | EVM (Turing) | BPF (Turing) |
| Throughput | ~7 TPS | ~15 TPS | ~65.000 TPS |
