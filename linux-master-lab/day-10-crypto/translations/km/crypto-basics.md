# 🔑 មូលដ្ឋានគ្រឹះនៃគ្រីបតូ — ឧបករណ៍ Linux

## ១. ការ Hash (Hashing)

អនុគមន៍ hash យកទិន្នន័យណាមួយ ហើយបញ្ចេញ digest ដែលមានប្រវែងថេរ។
លក្ខណៈ​: deterministic (លទ្ធផលតែងតែដូចគ្នា), one-way (ដំណើរការតែមួយទិស), avalanche effect (ការផ្លាស់ប្តូរ ១ bit → លទ្ធផលខុសគ្នាទាំងស្រុង)។

| Algorithm | ប្រវែងលទ្ធផល | ពាក្យបញ្ជា Linux |
|---|---|---|
| MD5 | 128-bit / 32 តួ hex | `echo -n 'text' \| md5sum` |
| SHA-1 | 160-bit / 40 តួ hex | `echo -n 'text' \| sha1sum` |
| SHA-256 | 256-bit / 64 តួ hex | `echo -n 'text' \| sha256sum` |
| SHA-512 | 512-bit / 128 តួ hex | `echo -n 'text' \| sha512sum` |
| RIPEMD-160 | 160-bit / 40 តួ hex | `openssl dgst -ripemd160` |
| keccak-256 | 256-bit / 64 តួ hex | ប្រើដោយ Ethereum (មិនមែន SHA3-256!) |

```bash
# Hash string មួយ
echo -n 'hello' | sha256sum

# Hash ឯកសារ ហើយពិនិត្យភាពត្រឹមត្រូវ
sha256sum /path/to/file > file.sha256
sha256sum -c file.sha256
```

---

## ២. ការ Encode (Encoding) — មិនមែនការ Encrypt

Encoding គឺជាការបំប្លែងដែលអាចដំណើរការបញ្ច្រាស​ — វាផ្លាស់ប្តូរទម្រង់ ប៉ុន្តែមិនបង្ហែកព័ត៌មានសម្ងាត់ទេ។

| Encoding | គោលបំណង | ពាក្យបញ្ជា Linux |
|---|---|---|
| Base64 | ដឹកជញ្ជូន text ដែលមានសុវត្ថិភាព | `echo -n 'text' \| base64` |
| Hex (xxd) | ពិនិត្យ bytes | `echo -n 'AB' \| xxd -p` |
| URL encode | HTTP query strings | `python3 -c "import urllib.parse; print(urllib.parse.quote('a b'))"` |
| ROT13 | Caesar cipher (ផ្លាស់ ១៣) | `echo 'text' \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` |

```bash
# Base64 ទៅ​ ហើយ​ ត្រឡប់មកវិញ
echo -n 'Kali Linux' | base64 | base64 -d

# Hex dump
echo -n 'hello' | xxd
echo -n 'hello' | xxd -p        # hex ធម្មតា
```

---

## ៣. ការ Encrypt តែម្ខាង (Symmetric Encryption)

គ្រាប់ចុចតែមួយ ប្រើទាំង encrypt និង decrypt។ លឿន។ ប្រើសម្រាប់ទិន្នន័យច្រើន។

```bash
# Encrypt ឯកសារ ជាមួយ AES-256-CBC
openssl enc -aes-256-cbc -pbkdf2 -in plaintext.txt -out encrypted.bin

# Decrypt
openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -out decrypted.txt

# បង្កើត key ចៃដន្យ 256-bit (hex)
openssl rand -hex 32
```

---

## ៤. ការ Encrypt ពីរផ្នែក (Asymmetric / Public-Key)

គ្រាប់ចុចពីរ​: **private key** (សំងាត់) និង **public key** (ចែករំលែក)។
- Encrypt ជាមួយ public key → មានតែ private key ទើបអាច decrypt
- Sign ជាមួយ private key → អ្នកណាដែលមាន public key អាចផ្ទៀងផ្ទាត់

```bash
# បង្កើត RSA 2048-bit keypair
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem

# Encrypt
openssl rsautl -encrypt -pubin -inkey public.pem -in msg.txt -out msg.enc

# Decrypt
openssl rsautl -decrypt -inkey private.pem -in msg.enc -out msg.txt

# Sign
openssl dgst -sha256 -sign private.pem -out sig.bin msg.txt

# Verify
openssl dgst -sha256 -verify public.pem -signature sig.bin msg.txt
```

---

## ៥. សេចក្តីសន្និដ្ឋាន

- **Hash** = ស្នាមម្រាមដៃ, ផ្លូវតែមួយទិស, គ្មាន key
- **Encoding** = ផ្លាស់ប្តូរទម្រង់, គ្មានសម្ងាត់, អាចបញ្ច្រាសបាន
- **Symmetric** = key ចែករំលែកតែមួយ, លឿន
- **Asymmetric** = គូ key, យឺតជាង, ប្រើសម្រាប់ signature និងការផ្លាស់ប្តូរ key
- **secp256k1** = elliptic curve ប្រើដោយ Bitcoin និង Ethereum
- **ed25519** = elliptic curve ប្រើដោយ Solana (លឿន, signature តូច)
