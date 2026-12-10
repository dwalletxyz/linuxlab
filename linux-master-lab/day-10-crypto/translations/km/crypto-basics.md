# មូលដ្ឋានគ្រឹះនៃគ្រីបតូ — ឧបករណ៍ Linux

---

## ១. ការ Hash

អនុគមន៍ hash យកទិន្នន័យ ហើយបញ្ចេញ digest ដែលមានប្រវែងថេរ។

**លក្ខណៈ:**
- deterministic — input ដូចគ្នា → output ដូចគ្នា
- one-way — មិនអាចបញ្ច្រាស
- avalanche effect — ១ bit ផ្លាស់ → output ខុសគ្នាទាំងស្រុង

**ប្រវែង Hash:**

| Algorithm | ប្រវែង |
|---|---|
| MD5 | 128-bit / 32 hex |
| SHA-1 | 160-bit / 40 hex |
| SHA-256 | 256-bit / 64 hex |
| SHA-512 | 512-bit / 128 hex |
| RIPEMD-160 | 160-bit / 40 hex |
| keccak-256 | 256-bit / 64 hex |

**ពាក្យបញ្ជា:**

```bash
echo -n 'text' | md5sum
echo -n 'text' | sha1sum
echo -n 'text' | sha256sum
echo -n 'text' | sha512sum
openssl dgst -ripemd160 file.txt
```

**ពិនិត្យ file:**

```bash
sha256sum /path/to/file > file.sha256
sha256sum -c file.sha256
```

---

## ២. Encoding — មិនមែន Encryption

Encoding ផ្លាស់ប្តូរ **ទម្រង់** ប៉ុណ្ណោះ — មិនបំបែកព័ត៌មានសម្ងាត់ទេ។
មានអាច decode បញ្ច្រាស។

| Encoding | គោលបំណង |
|---|---|
| Base64 | ដឹកជញ្ជូន binary ជា text |
| Hex (xxd) | ពិនិត្យ bytes |
| URL encode | HTTP query |
| ROT13 | Caesar cipher +13 |

```bash
echo -n 'Hello' | base64
echo 'SGVsbG8=' | base64 -d
echo -n 'AB' | xxd -p
echo 'text' | tr 'A-Za-z' 'N-ZA-Mn-za-m'
```

---

## ៣. Symmetric Encryption

key ដូចគ្នា encrypt និង decrypt — លឿន — សម្រាប់ data ច្រើន។

```bash
# Encrypt
openssl enc -aes-256-cbc -pbkdf2 -in plain.txt -out cipher.bin

# Decrypt
openssl enc -aes-256-cbc -pbkdf2 -d -in cipher.bin -out plain.txt

# Random key 256-bit
openssl rand -hex 32
```

---

## ៤. Asymmetric / Public-Key

**private key** (សំងាត់) + **public key** (ចែករំលែក)

- Encrypt ជាមួយ public key → private key ទើបអាច decrypt
- Sign ជាមួយ private key → public key ផ្ទៀងផ្ទាត់

```bash
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem

openssl dgst -sha256 -sign private.pem -out sig.bin msg.txt
openssl dgst -sha256 -verify public.pem -signature sig.bin msg.txt
```

---

## ៥. សន្និដ្ឋាន

| ប្រភេទ | លក្ខណៈ |
|---|---|
| Hash | ស្នាមម្រាមដៃ, one-way, គ្មាន key |
| Encoding | ផ្លាស់ទម្រង់, គ្មានសម្ងាត់, reversible |
| Symmetric | key តែមួយ, លឿន |
| Asymmetric | គូ key, យឺត, sign + exchange |
| secp256k1 | curve Bitcoin + Ethereum |
| ed25519 | curve Solana (លឿន, signature តូច) |
