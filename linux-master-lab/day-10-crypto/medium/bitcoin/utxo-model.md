# Bitcoin UTXO Model — Deep Dive

> **Mastering Bitcoin Ch. 6 — Transactions**
> Andreas M. Antonopoulos

---

## What is a UTXO?

A **UTXO (Unspent Transaction Output)** is an indivisible chunk of bitcoin locked to a specific script. It is the fundamental unit of value in Bitcoin — there are no "accounts" or "balances." Your wallet balance is simply the sum of all UTXOs whose locking scripts you can satisfy.

Each UTXO has two fields:

| Field | Description |
|---|---|
| `value` | Amount in satoshis (1 BTC = 100,000,000 satoshis) |
| `scriptPubKey` | Locking script (e.g., `OP_DUP OP_HASH160 <hash160> OP_EQUALVERIFY OP_CHECKSIG`) |

---

## The Coinbase UTXO

Every block's first transaction is the **coinbase transaction** — it has no inputs. It creates new bitcoin out of thin air (the block subsidy) plus collects all transaction fees from the block.

```
Coinbase Transaction:
  Input:  "coinbase data" (arbitrary bytes, no UTXO reference)
  Output: 3.125 BTC → miner's address   (halving #4, post-April 2024 subsidy)
```

Coinbase UTXOs cannot be spent until 100 blocks have been mined after them (the **coinbase maturity rule** — prevents reorg-related losses).

---

## How Transactions Consume UTXOs

A transaction contains:
- **Inputs**: references to existing UTXOs to destroy
- **Outputs**: new UTXOs to create

Each input references a UTXO by:
1. `txid` — the 32-byte transaction ID that created the UTXO
2. `vout` — the output index within that transaction (0, 1, 2, ...)
3. `scriptSig` / `witness` — the unlocking data proving ownership

---

## Worked Example: 3-Input, 2-Output Transaction

Alice wants to send **0.75 BTC** to Bob and get change back.

### UTXOs Alice Owns (Inputs)

| UTXO | txid (truncated) | vout | Value (satoshis) |
|------|-----------------|------|------------------|
| A | `aa1234...` | 0 | 30,000,000 (0.30 BTC) |
| B | `bb5678...` | 1 | 25,000,000 (0.25 BTC) |
| C | `cc9abc...` | 0 | 22,000,000 (0.22 BTC) |
| **Total in** | | | **77,000,000 (0.77 BTC)** |

### Outputs Alice Creates

| Output | Recipient | Value (satoshis) |
|--------|-----------|------------------|
| 0 | Bob (payment) | 75,000,000 (0.75 BTC) |
| 1 | Alice (change) | 1,800,000 (0.018 BTC) |
| **Total out** | | **76,800,000 (0.768 BTC)** |

### Fee Calculation

```
fee = sum(inputs) − sum(outputs)
fee = 77,000,000 − 76,800,000
fee = 200,000 satoshis  (0.002 BTC ≈ $0.11 at $55,000/BTC)
```

The 200,000 satoshi fee is **implicit** — it is never explicitly written in the transaction. Miners collect it because outputs < inputs.

> **Note:** Bitcoin transactions must have inputs ≥ outputs. The difference is the miner fee. No explicit "fee" field exists in the raw transaction format.

---

## The Change Output Pattern

Alice owns 0.77 BTC but only needs to send 0.75 BTC. Bitcoin has no concept of partial spending — she must spend the entire UTXO and send herself change.

This is why wallets automatically create a **change address** (usually a fresh address from their HD wallet). The wallet chooses which UTXOs to combine (coin selection algorithm) to minimize:
1. Transaction fees (fewer inputs = smaller tx = lower fee)
2. Privacy leakage (combining UTXOs links them to one owner)

---

## UTXO Set

The **UTXO set** is the complete collection of all unspent outputs in the entire Bitcoin blockchain. As of 2024:

| Metric | Value |
|--------|-------|
| UTXO set size | ~90–100 million UTXOs |
| Memory footprint | ~6–7 GB (all in RAM for fast validation) |
| Growth cause | Dust outputs, lost wallets, taproot scripts |

Every full node maintains the entire UTXO set in memory/on-disk. This is why "UTXO bloat" is a scalability concern — each unspent output must be tracked forever until spent.

---

## Comparison: UTXO Model vs. Account Model

| Aspect | Bitcoin (UTXO) | Ethereum (Account) |
|--------|---------------|-------------------|
| Fundamental unit | Unspent output | Account balance |
| Parallelism | Easy — UTXOs are independent | Hard — shared state |
| Privacy | Better — multiple addresses natural | Worse — one address reused |
| Complexity | Higher — wallet must track UTXOs | Lower — just read the balance |
| Light client proof | Merkle proof of UTXO inclusion | Account state trie proof |
| Double-spend prevention | UTXO can only be spent once | Nonce prevents replay |
| Smart contracts | Limited (Script) | Natural (EVM state) |

---

## SegWit and Transaction Weight

Before SegWit (BIP141, 2017), transaction size was measured in **bytes** and fees were `sat/byte`.

SegWit introduced **transaction weight**:

```
weight = base_size × 4 + witness_size × 1
```

Witness data (signatures, scripts) counts at ¼ weight of regular data. This:
- Reduces effective fees for SegWit transactions by ~40%
- Increases the block's effective capacity from 1 MB to ~1.7–2 MB equivalent

A simple P2WPKH send has:
- Base size: ~41 bytes → weight 41 × 4 = 164
- Witness: ~107 bytes → weight 107 × 1 = 107
- Total weight: 271 vbytes (compare to ~192 bytes for legacy P2PKH)

---

## References

- Mastering Bitcoin, 3rd ed., Andreas M. Antonopoulos — Ch. 6 (Transactions), Ch. 10 (Mining)
- BIP141: Segregated Witness — https://github.com/bitcoin/bips/blob/master/bip-0141.mediawiki
- Bitcoin UTXO set statistics — https://statoshi.info
