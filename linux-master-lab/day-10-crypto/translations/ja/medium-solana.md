# Solana — 中級ラボ学習ガイド

> **出典:** Solana Documentation — https://solana.com/docs（PDAs、SPL Token、Versioned Transactions、Ed25519 Program）

このガイドはSolanaの暗号プリミティブをカバーします。Program Derived Addresses、SPL Token Mintのバイナリレイアウト、バージョン付き（v0）トランザクション構築、ネイティブprecompileレイアウトでのEd25519署名。すべてラボ実行の実際のバイト付きです。

---

## ファイルとドキュメントのマップ

| ファイル | 説明 | ドキュメント参照 |
|------|-------------|---------------|
| `pda-derive.sh` | SHA256(seeds ‖ bump ‖ program_id ‖ "ProgramDerivedAddress")、bump探索、オフカーブチェック | Solana Docs — Program Derived Addresses |
| `spl-token.sh` | MintアカウントのBorshレイアウト（82バイト）、COption、struct pack/unpack、ATA概念 | Solana Docs — SPL Token Program |
| `versioned-tx.sh` | v0メッセージ構築: バージョンプレフィックス、compact-u16、ヘッダー、アカウント、インストラクション、ALTs | Solana Docs — Versioned Transactions |
| `ed25519-verify.sh` | opensslでのEd25519署名+検証、改ざんテスト、Ed25519Programインストラクションデータレイアウト | Solana Docs — Ed25519 Program |

```bash
# Run in this order — simplest first
bash solana/ed25519-verify.sh   # core Ed25519 sign/verify
bash solana/pda-derive.sh       # the off-curve search loop
bash solana/spl-token.sh        # binary account layout
bash solana/versioned-tx.sh     # full v0 transaction assembly
```

前提条件: `openssl` 3.x（`genpkey` のEd25519サポート）、`python3` 3.10+、バイナリレイアウト作業には標準ライブラリの `struct`/`hashlib` のみ。

---

## Ed25519署名

すべてのSolanaウォレットキーペアは**Ed25519**キーペアです。GF(2²⁵⁵−19)上のTwisted Edwards曲線で、決定論的署名です。nonceは鍵+メッセージから（内部的にSHA-512）導出されるため、同じ鍵とメッセージは常に同じ署名を生成します。安全なランダム `k` が必要なsecp256k1 ECDSAと異なります。

`ed25519-verify.sh` の実行から:

```
Public key (32 bytes): 14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message: 'Authorize transfer of 50 SOL'

Signature (64 bytes):
587d6d58feaf2460f095e91b428decc9ea2759b1075f2e4f5a96b2bed8cea590
3bea188a0f7426ffa8e33ef3caf9b36bfcd7ed5f5ee537cdfa30641a4bf9b109

✅ Verified
Tampered message → ❌ verification fails (one bit is enough)
```

opensslの癖: Ed25519は `pkeyutl -sign -rawin` で署名しなければなりません。`-rawin` なしではopensslは入力を事前ハッシュし、Ed25519は既にメッセージを内部でハッシュしています。事前ハッシュされた署名は単純に誤りです。

```bash
# Generate and use an Ed25519 keypair
openssl genpkey -algorithm ed25519 -out ed-priv.pem
openssl pkey -in ed-priv.pem -pubout -out ed-pub.pem

# Sign raw message bytes (no pre-hash)
openssl pkeyutl -sign -inkey ed-priv.pem -rawin -in msg.txt -out sig.bin
openssl pkeyutl -verify -pubin -inkey ed-pub.pem -rawin -in msg.txt -sigfile sig.bin
```

### Ed25519Programインストラクションデータレイアウト

Solanaの `Ed25519SigVerify111...111` プログラムは**ネイティブprecompile**です。BPFバイトコードではなくSolanaランタイム（Rust）で動くため、署名検証にBPFコンピュートを消費しません。インストラクションデータは16バイトのヘッダーと、それに続く（または参照する）署名・公開鍵・メッセージです:

```
Header (16 bytes): 01ff1000ffff5000ffff70001c00ffff
Signature (64 B):  587d6d58feaf2460f095e91b428decc9...
Pubkey  (32 B):    14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message (28 B):     417574686f72697a65207472616e73666572206f6620353020534f4c
Total: 140 bytes
```

ヘッダーフィールド:

| フィールド | デモ値 | 意味 |
|-------|-----------|---------|
| num_signatures | 1 | 検証する署名の数 |
| padding | 0xff | 未使用 |
| sig_offset | 16 | 署名はヘッダーの直後 |
| sig_ix_index | 0xffff | データは**この**インストラクション内 |
| pubkey_offset | 80 | ヘッダー（16）+ 署名（64）の後 |
| pubkey_ix_index | 0xffff | このインストラクション |
| msg_offset | 112 | ヘッダー + 署名 + 公開鍵の後 |
| msg_size | 28 | メッセージ長 |
| msg_ix_index | 0xffff | このインストラクション |

ixインデックスとしての `0xffff` は「この同じインストラクション内」を意味し、他のインデックスは別のインストラクションのデータを指します。これが1トランザクションでの複数署名のバッチ検証の仕組みです。1つでも検証が失敗するとトランザクション全体が失敗します。

---

## Program Derived Addresses (PDA)

PDAは**秘密鍵を持たない**決定論的アカウントアドレスです。意図的にオフカーブの点なので、いかなるEd25519署名もそれを承認できません。所有プログラムだけが、元のシードと `invoke_signed` で代わりに行動できます。

```
PDA = SHA256(seed_1 ‖ seed_2 ‖ ... ‖ bump ‖ program_id ‖ b"ProgramDerivedAddress")
```

**bump seed**探索は255から開始し、ハッシュが有効なEd25519点でなくなるまで減らします:

```
bump=255: 7f805b9ddcfbb223348de2a0876ef58f...  on_curve=False
✅ Off-curve point found at bump=255 (typical — 1–2 tries)

PDA: 7f805b9ddcfbb223348de2a0876ef58f80f4e0caf5acc71fa0d78fb0b854ee97
```

bumpは保存され再利用されます。実行時に再探索は不要です。ラボの曲線チェックはデモ用の近似で、本番のSolanaは `curve25519-dalek` の `CompressedEdwardsY::decompress()` を完全なオフカーブテストに使います。

### Associated Token Accounts (ATA)

ATAは (ウォレット、ミント) ペアの正準トークンアカウントで、ATAプログラムが次のシードで導出するPDAです:

```
seeds = [ wallet_address (32 B), token_program_id (32 B), mint_address (32 B) ]
pda   = find_program_address(seeds, ata_program_id)
```

したがって各ウォレットはトークン種類ごとにちょうど1つの正準アカウントを持ちます。送信者は「どのアカウントを使うの?」と聞く必要がありません。

---

## SPL Token Mintアカウントレイアウト

Solanaのアカウントデータは**Borsh**でシリアライズされた生のバイナリです。トークンエコシステムには3種のアカウントがあります。Mint（トークンを記述）、Token（所有者ごとの残高）、ウォレット（SOLを保持するシステムアカウント）。

Mintアカウントはちょうど**82バイト**です:

| オフセット | バイト | フィールド | 備考 |
|--------|-------|-------|-------|
| 0 | 4 | mint_authorityタグ | COption: `01000000` = Some、`00000000` = None |
| 4 | 32 | mint_authority公開鍵 | ed25519公開鍵、Noneならゼロ |
| 36 | 8 | supply | u64リトルエンディアン |
| 44 | 1 | decimals | u8（6 = USDC風） |
| 45 | 1 | is_initialized | bool |
| 46 | 4 | freeze_authorityタグ | COption判別子 |
| 50 | 32 | freeze_authority公開鍵 | Noneならゼロ |

**COption**は1バイトのRust `Option`タグではなく、4バイトのu32 Borsh判別子を使うことに注意してください。

`spl-token.sh` の実行から（mint authority `4906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9`、supply 1,000,000,000,000生単位、decimals 6）:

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

デシリアライズ: supplyは生単位です。人間可読の量は 10^decimals で割ります（1,000,000,000,000 / 10⁶ = 1,000,000.00トークン）。トークンアカウント（ウォレットごとの残高種）は165バイトです。

---

## バージョン付きトランザクション（v0）とcompact-u16

Solanaには2つのメッセージ形式があります。**レガシー**メッセージは3バイトのヘッダーで直接始まります。**バージョン付き**メッセージは `0x80 | version` で始まるため、v0メッセージはバイト `0x80` で始まります。バージョン0は末尾にAddress Lookup Table（ALT）リストを追加します。

```
0x80 = 1000 0000 → high bit: versioned; low 7 bits: version 0
```

### compact-u16

配列長のためのSolanaの可変長整数:

| 値 | エンコード |
|-------|----------|
| 0 | `00` |
| 127 | `7f` |
| 128 | `8001` |
| 255 | `ff01` |
| 300 | `ac02` |

0–127は1バイト。128–16383は2バイト（継続ビット付き）。ほとんどのリストは短いため、通常ケースで1バイト節約します。

### v0メッセージ組み立て

`versioned-tx.sh` から — 1署名、2アカウント、1インストラクションのメッセージ:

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

最初のインストラクションバイトはメッセージのアカウント配列への**プログラムidインデックス**で、その後compact-u16のアカウントインデックスリスト、compact-u16のデータ長+データが続きます。ブロックハッシュは直近約150ブロックから来ます。時間内に含まれないトランザクションは（約90秒で）失効します。

**Address Lookup Tables**: 1つの32バイトのテーブルアドレスが最大256アカウントを代弁するため、大きなDeFiトランザクションは1232バイトのUDPパケットサイズ上限を超えずに多数のプロトコルアカウントを参照できます。

```
First byte of the assembled transaction: 0x80
✅ Verified: versioned message, v0
```

---

## Ethereum vs Solanaのアプローチ

| 関心事 | Ethereum | Solana |
|---------|----------|--------|
| 署名アルゴリズム | secp256k1 / ECDSA | Ed25519 / EdDSA |
| 決定論的署名 | 不可（安全なランダムkが必要） | 可（nonceは鍵+メッセージから） |
| プログラム所有アカウント | コントラクト内のストレージマッピング | PDA（オフカーブ導出アドレス） |
| トークン標準 | ERC-20（コントラクトコード） | SPL Token（ネイティブプログラム、バイナリ状態） |
| 取引シリアライゼーション | RLP | Borsh + compact-u16 |
| 署名検証 | EVM内のecrecover | Ed25519 precompile、ネイティブ |

---

## 主要ポイント

- PDAは構成上オフカーブ: `SHA256(seeds ‖ bump ‖ program_id ‖ "ProgramDerivedAddress")`、bumpは255から下へ探索。
- プログラムは保存されたbump seedと `invoke_signed` でPDAを承認。PDAに秘密鍵は存在しない。
- ATAは各 (ウォレット、ミント) ペアに1つの正準トークンアカウントを与える。
- Mintアカウントは固定82バイトのBorsh blob。COptionは4バイト判別子。supplyは10^decimals分の生単位。
- v0 = 先頭バイト `0x80`。compact-u16は0–127を1バイトで。
- ALTは1つの32バイト参照の後ろに最大256アカウントを詰め、メッセージを1232バイト未満に保つ。
- Ed25519は決定論的。opensslには `-rawin` が必要。Ed25519Program precompileはオフセットで検証し、`0xffff` は「このインストラクション」を意味。

---

## 参考文献

- Solana Docs — https://solana.com/docs（Program Derived Addresses、SPL Token、Versioned Transactions、Ed25519 Program）
- SPL Token Programソース — https://github.com/solana-labs/solana-program-library
- Borsh仕様 — https://borsh.io
- RFC 8032 — Ed25519（Edwards-Curve Digital Signature Algorithm）
