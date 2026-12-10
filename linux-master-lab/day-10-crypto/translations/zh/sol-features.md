# ◎ Solana — 完整密码学功能列表

## 1. 密钥密码学：Ed25519

| 属性 | 值 |
|---|---|
| 曲线 | Curve25519 的扭曲 Edwards 形式 |
| 素数 | 2²⁵⁵ − 19 |
| 私钥 | 32字节（种子） |
| 公钥 | 32字节 |
| 签名 | 64字节（确定性） |

---

## 2. 地址格式
```
Ed25519 公钥（32字节） → Base58 编码 → 43~44字符
```
- 无哈希处理，无校验和
- 地址就是公钥本身

---

## 3. EdDSA 签名

```
r = SHA-512(seed_后半 || 消息)
R = r × B
S = (r + SHA-512(R || pubkey || 消息) × privkey) mod l
签名 = R(32B) + S(32B) = 64字节
```

特性：
- **确定性**（无随机nonce）
- **批量验证**效率高
- **抗时序攻击**

---

## 4. 程序派生地址 (PDA)

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
# 有效PDA = 在Ed25519曲线之外（无私钥）
```

---

## 5. 历史证明 (PoH)

基于 SHA-256 的 VDF（可验证延迟函数）：
```
hash_0 = SHA-256(初始值)
hash_1 = SHA-256(hash_0)
...
```
- 生成：顺序（不可并行化）
- 验证：并行（极快）

---

## 6. 完整对比：BTC vs ETH vs SOL

| 功能 | 比特币 | 以太坊 | Solana |
|---|---|---|---|
| 曲线 | secp256k1 | secp256k1 | Ed25519 |
| 签名 | ECDSA | ECDSA | EdDSA |
| 地址哈希 | SHA-256+RIPEMD-160 | keccak-256 | 无 |
| 编码 | Base58Check | Hex (0x) | Base58 |
| 签名大小 | 约71字节 | 65字节 | 64字节 |
| 确定性 | 是 (RFC 6979) | 依赖实现 | 始终 |
| 吞吐量 | ~7 TPS | ~15 TPS | ~65,000 TPS |
