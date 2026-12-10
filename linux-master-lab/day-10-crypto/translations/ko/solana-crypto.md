# ◎ Solana 암호화 스택

## 타원 곡선: Ed25519 (Curve25519)

Solana는 Bitcoin/Ethereum과 다른 곡선 패밀리인 **Ed25519**를 사용한다.

| 속성 | 값 |
|---|---|
| 곡선 | Curve25519의 Twisted Edwards 형식 |
| 체 | 255비트 소수: 2²⁵⁵ − 19 |
| 키 크기 | 개인 키 32바이트, 공개 키 32바이트 |
| 서명 크기 | 64바이트 |
| 알고리즘 | EdDSA |

secp256k1 대비 장점:
- **결정론적** — 랜덤 nonce 없음 (k 재사용 취약점 없음)
- **더 빠름** — 배치 검증 효율적
- **더 작음** — 64바이트 서명 vs DER ECDSA ~71바이트
- **타이밍 공격 저항성** (상수 시간 설계)

---

## 키 쌍 생성

```bash
# OpenSSL로 ed25519 키 쌍 생성
openssl genpkey -algorithm ed25519 -out sol-private.pem
openssl pkey -in sol-private.pem -pubout -out sol-public.pem

# Solana CLI 사용 시
solana-keygen new --outfile ~/solana-keypair.json
solana-keygen pubkey ~/solana-keypair.json
```

---

## Solana 주소 형식

Solana 주소는 Base58로 인코딩된 **32바이트 공개 키**다.

```
Ed25519 공개 키 (32바이트)
        ↓  Base58 인코딩
Solana 주소 (보통 43~44자)
```

Bitcoin(해시+체크섬)이나 Ethereum(keccak 뒷부분)과 달리, Solana 주소는 **공개 키 그 자체**다 (해시 과정 없음).

---

## Program Derived Addresses (PDA)

PDA는 **개인 키가 없는** 결정론적 주소로, 단독 서명 불가:

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
```

---

## Proof of History (PoH)

Solana의 고유한 합의 혁신 — SHA-256 기반 VDF(검증 가능 지연 함수):
```
hash_0 = SHA-256(초기값)
hash_1 = SHA-256(hash_0)
hash_2 = SHA-256(hash_1)
...
```
이벤트 간에 시간이 지났음을 증명한다. 생성은 순차적이지만 검증은 병렬로 가능하다.

---

## 비교: BTC vs ETH vs SOL

| 기능 | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| 곡선 | secp256k1 | secp256k1 | Ed25519 |
| 서명 | ECDSA | ECDSA | EdDSA |
| 주소 해시 | SHA-256 + RIPEMD-160 | keccak-256 | 없음 |
| 인코딩 | Base58Check | Hex (0x) | Base58 |
| 서명 크기 | ~71바이트 | 65바이트 | 64바이트 |
| 결정론적 | 예 (RFC 6979) | 구현 의존 | 항상 |
