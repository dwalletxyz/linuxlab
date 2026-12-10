# 📋 Linux Master Lab 치트시트 — 한국어

## 탐색
```bash
pwd                    # 현재 디렉토리 표시
ls -lahtr              # 모든 파일 나열
cd /path               # 디렉토리 이동
cd -                   # 이전 디렉토리로 돌아가기
tree -La 2             # 트리 표시
```

## 파일 작업
```bash
cat file               # 파일 표시
head -20 file          # 처음 20줄
tail -f file           # 파일 실시간 추적
cp -r src dst          # 재귀 복사
mv old new             # 이동/이름 변경
rm -rf dir             # 디렉토리 삭제
```

## 해싱 & 인코딩
```bash
md5sum file                       # MD5 해시
sha256sum file                    # SHA256 해시
echo -n '텍스트' | md5sum         # 문자열 해시
echo '텍스트' | base64            # Base64 인코딩
echo 'dGVrdA==' | base64 -d      # Base64 디코딩
echo -n 'AB' | xxd -p            # 16진수 인코딩
openssl rand -base64 32           # 랜덤 비밀번호
echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m'  # ROT13
```

## 블록체인
```bash
# Bitcoin — secp256k1 키
openssl ecparam -name secp256k1 -genkey -noout -out btc.pem

# Ethereum — keccak-256
python3 -c "from Cryptodome.Hash import keccak; k=keccak.new(digest_bits=256); k.update(b'text'); print(k.hexdigest())"

# Solana — ed25519 키
openssl genpkey -algorithm ed25519 -out sol.pem
```

## 암호화
```bash
openssl enc -aes-256-cbc -pbkdf2 -in plain.txt -out cipher.bin  # 암호화
openssl enc -aes-256-cbc -pbkdf2 -d -in cipher.bin -out plain.txt  # 복호화
openssl genrsa -out rsa.pem 2048  # RSA 키 생성
```

## 해시 길이 참고
| 길이 | 알고리즘 |
|--------|-----------|
| 32 hex | MD5 |
| 40 hex | SHA-1 / RIPEMD-160 |
| 64 hex | SHA-256 / keccak-256 |
| 128 hex | SHA-512 |
| 42자 (0x...) | Ethereum 주소 |
| 26-34자 (Base58) | Bitcoin P2PKH 주소 |
| 43-44자 (Base58) | Solana 주소 |
