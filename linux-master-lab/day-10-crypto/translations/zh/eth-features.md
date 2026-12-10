# Ξ 以太坊 — 完整密码学功能列表

## 1. 地址推导
```
私钥 → secp256k1 × G → 非压缩公钥(64B，无0x04)
     → keccak-256(32B) → 最后20字节 → 0x+40位hex
```
> ⚠️ **keccak-256 ≠ SHA3-256**（填充方式不同，结果不同！）

### EIP-55 校验和地址
- 小写地址 → keccak-256 → nibble ≥ 8 → 大写

---

## 2. keccak-256 使用场景

| 使用场景 | 算法 |
|---|---|
| 公钥推导地址 | keccak-256(64字节pubkey) → 最后20B |
| 交易哈希 | keccak-256(RLP编码tx) |
| 区块哈希 | keccak-256(RLP编码header) |
| 存储槽 | keccak-256(key ++ slot) |
| 事件主题 | keccak-256(事件签名字符串) |
| 函数选择器 | keccak-256(函数签名) 前4字节 |

---

## 3. 交易签名

| 类型 | EIP | 特性 |
|---|---|---|
| Legacy (type 0) | — | gasPrice |
| Type 1 | EIP-2930 | 访问列表 |
| Type 2 | EIP-1559 | maxFeePerGas |
| Type 3 | EIP-4844 | Blob 数据 |

```
z = keccak-256(rlp_encoded_tx)
sign(z, 私钥) → (r, s, v)   65字节
v = chainId × 2 + 35/36 (EIP-155)
```

---

## 4. 消息签名

### EIP-191
```
前缀："\x19Ethereum Signed Message:\n" + 消息长度
哈希：keccak-256(前缀 + 消息)
```

### EIP-712
```
最终哈希 = keccak-256("\x19\x01" + 域分隔符 + 结构体哈希)
```

---

## 5. 以太坊 2.0 (PoS)
- 验证者签名：**BLS12-381** 曲线
- 公钥48字节，签名96字节
- 数百个签名可聚合为一个

---

## 6. 重要 EIP

| EIP | 标题 | 功能 |
|---|---|---|
| EIP-55 | 校验和地址 | keccak-256 |
| EIP-155 | 重放攻击保护 | chainId |
| EIP-191 | 个人签名 | 消息签名 |
| EIP-712 | 类型化结构化数据 | 结构化签名 |
| EIP-4337 | 账户抽象 | 签名抽象 |
