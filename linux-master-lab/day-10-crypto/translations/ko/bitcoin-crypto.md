# ₿ Bitcoin 암호화 스택

## 타원 곡선: secp256k1

Bitcoin은 **secp256k1** 곡선을 사용한다. 방정식: y² = x³ + 7 (256비트 소수 체 위).

- 개인 키: 32바이트 랜덤값 (256비트 정수)
- 공개 키: 곡선 위의 점 (compressed = 33바이트, uncompressed = 65바이트)
- 키 생성: `private_key × G = public_key` (G = 생성자 점, 단방향)

```bash
# secp256k1 EC 개인 키 생성
openssl ecparam -name secp256k1 -genkey -noout -out btc-private.pem

# 공개 키 추출
openssl ec -in btc-private.pem -pubout -out btc-public.pem

# 원시 키 바이트 확인
openssl ec -in btc-private.pem -text -noout
```

---

## Bitcoin 주소 도출 단계

```
개인 키 (256비트 랜덤)
        ↓  secp256k1 곱셈
공개 키 (compressed 33바이트)
        ↓  SHA-256
SHA-256 해시
        ↓  RIPEMD-160
공개 키 해시 (20바이트)   ← "Hash160"
        ↓  버전 바이트 추가 (0x00 = 메인넷)
버전 페이로드
        ↓  SHA-256 두 번 → 앞 4바이트 = 체크섬
버전 페이로드 + 체크섬 (25바이트)
        ↓  Base58Check 인코딩
Bitcoin 주소 (1로 시작)
```

---

## Bitcoin에서의 해시 사용

| 사용 사례 | 알고리즘 |
|---|---|
| 트랜잭션 ID (TXID) | SHA-256(SHA-256(tx_bytes)) |
| 블록 해시 | SHA-256(SHA-256(block_header)) |
| pubkey에서 주소 | SHA-256 → RIPEMD-160 |
| Merkle 트리 노드 | SHA-256(SHA-256(좌 + 우)) |
| 스크립트 해시 (P2SH) | SHA-256 → RIPEMD-160 |

---

## Bitcoin의 디지털 서명

Bitcoin은 **ECDSA**(타원 곡선 디지털 서명 알고리즘)를 사용:

1. 트랜잭션 해시: `z = SHA-256(SHA-256(tx))`
2. 랜덤 nonce `k` 선택
3. `R = k × G` 계산, R.x를 `r`로 사용
4. `s = k⁻¹(z + r × 개인_키) mod n` 계산
5. 서명 = DER 인코딩된 `(r, s)`

```bash
# EC 키로 메시지 서명
openssl dgst -sha256 -sign btc-private.pem -out sig.der message.txt

# 검증
openssl dgst -sha256 -verify btc-public.pem -signature sig.der message.txt
```

---

## 중요한 BIP (암호 관련)

| BIP | 제목 | 암호 기능 |
|---|---|---|
| BIP32 | HD 지갑 | HMAC-SHA512 키 도출 트리 |
| BIP39 | 니모닉 구문 | PBKDF2-HMAC-SHA512 |
| BIP340 | Schnorr 서명 | 64바이트 플랫, 배치 검증 |
| BIP341 | Taproot | Schnorr + MAST |
| BIP350 | Bech32m | Taproot 인코딩 |
