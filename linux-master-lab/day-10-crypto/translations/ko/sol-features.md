# ◎ Solana — 암호학 기능 완전 목록

## 1. 키 암호학: Ed25519

| 속성 | 값 |
|---|---|
| 곡선 | Curve25519의 Twisted Edwards |
| 소수 | 2²⁵⁵ − 19 |
| 개인 키 | 32바이트 (시드) |
| 공개 키 | 32바이트 |
| 서명 | 64바이트 (결정론적) |

---

## 2. 주소 형식
```
Ed25519 공개 키 (32바이트) → Base58 인코딩 → 43~44자
```
- 해싱 없음, 체크섬 없음
- 주소 = 공개 키 그 자체

---

## 3. EdDSA 서명

```
r = SHA-512(seed_후반부 || 메시지)
R = r × B
S = (r + SHA-512(R || pubkey || 메시지) × privkey) mod l
서명 = R(32B) + S(32B) = 64바이트
```

특성:
- **결정론적** (랜덤 nonce 없음)
- **배치 검증** 효율적
- **타이밍 공격 저항성**

---

## 4. Program Derived Addresses (PDA)

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
# 유효한 PDA = Ed25519 곡선 밖 (개인 키 없음)
```

---

## 5. Proof of History (PoH)

SHA-256 기반 VDF:
```
hash_0 = SHA-256(초기값)
hash_1 = SHA-256(hash_0)
...
```
- 생성: 순차적 (병렬 불가)
- 검증: 병렬 (고속)

---

## 6. 완전 비교: BTC vs ETH vs SOL

| 기능 | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| 곡선 | secp256k1 | secp256k1 | Ed25519 |
| 서명 | ECDSA | ECDSA | EdDSA |
| 주소 해시 | SHA-256+RIPEMD-160 | keccak-256 | 없음 |
| 인코딩 | Base58Check | Hex (0x) | Base58 |
| 서명 크기 | ~71바이트 | 65바이트 | 64바이트 |
| 결정론적 | 예 (RFC 6979) | 구현 의존 | 항상 |
| 처리량 | ~7 TPS | ~15 TPS | ~65,000 TPS |
