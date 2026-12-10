# Ethereum — Medium Lab Study Guide

> **Source:** Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5 (Keys, Addresses, Digital Signatures), Ch. 8 (Smart Contracts), Appendix B (RLP Encoding)

This guide walks through keystore generation, RLP and transaction encoding,
EIP-712 typed signing, and ABI calldata, with the real hex from a lab run.

---

## Files and Chapter Map

| File | Description | Book Chapter |
|------|-------------|-------------|
| `keystore.sh` | secp256k1 key → keccak256 → EIP-55 address → scrypt KDF → keystore JSON | Ch. 5 — Keys, Addresses |
| `rlp-encode.sh` | RLP encoding rules in Python, encodes a full legacy tx, signing hash | Appendix B — RLP Encoding |
| `tx-structure.md` | Legacy vs EIP-1559 tx fields, v formula, ecrecover, typed envelope | Ch. 5 — Digital Signatures |
| `eip712-sign.sh` | EIP-712 typeHash, domainSeparator, hashStruct, 0x1901 prefix, signing | Ch. 5 — EIP-712 Typed Data |
| `abi-encode.sh` | Function selector, static ABI encoding, dynamic (string) head/tail | Ch. 8 — Smart Contracts |

```bash
bash ethereum/keystore.sh      # keypair + keystore JSON structure
bash ethereum/rlp-encode.sh    # legacy transaction RLP encoding
bash ethereum/eip712-sign.sh   # build and sign a typed-data hash
bash ethereum/abi-encode.sh     # ERC-20 transfer() calldata
```

---

## keccak256 — the Right Hash

Ethereum uses **keccak256**, the original Keccak submission from before
NIST finalized SHA-3 with a different domain-separation padding. Python's
`hashlib.sha3_256` is SHA3-256 and produces **different output** for the
same input. The lab uses `pycryptodome`:

```python
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(data)
k.digest()
```

Any address or selector computed with `sha3_256` will simply be wrong.

---

## Address Derivation and EIP-55

1. Generate a secp256k1 private key (32 bytes).
2. Derive the **uncompressed** public key (65 bytes), drop the `04` prefix →
   64 bytes of raw (x, y).
3. `keccak256(pubkey)` → take the **last 20 bytes** = raw address.
4. Apply the EIP-55 mixed-case checksum.

From a `keystore.sh` run:

```
Private key: d84a19f388711e7339dba56dbc80c7da9591ac0ffef0e65ee5f46d0e8703865b
Pubkey x:    513a56ebeecba85fa28d3fe61b2f6609bcf7cad2178b15ccbffc9cc9edd39e25
Pubkey y:    87d6ce1ef81108d9dd4e80c19667d4325d9ec19cfe7ca1f23ca73a4366b33cff
keccak256(pubkey): de99349acd6c0664d0ecd3b78a59ba3c311de0d4cddbc6f8f034541dc0801f16
Raw address:       8a59ba3c311de0d4cddbc6f8f034541dc0801f16
EIP-55:            0x8A59ba3c311DE0d4CddbC6F8F034541DC0801f16
```

**EIP-55 rule:** lowercase the address, compute
`keccak256(lowercase_hex_string)`, and uppercase each hex letter whose
corresponding hash nibble is ≥ 8. This embeds a checksum in the letter
case — a typo in a checksummed address fails the hash check.

---

## Keystore (Web3 Secret Storage v3)

The keystore file encrypts the private key with AES-128-CTR, where the
encryption key is stretched from a password with **scrypt**:

```
derived_key = scrypt(password, salt, n, r, p, dklen=32)
cipher_key  = derived_key[0:16]
MAC         = keccak256(derived_key[16:32] || ciphertext)
```

From the lab (n=1024 for speed; production uses n=262144):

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

The demo ends with a **tamper test**: flipping one ciphertext byte makes
the MAC check fail, and without the MAC a wrong private key would be
silently decrypted. The MAC is the integrity layer; scrypt is the brute-force
cost layer.

---

## RLP Encoding

RLP (Recursive Length Prefix) is Ethereum's universal serialization —
transactions, blocks, state trie nodes, receipts, and devp2p messages all
use it. It has exactly two types, byte strings and lists, and the type tag
is embedded in the first byte:

| Rule | Input | Output |
|------|-------|--------|
| 1 | single byte 0x00–0x7f | itself (`0x01` → `01`) |
| 2 | string 0–55 bytes | `0x80+len` + data (`'dog'` → `83646f67`) |
| 3 | string > 55 bytes | `0xb7+len_of_len` + len + data |
| 4 | list payload ≤ 55 bytes | `0xc0+total_len` + items |
| 5 | list payload > 55 bytes | `0xf7+len_of_len` + len + items |

Integers are big-endian minimal bytes with leading zeros stripped, and
**integer 0 encodes as the empty string `0x80`, not `0x00`.**

### Full Legacy Transaction Encoding (EIP-155, chainId = 1)

Fields: nonce=0, gasPrice=20 Gwei, gasLimit=21000,
to=`d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`, value=1 ETH, data empty.
EIP-155 appends `[chainId, 0, 0]` before hashing:

```
RLP encoded tx (45 bytes):
ec808504a817c80082520894d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c880de0b6b3a764000080018080

First byte 0xec = 0xc0 + 0x2c → short list, payload 44 bytes
Signing hash = keccak256(RLP tx):
45b62aaa50b56f800f4701f9fc62b1daea3c70b61e69abc906f8fb6e05e9888c
```

---

## The `v` Field and EIP-155 Replay Protection

ECDSA recovery yields a `recovery_id` of 0 or 1. Before EIP-155:

```
v = 27 + recovery_id          → 27 or 28
```

The same signed transaction could then be replayed on any fork. EIP-155
(Spurious Dragon, October 2016) folds the chain ID into `v`:

```
v = chainId × 2 + 35 + recovery_id
```

| Chain | chainId | recovery_id 0 | recovery_id 1 |
|-------|---------|--------------|---------------|
| Mainnet | 1 | v = 37 | v = 38 |
| Goerli | 5 | v = 45 | v = 46 |

A mainnet transaction (v=37/38) is invalid on BSC (chainId 56) because
recovery yields a different sender or fails outright.

### ecrecover — Where the Sender Comes From

Transactions do **not** contain the sender's public key. Nodes compute it:

1. Extract `recovery_id` from `v`.
2. Recover the public key from `(r, s, hash)` on secp256k1.
3. `keccak256(pubkey)` → last 20 bytes = sender address.

This saves ~33 bytes per transaction versus embedding the key.

---

## EIP-1559 (Type 2) and EIP-2718

EIP-1559 (London hard fork, August 2021) replaces `gasPrice` with:

| Field | Description |
|-------|-------------|
| `chainId` | explicit, no longer encoded in `v` |
| `maxPriorityFeePerGas` | tip to the miner |
| `maxFeePerGas` | ceiling on total fee per gas |
| `accessList` | pre-warmed `[address, [storageKeys]]` entries |

```
effective_fee = min(maxFeePerGas, baseFee + maxPriorityFeePerGas)
```

The `baseFee` is burned; only the priority fee reaches the miner. In
type-2 transactions `v` is just 0 or 1 (recovery_id, no chain encoding).

**EIP-2718** wraps everything in a typed envelope:

```
typed_tx = type_byte || rlp(fields)

Legacy  — no prefix (starts 0xc0–0xff, an RLP list byte)
Type 1  — 0x01 (EIP-2930, access list)
Type 2  — 0x02 (EIP-1559)
```

### Worked Signing Example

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

EIP-712 lets wallets display structured data ("Transfer to: 0xd3cd...
Amount: 1 ETH") instead of an opaque hash. Three layers of separation:

- **typeHash** — commits to the struct schema (prevents type confusion).
- **domainSeparator** — commits to the dApp name + chainId (prevents
  cross-app signature replay).
- **`0x1901` prefix** — the EIP-191 byte `0x19` plus `0x01`, preventing the
  signed bytes from being a valid RLP transaction.

From an `eip712-sign.sh` run (domain `LabDApp`, chainId 1):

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

The wallet signs the 32-byte final hash **directly** — with openssl that is
`pkeyutl -sign -rawin`, not `dgst -sha256 -sign`, which would pre-hash and
produce an invalid signature. The lab verifies the signature against the raw
hash at the end.

---

## ABI Encoding

The ABI is the binary calling convention for contracts. Calldata is
`[4-byte selector][encoded arguments]`, where the selector is the first 4
bytes of `keccak256(canonical_signature)`.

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

Dynamic types (string, bytes, arrays) use head/tail encoding — a 32-byte
offset in the head points at `length + data` in the tail:

```
selector:  368b8772
offset:    0000...0020   (32 — data starts right after the head)
length:    0000...000e   (14 bytes)
data:      48656c6c6f20457468657265756d  'Hello Ethereum' + zero padding
```

Static types always occupy exactly 32 bytes; `address` is zero-padded on the
**left** (it is an unsigned integer, not a byte string).

---

## Key Takeaways

- keccak256 ≠ SHA3-256 — the padding differs; use pycryptodome's keccak.
- Address = last 20 bytes of keccak256(uncompressed pubkey without 04 prefix).
- EIP-55 checksum lives in the letter case, verified via keccak256 of the
  lowercase form.
- RLP has only strings and lists; integer 0 is the empty string (0x80).
- EIP-155: sign with `[chainId, 0, 0]` appended, publish with `v` replacing
  them; `v = chainId × 2 + 35 + recovery_id`.
- ecrecover reconstructs the sender — no public key is stored on-chain.
- EIP-712 final hash = `keccak256(0x1901 || domainSeparator || hashStruct)`,
  signed raw.
- ABI: selector + 32-byte slots; dynamic types use offset+length+data.

---

## References

- Mastering Ethereum, Antonopoulos & Wood — Ch. 5, 6, 8, Appendix B
- EIP-55, EIP-155, EIP-712, EIP-1559, EIP-2718 — https://eips.ethereum.org
- Web3 Secret Storage Definition (keystore v3) — https://github.com/ethereum/wiki
