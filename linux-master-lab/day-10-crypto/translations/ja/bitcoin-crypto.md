# ₿ Bitcoinの暗号スタック

## 楕円曲線: secp256k1

Bitcoinは **secp256k1** 曲線を使用する。方程式：y² = x³ + 7（256ビット素数体上）。

- 秘密鍵：32バイトのランダム値（256ビット整数）
- 公開鍵：曲線上の点（compressed = 33バイト、uncompressed = 65バイト）
- 鍵生成：`private_key × G = public_key`（G = ジェネレータポイント、一方向）

```bash
# secp256k1 EC秘密鍵を生成
openssl ecparam -name secp256k1 -genkey -noout -out btc-private.pem

# 公開鍵を抽出
openssl ec -in btc-private.pem -pubout -out btc-public.pem

# 鍵の生バイトを確認
openssl ec -in btc-private.pem -text -noout
```

---

## Bitcoinアドレス導出ステップ

```
秘密鍵（256ビットランダム）
        ↓  secp256k1乗算
公開鍵（compressed 33バイト）
        ↓  SHA-256
SHA-256ハッシュ
        ↓  RIPEMD-160
公開鍵ハッシュ（20バイト）   ← "Hash160"
        ↓  バージョンバイト追加（0x00 = メインネット）
バージョン付きペイロード
        ↓  SHA-256を2回 → 先頭4バイト = チェックサム
バージョン付きペイロード + チェックサム（25バイト）
        ↓  Base58Checkエンコード
Bitcoinアドレス（1から始まる）
```

---

## Bitcoinにおけるハッシュ用途

| 用途 | アルゴリズム |
|---|---|
| トランザクションID（TXID） | SHA-256(SHA-256(tx_bytes)) |
| ブロックハッシュ | SHA-256(SHA-256(block_header)) |
| pubkeyからアドレス | SHA-256 → RIPEMD-160 |
| Merkleツリーノード | SHA-256(SHA-256(左 + 右)) |
| スクリプトハッシュ（P2SH） | SHA-256 → RIPEMD-160 |

---

## Bitcoinのデジタル署名

BitcoinはECDSA（楕円曲線デジタル署名アルゴリズム）を使用：

1. トランザクションをハッシュ：`z = SHA-256(SHA-256(tx))`
2. ランダムなnonce `k` を選択
3. `R = k × G` を計算、R.xを `r` として使用
4. `s = k⁻¹(z + r × 秘密鍵) mod n` を計算
5. 署名 = DERエンコードされた `(r, s)`

```bash
# ECキーでメッセージに署名
openssl dgst -sha256 -sign btc-private.pem -out sig.der message.txt

# 検証
openssl dgst -sha256 -verify btc-public.pem -signature sig.der message.txt
```

---

## 重要なBIP（暗号関連）

| BIP | タイトル | 暗号機能 |
|---|---|---|
| BIP32 | HDウォレット | HMAC-SHA512鍵導出ツリー |
| BIP39 | ニーモニックフレーズ | PBKDF2-HMAC-SHA512 |
| BIP340 | Schnorr署名 | 64バイトフラット、バッチ検証 |
| BIP341 | Taproot | Schnorr + MAST |
| BIP350 | Bech32m | Taproot用エンコード |
