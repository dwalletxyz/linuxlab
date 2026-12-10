# សន្លឹកជំនួយ — គ្រីបតូ Linux

---

## Hash

```bash
echo -n 'text' | md5sum        # MD5  (32 hex)
echo -n 'text' | sha1sum       # SHA-1  (40 hex)
echo -n 'text' | sha256sum     # SHA-256  (64 hex)
echo -n 'text' | sha512sum     # SHA-512  (128 hex)
sha256sum file.txt             # hash file
sha256sum -c file.sha256       # verify
```

## Encode / Decode

```bash
echo -n 'Hello' | base64        # encode
echo 'SGVsbG8=' | base64 -d    # decode
echo -n 'AB' | xxd -p          # hex encode
echo '4142' | xxd -r -p        # hex decode
echo 'text' | tr 'A-Za-z' 'N-ZA-Mn-za-m'  # ROT13
```

## Symmetric (AES-256)

```bash
openssl enc -aes-256-cbc -pbkdf2 -in p.txt -out c.bin  # encrypt
openssl enc -aes-256-cbc -pbkdf2 -d -in c.bin -out p.txt # decrypt
openssl rand -hex 32           # random 256-bit key
```

## Keys

```bash
# RSA
openssl genrsa -out rsa.pem 2048
openssl rsa -in rsa.pem -pubout -out rsa-pub.pem

# secp256k1 (Bitcoin / Ethereum)
openssl ecparam -name secp256k1 -genkey -noout -out ec.pem
openssl ec -in ec.pem -pubout -out ec-pub.pem

# Ed25519 (Solana)
openssl genpkey -algorithm ed25519 -out ed.pem
openssl pkey -in ed.pem -pubout -out ed-pub.pem
```

## Sign / Verify

```bash
# RSA / ECDSA
openssl dgst -sha256 -sign priv.pem -out sig.bin msg.txt
openssl dgst -sha256 -verify pub.pem -signature sig.bin msg.txt

# Ed25519 (Solana)
openssl pkeyutl -sign -inkey ed.pem -out sig.bin -rawin -in msg.txt
openssl pkeyutl -verify -pubin -inkey ed-pub.pem -sigfile sig.bin -rawin -in msg.txt
```

## Blockchain Commands

```bash
# Bitcoin — secp256k1
openssl ecparam -name secp256k1 -genkey -noout -out btc.pem

# Ethereum — keccak-256
python3 -c "
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(b'text')
print(k.hexdigest())
"

# Solana — Ed25519 + Base58
openssl genpkey -algorithm ed25519 -out sol.pem
python3 -c "import base58; print(base58.b58encode(bytes.fromhex('HEX')).decode())"
```

## ប្រវែង Hash

| ប្រវែង | Algorithm |
|---|---|
| 32 hex | MD5 |
| 40 hex | SHA-1 / RIPEMD-160 |
| 64 hex | SHA-256 / keccak-256 |
| 128 hex | SHA-512 |
| 42 chars (0x...) | Ethereum address |
| 26-34 (Base58) | Bitcoin P2PKH |
| 43-44 (Base58) | Solana address |
