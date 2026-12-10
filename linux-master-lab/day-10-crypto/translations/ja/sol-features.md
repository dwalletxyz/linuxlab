# ◎ Solana — 暗号機能完全リスト

## 1. 鍵の暗号学: Ed25519

| プロパティ | 値 |
|---|---|
| 曲線 | Ed25519 (Curve25519のツイステッドエドワーズ形式) |
| 素数 | 2²⁵⁵ − 19 |
| 秘密鍵 | 32バイト（シード） |
| 公開鍵 | 32バイト |
| 署名 | 64バイト（決定論的） |

---

## 2. アドレス形式
```
Ed25519公開鍵（32バイト） → Base58エンコード → 43〜44文字
```
- ハッシュなし、チェックサムなし
- アドレス＝公開鍵そのもの

---

## 3. EdDSA署名

```
r = SHA-512(seed_後半 || メッセージ)
R = r × B
S = (r + SHA-512(R || pubkey || メッセージ) × privkey) mod l
署名 = R(32バイト) + S(32バイト) = 64バイト
```

特性:
- **決定論的** — ランダムnonceなし
- **バッチ検証**効率的
- **タイミング攻撃耐性**

---

## 4. Program Derived Addresses (PDA)

```python
import hashlib
seed_data = b"".join(seeds) + bytes([nonce]) + program_id + b"ProgramDerivedAddress"
pda = hashlib.sha256(seed_data).digest()
# PDA = Ed25519曲線上にない点（秘密鍵なし）
```

---

## 5. Proof of History (PoH)

SHA-256ベースのVDF（検証可能遅延関数）:
```
hash_0 = SHA-256(初期値)
hash_1 = SHA-256(hash_0)
...（連鎖SHA-256）...
```
- 生成: 順序的（並列化不可）
- 検証: 並列（高速）

---

## 6. 完全比較: BTC vs ETH vs SOL

| 機能 | Bitcoin | Ethereum | Solana |
|---|---|---|---|
| 曲線 | secp256k1 | secp256k1 | Ed25519 |
| 署名 | ECDSA | ECDSA | EdDSA |
| アドレスハッシュ | SHA-256+RIPEMD-160 | keccak-256 | なし |
| エンコード | Base58Check | Hex (0x) | Base58 |
| 署名サイズ | 約71バイト | 65バイト | 64バイト |
| 決定論的 | Yes(RFC 6979) | 実装依存 | 常に |
| スループット | 約7 TPS | 約15 TPS | 約65,000 TPS |
