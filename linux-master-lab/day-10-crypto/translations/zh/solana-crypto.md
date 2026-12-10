# ◎ Solana 密码学栈

## 椭圆曲线：Ed25519（Curve25519）

Solana 使用 **Ed25519**——与比特币/以太坊不同的曲线族。

| 属性 | 值 |
|---|---|
| 曲线 | Curve25519 的扭曲 Edwards 形式 |
| 有限域 | 255 位素数：2²⁵⁵ − 19 |
| 密钥大小 | 私钥 32 字节，公钥 32 字节 |
| 签名大小 | 64 字节 |
| 算法 | EdDSA |

相比 secp256k1 的优势：
- **确定性** — 无随机 nonce（无 k 值重用漏洞）
- **更快** — 批量验证高效
- **更小** — 64 字节签名 vs DER ECDSA 约 71 字节
- **抗时序攻击**（常数时间设计）

---

## 密钥对生成

```bash
# 用 OpenSSL 生成 ed25519 密钥对
openssl genpkey -algorithm ed25519 -out sol-private.pem
openssl pkey -in sol-private.pem -pubout -out sol-public.pem

# 若已安装 Solana CLI
solana-keygen new --outfile ~/solana-keypair.json
solana-keygen pubkey ~/solana-keypair.json
```

---

## Solana 地址格式

Solana 地址就是 Base58 编码的 **32 字节公钥**。

```
Ed25519 公钥（32 字节）
        ↓  Base58 编码
Solana 地址（通常 43~44 字符）
```

与比特币（哈希+校验和）和以太坊（keccak 末尾）不同，Solana 地址**就是**公钥本身，无需哈希处理。

---

## 程序派生地址（PDA）

PDA 是**没有私钥**的确定性地址，无法独立签名：

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
```

---

## 历史证明（PoH）

Solana 独特的共识创新——基于 SHA-256 的 VDF（可验证延迟函数）：
```
hash_0 = SHA-256(初始值)
hash_1 = SHA-256(hash_0)
hash_2 = SHA-256(hash_1)
...
```
证明事件之间时间的流逝。生成必须顺序进行（不可并行化），但验证可以并行完成。

---

## 对比：BTC vs ETH vs SOL

| 特性 | 比特币 | 以太坊 | Solana |
|---|---|---|---|
| 曲线 | secp256k1 | secp256k1 | Ed25519 |
| 签名算法 | ECDSA | ECDSA | EdDSA |
| 地址哈希 | SHA-256 + RIPEMD-160 | keccak-256 | 无 |
| 编码 | Base58Check | 十六进制 (0x) | Base58 |
| 签名大小 | 约 71 字节 | 65 字节 | 64 字节 |
| 确定性 | 是（RFC 6979） | 依赖实现 | 始终 |
