#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Mastering Bitcoin Ch.7 — Transactions (Script Types)
# P2PKH, P2SH, and P2WPKH address construction
# ============================================================
# References:
#   BIP16 (P2SH):   https://github.com/bitcoin/bips/blob/master/bip-0016.mediawiki
#   BIP141 (SegWit): https://github.com/bitcoin/bips/blob/master/bip-0141.mediawiki
#   BIP173 (bech32): https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   BITCOIN SCRIPT TYPES DEMO              ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  Bitcoin Script Overview:${NC}"
echo -e "  Bitcoin transactions lock funds using scriptPubKey (locking script)"
echo -e "  and unlock them using scriptSig (unlocking script)."
echo -e "  Three standard script types are demonstrated here:"
echo -e "    P2PKH  — Pay-to-Public-Key-Hash     → 1... addresses"
echo -e "    P2SH   — Pay-to-Script-Hash          → 3... addresses"
echo -e "    P2WPKH — Pay-to-Witness-Public-Key-Hash → bc1q... addresses"
echo ""

# ─── Step 1: Generate a secp256k1 key ────────────────────────────────────────
echo -e "${BOLD}  Step 1: Generate secp256k1 keypair${NC}"
openssl ecparam -name secp256k1 -genkey -noout -out "$DIR/script-key.pem" 2>/dev/null

# Extract compressed public key (33 bytes: 02/03 prefix + 32-byte x-coordinate)
COMPRESSED_PUB=$(openssl ec -in "$DIR/script-key.pem" -pubout -outform DER \
  -conv_form compressed 2>/dev/null | tail -c 33 | xxd -p | tr -d '\n')

echo -e "  Compressed public key (33 bytes):"
echo -e "    Prefix: ${YELLOW}${COMPRESSED_PUB:0:2}${NC} (02=even y, 03=odd y)"
echo -e "    X coord: ${YELLOW}${COMPRESSED_PUB:2:64}${NC}"
echo -e "  Full: ${YELLOW}${COMPRESSED_PUB}${NC}"
echo ""

# ─── Step 2: P2PKH — Pay-to-Public-Key-Hash ──────────────────────────────────
echo -e "${BOLD}  Step 2: P2PKH — Pay-to-Public-Key-Hash${NC}"
echo -e "  Formula: OP_DUP OP_HASH160 <hash160(pubkey)> OP_EQUALVERIFY OP_CHECKSIG"
echo -e "  hash160 = RIPEMD160(SHA256(pubkey))"
echo -e "  Address = Base58Check(0x00 || hash160)"
echo ""

python3 - "$COMPRESSED_PUB" << 'PYEOF'
import hashlib, base58, sys

pubkey = bytes.fromhex(sys.argv[1])

def sha256(d):    return hashlib.sha256(d).digest()
def ripemd160(d):
    h = hashlib.new('ripemd160'); h.update(d); return h.digest()
def hash160(d):   return ripemd160(sha256(d))

# P2PKH: hash160(pubkey) with version byte 0x00 for mainnet
h160 = hash160(pubkey)
print(f"  SHA256(pubkey)         : {sha256(pubkey).hex()}")
print(f"  RIPEMD160(SHA256(key)) : {h160.hex()}  (20 bytes = hash160)")
print()

# Version byte 0x00 = Bitcoin mainnet P2PKH
# base58.b58encode_check() appends 4-byte double-SHA256 checksum automatically
payload_p2pkh = b'\x00' + h160
addr_p2pkh = base58.b58encode_check(payload_p2pkh).decode()
print(f"  P2PKH scriptPubKey:")
print(f"    OP_DUP OP_HASH160 {h160.hex()} OP_EQUALVERIFY OP_CHECKSIG")
print(f"    Hex: 76a914{h160.hex()}88ac")
print()
print(f"  P2PKH Address: {addr_p2pkh}")
print(f"  ✅ Starts with '1' (mainnet P2PKH)")
print()
PYEOF
echo ""

# ─── Step 3: P2SH — Pay-to-Script-Hash ───────────────────────────────────────
echo -e "${BOLD}  Step 3: P2SH — Pay-to-Script-Hash (BIP16)${NC}"
echo -e "  Formula: OP_HASH160 <hash160(redeemScript)> OP_EQUAL"
echo -e "  Redeem script: OP_1 <pubkey> OP_1 OP_CHECKMULTISIG (1-of-1 multisig)"
echo -e "  Address = Base58Check(0x05 || hash160(redeemScript))"
echo ""

python3 - "$COMPRESSED_PUB" << 'PYEOF'
import hashlib, base58, sys

pubkey = bytes.fromhex(sys.argv[1])

def sha256(d):    return hashlib.sha256(d).digest()
def ripemd160(d):
    h = hashlib.new('ripemd160'); h.update(d); return h.digest()
def hash160(d):   return ripemd160(sha256(d))

# Bitcoin Script opcodes
OP_1           = 0x51   # push the value 1 onto the stack
OP_CHECKMULTISIG = 0xae  # verify M-of-N multisig

# 1-of-1 multisig redeem script: OP_1 <len> <pubkey> OP_1 OP_CHECKMULTISIG
pubkey_len = len(pubkey)   # 33 bytes for compressed key
redeem_script = bytes([OP_1, pubkey_len]) + pubkey + bytes([OP_1, OP_CHECKMULTISIG])
print(f"  Redeem script (1-of-1 multisig):")
print(f"    OP_1  = 0x{OP_1:02x}")
print(f"    <len> = 0x{pubkey_len:02x}  ({pubkey_len} = compressed pubkey length)")
print(f"    <key> = {pubkey.hex()[:32]}... (33 bytes)")
print(f"    OP_1  = 0x{OP_1:02x}  (1 of N required sigs)")
print(f"    OP_CHECKMULTISIG = 0x{OP_CHECKMULTISIG:02x}")
print(f"    Full hex: {redeem_script.hex()}")
print()

# P2SH: hash160 of the redeem script, version byte 0x05 = mainnet P2SH
sh = hash160(redeem_script)
payload_p2sh = b'\x05' + sh
addr_p2sh = base58.b58encode_check(payload_p2sh).decode()
print(f"  hash160(redeemScript) : {sh.hex()}")
print()
print(f"  P2SH scriptPubKey:")
print(f"    OP_HASH160 {sh.hex()} OP_EQUAL")
print(f"    Hex: a914{sh.hex()}87")
print()
print(f"  P2SH Address: {addr_p2sh}")
print(f"  ✅ Starts with '3' (mainnet P2SH)")
print()
PYEOF
echo ""

# ─── Step 4: P2WPKH — Native SegWit ──────────────────────────────────────────
echo -e "${BOLD}  Step 4: P2WPKH — Pay-to-Witness-Public-Key-Hash (SegWit BIP141)${NC}"
echo -e "  Formula: OP_0 <hash160(pubkey)>"
echo -e "  The hash160 is the 'witness program' — it moves to the witness field."
echo -e "  Address encoding uses bech32 (BIP173) → produces bc1q... addresses."
echo ""

python3 - "$COMPRESSED_PUB" << 'PYEOF'
import hashlib, sys

pubkey = bytes.fromhex(sys.argv[1])

def sha256(d):    return hashlib.sha256(d).digest()
def ripemd160(d):
    h = hashlib.new('ripemd160'); h.update(d); return h.digest()
def hash160(d):   return ripemd160(sha256(d))

# P2WPKH witness program = hash160(compressed_pubkey)
# The scriptPubKey is just: OP_0 (0x00) + PUSH_20 (0x14) + hash160
h160 = hash160(pubkey)
witness_program = h160    # just the 20-byte hash (the "witness program")

# Full scriptPubKey in a P2WPKH output
scriptpubkey = bytes([0x00, 0x14]) + h160
print(f"  hash160(pubkey)      : {h160.hex()}  (20 bytes)")
print(f"  P2WPKH scriptPubKey  : {scriptpubkey.hex()}")
print(f"    0x00 = OP_0 (witness version 0)")
print(f"    0x14 = PUSH 20 bytes")
print(f"    {h160.hex()} = witness program")
print()
print(f"  ✅ scriptPubKey starts with '0014' — valid P2WPKH output")
print()
print("  To encode as a bc1q... bech32 address:")
print("  1. Convert hash160 bytes to 5-bit groups (bech32 uses base32 not base64)")
print("  2. Prepend witness version 0 as a single 5-bit limb")
print("  3. Compute BCH error-correction checksum over hrp='bc' + data")
print("  4. Encode with bech32 charset: qpzry9x8gf2tvdw0s3jn54khce6mua7l")
print("  Full bech32 encoding requires the BCH polynomial (BIP173, 25 LOC).")
print("  The raw witness program hex shown above is what goes on-chain.")
PYEOF
echo ""
echo -e "  ${GREEN}✅ Bitcoin script types demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • P2PKH (1...): hash160 of pubkey + version 0x00 + Base58Check"
echo -e "  • P2SH  (3...): hash160 of redeem script + version 0x05 + Base58Check"
echo -e "  • P2WPKH(bc1q): hash160 of pubkey as a SegWit witness program (OP_0 + 20 bytes)"
echo -e "  • SegWit separates signatures from the transaction body → fixes malleability"
