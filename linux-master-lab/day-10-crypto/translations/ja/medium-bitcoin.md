# Bitcoin — 中級ラボ学習ガイド

> **出典:** Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5 (Wallets)、Ch. 6 (Transactions)、Ch. 7 (Advanced Transactions and Scripting)、Ch. 9 (The Blockchain)

このガイドは中級ラボの4つのBitcoinスクリプトとUTXOディープダイブを、ラボ実行で得られる実際のhexとアドレスとともに解説します。

---

## ファイルと章のマップ

| ファイル | 説明 | 書籍の章 |
|------|-------------|-------------|
| `bip39-mnemonic.sh` | BIP39 entropy → checksum → 11ビット分割 → 語索引 → PBKDF2シード | Ch. 5 — Mnemonic Code Words |
| `hd-wallet.sh` | HMAC-SHA512マスターキー導出、ハードened vs 通常子鍵、BIP44パス | Ch. 5 — HD Wallets (BIP-32/BIP-44) |
| `script-types.sh` | P2PKH (1...)、P2SH (3...)、P2WPKH (bc1q...) アドレス構築 | Ch. 7 — Advanced Transactions and Scripting |
| `merkle-tree.sh` | double-SHA256 Merkleツリー、複製リーフルール、SPVプルーフ概念 | Ch. 9 — The Blockchain (Merkle Trees) |
| `utxo-model.md` | UTXOディープダイブ: インプット、アウトプット、手数料、お釣り、Ethereumアカウントとの比較 | Ch. 6 — Transactions |

```bash
# Run in this order — bip39 produces the seed hd-wallet consumes
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh
```

---

## BIP39ニーモニック生成

BIP39ニーモニックはウォレットシードの人間が読めるバックアップです。パイプライン:

1. 128ビットのentropyを生成（16ランダムバイト → 12語。256ビット → 24語）。
2. `SHA256(entropy)` を計算し、最初の `ENT/32` ビット（128ビットentropyなら4ビット）をチェックサムとして取る。
3. entropyビット + チェックサムビットを連結 → 132ビット。
4. 11ビットの12グループに分割。各11ビットグループは2048語のBIP39語彙のインデックス（0–2047）。
5. ニーモニックを `PBKDF2-HMAC-SHA512(mnemonic, passphrase, 2048 iterations)` で512ビットシードに伸長。

`bip39-mnemonic.sh` の実行結果から:

```
Entropy (hex, 128 bits):  43cdeea6e5dc45c8be49c3d87f2316b7
SHA256(entropy):          1d814ce7eb701750672006d9318f565d...
Checksum (first 4 bits):  0001

Word  1: bits=01000011110  → index= 542
Word  2: bits=01101111011  → index= 891
Word  3: bits=10101001101  → index=1357
...12 words total (each word encodes 11 bits of the 132)
```

スクリプトが検証する公式BIP39テストベクタ:

```
Mnemonic: abandon abandon abandon abandon abandon abandon
          abandon abandon abandon abandon abandon about
Password: (empty)
PBKDF2-SHA512 seed (64 bytes):
5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc1
9a5ac40b389cd370d086206dec8aa6c43daea6690f20ad3d8d48b2d2ce9e38e4
```

4チェックサムビットはentropyの約1/33を占めるため、入力ミスのある語は復元時に高確率で検出されます。パスフレーズ（「25番目の語」と呼ばれる）は、ニーモニックと一緒に書き留められない第二の秘密を追加します。

---

## BIP32 HDウォレット導出

1つの64バイトシードから鍵ペアの木全体が生成されます。中心的プリミティブはHMAC-SHA512です:

```
I = HMAC-SHA512(key = chain_code, data = parent_key_material || index)
IL (left 32 bytes) = child private key
IR (right 32 bytes) = child chain code
```

マスターキーは固定HMACキーでブートストラップされます:

```
I = HMAC-SHA512(key = 'Bitcoin seed', data = seed)
```

`hd-wallet.sh` から、上のBIP39テストベクタシードを使用:

```
Master private key (IL): ce200fc53474d209adbba6b9b4696a2bc3fb507bfb97ab8f7422aaff29ef459c
Master chain code (IR):  69174b4beb0ad18a6e9eed6c8fcb0f97689fde5262741d2726653e8dfa63a323
Compressed pubkey:       0208456cb247fa452d3e5d5264dfb77802049d23b52ea6c230e932f19e88c8a4c8
hash160(pubkey):         31295dee8f890dad76dfc347ede49002aa6b4c1e
```

### ハードened vs 通常導出

| 導出 | インデックス範囲 | HMACデータ | 親公開鍵から導出可能? |
|---|---|---|---|
| 通常 | 0 … 2³¹−1 | `pubkey (33 bytes) || index` | 可能 |
| ハードened | 2³¹ … 2³²−1 | `0x00 || privkey (32 bytes) || index` | 不可能 |

`0x00` プレフィックスは32バイト秘密鍵を圧縮公開鍵の33バイト幅にパディングし、2つのデータ形式を曖昧さなく区別します。ハードened鍵は親を守ります。漏洩した拡張公開鍵（pubkey + chain code）は通常の子を導出できますがハードenedはできないため、木のセキュリティ境界はハードened階層に置かれます。

### BIP44パス

```
m / purpose' / coin_type' / account' / change / address_index
m / 44'      / 0'         / 0'       / 0      / 0
```

- `44'` — BIP44 purpose
- `0'` — コインタイプ 0 = Bitcoinメインネット
- `0'` — アカウント 0
- `0` — change: 0 = 受取アドレス、1 = お釣りアドレス
- `0` — アドレスインデックス 0

Electrum、Ledger、Trezorのようなウォレットは、このパスを決定論的に再生してシードからウォレット全体を復元します。

---

## スクリプトタイプ: P2PKH、P2SH、P2WPKH

BitcoinのScriptはスタックベースで、意図的に非チューリング完全な言語です。ロッキングスクリプト（`scriptPubKey`）は支払条件にコミットし、アンロッキングスクリプト（`scriptSig`/witness）はそれを満たします。

`script-types.sh` の実行から、すべて1つのキーペアから:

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

バージョンバイト `0x00` が先頭の `1` を生成します。

### P2SH — Pay to Script Hash (BIP16)

P2SHは*redeemスクリプトのハッシュ*にコミットし、条件を使用時まで隠します（マルチシグが古典的使用例）:

```
Redeem script (1-of-1 multisig):
5121024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf5451ae
  OP_1 (0x51) <pubkey> OP_1 (0x51) OP_CHECKMULTISIG (0xae)

hash160(redeemScript) = a6b3de95d8e2620425c1a51fc210932176b8147d
scriptPubKey: a914a6b3de95d8e2620425c1a51fc210932176b8147d87
Address = Base58Check(0x05 || hash160) = 3GtTZwLrVTggntUsZWbzRPCj3txSui7Mm1
```

バージョンバイト `0x05` が先頭の `3` を生成します。

### P2WPKH — Pay to Witness Public Key Hash (SegWit, BIP141)

```
scriptPubKey = OP_0 <20-byte witness program>
hex: 0014d2ebe57d8bc5fe5751c45babb3d535fe26116f82
```

`0x00` はウィットネスバージョン、`0x14` は20バイトのhash160をプッシュします。Bech32エンコード（BIP173）は、5ビットグループ変換と `bc` のhuman-readableパートに対するBCHチェックサムでこれを `bc1q...` アドレスに変えます。SegWitは署名データを別のウィットネスフィールドに移し、トランザクション可変性を修正し、weight計算でウィットネスバイトを割り引きます（下のUTXOセクション参照）。

---

## MerkleツリーとSPVプルーフ

すべてのブロックヘッダーは全トランザクションにコミットする32バイトのMerkleルートを運びます。各内部ノードは:

```
node = SHA256(SHA256(left || right))
```

**奇数レベルルール:** レベルのノード数が奇数のとき、最後のノードが複製されます。このSatoshiクライアントルールがCVE-2012-2459（Merkleツリー可変性）の原因だったため、SPVクライアントはTXID一意性も検証しなければなりません。

`merkle-tree.sh` から（5葉、複製イベント2回）:

```
Level 1: b848364e57d18acd...  94f482e7a33133b6...  1a8d7b67833ca467...
Level 2: 7ed712814b3876463ae3a583777f2b7cd17fd8f8838e73eb5c81b5ff1ca37a9d
         fe766c04d834cd050976f729154cd64d0886910520382a7fd96844ebfcfe0297
MERKLE ROOT: dd37c8850d658b39db71aa00d1e8354c952c6070aebfcdc46d095de074bf9c73
```

TXID 2のSPVプルーフには3つの兄弟ハッシュしか不要です。`O(log2 N)`、4096トランザクションブロックで約12ハッシュ。SPVクライアント（BIP37、BIP157/158のブロックフィルタ）は、ブロックをダウンロードせずに80バイトのブロックヘッダー内のMerkleルートに対してトランザクション包含を検証します。

---

## UTXOモデル — 実例

> Mastering Bitcoin Ch. 6。完全な解説は `medium/bitcoin/utxo-model.md`。

Bitcoinにはアカウントも残高もなく、未使用トランザクションアウトプット（UTXO）だけがあります。各UTXOはスクリプトにロックされた分割不可能なsatoshiのかたまりです。ウォレット残高は自分の鍵が使えるUTXOの合計です。

### 3インプット、2アウトプットのトランザクション

Aliceが所有する3つのUTXOから0.75 BTCをBobに送ります:

| UTXO | txid | vout | 額 (satoshis) |
|------|------|------|------------------|
| A | `aa1234...` | 0 | 30,000,000 (0.30 BTC) |
| B | `bb5678...` | 1 | 25,000,000 (0.25 BTC) |
| C | `cc9abc...` | 0 | 22,000,000 (0.22 BTC) |
| **合計イン** | | | **77,000,000 (0.77 BTC)** |

| アウトプット | 受取人 | 額 (satoshis) |
|--------|-----------|------------------|
| 0 | Bob（支払い） | 75,000,000 (0.75 BTC) |
| 1 | Alice（お釣り） | 1,800,000 (0.018 BTC) |
| **合計アウト** | | **76,800,000 (0.768 BTC)** |

```
fee = sum(inputs) − sum(outputs)
fee = 77,000,000 − 76,800,000
fee = 200,000 satoshis (0.002 BTC)
```

手数料は暗黙的です。生トランザクションに手数料フィールドはありません。マイナーはインプットがアウトプットを超える分を回収します。アウトプットがインプットを超えるトランザクションは無効です。

### お釣りとコイン選択

UTXOは部分的に使えないため、Aliceは0.77 BTC全てを使い、0.018 BTCをお釣りとして新しいHDお釣りアドレスに自分へ送ります。ウォレットのコイン選択は、手数料サイズ（少ないインプット = 小さい取引 = 低い手数料）とプライバシー（UTXO結合は所有者を公開リンクする）のトレードオフです。

### Coinbase成熟

ブロックの最初のトランザクション（coinbase）はインプットを持たず、ブロック補助金（2024年半減後3.125 BTC）とすべての手数料を鋳造します。そのアウトプットはさらに100ブロックが承認されるまで使用できず、新しく鋳造されたコインのリオルグ関連二重使用を防ぎます。

### UTXO vs アカウントモデル

| 側面 | Bitcoin (UTXO) | Ethereum (アカウント) |
|--------|---------------|-------------------|
| 基本単位 | 未使用アウトプット | アカウント残高 |
| 並列性 | 容易 — UTXOは独立 | 困難 — 共有状態 |
| プライバシー | 良い — 多数のアドレスが自然 | 悪い — 1アドレス再利用 |
| 二重使用防止 | UTXOは1回だけ使用 | Nonceがリプレイ防止 |
| ライトクライアント証明 | Merkle包含証明 | ステートトライ証明 |

### SegWitトランザクションweight

BIP141（2017年）以降、サイズはバイトではなくweightで測られます:

```
weight = base_size × 4 + witness_size × 1
```

シンプルなP2WPKH送金: base ~41バイト（weight 164）+ witness ~107バイト（weight 107）= 271 vbytes。レガシーP2PKHの~192バイトと比較。ウィットネスデータは¼ weightで数えられるため、SegWitはその利用者の実効手数料を下げ、実効ブロック容量を~1.7–2 MBに引き上げました。

---

## 主要ポイント

- 128ビットentropy + 4チェックサムビット = 132ビット = 12 × 11ビット語インデックス。
- リテラルキー `'Bitcoin seed'` によるHMAC-SHA512がBIP32マスターキーをブートストラップ。chain codeが一方向の調整です。
- ハードened（`i ≥ 2³¹`）の子は親公開鍵から導出できない。通常の子はできる。
- P2PKH/P2SH/P2WPKHの違いは、スクリプトが*何に*コミットするかだけ: 公開鍵ハッシュ、redeemスクリプトハッシュ、またはウィットネスプログラム。
- Merkleツリーはdouble-SHA256を使い、奇数レベルで最後のノードを複製する。
- 手数料は暗黙的: `fee = sum(inputs) − sum(outputs)`。
- SegWitで weight `= base × 4 + witness × 1`。

---

## 参考文献

- Mastering Bitcoin, 3rd ed., Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- BIP-32, BIP-39, BIP-44 — https://github.com/bitcoin/bips
- BIP-141 (SegWit), BIP-173 (Bech32) — https://github.com/bitcoin/bips
- CVE-2012-2459 — Merkleツリー可変性の背景
