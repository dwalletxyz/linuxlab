# Bitcoin — 中级实验学习指南

> **来源：** Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5 (Wallets)、Ch. 6 (Transactions)、Ch. 7 (Advanced Transactions and Scripting)、Ch. 9 (The Blockchain)

本指南讲解中级实验的四个 Bitcoin 脚本和 UTXO 深入资料，并附实验运行产生的真实 hex 和地址。

---

## 文件与章节对照

| 文件 | 描述 | 书籍章节 |
|------|-------------|-------------|
| `bip39-mnemonic.sh` | BIP39 entropy → 校验和 → 11 位分块 → 词索引 → PBKDF2 种子 | Ch. 5 — Mnemonic Code Words |
| `hd-wallet.sh` | HMAC-SHA512 主密钥推导、hardened 与普通子密钥、BIP44 路径 | Ch. 5 — HD Wallets (BIP-32/BIP-44) |
| `script-types.sh` | P2PKH (1...)、P2SH (3...)、P2WPKH (bc1q...) 地址构建 | Ch. 7 — Advanced Transactions and Scripting |
| `merkle-tree.sh` | double-SHA256 Merkle 树、复制叶规则、SPV 证明概念 | Ch. 9 — The Blockchain (Merkle Trees) |
| `utxo-model.md` | UTXO 深入：输入、输出、手续费、找零、与 Ethereum 账户模型比较 | Ch. 6 — Transactions |

```bash
# Run in this order — bip39 produces the seed hd-wallet consumes
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh
```

---

## BIP39 助记词生成

BIP39 助记词是钱包种子的人类可读备份。流程：

1. 生成 128 位 entropy（16 个随机字节 → 12 词；256 位 → 24 词）。
2. 计算 `SHA256(entropy)`，取前 `ENT/32` 位（128 位 entropy 即 4 位）作为校验和。
3. 拼接 entropy 位 + 校验和位 → 132 位。
4. 分成 12 组、每组 11 位；每个 11 位组是 2048 词 BIP39 词表中的一个索引（0–2047）。
5. 用 `PBKDF2-HMAC-SHA512(mnemonic, passphrase, 2048 iterations)` 将助记词拉伸为 512 位种子。

来自 `bip39-mnemonic.sh` 的一次运行：

```
Entropy (hex, 128 bits):  43cdeea6e5dc45c8be49c3d87f2316b7
SHA256(entropy):          1d814ce7eb701750672006d9318f565d...
Checksum (first 4 bits):  0001

Word  1: bits=01000011110  → index= 542
Word  2: bits=01101111011  → index= 891
Word  3: bits=10101001101  → index=1357
...12 words total (each word encodes 11 bits of the 132)
```

脚本验证的官方 BIP39 测试向量：

```
Mnemonic: abandon abandon abandon abandon abandon abandon
          abandon abandon abandon abandon abandon about
Password: (empty)
PBKDF2-SHA512 seed (64 bytes):
5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc1
9a5ac40b389cd370d086206dec8aa6c43daea6690f20ad3d8d48b2d2ce9e38e4
```

4 个校验和位约占 entropy 的 1/33，因此恢复时输错的词有很高概率被检测到。口令（常被称为"第 25 个词"）增加了第二个从不与助记词一起写下的秘密。

---

## BIP32 HD 钱包推导

单个 64 字节种子生成整棵密钥对树。核心原语是 HMAC-SHA512：

```
I = HMAC-SHA512(key = chain_code, data = parent_key_material || index)
IL (left 32 bytes) = child private key
IR (right 32 bytes) = child chain code
```

主密钥用固定的 HMAC 密钥自举：

```
I = HMAC-SHA512(key = 'Bitcoin seed', data = seed)
```

来自 `hd-wallet.sh`，使用上面的 BIP39 测试向量种子：

```
Master private key (IL): ce200fc53474d209adbba6b9b4696a2bc3fb507bfb97ab8f7422aaff29ef459c
Master chain code (IR):  69174b4beb0ad18a6e9eed6c8fcb0f97689fde5262741d2726653e8dfa63a323
Compressed pubkey:       0208456cb247fa452d3e5d5264dfb77802049d23b52ea6c230e932f19e88c8a4c8
hash160(pubkey):         31295dee8f890dad76dfc347ede49002aa6b4c1e
```

### Hardened 与普通推导

| 推导方式 | 索引范围 | HMAC 数据 | 可从父公钥推导? |
|---|---|---|---|
| 普通 | 0 … 2³¹−1 | `pubkey (33 bytes) || index` | 可以 |
| Hardened | 2³¹ … 2³²−1 | `0x00 || privkey (32 bytes) || index` | 不可以 |

`0x00` 前缀把 32 字节私钥填充到压缩公钥的 33 字节宽度，使两种数据格式毫无歧义。Hardened 密钥保护父级：泄露的扩展公钥（公钥 + chain code）可以推导普通子密钥但不能推导 hardened 子密钥，因此树的安全边界设在 hardened 层级。

### BIP44 路径

```
m / purpose' / coin_type' / account' / change / address_index
m / 44'      / 0'         / 0'       / 0      / 0
```

- `44'` — BIP44 purpose
- `0'` — 币种 0 = Bitcoin 主网
- `0'` — 账户 0
- `0` — change: 0 = 收款地址，1 = 找零地址
- `0` — 地址索引 0

Electrum、Ledger、Trezor 等钱包通过确定性地重放这条路径，从种子恢复整个钱包。

---

## 脚本类型：P2PKH、P2SH、P2WPKH

Bitcoin 的 Script 是基于栈、刻意非图灵完备的语言。锁定脚本（`scriptPubKey`）承诺花费条件；解锁脚本（`scriptSig`/witness）满足它们。

来自 `script-types.sh` 的一次运行，全部出自同一密钥对：

```
Compressed public key: 024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf54
```

### P2PKH — Pay to Public Key Hash

```
scriptPubKey = OP_DUP OP_HASH160 <hash160(pubkey)> OP_EQUALVERIFY OP_CHECKSIG
hex: 76a914d2ebe57d8bc5fe5751c45babb3d535fe26116f8288ac

hash160 = RIPEMD160(SHA256(pubkey)) = d2ebe57d8bc5fe5751c45babb3d535fe26116f82
Address = Base58Check(0x00 || hash160) = 1LEFVf6gvK84YeuBAxDdGtgFR6gozxxXZ3
```

版本字节 `0x00` 产生前导 `1`。

### P2SH — Pay to Script Hash (BIP16)

P2SH 承诺*赎回脚本的哈希*，把条件隐藏到花费之时（多重签名是经典用例）：

```
Redeem script (1-of-1 multisig):
5121024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf5451ae
  OP_1 (0x51) <pubkey> OP_1 (0x51) OP_CHECKMULTISIG (0xae)

hash160(redeemScript) = a6b3de95d8e2620425c1a51fc210932176b8147d
scriptPubKey: a914a6b3de95d8e2620425c1a51fc210932176b8147d87
Address = Base58Check(0x05 || hash160) = 3GtTZwLrVTggntUsZWbzRPCj3txSui7Mm1
```

版本字节 `0x05` 产生前导 `3`。

### P2WPKH — Pay to Witness Public Key Hash（SegWit，BIP141）

```
scriptPubKey = OP_0 <20-byte witness program>
hex: 0014d2ebe57d8bc5fe5751c45babb3d535fe26116f82
```

`0x00` 是 witness 版本，`0x14` 压入 20 字节 hash160。Bech32 编码（BIP173）通过 5 位分组转换和对 `bc` 人类可读部分的 BCH 校验和，把它变成 `bc1q...` 地址。SegWit 把签名数据移入单独的 witness 字段，修复了交易可变性，并在 weight 计算中折扣 witness 字节（见下方 UTXO 一节）。

---

## Merkle 树与 SPV 证明

每个区块头携带承诺所有交易的 32 字节 Merkle 根。每个内部节点是：

```
node = SHA256(SHA256(left || right))
```

**奇数层规则：** 当某一层的节点数为奇数时，最后一个节点被复制。这条 Satoshi 客户端规则是 CVE-2012-2459（Merkle 树可变性）的来源，因此 SPV 客户端还必须验证 TXID 唯一性。

来自 `merkle-tree.sh`（5 叶，两次复制事件）：

```
Level 1: b848364e57d18acd...  94f482e7a33133b6...  1a8d7b67833ca467...
Level 2: 7ed712814b3876463ae3a583777f2b7cd17fd8f8838e73eb5c81b5ff1ca37a9d
         fe766c04d834cd050976f729154cd64d0886910520382a7fd96844ebfcfe0297
MERKLE ROOT: dd37c8850d658b39db71aa00d1e8354c952c6070aebfcdc46d095de074bf9c73
```

TXID 2 的 SPV 证明只需 3 个兄弟哈希 — `O(log2 N)`，4096 笔交易的区块约 12 个哈希。SPV 客户端（BIP37，以及 BIP157/158 的区块过滤器）不下载区块即可对照 80 字节区块头中的 Merkle 根验证交易包含。

---

## UTXO 模型 — 完整示例

> Mastering Bitcoin Ch. 6。完整内容见 `medium/bitcoin/utxo-model.md`。

Bitcoin 没有账户或余额 — 只有未花费交易输出（UTXO），每个都是锁定到某个脚本的一块不可分割的 satoshi。钱包余额是其密钥可花费的 UTXO 之和。

### 3 输入、2 输出的交易

Alice 用自己拥有的三个 UTXO 给 Bob 发 0.75 BTC：

| UTXO | txid | vout | 金额 (satoshis) |
|------|------|------|------------------|
| A | `aa1234...` | 0 | 30,000,000 (0.30 BTC) |
| B | `bb5678...` | 1 | 25,000,000 (0.25 BTC) |
| C | `cc9abc...` | 0 | 22,000,000 (0.22 BTC) |
| **总输入** | | | **77,000,000 (0.77 BTC)** |

| 输出 | 收款人 | 金额 (satoshis) |
|--------|-----------|------------------|
| 0 | Bob（付款） | 75,000,000 (0.75 BTC) |
| 1 | Alice（找零） | 1,800,000 (0.018 BTC) |
| **总输出** | | **76,800,000 (0.768 BTC)** |

```
fee = sum(inputs) − sum(outputs)
fee = 77,000,000 − 76,800,000
fee = 200,000 satoshis (0.002 BTC)
```

手续费是隐式的 — 原始交易中没有手续费字段。矿工收取输入超出输出的部分。输出超过输入的交易无效。

### 找零与币选择

UTXO 不能部分花费，所以 Alice 花掉全部 0.77 BTC，并把 0.018 BTC 作为找零发给自己新建的 HD 找零地址。钱包的币选择在手续费大小（更少输入 = 更小交易 = 更低手续费）与隐私（合并 UTXO 会公开地把它们关联到同一所有者）之间权衡。

### Coinbase 成熟度

区块的第一笔交易（coinbase）没有输入，铸造区块补贴（2024 年减半后为 3.125 BTC）加全部手续费。其输出须待再 100 个区块确认后才可花费，防止新铸币因重组被双花。

### UTXO 与账户模型

| 方面 | Bitcoin (UTXO) | Ethereum (账户) |
|--------|---------------|-------------------|
| 基本单位 | 未花费输出 | 账户余额 |
| 并行性 | 容易 — UTXO 相互独立 | 困难 — 共享状态 |
| 隐私 | 更好 — 多地址很自然 | 更差 — 单地址复用 |
| 双花防护 | UTXO 只花一次 | Nonce 防重放 |
| 轻客户端证明 | Merkle 包含证明 | 状态树证明 |

### SegWit 交易 weight

自 BIP141（2017 年）起，大小以 weight 而非字节衡量：

```
weight = base_size × 4 + witness_size × 1
```

一笔简单的 P2WPKH 转账：base 约 41 字节（weight 164）+ witness 约 107 字节（weight 107）= 271 vbytes，而传统 P2PKH 约 192 字节。witness 数据按 ¼ weight 计数，这就是 SegWit 降低用户实际手续费并将实际区块容量提升到约 1.7–2 MB 的原因。

---

## 关键要点

- 128 位 entropy + 4 校验和位 = 132 位 = 12 × 11 位词索引。
- 用字面密钥 `'Bitcoin seed'` 的 HMAC-SHA512 自举 BIP32 主密钥；chain code 是单向调整值。
- Hardened（`i ≥ 2³¹`）子密钥不能从父公钥推导；普通子密钥可以。
- P2PKH/P2SH/P2WPKH 的区别只在于脚本*承诺什么*：公钥哈希、赎回脚本哈希，或 witness 程序。
- Merkle 树使用 double-SHA256，并在奇数层复制最后节点。
- 手续费是隐式的：`fee = sum(inputs) − sum(outputs)`。
- SegWit 下 weight `= base × 4 + witness × 1`。

---

## 参考资料

- Mastering Bitcoin, 3rd ed., Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- BIP-32, BIP-39, BIP-44 — https://github.com/bitcoin/bips
- BIP-141 (SegWit), BIP-173 (Bech32) — https://github.com/bitcoin/bips
- CVE-2012-2459 — Merkle 树可变性背景
