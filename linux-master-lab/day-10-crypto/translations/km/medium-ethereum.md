# Ethereum — មគ្គុទ្ទេសក៍សិក្សា Lab Medium

> **ប្រភព:** Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5 (Keys, Addresses, Digital Signatures), Ch. 8 (Smart Contracts), Appendix B (RLP Encoding)

មគ្គុទ្ទេសក៍នេះធ្វើដំណើរតាមការបង្កើត keystore, RLP និង transaction encoding,
EIP-712 typed signing និង ABI calldata ព្រមទាំង hex ពិតប្រាកដពីការរត់ lab។

---

## ឯកសារ និងផែនទីជំពូក

| ឯកសារ | ការពិពណ៌នា | ជំពូកសៀវភៅ |
|------|-------------|-------------|
| `keystore.sh` | secp256k1 key → keccak256 → EIP-55 address → scrypt KDF → keystore JSON | Ch. 5 — Keys, Addresses |
| `rlp-encode.sh` | ច្បាប់ RLP encoding ជាភាសា Python, encode legacy tx ពេញលេញ, signing hash | Appendix B — RLP Encoding |
| `tx-structure.md` | Legacy ទល់នឹង EIP-1559 tx fields, រូបមន្ត v, ecrecover, typed envelope | Ch. 5 — Digital Signatures |
| `eip712-sign.sh` | EIP-712 typeHash, domainSeparator, hashStruct, prefix `0x1901`, signing | Ch. 5 — EIP-712 Typed Data |
| `abi-encode.sh` | Function selector, static ABI encoding, dynamic (string) head/tail | Ch. 8 — Smart Contracts |

```bash
bash ethereum/keystore.sh      # keypair + keystore JSON structure
bash ethereum/rlp-encode.sh    # legacy transaction RLP encoding
bash ethereum/eip712-sign.sh   # build and sign a typed-data hash
bash ethereum/abi-encode.sh     # ERC-20 transfer() calldata
```

---

## keccak256 — Hash ត្រូវគ្នា

Ethereum ប្រើ **keccak256** ដែលជា Keccak submission ដើមពីមុន NIST
បញ្ចប់ SHA-3 ជាមួយ domain-separation padding ខុសគ្នា។ `hashlib.sha3_256`
របស់ Python គឺ SHA3-256 ហើយបង្កើត **output ខុសគ្នា** សម្រាប់ input
ដូចគ្នា។ Lab ប្រើ `pycryptodome`:

```python
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(data)
k.digest()
```

Address ឬ selector ណាមួយដែលគណនាដោយ `sha3_256` នឹងខុសទាំងស្រុង។

---

## Address Derivation និង EIP-55

1. Generate private key secp256k1 មួយ (32 bytes)។
2. Derive public key **uncompressed** (65 bytes), លះបញ្ចប់ prefix `04` →
   64 bytes ឆៅ (x, y)។
3. `keccak256(pubkey)` → យក **20 bytes ចុងក្រោយ** = raw address។
4. អនុវត្ត EIP-55 mixed-case checksum។

ពីការរត់ `keystore.sh`:

```
Private key: d84a19f388711e7339dba56dbc80c7da9591ac0ffef0e65ee5f46d0e8703865b
Pubkey x:    513a56ebeecba85fa28d3fe61b2f6609bcf7cad2178b15ccbffc9cc9edd39e25
Pubkey y:    87d6ce1ef81108d9dd4e80c19667d4325d9ec19cfe7ca1f23ca73a4366b33cff
keccak256(pubkey): de99349acd6c0664d0ecd3b78a59ba3c311de0d4cddbc6f8f034541dc0801f16
Raw address:       8a59ba3c311de0d4cddbc6f8f034541dc0801f16
EIP-55:            0x8A59ba3c311DE0d4CddbC6F8F034541DC0801f16
```

**ច្បាប់ EIP-55:** ដាក់ address ជាអក្សរតូច គណនា
`keccak256(lowercase_hex_string)` ហើយដាក់អក្សរធំ (uppercase) ឱ្យ every
hex letter ដែល hash nibble របស់វា ≥ 8។ វាបង្កប់ checksum នៅក្នុង
letter case — ការវាយខុសមួយក្នុង checksummed address នឹងបរាជ័យនឹង
ការពិនិត្យ hash។

---

## Keystore (Web3 Secret Storage v3)

ឯកសារ keystore encrypt private key ដោយ AES-128-CTR ដែល encryption key
ត្រូវទាញពី password ដោយ **scrypt**:

```
derived_key = scrypt(password, salt, n, r, p, dklen=32)
cipher_key  = derived_key[0:16]
MAC         = keccak256(derived_key[16:32] || ciphertext)
```

ពី lab (n=1024 ដើម្បីលឿន; production ប្រើ n=262144):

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

Demo បញ្ចប់ដោយ **tamper test**: ផ្លាស់ប្តូ ciphertext byte មួយធ្វើឱ្យ
ការពិនិត្យ MAC បរាជ័យ ហើយដោយគ្មាន MAC private key ខុសនឹងត្រូវ
decrypt ដោយស្ងាត់។ MAC ជា ស្រទាប់ integrity; scrypt ជា ស្រទាប់
តម្លៃ brute-force។

---

## RLP Encoding

RLP (Recursive Length Prefix) គឺជា serialization សកលនៃ Ethereum —
transactions, blocks, state trie nodes, receipts និង devp2p messages
ប្រើវាទាំងអស់។ វាមានពីរ types គត់គឺ byte strings និង lists ហើយ
type tag បង្កប់នៅ byte ដំបូង:

| ច្បាប់ | Input | Output |
|------|-------|--------|
| 1 | single byte 0x00–0x7f | ខ្លួនវាដូចគ្នា (`0x01` → `01`) |
| 2 | string 0–55 bytes | `0x80+len` + data (`'dog'` → `83646f67`) |
| 3 | string > 55 bytes | `0xb7+len_of_len` + len + data |
| 4 | list payload ≤ 55 bytes | `0xc0+total_len` + items |
| 5 | list payload > 55 bytes | `0xf7+len_of_len` + len + items |

Integers ជា big-endian minimal bytes ដែលលោត zero នៅដើម ហើយ
**integer 0 encode ជា empty string `0x80` មិនមែន `0x00` ទេ។**

### Full Legacy Transaction Encoding (EIP-155, chainId = 1)

Fields: nonce=0, gasPrice=20 Gwei, gasLimit=21000,
to=`d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`, value=1 ETH, data empty។
EIP-155 បន្ថែម `[chainId, 0, 0]` មុនពេល hash:

```
RLP encoded tx (45 bytes):
ec808504a817c80082520894d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c880de0b6b3a764000080018080

First byte 0xec = 0xc0 + 0x2c → short list, payload 44 bytes
Signing hash = keccak256(RLP tx):
45b62aaa50b56f800f4701f9fc62b1daea3c70b61e69abc906f8fb6e05e9888c
```

---

## Field `v` និង EIP-155 Replay Protection

ECDSA recovery ផ្តល់ `recovery_id` 0 ឬ 1។ មុន EIP-155:

```
v = 27 + recovery_id          → 27 or 28
```

Transaction ដែល sign រួចអាច replay លើ fork ណាមួយ។ EIP-155
(Spurious Dragon, ខែតុលា 2016) ចាក់ chain ID ចូល `v`:

```
v = chainId × 2 + 35 + recovery_id
```

| Chain | chainId | recovery_id 0 | recovery_id 1 |
|-------|---------|--------------|---------------|
| Mainnet | 1 | v = 37 | v = 38 |
| Goerli | 5 | v = 45 | v = 46 |

Transaction mainnet (v=37/38) មិនត្រឹមត្រូវលើ BSC (chainId 56) ព្រោះ
recovery ផ្តល់ sender ខុស ឬ បរាជ័យភ្លាមៗ។

### ecrecover — Sender មកពីណា

Transactions **មិន** មាន public key របស់ sender ទេ។ Nodes គណនាវា:

1. ស្រង់ `recovery_id` ពី `v`។
2. Recover public key ពី `(r, s, hash)` លើ secp256k1។
3. `keccak256(pubkey)` → 20 bytes ចុងក្រោយ = sender address។

វាសន្សំ ~33 bytes ក្នុង transaction មួយ ទាក់ទងនឹងការបង្កប់ key។

---

## EIP-1559 (Type 2) និង EIP-2718

EIP-1559 (London hard fork, សីហា 2021) ជំនួស `gasPrice` ដោយ:

| Field | ការពិពណ៌នា |
|-------|-------------|
| `chainId` | ច្បាស់លាស់ លែង encode ក្នុង `v` ទៀត |
| `maxPriorityFeePerGas` | tip ទៅ miner |
| `maxFeePerGas` | ព្រំដែន fee សរុប ក្នុង gas មួយ |
| `accessList` | ធាតុ `[address, [storageKeys]]` ដែល pre-warmed |

```
effective_fee = min(maxFeePerGas, baseFee + maxPriorityFeePerGas)
```

`baseFee` ត្រូវដុត (burned); មានតែ priority fee ទទួលដល់ miner។ ក្នុង
transactions type-2 `v` គឺគ្រាន់តែ 0 ឬ 1 (recovery_id, គ្មាន chain encoding)។

**EIP-2718** វេញអ្វីទាំងអស់ក្នុង typed envelope:

```
typed_tx = type_byte || rlp(fields)

Legacy  — no prefix (starts 0xc0–0xff, an RLP list byte)
Type 1  — 0x01 (EIP-2930, access list)
Type 2  — 0x02 (EIP-1559)
```

### គុណគំរូ Signing (Worked Example)

chainId 1, nonce 5, gasPrice 20 Gwei, gasLimit 21000,
to `0xd3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`, value 1 ETH:

```
Step 1  signing_hash = keccak256(rlp([nonce, gasPrice, gasLimit,
                                       to, value, data, chainId, 0, 0]))
Step 2  (r, s, rec_id) = secp256k1_sign(signing_hash, privkey)
        v = 1 × 2 + 35 + rec_id  →  37 or 38
Step 3  raw_tx = rlp([nonce, gasPrice, gasLimit, to, value, data, v, r, s])
        tx_hash = keccak256(raw_tx)      ← the block-explorer hash
```

---

## EIP-712 Typed Data Signing

EIP-712 អនុញ្ញាតឱ្យ wallets បង្ហាញទិន្នន័យ structured ("Transfer to:
0xd3cd... Amount: 1 ETH") ជំនួសឱ្យ hash ស្រអាប់។ ការបំបែកស្រទាប់បី:

- **typeHash** — ប្តេជ្ញាលើ struct schema (ការពារ type confusion)។
- **domainSeparator** — ប្តេជ្ញាលើឈ្មោះ dApp + chainId (ការពារ
  cross-app signature replay)។
- **prefix `0x1901`** — byte EIP-191 `0x19` បូក `0x01` ដែលការពារ bytes
  ដែល sign កុំឱ្យក្លាយជា RLP transaction ត្រឹមត្រូវ។

ពីការរត់ `eip712-sign.sh` (domain `LabDApp`, chainId 1):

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

Wallet sign final hash 32 bytes **ដោយផ្ទាល់** — ជាមួយ openssl នោះគឺ
`pkeyutl -sign -rawin` មិនមែន `dgst -sha256 -sign` ទេ ដែលនឹង pre-hash
ហើយបង្កើត signature មិនត្រឹមត្រូវ។ Lab ផ្ទៀងផ្ទាត់ signature ទល់នឹង
raw hash នៅចុងបញ្ចប់។

---

## ABI Encoding

ABI គឺជា binary calling convention សម្រាប់ contracts។ Calldata គឺ
`[4-byte selector][encoded arguments]` ដែល selector ជា 4 bytes ដំបូងនៃ
`keccak256(canonical_signature)`។

### Static: transfer(address,uint256)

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

### Dynamic: setMessage(string)

Dynamic types (string, bytes, arrays) ប្រើ head/tail encoding — offset
32-byte ក្នុង head ចង្អោលទៅ `length + data` ក្នុង tail:

```
selector:  368b8772
offset:    0000...0020   (32 — data starts right after the head)
length:    0000...000e   (14 bytes)
data:      48656c6c6f20457468657265756d  'Hello Ethereum' + zero padding
```

Static types កាន់តែ 32 bytes គត់; `address` zero-padded នៅ **ឆ្វេង**
(វាជា unsigned integer មិនមែន byte string)។

---

## ចំណុចសំខាន់

- keccak256 ≠ SHA3-256 — padding ខុសគ្នា; ប្រើ keccak របស់ pycryptodome។
- Address = 20 bytes ចុងក្រោយនៃ keccak256(uncompressed pubkey ដោយគ្មាន prefix 04)។
- EIP-55 checksum នៅក្នុង letter case ផ្ទៀងផ្ទាត់តាម keccak256 នៃ
  ទម្រង់អក្សរតូច។
- RLP មានតែ strings និង lists; integer 0 គឺ empty string (0x80)។
- EIP-155: sign ជាមួយ `[chainId, 0, 0]` បន្ថែម, បោះផ្សាយជាមួយ `v`
  ជំនួសវា; `v = chainId × 2 + 35 + recovery_id`។
- ecrecover ស្តារ sender ឡើងវិញ — គ្មាន public key ត្រូវ store លើ chain។
- EIP-712 final hash = `keccak256(0x1901 || domainSeparator || hashStruct)`
  sign ជា raw។
- ABI: selector + slots 32-byte; dynamic types ប្រើ offset+length+data។

---

## ឯកសារយោង

- Mastering Ethereum, Antonopoulos & Wood — Ch. 5, 6, 8, Appendix B
- EIP-55, EIP-155, EIP-712, EIP-1559, EIP-2718 — https://eips.ethereum.org
- Web3 Secret Storage Definition (keystore v3) — https://github.com/ethereum/wiki
