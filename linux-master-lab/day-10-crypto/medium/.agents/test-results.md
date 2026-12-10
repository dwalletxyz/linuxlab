# Test Results — Medium Blockchain Crypto Lab

**Date:** 2025-07-15  
**Tester:** coding subagent (workflow step)

---

## Scripts Tested

### 1. `bitcoin/merkle-tree.sh` — PASSED ✅

**Command:** `bash .../bitcoin/merkle-tree.sh`  
**Exit code:** 0

**First 20 lines of output:**
```
  ╔══════════════════════════════════════════╗
  ║   BITCOIN MERKLE TREE DEMO               ║
  ╚══════════════════════════════════════════╝

  Merkle Tree Concept:
  Each Bitcoin block header contains a Merkle root — a single 32-byte
  hash that commits to ALL transactions in the block. This allows
  lightweight clients (SPV) to verify a transaction is in a block
  without downloading the entire block (only ~log2(N) hashes needed).

  Step 1: Transaction IDs (TXIDs)
  Each TXID is a double-SHA256 hash of a serialized transaction.
  Bitcoin DISPLAYS TXIDs in reversed byte order (little-endian display)
  but stores and processes them in natural byte order internally.

  Using 5 hardcoded demo TXIDs (displayed in natural order):
  TXID 0: ddccbbaaddccbbaaddccbbaaddccbbaa...
  TXID 1: 44332211443322114433221144332211...
  TXID 2: 88776655887766558877665588776655...
  TXID 3: ccbbaa99ccbbaa99ccbbaa99ccbbaa99...
```

**Verified:** Builds 3-level Merkle tree from 5 TXIDs, prints Merkle root (64 hex chars), prints SPV proof explanation. Duplicate-last-leaf rule demonstrated.

---

### 2. `ethereum/abi-encode.sh` — PASSED ✅

**Command:** `bash .../ethereum/abi-encode.sh`  
**Exit code:** 0

**First 20 lines of output:**
```
  ╔══════════════════════════════════════════╗
  ║   ETHEREUM ABI ENCODING DEMO             ║
  ╚══════════════════════════════════════════╝

  ABI (Application Binary Interface) Overview:
  ABI encoding defines how to serialize function calls into the binary
  'calldata' that the EVM reads when a transaction targets a contract.
  Structure: [4-byte selector] + [encoded arguments]

  Selector = first 4 bytes of keccak256('functionName(type1,type2,...)')

  Part 1: Static ABI encoding — transfer(address,uint256)

  Function signature:  transfer(address,uint256)
  keccak256(sig):      a9059cbb2ab09eb219583f4a59a5d0623ade346d962bcd4e46b11da047c9049b
  Selector (4 bytes):  a9059cbb  ← this is the well-known ERC-20 selector

  Arg 1 — address (20 bytes, left-padded to 32):
    Raw:    ab8483f64d9c6d1ecf9b849ae677dd3315835cb2
```

**Verified:** Selector starts with `a9059cbb` (correct ERC-20 transfer selector). Calldata is exactly 68 bytes (4+32+32) — assertion passes. Dynamic string encoding shown correctly.

---

### 3. `solana/ed25519-verify.sh` — PASSED ✅

**Command:** `bash .../solana/ed25519-verify.sh`  
**Exit code:** 0

**First 20 lines of output:**
```
  ╔══════════════════════════════════════════╗
  ║   ED25519 SIGNATURE DEMO                 ║
  ╚══════════════════════════════════════════╝

  Ed25519 Overview:
  Ed25519 is Solana's native signature algorithm — every Solana wallet
  keypair is an Ed25519 key pair. It operates on the Twisted Edwards
  curve over GF(2^255-19) and uses deterministic signing (no random k).

  Comparison: Bitcoin/Ethereum use secp256k1 (Weierstrass curve, ECDSA)
              Solana uses Ed25519 (Edwards curve, EdDSA)

  Step 1: Generate Ed25519 keypair with openssl
  Private key: saved to .../solana/generated/ed-priv.pem
  Public key (32 bytes): 96dc986bf0036afb8605cc2a5e762f077bc26320052f9f9f8264a1aaadfbbe51

  Step 2: Sign a message with Ed25519
  Message: 'Authorize transfer of 50 SOL'
  Key point: openssl requires -rawin for Ed25519.
```

**Verified:**
- `✅ Signature Verified Successfully` — valid signature accepted
- `✅ Signature Verification Failure` — tampered message correctly rejected
- Ed25519Program instruction header (16 bytes) printed correctly
- **Fix applied:** struct format `'<BBHHHHHHh'` → `'<BBHHHHHHH'` (signed short → unsigned short, count corrected from 10 to 9 values)

---

## Additional Scripts Smoke-Tested (all exit code 0)

| Script | Key Output Verified |
|--------|---------------------|
| `bitcoin/bip39-mnemonic.sh` | 12 word indices printed; BIP39 test vector seed matches expected prefix `5eb00bbd...` |
| `bitcoin/hd-wallet.sh` | Master private key + chain code (hex); hardened child key derivation shown |
| `bitcoin/script-types.sh` | P2PKH address (1...), P2SH address (3...), P2WPKH witness program starting with `0014` |
| `ethereum/keystore.sh` | JSON with version:3, EIP-55 checksummed address, scrypt kdfparams |
| `ethereum/rlp-encode.sh` | RLP hex; signing hash (64 hex chars); EIP-155 v formula explained |
| `ethereum/eip712-sign.sh` | All intermediate hashes; `✅ Signature verified successfully!` |
| `solana/pda-derive.sh` | PDA candidate hex + bump seed; loop terminates without hanging |
| `solana/spl-token.sh` | 164 hex chars (82 bytes); deserialized fields printed correctly |
| `solana/versioned-tx.sh` | First byte `80`; v0 tx hex; compact-u16 examples correct |
