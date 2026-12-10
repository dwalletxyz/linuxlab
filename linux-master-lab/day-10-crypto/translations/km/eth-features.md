# Ethereum — បញ្ជីលក្ខណៈគ្រីបតូ

---

## Key

secp256k1 — curve ដូច Bitcoin

**ទាញ Address:**
```
privkey → secp256k1 × G → pubkey (64B, no 0x04)
        → keccak-256 (32B)
        → last 20 bytes
        → 0x + 40 hex chars
```

> keccak-256 ≠ SHA3-256 (padding ខុស!)

---

## EIP-55 Checksum

```
lowercase_addr → keccak-256 → nibble ≥ 8 → UPPERCASE
```

---

## keccak-256 ប្រើសម្រាប់

| ករណី | Input |
|---|---|
| Address | 64B pubkey bytes |
| TX hash | RLP-encoded tx |
| Block hash | RLP-encoded header |
| Storage slot | abi.encode(key, slot) |
| Event topic | event signature string |
| Function selector | fn signature → first 4B |

---

## Transaction Sign

```
z = keccak-256(rlp_encoded_tx)
sign(z, privkey) → (r, s, v)   65 bytes
  r = 32B, s = 32B, v = 1B (recovery + chainId)
```

**EIP-155 replay protection:**
```
v = chainId × 2 + 35 (or 36)
```

---

## Message Sign

**EIP-191:**
```
prefix = "\x19Ethereum Signed Message:\n" + len
hash   = keccak-256(prefix + message)
```

**EIP-712:**
```
hash = keccak-256("\x19\x01" + domain_sep + struct_hash)
```

---

## Transaction Types

| Type | EIP | លក្ខណៈ |
|---|---|---|
| 0 Legacy | — | gasPrice |
| 1 | EIP-2930 | access list |
| 2 | EIP-1559 | maxFeePerGas |
| 3 | EIP-4844 | blob data for L2 |

---

## Ethereum 2.0 (PoS)

**BLS12-381** curve (ខុស secp256k1):

| លក្ខណៈ | ទំហំ |
|---|---|
| Public key | 48 bytes |
| Signature | 96 bytes |
| Aggregation | hundreds → 1 sig |

---

## EIP Reference

| EIP | លក្ខណៈ |
|---|---|
| EIP-55 | Checksum address |
| EIP-155 | Replay protection (chainId) |
| EIP-191 | Personal sign |
| EIP-712 | Typed structured data |
| EIP-1271 | Contract signature |
| EIP-4337 | Account abstraction |
| EIP-4844 | KZG polynomial commitments |
