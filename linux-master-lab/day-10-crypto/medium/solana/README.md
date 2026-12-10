# Solana — Medium Lab

> **Source:** Solana Documentation (https://solana.com/docs)

This section covers Solana-specific cryptographic primitives: Program Derived Addresses, the SPL Token program's binary layout, versioned transaction construction, and Ed25519 signature verification via Solana's native precompile.

---

## Files

| File | Description | Docs Reference |
|------|-------------|---------------|
| `pda-derive.sh` | PDA derivation: SHA256(seeds || bump || program_id || "ProgramDerivedAddress"), bump search, off-curve check | Solana Docs — Program Derived Addresses |
| `spl-token.sh` | Mint account Borsh layout (82 bytes), COption, struct.pack/unpack, ATA concept | Solana Docs — SPL Token Program |
| `versioned-tx.sh` | v0 message construction: version prefix, compact-u16, header, accounts, instructions, ALTs | Solana Docs — Versioned Transactions |
| `ed25519-verify.sh` | Ed25519 sign+verify with openssl, tamper test, Ed25519Program instruction data layout | Solana Docs — Ed25519 Program |

---

## Key Cryptographic Concepts

### Program Derived Addresses (PDAs)
PDAs are deterministic account addresses that are intentionally off the Ed25519 curve (no private key can exist for them). Programs use `invoke_signed` with the original seeds to authorize PDA actions. The bump seed (starting from 255, decrementing) ensures the hash lands off-curve. The Associated Token Account PDA gives every (wallet, mint) pair a canonical token account address.

### SPL Token Mint Account Layout
Solana account data is raw binary serialized with Borsh. A Mint account is exactly 82 bytes: a `COption<Pubkey>` for the mint authority (4-byte discriminant + 32-byte key), a u64 supply, u8 decimals, bool initialized, and another `COption<Pubkey>` for the freeze authority. COption uses a 4-byte Borsh discriminant (not a 1-byte Rust Option tag).

### Versioned Transactions (v0)
Solana transactions have two formats. Legacy messages start directly with the 3-byte header. Versioned messages begin with `0x80 | version_number`. Version 0 adds an Address Lookup Table (ALT) list at the end, allowing transactions to reference many accounts without inflating the message size beyond the 1232-byte packet limit.

### compact-u16 Encoding
Solana's variable-length integer encoding for array lengths and similar small values. Single byte for 0–127; two bytes (with continuation bit) for 128–16383. This saves space in the common case where arrays have fewer than 128 elements.

### Ed25519 Precompile
Solana's `Ed25519SigVerify111...111` program is a native precompile — it runs in the Solana runtime (Rust), not as BPF bytecode. The instruction data encodes offsets pointing to the signature, public key, and message bytes, which may be in this or another instruction in the transaction. No gas is spent on BPF execution for signature verification.

---

## Comparison: Ethereum vs Solana Approaches

| Concern | Ethereum | Solana |
|---------|----------|--------|
| Signature algorithm | secp256k1 / ECDSA | Ed25519 / EdDSA |
| Deterministic signing | No (requires secure random k) | Yes (nonce derived from key+message) |
| Program-owned accounts | Mapping in contract storage | PDA (off-curve derived address) |
| Token standard | ERC-20 (contract code) | SPL Token (native program, binary state) |
| Tx serialization | RLP | Borsh + compact-u16 |
| Signature verification | ecrecover in EVM | Ed25519 precompile, native |

---

## Recommended Running Order

```bash
bash ed25519-verify.sh   # simplest — shows core Ed25519 sign/verify
bash pda-derive.sh       # shows the off-curve search loop
bash spl-token.sh        # shows binary account layout
bash versioned-tx.sh     # assembles a full v0 transaction
```

---

## Prerequisites

- `openssl` 3.x (must support `genpkey -algorithm ed25519`)
- `python3` 3.10+
- `struct` and `hashlib` (Python standard library)
