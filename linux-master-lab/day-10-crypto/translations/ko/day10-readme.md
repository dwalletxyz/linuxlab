# 🔐 10일차 — 암호학 & 블록체인 랩

## 개요

이 모듈은 Linux 클래식 암호 도구와 세 주요 블록체인 네트워크(**Bitcoin**, **Ethereum**, **Solana**)의 암호학적 기반을 다룬다.

---

## 📁 디렉토리 구조

```
day-10-crypto/
├── exercise.sh       ← 채점 연습 (10 과제)
├── notes/            ← 참고 노트
├── hashes/           ← 해시 알고리즘 데모
├── keys/             ← 키 쌍 생성
├── blockchain/
│   ├── bitcoin/      ← Bitcoin 스크립트 & 문서
│   ├── ethereum/     ← Ethereum 스크립트 & 문서
│   └── solana/       ← Solana 스크립트 & 문서
├── challenges/       ← CTF 챌린지 3개
├── tools/            ← 해시 식별기 & 인코딩 도구
└── translations/     ← 6개 언어 번역
```

---

## 🚀 빠른 시작

```bash
bash exercise.sh                             # 채점 연습
bash menu.sh                                 # 10일차 전체 메뉴
bash blockchain/bitcoin/btc-address.sh       # Bitcoin 주소 도출
bash blockchain/ethereum/eth-address.sh      # Ethereum 주소 도출
bash blockchain/solana/sol-keygen.sh         # Solana 키 쌍 생성
```

---

## 🎯 학습 목표

| 주제 | 명령어 |
|---|---|
| 해싱 | md5sum, sha1sum, sha256sum, sha512sum |
| 인코딩 | base64, xxd, printf |
| 대칭 암호화 | openssl enc |
| 비대칭 암호화 | openssl genrsa, openssl ec, openssl genpkey |
| 디지털 서명 | openssl dgst -sign / -verify |
| Bitcoin | secp256k1, ECDSA, SHA256, RIPEMD160, Base58Check |
| Ethereum | secp256k1, ECDSA, keccak256, EIP-191 |
| Solana | ed25519, Curve25519, base58 키 쌍 |
