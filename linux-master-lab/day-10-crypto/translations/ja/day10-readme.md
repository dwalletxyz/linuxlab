# 🔐 10日目 — 暗号学とブロックチェーンラボ

## 概要

このモジュールはLinuxの古典的な暗号ツールと、3つの主要ブロックチェーンネットワーク（**Bitcoin**、**Ethereum**、**Solana**）の暗号的基盤を扱う。

---

## 📁 ディレクトリ構成

```
day-10-crypto/
├── exercise.sh       ← 採点付き演習（10タスク）
├── notes/            ← 参考ノート
├── hashes/           ← ハッシュアルゴリズムデモ
├── keys/             ← 鍵ペア生成
├── blockchain/
│   ├── bitcoin/      ← Bitcoinスクリプト＆ドキュメント
│   ├── ethereum/     ← Ethereumスクリプト＆ドキュメント
│   └── solana/       ← Solanaスクリプト＆ドキュメント
├── challenges/       ← CTFチャレンジ3問
├── tools/            ← ハッシュ識別器＆エンコードツール
└── translations/     ← 6言語翻訳
```

---

## 🚀 クイックスタート

```bash
bash exercise.sh                             # 採点付き演習
bash menu.sh                                 # 10日目フルメニュー
bash blockchain/bitcoin/btc-address.sh       # Bitcoinアドレス導出
bash blockchain/ethereum/eth-address.sh      # Ethereumアドレス導出
bash blockchain/solana/sol-keygen.sh         # Solana鍵ペア生成
```

---

## 🎯 学習目標

| トピック | コマンド |
|---|---|
| ハッシュ | md5sum, sha1sum, sha256sum, sha512sum |
| エンコード | base64, xxd, printf |
| 対称暗号 | openssl enc |
| 非対称暗号 | openssl genrsa, openssl ec, openssl genpkey |
| デジタル署名 | openssl dgst -sign / -verify |
| Bitcoin | secp256k1, ECDSA, SHA256, RIPEMD160, Base58Check |
| Ethereum | secp256k1, ECDSA, keccak256, EIP-191 |
| Solana | ed25519, Curve25519, base58鍵ペア |
