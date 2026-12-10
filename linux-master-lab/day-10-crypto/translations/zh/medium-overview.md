# 中级区块链密码学实验 — 学习指南

> **来源：** Mastering Bitcoin（Andreas M. Antonopoulos）、Mastering Ethereum（Antonopoulos & Gavin Wood）、Solana 文档（https://solana.com/docs）

本指南涵盖整个中级实验：它建立在什么之上、如何运行、以及每个脚本教什么。中级实验位于初学者实验（`../blockchain/`）和高级实验（`../advanced/`）之间。这里的每个概念都出自上述三个来源之一的经典章节。

---

## 前置条件

| 工具 | 要求版本 | 检查 |
|------|-----------------|-------|
| openssl | 3.x | `openssl version` |
| python3 | 3.10+ | `python3 --version` |
| pycryptodome | 任意 | `python3 -c "from Cryptodome.Hash import keccak"` |
| base58 (Python) | 任意 | `python3 -c "import base58"` |

所有脚本离线运行。无需网络连接、链状态或测试网资金 — 每个密钥、签名和哈希都在脚本旁的 `generated/` 子目录中本地生成。

```bash
# Verify all prerequisites in one go
openssl version
python3 --version
python3 -c "from Cryptodome.Hash import keccak; print('pycryptodome OK')"
python3 -c "import base58; print('base58 OK')"
```

---

## 目录结构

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

## 学习目标

| 概念 | 脚本 | 书籍 / 文档章节 |
|---------|--------|---------------------|
| BIP39 助记词 entropy → words | `bitcoin/bip39-mnemonic.sh` | MB Ch. 5 — Mnemonic Code Words |
| BIP32 HD 钱包密钥推导 | `bitcoin/hd-wallet.sh` | MB Ch. 5 — HD Wallets |
| Bitcoin 脚本类型 (P2PKH/P2SH/P2WPKH) | `bitcoin/script-types.sh` | MB Ch. 7 — Transactions |
| Bitcoin Merkle 树构建 | `bitcoin/merkle-tree.sh` | MB Ch. 9 — The Blockchain |
| UTXO 模型、手续费与 SegWit weight | `bitcoin/utxo-model.md` | MB Ch. 6 — Transactions |
| Ethereum keystore + EIP-55 校验和 | `ethereum/keystore.sh` | ME Ch. 5 — Keys, Addresses |
| RLP 编码 + EIP-155 重放保护 | `ethereum/rlp-encode.sh` | ME Appendix B, Ch. 5 |
| Ethereum 交易字段结构 | `ethereum/tx-structure.md` | ME Ch. 5 — Digital Signatures |
| EIP-712 类型化数据签名 | `ethereum/eip712-sign.sh` | ME Ch. 5 — EIP-712 |
| ABI calldata 编码 | `ethereum/abi-encode.sh` | ME Ch. 8 — Smart Contracts |
| Solana PDA 推导 + bump seed | `solana/pda-derive.sh` | Solana Docs — PDAs |
| SPL Token Mint 账户布局 | `solana/spl-token.sh` | Solana Docs — SPL Token |
| 版本化交易 (v0) 构建 | `solana/versioned-tx.sh` | Solana Docs — Versioned Tx |
| Ed25519 签名 + precompile 布局 | `solana/ed25519-verify.sh` | Solana Docs — Ed25519 Program |

每一行都是完整的反馈回路：阅读章节、运行脚本、阅读 hex 输出，并对照书中对该算法的描述进行验证。

---

## 如何运行实验

按顺序运行每条链的脚本。Bitcoin 先行：`bip39-mnemonic.sh` 生成 `hd-wallet.sh` 消费的种子词汇，因此尽管脚本各自独立，顺序对叙事仍然重要。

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

两个 `.md` 深入资料（`bitcoin/utxo-model.md` 和 `ethereum/tx-structure.md`）是阅读材料而非脚本，请与运行同步阅读。

完整运行记录：

- `bip39-mnemonic.sh` 验证官方 BIP39 测试向量（`abandon × 11 + about` → 以 `5eb00bbd...` 开头的 64 字节种子），并打印 PBKDF2 结果。
- `hd-wallet.sh` 使用同一测试向量种子，推导 BIP32 主密钥 `ce200fc53474d209...`，并遍历路径 `m/44'/0'/0'/0/0`。
- `script-types.sh` 从一个密钥对构建 P2PKH 地址（`1LEFVf6gvK84Y...`）、P2SH 地址（`3GtTZwLrVTgg...`）和 P2WPKH witness 程序。
- `merkle-tree.sh` 构建一棵 5 叶树（奇数 → 复制最后节点规则）并打印根 `dd37c8850d658b39...`。
- Ethereum 脚本各自以验证步骤结束：keystore 的 MAC 往返、EIP-712 的签名验证、RLP 和 ABI 的字节计数检查。
- Solana 脚本以篡改测试（Ed25519 错误消息被拒绝）和结构检查（v0 消息首字节 `0x80`）结束。

---

## 中级相比初学者实验增加了什么

初学者实验（`../blockchain/`）孤立地讲解原语：哈希一个字符串、生成 secp256k1 密钥、签名一条消息、base58 编码一个载荷。中级实验将这些原语组装成真实钱包和节点实际使用的结构：

- **钱包**：BIP39 助记词和 BIP32 HD 推导 — 12/24 词备份短语背后的机制。
- **地址**：完整的 P2PKH/P2SH/P2WPKH 脚本构建，以及 keccak256 → EIP-55 Ethereum 校验和地址。
- **交易**：RLP 编码的传统交易、EIP-155 重放保护、EIP-1559 动态手续费，以及 Solana 的 v0 消息格式。
- **验证**：Merkle 树和 SPV 证明（轻客户端如何在没有完整区块的情况下建立信任），以及 Ed25519 precompile 布局（Solana 如何原生验证签名）。
- **二进制格式**：ABI calldata、Borsh 序列化的 SPL Mint 账户，以及 compact-u16 — 区块浏览器和交易 hex 转储中看到的编码。

简言之：初学者实验回答"什么是哈希和签名?"，中级实验回答"Bitcoin、Ethereum 和 Solana 实际上如何使用它们?"

---

## 高级实验将涵盖的内容

高级实验（`../advanced/`）延续这一轨迹：

- **Bitcoin Taproot** — Schnorr 签名、MAST、key-path 与 script-path 花费。
- **Ethereum 状态树** — Merkle Patricia Trie 结构和 MPT 包含证明。
- **Solana 账户压缩** — Merkle 树状态、并发 merkle 树。
- **跨链桥** — 门限签名方案及其信任模型。

---

## 学习清单

- [ ] 解释为什么 128 位 entropy 恰好产生 12 个 BIP39 词。
- [ ] 从主密钥推导一个 hardened 子密钥，并说明 `0x00` 前缀在 hardened 与普通推导之间为何不同。
- [ ] 从公钥构建 P2PKH 地址并验证版本字节。
- [ ] 遍历一棵 5 叶 Merkle 树并解释复制最后节点规则。
- [ ] 在没有手续费字段的情况下从输入和输出计算交易手续费。
- [ ] 生成 EIP-55 校验和地址并解释 keccak256 规则。
- [ ] RLP 编码一笔传统交易并定位 EIP-155 chainId 字段。
- [ ] 陈述 EIP-155 的 `v` 公式以及每一项防御什么。
- [ ] 从 typeHash + domainSeparator 组装 EIP-712 签名哈希。
- [ ] ABI 编码 `transfer(address,uint256)` 并数出 68 字节。
- [ ] 推导一个 PDA，解释 bump seed 以及它为什么必须在曲线外。
- [ ] 逐字段解码一个 82 字节的 SPL Mint 账户。
- [ ] 解释 compact-u16 以及 Solana 为何用它表示数组长度。

---

## 参考资料

- Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5, 8, Appendix B
- Solana Documentation — https://solana.com/docs
- BIP-39, BIP-32, BIP-44, BIP-141, BIP-173 — https://github.com/bitcoin/bips
- EIP-55, EIP-155, EIP-1559, EIP-2718, EIP-712 — https://eips.ethereum.org
