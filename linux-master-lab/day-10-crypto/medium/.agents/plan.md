# Implementation Plan — Medium-Level Blockchain Crypto Lab

**Target:** `/home/hakara/Documents/auto-linux/linux-master-lab/day-10-crypto/medium/`  
**Extends:** `../blockchain/{bitcoin,ethereum,solana}/` beginner scripts  
**Environment:** Linux zsh · openssl 3.6.5 · python3 3.14 · pycryptodome ✓ · base58 ✓ · no Node.js · no pip install  
**Sources:** Mastering Bitcoin (MB), Mastering Ethereum (ME), Solana Docs (SD)

---

## Conventions established by the beginner lab (read and follow exactly)

| Convention | Detail |
|---|---|
| Shebang | `#!/bin/bash` (the existing scripts use `/bin/bash`, not `/usr/bin/env bash` — keep parity) |
| Strict mode | `set -euo pipefail` is NOT set in the beginner scripts — do NOT add it; the existing scripts let individual commands fail gracefully and check the exit codes manually |
| Color palette | `GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'; BOLD='\033[1m'; NC='\033[0m'` — also add `RED='\033[0;31m'` for error/tamper output (matches sol-sign.sh pattern) |
| Box header | Centered box using `echo -e "${CYAN}${BOLD}"` then `╔══╗ / ║  ║ / ╚══╝` pattern, 44 chars wide |
| Step labels | `echo -e "${BOLD}  Step N: description${NC}"` — two-space indent, colon-separated |
| Output values | `echo -e "  Label: ${YELLOW}${VAR}${NC}"` — two-space indent |
| Success marker | `echo -e "  ${GREEN}✅ message${NC}"` |
| Generated files | Stored under `"$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated/"` created with `mkdir -p` |
| Markdown depth | Medium-depth: tables, worked numerical examples, inline bash codeblocks, `> Note:` callouts, book chapter cross-references in footnotes |
| keccak256 | `pycryptodome` (`from Cryptodome.Hash import keccak`) IS available — use it. No fallback to sha3_256 needed unless scripts must work without it (they don't — the beginner scripts already assume pycryptodome) |
| base58 | `python3 -c "import base58; ..."` IS available — use it. `base58.b58encode_check()` adds 4-byte double-SHA256 checksum automatically |

---

## Dependency order

Items 1-3 are independent of each other (create directory scaffolding and one chain at a time). Items 4-5 depend on 1-3 being done so the README can reference all files. Create files in this order:

```
1. Bitcoin section (5 files)
2. Ethereum section (5 files)
3. Solana section (4 files)
4. Top-level README.md
5. Per-chain README.md files (bitcoin/, ethereum/, solana/)
```

---

## Item 1 — `medium/bitcoin/bip39-mnemonic.sh`

**What:** Demonstrate the full BIP39 algorithm: `entropy → SHA256 checksum → bit concatenation → 11-bit chunking → word indices → mnemonic → PBKDF2 seed`. Use a fixed 128-bit entropy test vector so output is deterministic and verifiable. Inline a 16-word demonstration subset of the BIP39 wordlist (words 0–15 from the official list: "abandon" through "about") plus the two words needed for the test vector (index 1019="letter", 2015="word" etc.). Explain clearly that the full 2048-word wordlist is at `https://github.com/trezor/python-mnemonic/blob/master/src/mnemonic/wordlist/english.txt` and is not inlined due to size.

**Key commands/approach:**
```bash
# Step 1: generate 128-bit entropy with openssl
ENTROPY=$(openssl rand -hex 16)

# Step 2: SHA256 checksum (first 4 bits for 128-bit entropy)
CS_HEX=$(echo -n "$ENTROPY" | xxd -r -p | sha256sum | awk '{print $1}')

# Step 3-5: Python handles bit manipulation (11-bit chunking), index computation, and word lookup
python3 -c "
import hashlib, sys
entropy = bytes.fromhex('$ENTROPY')
cs = hashlib.sha256(entropy).digest()
bits = ''.join(f'{b:08b}' for b in entropy)
bits += f'{cs[0]:08b}'[:4]  # 4 checksum bits for 128-bit entropy
indices = [int(bits[i:i+11], 2) for i in range(0, 132, 11)]
# [inline wordlist subset, then show indices if word not in subset]
print(' '.join(str(i) for i in indices))
"

# Step 6: PBKDF2 seed derivation from mnemonic
python3 -c "
import hashlib
mnemonic = 'abandon abandon abandon ...'  # hardcoded test vector
seed = hashlib.pbkdf2_hmac('sha512', mnemonic.encode(), b'mnemonic', 2048)
print(seed.hex())
"
```

**Pitfall:** Python 3.14 `hmac.new()` does not accept keyword argument `digestmod` without positional key — use `hashlib.pbkdf2_hmac()` instead (as tested above). The wordlist indices must stay < 2048; validate `all(i < 2048 for i in indices)` before printing.  
**Chapter reference:** Mastering Bitcoin Ch. 5 — "HD Wallets (BIP-32/BIP-44)" → Mnemonic Code Words (BIP-39), specifically the entropy/checksum/words algorithm.  
**Verify:** `bash medium/bitcoin/bip39-mnemonic.sh` — script runs to completion, prints 12 word indices, prints a 128-hex-char seed for the hardcoded test mnemonic, and exits 0.

---

## Item 2 — `medium/bitcoin/hd-wallet.sh`

**What:** Demonstrate BIP32 HD wallet child key derivation. Start from a fixed 64-byte seed (the BIP39 "abandon × 11 + about" test vector seed, hardcoded as hex), derive master private key + chain code via `HMAC-SHA512(key="Bitcoin seed", data=seed)`, then derive one normal child (m/0) and one hardened child (m/0') showing both HMAC-SHA512 calls. Display each key's hex. Show BIP44 path `m/44'/0'/0'/0/0` as the standard Bitcoin account 0, first receive address path.

**Key commands/approach:**
```bash
python3 -c "
import hmac, hashlib, struct

SEED = bytes.fromhex('5eb00bbddcf069...')  # BIP39 test vector, 64 bytes

# Master key
I = hmac.new(b'Bitcoin seed', SEED, hashlib.sha512).digest()
master_priv = I[:32]; master_chain = I[32:]

# Normal child m/0: HMAC-SHA512(key=chain_code, data=pubkey || index)
# For demo, skip EC pubkey computation (needs secp256k1 lib not available);
# instead call openssl to get the pubkey from the master priv expressed as a PEM

# Hardened child m/0': HMAC-SHA512(key=chain_code, data=0x00 || privkey || index')
index_h = struct.pack('>I', 0x80000000)  # hardened: index + 2^31
I_child = hmac.new(master_chain, bytes([0x00]) + master_priv + index_h, hashlib.sha512).digest()
child_priv = I_child[:32]; child_chain = I_child[32:]
"
```

**Pitfall:** Normal child derivation requires the compressed public key of the parent (secp256k1 point multiplication). Without libsecp256k1 or coincurve, derive the compressed pubkey from openssl: write master_priv to a temp PEM file via `openssl ecparam -name secp256k1 ... ` and read compressed DER output via `openssl ec -pubout -outform DER -conv_form compressed | tail -c 33`. This is confirmed working (tested above: 33-byte compressed pubkey, prefix `02` or `03`). Use `mktemp` for temp files; clean up with `trap 'rm -f "$tmp"' EXIT`.  
**Chapter reference:** Mastering Bitcoin Ch. 5 — "Hierarchical Deterministic Wallets (BIP-32/BIP-44)", specifically Figure 5-10 (child key derivation) and the HMAC-SHA512 equations.  
**Verify:** `bash medium/bitcoin/hd-wallet.sh` exits 0, prints master priv (64 hex chars), master chain code (64 hex chars), one hardened child key pair.

---

## Item 3 — `medium/bitcoin/script-types.sh`

**What:** Construct locking script (`scriptPubKey`) hex and addresses for P2PKH, P2SH, and P2WPKH from a single secp256k1 key. For P2SH use a simple 1-of-1 multisig redeem script (`OP_1 <pubkey> OP_1 OP_CHECKMULTISIG`). Show the OP codes as named constants with their hex values. Display the final Base58Check address for P2PKH and P2SH, and the raw witness program hex for P2WPKH.

**Key commands/approach:**
```bash
# Generate compressed pubkey
openssl ecparam -name secp256k1 -genkey -noout -out "$DIR/script-key.pem" 2>/dev/null
COMPRESSED_PUB=$(openssl ec -in "$DIR/script-key.pem" -pubout -outform DER \
  -conv_form compressed 2>/dev/null | tail -c 33 | xxd -p | tr -d '\n')

python3 -c "
import hashlib, base58, sys

pubkey = bytes.fromhex('$COMPRESSED_PUB')

def sha256(d): return hashlib.sha256(d).digest()
def ripemd160(d):
    h = hashlib.new('ripemd160'); h.update(d); return h.digest()
def hash160(d): return ripemd160(sha256(d))
def dsha256(d): return sha256(sha256(d))

# P2PKH
h160 = hash160(pubkey)
payload = b'\x00' + h160
addr_p2pkh = base58.b58encode_check(payload).decode()

# P2SH  
redeem = bytes([0x51, len(pubkey)]) + pubkey + bytes([0x51, 0xae])
sh = hash160(redeem)
payload_p2sh = b'\x05' + sh
addr_p2sh = base58.b58encode_check(payload_p2sh).decode()

# P2WPKH witness program (not base58, but bech32 — show raw hex)
witness_prog = bytes([0x00, 0x14]) + h160  # OP_0 + push 20 bytes + hash160
print(f'P2PKH address: {addr_p2pkh}')
print(f'P2SH address:  {addr_p2sh}')
print(f'P2WPKH witness program: {witness_prog.hex()}')
"
```

**Pitfall:** `openssl ec -conv_form compressed` flag confirmed working in this environment (tested above). The bech32/bech32m encoding for `bc1q` addresses requires a BCH error-correction encoder — do not attempt to implement it inline. Show the raw witness program hex and explain that bech32 encoding of it produces the `bc1q...` address, noting the standard is BIP173.  
**Chapter reference:** Mastering Bitcoin Ch. 7 — "Advanced Transactions and Scripting" (P2PKH, P2SH), and Ch. 7 SegWit section (P2WPKH).  
**Verify:** `bash medium/bitcoin/script-types.sh` exits 0, prints one `1...` P2PKH address, one `3...` P2SH address, and a hex witness program starting with `0014`.

---

## Item 4 — `medium/bitcoin/merkle-tree.sh`

**What:** Accept a hardcoded list of 5 TXIDs (shown as 64-char hex strings), build the Merkle tree bottom-up using double-SHA256 at each level, duplicate the last leaf when the count is odd, and print each level plus the final Merkle root. Also show how a 3-node Merkle proof works (sibling hashes needed to prove one leaf is in the tree).

**Key commands/approach:**
```bash
python3 -c "
import hashlib, sys

def dsha256(data: bytes) -> bytes:
    return hashlib.sha256(hashlib.sha256(data).digest()).digest()

# Bitcoin stores TXIDs in little-endian in the wire format
txids_hex = [
    'aa'*32, 'bb'*32, 'cc'*32, 'dd'*32, 'ee'*32  # 5 TXIDs
]
layer = [bytes.fromhex(t) for t in txids_hex]
level = 0
while len(layer) > 1:
    if len(layer) % 2 == 1:
        layer.append(layer[-1])  # duplicate last (Bitcoin protocol rule)
    next_layer = [dsha256(layer[i] + layer[i+1]) for i in range(0, len(layer), 2)]
    layer = next_layer
    level += 1
merkle_root = layer[0]
print(merkle_root.hex())
"
```

**Pitfall:** Bitcoin TXIDs are displayed in reversed byte order (little-endian display, big-endian storage). For the demo, explain this convention but keep the internal computation in storage byte order to avoid confusion. The duplicate-last-leaf rule is a Bitcoin protocol requirement from the Satoshi client — document it explicitly with a comment referencing the known CVE-2012-2459 Merkle tree malleability issue (mentioned in MB Ch. 9).  
**Chapter reference:** Mastering Bitcoin Ch. 9 — "The Blockchain" → Merkle Trees, specifically the duplicate-leaf rule and SPV proof construction.  
**Verify:** `bash medium/bitcoin/merkle-tree.sh` exits 0, prints 3 tree levels, prints a 64-char Merkle root hex.

---

## Item 5 — `medium/bitcoin/utxo-model.md`

**What:** Markdown explainer with worked numerical examples for the UTXO model. Cover: what a UTXO is, the coinbase UTXO, transaction inputs consuming UTXOs, the change output pattern, the fee calculation (`sum(inputs) - sum(outputs) = fee`), and the UTXO set size problem. Include a concrete 3-input 2-output worked example with satoshi amounts, a comparison table with the Ethereum account model, and a note on how SegWit changed the weight calculation.

**Pitfall:** Amounts must be consistent in the worked example — verify arithmetic (`inputs sum = outputs sum + fee`). Numbers should use real-world-ish values (not toy zeros) to be instructive.  
**Chapter reference:** Mastering Bitcoin Ch. 6 — "Transactions" → UTXO model, inputs, outputs, fees.  
**Verify:** File exists, renders cleanly as markdown (no broken tables), all numeric examples balance correctly (manual check).

---

## Item 6 — `medium/ethereum/keystore.sh`

**What:** Simulate creating an Ethereum keystore file (EIP-55 checksum address + JSON structure). Steps: (1) generate secp256k1 key, (2) derive Ethereum address (keccak256 of uncompressed pubkey → last 20 bytes), (3) apply EIP-55 mixed-case checksum, (4) generate a UUID v4 for the keystore id, (5) derive an encryption key from a password using SHA-256 as a stand-in for scrypt (explain scrypt is the real algorithm but requires `hashlib.scrypt` or a C extension; demonstrate the JSON structure with the field layout), (6) print the resulting JSON structure with all fields labeled.

**Key commands/approach:**
```bash
python3 -c "
from Cryptodome.Hash import keccak
import hashlib, json, os, struct

# Key derivation
# [generate key via openssl, extract 64-byte uncompressed pubkey]
pub_hex = '$PUB_BYTES_HEX'

# keccak256 → last 20 bytes → EIP-55 checksum
k = keccak.new(digest_bits=256)
k.update(bytes.fromhex(pub_hex))
addr_raw = k.hexdigest()[-40:]
# EIP-55: keccak of lowercase addr, uppercase where hash nibble >= 8
k2 = keccak.new(digest_bits=256)
k2.update(addr_raw.encode('utf-8'))
addr_hash = k2.hexdigest()
checksum_addr = '0x' + ''.join(
    c.upper() if int(addr_hash[i], 16) >= 8 else c
    for i, c in enumerate(addr_raw)
)

# Keystore structure (EIP-55 address field)
iv = os.urandom(16).hex()
salt = os.urandom(32).hex()
uuid = '-'.join([os.urandom(n).hex() for n in [4,2,2,2,6]])
keystore = {
    'version': 3,
    'id': uuid,
    'address': checksum_addr[2:],
    'crypto': {
        'cipher': 'aes-128-ctr',
        'cipherparams': {'iv': iv},
        'kdf': 'scrypt',
        'kdfparams': {'dklen':32,'n':262144,'r':8,'p':1,'salt': salt},
        'mac': 'placeholder_mac_field'
    }
}
print(json.dumps(keystore, indent=2))
"
```

**Pitfall:** Python 3.14's `hashlib.scrypt` requires OpenSSL with scrypt support — `openssl version -a` does include it in this environment (OpenSSL 3.6.5), so `hashlib.scrypt` should work. Test it: `python3 -c "import hashlib; hashlib.scrypt(b'pass', salt=b'salt', n=1024, r=8, p=1, dklen=32)"`. If it does work, use it for the actual KDF demo with low N (n=1024) for speed; explain that production keystores use n=262144. If it fails, substitute SHA-256 and label it clearly as a demonstration substitute.  
**Chapter reference:** Mastering Ethereum Ch. 5 — "Wallets" → Encrypted Keystore Files (web3 secret storage definition).  
**Verify:** `bash medium/ethereum/keystore.sh` exits 0, prints JSON with `version: 3`, a `0x`-prefixed EIP-55 checksummed address, and the crypto fields.

---

## Item 7 — `medium/ethereum/rlp-encode.sh`

**What:** Implement RLP encoding in pure Python (no libraries needed) and encode a simplified legacy Ethereum transaction (fields: nonce, gasPrice, gasLimit, to, value, data). Show each RLP rule as a labeled comment. Then keccak256 the encoded bytes to produce the transaction hash. Cross-reference how EIP-155 adds chainId, 0, 0 as three extra fields before signing.

**Key commands/approach:**
```bash
python3 << 'EOF'
from Cryptodome.Hash import keccak
import struct

def rlp_item(data: bytes) -> bytes:
    """Encodes a single byte string per RLP spec (Appendix B, Yellow Paper)."""
    if len(data) == 1 and data[0] < 0x80:
        return data                              # single byte < 0x80: itself
    elif len(data) <= 55:
        return bytes([0x80 + len(data)]) + data  # short string
    else:
        lb = (len(data).bit_length() + 7) // 8
        return bytes([0xb7 + lb]) + len(data).to_bytes(lb, 'big') + data

def rlp_list(items: list) -> bytes:
    payload = b''.join(rlp_item(i) for i in items)
    if len(payload) <= 55:
        return bytes([0xc0 + len(payload)]) + payload
    else:
        lb = (len(payload).bit_length() + 7) // 8
        return bytes([0xf7 + lb]) + len(payload).to_bytes(lb, 'big') + payload

# Legacy tx fields (EIP-155 replay protection: append chainId=1, 0, 0)
nonce    = (0).to_bytes(1, 'big')
gas_price= (20 * 10**9).to_bytes(8, 'big')   # 20 Gwei
gas_limit= (21000).to_bytes(3, 'big')
to       = bytes.fromhex('d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c')
value    = (10**18).to_bytes(16, 'big')        # 1 ETH in wei
data     = b''
chain_id = (1).to_bytes(1, 'big')             # mainnet (EIP-155)

encoded = rlp_list([nonce, gas_price, gas_limit, to, value, data, chain_id, b'', b''])
k = keccak.new(digest_bits=256)
k.update(encoded)
print('RLP encoded (hex):', encoded.hex())
print('Signing hash:     ', k.hexdigest())
EOF
```

**Pitfall:** Empty byte strings RLP-encode to `0x80` (the single-byte `\x80`), not `0x00`. Nonce of 0 must be encoded as the empty byte string `b''` per RLP spec (strip leading zeros). The `to` address is 20 bytes, no stripping. EIP-155 appends `chainId` (integer, stripped), `0x` (empty), `0x` (empty).  
**Chapter reference:** Mastering Ethereum Appendix B — "Ethereum RLP Encoding", and Ch. 5 (EIP-155 replay protection in tx signing).  
**Verify:** `bash medium/ethereum/rlp-encode.sh` exits 0, prints RLP hex (should start with list prefix `e9` or similar for the compact tx), prints a 64-char signing hash.

---

## Item 8 — `medium/ethereum/tx-structure.md`

**What:** Markdown deep-dive on Ethereum transaction fields. Cover: all legacy (type 0) fields with byte sizes and encoding, the EIP-155 `v` field formula (`chainId × 2 + 35` or `+36`), how `ecrecover` reconstructs the sender from `(r, s, v, hash)`, EIP-1559 (type 2) field additions (`maxFeePerGas`, `maxPriorityFeePerGas`, removing `gasPrice`), and the typed transaction envelope `0x02 || rlp(...)` prefix. Include a worked signing example showing numeric values for each field.

**Pitfall:** The `v` value for EIP-155 is `chainId × 2 + 35 + recovery_id` (recovery_id is 0 or 1). Pre-EIP-155 `v` is simply `27 + recovery_id`. State both formulas clearly and label which applies when.  
**Chapter reference:** Mastering Ethereum Ch. 5 — "Digital Signatures" → transaction signing and EIP-155 replay protection.  
**Verify:** File exists, renders as markdown with no broken syntax.

---

## Item 9 — `medium/ethereum/eip712-sign.sh`

**What:** Implement EIP-712 typed data hashing in full: (1) define a `Transfer(address to, uint256 amount)` struct with a `EIP712Domain(string name, uint256 chainId)` domain, (2) compute the type hash for each type, (3) ABI-encode and hash the domain separator and the struct, (4) compute the final signing hash `keccak256("\x19\x01" + domain_sep + struct_hash)`, (5) sign with ECDSA via openssl.

**Key commands/approach:**
```bash
python3 << 'EOF'
from Cryptodome.Hash import keccak

def k256(data: bytes) -> bytes:
    h = keccak.new(digest_bits=256); h.update(data); return h.digest()

def k256_hex(data: bytes) -> str:
    return k256(data).hex()

# Type hashes
TRANSFER_TYPE = b'Transfer(address to,uint256 amount)'
DOMAIN_TYPE   = b'EIP712Domain(string name,uint256 chainId)'
transfer_typehash = k256(TRANSFER_TYPE)
domain_typehash   = k256(DOMAIN_TYPE)

# Domain struct hash
name_hash  = k256(b'LabDApp')
chain_id   = (1).to_bytes(32, 'big')
domain_sep = k256(domain_typehash + name_hash + chain_id)

# Struct hash for Transfer(to=0xd3cd..., amount=1 ETH)
to_addr    = bytes.fromhex('d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c').rjust(32, b'\x00')
amount     = (10**18).to_bytes(32, 'big')
struct_hash = k256(transfer_typehash + to_addr + amount)

# Final hash: keccak256("\x19\x01" + domain_sep + struct_hash)
final_hash = k256(b'\x19\x01' + domain_sep + struct_hash)
print('Final signing hash:', final_hash.hex())
EOF

# Then sign with openssl
echo -n "$FINAL_HASH" | xxd -r -p > "$DIR/eip712-hash.bin"
openssl dgst -sha256 -sign "$DIR/eth-key.pem" \
  -out "$DIR/eip712-sig.der" "$DIR/eip712-hash.bin" 2>/dev/null
```

**Pitfall:** In EIP-712, `address` values are padded left to 32 bytes (same as ABI encoding for `address` type). `string` values are hashed with `keccak256(string_bytes)` before inclusion, not padded inline. `uint256` values are big-endian 32-byte padded. These rules differ from each other — label each one explicitly in the script comments.  
**Chapter reference:** Mastering Ethereum Ch. 5 — "EIP-712 Typed Data Signing".  
**Verify:** `bash medium/ethereum/eip712-sign.sh` exits 0, prints all intermediate hashes (type hash, domain separator, struct hash, final hash), prints "Signature verified" from openssl.

---

## Item 10 — `medium/ethereum/abi-encode.sh`

**What:** ABI-encode a `transfer(address,uint256)` function call: compute the 4-byte function selector (first 4 bytes of `keccak256("transfer(address,uint256)")`), then ABI-encode the two arguments (address padded left to 32 bytes, uint256 padded to 32 bytes), concatenate selector + params to produce the full calldata. Also show encoding of a `string` dynamic type (offset pointer + length + padded data). Display the calldata in annotated hex with field boundaries labeled.

**Key commands/approach:**
```bash
python3 << 'EOF'
from Cryptodome.Hash import keccak

def k256(data): 
    h = keccak.new(digest_bits=256); h.update(data); return h.digest()

# Selector
sig = b'transfer(address,uint256)'
selector = k256(sig)[:4]  # first 4 bytes = 0xa9059cbb

# Static params
to   = bytes.fromhex('ab8483F64d9C6d1EcF9b849Ae677dD3315835cb2')
to_padded = to.rjust(32, b'\x00')               # address: left-pad to 32 bytes
amount = (1000 * 10**18).to_bytes(32, 'big')    # uint256: big-endian 32 bytes

calldata = selector + to_padded + amount

# Dynamic type: setMessage(string) — offset + length + padded data
string_sig = b'setMessage(string)'
string_sel = k256(string_sig)[:4]
msg = b'Hello Ethereum'
offset   = (32).to_bytes(32, 'big')             # offset to string data (after first param slot)
length   = len(msg).to_bytes(32, 'big')          # length of string in bytes
padded   = msg + b'\x00' * (32 - len(msg) % 32) # pad to 32-byte boundary
string_calldata = string_sel + offset + length + padded
EOF
```

**Pitfall:** The ABI `address` type is encoded as a 32-byte big-endian integer (address zero-padded on the left), NOT as the 20-byte raw value. Dynamic types (`string`, `bytes`) use a two-step encoding: a 32-byte offset in the head section pointing to the tail, followed by the length and data in the tail. Keep the demo simple: show one static function call fully and one dynamic type conceptually.  
**Chapter reference:** Mastering Ethereum Ch. 8 — "Smart Contracts and Solidity" → ABI Encoding section.  
**Verify:** `bash medium/ethereum/abi-encode.sh` exits 0, prints calldata starting with `a9059cbb` (the known selector for `transfer(address,uint256)`), total calldata is exactly 68 bytes (4 + 32 + 32).

---

## Item 11 — `medium/solana/pda-derive.sh`

**What:** Demonstrate PDA derivation: `SHA256(seeds... || bump || program_id || "ProgramDerivedAddress")`. Show the nonce search loop (start at 255, decrement until the hash is confirmed off the Ed25519 curve). The off-curve check in production uses libsodium's `crypto_core_ed25519_is_valid_point()`; in this demo, approximate it by checking whether the last byte's high bit pattern could indicate an invalid point (acknowledge this is a simplified check and explain what the real check verifies). Show the Associated Token Account (ATA) PDA derivation formula as a worked example.

**Key commands/approach:**
```bash
python3 << 'EOF'
import hashlib

PROGRAM_ID  = bytes.fromhex('06ddf6e1d765a193d9cbe146ceeb79ac1cb485ed5f5b37913a8cf5857eff00a9')
# Example: SPL Token Program ID (actual)
TOKEN_PROG  = bytes.fromhex('06ddf6e1d765a193d9cbe146ceeb79ac1cb485ed5f5b37913a8cf5857eff00a9')

wallet_addr = bytes.fromhex('11' * 32)  # demo wallet pubkey
mint_addr   = bytes.fromhex('22' * 32)  # demo mint pubkey

seeds = [wallet_addr, TOKEN_PROG, mint_addr]

for bump in range(255, -1, -1):
    seed_data = b''.join(seeds) + bytes([bump]) + PROGRAM_ID + b'ProgramDerivedAddress'
    candidate = hashlib.sha256(seed_data).digest()
    # Simplified off-curve heuristic:
    # An Ed25519 point's y-coordinate must satisfy y < p = 2^255 - 19
    # Encoded as 32 bytes little-endian with sign bit in bit 255.
    # The high bit of byte 31 is the x-sign bit; the remaining 255 bits are y.
    # For a strict check, use: int.from_bytes(candidate, 'little') & ((1<<255)-1) < (2**255 - 19)
    y_val = int.from_bytes(candidate, 'little') & ((1 << 255) - 1)
    p = (1 << 255) - 19
    if y_val >= p:
        # Unlikely to be on curve (y >= p is never valid)
        print(f'PDA found at bump={bump}: {candidate.hex()}')
        break
    # For the demo: treat the first bump=255 attempt as a valid result
    # and explain the real check in a comment
    if bump == 253:  # stop demo after 3 tries to avoid long loop
        print(f'Demo: candidate at bump={bump}: {candidate.hex()}')
        break
EOF
```

**Pitfall:** The real Solana `find_program_address` runs in native Rust using `curve25519-dalek`'s `CompressedEdwardsY::decompress()` to test if a point is on the curve. The Python approximation shown here is structurally illustrative, not cryptographically exact. State this limitation explicitly in a comment and in the labeled output.  
**Chapter reference:** Solana Docs — Program Derived Addresses, `find_program_address` and the bump seed concept.  
**Verify:** `bash medium/solana/pda-derive.sh` exits 0, prints one candidate PDA hex, prints the bump seed, exits without infinite loop.

---

## Item 12 — `medium/solana/spl-token.sh`

**What:** Explain and demonstrate the SPL Token mint account structure. Show all fields of a mint account (mint_authority, supply, decimals, is_initialized, freeze_authority) as a labeled struct. Then compute the ATA address for a given wallet + mint combination using the PDA formula. Display the account layout as annotated hex bytes (use Python `struct.pack` to serialize the fields into the 82-byte Mint layout). Distinguish between the mint account, the token account, and the wallet account.

**Key commands/approach:**
```bash
python3 << 'EOF'
import struct, hashlib

# SPL Token Mint layout (82 bytes):
# 36 bytes: COption<Pubkey> mint_authority (4-byte discriminant + 32-byte pubkey)
# 8 bytes:  u64 supply
# 1 byte:   u8  decimals
# 1 byte:   bool is_initialized
# 36 bytes: COption<Pubkey> freeze_authority

SOME = 1; NONE = 0

mint_authority = bytes([SOME]) + bytes.fromhex('11' * 32)   # 4-byte (padded to 4) + 32 bytes
supply_packed  = struct.pack('<Q', 1_000_000_000_000)        # u64 little-endian
decimals       = bytes([6])
initialized    = bytes([1])
freeze_auth    = bytes([NONE]) + b'\x00' * 32

# Note: COption discriminant is 4 bytes (u32), not 1
mint_authority_field = struct.pack('<I', SOME) + bytes.fromhex('11' * 32)
freeze_auth_field    = struct.pack('<I', NONE) + b'\x00' * 32

mint_layout = mint_authority_field + supply_packed + decimals + initialized + freeze_auth_field
print(f'Mint account layout ({len(mint_layout)} bytes):')
print(mint_layout.hex())
EOF
```

**Pitfall:** `COption<Pubkey>` in Borsh serialization is 4 bytes discriminant (`0x01000000` for Some, `0x00000000` for None) + 32 bytes pubkey. This is different from Rust's `Option<Pubkey>` which uses a 1-byte tag in some serializers. Use the 4-byte Borsh layout. The total mint account size is 82 bytes: (4+32) + 8 + 1 + 1 + (4+32) = 82.  
**Chapter reference:** Solana Docs — SPL Token program, Mint account layout; Token Program source (spl-token).  
**Verify:** `bash medium/solana/spl-token.sh` exits 0, prints exactly 164 hex chars (82 bytes), prints labeled fields with values.

---

## Item 13 — `medium/solana/versioned-tx.sh`

**What:** Build a Solana versioned transaction (v0) structure byte by byte: (1) version prefix `0x80`, (2) message header (3-byte: num_signers, num_readonly_signed, num_readonly_unsigned), (3) compact-u16 account list length + account pubkeys (32 bytes each), (4) recent blockhash (32 bytes), (5) compact-u16 instruction count + one instruction (program_id_index, accounts, data), (6) address lookup table count (0 for this demo). Distinguish v0 from legacy messages. Show compact-u16 encoding rules.

**Key commands/approach:**
```bash
python3 << 'EOF'
import struct

def compact_u16(n: int) -> bytes:
    """Solana's compact-u16: values 0-127 are 1 byte, 128-16383 are 2 bytes."""
    if n < 0x80:
        return bytes([n])
    low = 0x80 | (n & 0x7f)
    high = n >> 7
    return bytes([low, high])

# Version prefix: 0x80 | 0 = 0x80 for v0
version = bytes([0x80])

# Message header (3 bytes)
num_req_signers  = bytes([1])
num_ro_signed    = bytes([0])
num_ro_unsigned  = bytes([1])  # e.g. system program is read-only unsigned

# Account keys (2 accounts: signer + system program)
signer_pubkey  = bytes(range(32))             # demo signer
system_program = bytes([0]*31 + [0])          # 11111...1 = system program
accounts = compact_u16(2) + signer_pubkey + system_program

# Recent blockhash (32 zero bytes for demo)
blockhash = b'\x00' * 32

# One instruction: system program transfer
prog_idx  = bytes([1])          # index into account list (system program)
acct_idxs = compact_u16(2) + bytes([0, 1])  # 2 accounts referenced: signer + dest
ix_data   = compact_u16(12) + struct.pack('<II', 2, 100)  # TransferInstruction tag=2, lamports=100
instruction = prog_idx + acct_idxs + ix_data
instructions = compact_u16(1) + instruction

# Address lookup tables (0 for simple tx)
addr_table_lookups = compact_u16(0)

msg = num_req_signers + num_ro_signed + num_ro_unsigned + accounts + blockhash + instructions + addr_table_lookups
tx  = version + msg
print('Message (hex):', msg.hex())
print('Full v0 tx (hex):', tx.hex())
EOF
```

**Pitfall:** A versioned message always begins with the version prefix byte (`0x80 | version`). A legacy message starts directly with the 3-byte header (no version byte). Parsers distinguish them by checking if the first byte has the high bit set. The compact-u16 encoding in Solana (tested above: 128 → `0x8001`) differs from protobuf varint (128 → `0x8001` there too, but the byte order and masking rules are identical — both use little-endian limb ordering).  
**Chapter reference:** Solana Docs — Versioned Transactions, Address Lookup Tables (ALTs), Message V0.  
**Verify:** `bash medium/solana/versioned-tx.sh` exits 0, prints the transaction hex, the first byte of output is `80` (version prefix).

---

## Item 14 — `medium/solana/ed25519-verify.sh`

**What:** Demonstrate Ed25519 signature creation and verification using `openssl pkeyutl` (the same tool already used in `sol-sign.sh`). Then show the concept of Solana's Ed25519 native program: in Solana, you can embed a signature verification instruction using the `Ed25519Program` precompile (program ID `Ed25519SigVerify111111111111111111111111111`) by crafting the instruction data layout. Show the instruction data format as annotated hex. Finally, run a "wrong key / wrong message" tamper test.

**Key commands/approach:**
```bash
# Step 1: generate key, sign a message
openssl genpkey -algorithm ed25519 -out "$DIR/ed-priv.pem" 2>/dev/null
openssl pkey -in "$DIR/ed-priv.pem" -pubout -out "$DIR/ed-pub.pem" 2>/dev/null
echo "Authorize transfer of 50 SOL" > "$DIR/ed-msg.txt"
openssl pkeyutl -sign -inkey "$DIR/ed-priv.pem" \
  -out "$DIR/ed-sig.bin" -rawin -in "$DIR/ed-msg.txt" 2>/dev/null

# Step 2: verify
openssl pkeyutl -verify -pubin -inkey "$DIR/ed-pub.pem" \
  -sigfile "$DIR/ed-sig.bin" -rawin -in "$DIR/ed-msg.txt" 2>/dev/null

# Step 3: show Ed25519Program instruction data layout (Python)
python3 -c "
import struct
# From Solana docs: Ed25519Program instruction data layout
# [0]: num_signatures (u8)
# [1]: padding (u8 = 0xff)  
# [2-3]: signature_offset (u16 LE) — offset within instruction data where sig bytes start
# [4-5]: signature_instruction_index (u16 LE) — which instruction contains the sig
# [6-7]: public_key_offset (u16 LE)
# [8-9]: public_key_instruction_index (u16 LE)
# [10-11]: message_data_offset (u16 LE)
# [12-13]: message_data_size (u16 LE)
# [14-15]: message_instruction_index (u16 LE)
# followed by: [signature 64 bytes] [pubkey 32 bytes] [message N bytes]

num_sigs = 1; padding = 0xff
sig_offset  = 16                        # sig starts right after the 16-byte header
pubkey_offset = sig_offset + 64         # pubkey follows the signature
msg_offset    = pubkey_offset + 32      # message follows the pubkey
msg_size      = 30                      # length of the message in bytes

header = struct.pack('<BBHHHHHHh',
    num_sigs, padding,
    sig_offset, 0xffff,   # 0xffff means 'same instruction'
    pubkey_offset, 0xffff,
    msg_offset, msg_size, 0xffff
)
print('Instruction header (16 bytes):', header.hex())
"
```

**Pitfall:** `openssl pkeyutl -rawin` is essential for Ed25519 — without it, openssl attempts to hash the input first (treating it as a digest), which breaks Ed25519 (it hashes internally with SHA-512). The `-rawin` flag was confirmed working in this environment. The Solana Ed25519Program instruction layout uses little-endian `u16` for all offsets. The `0xffff` sentinel for instruction_index means "data is in this same instruction".  
**Chapter reference:** Solana Docs — Ed25519 Program, Native Programs — System Instructions.  
**Verify:** `bash medium/solana/ed25519-verify.sh` exits 0, prints "Signature Verified Successfully", prints the 16-byte instruction header hex, tamper test prints "Signature Verification Failure".

---

## Item 15 — `medium/README.md`

**What:** Top-level README for the medium lab. Sections: Overview, Prerequisites (pycryptodome ✓, base58 ✓), Directory structure tree, Quick Start (how to run all scripts in order), Learning Goals table (concept + script + book chapter), and a "What's Next" pointer to the advanced lab (not yet built). Note that this lab extends the beginner lab and assumes familiarity with Day 10 basics.

**Pitfall:** Cross-reference all 14 scripts by their actual final filenames. Learning Goals table must list all 14 files.  
**Verify:** File exists, all file paths in the structure tree are valid (match actually created files).

---

## Item 16 — `medium/bitcoin/README.md`

**What:** Bitcoin section README. Sections: What's new at medium level, table of files with one-line description and book chapter, key cryptographic concepts introduced (HD wallets, BIP39/44, script types, Merkle trees, UTXO), running order recommendation.

**Verify:** File exists, all 5 file names match created files.

---

## Item 17 — `medium/ethereum/README.md`

**What:** Ethereum section README. Sections: What's new, files table with one-liner + chapter, key concepts (keystore format, RLP, ABI encoding, EIP-712, replay protection), keccak256 vs SHA3-256 reminder.

**Verify:** File exists, all 5 file names match created files.

---

## Item 18 — `medium/solana/README.md`

**What:** Solana section README. Sections: What's new, files table with one-liner + chapter, key concepts (PDAs, SPL tokens, versioned transactions, Ed25519 program), comparison to Ethereum's approach to the same problems.

**Verify:** File exists, all 4 file names match created files.

---

## Execution order summary

```
1.  medium/bitcoin/bip39-mnemonic.sh       (Item 1)
2.  medium/bitcoin/hd-wallet.sh            (Item 2)
3.  medium/bitcoin/script-types.sh         (Item 3)
4.  medium/bitcoin/merkle-tree.sh          (Item 4)
5.  medium/bitcoin/utxo-model.md           (Item 5)
6.  medium/ethereum/keystore.sh            (Item 6)
7.  medium/ethereum/rlp-encode.sh          (Item 7)
8.  medium/ethereum/tx-structure.md        (Item 8)
9.  medium/ethereum/eip712-sign.sh         (Item 9)
10. medium/ethereum/abi-encode.sh          (Item 10)
11. medium/solana/pda-derive.sh            (Item 11)
12. medium/solana/spl-token.sh             (Item 12)
13. medium/solana/versioned-tx.sh          (Item 13)
14. medium/solana/ed25519-verify.sh        (Item 14)
15. medium/README.md                       (Item 15)
16. medium/bitcoin/README.md               (Item 16)
17. medium/ethereum/README.md              (Item 17)
18. medium/solana/README.md                (Item 18)
```

Items 1-5, 6-10, and 11-14 are independent of each other across chains; within each chain, files do not depend on each other (each script is standalone). Items 15-18 depend on all scripts being done first (they reference the final filenames).

---

## Environment facts (confirmed by exploration)

| Tool | Version | Available |
|---|---|---|
| Python 3 | 3.14.10 | ✓ |
| OpenSSL | 3.6.5 | ✓ |
| pycryptodome | installed | ✓ — `from Cryptodome.Hash import keccak` works |
| base58 | installed | ✓ — `base58.b58encode_check()` available |
| xxd | 2026-06-16 | ✓ |
| bc | system | ✓ |
| keccak_256 in hashlib | — | ✗ (use pycryptodome) |
| hashlib.sha3_256 | — | ✓ (but ≠ keccak256) |
| hashlib.scrypt | — | likely ✓ (OpenSSL 3 includes scrypt) |
| Node.js | — | ✗ — do not use |
| solana CLI | — | ✗ — do not use |
| base58 (pure Python) | — | ✓ via `import base58` |

The pycryptodome package IS already available (the existing `eth-address.sh` and `eth-sign.sh` already use it), so keccak256 is available without fallback for all Ethereum scripts. No "if pycryptodome else sha3_256" branching is needed in the medium lab.
