# Ethereum — 中級ラボ学習ガイド

> **出典:** Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5 (Keys, Addresses, Digital Signatures)、Ch. 8 (Smart Contracts)、Appendix B (RLP Encoding)

このガイドはkeystore生成、RLPとトランザクションエンコード、EIP-712型付き署名、ABI calldataを、ラボ実行の実際のhexとともに解説します。

---

## ファイルと章のマップ

| ファイル | 説明 | 書籍の章 |
|------|-------------|-------------|
| `keystore.sh` | secp256k1鍵 → keccak256 → EIP-55アドレス → scrypt KDF → keystore JSON | Ch. 5 — Keys, Addresses |
| `rlp-encode.sh` | PythonでのRLPエンコード規則、完全なレガシー取引のエンコード、署名ハッシュ | Appendix B — RLP Encoding |
| `tx-structure.md` | レガシー vs EIP-1559取引フィールド、v式、ecrecover、型付きエンベロープ | Ch. 5 — Digital Signatures |
| `eip712-sign.sh` | EIP-712 typeHash、domainSeparator、hashStruct、0x1901プレフィックス、署名 | Ch. 5 — EIP-712 Typed Data |
| `abi-encode.sh` | 関数セレクタ、静的ABIエンコード、動的（string）head/tail | Ch. 8 — Smart Contracts |

```bash
bash ethereum/keystore.sh      # keypair + keystore JSON structure
bash ethereum/rlp-encode.sh    # legacy transaction RLP encoding
bash ethereum/eip712-sign.sh   # build and sign a typed-data hash
bash ethereum/abi-encode.sh     # ERC-20 transfer() calldata
```

---

## keccak256 — 正しいハッシュ

Ethereumは**keccak256**を使います。NISTが異なるドメイン分離パディングでSHA-3を確定させる前の、元のKeccak投稿です。Pythonの `hashlib.sha3_256` はSHA3-256で、同じ入力に**異なる出力**を生成します。ラボは `pycryptodome` を使います:

```python
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(data)
k.digest()
```

`sha3_256` で計算されたアドレスやセレクタは単純に誤りになります。

---

## アドレス導出とEIP-55

1. secp256k1秘密鍵（32バイト）を生成。
2. **非圧縮**公開鍵（65バイト）を導出し、`04` プレフィックスを除去 → 64バイトの生 (x, y)。
3. `keccak256(pubkey)` → **最後の20バイト** = 生アドレス。
4. EIP-55混合ケースチェックサムを適用。

`keystore.sh` の実行から:

```
Private key: d84a19f388711e7339dba56dbc80c7da9591ac0ffef0e65ee5f46d0e8703865b
Pubkey x:    513a56ebeecba85fa28d3fe61b2f6609bcf7cad2178b15ccbffc9cc9edd39e25
Pubkey y:    87d6ce1ef81108d9dd4e80c19667d4325d9ec19cfe7ca1f23ca73a4366b33cff
keccak256(pubkey): de99349acd6c0664d0ecd3b78a59ba3c311de0d4cddbc6f8f034541dc0801f16
Raw address:       8a59ba3c311de0d4cddbc6f8f034541dc0801f16
EIP-55:            0x8A59ba3c311DE0d4CddbC6F8F034541DC0801f16
```

**EIP-55ルール:** アドレスを小文字化し、`keccak256(小文字hex文字列)` を計算し、対応するハッシュニブルが ≥ 8 である各hex文字を大文字化します。これでチェックサムが文字ケースに組み込まれます。チェックサム付きアドレスのタイポはハッシュチェックに失敗します。

---

## Keystore (Web3 Secret Storage v3)

keystoreファイルは秘密鍵をAES-128-CTRで暗号化し、暗号化鍵は**scrypt**でパスワードから伸長されます:

```
derived_key = scrypt(password, salt, n, r, p, dklen=32)
cipher_key  = derived_key[0:16]
MAC         = keccak256(derived_key[16:32] || ciphertext)
```

ラボから（速度のため n=1024。本番は n=262144）:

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

デモは**改ざんテスト**で終わります。暗号文1バイトを反転するとMACチェックが失敗します。MACがなければ誤った秘密鍵が黙って復号されるでしょう。MACは完全性の層、scryptは総当たりコストの層です。

---

## RLPエンコーディング

RLP（Recursive Length Prefix）はEthereumの普遍的シリアライゼーションです。トランザクション、ブロック、ステートトライノード、レシート、devp2pメッセージがすべて使います。型はバイト列とリストの2つだけで、型タグは先頭バイトに埋め込まれます:

| 規則 | 入力 | 出力 |
|------|-------|--------|
| 1 | 単一バイト 0x00–0x7f | それ自身（`0x01` → `01`） |
| 2 | 0–55バイトの文字列 | `0x80+len` + データ（`'dog'` → `83646f67`） |
| 3 | 55バイト超の文字列 | `0xb7+len_of_len` + len + データ |
| 4 | ペイロード ≤ 55バイトのリスト | `0xc0+total_len` + items |
| 5 | ペイロード > 55バイトのリスト | `0xf7+len_of_len` + len + items |

整数は先行ゼロを除去したビッグエンディアン最小バイトで、**整数0は空文字列 `0x80` としてエンコードされ、`0x00` ではない**です。

### 完全なレガシー取引エンコード（EIP-155、chainId = 1）

フィールド: nonce=0、gasPrice=20 Gwei、gasLimit=21000、to=`d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`、value=1 ETH、data空。EIP-155はハッシュ前に `[chainId, 0, 0]` を追加します:

```
RLP encoded tx (45 bytes):
ec808504a817c80082520894d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c880de0b6b3a764000080018080

First byte 0xec = 0xc0 + 0x2c → short list, payload 44 bytes
Signing hash = keccak256(RLP tx):
45b62aaa50b56f800f4701f9fc62b1daea3c70b61e69abc906f8fb6e05e9888c
```

---

## `v` フィールドとEIP-155リプレイ保護

ECDSAリカバリは0か1の `recovery_id` を返します。EIP-155以前:

```
v = 27 + recovery_id          → 27 or 28
```

同じ署名済みトランザクションは任意のフォークでリプレイ可能でした。EIP-155（Spurious Dragon、2016年10月）はchain IDを `v` に折り込みます:

```
v = chainId × 2 + 35 + recovery_id
```

| チェーン | chainId | recovery_id 0 | recovery_id 1 |
|-------|---------|--------------|---------------|
| メインネット | 1 | v = 37 | v = 38 |
| Goerli | 5 | v = 45 | v = 46 |

メインネットの取引（v=37/38）はBSC（chainId 56）で無効です。リカバリが異なる送信者を返すか完全に失敗するためです。

### ecrecover — 送信者の由来

トランザクションは送信者の公開鍵を**含みません**。ノードが計算します:

1. `v` から `recovery_id` を抽出。
2. secp256k1上の `(r, s, hash)` から公開鍵をリカバリ。
3. `keccak256(pubkey)` → 最後の20バイト = 送信者アドレス。

鍵を埋め込むより取引あたり約33バイト節約します。

---

## EIP-1559（Type 2）とEIP-2718

EIP-1559（Londonハードフォーク、2021年8月）は `gasPrice` を次で置き換えます:

| フィールド | 説明 |
|-------|-------------|
| `chainId` | 明示的、もはや `v` にエンコードされない |
| `maxPriorityFeePerGas` | マイナーへのチップ |
| `maxFeePerGas` | ガスあたり総手数料の上限 |
| `accessList` | 事前ウォームされた `[address, [storageKeys]]` エントリ |

```
effective_fee = min(maxFeePerGas, baseFee + maxPriorityFeePerGas)
```

`baseFee` は焼却されます。priority feeだけがマイナーに届きます。type-2取引の `v` は単に0か1です（recovery_id、chainエンコードなし）。

**EIP-2718**はすべてを型付きエンベロープで包みます:

```
typed_tx = type_byte || rlp(fields)

Legacy  — no prefix (starts 0xc0–0xff, an RLP list byte)
Type 1  — 0x01 (EIP-2930, access list)
Type 2  — 0x02 (EIP-1559)
```

### 署名の実例

chainId 1、nonce 5、gasPrice 20 Gwei、gasLimit 21000、to `0xd3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`、value 1 ETH:

```
Step 1  signing_hash = keccak256(rlp([nonce, gasPrice, gasLimit,
                                       to, value, data, chainId, 0, 0]))
Step 2  (r, s, rec_id) = secp256k1_sign(signing_hash, privkey)
        v = 1 × 2 + 35 + rec_id  →  37 or 38
Step 3  raw_tx = rlp([nonce, gasPrice, gasLimit, to, value, data, v, r, s])
        tx_hash = keccak256(raw_tx)      ← the block-explorer hash
```

---

## EIP-712型付きデータ署名

EIP-712によりウォレットは不透明なハッシュではなく構造化データ（"Transfer to: 0xd3cd... Amount: 1 ETH"）を表示できます。3層の分離:

- **typeHash** — 構造スキーマにコミット（型混乱を防止）。
- **domainSeparator** — dApp名 + chainIdにコミット（クロスアプリ署名リプレイを防止）。
- **`0x1901` プレフィックス** — EIP-191バイト `0x19` + `0x01`。署名バイトが有効なRLP取引になるのを防止。

`eip712-sign.sh` の実行から（ドメイン `LabDApp`、chainId 1）:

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

ウォレットは32バイトの最終ハッシュを**直接**署名します。opensslでは `pkeyutl -sign -rawin` で、`dgst -sha256 -sign` ではありません。後者は事前ハッシュし無効な署名を生成します。ラボは最後に生ハッシュに対して署名を検証します。

---

## ABIエンコーディング

ABIはコントラクトのバイナリ呼び出し規約です。calldataは `[4バイトセレクタ][エンコード済み引数]` で、セレクタは `keccak256(正規シグネチャ)` の最初の4バイトです。

### 静的: transfer(address,uint256)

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

### 動的: setMessage(string)

動的型（string、bytes、配列）はhead/tailエンコードを使います。headの32バイトオフセットがtailの `length + data` を指します:

```
selector:  368b8772
offset:    0000...0020   (32 — data starts right after the head)
length:    0000...000e   (14 bytes)
data:      48656c6c6f20457468657265756d  'Hello Ethereum' + zero padding
```

静的型は常にちょうど32バイトを占有します。`address` は**左**ゼロパディングです（バイト列ではなく符号なし整数のため）。

---

## 主要ポイント

- keccak256 ≠ SHA3-256 — パディングが異なる。pycryptodomeのkeccakを使う。
- アドレス = keccak256（04プレフィックスなしの非圧縮公開鍵）の最後の20バイト。
- EIP-55チェックサムは文字ケースに宿り、小文字形のkeccak256で検証される。
- RLPは文字列とリストだけ。整数0は空文字列（0x80）。
- EIP-155: `[chainId, 0, 0]` を追加して署名し、`v` で置き換えて公開。`v = chainId × 2 + 35 + recovery_id`。
- ecrecoverが送信者を再構築 — 公開鍵はオンチェーンに保存されない。
- EIP-712最終ハッシュ = `keccak256(0x1901 || domainSeparator || hashStruct)`、生で署名。
- ABI: セレクタ + 32バイトスロット。動的型はoffset+length+data。

---

## 参考文献

- Mastering Ethereum, Antonopoulos & Wood — Ch. 5, 6, 8, Appendix B
- EIP-55, EIP-155, EIP-712, EIP-1559, EIP-2718 — https://eips.ethereum.org
- Web3 Secret Storage Definition (keystore v3) — https://github.com/ethereum/wiki
