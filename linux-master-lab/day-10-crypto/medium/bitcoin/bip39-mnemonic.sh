#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Mastering Bitcoin Ch.5 — Mnemonic Code Words (BIP39)
# BIP39: Entropy → SHA256 checksum → 11-bit groups → wordlist
# ============================================================
# Reference: https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki
# Full wordlist: https://github.com/trezor/python-mnemonic/blob/master/src/mnemonic/wordlist/english.txt
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   BIP39 MNEMONIC DERIVATION DEMO         ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  BIP39 Algorithm Overview:${NC}"
echo -e "  1. Generate N bits of entropy (128 bits → 12 words)"
echo -e "  2. SHA256(entropy) → take first ENT/32 bits as checksum"
echo -e "  3. Concatenate entropy + checksum bits"
echo -e "  4. Split into groups of 11 bits (each = an index 0–2047)"
echo -e "  5. Map each index to a word in the BIP39 wordlist"
echo ""

# ─── Step 1: Generate 128 bits (16 bytes) of entropy ─────────────────────────
echo -e "${BOLD}  Step 1: Generate 128-bit entropy${NC}"
echo -e "  Using openssl rand to generate 16 cryptographically secure random bytes"
ENTROPY_HEX=$(openssl rand -hex 16)
echo -e "  Entropy (hex, 128 bits): ${YELLOW}${ENTROPY_HEX}${NC}"
echo ""

# ─── Steps 2–5: Python handles the bit manipulation ──────────────────────────
echo -e "${BOLD}  Steps 2–5: SHA256 checksum → 11-bit chunking → word indices${NC}"
python3 - "$ENTROPY_HEX" << 'PYEOF'
import hashlib, sys

entropy_hex = sys.argv[1]
entropy = bytes.fromhex(entropy_hex)

# Step 2: Compute SHA256 checksum of entropy bytes
# For 128-bit entropy, the checksum is ENT/32 = 128/32 = 4 bits
cs_digest = hashlib.sha256(entropy).digest()
cs_full_hex = cs_digest.hex()
print(f"  SHA256(entropy):       {cs_full_hex}")
print(f"  Checksum (first byte): {cs_digest[0]:08b}  (we take the first 4 bits)")
print()

# Step 3: Convert entropy to bit string, append 4 checksum bits
# entropy bits: 128, checksum bits: 4, total: 132 bits → 12 groups of 11
entropy_bits = ''.join(f'{b:08b}' for b in entropy)
checksum_bits = f'{cs_digest[0]:08b}'[:4]   # first 4 bits for 128-bit entropy
all_bits = entropy_bits + checksum_bits
print(f"  Entropy bits (128): {entropy_bits[:44]}... ({len(entropy_bits)} bits)")
print(f"  Checksum bits (4):  {checksum_bits}")
print(f"  Combined bits (132): {all_bits[:44]}... ({len(all_bits)} bits)")
print()

# Step 4: Split into 12 groups of 11 bits → indices 0–2047
assert len(all_bits) == 132, f"Expected 132 bits, got {len(all_bits)}"
indices = [int(all_bits[i:i+11], 2) for i in range(0, 132, 11)]
assert all(0 <= i < 2048 for i in indices), "Index out of BIP39 range!"
print(f"  12 groups of 11 bits → 12 word indices:")
for n, idx in enumerate(indices):
    bits_group = all_bits[n*11:(n+1)*11]
    print(f"    Word {n+1:2d}: bits={bits_group}  → index={idx:4d}  (0x{idx:03x})")
print()

# Step 5: Map indices to words using BIP39 wordlist
# NOTE: The full 2048-word BIP39 wordlist is NOT inlined here due to its size (~22 KB).
# Real mnemonic generation requires the complete list from:
# https://github.com/trezor/python-mnemonic/blob/master/src/mnemonic/wordlist/english.txt
#
# DEMO SUBSET: We inline words at positions 0–9 (indices 0–9 from the official list).
# Words at higher indices are shown as "[index NNNN — requires full wordlist]".
WORDLIST_DEMO = [
    'abandon', 'ability', 'able', 'about', 'above',
    'absent',  'absorb',  'abstract', 'absurd', 'abyss'
]
print("  Word mapping (using 10-word demo subset; indices 0–9 only):")
for n, idx in enumerate(indices):
    if idx < len(WORDLIST_DEMO):
        word = WORDLIST_DEMO[idx]
    else:
        word = f"[index {idx} — requires full BIP39 wordlist]"
    print(f"    Word {n+1:2d}: index {idx:4d} → {word}")
print()
print("  NOTE: For a real 12-word mnemonic, download the full 2048-word wordlist from:")
print("  https://github.com/trezor/python-mnemonic/blob/master/src/mnemonic/wordlist/english.txt")
PYEOF
echo ""

# ─── Step 6: PBKDF2 seed derivation from the BIP39 test vector ───────────────
echo -e "${BOLD}  Step 6: PBKDF2-SHA512 seed derivation from mnemonic${NC}"
echo -e "  Using the well-known BIP39 test vector:"
echo -e "  Mnemonic: ${YELLOW}abandon abandon abandon abandon abandon abandon"
echo -e "            abandon abandon abandon abandon abandon about${NC}"
echo -e "  Password: (empty)"
echo -e "  Iterations: 2048  (defined by BIP39 spec)"
echo ""

python3 << 'PYEOF'
import hashlib

# BIP39 official test vector: "abandon" × 11 + "about", no passphrase
# Expected seed (first 32 bytes): 5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc1
mnemonic = "abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about"
password = ""   # optional BIP39 passphrase, empty for this test vector

# PBKDF2-HMAC-SHA512: key = mnemonic, salt = "mnemonic" + password, iterations = 2048
seed = hashlib.pbkdf2_hmac(
    'sha512',
    mnemonic.encode('utf-8'),           # the mnemonic phrase as UTF-8
    ('mnemonic' + password).encode('utf-8'),  # salt = "mnemonic" + passphrase
    2048,                               # iteration count per BIP39 spec
    64                                  # 64-byte (512-bit) output
)
print(f"  PBKDF2-SHA512 seed (64 bytes = 128 hex chars):")
print(f"  {seed.hex()[:64]}")
print(f"  {seed.hex()[64:]}")
print()
expected_prefix = "5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc1"
if seed.hex().startswith(expected_prefix):
    print("  ✅ Seed matches BIP39 official test vector!")
else:
    print("  ⚠  Seed does not match test vector — check implementation")
    print(f"  Expected prefix: {expected_prefix}")
PYEOF
echo ""

echo -e "  ${GREEN}✅ BIP39 mnemonic derivation demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • 128-bit entropy → 12 words (each word encodes 11 bits)"
echo -e "  • 4 checksum bits are appended before chunking (128+4=132 bits)"
echo -e "  • PBKDF2-SHA512 with 2048 iterations converts the mnemonic to a seed"
echo -e "  • The seed is then used as input to BIP32 HD wallet derivation"
