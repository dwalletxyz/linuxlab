# Ethereum — 중급 랩 학습 가이드

> **출처:** Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5 (Keys, Addresses, Digital Signatures), Ch. 8 (Smart Contracts), Appendix B (RLP Encoding)

이 가이드는 keystore 생성, RLP와 트랜잭션 인코딩, EIP-712 타입 서명, ABI calldata를 랩 실행의 실제 hex와 함께 다룹니다.

---

## 파일과 장 맵

| 파일 | 설명 | 책 장 |
|------|-------------|-------------|
| `keystore.sh` | secp256k1 키 → keccak256 → EIP-55 주소 → scrypt KDF → keystore JSON | Ch. 5 — Keys, Addresses |
| `rlp-encode.sh` | Python에서 RLP 인코딩 규칙, 완전한 레거시 tx 인코딩, 서명 해시 | Appendix B — RLP Encoding |
| `tx-structure.md` | 레거시 vs EIP-1559 tx 필드, v 공식, ecrecover, 타입 봉투 | Ch. 5 — Digital Signatures |
| `eip712-sign.sh` | EIP-712 typeHash, domainSeparator, hashStruct, 0x1901 접두사, 서명 | Ch. 5 — EIP-712 Typed Data |
| `abi-encode.sh` | 함수 셀렉터, 정적 ABI 인코딩, 동적 (string) head/tail | Ch. 8 — Smart Contracts |

```bash
bash ethereum/keystore.sh      # keypair + keystore JSON structure
bash ethereum/rlp-encode.sh    # legacy transaction RLP encoding
bash ethereum/eip712-sign.sh   # build and sign a typed-data hash
bash ethereum/abi-encode.sh     # ERC-20 transfer() calldata
```

---

## keccak256 — 올바른 해시

Ethereum은 **keccak256**을 씁니다. NIST가 다른 도메인-분리 패딩으로 SHA-3를 확정하기 전의 원래 Keccak 제출본입니다. Python의 `hashlib.sha3_256`은 SHA3-256이며 같은 입력에 **다른 출력**을 냅니다. 랩은 `pycryptodome`을 씁니다:

```python
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(data)
k.digest()
```

`sha3_256`으로 계산한 주소나 셀렉터는 그냥 틀립니다.

---

## 주소 도출과 EIP-55

1. secp256k1 개인 키(32바이트) 생성.
2. **비압축** 공개 키(65바이트) 도출, `04` 접두사 제거 → 64바이트 원시 (x, y).
3. `keccak256(pubkey)` → **마지막 20바이트** = 원시 주소.
4. EIP-55 혼합-대소문자 체크섬 적용.

`keystore.sh` 실행에서:

```
Private key: d84a19f388711e7339dba56dbc80c7da9591ac0ffef0e65ee5f46d0e8703865b
Pubkey x:    513a56ebeecba85fa28d3fe61b2f6609bcf7cad2178b15ccbffc9cc9edd39e25
Pubkey y:    87d6ce1ef81108d9dd4e80c19667d4325d9ec19cfe7ca1f23ca73a4366b33cff
keccak256(pubkey): de99349acd6c0664d0ecd3b78a59ba3c311de0d4cddbc6f8f034541dc0801f16
Raw address:       8a59ba3c311de0d4cddbc6f8f034541dc0801f16
EIP-55:            0x8A59ba3c311DE0d4CddbC6F8F034541DC0801f16
```

**EIP-55 규칙:** 주소를 소문자로 바꾸고 `keccak256(소문자_hex_문자열)`을 계산한 뒤, 해당 해시 니블이 ≥ 8인 각 hex 글자를 대문자로. 이렇게 체크섬이 글자 대소문자에 새겨집니다 — 체크섬 주소의 오타는 해시 검사에서 실패합니다.

---

## Keystore (Web3 Secret Storage v3)

keystore 파일은 개인 키를 AES-128-CTR로 암호화하며, 암호화 키는 **scrypt**로 비밀번호에서 늘어납니다:

```
derived_key = scrypt(password, salt, n, r, p, dklen=32)
cipher_key  = derived_key[0:16]
MAC         = keccak256(derived_key[16:32] || ciphertext)
```

랩에서 (속도를 위해 n=1024; 프로덕션은 n=262144):

```json
{
  "version": 3,
  "id": "6016a308-97a8-4a7c-a196-f9dc8da5b7a3",
  "address": "8A59ba3c311DE0d4CddbC6F8F034541DC0801f16",
  "crypto": {
    "cipher": "aes-128-ctr",
    "cipherparams": { "iv": "420e7b32ef5735cde6f8d54ba1210242" },
    "ciphertext": "c7921e12a1096923f954e5f76a65763268f184082ea63c4d9aaf8482b8cce749",
    "kdf": "scrypt",
    "kdfparams": { "dklen": 32, "n": 1024, "r": 8, "p": 1,
      "salt": "d604ad8e7b9b683412b730db957793847fe838808231515b89fc29028936c219" },
    "mac": "49baaec78700738abf72c0f78675eab43ec4058c9bfbce256979baae149d148e"
  }
}
```

데모는 **변조 테스트**로 끝납니다: 암호문 1바이트를 뒤집으면 MAC 검사가 실패합니다. MAC이 없다면 잘못된 개인 키가 조용히 복호화될 것입니다. MAC이 무결성 계층, scrypt가 무차별 대입 비용 계층입니다.

---

## RLP 인코딩

RLP(Recursive Length Prefix)는 Ethereum의 보편 직렬화입니다. 트랜잭션, 블록, 상태 트라이 노드, 영수증, devp2p 메시지가 모두 씁니다. 딱 두 타입, 바이트 문자열과 리스트가 있으며 타입 태그는 첫 바이트에 박혀 있습니다:

| 규칙 | 입력 | 출력 |
|------|-------|--------|
| 1 | 단일 바이트 0x00–0x7f | 자기 자신 (`0x01` → `01`) |
| 2 | 0–55바이트 문자열 | `0x80+len` + 데이터 (`'dog'` → `83646f67`) |
| 3 | 55바이트 초과 문자열 | `0xb7+len_of_len` + len + 데이터 |
| 4 | 페이로드 ≤ 55바이트 리스트 | `0xc0+total_len` + items |
| 5 | 페이로드 > 55바이트 리스트 | `0xf7+len_of_len` + len + items |

정수는 선행 0을 제거한 빅엔디언 최소 바이트이며, **정수 0은 빈 문자열 `0x80`로 인코딩되지 `0x00`이 아닙니다.**

### 완전한 레거시 트랜잭션 인코딩 (EIP-155, chainId = 1)

필드: nonce=0, gasPrice=20 Gwei, gasLimit=21000, to=`d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`, value=1 ETH, data 빈. EIP-155는 해싱 전 `[chainId, 0, 0]`을 덧붙입니다:

```
RLP encoded tx (45 bytes):
ec808504a817c80082520894d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c880de0b6b3a764000080018080

First byte 0xec = 0xc0 + 0x2c → short list, payload 44 bytes
Signing hash = keccak256(RLP tx):
45b62aaa50b56f800f4701f9fc62b1daea3c70b61e69abc906f8fb6e05e9888c
```

---

## `v` 필드와 EIP-155 리플레이 방지

ECDSA 복원은 0 또는 1의 `recovery_id`를 냅니다. EIP-155 이전:

```
v = 27 + recovery_id          → 27 or 28
```

같은 서명된 트랜잭션이 어떤 포크에서든 재생될 수 있었습니다. EIP-155(Spurious Dragon, 2016년 10월)는 chain ID를 `v`에 접습니다:

```
v = chainId × 2 + 35 + recovery_id
```

| 체인 | chainId | recovery_id 0 | recovery_id 1 |
|-------|---------|--------------|---------------|
| 메인넷 | 1 | v = 37 | v = 38 |
| Goerli | 5 | v = 45 | v = 46 |

메인넷 트랜잭션(v=37/38)은 BSC(chainId 56)에서 무효입니다. 복원이 다른 발신자를 내거나 완전히 실패하기 때문입니다.

### ecrecover — 발신자의 출처

트랜잭션은 발신자의 공개 키를 **담지 않습니다**. 노드가 계산합니다:

1. `v`에서 `recovery_id` 추출.
2. secp256k1 위 `(r, s, hash)`에서 공개 키 복원.
3. `keccak256(pubkey)` → 마지막 20바이트 = 발신자 주소.

키를 심는 것보다 트랜잭션당 약 33바이트를 절약합니다.

---

## EIP-1559 (Type 2)와 EIP-2718

EIP-1559(London 하드포크, 2021년 8월)는 `gasPrice`를 다음으로 대체합니다:

| 필드 | 설명 |
|-------|-------------|
| `chainId` | 명시적, 더 이상 `v`에 인코딩되지 않음 |
| `maxPriorityFeePerGas` | 채굴자에게 가는 팁 |
| `maxFeePerGas` | 가스당 총 수수료 상한 |
| `accessList` | 미리 데운 `[address, [storageKeys]]` 항목 |

```
effective_fee = min(maxFeePerGas, baseFee + maxPriorityFeePerGas)
```

`baseFee`는 소각됩니다. priority fee만 채굴자에게 닿습니다. type-2 트랜잭션의 `v`는 그냥 0 또는 1입니다(recovery_id, chain 인코딩 없음).

**EIP-2718**은 모든 것을 타입 봉투로 감쌉니다:

```
typed_tx = type_byte || rlp(fields)

Legacy  — no prefix (starts 0xc0–0xff, an RLP list byte)
Type 1  — 0x01 (EIP-2930, access list)
Type 2  — 0x02 (EIP-1559)
```

### 서명 작업 예제

chainId 1, nonce 5, gasPrice 20 Gwei, gasLimit 21000, to `0xd3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`, value 1 ETH:

```
Step 1  signing_hash = keccak256(rlp([nonce, gasPrice, gasLimit,
                                       to, value, data, chainId, 0, 0]))
Step 2  (r, s, rec_id) = secp256k1_sign(signing_hash, privkey)
        v = 1 × 2 + 35 + rec_id  →  37 or 38
Step 3  raw_tx = rlp([nonce, gasPrice, gasLimit, to, value, data, v, r, s])
        tx_hash = keccak256(raw_tx)      ← the block-explorer hash
```

---

## EIP-712 타입 데이터 서명

EIP-712로 지갑은 불투명한 해시 대신 구조화된 데이터("Transfer to: 0xd3cd... Amount: 1 ETH")를 표시할 수 있습니다. 세 겹의 분리:

- **typeHash** — 구조체 스키마에 커밋(타입 혼동 방지).
- **domainSeparator** — dApp 이름 + chainId에 커밋(앱 간 서명 재생 방지).
- **`0x1901` 접두사** — EIP-191 바이트 `0x19` + `0x01`, 서명된 바이트가 유효한 RLP 트랜잭션이 되는 것을 방지.

`eip712-sign.sh` 실행에서 (도메인 `LabDApp`, chainId 1):

```
typeHash(Transfer(address to,uint256 amount)):
    c078646723bf20f8e2b15448254992f091e1224e4a97df3afabb94146bc40314
typeHash(EIP712Domain(string name,uint256 chainId)):
    cc85e4a69ca54da41cc4383bb845cbd1e15ef8a13557a6bed09b8bea2a0d92ff

domainSeparator: ef575a0232bc119f312b385df119f99e012a88235b6ade958d5a8ef79e2e6512
hashStruct:      0ea866c9cdd0ea32c13844b5d29c904f8e511d69be80b6648aed68726a88fbb7
final hash = keccak256(0x1901 || domainSeparator || hashStruct):
             900f8edcb47ccd2e4b3751965eb7b632f2707999e42a192c3ab566078f07ebb2
```

지갑은 32바이트 최종 해시를 **직접** 서명합니다. openssl에서는 `pkeyutl -sign -rawin`이고 `dgst -sha256 -sign`이 아닙니다. 후자는 미리 해싱하여 무효한 서명을 냅니다. 랩은 마지막에 원시 해시에 대해 서명을 검증합니다.

---

## ABI 인코딩

ABI는 컨트랙트의 바이너리 호출 규약입니다. calldata는 `[4바이트 셀렉터][인코딩된 인자]`이며, 셀렉터는 `keccak256(정규 시그니처)`의 첫 4바이트입니다.

### 정적: transfer(address,uint256)

```
keccak256("transfer(address,uint256)"):
    a9059cbb2ab09eb219583f4a59a5d0623ade346d962bcd4e46b11da047c9049b
selector: a9059cbb            ← the well-known ERC-20 transfer selector

arg1 address ab8483f64d9c6d1ecf9b849ae677dd3315835cb2 (left-padded to 32)
    000000000000000000000000ab8483f64d9c6d1ecf9b849ae677dd3315835cb2
arg2 uint256 1000 × 10^18
    00000000000000000000000000000000000000000000003635c9adc5dea00000

calldata (68 bytes = 4 + 32 + 32):
a9059cbb000000000000000000000000ab8483f64d9c6d1ecf9b849ae677dd3315835cb2
00000000000000000000000000000000000000000000003635c9adc5dea00000
```

### 동적: setMessage(string)

동적 타입(string, bytes, 배열)은 head/tail 인코딩을 씁니다 — head의 32바이트 오프셋이 tail의 `length + data`를 가리킵니다:

```
selector:  368b8772
offset:    0000...0020   (32 — data starts right after the head)
length:    0000...000e   (14 bytes)
data:      48656c6c6f20457468657265756d  'Hello Ethereum' + zero padding
```

정적 타입은 항상 정확히 32바이트를 차지합니다. `address`는 **왼쪽** 제로 패딩입니다(바이트 문자열이 아니라 부호 없는 정수이기 때문).

---

## 핵심 요점

- keccak256 ≠ SHA3-256 — 패딩이 다름. pycryptodome의 keccak 사용.
- 주소 = keccak256(04 접두사 없는 비압축 공개 키)의 마지막 20바이트.
- EIP-55 체크섬은 글자 대소문자에 있고, 소문자 형태의 keccak256으로 검증.
- RLP는 문자열과 리스트뿐. 정수 0은 빈 문자열(0x80).
- EIP-155: `[chainId, 0, 0]`을 붙여 서명하고 `v`로 교체해 게시. `v = chainId × 2 + 35 + recovery_id`.
- ecrecover가 발신자를 재구성 — 공개 키는 온체인에 저장되지 않음.
- EIP-712 최종 해시 = `keccak256(0x1901 || domainSeparator || hashStruct)`, 원시로 서명.
- ABI: 셀렉터 + 32바이트 슬롯. 동적 타입은 offset+length+data.

---

## 참고 자료

- Mastering Ethereum, Antonopoulos & Wood — Ch. 5, 6, 8, Appendix B
- EIP-55, EIP-155, EIP-712, EIP-1559, EIP-2718 — https://eips.ethereum.org
- Web3 Secret Storage Definition (keystore v3) — https://github.com/ethereum/wiki
