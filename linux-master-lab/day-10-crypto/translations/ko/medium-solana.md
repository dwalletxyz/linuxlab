# Solana — 중급 랩 학습 가이드

> **출처:** Solana Documentation — https://solana.com/docs (PDAs, SPL Token, Versioned Transactions, Ed25519 Program)

이 가이드는 Solana의 암호학 프리미티브를 다룹니다: Program Derived Addresses, SPL Token Mint 바이너리 레이아웃, 버전(v0) 트랜잭션 구축, 그리고 네이티브 precompile 레이아웃의 Ed25519 서명. 모두 랩 실행의 실제 바이트와 함께.

---

## 파일과 문서 맵

| 파일 | 설명 | 문서 참조 |
|------|-------------|---------------|
| `pda-derive.sh` | SHA256(seeds ‖ bump ‖ program_id ‖ "ProgramDerivedAddress"), bump 탐색, 곡선-밖 검사 | Solana Docs — Program Derived Addresses |
| `spl-token.sh` | Mint 계정 Borsh 레이아웃 (82바이트), COption, struct pack/unpack, ATA 개념 | Solana Docs — SPL Token Program |
| `versioned-tx.sh` | v0 메시지 구축: 버전 접두사, compact-u16, 헤더, 계정, 인스트럭션, ALTs | Solana Docs — Versioned Transactions |
| `ed25519-verify.sh` | openssl로 Ed25519 서명+검증, 변조 테스트, Ed25519Program 인스트럭션 데이터 레이아웃 | Solana Docs — Ed25519 Program |

```bash
# Run in this order — simplest first
bash solana/ed25519-verify.sh   # core Ed25519 sign/verify
bash solana/pda-derive.sh       # the off-curve search loop
bash solana/spl-token.sh        # binary account layout
bash solana/versioned-tx.sh     # full v0 transaction assembly
```

사전 준비: `openssl` 3.x (`genpkey`의 Ed25519 지원), `python3` 3.10+, 바이너리 레이아웃 작업에는 표준 라이브러리 `struct`/`hashlib`만.

---

## Ed25519 서명

모든 Solana 지갑 키페어는 **Ed25519** 키 쌍입니다. GF(2²⁵⁵−19) 위의 Twisted Edwards 곡선이며, 결정적 서명 — nonce가 키 + 메시지에서(내부적으로 SHA-512) 도출되므로 같은 키와 메시지는 항상 같은 서명을 냅니다. 안전한 랜덤 `k`가 필요한 secp256k1 ECDSA와 다릅니다.

`ed25519-verify.sh` 실행에서:

```
Public key (32 bytes): 14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message: 'Authorize transfer of 50 SOL'

Signature (64 bytes):
587d6d58feaf2460f095e91b428decc9ea2759b1075f2e4f5a96b2bed8cea590
3bea188a0f7426ffa8e33ef3caf9b36bfcd7ed5f5ee537cdfa30641a4bf9b109

✅ Verified
Tampered message → ❌ verification fails (one bit is enough)
```

openssl의 특이점: Ed25519는 `pkeyutl -sign -rawin`으로 서명해야 합니다. `-rawin` 없으면 openssl이 입력을 미리 해싱하고, Ed25519는 이미 메시지를 내부에서 해싱합니다 — 미리 해싱된 서명은 그냥 틀립니다.

```bash
# Generate and use an Ed25519 keypair
openssl genpkey -algorithm ed25519 -out ed-priv.pem
openssl pkey -in ed-priv.pem -pubout -out ed-pub.pem

# Sign raw message bytes (no pre-hash)
openssl pkeyutl -sign -inkey ed-priv.pem -rawin -in msg.txt -out sig.bin
openssl pkeyutl -verify -pubin -inkey ed-pub.pem -rawin -in msg.txt -sigfile sig.bin
```

### Ed25519Program 인스트럭션 데이터 레이아웃

Solana의 `Ed25519SigVerify111...111` 프로그램은 **네이티브 precompile**입니다 — BPF 바이트코드가 아니라 Solana 런타임(Rust)에서 돌므로 서명 검증에 BPF 컴퓨트를 쓰지 않습니다. 인스트럭션 데이터는 16바이트 헤더 뒤에(또는 그것을 가리키며) 서명, 공개 키, 메시지가 옵니다:

```
Header (16 bytes): 01ff1000ffff5000ffff70001c00ffff
Signature (64 B):  587d6d58feaf2460f095e91b428decc9...
Pubkey  (32 B):    14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message (28 B):     417574686f72697a65207472616e73666572206f6620353020534f4c
Total: 140 bytes
```

헤더 필드:

| 필드 | 데모 값 | 의미 |
|-------|-----------|---------|
| num_signatures | 1 | 검증할 서명 수 |
| padding | 0xff | 미사용 |
| sig_offset | 16 | 서명은 헤더 바로 뒤 |
| sig_ix_index | 0xffff | 데이터는 **이** 인스트럭션 안에 |
| pubkey_offset | 80 | 헤더(16) + 서명(64) 뒤 |
| pubkey_ix_index | 0xffff | 이 인스트럭션 |
| msg_offset | 112 | 헤더 + 서명 + 공개 키 뒤 |
| msg_size | 28 | 메시지 길이 |
| msg_ix_index | 0xffff | 이 인스트럭션 |

ix 인덱스로서의 `0xffff`는 "이 같은 인스트럭션 안"을 뜻하고, 다른 인덱스는 다른 인스트럭션의 데이터를 가리킵니다. 이것이 한 트랜잭션에서 여러 서명을 일괄 검증하는 방식입니다. 하나라도 실패하면 전체 트랜잭션이 실패합니다.

---

## Program Derived Addresses (PDA)

PDA는 **개인 키가 없는** 결정적 계정 주소입니다. 의도적으로 곡선 밖의 점이어서 어떤 Ed25519 서명도 그것을 승인할 수 없습니다. 소유 프로그램만이 원래 시드로 `invoke_signed`를 통해 대신 행동할 수 있습니다.

```
PDA = SHA256(seed_1 ‖ seed_2 ‖ ... ‖ bump ‖ program_id ‖ b"ProgramDerivedAddress")
```

**bump seed** 탐색은 255에서 시작해 해시가 유효한 Ed25519 점이 아닐 때까지 줄입니다:

```
bump=255: 7f805b9ddcfbb223348de2a0876ef58f...  on_curve=False
✅ Off-curve point found at bump=255 (typical — 1–2 tries)

PDA: 7f805b9ddcfbb223348de2a0876ef58f80f4e0caf5acc71fa0d78fb0b854ee97
```

bump는 저장되어 재사용됩니다 — 런타임에 재탐색 없음. 랩의 곡선 검사는 시연용 근사이며, 프로덕션 Solana는 `curve25519-dalek`의 `CompressedEdwardsY::decompress()`를 완전한 곡선-밖 검사에 씁니다.

### Associated Token Accounts (ATA)

ATA는 (지갑, mint) 쌍의 정규 토큰 계정으로, ATA 프로그램이 다음 시드로 도출한 PDA입니다:

```
seeds = [ wallet_address (32 B), token_program_id (32 B), mint_address (32 B) ]
pda   = find_program_address(seeds, ata_program_id)
```

따라서 모든 지갑은 토큰 종류당 정확히 하나의 정규 계정을 갖습니다 — 보내는 쪽이 "어떤 계정을 써?"라고 물을 필요가 없습니다.

---

## SPL Token Mint 계정 레이아웃

Solana 계정 데이터는 **Borsh**로 직렬화된 원시 바이너리입니다. 토큰 생태계에는 세 계정 종류가 있습니다: Mint(토큰을 기술), Token(소유자별 잔액), 지갑(SOL을 보유하는 시스템 계정).

Mint 계정은 정확히 **82바이트**입니다:

| 오프셋 | 바이트 | 필드 | 비고 |
|--------|-------|-------|-------|
| 0 | 4 | mint_authority 태그 | COption: `01000000` = Some, `00000000` = None |
| 4 | 32 | mint_authority 공개 키 | ed25519 공개 키, None이면 0 |
| 36 | 8 | supply | u64 리틀 엔디언 |
| 44 | 1 | decimals | u8 (6 = USDC류) |
| 45 | 1 | is_initialized | bool |
| 46 | 4 | freeze_authority 태그 | COption 판별자 |
| 50 | 32 | freeze_authority 공개 키 | None이면 0 |

**COption**은 1바이트 Rust `Option` 태그가 아니라 4바이트 u32 Borsh 판별자를 씀에 유의하세요.

`spl-token.sh` 실행에서 (mint authority `4906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9`, supply 1,000,000,000,000 원시 단위, decimals 6):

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

역직렬화: supply는 원시 단위입니다. 사람이 읽는 양은 10^decimals로 나눕니다(1,000,000,000,000 / 10⁶ = 1,000,000.00 토큰). 토큰 계정(지갑별 잔액 종류)은 165바이트입니다.

---

## 버전 트랜잭션 (v0)과 compact-u16

Solana에는 두 메시지 형식이 있습니다. **레거시** 메시지는 3바이트 헤더로 바로 시작합니다. **버전** 메시지는 `0x80 | version`으로 시작하므로 v0 메시지는 바이트 `0x80`으로 시작합니다. 버전 0은 끝에 Address Lookup Table(ALT) 목록을 추가합니다.

```
0x80 = 1000 0000 → high bit: versioned; low 7 bits: version 0
```

### compact-u16

배열 길이를 위한 Solana의 가변 길이 정수:

| 값 | 인코딩 |
|-------|----------|
| 0 | `00` |
| 127 | `7f` |
| 128 | `8001` |
| 255 | `ff01` |
| 300 | `ac02` |

0–127은 1바이트. 128–16383은 2바이트(연속 비트 포함). 대부분의 목록이 짧아 일반적인 경우 1바이트를 절약합니다.

### v0 메시지 조립

`versioned-tx.sh`에서 — 1-서명, 2-계정, 1-인스트럭션 메시지:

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

첫 인스트럭션 바이트는 메시지의 계정 배열에 대한 **프로그램 id 인덱스**이고, 이어 compact-u16 계정-인덱스 목록, compact-u16 데이터 길이 + 데이터가 옵니다. 블록해시는 최근 약 150 블록에서 옵니다. 시간 안에 포함되지 않으면 트랜잭션은 (대략 90초 후) 만료됩니다.

**Address Lookup Tables**: 32바이트 테이블 주소 하나가 최대 256 계정을 대신하므로, 큰 DeFi 트랜잭션이 1232바이트 UDP 패킷 크기 한도를 넘지 않고 많은 프로토콜 계정을 참조할 수 있습니다.

```
First byte of the assembled transaction: 0x80
✅ Verified: versioned message, v0
```

---

## Ethereum vs Solana 접근법

| 관심사 | Ethereum | Solana |
|---------|----------|--------|
| 서명 알고리즘 | secp256k1 / ECDSA | Ed25519 / EdDSA |
| 결정적 서명 | 불가 (안전한 랜덤 k 필요) | 가능 (nonce는 키+메시지에서) |
| 프로그램 소유 계정 | 컨트랙트의 스토리지 매핑 | PDA (곡선 밖 도출 주소) |
| 토큰 표준 | ERC-20 (컨트랙트 코드) | SPL Token (네이티브 프로그램, 바이너리 상태) |
| tx 직렬화 | RLP | Borsh + compact-u16 |
| 서명 검증 | EVM의 ecrecover | Ed25519 precompile, 네이티브 |

---

## 핵심 요점

- PDA는 구조상 곡선 밖: `SHA256(seeds ‖ bump ‖ program_id ‖ "ProgramDerivedAddress")`, bump는 255부터 아래로 탐색.
- 프로그램은 저장된 bump seed와 `invoke_signed`로 PDA를 승인. PDA에는 개인 키가 없음.
- ATA는 모든 (지갑, mint) 쌍에 하나의 정규 토큰 계정을 부여.
- Mint 계정은 고정 82바이트 Borsh blob. COption은 4바이트 판별자. supply는 10^decimals 분의 원시 단위.
- v0 = 첫 바이트 `0x80`. compact-u16은 0–127을 1바이트로.
- ALT는 하나의 32바이트 참조 뒤에 최대 256 계정을 담아 메시지를 1232바이트 이하로 유지.
- Ed25519는 결정적. openssl에는 `-rawin` 필요. Ed25519Program precompile은 오프셋으로 검증하며 `0xffff`는 "이 인스트럭션"을 의미.

---

## 참고 자료

- Solana Docs — https://solana.com/docs (Program Derived Addresses, SPL Token, Versioned Transactions, Ed25519 Program)
- SPL Token Program 소스 — https://github.com/solana-labs/solana-program-library
- Borsh 명세 — https://borsh.io
- RFC 8032 — Ed25519 (Edwards-Curve Digital Signature Algorithm)
