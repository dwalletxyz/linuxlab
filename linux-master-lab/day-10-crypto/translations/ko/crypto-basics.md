# 🔑 암호학 기초 — Linux 도구

## 1. 해싱 (Hashing)

해시 함수는 임의의 입력을 받아 고정 길이의 다이제스트를 반환한다.
특성: 결정론적(같은 입력 → 같은 출력), 단방향(역산 불가), 눈사태 효과(1비트 변화 → 완전히 다른 출력).

| 알고리즘 | 출력 길이 | Linux 명령어 |
|---|---|---|
| MD5 | 128비트 / 32자리 hex | `echo -n 'text' \| md5sum` |
| SHA-1 | 160비트 / 40자리 hex | `echo -n 'text' \| sha1sum` |
| SHA-256 | 256비트 / 64자리 hex | `echo -n 'text' \| sha256sum` |
| SHA-512 | 512비트 / 128자리 hex | `echo -n 'text' \| sha512sum` |
| RIPEMD-160 | 160비트 / 40자리 hex | `openssl dgst -ripemd160` |
| keccak-256 | 256비트 / 64자리 hex | Ethereum에서 사용 (SHA3-256이 아님!) |

```bash
# 문자열 해싱
echo -n 'hello' | sha256sum

# 파일 해싱 및 무결성 검증
sha256sum /path/to/file > file.sha256
sha256sum -c file.sha256
```

---

## 2. 인코딩 (암호화가 아님)

인코딩은 비밀 키 없이 가역적인 변환이다 — 형식을 바꿀 뿐 기밀성은 변하지 않는다.

| 인코딩 | 목적 | Linux 명령어 |
|---|---|---|
| Base64 | 바이너리 안전 텍스트 전송 | `echo -n 'text' \| base64` |
| Hex (xxd) | 바이트 검사 | `echo -n 'AB' \| xxd -p` |
| URL 인코드 | HTTP 쿼리 문자열 | `python3 -c "import urllib.parse; print(urllib.parse.quote('a b'))"` |
| ROT13 | 시저 암호 (13칸 이동) | `echo 'text' \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` |

```bash
# Base64 왕복 테스트
echo -n 'Kali Linux' | base64 | base64 -d

# Hex 덤프
echo -n 'hello' | xxd
echo -n 'hello' | xxd -p        # 순수 hex만
```

---

## 3. 대칭 암호화

같은 키로 암호화와 복호화를 수행한다. 빠르다. 대용량 데이터에 사용.

```bash
# AES-256-CBC로 파일 암호화
openssl enc -aes-256-cbc -pbkdf2 -in plaintext.txt -out encrypted.bin

# 복호화
openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -out decrypted.txt

# 랜덤 256비트 키 생성 (hex)
openssl rand -hex 32
```

---

## 4. 비대칭 암호화 / 공개키 암호학

두 개의 키: **개인 키**(비밀 유지)와 **공개 키**(자유롭게 공유).
- 공개 키로 암호화 → 개인 키만 복호화 가능
- 개인 키로 서명 → 공개 키를 가진 누구나 검증 가능

```bash
# RSA 2048비트 키 쌍 생성
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem

# 암호화
openssl rsautl -encrypt -pubin -inkey public.pem -in msg.txt -out msg.enc

# 복호화
openssl rsautl -decrypt -inkey private.pem -in msg.enc -out msg.txt

# 서명
openssl dgst -sha256 -sign private.pem -out sig.bin msg.txt

# 검증
openssl dgst -sha256 -verify public.pem -signature sig.bin msg.txt
```

---

## 5. 핵심 요약

- **Hash** = 지문, 단방향, 키 없음
- **인코딩** = 형식 변환, 비밀 없음, 완전 가역
- **대칭** = 하나의 공유 비밀 키, 빠름
- **비대칭** = 키 쌍, 느림, 서명 및 키 교환에 사용
- **secp256k1** = Bitcoin과 Ethereum이 사용하는 타원 곡선
- **ed25519** = Solana가 사용하는 타원 곡선 (더 빠름, 서명 크기 작음)
