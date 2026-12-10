# Bitcoin — 중급 랩 학습 가이드

> **출처:** Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5 (Wallets), Ch. 6 (Transactions), Ch. 7 (Advanced Transactions and Scripting), Ch. 9 (The Blockchain)

이 가이드는 중급 랩의 네 Bitcoin 스크립트와 UTXO 심화 자료를, 랩 실행이 만들어내는 실제 hex와 주소와 함께 다룹니다.

---

## 파일과 장 맵

| 파일 | 설명 | 책 장 |
|------|-------------|-------------|
| `bip39-mnemonic.sh` | BIP39 entropy → checksum → 11비트 분할 → 단어 인덱스 → PBKDF2 시드 | Ch. 5 — Mnemonic Code Words |
| `hd-wallet.sh` | HMAC-SHA512 마스터 키 도출, hardened vs 일반 자식 키, BIP44 경로 | Ch. 5 — HD Wallets (BIP-32/BIP-44) |
| `script-types.sh` | P2PKH (1...), P2SH (3...), P2WPKH (bc1q...) 주소 구축 | Ch. 7 — Advanced Transactions and Scripting |
| `merkle-tree.sh` | double-SHA256 Merkle 트리, 복제-리프 규칙, SPV 증명 개념 | Ch. 9 — The Blockchain (Merkle Trees) |
| `utxo-model.md` | UTXO 심화: 입력, 출력, 수수료, 잔돈, Ethereum 계정과의 비교 | Ch. 6 — Transactions |

```bash
# Run in this order — bip39 produces the seed hd-wallet consumes
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh
```

---

## BIP39 니모닉 생성

BIP39 니모닉은 지갑 시드의 사람이 읽을 수 있는 백업입니다. 파이프라인:

1. 128비트 entropy 생성 (16 랜덤 바이트 → 12 단어; 256비트 → 24 단어).
2. `SHA256(entropy)`를 계산하고 첫 `ENT/32`비트(128비트 entropy면 4비트)를 체크섬으로 사용.
3. entropy 비트 + 체크섬 비트 연결 → 132비트.
4. 11비트 12그룹으로 분할; 각 11비트 그룹은 2048단어 BIP39 단어집의 인덱스(0–2047).
5. 니모닉을 `PBKDF2-HMAC-SHA512(mnemonic, passphrase, 2048 iterations)`로 512비트 시드로 늘림.

`bip39-mnemonic.sh` 실행 결과에서:

```
Entropy (hex, 128 bits):  43cdeea6e5dc45c8be49c3d87f2316b7
SHA256(entropy):          1d814ce7eb701750672006d9318f565d...
Checksum (first 4 bits):  0001

Word  1: bits=01000011110  → index= 542
Word  2: bits=01101111011  → index= 891
Word  3: bits=10101001101  → index=1357
...12 words total (each word encodes 11 bits of the 132)
```

스크립트가 검증하는 공식 BIP39 테스트 벡터:

```
Mnemonic: abandon abandon abandon abandon abandon abandon
          abandon abandon abandon abandon abandon about
Password: (empty)
PBKDF2-SHA512 seed (64 bytes):
5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc1
9a5ac40b389cd370d086206dec8aa6c43daea6690f20ad3d8d48b2d2ce9e38e4
```

4 체크섬 비트는 entropy의 약 1/33을 차지하므로, 잘못 입력한 단어는 복원 시 높은 확률로 감지됩니다. 패스프레이즈("25번째 단어"라고도 불림)는 니모닉과 함께 적어두지 않는 두 번째 비밀을 추가합니다.

---

## BIP32 HD 지갑 도출

하나의 64바이트 시드가 전체 키 쌍 트리를 생성합니다. 핵심 프리미티브는 HMAC-SHA512입니다:

```
I = HMAC-SHA512(key = chain_code, data = parent_key_material || index)
IL (left 32 bytes) = child private key
IR (right 32 bytes) = child chain code
```

마스터 키는 고정 HMAC 키로 부트스트랩됩니다:

```
I = HMAC-SHA512(key = 'Bitcoin seed', data = seed)
```

`hd-wallet.sh`에서, 위 BIP39 테스트 벡터 시드 사용:

```
Master private key (IL): ce200fc53474d209adbba6b9b4696a2bc3fb507bfb97ab8f7422aaff29ef459c
Master chain code (IR):  69174b4beb0ad18a6e9eed6c8fcb0f97689fde5262741d2726653e8dfa63a323
Compressed pubkey:       0208456cb247fa452d3e5d5264dfb77802049d23b52ea6c230e932f19e88c8a4c8
hash160(pubkey):         31295dee8f890dad76dfc347ede49002aa6b4c1e
```

### Hardened vs 일반 도출

| 도출 | 인덱스 범위 | HMAC 데이터 | 부모 공개 키에서 도출 가능? |
|---|---|---|---|
| 일반 | 0 … 2³¹−1 | `pubkey (33 bytes) || index` | 가능 |
| Hardened | 2³¹ … 2³²−1 | `0x00 || privkey (32 bytes) || index` | 불가능 |

`0x00` 접두사는 32바이트 개인 키를 압축 공개 키의 33바이트 폭으로 패딩하여 두 데이터 형식을 모호하지 않게 합니다. Hardened 키는 부모를 보호합니다: 유출된 확장 공개 키(pubkey + chain code)는 일반 자식을 도출할 수 있지만 hardened는 아니므로, 트리의 보안 경계는 hardened 레벨에 놓입니다.

### BIP44 경로

```
m / purpose' / coin_type' / account' / change / address_index
m / 44'      / 0'         / 0'       / 0      / 0
```

- `44'` — BIP44 purpose
- `0'` — 코인 유형 0 = Bitcoin 메인넷
- `0'` — 계정 0
- `0` — change: 0 = 수령 주소, 1 = 잔돈 주소
- `0` — 주소 인덱스 0

Electrum, Ledger, Trezor 같은 지갑은 이 경로를 결정적으로 재생하여 시드에서 전체 지갑을 복원합니다.

---

## 스크립트 유형: P2PKH, P2SH, P2WPKH

Bitcoin의 Script는 스택 기반이며 의도적으로 비-튜링-완전한 언어입니다. 잠금 스크립트(`scriptPubKey`)는 지출 조건에 커밋하고, 잠금 해제 스크립트(`scriptSig`/witness)가 그것을 만족시킵니다.

`script-types.sh` 실행에서, 모두 하나의 키페어에서:

```
Compressed public key: 024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf54
```

### P2PKH — Pay to Public Key Hash

```
scriptPubKey = OP_DUP OP_HASH160 <hash160(pubkey)> OP_EQUALVERIFY OP_CHECKSIG
hex: 76a914d2ebe57d8bc5fe5751c45babb3d535fe26116f8288ac

hash160 = RIPEMD160(SHA256(pubkey)) = d2ebe57d8bc5fe5751c45babb3d535fe26116f82
Address = Base58Check(0x00 || hash160) = 1LEFVf6gvK84YeuBAxDdGtgFR6gozxxXZ3
```

버전 바이트 `0x00`이 선행 `1`을 만듭니다.

### P2SH — Pay to Script Hash (BIP16)

P2SH는 *redeem 스크립트의 해시*에 커밋하고 조건을 지출 시점까지 숨깁니다(멀티시그가 대표적 사용 예):

```
Redeem script (1-of-1 multisig):
5121024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf5451ae
  OP_1 (0x51) <pubkey> OP_1 (0x51) OP_CHECKMULTISIG (0xae)

hash160(redeemScript) = a6b3de95d8e2620425c1a51fc210932176b8147d
scriptPubKey: a914a6b3de95d8e2620425c1a51fc210932176b8147d87
Address = Base58Check(0x05 || hash160) = 3GtTZwLrVTggntUsZWbzRPCj3txSui7Mm1
```

버전 바이트 `0x05`가 선행 `3`을 만듭니다.

### P2WPKH — Pay to Witness Public Key Hash (SegWit, BIP141)

```
scriptPubKey = OP_0 <20-byte witness program>
hex: 0014d2ebe57d8bc5fe5751c45babb3d535fe26116f82
```

`0x00`은 witness 버전, `0x14`는 20바이트 hash160을 푸시합니다. Bech32 인코딩(BIP173)은 5비트 그룹 변환과 `bc` human-readable 파트에 대한 BCH 체크섬으로 이것을 `bc1q...` 주소로 바꿉니다. SegWit는 서명 데이터를 별도 witness 필드로 옮겨 트랜잭션 가변성을 고치고 weight 계산에서 witness 바이트를 할인합니다(아래 UTXO 절 참조).

---

## Merkle 트리와 SPV 증명

모든 블록 헤더는 전체 트랜잭션에 커밋하는 32바이트 Merkle 루트를 담습니다. 각 내부 노드는:

```
node = SHA256(SHA256(left || right))
```

**홀수 레벨 규칙:** 레벨의 노드 수가 홀수이면 마지막 노드가 복제됩니다. 이 Satoshi 클라이언트 규칙이 CVE-2012-2459(Merkle 트리 가변성)의 원인이었으므로, SPV 클라이언트는 TXID 유일성도 검증해야 합니다.

`merkle-tree.sh`에서 (5 리프, 복제 이벤트 2회):

```
Level 1: b848364e57d18acd...  94f482e7a33133b6...  1a8d7b67833ca467...
Level 2: 7ed712814b3876463ae3a583777f2b7cd17fd8f8838e73eb5c81b5ff1ca37a9d
         fe766c04d834cd050976f729154cd64d0886910520382a7fd96844ebfcfe0297
MERKLE ROOT: dd37c8850d658b39db71aa00d1e8354c952c6070aebfcdc46d095de074bf9c73
```

TXID 2의 SPV 증명은 3개의 형제 해시만 필요합니다 — `O(log2 N)`, 4096-트랜잭션 블록에서 약 12개 해시. SPV 클라이언트(BIP37, BIP157/158의 블록 필터)는 블록을 다운로드하지 않고 80바이트 블록 헤더의 Merkle 루트에 대해 트랜잭션 포함을 검증합니다.

---

## UTXO 모델 — 작업 예제

> Mastering Bitcoin Ch. 6. 전체 내용은 `medium/bitcoin/utxo-model.md`.

Bitcoin에는 계정도 잔액도 없고 미사용 트랜잭션 출력(UTXO)만 있습니다. 각 UTXO는 스크립트에 잠긴 분할 불가능한 satoshi 덩어리입니다. 지갑 잔액은 자기 키가 쓸 수 있는 UTXO의 합입니다.

### 3-입력, 2-출력 트랜잭션

Alice가 소유한 세 UTXO에서 0.75 BTC를 Bob에게 보냅니다:

| UTXO | txid | vout | 금액 (satoshis) |
|------|------|------|------------------|
| A | `aa1234...` | 0 | 30,000,000 (0.30 BTC) |
| B | `bb5678...` | 1 | 25,000,000 (0.25 BTC) |
| C | `cc9abc...` | 0 | 22,000,000 (0.22 BTC) |
| **총 입력** | | | **77,000,000 (0.77 BTC)** |

| 출력 | 수신자 | 금액 (satoshis) |
|--------|-----------|------------------|
| 0 | Bob (지급) | 75,000,000 (0.75 BTC) |
| 1 | Alice (잔돈) | 1,800,000 (0.018 BTC) |
| **총 출력** | | **76,800,000 (0.768 BTC)** |

```
fee = sum(inputs) − sum(outputs)
fee = 77,000,000 − 76,800,000
fee = 200,000 satoshis (0.002 BTC)
```

수수료는 암시적입니다 — 원시 트랜잭션에 수수료 필드가 없습니다. 채굴자는 입력이 출력을 초과하는 만큼을 가져갑니다. 출력이 입력을 초과하면 트랜잭션은 무효입니다.

### 잔돈과 코인 선택

UTXO는 부분적으로 쓸 수 없으므로 Alice는 0.77 BTC 전체를 쓰고 0.018 BTC를 잔돈으로 새 HD 잔돈 주소에 자신에게 보냅니다. 지갑의 코인 선택은 수수료 크기(입력이 적음 = 작은 tx = 낮은 수수료)와 프라이버시(UTXO 결합은 한 소유자에게 공개적으로 연결됨) 사이의 트레이드오프입니다.

### Coinbase 성숙

블록의 첫 트랜잭션(coinbase)은 입력이 없고 블록 보조금(2024년 반감 후 3.125 BTC)과 모든 수수료를 발행합니다. 그 출력은 100 블록이 더 확정될 때까지 쓸 수 없어, 새로 발행된 코인의 리오그 관련 이중지출을 막습니다.

### UTXO vs 계정 모델

| 측면 | Bitcoin (UTXO) | Ethereum (계정) |
|--------|---------------|-------------------|
| 기본 단위 | 미사용 출력 | 계정 잔액 |
| 병렬성 | 쉬움 — UTXO는 독립 | 어려움 — 공유 상태 |
| 프라이버시 | 나음 — 여러 주소가 자연스러움 | 나쁨 — 한 주소 재사용 |
| 이중지출 방지 | UTXO는 한 번만 사용 | Nonce가 리플레이 방지 |
| 라이트 클라이언트 증명 | Merkle 포함 증명 | 상태 트라이 증명 |

### SegWit 트랜잭션 weight

BIP141(2017) 이후 크기는 바이트가 아닌 weight로 측정됩니다:

```
weight = base_size × 4 + witness_size × 1
```

단순한 P2WPKH 전송: base ~41바이트(weight 164) + witness ~107바이트(weight 107) = 271 vbytes, 레거시 P2PKH의 ~192바이트와 비교. witness 데이터는 ¼ weight로 계수되어, SegWit는 사용자의 실효 수수료를 낮추고 실효 블록 용량을 ~1.7–2 MB로 올렸습니다.

---

## 핵심 요점

- 128비트 entropy + 4 체크섬 비트 = 132비트 = 12 × 11비트 단어 인덱스.
- 리터럴 키 `'Bitcoin seed'`로 HMAC-SHA512가 BIP32 마스터 키를 부트스트랩; chain code가 단방향 조정값.
- Hardened(`i ≥ 2³¹`) 자식은 부모 공개 키에서 도출 불가; 일반 자식은 가능.
- P2PKH/P2SH/P2WPKH의 차이는 스크립트가 *무엇에* 커밋하느냐뿐: 공개 키 해시, redeem 스크립트 해시, 또는 witness 프로그램.
- Merkle 트리는 double-SHA256을 쓰고 홀수 레벨에서 마지막 노드를 복제.
- 수수료는 암시적: `fee = sum(inputs) − sum(outputs)`.
- SegWit에서 weight `= base × 4 + witness × 1`.

---

## 참고 자료

- Mastering Bitcoin, 3rd ed., Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- BIP-32, BIP-39, BIP-44 — https://github.com/bitcoin/bips
- BIP-141 (SegWit), BIP-173 (Bech32) — https://github.com/bitcoin/bips
- CVE-2012-2459 — Merkle 트리 가변성 배경
