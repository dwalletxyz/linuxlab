#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Solana Docs — Versioned Transactions (v0 format)
# Manual construction of a Solana v0 transaction
# ============================================================
# References:
#   Versioned Tx: https://solana.com/docs/advanced/versions
#   Message V0:   https://docs.solanalabs.com/proposals/versioned-transactions
#   compact-u16:  https://solana.com/docs/advanced/lookup-tables
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   SOLANA VERSIONED TRANSACTION DEMO      ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  Versioned Transactions Overview:${NC}"
echo -e "  Solana v0 messages add Address Lookup Tables (ALTs) to legacy messages."
echo -e "  ALTs allow a transaction to reference up to 256 accounts per table,"
echo -e "  enabling complex DeFi transactions that previously exceeded the"
echo -e "  32-account-per-transaction limit."
echo ""
echo -e "  Version byte: 0x80 | version_number"
echo -e "  Legacy = no version byte prefix"
echo -e "  v0     = 0x80 (high bit = versioned, low 7 bits = version number 0)"
echo ""

python3 << 'PYEOF'
import struct, hashlib

# ─── compact-u16 encoding ──────────────────────────────────────────────────────
def compact_u16(n: int) -> bytes:
    """
    Solana compact-u16: variable-length encoding for small integers.
    
    Values 0-127 (0x00-0x7f): encoded as a single byte.
    Values 128-16383: encoded as two bytes using 7-bit limbs, little-endian.
    Values >= 16384: encoded as three bytes.
    
    This is equivalent to protobuf's varint but using the same 0x80 continuation
    bit and little-endian limb ordering.
    
    Examples:
      0   → 0x00
      127 → 0x7f
      128 → 0x80 0x01   (low 7 bits = 0, continuation bit set; high 7 bits = 1)
      300 → 0xac 0x02   (300 = 0b100101100, low 7 = 0101100|0x80, high = 0b10 = 2)
    """
    if n < 0x80:
        return bytes([n])
    elif n < 0x4000:
        low  = (n & 0x7f) | 0x80   # low 7 bits + continuation bit
        high = n >> 7
        return bytes([low, high])
    else:
        low  = (n & 0x7f) | 0x80
        mid  = ((n >> 7) & 0x7f) | 0x80
        high = n >> 14
        return bytes([low, mid, high])

# Demonstrate compact-u16 encoding
print("  compact-u16 encoding examples:")
for val in [0, 1, 127, 128, 255, 300]:
    encoded = compact_u16(val)
    print(f"    {val:5d} → {encoded.hex()}")
print()

# ─── Message header ────────────────────────────────────────────────────────────
print("  Step 1: Version prefix + message header (3 bytes)")
print()
print("  Version prefix: 0x80 = versioned message, v0")
print("  Parsers check: if first_byte & 0x80 → versioned; else legacy")
print()

version = bytes([0x80])   # 0x80 | 0 = v0 versioned message

# Message header: 3 bytes
#   [0] num_required_signatures   — accounts[0..N-1] must sign
#   [1] num_readonly_signed       — read-only accounts within the signed range
#   [2] num_readonly_unsigned     — read-only unsigned accounts (e.g., programs)
num_required_sigs = bytes([1])    # 1 signer (Alice)
num_ro_signed     = bytes([0])    # all signers are writable
num_ro_unsigned   = bytes([1])    # System Program is read-only unsigned

print(f"  Message header:")
print(f"    num_required_signatures:  {num_required_sigs[0]}")
print(f"    num_readonly_signed:      {num_ro_signed[0]}")
print(f"    num_readonly_unsigned:    {num_ro_unsigned[0]}")
print()

# ─── Account keys ─────────────────────────────────────────────────────────────
print("  Step 2: Account keys array")
print()
print("  Accounts are ordered: [signers_writable, signers_readonly,")
print("                         unsigned_writable, unsigned_readonly]")
print("  This demo: [signer=Alice, unsigned_ro=SystemProgram]")
print()

# 32-byte public keys (demo values)
alice_pubkey   = bytes(range(32))             # 0x00 through 0x1f (demo signer)
system_program = bytes([0] * 32)              # 11111...1111 = Solana System Program

accounts_data = compact_u16(2) + alice_pubkey + system_program
print(f"  Account count prefix: {compact_u16(2).hex()}")
print(f"  Alice pubkey:  {alice_pubkey.hex()[:32]}...")
print(f"  System prog:   {system_program.hex()[:32]}...")
print()

# ─── Recent blockhash ─────────────────────────────────────────────────────────
print("  Step 3: Recent blockhash (32 bytes)")
print("  In production: a blockhash from the last ~150 blocks (transaction expires otherwise).")
print("  Demo: SHA256(b'demo-blockhash') as a placeholder.")
print()

recent_blockhash = hashlib.sha256(b'demo-blockhash').digest()
print(f"  Blockhash: {recent_blockhash.hex()}")
print()

# ─── Instructions ─────────────────────────────────────────────────────────────
print("  Step 4: Instructions")
print()
print("  Each instruction: [program_id_index (1 byte)]")
print("                  + [accounts compact-u16 count + account indices]")
print("                  + [data compact-u16 length + data bytes]")
print()

# System Program Transfer instruction
# Transfer instruction discriminant = 2 (u32 LE) + lamports (u64 LE)
# Transfer 100 lamports from Alice (index 0) to... Alice herself for demo
prog_id_index = bytes([1])      # index 1 = System Program in our accounts array

# Accounts referenced by this instruction: [0=sender, 0=recipient for demo]
# In a real transfer: [0=sender, N=recipient]
ix_accounts = compact_u16(2) + bytes([0, 0])

# System Program Transfer instruction data:
# discriminant = 2 (u32 LE, 4 bytes) + amount = 100 lamports (u64 LE, 8 bytes)
ix_discriminant = struct.pack('<I', 2)    # SystemInstruction::Transfer = 2
ix_lamports     = struct.pack('<Q', 100)  # 100 lamports
ix_data_raw     = ix_discriminant + ix_lamports
ix_data         = compact_u16(len(ix_data_raw)) + ix_data_raw

instruction = prog_id_index + ix_accounts + ix_data
instructions = compact_u16(1) + instruction

print(f"  Program ID index: {prog_id_index[0]} (System Program)")
print(f"  Instruction accounts: 2 (sender + recipient, demo both = account 0)")
print(f"  Instruction data: {ix_data_raw.hex()}")
print(f"    discriminant = {struct.unpack('<I', ix_discriminant)[0]} (Transfer)")
print(f"    lamports     = {struct.unpack('<Q', ix_lamports)[0]}")
print()

# ─── Address lookup tables ─────────────────────────────────────────────────────
print("  Step 5: Address Lookup Tables (ALTs)")
print("  v0 messages end with an ALT list. For simple transactions: 0 tables.")
print("  An ALT lets one 32-byte table address stand in for many account addresses,")
print("  shrinking large DeFi transactions that reference many protocol accounts.")
print()

alt_count = compact_u16(0)   # zero lookup tables for this simple demo

# ─── Assemble the full v0 message ─────────────────────────────────────────────
message = (
    num_required_sigs +   # 1 byte
    num_ro_signed +       # 1 byte
    num_ro_unsigned +     # 1 byte
    accounts_data +       # compact-u16 + 32*N bytes
    recent_blockhash +    # 32 bytes
    instructions +        # compact-u16 + instruction bytes
    alt_count             # compact-u16 (= 0x00 for no ALTs)
)

tx = version + message   # version prefix + message

print("  Full v0 transaction:")
print()
print(f"  Version prefix (1 byte):    {version.hex()}")
print(f"  Message header (3 bytes):   {(num_required_sigs+num_ro_signed+num_ro_unsigned).hex()}")
print(f"  Accounts ({2} × 32 + cu16):  {accounts_data.hex()[:32]}...")
print(f"  Recent blockhash (32 b):    {recent_blockhash.hex()[:32]}...")
print(f"  Instructions:               {instructions.hex()}")
print(f"  ALT count:                  {alt_count.hex()}")
print()
print(f"  Complete v0 message ({len(message)} bytes): {message.hex()[:64]}...")
print(f"  Complete v0 tx     ({len(tx)} bytes): {tx.hex()[:64]}...")
print()
print(f"  First byte: 0x{tx[0]:02x} = 0x80 | 0 → versioned message, v0")
assert tx[0] == 0x80, "Version byte must be 0x80 for v0"
print(f"  ✅ Verified: first byte is 0x80 (v0 versioned message prefix)")
PYEOF
echo ""
echo -e "  ${GREEN}✅ Versioned transaction construction demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • First byte 0x80 means v0 versioned; legacy messages have no prefix"
echo -e "  • compact-u16 saves space vs uint16 for small values (most lists are short)"
echo -e "  • Account indices in instructions index into the accounts array in the message"
echo -e "  • ALTs allow referencing more accounts without inflating the message size"
echo -e "  • The blockhash expires → transactions must be submitted within ~90 seconds"
