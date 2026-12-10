# Ethereum Transaction Structure

> **Mastering Ethereum Ch. 5 — Digital Signatures**
> Andreas M. Antonopoulos & Gavin Wood

---

## Legacy (Type 0) Transaction Fields

A legacy Ethereum transaction is an RLP-encoded list of exactly 9 fields (after EIP-155):

| Field | Type | Bytes | Description |
|-------|------|-------|-------------|
| `nonce` | uint64 | 0–8 (variable) | Sender's transaction count; prevents replay |
| `gasPrice` | uint256 | variable | Wei per gas unit the sender pays |
| `gasLimit` | uint64 | variable | Max gas units this tx may consume |
| `to` | address | 20 | Recipient (empty bytes for contract creation) |
| `value` | uint256 | variable | Wei amount to transfer |
| `data` | bytes | variable | Contract calldata or empty for ETH transfers |
| `v` | uint8 | 1 | Recovery ID + chain protection (see below) |
| `r` | uint256 | 32 | ECDSA signature component r |
| `s` | uint256 | 32 | ECDSA signature component s |

All integers are encoded as big-endian minimal bytes (leading zeros stripped). The integer 0 encodes as the empty byte string.

---

## The `v` Field and EIP-155 Replay Protection

Before EIP-155, `v` had only two values:

```
v = 27 + recovery_id    (recovery_id is 0 or 1)
```

This allowed the same signed transaction to be replayed on any Ethereum fork with no changes.

**EIP-155** (Spurious Dragon hard fork, October 2016) changed the formula:

```
v = chainId × 2 + 35 + recovery_id
```

For Ethereum mainnet (chainId = 1):
- recovery_id = 0 → v = 37
- recovery_id = 1 → v = 38

For Ethereum Goerli testnet (chainId = 5):
- recovery_id = 0 → v = 45
- recovery_id = 1 → v = 46

The signing process under EIP-155 appends `[chainId, 0, 0]` to the tx fields before hashing:

```
signing_hash = keccak256(rlp([nonce, gasPrice, gasLimit, to, value, data, chainId, 0, 0]))
```

After signing, the chainId placeholder is removed and `v` replaces it.

> **Why does this matter?** A transaction signed on mainnet (chainId=1) cannot be replayed on BSC (chainId=56) because `v` encodes the target chain.

---

## How `ecrecover` Reconstructs the Sender

ECDSA signatures contain enough information to recover the public key — this is called **public key recovery**. `ecrecover(hash, v, r, s)` returns the sender's address:

1. Use `v`'s recovery_id (0 or 1) to identify which of two possible points satisfies the ECDSA equation
2. Recover the public key from `(r, s, hash)` using the secp256k1 curve
3. keccak256(recovered_pubkey) → take last 20 bytes → sender address

This means Ethereum transactions do NOT contain the sender's public key. The sender field in block data is computed by nodes via `ecrecover`, not stored on-chain. This saves ~33 bytes per transaction.

---

## EIP-1559 (Type 2) Transaction

Introduced in the London hard fork (August 2021), EIP-1559 replaces `gasPrice` with two fields:

| Field | Type | Description |
|-------|------|-------------|
| `chainId` | uint256 | Explicit chain ID (not in `v` anymore) |
| `nonce` | uint64 | Same as legacy |
| `maxPriorityFeePerGas` | uint256 | Tip to miner (priority fee) |
| `maxFeePerGas` | uint256 | Maximum total fee per gas (base + priority) |
| `gasLimit` | uint64 | Same as legacy |
| `to` | address | Same as legacy |
| `value` | uint256 | Same as legacy |
| `data` | bytes | Same as legacy |
| `accessList` | list | List of `[address, [storageKeys]]` pre-warmed |
| `v` | uint8 | 0 or 1 (just the recovery_id, no chain encoding) |
| `r` | uint256 | ECDSA r |
| `s` | uint256 | ECDSA s |

The actual fee paid per gas is:

```
effective_fee = min(maxFeePerGas, baseFee + maxPriorityFeePerGas)
```

The `baseFee` is burned (removed from circulation). Only the priority fee reaches the miner.

---

## Typed Transaction Envelope (EIP-2718)

EIP-2718 introduced a **typed transaction envelope** to allow new transaction types without breaking backward compatibility:

```
typed_tx = transaction_type_byte || rlp(tx_fields)
```

| Type | Byte | Name |
|------|------|------|
| Legacy | (no prefix) | Original format |
| Type 1 | `0x01` | EIP-2930 (access list) |
| Type 2 | `0x02` | EIP-1559 (dynamic fee) |

For a type-2 transaction the wire format is:

```
0x02 || rlp([chainId, nonce, maxPriorityFeePerGas, maxFeePerGas, gasLimit,
             to, value, data, accessList, v, r, s])
```

A legacy transaction starts with an RLP list byte (0xc0–0xff), so the type byte distinguishes them.

---

## Worked Signing Example

**Transaction values:**
- chainId: 1 (mainnet)
- nonce: 5
- gasPrice: 20,000,000,000 (20 Gwei)
- gasLimit: 21,000
- to: 0xd3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c
- value: 1,000,000,000,000,000,000 (1 ETH = 10^18 wei)
- data: (empty)

**Step 1 — build signing input (EIP-155):**
```
fields = [nonce=5, gasPrice, gasLimit, to, value, data, chainId=1, 0, 0]
signing_hash = keccak256(rlp(fields))
```

**Step 2 — ECDSA sign:**
```
(r, s, recovery_id) = secp256k1_sign(signing_hash, private_key)
v = 1 × 2 + 35 + recovery_id  = 37 or 38
```

**Step 3 — final transaction:**
```
final_fields = [nonce=5, gasPrice, gasLimit, to, value, data, v, r, s]
raw_tx = rlp(final_fields)
tx_hash = keccak256(raw_tx)   ← this is what appears on block explorers
```

---

## References

- Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5, 6
- EIP-155: https://eips.ethereum.org/EIPS/eip-155
- EIP-1559: https://eips.ethereum.org/EIPS/eip-1559
- EIP-2718: https://eips.ethereum.org/EIPS/eip-2718
