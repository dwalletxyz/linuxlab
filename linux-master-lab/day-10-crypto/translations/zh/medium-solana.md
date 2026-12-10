# Solana — 中级实验学习指南

> **来源：** Solana Documentation — https://solana.com/docs（PDAs、SPL Token、Versioned Transactions、Ed25519 Program）

本指南涵盖 Solana 的密码学原语：Program Derived Addresses、SPL Token Mint 二进制布局、版本化（v0）交易构建，以及带原生 precompile 布局的 Ed25519 签名，全部附实验运行的真实字节。

---

## 文件与文档对照

| 文件 | 描述 | 文档参考 |
|------|-------------|---------------|
| `pda-derive.sh` | SHA256(seeds ‖ bump ‖ program_id ‖ "ProgramDerivedAddress")、bump 搜索、曲线外检查 | Solana Docs — Program Derived Addresses |
| `spl-token.sh` | Mint 账户 Borsh 布局（82 字节）、COption、struct pack/unpack、ATA 概念 | Solana Docs — SPL Token Program |
| `versioned-tx.sh` | v0 消息构建：版本前缀、compact-u16、头、账户、指令、ALTs | Solana Docs — Versioned Transactions |
| `ed25519-verify.sh` | 用 openssl 进行 Ed25519 签名+验证、篡改测试、Ed25519Program 指令数据布局 | Solana Docs — Ed25519 Program |

```bash
# Run in this order — simplest first
bash solana/ed25519-verify.sh   # core Ed25519 sign/verify
bash solana/pda-derive.sh       # the off-curve search loop
bash solana/spl-token.sh        # binary account layout
bash solana/versioned-tx.sh     # full v0 transaction assembly
```

前置条件：`openssl` 3.x（`genpkey` 的 Ed25519 支持）、`python3` 3.10+，二进制布局工作只需标准库 `struct`/`hashlib`。

---

## Ed25519 签名

每个 Solana 钱包密钥对都是 **Ed25519** 密钥对：GF(2²⁵⁵−19) 上的 Twisted Edwards 曲线，采用确定性签名 — nonce 由密钥 + 消息导出（内部 SHA-512），因此相同密钥和消息总是产生相同签名，不像需要安全随机 `k` 的 secp256k1 ECDSA。

来自 `ed25519-verify.sh` 的一次运行：

```
Public key (32 bytes): 14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message: 'Authorize transfer of 50 SOL'

Signature (64 bytes):
587d6d58feaf2460f095e91b428decc9ea2759b1075f2e4f5a96b2bed8cea590
3bea188a0f7426ffa8e33ef3caf9b36bfcd7ed5f5ee537cdfa30641a4bf9b109

✅ Verified
Tampered message → ❌ verification fails (one bit is enough)
```

openssl 的怪癖：Ed25519 必须用 `pkeyutl -sign -rawin` 签名。没有 `-rawin` 时 openssl 会预哈希输入，而 Ed25519 已经在内部哈希了消息 — 预哈希的签名根本就是错的。

```bash
# Generate and use an Ed25519 keypair
openssl genpkey -algorithm ed25519 -out ed-priv.pem
openssl pkey -in ed-priv.pem -pubout -out ed-pub.pem

# Sign raw message bytes (no pre-hash)
openssl pkeyutl -sign -inkey ed-priv.pem -rawin -in msg.txt -out sig.bin
openssl pkeyutl -verify -pubin -inkey ed-pub.pem -rawin -in msg.txt -sigfile sig.bin
```

### Ed25519Program 指令数据布局

Solana 的 `Ed25519SigVerify111...111` 程序是**原生 precompile** — 它在 Solana 运行时（Rust）中执行，而非 BPF 字节码，因此签名验证不消耗 BPF 计算。指令数据是 16 字节头，随后是（或指向）签名、公钥和消息：

```
Header (16 bytes): 01ff1000ffff5000ffff70001c00ffff
Signature (64 B):  587d6d58feaf2460f095e91b428decc9...
Pubkey  (32 B):    14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message (28 B):     417574686f72697a65207472616e73666572206f6620353020534f4c
Total: 140 bytes
```

头字段：

| 字段 | 演示值 | 含义 |
|-------|-----------|---------|
| num_signatures | 1 | 要验证的签名数量 |
| padding | 0xff | 未使用 |
| sig_offset | 16 | 签名紧跟头部之后 |
| sig_ix_index | 0xffff | 数据位于**本**指令中 |
| pubkey_offset | 80 | 头部（16）+ 签名（64）之后 |
| pubkey_ix_index | 0xffff | 本指令 |
| msg_offset | 112 | 头部 + 签名 + 公钥之后 |
| msg_size | 28 | 消息长度 |
| msg_ix_index | 0xffff | 本指令 |

`0xffff` 作为指令索引意思是"在同一条指令中"；任何其他索引指向另一条指令的数据，这就是在单笔交易中批量验证多个签名的工作方式。任何一次验证失败，整笔交易就失败。

---

## Program Derived Addresses（PDA）

PDA 是**没有私钥**的确定性账户地址 — 它被刻意设计为曲线外的点，因此任何 Ed25519 签名都无法授权它。只有拥有它的程序能借助原始种子通过 `invoke_signed` 代它行动。

```
PDA = SHA256(seed_1 ‖ seed_2 ‖ ... ‖ bump ‖ program_id ‖ b"ProgramDerivedAddress")
```

**bump seed** 搜索从 255 开始递减，直到哈希不是有效的 Ed25519 点：

```
bump=255: 7f805b9ddcfbb223348de2a0876ef58f...  on_curve=False
✅ Off-curve point found at bump=255 (typical — 1–2 tries)

PDA: 7f805b9ddcfbb223348de2a0876ef58f80f4e0caf5acc71fa0d78fb0b854ee97
```

bump 被保存并复用 — 运行时不再搜索。实验的曲线检查是演示用的近似；生产 Solana 使用 `curve25519-dalek` 的 `CompressedEdwardsY::decompress()` 做完整的曲线外测试。

### Associated Token Accounts（ATA）

ATA 是 (钱包, mint) 对的规范代币账户，是由 ATA 程序以下列种子推导的 PDA：

```
seeds = [ wallet_address (32 B), token_program_id (32 B), mint_address (32 B) ]
pda   = find_program_address(seeds, ata_program_id)
```

因此每个钱包对每种代币恰好拥有一个规范账户 — 发送方永远不需要问"你用哪个账户?"

---

## SPL Token Mint 账户布局

Solana 账户数据是用 **Borsh** 序列化的原始二进制。代币生态有三种账户：Mint（描述代币）、Token（每个所有者的余额）和钱包（持有 SOL 的系统账户）。

Mint 账户恰好是 **82 字节**：

| 偏移 | 字节 | 字段 | 备注 |
|--------|-------|-------|-------|
| 0 | 4 | mint_authority 标签 | COption：`01000000` = Some，`00000000` = None |
| 4 | 32 | mint_authority 公钥 | ed25519 公钥，None 则为零 |
| 36 | 8 | supply | u64 小端 |
| 44 | 1 | decimals | u8（6 = 类 USDC） |
| 45 | 1 | is_initialized | bool |
| 46 | 4 | freeze_authority 标签 | COption 判别子 |
| 50 | 32 | freeze_authority 公钥 | None 则为零 |

注意 **COption** 使用 4 字节 u32 Borsh 判别子，而不是 1 字节 Rust `Option` 标签。

来自 `spl-token.sh` 的一次运行（mint authority `4906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9`、supply 1,000,000,000,000 原始单位、decimals 6）：

```
Binary Mint account (82 bytes):
010000004906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9
0010a5d4e8000000060100000000000000000000000000000000000000000000000000
00000000000000

  [0:4]   01000000        tag = Some
  [4:36]  4906bb92...     mint_authority pubkey
  [36:44] 0010a5d4e8000000  supply = 1,000,000,000,000 raw units
  [44]    06              decimals = 6
  [45]    01              is_initialized = True
  [46:50] 00000000        freeze_authority = None
```

反序列化：supply 以原始单位表示；人类可读的金额需除以 10^decimals（1,000,000,000,000 / 10⁶ = 1,000,000.00 个代币）。代币账户（每个钱包的余额类型）是 165 字节。

---

## 版本化交易（v0）与 compact-u16

Solana 有两种消息格式。**传统**消息直接以 3 字节头开始。**版本化**消息以 `0x80 | version` 开始，因此 v0 消息以字节 `0x80` 开头。版本 0 在末尾追加了地址查找表（ALT）列表。

```
0x80 = 1000 0000 → high bit: versioned; low 7 bits: version 0
```

### compact-u16

Solana 用于数组长度的变长整数：

| 值 | 编码 |
|-------|----------|
| 0 | `00` |
| 127 | `7f` |
| 128 | `8001` |
| 255 | `ff01` |
| 300 | `ac02` |

0–127 用 1 字节；128–16383 用 2 字节（带续位）。大多数列表都很短，所以这在常见情形下省 1 字节。

### v0 消息组装

来自 `versioned-tx.sh` — 1 个签名、2 个账户、1 条指令的消息：

```
Version prefix:     80                  ← 0x80 | 0
Message header:     010001              ← 1 signer, 0 readonly-signed,
                                          1 readonly-unsigned
Accounts:           02 000102... 000000...   ← compact-u16 count + keys
Blockhash:          5012105b1954fc68a57054beb4c17000b75869a9be4ffc60841c6d7336d9a22e
Instruction:        01 02 00 0c 02 0000006400000000000000
                    program_id_index=1 (System Program)
                    accounts count=2
                    data length=12
                    data: 020000006400000000000000  ← discriminant 2 (Transfer),
                          lamports = 100
ALT count:          00                  ← no tables in this simple tx
```

第一个指令字节是指向消息账户数组的**程序 id 索引**，接着是 compact-u16 的账户索引列表，再是 compact-u16 的数据长度 + 数据。blockhash 来自最近约 150 个区块；交易若未及时被打包就会过期（约 90 秒）。

**Address Lookup Tables**：一个 32 字节的表地址可代表多达 256 个账户，因此大型 DeFi 交易可以引用大量协议账户而不超过 1232 字节的 UDP 数据包大小限制。

```
First byte of the assembled transaction: 0x80
✅ Verified: versioned message, v0
```

---

## Ethereum 与 Solana 的方法比较

| 关注点 | Ethereum | Solana |
|---------|----------|--------|
| 签名算法 | secp256k1 / ECDSA | Ed25519 / EdDSA |
| 确定性签名 | 否（需要安全随机 k） | 是（nonce 由密钥+消息导出） |
| 程序拥有的账户 | 合约中的存储映射 | PDA（曲线外推导地址） |
| 代币标准 | ERC-20（合约代码） | SPL Token（原生程序、二进制状态） |
| 交易序列化 | RLP | Borsh + compact-u16 |
| 签名验证 | EVM 中的 ecrecover | Ed25519 precompile，原生 |

---

## 关键要点

- PDA 在构造上就在曲线外：`SHA256(seeds ‖ bump ‖ program_id ‖ "ProgramDerivedAddress")`，bump 从 255 向下搜索。
- 程序用 `invoke_signed` + 存储的 bump seed 授权 PDA；PDA 不存在私钥。
- ATA 为每个 (钱包, mint) 对提供一个规范代币账户。
- Mint 账户是固定 82 字节的 Borsh 数据块；COption 是 4 字节判别子；supply 是 10^decimals 之上的原始单位。
- v0 = 首字节 `0x80`；compact-u16 用 1 字节编码 0–127。
- ALT 把最多 256 个账户打包在一个 32 字节引用之后，使消息保持在 1232 字节限制之下。
- Ed25519 是确定性的；openssl 需要 `-rawin`；Ed25519Program precompile 通过偏移验证，`0xffff` 意为"本条指令"。

---

## 参考资料

- Solana Docs — https://solana.com/docs（Program Derived Addresses、SPL Token、Versioned Transactions、Ed25519 Program）
- SPL Token Program 源码 — https://github.com/solana-labs/solana-program-library
- Borsh 规范 — https://borsh.io
- RFC 8032 — Ed25519（Edwards-Curve Digital Signature Algorithm）
