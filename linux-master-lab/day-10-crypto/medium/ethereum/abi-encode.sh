#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Mastering Ethereum Ch.8 — Smart Contracts (ABI Encoding)
# Ethereum ABI: function selectors and calldata encoding
# ============================================================
# References:
#   ABI Spec: https://docs.soliditylang.org/en/latest/abi-spec.html
#   EIP-712:  https://eips.ethereum.org/EIPS/eip-712
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   ETHEREUM ABI ENCODING DEMO             ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  ABI (Application Binary Interface) Overview:${NC}"
echo -e "  ABI encoding defines how to serialize function calls into the binary"
echo -e "  'calldata' that the EVM reads when a transaction targets a contract."
echo -e "  Structure: [4-byte selector] + [encoded arguments]"
echo ""
echo -e "  Selector = first 4 bytes of keccak256('functionName(type1,type2,...)')"
echo ""

python3 << 'PYEOF'
from Cryptodome.Hash import keccak

def k256(data: bytes) -> bytes:
    h = keccak.new(digest_bits=256)
    h.update(data)
    return h.digest()

# ═══════════════════════════════════════════════════════════════════════════════
# Part 1: Static types — transfer(address, uint256)
# ═══════════════════════════════════════════════════════════════════════════════
print("  Part 1: Static ABI encoding — transfer(address,uint256)")
print()

# Function selector: first 4 bytes of keccak256 of the canonical signature
# Canonical signature: NO spaces between parameters, lowercase type names
func_sig = b'transfer(address,uint256)'
selector = k256(func_sig)[:4]
print(f"  Function signature:  {func_sig.decode()}")
print(f"  keccak256(sig):      {k256(func_sig).hex()}")
print(f"  Selector (4 bytes):  {selector.hex()}  ← this is the well-known ERC-20 selector")
print()

# Parameter 1: address (20 bytes, left-padded with 12 zero bytes to 32 bytes)
# ABI RULE: address is encoded as uint256 — zero-padded on the LEFT
to = bytes.fromhex('ab8483F64d9C6d1EcF9b849Ae677dD3315835cb2')
to_padded = to.rjust(32, b'\x00')    # left-pad 20 bytes → 32 bytes
print(f"  Arg 1 — address (20 bytes, left-padded to 32):")
print(f"    Raw:    {to.hex()}")
print(f"    Padded: {to_padded.hex()}")
print()

# Parameter 2: uint256 (1000 tokens with 18 decimals = 1000 × 10^18)
# ABI RULE: uint256 is big-endian, padded to 32 bytes on the LEFT
amount = 1000 * (10 ** 18)   # 1000 tokens, 18 decimal places
amount_bytes = amount.to_bytes(32, 'big')   # always exactly 32 bytes for uint256
print(f"  Arg 2 — uint256 (1000 × 10^18):")
print(f"    Value:  {amount}")
print(f"    Padded: {amount_bytes.hex()}")
print()

# Full calldata = selector + padded_address + padded_uint256
calldata = selector + to_padded + amount_bytes
print(f"  Full calldata ({len(calldata)} bytes = 4 + 32 + 32):")
print(f"  {calldata.hex()}")
print()
print(f"  Annotated:")
print(f"    [{calldata[:4].hex()}]            ← function selector")
print(f"    [{calldata[4:36].hex()}] ← address (zero-padded)")
print(f"    [{calldata[36:68].hex()}] ← uint256 amount")
print()
assert len(calldata) == 68, f"Expected 68 bytes, got {len(calldata)}"
print(f"  ✅ Calldata is exactly 68 bytes (4 + 32 + 32)")
print()

# ═══════════════════════════════════════════════════════════════════════════════
# Part 2: Dynamic types — setMessage(string)
# ═══════════════════════════════════════════════════════════════════════════════
print("  Part 2: Dynamic ABI encoding — setMessage(string)")
print()
print("  Dynamic types (string, bytes, arrays) use a two-part encoding:")
print("    HEAD: a 32-byte OFFSET pointing to where the data lives in the TAIL")
print("    TAIL: the actual data (length + content, padded to 32-byte boundary)")
print()

string_sig = b'setMessage(string)'
string_sel = k256(string_sig)[:4]
print(f"  Selector for setMessage(string): {string_sel.hex()}")
print()

msg = b'Hello Ethereum'
msg_len = len(msg)   # 14 bytes

# HEAD: one 32-byte slot = offset to where the string data begins in the tail
# The tail starts at offset 32 (immediately after the single head slot)
offset = (32).to_bytes(32, 'big')

# TAIL: length (32 bytes) + data (padded to multiple of 32)
length = msg_len.to_bytes(32, 'big')
# Pad to the next 32-byte boundary
padding_needed = (32 - msg_len % 32) % 32
padded_msg = msg + b'\x00' * padding_needed

string_calldata = string_sel + offset + length + padded_msg
print(f"  Message: {msg.decode()!r}  ({msg_len} bytes)")
print(f"  Calldata breakdown:")
print(f"    [{string_sel.hex()}]                                 ← selector")
print(f"    [{offset.hex()}] ← offset=32 (head section)")
print(f"    [{length.hex()}] ← string length={msg_len}")
print(f"    [{padded_msg.hex()}] ← data + {padding_needed} zero padding bytes")
print()
print(f"  Full calldata ({len(string_calldata)} bytes): {string_calldata.hex()}")
PYEOF
echo ""
echo -e "  ${GREEN}✅ ABI encoding demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • Selector = first 4 bytes of keccak256(canonical function signature)"
echo -e "  • Static types (address, uint256, bool) always occupy exactly 32 bytes"
echo -e "  • address is left-padded (zero bytes on LEFT) to 32 bytes"
echo -e "  • Dynamic types use offset+length+data encoding in head/tail sections"
echo -e "  • Calldata for transfer(address,uint256) is always 68 bytes (4+32+32)"
