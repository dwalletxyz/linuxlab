# 📋 Lembar Contekan Linux Master Lab — Bahasa Indonesia

## Navigasi
```bash
pwd                    # Tampilkan direktori saat ini
ls -lahtr              # Daftar semua file
cd /path               # Pindah direktori
cd -                   # Kembali ke direktori sebelumnya
tree -La 2             # Tampilan pohon visual
```

## Operasi File
```bash
cat file               # Tampilkan file
head -20 file          # 20 baris pertama
tail -f file           # Ikuti file secara live
cp -r src dst          # Salin rekursif
mv old new             # Pindah/ganti nama
rm -rf dir             # Hapus direktori
```

## Hashing & Encoding
```bash
md5sum file                       # Hash MD5
sha256sum file                    # Hash SHA256
echo -n 'teks' | md5sum           # Hash string
echo 'teks' | base64              # Encode Base64
echo 'dGVrcw==' | base64 -d      # Decode Base64
echo -n 'teks' | xxd -p          # Encode hex
openssl rand -base64 32           # Password acak
echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m'  # ROT13
```

## Blockchain
```bash
# Bitcoin — kunci secp256k1
openssl ecparam -name secp256k1 -genkey -noout -out btc.pem

# Ethereum — keccak-256
python3 -c "from Cryptodome.Hash import keccak; k=keccak.new(digest_bits=256); k.update(b'teks'); print(k.hexdigest())"

# Solana — kunci ed25519
openssl genpkey -algorithm ed25519 -out sol.pem
```

## Enkripsi
```bash
openssl enc -aes-256-cbc -pbkdf2 -in plain.txt -out cipher.bin   # Enkripsi
openssl enc -aes-256-cbc -pbkdf2 -d -in cipher.bin -out plain.txt # Dekripsi
openssl genrsa -out rsa.pem 2048                                  # Buat RSA
```

## Panjang Hash Referensi
| Panjang | Algoritma |
|--------|-----------|
| 32 hex | MD5 |
| 40 hex | SHA-1 / RIPEMD-160 |
| 64 hex | SHA-256 / keccak-256 |
| 128 hex | SHA-512 |
| 42 karakter (0x...) | Alamat Ethereum |
| 26-34 karakter (Base58) | Alamat Bitcoin P2PKH |
| 43-44 karakter (Base58) | Alamat Solana |
