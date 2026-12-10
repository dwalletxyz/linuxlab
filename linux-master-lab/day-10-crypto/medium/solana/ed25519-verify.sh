#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Solana Docs — Ed25519 Program / Native Sigverify
# Ed25519 signature creation, verification, and Solana's native precompile
# ============================================================
# References:
#   Ed25519 Program: https://docs.solanalabs.com/runtime/programs#ed25519-program
#   Native Programs:  https://docs.solanalabs.com/runtime/programs
#   RFC 8032 (Ed25519): https://www.rfc-editor.org/rfc/rfc8032
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   ED25519 SIGNATURE DEMO                 ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  Ed25519 Overview:${NC}"
echo -e "  Ed25519 is Solana's native signature algorithm — every Solana wallet"
echo -e "  keypair is an Ed25519 key pair. It operates on the Twisted Edwards"
echo -e "  curve over GF(2^255-19) and uses deterministic signing (no random k)."
echo ""
echo -e "  Comparison: Bitcoin/Ethereum use secp256k1 (Weierstrass curve, ECDSA)"
echo -e "              Solana uses Ed25519 (Edwards curve, EdDSA)"
echo ""

# ─── Step 1: Generate Ed25519 keypair ────────────────────────────────────────
echo -e "${BOLD}  Step 1: Generate Ed25519 keypair with openssl${NC}"
openssl genpkey -algorithm ed25519 -out "$DIR/ed-priv.pem" 2>/dev/null
openssl pkey -in "$DIR/ed-priv.pem" -pubout -out "$DIR/ed-pub.pem" 2>/dev/null

# Extract the raw 32-byte public key from the DER output
# Ed25519 DER public key = 12-byte ASN.1 header + 32-byte key
PUB_HEX=$(openssl pkey -in "$DIR/ed-priv.pem" -pubout -outform DER 2>/dev/null \
  | tail -c 32 | xxd -p | tr -d '\n')
echo -e "  Private key: saved to $DIR/ed-priv.pem"
echo -e "  Public key (32 bytes): ${YELLOW}${PUB_HEX}${NC}"
echo ""

# ─── Step 2: Sign a message ───────────────────────────────────────────────────
echo -e "${BOLD}  Step 2: Sign a message with Ed25519${NC}"
echo -e "  Message: 'Authorize transfer of 50 SOL'"
echo -e "  Key point: openssl requires -rawin for Ed25519."
echo -e "  Without -rawin, openssl pre-hashes the message, breaking Ed25519"
echo -e "  (Ed25519 hashes the message INTERNALLY with SHA-512 — no pre-hash)."
echo ""

MESSAGE="Authorize transfer of 50 SOL"
echo -n "$MESSAGE" > "$DIR/ed-msg.txt"

# Sign: -rawin tells openssl to pass the raw bytes without pre-hashing
openssl pkeyutl -sign \
  -inkey "$DIR/ed-priv.pem" \
  -out "$DIR/ed-sig.bin" \
  -rawin \
  -in "$DIR/ed-msg.txt" 2>/dev/null

SIG_HEX=$(xxd -p "$DIR/ed-sig.bin" | tr -d '\n')
echo -e "  Signature (64 bytes): ${YELLOW}${SIG_HEX:0:64}${NC}"
echo -e "                        ${YELLOW}${SIG_HEX:64}${NC}"
echo ""

# ─── Step 3: Verify the signature ─────────────────────────────────────────────
echo -e "${BOLD}  Step 3: Verify the signature${NC}"

VERIFY_RESULT=$(openssl pkeyutl -verify \
  -pubin \
  -inkey "$DIR/ed-pub.pem" \
  -sigfile "$DIR/ed-sig.bin" \
  -rawin \
  -in "$DIR/ed-msg.txt" 2>&1 || true)

if echo "$VERIFY_RESULT" | grep -q "Signature Verified Successfully"; then
    echo -e "  ${GREEN}✅ Signature Verified Successfully${NC}"
else
    echo -e "  ${RED}❌ Verification failed: $VERIFY_RESULT${NC}"
fi
echo ""

# ─── Step 4: Tamper test — wrong message ─────────────────────────────────────
echo -e "${BOLD}  Step 4: Tamper test — wrong message${NC}"
echo -e "  Altering even one bit of the message invalidates the signature."
echo ""

echo -n "Authorize transfer of 51 SOL" > "$DIR/ed-tamper.txt"   # changed 50→51

# Verification of the tampered message is EXPECTED to fail (exit != 0),
# so wrap it — under `set -e` an unwrapped failure would kill the demo.
TAMPER_RESULT=$(openssl pkeyutl -verify \
  -pubin \
  -inkey "$DIR/ed-pub.pem" \
  -sigfile "$DIR/ed-sig.bin" \
  -rawin \
  -in "$DIR/ed-tamper.txt" 2>&1 || true)

if echo "$TAMPER_RESULT" | grep -q "Signature Verified Successfully"; then
    echo -e "  ${RED}⚠  Unexpected: tampered message verified — test inconclusive${NC}"
else
    echo -e "  ${GREEN}✅ Signature Verification Failure${NC} (tampered message correctly rejected)"
fi
echo ""

# ─── Step 5: Solana Ed25519Program instruction layout ─────────────────────────
echo -e "${BOLD}  Step 5: Solana Ed25519Program instruction data layout${NC}"
echo -e "  The Ed25519 native program (Ed25519SigVerify111...111) verifies"
echo -e "  signatures WITHOUT executing any BPF bytecode — it runs directly"
echo -e "  in the Solana runtime (a 'precompile'). This is faster and cheaper"
echo -e "  than an on-chain program calling a BPF signature verification library."
echo ""

python3 - "$PUB_HEX" "$SIG_HEX" << 'PYEOF'
import struct, sys

pub_hex = sys.argv[1]
sig_hex = sys.argv[2]
pub_bytes = bytes.fromhex(pub_hex)   # 32 bytes
sig_bytes  = bytes.fromhex(sig_hex)  # 64 bytes
msg_bytes  = b'Authorize transfer of 50 SOL'
msg_size   = len(msg_bytes)

# ─── Ed25519Program instruction data layout ────────────────────────────────────
# From Solana docs (https://docs.solanalabs.com/runtime/programs#ed25519-program):
#
# [0]     num_signatures (u8)        — number of signatures to verify
# [1]     padding (u8 = 0xff)        — alignment padding
# Then for each signature (N × 14 bytes):
# [2-3]   sig_offset        (u16 LE) — byte offset within ix data where sig starts
# [4-5]   sig_ix_index      (u16 LE) — which instruction contains the sig (0xffff=this ix)
# [6-7]   pubkey_offset     (u16 LE) — byte offset within ix data where pubkey starts
# [8-9]   pubkey_ix_index   (u16 LE) — which instruction contains the pubkey (0xffff=this)
# [10-11] msg_offset        (u16 LE) — byte offset where message starts
# [12-13] msg_size          (u16 LE) — length of message in bytes
# [14-15] msg_ix_index      (u16 LE) — which instruction contains the message (0xffff=this)
#
# After the header: [sig 64 bytes] [pubkey 32 bytes] [message N bytes]

num_sigs = 1
padding  = 0xff  # required by the runtime parser

HEADER_SIZE = 2 + (1 * 14)   # 2 bytes (count+pad) + 14 bytes per sig = 16 bytes

sig_offset    = HEADER_SIZE           # sig comes right after the 16-byte header
pubkey_offset = sig_offset + 64       # pubkey follows the 64-byte signature
msg_offset    = pubkey_offset + 32    # message follows the 32-byte pubkey

SAME_IX = 0xffff   # sentinel: data is in this same instruction

# Pack the 16-byte header
# Format: B=uint8 (×2), H=uint16 LE unsigned (×7) — total 2+14=16 bytes
# Fields: num_sigs(1B) pad(1B) sig_off(2B) sig_ix(2B) pub_off(2B) pub_ix(2B) msg_off(2B) msg_sz(2B) msg_ix(2B)
header = struct.pack(
    '<BBHHHHHHH',
    num_sigs,    # u8
    padding,     # u8 (0xff)
    sig_offset,   SAME_IX,     # sig_offset (u16), sig_ix_index (u16)
    pubkey_offset, SAME_IX,    # pubkey_offset (u16), pubkey_ix_index (u16)
    msg_offset,   msg_size,    # msg_offset (u16), msg_size (u16)
    SAME_IX                    # msg_ix_index (u16)
)

# Full instruction data = header + sig + pubkey + message
ix_data = header + sig_bytes + pub_bytes + msg_bytes

print("  Ed25519Program instruction data layout:")
print()
print(f"  Header (16 bytes):  {header.hex()}")
print(f"  Sig (64 bytes):     {sig_bytes.hex()[:32]}...")
print(f"  Pubkey (32 bytes):  {pub_bytes.hex()}")
print(f"  Message ({msg_size} bytes):  {msg_bytes.hex()}")
print()
print(f"  Total ix data size: {len(ix_data)} bytes")
print()
print("  Header field breakdown:")
print(f"    num_signatures:    {num_sigs}")
print(f"    padding:           0x{padding:02x}")
print(f"    sig_offset:        {sig_offset} bytes (after 16-byte header)")
print(f"    sig_ix_index:      0xffff (signature is in THIS instruction)")
print(f"    pubkey_offset:     {pubkey_offset} bytes (after header+sig)")
print(f"    pubkey_ix_index:   0xffff (pubkey is in THIS instruction)")
print(f"    msg_offset:        {msg_offset} bytes (after header+sig+pubkey)")
print(f"    msg_size:          {msg_size} bytes")
print(f"    msg_ix_index:      0xffff (message is in THIS instruction)")
print()
print("  How the runtime uses this:")
print("  1. Parse num_signatures from byte 0")
print("  2. For each sig: read the offset/index fields to locate sig, pubkey, message")
print("  3. If ix_index != 0xffff: look in THAT instruction's data instead")
print("  4. Run Ed25519 verify (Rust, native speed, no BPF gas cost)")
print("  5. If any verification fails: entire transaction fails")
PYEOF
echo ""
echo -e "  ${GREEN}✅ Ed25519 signature verification demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • Ed25519 uses deterministic nonces — same key+message always gives same sig"
echo -e "  • The -rawin flag is mandatory for openssl + Ed25519 (no pre-hashing)"
echo -e "  • Solana's Ed25519Program is a precompile: verified by the runtime, not BPF"
echo -e "  • 0xffff as ix_index means 'data is in this same instruction'"
echo -e "  • Precompiles enable efficient batch verification (multiple sigs per tx)"
