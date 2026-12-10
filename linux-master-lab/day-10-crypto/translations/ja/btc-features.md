# ₿ Bitcoin — 暗号機能完全リスト

## 1. 鍵の暗号学

### 1.1 楕円曲線: secp256k1
- 曲線方程式: **y² = x³ + 7**
- 256ビット素数体: p = 2²⁵⁶ − 2³² − 977
- 秘密鍵: [1, n-1] の任意の256ビット整数
- 公開鍵: private_key × G（一方向演算）

### 1.2 圧縮・非圧縮公開鍵
- **非圧縮**: 65バイト = `04` + X(32) + Y(32)
- **圧縮**: 33バイト = `02`/`03` + X(32)（Yは導出可能）

### 1.3 秘密鍵フォーマット
| フォーマット | 説明 |
|---|---|
| Raw hex | 64文字hex、32バイト |
| WIF | Base58Check、`5`, `K`, `L`で始まる |
| WIF-compressed | `K` または `L`で始まる |

---

## 2. アドレス導出

### 2.1 P2PKH（`1`で始まる）
```
秘密鍵 → secp256k1 → 公開鍵(33B)
        → SHA-256 → RIPEMD-160(20B)
        → バージョン0x00 + ダブルSHA256チェックサム(4B)
        → Base58Check → アドレス
```

### 2.2 P2SH（`3`で始まる）
- redeemスクリプトのSHA-256 → RIPEMD-160
- バージョン0x05 + Base58Check

### 2.3 Bech32 SegWit（`bc1q`で始まる）
- BIP173: BCHエラー検出付きBech32
- P2WPKH/P2WSH

### 2.4 Taproot Bech32m（`bc1p`で始まる）
- BIP341: Schnorr署名 + MAST

---

## 3. トランザクション署名

### 3.1 ECDSA
- `z = SHA256(SHA256(tx))`  → (r, s) DERエンコード
- Deterministic k (RFC 6979)

### 3.2 Schnorr (BIP340)
- 64バイトフラット形式
- 鍵集約（MuSig2）、バッチ検証

---

## 4. ブロック構造

| 用途 | アルゴリズム |
|---|---|
| ブロックハッシュ（PoW） | SHA-256(SHA-256(header)) |
| TXID | SHA-256(SHA-256(tx)) |
| Merkleツリー | SHA-256(SHA-256(左+右)) |
| アドレス導出 | SHA-256 → RIPEMD-160 |

---

## 5. 重要なBIP

| BIP | タイトル | 機能 |
|---|---|---|
| BIP32 | HDウォレット | HMAC-SHA512 |
| BIP39 | ニーモニック | PBKDF2-HMAC-SHA512 |
| BIP340 | Schnorr署名 | 64バイト |
| BIP341 | Taproot | Schnorr + MAST |
