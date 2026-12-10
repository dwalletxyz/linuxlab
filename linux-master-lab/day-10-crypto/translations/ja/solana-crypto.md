# ◎ Solanaの暗号スタック

## 楕円曲線: Ed25519（Curve25519）

SolanaはBitcoin/Ethereumとは異なる曲線ファミリー **Ed25519** を使用する。

| プロパティ | 値 |
|---|---|
| 曲線 | Curve25519のツイステッドエドワーズ形式 |
| 体 | 255ビット素数：2²⁵⁵ − 19 |
| 鍵サイズ | 秘密鍵32バイト、公開鍵32バイト |
| 署名サイズ | 64バイト |
| アルゴリズム | EdDSA |

secp256k1に対する優位性：
- **決定論的** — ランダムなnonceなし（Sony PS3式のk再利用脆弱性なし）
- **高速** — バッチ検証が効率的
- **コンパクト** — 64バイト署名 vs DER ECDSA約71バイト
- **タイミング攻撃に耐性**（定数時間設計）

---

## 鍵ペアの生成

```bash
# OpenSSLでed25519鍵ペアを生成
openssl genpkey -algorithm ed25519 -out sol-private.pem
openssl pkey -in sol-private.pem -pubout -out sol-public.pem

# Solana CLIを使う場合
solana-keygen new --outfile ~/solana-keypair.json
solana-keygen pubkey ~/solana-keypair.json
```

---

## Solanaアドレスのフォーマット

SolanaアドレスはBase58エンコードされた**32バイトの公開鍵**そのもの。

```
Ed25519公開鍵（32バイト）
        ↓  Base58エンコード
Solanaアドレス（通常43〜44文字）
```

Bitcoin（ハッシュ+チェックサム）やEthereum（keccak末尾）とは異なり、Solanaのアドレスはハッシュ処理なしで**公開鍵そのもの**である。

---

## Program Derived Addresses（PDA）

PDAは**秘密鍵が存在しない**決定論的アドレスで、単独では署名できない：

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
```

---

## Proof of History（PoH）

SolanaのユニークなコンセンサスイノベーションはSHA-256ベースのVDF（検証可能遅延関数）：
```
hash_0 = SHA-256(初期値)
hash_1 = SHA-256(hash_0)
hash_2 = SHA-256(hash_1)
...
```
イベント間に時間が経過したことを証明する。生成は逐次的で並列化できないが、検証は並列で行える。

---

## 比較: BTC vs ETH vs SOL

| 機能 | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| 曲線 | secp256k1 | secp256k1 | Ed25519 |
| 署名 | ECDSA | ECDSA | EdDSA |
| アドレスハッシュ | SHA-256 + RIPEMD-160 | keccak-256 | なし |
| エンコード | Base58Check | Hex（0x） | Base58 |
| 署名サイズ | 約71バイト | 65バイト | 64バイト |
| 決定論的 | はい（RFC 6979） | 実装依存 | 常に |
