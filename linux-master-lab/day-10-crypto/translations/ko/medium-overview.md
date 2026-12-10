# 중급 블록체인 암호학 랩 — 학습 가이드

> **출처:** Mastering Bitcoin (Andreas M. Antonopoulos), Mastering Ethereum (Antonopoulos & Gavin Wood), Solana Documentation (https://solana.com/docs)

이 가이드는 중급 랩 전체를 다룹니다: 무엇을 기반으로 하는지, 어떻게 실행하는지, 각 스크립트가 무엇을 가르치는지. 중급 랩은 초급 랩(`../blockchain/`)과 고급 랩(`../advanced/`)의 중간에 위치합니다. 여기의 모든 개념은 위 세 출처의 정규 장에서 발췌되었습니다.

---

## 사전 준비

| 도구 | 필요 버전 | 확인 |
|------|-----------------|-------|
| openssl | 3.x | `openssl version` |
| python3 | 3.10+ | `python3 --version` |
| pycryptodome | 아무 버전 | `python3 -c "from Cryptodome.Hash import keccak"` |
| base58 (Python) | 아무 버전 | `python3 -c "import base58"` |

모든 스크립트는 오프라인으로 실행됩니다. 네트워크 연결도, 체인 상태도, 테스트넷 자금도 필요 없습니다. 모든 키, 서명, 해시는 스크립트 옆 `generated/` 하위 디렉터리에서 로컬로 생성됩니다.

```bash
# Verify all prerequisites in one go
openssl version
python3 --version
python3 -c "from Cryptodome.Hash import keccak; print('pycryptodome OK')"
python3 -c "import base58; print('base58 OK')"
```

---

## 디렉터리 맵

```
medium/
├── README.md                   ← lab index
├── bitcoin/
│   ├── bip39-mnemonic.sh       ← BIP39: entropy → checksum → words → PBKDF2 seed
│   ├── hd-wallet.sh            ← BIP32: HMAC-SHA512 master key + child derivation
│   ├── script-types.sh         ← P2PKH / P2SH / P2WPKH address construction
│   ├── merkle-tree.sh          ← double-SHA256 Merkle tree + SPV proof concept
│   └── utxo-model.md           ← UTXO deep dive with worked numeric examples
├── ethereum/
│   ├── keystore.sh             ← secp256k1 → keccak256 → EIP-55 → keystore JSON
│   ├── rlp-encode.sh           ← RLP rules + full legacy tx encoding
│   ├── tx-structure.md         ← legacy/EIP-1559 fields, v formula, EIP-2718
│   ├── eip712-sign.sh          ← EIP-712 typeHash + domainSeparator + signing
│   └── abi-encode.sh           ← function selector + ABI calldata encoding
└── solana/
    ├── pda-derive.sh           ← SHA256 PDA derivation + bump seed search
    ├── spl-token.sh            ← 82-byte Mint account Borsh layout
    ├── versioned-tx.sh         ← v0 message construction (compact-u16, ALTs)
    └── ed25519-verify.sh       ← Ed25519 sign/verify + Solana precompile layout
```

---

## 학습 목표

| 개념 | 스크립트 | 책 / 문서 장 |
|---------|--------|---------------------|
| BIP39 니모닉 entropy → words | `bitcoin/bip39-mnemonic.sh` | MB Ch. 5 — Mnemonic Code Words |
| BIP32 HD 지갑 키 도출 | `bitcoin/hd-wallet.sh` | MB Ch. 5 — HD Wallets |
| Bitcoin 스크립트 유형 (P2PKH/P2SH/P2WPKH) | `bitcoin/script-types.sh` | MB Ch. 7 — Transactions |
| Bitcoin Merkle 트리 구축 | `bitcoin/merkle-tree.sh` | MB Ch. 9 — The Blockchain |
| UTXO 모델, 수수료, SegWit weight | `bitcoin/utxo-model.md` | MB Ch. 6 — Transactions |
| Ethereum keystore + EIP-55 체크섬 | `ethereum/keystore.sh` | ME Ch. 5 — Keys, Addresses |
| RLP 인코딩 + EIP-155 리플레이 방지 | `ethereum/rlp-encode.sh` | ME Appendix B, Ch. 5 |
| Ethereum 트랜잭션 필드 구조 | `ethereum/tx-structure.md` | ME Ch. 5 — Digital Signatures |
| EIP-712 타입 데이터 서명 | `ethereum/eip712-sign.sh` | ME Ch. 5 — EIP-712 |
| ABI calldata 인코딩 | `ethereum/abi-encode.sh` | ME Ch. 8 — Smart Contracts |
| Solana PDA 도출 + bump seed | `solana/pda-derive.sh` | Solana Docs — PDAs |
| SPL Token Mint 계정 레이아웃 | `solana/spl-token.sh` | Solana Docs — SPL Token |
| 버전 트랜잭션 (v0) 구축 | `solana/versioned-tx.sh` | Solana Docs — Versioned Tx |
| Ed25519 서명 + precompile 레이아웃 | `solana/ed25519-verify.sh` | Solana Docs — Ed25519 Program |

각 행이 완전한 피드백 루프입니다: 장을 읽고, 스크립트를 실행하고, hex 출력을 읽고, 책의 알고리즘 설명과 대조하여 검증합니다.

---

## 랩 실행 방법

각 체인의 스크립트를 순서대로 실행합니다. Bitcoin부터: `bip39-mnemonic.sh`가 `hd-wallet.sh`가 소비하는 시드 어휘를 생성하므로, 스크립트는 독립적이지만 서사 흐름상 순서가 중요합니다.

```bash
# Bitcoin
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh

# Ethereum
bash ethereum/keystore.sh
bash ethereum/rlp-encode.sh
bash ethereum/eip712-sign.sh
bash ethereum/abi-encode.sh

# Solana
bash solana/ed25519-verify.sh
bash solana/pda-derive.sh
bash solana/spl-token.sh
bash solana/versioned-tx.sh
```

두 개의 `.md` 심화 자료(`bitcoin/utxo-model.md`와 `ethereum/tx-structure.md`)는 스크립트가 아니라 읽기 자료입니다. 실행과 함께 열어 읽으세요.

전체 실행 결과 노트:

- `bip39-mnemonic.sh`는 공식 BIP39 테스트 벡터(`abandon × 11 + about` → `5eb00bbd...`로 시작하는 64바이트 시드)를 검증하고 PBKDF2 결과를 출력합니다.
- `hd-wallet.sh`는 같은 테스트 벡터 시드를 사용해 BIP32 마스터 키 `ce200fc53474d209...`를 도출하고 경로 `m/44'/0'/0'/0/0`를 따라갑니다.
- `script-types.sh`는 하나의 키페어에서 P2PKH 주소(`1LEFVf6gvK84Y...`), P2SH 주소(`3GtTZwLrVTgg...`), P2WPKH witness 프로그램을 구축합니다.
- `merkle-tree.sh`는 5-리프 트리(홀수 → 마지막 노드 복제 규칙)를 구축하고 루트 `dd37c8850d658b39...`를 출력합니다.
- Ethereum 스크립트는 각각 검증 단계로 끝납니다: keystore의 MAC 왕복, EIP-712의 서명 검증, RLP와 ABI의 바이트 수 검사.
- Solana 스크립트는 변조 테스트(Ed25519 잘못된 메시지 거부)와 구조 검사(v0 메시지의 첫 바이트 `0x80`)로 끝납니다.

---

## 초급 랩 대비 "중급"이 추가하는 것

초급 랩(`../blockchain/`)은 프리미티브를 분리해서 다룹니다: 문자열 해시, secp256k1 키 생성, 메시지 서명, 페이로드 base58 인코딩. 중급 랩은 그 프리미티브를 실제 지갑과 노드가 사용하는 구조로 조립합니다:

- **지갑**: BIP39 니모닉과 BIP32 HD 도출 — 12/24단어 백업 구절 뒤의 메커니즘.
- **주소**: 완전한 P2PKH/P2SH/P2WPKH 스크립트 구축과 keccak256 → EIP-55 Ethereum 체크섬 주소.
- **트랜잭션**: RLP 인코딩된 레거시 트랜잭션, EIP-155 리플레이 방지, EIP-1559 동적 수수료, Solana의 v0 메시지 형식.
- **검증**: Merkle 트리와 SPV 증명(라이트 클라이언트가 전체 블록 없이 어떻게 신뢰하는가), Ed25519 precompile 레이아웃(Solana가 서명을 네이티브로 검증하는 방식).
- **바이너리 형식**: ABI calldata, Borsh 직렬화된 SPL Mint 계정, compact-u16 — 블록 익스플로러와 tx hex 덤프에서 보게 되는 인코딩.

요약하면: 초급 랩은 "해시와 서명이 무엇인가?"에 답하고, 중급 랩은 "Bitcoin, Ethereum, Solana는 그것을 실제로 어떻게 쓰는가?"에 답합니다.

---

## 고급 랩이 다룰 내용

고급 랩(`../advanced/`)은 이 궤적을 이어갑니다:

- **Bitcoin Taproot** — Schnorr 서명, MAST, key-path vs script-path 사용.
- **Ethereum 상태 트라이** — Merkle Patricia Trie 구조와 MPT 포함 증명.
- **Solana 계정 압축** — Merkle 트리 상태, concurrent merkle trees.
- **크로스체인 브리지** — 임계값 서명 방식과 그 신뢰 모델.

---

## 학습 체크리스트

- [ ] 128비트 entropy가 정확히 12개의 BIP39 단어를 만드는 이유를 설명.
- [ ] 마스터 키에서 hardened 자식 키를 도출하고 `0x00` 접두사가 hardened와 일반 도출에서 다른 이유를 서술.
- [ ] 공개 키에서 P2PKH 주소를 구축하고 버전 바이트를 검증.
- [ ] 5-리프 Merkle 트리를 따라가고 마지막-노드-복제 규칙을 설명.
- [ ] 수수료 필드 없이 입력과 출력에서 트랜잭션 수수료를 계산.
- [ ] EIP-55 체크섬 주소를 생성하고 keccak256 규칙을 설명.
- [ ] 레거시 트랜잭션을 RLP 인코딩하고 EIP-155 chainId 필드를 찾기.
- [ ] EIP-155 `v` 공식과 각 항이 무엇으로부터 보호하는지 서술.
- [ ] typeHash + domainSeparator에서 EIP-712 서명 해시를 조립.
- [ ] `transfer(address,uint256)`를 ABI 인코딩하고 68바이트를 세기.
- [ ] PDA를 도출하고 bump seed와 곡선 밖이어야 하는 이유를 설명.
- [ ] 82바이트 SPL Mint 계정을 필드별로 디코딩.
- [ ] compact-u16과 Solana가 배열 길이에 그것을 쓰는 이유를 설명.

---

## 참고 자료

- Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5, 8, Appendix B
- Solana Documentation — https://solana.com/docs
- BIP-39, BIP-32, BIP-44, BIP-141, BIP-173 — https://github.com/bitcoin/bips
- EIP-55, EIP-155, EIP-1559, EIP-2718, EIP-712 — https://eips.ethereum.org
