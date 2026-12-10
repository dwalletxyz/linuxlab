# Ξ Ethereum Cryptographic Stack

## Elliptic Curve: secp256k1 (same as Bitcoin)

Ethereum uses the **same curve** as Bitcoin (secp256k1) but derives addresses differently.

```bash
# Generate an Ethereum-compatible EC key
openssl ecparam -name secp256k1 -genkey -noout -out eth-private.pem
openssl ec -in eth-private.pem -pubout -out eth-public.pem
openssl ec -in eth-private.pem -text -noout
```

---

## Ethereum Address Derivation Steps

```
Private Key (256-bit random)
        ↓  secp256k1 multiplication
Uncompressed Public Key (64 bytes, without 0x04 prefix)
        ↓  keccak-256 (NOT SHA3-256!)
keccak-256 hash (32 bytes)
        ↓  Take last 20 bytes
Raw Address (20 bytes)
        ↓  Add 0x prefix
Ethereum Address  (0x + 40 hex chars)
```

> Critical: Ethereum uses **keccak-256**, which is different from the NIST-standardized SHA3-256.
> They share the Keccak sponge construction but use different padding.

```bash
# keccak256 via python3
python3 -c "
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(b'hello')
print('keccak256:', k.hexdigest())
"

# Or using web3.py
python3 -c "from web3 import Web3; print(Web3.keccak(text='hello').hex())"
```

---

## Hashing in Ethereum

| Use Case | Algorithm |
|---|---|
| Address from pubkey | keccak-256 of uncompressed pubkey bytes |
| Transaction hash | keccak-256 of RLP-encoded transaction |
| Block hash | keccak-256 of RLP-encoded block header |
| Storage slot key | keccak-256 of (mapping key ++ slot index) |
| Event topic | keccak-256 of event signature string |
| EIP-712 typed data | keccak-256 of structured typed data |

---

## EIP-55: Checksum Address

Ethereum addresses are hex. EIP-55 adds a checksum via mixed-case letters:

```
1. Lowercase the address (strip 0x)
2. keccak-256 hash of the lowercase address string
3. For each character: if hash nibble >= 8 → uppercase; else → lowercase
```

```python
# python3 checksum example
from eth_utils import to_checksum_address
print(to_checksum_address('0xd3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c'))
```

---

## Digital Signatures: ECDSA + EIP-191

Ethereum signs messages with ECDSA on secp256k1, producing a 65-byte signature: `(r, s, v)`.

- `r`, `s` = 32 bytes each (ECDSA output)
- `v` = 1 byte recovery ID (27 or 28 for personal_sign)

### EIP-191 Personal Sign

Before signing, Ethereum prepends a prefix to prevent cross-protocol replay:
```
"\x19Ethereum Signed Message:\n" + len(message) + message
```

```bash
# Using cast (Foundry toolkit) if installed
cast wallet sign --private-key 0xYOURKEY "Hello Ethereum"

# Using ethers.js (Node.js)
node -e "
const { ethers } = require('ethers');
const wallet = new ethers.Wallet('0xYOUR_PRIVATE_KEY');
wallet.signMessage('Hello').then(sig => console.log(sig));
"
```

---

## EIP-712: Typed Structured Data Signing

A standard for signing structured data (not raw strings), used heavily in DeFi:

```json
{
  "types": {
    "EIP712Domain": [
      { "name": "name", "type": "string" },
      { "name": "chainId", "type": "uint256" }
    ],
    "Transfer": [
      { "name": "to", "type": "address" },
      { "name": "amount", "type": "uint256" }
    ]
  },
  "domain": { "name": "MyDApp", "chainId": 1 },
  "primaryType": "Transfer",
  "message": { "to": "0xABC...", "amount": "1000000000000000000" }
}
```

---

## Smart Contracts & the EVM

The Ethereum Virtual Machine is **Turing-complete** (unlike Bitcoin script).

- **Solidity** compiles to EVM bytecode
- Each instruction is an **opcode** (1 byte)
- Storage, memory, stack are separate contexts
- Gas mechanism prevents infinite loops

```bash
# View EVM opcodes of compiled contract
solc --opcodes MyContract.sol

# Disassemble bytecode
python3 -c "
bytecode = '608060405234801561001057600080fd5b50...'
# Use pyevmasm or similar
"
```

---

## Consensus: Proof of Stake (post-Merge)

Since September 2022 (The Merge), Ethereum uses **BLS12-381** signatures for validator attestations — a different curve from secp256k1, chosen for efficient signature aggregation.
