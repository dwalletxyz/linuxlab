# Ethereum — 中级实验学习指南

> **来源：** Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5 (Keys, Addresses, Digital Signatures)、Ch. 8 (Smart Contracts)、Appendix B (RLP Encoding)

本指南讲解 keystore 生成、RLP 与交易编码、EIP-712 类型化签名，以及 ABI calldata，并附实验运行的真实 hex。

---

## 文件与章节对照

| 文件 | 描述 | 书籍章节 |
|------|-------------|-------------|
| `keystore.sh` | secp256k1 密钥 → keccak256 → EIP-55 地址 → scrypt KDF → keystore JSON | Ch. 5 — Keys, Addresses |
| `rlp-encode.sh` | Python 中的 RLP 编码规则、完整传统交易编码、签名哈希 | Appendix B — RLP Encoding |
| `tx-structure.md` | 传统 vs EIP-1559 交易字段、v 公式、ecrecover、类型化信封 | Ch. 5 — Digital Signatures |
| `eip712-sign.sh` | EIP-712 typeHash、domainSeparator、hashStruct、0x1901 前缀、签名 | Ch. 5 — EIP-712 Typed Data |
| `abi-encode.sh` | 函数选择器、静态 ABI 编码、动态 (string) head/tail | Ch. 8 — Smart Contracts |

```bash
bash ethereum/keystore.sh      # keypair + keystore JSON structure
bash ethereum/rlp-encode.sh    # legacy transaction RLP encoding
bash ethereum/eip712-sign.sh   # build and sign a typed-data hash
bash ethereum/abi-encode.sh     # ERC-20 transfer() calldata
```

---

## keccak256 — 正确的哈希

Ethereum 使用 **keccak256**，即 NIST 以不同的域分隔填充确定 SHA-3 之前的原始 Keccak 提交版本。Python 的 `hashlib.sha3_256` 是 SHA3-256，对同一输入产生**不同的输出**。实验使用 `pycryptodome`：

```python
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(data)
k.digest()
```

用 `sha3_256` 算出的地址或选择器只会是错的。

---

## 地址推导与 EIP-55

1. 生成 secp256k1 私钥（32 字节）。
2. 推导**非压缩**公钥（65 字节），去掉 `04` 前缀 → 64 字节原始 (x, y)。
3. `keccak256(pubkey)` → 取**最后 20 字节** = 原始地址。
4. 应用 EIP-55 混合大小写校验和。

来自 `keystore.sh` 的一次运行：

```
Private key: d84a19f388711e7339dba56dbc80c7da9591ac0ffef0e65ee5f46d0e8703865b
Pubkey x:    513a56ebeecba85fa28d3fe61b2f6609bcf7cad2178b15ccbffc9cc9edd39e25
Pubkey y:    87d6ce1ef81108d9dd4e80c19667d4325d9ec19cfe7ca1f23ca73a4366b33cff
keccak256(pubkey): de99349acd6c0664d0ecd3b78a59ba3c311de0d4cddbc6f8f034541dc0801f16
Raw address:       8a59ba3c311de0d4cddbc6f8f034541dc0801f16
EIP-55:            0x8A59ba3c311DE0d4CddbC6F8F034541DC0801f16
```

**EIP-55 规则：** 把地址转为小写，计算 `keccak256(小写_hex_字符串)`，把对应哈希半字节 ≥ 8 的每个 hex 字母转为大写。这样校验和就嵌入在字母大小写中 — 校验和地址里的拼写错误无法通过哈希检查。

---

## Keystore（Web3 Secret Storage v3）

keystore 文件用 AES-128-CTR 加密私钥，加密密钥用 **scrypt** 从口令拉伸而来：

```
derived_key = scrypt(password, salt, n, r, p, dklen=32)
cipher_key  = derived_key[0:16]
MAC         = keccak256(derived_key[16:32] || ciphertext)
```

来自实验（为速度 n=1024；生产环境用 n=262144）：

```json
{
  "version": 3,
  "id": "6016a308-97a8-4a7c-a196-f9dc8da5b7a3",
  "address": "8A59ba3c311DE0d4CddbC6F8F034541DC0801f16",
  "crypto": {
    "cipher": "aes-128-ctr",
    "cipherparams": { "iv": "420e7b32ef5735cde6f8d54ba1210242" },
    "ciphertext": "c7921e12a1096923f954e5f76a65763268f184082ea63c4d9aaf8482b8cce749",
    "kdf": "scrypt",
    "kdfparams": { "dklen": 32, "n": 1024, "r": 8, "p": 1,
      "salt": "d604ad8e7b9b683412b730db957793847fe838808231515b89fc29028936c219" },
    "mac": "49baaec78700738abf72c0f78675eab43ec4058c9bfbce256979baae149d148e"
  }
}
```

演示以**篡改测试**结束：翻转密文一个字节会让 MAC 检查失败。没有 MAC，错误的私钥会被悄悄解密。MAC 是完整性层；scrypt 是暴力破解成本层。

---

## RLP 编码

RLP（Recursive Length Prefix）是 Ethereum 的通用序列化格式 — 交易、区块、状态树节点、回执和 devp2p 消息都在用。它只有两种类型，字节串和列表，类型标记嵌入在首字节中：

| 规则 | 输入 | 输出 |
|------|-------|--------|
| 1 | 单字节 0x00–0x7f | 自身（`0x01` → `01`） |
| 2 | 0–55 字节串 | `0x80+len` + 数据（`'dog'` → `83646f67`） |
| 3 | 超过 55 字节的串 | `0xb7+len_of_len` + len + 数据 |
| 4 | 载荷 ≤ 55 字节的列表 | `0xc0+total_len` + items |
| 5 | 载荷 > 55 字节的列表 | `0xf7+len_of_len` + len + items |

整数是去掉前导零的大端最小字节，而**整数 0 编码为空字符串 `0x80`，不是 `0x00`。**

### 完整传统交易编码（EIP-155，chainId = 1）

字段：nonce=0、gasPrice=20 Gwei、gasLimit=21000、to=`d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`、value=1 ETH、data 为空。EIP-155 在哈希前追加 `[chainId, 0, 0]`：

```
RLP encoded tx (45 bytes):
ec808504a817c80082520894d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c880de0b6b3a764000080018080

First byte 0xec = 0xc0 + 0x2c → short list, payload 44 bytes
Signing hash = keccak256(RLP tx):
45b62aaa50b56f800f4701f9fc62b1daea3c70b61e69abc906f8fb6e05e9888c
```

---

## `v` 字段与 EIP-155 重放保护

ECDSA 恢复产生 0 或 1 的 `recovery_id`。EIP-155 之前：

```
v = 27 + recovery_id          → 27 or 28
```

同一笔已签名交易随后可以在任何分链上重放。EIP-155（Spurious Dragon，2016 年 10 月）把链 ID 折入 `v`：

```
v = chainId × 2 + 35 + recovery_id
```

| 链 | chainId | recovery_id 0 | recovery_id 1 |
|-------|---------|--------------|---------------|
| 主网 | 1 | v = 37 | v = 38 |
| Goerli | 5 | v = 45 | v = 46 |

主网交易（v=37/38）在 BSC（chainId 56）上无效，因为恢复会得到不同的发送者或直接失败。

### ecrecover — 发送者从何而来

交易**不包含**发送者的公钥。节点计算它：

1. 从 `v` 提取 `recovery_id`。
2. 在 secp256k1 上从 `(r, s, hash)` 恢复公钥。
3. `keccak256(pubkey)` → 最后 20 字节 = 发送者地址。

相比嵌入公钥，每笔交易节省约 33 字节。

---

## EIP-1559（Type 2）与 EIP-2718

EIP-1559（London 硬分叉，2021 年 8 月）用以下字段取代 `gasPrice`：

| 字段 | 描述 |
|-------|-------------|
| `chainId` | 显式，不再编码进 `v` |
| `maxPriorityFeePerGas` | 给矿工的小费 |
| `maxFeePerGas` | 每单位 gas 总费用的上限 |
| `accessList` | 预热的 `[address, [storageKeys]]` 条目 |

```
effective_fee = min(maxFeePerGas, baseFee + maxPriorityFeePerGas)
```

`baseFee` 被销毁；只有优先费到达矿工。type-2 交易中 `v` 只是 0 或 1（recovery_id，无链编码）。

**EIP-2718** 把一切包进类型化信封：

```
typed_tx = type_byte || rlp(fields)

Legacy  — no prefix (starts 0xc0–0xff, an RLP list byte)
Type 1  — 0x01 (EIP-2930, access list)
Type 2  — 0x02 (EIP-1559)
```

### 签名完整示例

chainId 1、nonce 5、gasPrice 20 Gwei、gasLimit 21000、to `0xd3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`、value 1 ETH：

```
Step 1  signing_hash = keccak256(rlp([nonce, gasPrice, gasLimit,
                                       to, value, data, chainId, 0, 0]))
Step 2  (r, s, rec_id) = secp256k1_sign(signing_hash, privkey)
        v = 1 × 2 + 35 + rec_id  →  37 or 38
Step 3  raw_tx = rlp([nonce, gasPrice, gasLimit, to, value, data, v, r, s])
        tx_hash = keccak256(raw_tx)      ← the block-explorer hash
```

---

## EIP-712 类型化数据签名

EIP-712 让钱包显示结构化数据（"Transfer to: 0xd3cd... Amount: 1 ETH"）而不是不透明的哈希。三层分离：

- **typeHash** — 承诺结构体模式（防止类型混淆）。
- **domainSeparator** — 承诺 dApp 名称 + chainId（防止跨应用签名重放）。
- **`0x1901` 前缀** — EIP-191 字节 `0x19` 加 `0x01`，防止被签名的字节成为一笔有效的 RLP 交易。

来自 `eip712-sign.sh` 的一次运行（域 `LabDApp`，chainId 1）：

```
typeHash(Transfer(address to,uint256 amount)):
    c078646723bf20f8e2b15448254992f091e1224e4a97df3afabb94146bc40314
typeHash(EIP712Domain(string name,uint256 chainId)):
    cc85e4a69ca54da41cc4383bb845cbd1e15ef8a13557a6bed09b8bea2a0d92ff

domainSeparator: ef575a0232bc119f312b385df119f99e012a88235b6ade958d5a8ef79e2e6512
hashStruct:      0ea866c9cdd0ea32c13844b5d29c904f8e511d69be80b6648aed68726a88fbb7
final hash = keccak256(0x1901 || domainSeparator || hashStruct):
             900f8edcb47ccd2e4b3751965eb7b632f2707999e42a192c3ab566078f07ebb2
```

钱包**直接**签署 32 字节的最终哈希 — 用 openssl 是 `pkeyutl -sign -rawin`，而不是 `dgst -sha256 -sign`（后者会预哈希并产生无效签名）。实验最后对照原始哈希验证签名。

---

## ABI 编码

ABI 是合约的二进制调用约定。calldata 是 `[4 字节选择器][编码后的参数]`，选择器是 `keccak256(规范签名)` 的前 4 字节。

### 静态：transfer(address,uint256)

```
keccak256("transfer(address,uint256)"):
    a9059cbb2ab09eb219583f4a59a5d0623ade346d962bcd4e46b11da047c9049b
selector: a9059cbb            ← the well-known ERC-20 transfer selector

arg1 address ab8483f64d9c6d1ecf9b849ae677dd3315835cb2 (left-padded to 32)
    000000000000000000000000ab8483f64d9c6d1ecf9b849ae677dd3315835cb2
arg2 uint256 1000 × 10^18
    00000000000000000000000000000000000000000000003635c9adc5dea00000

calldata (68 bytes = 4 + 32 + 32):
a9059cbb000000000000000000000000ab8483f64d9c6d1ecf9b849ae677dd3315835cb2
00000000000000000000000000000000000000000000003635c9adc5dea00000
```

### 动态：setMessage(string)

动态类型（string、bytes、数组）使用 head/tail 编码 — head 中的 32 字节偏移指向 tail 中的 `length + data`：

```
selector:  368b8772
offset:    0000...0020   (32 — data starts right after the head)
length:    0000...000e   (14 bytes)
data:      48656c6c6f20457468657265756d  'Hello Ethereum' + zero padding
```

静态类型总是恰好占 32 字节；`address` 在**左边**零填充（它是一个无符号整数，不是字节串）。

---

## 关键要点

- keccak256 ≠ SHA3-256 — 填充不同；使用 pycryptodome 的 keccak。
- 地址 = keccak256（去掉 04 前缀的非压缩公钥）的最后 20 字节。
- EIP-55 校验和存在于字母大小写中，通过对小写形式的 keccak256 验证。
- RLP 只有串和列表；整数 0 是空字符串（0x80）。
- EIP-155：签名时追加 `[chainId, 0, 0]`，发布时用 `v` 替换；`v = chainId × 2 + 35 + recovery_id`。
- ecrecover 重构发送者 — 公钥不存储在链上。
- EIP-712 最终哈希 = `keccak256(0x1901 || domainSeparator || hashStruct)`，以原始方式签名。
- ABI：选择器 + 32 字节槽位；动态类型用 offset+length+data。

---

## 参考资料

- Mastering Ethereum, Antonopoulos & Wood — Ch. 5, 6, 8, Appendix B
- EIP-55, EIP-155, EIP-712, EIP-1559, EIP-2718 — https://eips.ethereum.org
- Web3 Secret Storage Definition (keystore v3) — https://github.com/ethereum/wiki
