# ₿ Bitcoin — 암호학 기능 완전 목록

## 1. 키 암호학

### 1.1 타원 곡선: secp256k1
- 곡선 방정식: **y² = x³ + 7**
- 256비트 소수 체: p = 2²⁵⁶ − 2³² − 977
- 개인 키: [1, n-1] 범위의 임의 256비트 정수
- 공개 키: private_key × G (단방향)

### 1.2 압축 vs 비압축 공개 키
- **비압축**: 65바이트 = `04` + X(32) + Y(32)
- **압축**: 33바이트 = `02`/`03` + X(32)
- 현대 지갑은 항상 압축 키 사용

### 1.3 개인 키 형식
| 형식 | 설명 |
|---|---|
| Raw hex | 64 hex 문자, 32바이트 |
| WIF | Base58Check, `5`, `K`, `L`로 시작 |
| WIF-compressed | `K` 또는 `L`로 시작 |

---

## 2. 주소 도출

### 2.1 P2PKH (`1`로 시작)
```
개인 키 → secp256k1 → 공개 키(33B compressed)
        → SHA-256 → RIPEMD-160(20B) = Hash160
        → 버전 0x00 + 더블 SHA-256 체크섬(4B)
        → Base58Check → 주소
```

### 2.2 P2SH (`3`으로 시작)
- redeem script → SHA-256 → RIPEMD-160
- 버전 0x05 + Base58Check

### 2.3 Bech32 SegWit (`bc1q`로 시작)
- BIP173: BCH 오류 감지 Bech32
- P2WPKH/P2WSH

### 2.4 Taproot Bech32m (`bc1p`로 시작)
- BIP341: Schnorr + MAST

---

## 3. 트랜잭션 서명

### 3.1 ECDSA
- `z = SHA256(SHA256(tx))` → (r, s) DER 인코딩
- Deterministic k (RFC 6979)

### 3.2 Schnorr (BIP340)
- 64바이트 평면 형식
- 키 집계 (MuSig2), 배치 검증

---

## 4. 해시 용도

| 사용 사례 | 알고리즘 |
|---|---|
| 블록 해시 (PoW) | SHA-256(SHA-256(header)) |
| TXID | SHA-256(SHA-256(tx)) |
| 주소 도출 | SHA-256 → RIPEMD-160 |
| Merkle 트리 | SHA-256(SHA-256(좌+우)) |

---

## 5. 중요 BIP

| BIP | 제목 | 기능 |
|---|---|---|
| BIP32 | HD 지갑 | HMAC-SHA512 |
| BIP39 | 니모닉 | PBKDF2-HMAC-SHA512 |
| BIP340 | Schnorr 서명 | 64바이트 |
| BIP341 | Taproot | Schnorr + MAST |
