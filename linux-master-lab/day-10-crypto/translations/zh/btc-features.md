# ₿ 比特币 — 完整密码学功能列表

## 1. 密钥密码学

### 1.1 椭圆曲线：secp256k1
- 曲线方程：**y² = x³ + 7**
- 256位素数域：p = 2²⁵⁶ − 2³² − 977
- 私钥：[1, n-1] 范围内的任意256位整数
- 公钥：private_key × G（单向运算）

### 1.2 压缩与非压缩公钥
- **非压缩**：65字节 = `04` + X(32) + Y(32)
- **压缩**：33字节 = `02`/`03` + X(32)
- 现代钱包始终使用压缩公钥

### 1.3 私钥格式
| 格式 | 描述 |
|---|---|
| Raw hex | 64个hex字符，32字节 |
| WIF | Base58Check，以 `5`, `K`, `L` 开头 |
| WIF压缩 | 以 `K` 或 `L` 开头 |

---

## 2. 地址推导

### 2.1 P2PKH（以 `1` 开头）
```
私钥 → secp256k1 → 公钥(33B compressed)
     → SHA-256 → RIPEMD-160(20B) = Hash160
     → 版本字节0x00 + 双SHA-256校验和(4B)
     → Base58Check → 地址
```

### 2.2 P2SH（以 `3` 开头）
- 赎回脚本 → SHA-256 → RIPEMD-160
- 版本字节0x05 + Base58Check

### 2.3 Bech32 SegWit（以 `bc1q` 开头）
- BIP173：带BCH错误检测的Bech32
- P2WPKH/P2WSH

### 2.4 Taproot Bech32m（以 `bc1p` 开头）
- BIP341：Schnorr + MAST

---

## 3. 交易签名

### 3.1 ECDSA
- `z = SHA256(SHA256(tx))` → (r, s) DER编码
- 确定性k (RFC 6979)

### 3.2 Schnorr (BIP340)
- 64字节平坦格式
- 密钥聚合 (MuSig2)，批量验证

---

## 4. 哈希用途

| 使用场景 | 算法 |
|---|---|
| 区块哈希 (PoW) | SHA-256(SHA-256(header)) |
| 交易ID | SHA-256(SHA-256(tx)) |
| 地址推导 | SHA-256 → RIPEMD-160 |
| Merkle 树 | SHA-256(SHA-256(左+右)) |

---

## 5. 重要 BIP

| BIP | 标题 | 功能 |
|---|---|---|
| BIP32 | HD 钱包 | HMAC-SHA512 |
| BIP39 | 助记词 | PBKDF2-HMAC-SHA512 |
| BIP340 | Schnorr 签名 | 64字节 |
| BIP341 | Taproot | Schnorr + MAST |
