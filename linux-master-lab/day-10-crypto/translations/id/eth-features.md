# Ξ Ethereum — Daftar Fitur Kriptografi Lengkap

## 1. Kriptografi Kunci

### 1.1 Derivasi Alamat
```
1. Kunci privat → secp256k1 × G → Kunci publik (64 byte, tanpa 0x04)
2. keccak-256(byte kunci publik) = 32 byte
3. Ambil 20 byte terakhir → Raw address
4. Tambah 0x → Alamat Ethereum
```

> ⚠️ **keccak-256 ≠ SHA3-256** — padding berbeda, hasil berbeda!

### 1.2 EIP-55 Checksum Address
- lowercase address → keccak-256 → nibble ≥ 8 → huruf besar

---

## 2. Hashing keccak-256

| Kasus Penggunaan | Algoritma |
|---|---|
| Alamat dari pubkey | keccak-256(64-byte pubkey) → 20 byte terakhir |
| Hash transaksi | keccak-256(RLP-encoded tx) |
| Hash blok | keccak-256(RLP-encoded header) |
| Slot penyimpanan | keccak-256(key ++ slot) |
| Topik event | keccak-256(event signature string) |
| Function selector | 4 byte pertama keccak-256(function sig) |

---

## 3. Penandatanganan Transaksi

### 3.1 Jenis Transaksi
| Tipe | EIP | Fitur |
|---|---|---|
| Legacy (type 0) | — | gasPrice |
| Type 1 | EIP-2930 | Access lists |
| Type 2 | EIP-1559 | maxFeePerGas |
| Type 3 | EIP-4844 | Blob data |

### 3.2 Proses Penandatanganan ECDSA
```
z = keccak-256(rlp_encoded_tx)
sign(z, kunci_privat) → (r, s, v)   — 65 byte
v = chainId × 2 + 35/36 (EIP-155)
```

---

## 4. Penandatanganan Pesan

### 4.1 EIP-191
```
Prefiks: "\x19Ethereum Signed Message:\n" + panjang(pesan)
Hash:    keccak-256(prefiks + pesan)
```

### 4.2 EIP-712
```
Hash akhir = keccak-256("\x19\x01" + pemisah_domain + hash_struct)
```

---

## 5. Ethereum 2.0 (PoS)

- Kurva **BLS12-381** untuk attestasi validator
- Kunci publik: 48 byte; Tanda tangan: 96 byte
- Agregasi ratusan tanda tangan menjadi satu

---

## 6. EIP Penting

| EIP | Judul | Fitur Kriptografi |
|---|---|---|
| EIP-55 | Checksum alamat | keccak-256 |
| EIP-155 | Perlindungan replay | chainId |
| EIP-191 | Tanda tangan personal | Penandatanganan pesan |
| EIP-712 | Data terstruktur | Typed signing |
| EIP-4337 | Abstraksi akun | Abstraksi tanda tangan |
