# 中級ブロックチェーン暗号ラボ — 学習ガイド

> **出典:** Mastering Bitcoin (Andreas M. Antonopoulos)、Mastering Ethereum (Antonopoulos & Gavin Wood)、Solana Documentation (https://solana.com/docs)

このガイドは中級ラボ全体をカバーします。何を土台にするか、どう実行するか、各スクリプトが何を教えるか。中級ラボは初級ラボ（`../blockchain/`）と上級ラボ（`../advanced/`）の中間に位置します。ここにあるすべての概念は、上記3つの出典の正典的章から引用されています。

---

## 前提条件

| ツール | 必要バージョン | 確認方法 |
|------|-----------------|-------|
| openssl | 3.x | `openssl version` |
| python3 | 3.10+ | `python3 --version` |
| pycryptodome | 任意 | `python3 -c "from Cryptodome.Hash import keccak"` |
| base58 (Python) | 任意 | `python3 -c "import base58"` |

すべてのスクリプトはオフラインで動作します。ネットワーク接続もチェーン状態もテストネット資金も不要です。すべての鍵・署名・ハッシュはスクリプトの隣の `generated/` サブディレクトリ内でローカルに生成されます。

```bash
# Verify all prerequisites in one go
openssl version
python3 --version
python3 -c "from Cryptodome.Hash import keccak; print('pycryptodome OK')"
python3 -c "import base58; print('base58 OK')"
```

---

## ディレクトリマップ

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

## 学習目標

| 概念 | スクリプト | 書籍 / ドキュメントの章 |
|---------|--------|---------------------|
| BIP39 ニーモニック entropy → words | `bitcoin/bip39-mnemonic.sh` | MB Ch. 5 — Mnemonic Code Words |
| BIP32 HDウォレット鍵導出 | `bitcoin/hd-wallet.sh` | MB Ch. 5 — HD Wallets |
| Bitcoin スクリプトタイプ (P2PKH/P2SH/P2WPKH) | `bitcoin/script-types.sh` | MB Ch. 7 — Transactions |
| Bitcoin Merkleツリー構築 | `bitcoin/merkle-tree.sh` | MB Ch. 9 — The Blockchain |
| UTXOモデル、手数料、SegWit weight | `bitcoin/utxo-model.md` | MB Ch. 6 — Transactions |
| Ethereum keystore + EIP-55チェックサム | `ethereum/keystore.sh` | ME Ch. 5 — Keys, Addresses |
| RLPエンコーディング + EIP-155リプレイ保護 | `ethereum/rlp-encode.sh` | ME Appendix B, Ch. 5 |
| Ethereum トランザクションのフィールド構造 | `ethereum/tx-structure.md` | ME Ch. 5 — Digital Signatures |
| EIP-712 型付きデータ署名 | `ethereum/eip712-sign.sh` | ME Ch. 5 — EIP-712 |
| ABI calldataエンコーディング | `ethereum/abi-encode.sh` | ME Ch. 8 — Smart Contracts |
| Solana PDA導出 + bump seed | `solana/pda-derive.sh` | Solana Docs — PDAs |
| SPL Token Mintアカウントレイアウト | `solana/spl-token.sh` | Solana Docs — SPL Token |
| バージョン付きトランザクション (v0) 構築 | `solana/versioned-tx.sh` | Solana Docs — Versioned Tx |
| Ed25519署名 + precompileレイアウト | `solana/ed25519-verify.sh` | Solana Docs — Ed25519 Program |

各行が完全なフィードバックループです。章を読み、スクリプトを実行し、hex出力を読み、書籍のアルゴリズム解説と照合して検証します。

---

## ラボの実行方法

各チェーンのスクリプトを順番に実行します。Bitcoinを最初に。`bip39-mnemonic.sh` が `hd-wallet.sh` が消費するシード語彙を生成するため、スクリプトは自己完結型ですが、物語の流れのために順序が重要です。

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

2つの `.md` ディープダイブ（`bitcoin/utxo-model.md` と `ethereum/tx-structure.md`）は読み物でスクリプトではありません。実行と並行して開いて読んでください。

フル実行時のノート:

- `bip39-mnemonic.sh` は公式BIP39テストベクタ（`abandon × 11 + about` → `5eb00bbd...` で始まる64バイトシード）を検証し、PBKDF2結果を出力します。
- `hd-wallet.sh` は同じテストベクタシードを使い、BIP32マスターキー `ce200fc53474d209...` を導出し、パス `m/44'/0'/0'/0/0` を辿ります。
- `script-types.sh` は1つのキーペアから P2PKHアドレス（`1LEFVf6gvK84Y...`）、P2SHアドレス（`3GtTZwLrVTgg...`）、P2WPKHウィットネスプログラムを構築します。
- `merkle-tree.sh` は5葉のツリー（奇数 → 最終ノード複製ルール）を構築し、ルート `dd37c8850d658b39...` を出力します。
- Ethereumスクリプトはそれぞれ検証ステップで終わります。keystoreのMAC往復、EIP-712の署名検証、RLPとABIのバイト数チェック。
- Solanaスクリプトは改ざんテスト（Ed25519の誤メッセージ拒否）と構造チェック（v0メッセージの先頭バイト `0x80`）で終わります。

---

## 初級ラボに対して「中級」が加えるもの

初級ラボ（`../blockchain/`）はプリミティブを切り離して扱います。文字列のハッシュ、secp256k1鍵の生成、メッセージの署名、ペイロードのbase58エンコード。中級ラボはそれらのプリミティブを、実際のウォレットやノードが使う構造へと組み立てます:

- **ウォレット**: BIP39ニーモニックとBIP32 HD導出。12/24語のバックアップフレーズの背後にある仕組み。
- **アドレス**: 完全なP2PKH/P2SH/P2WPKHスクリプト構築と、keccak256 → EIP-55 Ethereumチェックサムアドレス。
- **トランザクション**: RLPエンコードされたレガシー取引、EIP-155リプレイ保護、EIP-1559動的手数料、Solanaのv0メッセージ形式。
- **検証**: MerkleツリーとSPVプルーフ（ライトクライアントがフルブロックなしにどう信頼するか）、Ed25519 precompileレイアウト（Solanaがネイティブに署名を検証する方法）。
- **バイナリ形式**: ABI calldata、BorshシリアライズされたSPL Mintアカウント、compact-u16。ブロックエクスプローラやトランザクションhexダンプで目にするエンコーディング。

要するに、初級ラボは「ハッシュと署名とは何か?」に答え、中級ラボは「Bitcoin、Ethereum、Solanaはそれらを実際どう使うか?」に答えます。

---

## 上級ラボで扱う内容

上級ラボ（`../advanced/`）はこの軌道を続けます:

- **Bitcoin Taproot** — Schnorr署名、MAST、key-path vs script-path使用。
- **Ethereumステートトライ** — Merkle Patricia Trie構造とMPTインクルージョン証明。
- **Solanaアカウント圧縮** — Merkleツリーステート、concurrent merkle trees。
- **クロスチェーンブリッジ** — しきい値署名方式とそのトラストモデル。

---

## 学習チェックリスト

- [ ] なぜ128ビットのentropyがちょうど12語のBIP39語を生成するか説明する。
- [ ] マスターキーからハードened子鍵を導出し、`0x00` プレフィックスがハードenedと通常導出で異なる理由を述べる。
- [ ] 公開鍵からP2PKHアドレスを構築し、バージョンバイトを検証する。
- [ ] 5葉のMerkleツリーを辿り、最終ノード複製ルールを説明する。
- [ ] 手数料フィールドなしにインプットとアウトプットから取引手数料を計算する。
- [ ] EIP-55チェックサム付きアドレスを生成し、keccak256ルールを説明する。
- [ ] レガシー取引をRLPエンコードし、EIP-155 chainIdフィールドを特定する。
- [ ] EIP-155の `v` 式を述べ、各項が何から守るかを説明する。
- [ ] typeHash + domainSeparatorからEIP-712署名ハッシュを組み立てる。
- [ ] `transfer(address,uint256)` をABIエンコードし、68バイトを数える。
- [ ] PDAを導出し、bump seedと、それがなぜオフカーブでなければならないかを説明する。
- [ ] 82バイトのSPL Mintアカウントをフィールドごとにデコードする。
- [ ] compact-u16と、Solanaが配列長にそれを使う理由を説明する。

---

## 参考文献

- Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5, 8, Appendix B
- Solana Documentation — https://solana.com/docs
- BIP-39, BIP-32, BIP-44, BIP-141, BIP-173 — https://github.com/bitcoin/bips
- EIP-55, EIP-155, EIP-1559, EIP-2718, EIP-712 — https://eips.ethereum.org
