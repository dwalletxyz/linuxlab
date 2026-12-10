# ₿ 比特币密码学栈

## 椭圆曲线：secp256k1

比特币使用 **secp256k1** 曲线，方程为：y² = x³ + 7（在 256 位素数域上）。

- 私钥：32 字节随机数（256 位整数）
- 公钥：曲线上的点（压缩格式 = 33 字节，非压缩格式 = 65 字节）
- 密钥生成：`私钥 × G = 公钥`（G = 生成元点，单向运算）

```bash
# 生成 secp256k1 EC 私钥
openssl ecparam -name secp256k1 -genkey -noout -out btc-private.pem

# 提取公钥
openssl ec -in btc-private.pem -pubout -out btc-public.pem

# 查看原始密钥字节
openssl ec -in btc-private.pem -text -noout
```

---

## 比特币地址推导步骤

```
私钥（256位随机数）
        ↓  secp256k1 乘法
公钥（压缩格式 33 字节）
        ↓  SHA-256
SHA-256 哈希
        ↓  RIPEMD-160
公钥哈希（20 字节）   ← "Hash160"
        ↓  添加版本字节（0x00 = 主网）
带版本的载荷
        ↓  两次 SHA-256 → 取前 4 字节 = 校验和
带版本载荷 + 校验和（25 字节）
        ↓  Base58Check 编码
比特币地址（以 1 开头）
```

---

## 比特币中的哈希用途

| 使用场景 | 算法 |
|---|---|
| 交易 ID（TXID） | SHA-256(SHA-256(tx_bytes)) |
| 区块哈希 | SHA-256(SHA-256(block_header)) |
| 从公钥推导地址 | SHA-256 → RIPEMD-160 |
| Merkle 树节点 | SHA-256(SHA-256(左 + 右)) |
| 脚本哈希（P2SH） | SHA-256 → RIPEMD-160 |

---

## 比特币的数字签名

比特币使用 **ECDSA**（椭圆曲线数字签名算法）：

1. 哈希交易：`z = SHA-256(SHA-256(tx))`
2. 选择随机 nonce `k`
3. 计算 `R = k × G`，取 R.x 作为 `r`
4. 计算 `s = k⁻¹(z + r × 私钥) mod n`
5. 签名 = DER 编码的 `(r, s)`

```bash
# 用 EC 密钥签名消息
openssl dgst -sha256 -sign btc-private.pem -out sig.der message.txt

# 验证
openssl dgst -sha256 -verify btc-public.pem -signature sig.der message.txt
```

---

## 重要的 BIP（密码学相关）

| BIP | 标题 | 密码学特性 |
|---|---|---|
| BIP32 | HD 钱包 | HMAC-SHA512 密钥推导树 |
| BIP39 | 助记词短语 | PBKDF2-HMAC-SHA512 |
| BIP340 | Schnorr 签名 | 64 字节平坦格式，批量验证 |
| BIP341 | Taproot | Schnorr + MAST |
| BIP350 | Bech32m | Taproot 编码 |
