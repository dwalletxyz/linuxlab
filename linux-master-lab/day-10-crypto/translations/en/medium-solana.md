# Solana — Medium Lab Study Guide

> **Source:** Solana Documentation — https://solana.com/docs (PDAs, SPL Token, Versioned Transactions, Ed25519 Program)

This guide covers Solana's cryptographic primitives: Program Derived
Addresses, the SPL Token Mint binary layout, versioned (v0) transaction
construction, and Ed25519 signing with the native precompile layout, all
with the real bytes from a lab run.

---

## Files and Docs Map

| File | Description | Docs Reference |
|------|-------------|---------------|
| `pda-derive.sh` | SHA256(seeds ‖ bump ‖ program_id ‖ "ProgramDerivedAddress"), bump search, off-curve check | Solana Docs — Program Derived Addresses |
| `spl-token.sh` | Mint account Borsh layout (82 bytes), COption, struct pack/unpack, ATA concept | Solana Docs — SPL Token Program |
| `versioned-tx.sh` | v0 message construction: version prefix, compact-u16, header, accounts, instructions, ALTs | Solana Docs — Versioned Transactions |
| `ed25519-verify.sh` | Ed25519 sign+verify with openssl, tamper test, Ed25519Program instruction data layout | Solana Docs — Ed25519 Program |

```bash
# Run in this order — simplest first
bash solana/ed25519-verify.sh   # core Ed25519 sign/verify
bash solana/pda-derive.sh       # the off-curve search loop
bash solana/spl-token.sh        # binary account layout
bash solana/versioned-tx.sh     # full v0 transaction assembly
```

Prerequisites: `openssl` 3.x (Ed25519 support in `genpkey`), `python3`
3.10+, and only stdlib `struct`/`hashlib` for the binary layout work.

---

## Ed25519 Signatures

Every Solana wallet keypair is an **Ed25519** key pair: the Twisted
Edwards curve over GF(2²⁵⁵−19), with deterministic signing — the nonce is
derived from key + message (SHA-512 internally), so the same key and
message always produce the same signature, unlike secp256k1 ECDSA which
needs a secure random `k`.

From an `ed25519-verify.sh` run:

```
Public key (32 bytes): 14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message: 'Authorize transfer of 50 SOL'

Signature (64 bytes):
587d6d58feaf2460f095e91b428decc9ea2759b1075f2e4f5a96b2bed8cea590
3bea188a0f7426ffa8e33ef3caf9b36bfcd7ed5f5ee537cdfa30641a4bf9b109

✅ Verified
Tampered message → ❌ verification fails (one bit is enough)
```

The openssl quirk: Ed25519 must be signed with `pkeyutl -sign -rawin`.
Without `-rawin`, openssl pre-hashes the input, and Ed25519 already hashes
the message internally — a pre-hashed signature is simply wrong.

```bash
# Generate and use an Ed25519 keypair
openssl genpkey -algorithm ed25519 -out ed-priv.pem
openssl pkey -in ed-priv.pem -pubout -out ed-pub.pem

# Sign raw message bytes (no pre-hash)
openssl pkeyutl -sign -inkey ed-priv.pem -rawin -in msg.txt -out sig.bin
openssl pkeyutl -verify -pubin -inkey ed-pub.pem -rawin -in msg.txt -sigfile sig.bin
```

### Ed25519Program Instruction Data Layout

Solana's `Ed25519SigVerify111...111` program is a **native precompile** —
it runs in the Solana runtime (Rust), not as BPF bytecode, so signature
verification costs no BPF compute. The instruction data is a 16-byte
header followed by (or pointing to) the signature, pubkey, and message:

```
Header (16 bytes): 01ff1000ffff5000ffff70001c00ffff
Signature (64 B):  587d6d58feaf2460f095e91b428decc9...
Pubkey  (32 B):    14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message (28 B):     417574686f72697a65207472616e73666572206f6620353020534f4c
Total: 140 bytes
```

Header fields:

| Field | Demo value | Meaning |
|-------|-----------|---------|
| num_signatures | 1 | how many signatures to verify |
| padding | 0xff | unused |
| sig_offset | 16 | signature starts right after the header |
| sig_ix_index | 0xffff | data lives in **this** instruction |
| pubkey_offset | 80 | after header (16) + signature (64) |
| pubkey_ix_index | 0xffff | this instruction |
| msg_offset | 112 | after header + sig + pubkey |
| msg_size | 28 | message length |
| msg_ix_index | 0xffff | this instruction |

`0xffff` as an ix index means "in this same instruction"; any other index
points at another instruction's data, which is how batch verification of
multiple signatures in one transaction works. If any verification fails,
the whole transaction fails.

---

## Program Derived Addresses (PDAs)

A PDA is a deterministic account address with **no private key** — it is
deliberately an off-curve point, so no Ed25519 signature can ever authorize
it. Only the owning program can act for it, via `invoke_signed` with the
original seeds.

```
PDA = SHA256(seed_1 ‖ seed_2 ‖ ... ‖ bump ‖ program_id ‖ b"ProgramDerivedAddress")
```

The **bump seed** search starts at 255 and decrements until the hash is
not a valid Ed25519 point:

```
bump=255: 7f805b9ddcfbb223348de2a0876ef58f...  on_curve=False
✅ Off-curve point found at bump=255 (typical — 1–2 tries)

PDA: 7f805b9ddcfbb223348de2a0876ef58f80f4e0caf5acc71fa0d78fb0b854ee97
```

The bump is stored and reused — no re-search at runtime. The lab's curve
check is a demonstration approximation; production Solana uses
`curve25519-dalek`'s `CompressedEdwardsY::decompress()` for the full
off-curve test.

### Associated Token Accounts (ATAs)

An ATA is the canonical token account for a (wallet, mint) pair, a PDA
derived by the ATA program with seeds:

```
seeds = [ wallet_address (32 B), token_program_id (32 B), mint_address (32 B) ]
pda   = find_program_address(seeds, ata_program_id)
```

Every wallet therefore has exactly one canonical account per token type —
senders never need to ask "which account do you use?"

---

## SPL Token Mint Account Layout

Solana account data is raw binary serialized with **Borsh**. The token
ecosystem has three account kinds: Mint (describes the token), Token
(per-owner balance), and the wallet (system account holding SOL).

A Mint account is exactly **82 bytes**:

| Offset | Bytes | Field | Notes |
|--------|-------|-------|-------|
| 0 | 4 | mint_authority tag | COption: `01000000` = Some, `00000000` = None |
| 4 | 32 | mint_authority pubkey | ed25519 pubkey, zeros if None |
| 36 | 8 | supply | u64 little-endian |
| 44 | 1 | decimals | u8 (6 = USDC-like) |
| 45 | 1 | is_initialized | bool |
| 46 | 4 | freeze_authority tag | COption discriminant |
| 50 | 32 | freeze_authority pubkey | zeros if None |

Note the **COption** uses a 4-byte u32 Borsh discriminant, not a 1-byte
Rust `Option` tag.

From an `spl-token.sh` run (mint authority
`4906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9`,
supply 1,000,000,000,000 raw units, decimals 6):

```
Binary Mint account (82 bytes):
010000004906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9
0010a5d4e8000000060100000000000000000000000000000000000000000000000000
00000000000000

  [0:4]   01000000        tag = Some
  [4:36]  4906bb92...     mint_authority pubkey
  [36:44] 0010a5d4e8000000  supply = 1,000,000,000,000 raw units
  [44]    06              decimals = 6
  [45]    01              is_initialized = True
  [46:50] 00000000        freeze_authority = None
```

Deserialized: supply is in raw units; divide by 10^decimals for the
human-readable amount (1,000,000,000,000 / 10⁶ = 1,000,000.00 tokens).
Token accounts (the per-wallet balance kind) are 165 bytes.

---

## Versioned Transactions (v0) and compact-u16

Solana has two message formats. **Legacy** messages start directly with the
3-byte header. **Versioned** messages start with `0x80 | version`, so v0
messages begin with byte `0x80`. Version 0 adds an Address Lookup Table
(ALT) list at the end.

```
0x80 = 1000 0000 → high bit: versioned; low 7 bits: version 0
```

### compact-u16

Solana's variable-length integer for array lengths:

| Value | Encoding |
|-------|----------|
| 0 | `00` |
| 127 | `7f` |
| 128 | `8001` |
| 255 | `ff01` |
| 300 | `ac02` |

Single byte for 0–127; two bytes (with continuation bit) for 128–16383.
Most lists are short, so this saves a byte in the common case.

### v0 Message Assembly

From `versioned-tx.sh` — a 1-signature, 2-account, 1-instruction message:

```
Version prefix:     80                  ← 0x80 | 0
Message header:     010001              ← 1 signer, 0 readonly-signed,
                                          1 readonly-unsigned
Accounts:           02 000102... 000000...   ← compact-u16 count + keys
Blockhash:          5012105b1954fc68a57054beb4c17000b75869a9be4ffc60841c6d7336d9a22e
Instruction:        01 02 00 0c 02 0000006400000000000000
                    program_id_index=1 (System Program)
                    accounts count=2
                    data length=12
                    data: 020000006400000000000000  ← discriminant 2 (Transfer),
                          lamports = 100
ALT count:          00                  ← no tables in this simple tx
```

The first instruction byte is a **program id index** into the message's
accounts array, then compact-u16 account-index list, then compact-u16 data
length + data. The blockhash comes from the last ~150 blocks; a transaction
expires (roughly 90 seconds) if not included in time.

**Address Lookup Tables**: one 32-byte table address stands in for up to
256 accounts, so large DeFi transactions can reference many protocol
accounts without exceeding the 1232-byte UDP packet size limit.

```
First byte of the assembled transaction: 0x80
✅ Verified: versioned message, v0
```

---

## Ethereum vs Solana Approaches

| Concern | Ethereum | Solana |
|---------|----------|--------|
| Signature algorithm | secp256k1 / ECDSA | Ed25519 / EdDSA |
| Deterministic signing | No (secure random k needed) | Yes (nonce from key+message) |
| Program-owned accounts | Storage mapping in contract | PDA (off-curve derived address) |
| Token standard | ERC-20 (contract code) | SPL Token (native program, binary state) |
| Tx serialization | RLP | Borsh + compact-u16 |
| Signature verification | ecrecover in EVM | Ed25519 precompile, native |

---

## Key Takeaways

- PDAs are off-curve by construction: `SHA256(seeds ‖ bump ‖ program_id ‖
  "ProgramDerivedAddress")`, bump searched from 255 down.
- Programs authorize PDAs with `invoke_signed` + the stored bump seed; no
  private key exists for a PDA.
- ATAs give every (wallet, mint) pair one canonical token account.
- A Mint account is a fixed 82-byte Borsh blob; COption is a 4-byte
  discriminant; supply is raw units over 10^decimals.
- v0 = first byte `0x80`; compact-u16 encodes 0–127 in one byte.
- ALTs pack up to 256 accounts behind one 32-byte reference, keeping
  messages under the 1232-byte limit.
- Ed25519 is deterministic; openssl needs `-rawin`; the Ed25519Program
  precompile verifies via offsets, with `0xffff` meaning "this instruction".

---

## References

- Solana Docs — https://solana.com/docs (Program Derived Addresses, SPL
  Token, Versioned Transactions, Ed25519 Program)
- SPL Token Program source — https://github.com/solana-labs/solana-program-library
- Borsh specification — https://borsh.io
- RFC 8032 — Ed25519 (Edwards-Curve Digital Signature Algorithm)
