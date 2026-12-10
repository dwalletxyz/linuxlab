# Ethereum — Panduan Belajar Laboratorium Menengah

> **Sumber:** Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5 (Kunci, Alamat, Tanda Tangan Digital), Ch. 8 (Smart Contract), Appendix B (Pengkodean RLP)

Panduan ini menelusuri pembuatan keystore, pengkodean RLP dan transaksi,
penandatanganan bertipe EIP-712, dan calldata ABI, dengan hex nyata dari
hasil menjalankan laboratorium.

---

## Berkas dan Peta Bab

| Berkas | Deskripsi | Bab Buku |
|--------|-----------|----------|
| `keystore.sh` | kunci secp256k1 → keccak256 → alamat EIP-55 → KDF scrypt → JSON keystore | Ch. 5 — Keys, Addresses |
| `rlp-encode.sh` | Aturan pengkodean RLP dalam Python, mengodekan transaksi legacy lengkap, hash penandatanganan | Appendix B — RLP Encoding |
| `tx-structure.md` | Field tx legacy vs EIP-1559, rumus v, ecrecover, amplop bertipe | Ch. 5 — Digital Signatures |
| `eip712-sign.sh` | EIP-712 typeHash, domainSeparator, hashStruct, awalan 0x1901, penandatanganan | Ch. 5 — EIP-712 Typed Data |
| `abi-encode.sh` | Selektor fungsi, pengkodean ABI statik, head/tail dinamis (string) | Ch. 8 — Smart Contracts |

```bash
bash ethereum/keystore.sh      # keypair + keystore JSON structure
bash ethereum/rlp-encode.sh    # legacy transaction RLP encoding
bash ethereum/eip712-sign.sh   # build and sign a typed-data hash
bash ethereum/abi-encode.sh     # ERC-20 transfer() calldata
```

---

## keccak256 — Hash yang Benar

Ethereum menggunakan **keccak256**, submisi Keccak asli dari sebelum NIST
menfinalisasi SHA-3 dengan padding domain-separation yang berbeda.
`hashlib.sha3_256` Python adalah SHA3-256 dan menghasilkan **output yang
berbeda** untuk input yang sama. Laboratorium menggunakan `pycryptodome`:

```python
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(data)
k.digest()
```

Setiap alamat atau selektor yang dihitung dengan `sha3_256` akan salah
semata-mata.

---

## Derivasi Alamat dan EIP-55

1. Hasilkan kunci privat secp256k1 (32 byte).
2. Turunkan kunci publik **uncompressed** (65 byte), buang awalan `04` →
   64 byte mentah (x, y).
3. `keccak256(pubkey)` → ambil **20 byte terakhir** = alamat mentah.
4. Terapkan checksum EIP-55 dengan huruf campuran.

Dari eksekusi `keystore.sh`:

```
Private key: d84a19f388711e7339dba56dbc80c7da9591ac0ffef0e65ee5f46d0e8703865b
Pubkey x:    513a56ebeecba85fa28d3fe61b2f6609bcf7cad2178b15ccbffc9cc9edd39e25
Pubkey y:    87d6ce1ef81108d9dd4e80c19667d4325d9ec19cfe7ca1f23ca73a4366b33cff
keccak256(pubkey): de99349acd6c0664d0ecd3b78a59ba3c311de0d4cddbc6f8f034541dc0801f16
Raw address:       8a59ba3c311de0d4cddbc6f8f034541dc0801f16
EIP-55:            0x8A59ba3c311DE0d4CddbC6F8F034541DC0801f16
```

**Aturan EIP-55:** ubah alamat ke huruf kecil, hitung
`keccak256(string_hex_huruf_kecil)`, dan ubah ke huruf besar setiap huruf hex
yang nibble hash-nya ≥ 8. Ini menyematkan checksum dalam kapitalisasi huruf —
kesalahan ketik pada alamat ber-checksum akan gagal pemeriksaan hash.

---

## Keystore (Web3 Secret Storage v3)

Berkas keystore mengenkripsi kunci privat dengan AES-128-CTR, di mana kunci
enkripsi diregangkan dari kata sandi dengan **scrypt**:

```
derived_key = scrypt(password, salt, n, r, p, dklen=32)
cipher_key  = derived_key[0:16]
MAC         = keccak256(derived_key[16:32] || ciphertext)
```

Dari laboratorium (n=1024 demi kecepatan; produksi memakai n=262144):

```json
{
  "version": 3,
  "id": "6016a308-97a8-4a7c-a196-f9dc8da5b7a3",
  "address": "8A59ba3c311DE0d4CddbC6F8F034541DC0801f16",
  "crypto": {
    "cipher": "aes-128-ctr",
    "cipherparams": { "iv": "420e7b32ef5735cde6f8d54ba1210242" },
    "ciphertext": "c7921e12a1096923f954e5f76a65763268f184082ea63c4d9aaf8482b8cce749",
    "kdf": "scrypt",
    "kdfparams": { "dklen": 32, "n": 1024, "r": 8, "p": 1,
      "salt": "d604ad8e7b9b683412b730db957793847fe838808231515b89fc29028936c219" },
    "mac": "49baaec78700738abf72c0f78675eab43ec4058c9bfbce256979baae149d148e"
  }
}
```

Demo diakhiri dengan **uji gangguan**: membalik satu byte ciphertext membuat
pemeriksaan MAC gagal, dan tanpa MAC kunci privat yang salah akan didekripsi
diam-diam. MAC adalah lapisan integritas; scrypt adalah lapisan biaya brute-force.

---

## Pengkodean RLP

RLP (Recursive Length Prefix) adalah serialisasi universal Ethereum —
transaksi, blok, node trie state, receipt, dan pesan devp2p semuanya
menggunakannya. Ia hanya punya dua tipe, byte string dan list, dan tag tipe
tertanam di byte pertama:

| Aturan | Masukan | Keluaran |
|--------|---------|----------|
| 1 | byte tunggal 0x00–0x7f | dirinya sendiri (`0x01` → `01`) |
| 2 | string 0–55 byte | `0x80+len` + data (`'dog'` → `83646f67`) |
| 3 | string > 55 byte | `0xb7+len_of_len` + len + data |
| 4 | payload list ≤ 55 byte | `0xc0+total_len` + item |
| 5 | payload list > 55 byte | `0xf7+len_of_len` + len + item |

Integer adalah big-endian minimal dengan nol di depan dibuang, dan
**integer 0 dikodekan sebagai string kosong `0x80`, bukan `0x00`.**

### Pengkodean Transaksi Legacy Lengkap (EIP-155, chainId = 1)

Field: nonce=0, gasPrice=20 Gwei, gasLimit=21000,
to=`d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`, nilai=1 ETH, data kosong.
EIP-155 menambahkan `[chainId, 0, 0]` sebelum hashing:

```
RLP encoded tx (45 bytes):
ec808504a817c80082520894d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c880de0b6b3a764000080018080

First byte 0xec = 0xc0 + 0x2c → short list, payload 44 bytes
Signing hash = keccak256(RLP tx):
45b62aaa50b56f800f4701f9fc62b1daea3c70b61e69abc906f8fb6e05e9888c
```

---

## Field `v` dan Perlindungan Replay EIP-155

Pemulihan ECDSA menghasilkan `recovery_id` 0 atau 1. Sebelum EIP-155:

```
v = 27 + recovery_id          → 27 or 28
```

Transaksi yang sudah ditandatangani yang sama kemudian dapat di-replay di
fork mana pun. EIP-155 (Spurious Dragon, Oktober 2016) melipatkan chain ID
ke dalam `v`:

```
v = chainId × 2 + 35 + recovery_id
```

| Rantai | chainId | recovery_id 0 | recovery_id 1 |
|--------|---------|---------------|----------------|
| Mainnet | 1 | v = 37 | v = 38 |
| Goerli | 5 | v = 45 | v = 46 |

Transaksi mainnet (v=37/38) tidak valid di BSC (chainId 56) karena pemulihan
menghasilkan pengirim yang berbeda atau langsung gagal.

### ecrecover — Dari Mana Pengirim Berasal

Transaksi **tidak** memuat kunci publik pengirim. Node menghitungnya:

1. Ekstrak `recovery_id` dari `v`.
2. Pulihkan kunci publik dari `(r, s, hash)` di secp256k1.
3. `keccak256(pubkey)` → 20 byte terakhir = alamat pengirim.

Ini menghemat ~33 byte per transaksi dibanding menyematkan kunci.

---

## EIP-1559 (Tipe 2) dan EIP-2718

EIP-1559 (hard fork London, Agustus 2021) menggantikan `gasPrice` dengan:

| Field | Deskripsi |
|-------|-----------|
| `chainId` | eksplisit, tidak lagi dikodekan dalam `v` |
| `maxPriorityFeePerGas` | tip untuk penambang |
| `maxFeePerGas` | batas atas total biaya per gas |
| `accessList` | entri `[alamat, [storageKeys]]` yang pra-hangat |

```
effective_fee = min(maxFeePerGas, baseFee + maxPriorityFeePerGas)
```

`baseFee` dibakar; hanya priority fee yang sampai ke penambang. Pada transaksi
tipe-2, `v` hanya bernilai 0 atau 1 (recovery_id, tanpa pengkodean rantai).

**EIP-2718** membungkus semuanya dalam amplop bertipe:

```
typed_tx = type_byte || rlp(fields)

Legacy  — no prefix (starts 0xc0–0xff, an RLP list byte)
Type 1  — 0x01 (EIP-2930, access list)
Type 2  — 0x02 (EIP-1559)
```

### Contoh Penandatanganan Lengkap

chainId 1, nonce 5, gasPrice 20 Gwei, gasLimit 21000,
to `0xd3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`, nilai 1 ETH:

```
Step 1  signing_hash = keccak256(rlp([nonce, gasPrice, gasLimit,
                                       to, value, data, chainId, 0, 0]))
Step 2  (r, s, rec_id) = secp256k1_sign(signing_hash, privkey)
        v = 1 × 2 + 35 + rec_id  →  37 or 38
Step 3  raw_tx = rlp([nonce, gasPrice, gasLimit, to, value, data, v, r, s])
        tx_hash = keccak256(raw_tx)      ← the block-explorer hash
```

---

## Penandatanganan Data Bertipe EIP-712

EIP-712 memungkinkan dompet menampilkan data terstruktur ("Transfer ke:
0xd3cd... Jumlah: 1 ETH") alih-alih hash buram. Tiga lapisan pemisahan:

- **typeHash** — berkomitmen pada skema struct (mencegah kebingungan tipe).
- **domainSeparator** — berkomitmen pada nama dApp + chainId (mencegah replay
  tanda tangan lintas aplikasi).
- **awalan `0x1901`** — byte `0x19` EIP-191 ditambah `0x01`, mencegah byte
  yang ditandatangani menjadi transaksi RLP valid.

Dari eksekusi `eip712-sign.sh` (domain `LabDApp`, chainId 1):

```
typeHash(Transfer(address to,uint256 amount)):
    c078646723bf20f8e2b15448254992f091e1224e4a97df3afabb94146bc40314
typeHash(EIP712Domain(string name,uint256 chainId)):
    cc85e4a69ca54da41cc4383bb845cbd1e15ef8a13557a6bed09b8bea2a0d92ff

domainSeparator: ef575a0232bc119f312b385df119f99e012a88235b6ade958d5a8ef79e2e6512
hashStruct:      0ea866c9cdd0ea32c13844b5d29c904f8e511d69be80b6648aed68726a88fbb7
final hash = keccak256(0x1901 || domainSeparator || hashStruct):
             900f8edcb47ccd2e4b3751965eb7b632f2707999e42a192c3ab566078f07ebb2
```

Dompet menandatangani hash akhir 32 byte secara **langsung** — dengan openssl
itu `pkeyutl -sign -rawin`, bukan `dgst -sha256 -sign` yang akan melakukan
pre-hash dan menghasilkan tanda tangan tidak valid. Laboratorium memverifikasi
tanda tangan terhadap hash mentah di akhir.

---

## Pengkodean ABI

ABI adalah konvensi pemanggilan biner untuk kontrak. Calldata adalah
`[selektor 4 byte][argumen terkode]`, di mana selektor adalah 4 byte pertama
dari `keccak256(signature_kanonik)`.

### Statik: transfer(address,uint256)

```
keccak256("transfer(address,uint256)"):
    a9059cbb2ab09eb219583f4a59a5d0623ade346d962bcd4e46b11da047c9049b
selector: a9059cbb            ← the well-known ERC-20 transfer selector

arg1 address ab8483f64d9c6d1ecf9b849ae677dd3315835cb2 (left-padded to 32)
    000000000000000000000000ab8483f64d9c6d1ecf9b849ae677dd3315835cb2
arg2 uint256 1000 × 10^18
    00000000000000000000000000000000000000000000003635c9adc5dea00000

calldata (68 bytes = 4 + 32 + 32):
a9059cbb000000000000000000000000ab8483f64d9c6d1ecf9b849ae677dd3315835cb2
00000000000000000000000000000000000000000000003635c9adc5dea00000
```

### Dinamis: setMessage(string)

Tipe dinamis (string, bytes, array) menggunakan pengkodean head/tail — offset
32 byte di head menunjuk ke `panjang + data` di tail:

```
selector:  368b8772
offset:    0000...0020   (32 — data starts right after the head)
length:    0000...000e   (14 bytes)
data:      48656c6c6f20457468657265756d  'Hello Ethereum' + zero padding
```

Tipe statik selalu menempati tepat 32 byte; `address` dipadatkan dengan nol di
**kiri** (ia adalah bilangan bulat tak bertanda, bukan byte string).

---

## Poin-Poin Kunci

- keccak256 ≠ SHA3-256 — padding-nya berbeda; gunakan keccak dari pycryptodome.
- Alamat = 20 byte terakhir dari keccak256(pubkey uncompressed tanpa awalan 04).
- Checksum EIP-55 hidup dalam kapitalisasi huruf, diverifikasi lewat keccak256
  bentuk huruf kecil.
- RLP hanya punya string dan list; integer 0 adalah string kosong (0x80).
- EIP-155: tandatangani dengan `[chainId, 0, 0]` ditambahkan, publikasikan
  dengan `v` menggantikannya; `v = chainId × 2 + 35 + recovery_id`.
- ecrecover merekonstruksi pengirim — tidak ada kunci publik yang disimpan
  on-chain.
- Hash akhir EIP-712 = `keccak256(0x1901 || domainSeparator || hashStruct)`,
  ditandatangani mentah.
- ABI: selektor + slot 32 byte; tipe dinamis memakai offset+panjang+data.

---

## Referensi

- Mastering Ethereum, Antonopoulos & Wood — Ch. 5, 6, 8, Appendix B
- EIP-55, EIP-155, EIP-712, EIP-1559, EIP-2718 — https://eips.ethereum.org
- Web3 Secret Storage Definition (keystore v3) — https://github.com/ethereum/wiki
