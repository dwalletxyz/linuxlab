# 🔑 暗号の基礎 — Linuxツール

## 1. ハッシュ（Hashing）

ハッシュ関数は任意の入力を受け取り、固定長のダイジェストを返す。
特性：決定論的（同じ入力→同じ出力）、一方向性（逆算不可）、アバランシェ効果（1ビット変化→全く異なる出力）。

| アルゴリズム | 出力長 | Linuxコマンド |
|---|---|---|
| MD5 | 128ビット / 32桁 hex | `echo -n 'text' \| md5sum` |
| SHA-1 | 160ビット / 40桁 hex | `echo -n 'text' \| sha1sum` |
| SHA-256 | 256ビット / 64桁 hex | `echo -n 'text' \| sha256sum` |
| SHA-512 | 512ビット / 128桁 hex | `echo -n 'text' \| sha512sum` |
| RIPEMD-160 | 160ビット / 40桁 hex | `openssl dgst -ripemd160` |
| keccak-256 | 256ビット / 64桁 hex | Ethereumで使用（SHA3-256ではない！） |

```bash
# 文字列をハッシュ化
echo -n 'hello' | sha256sum

# ファイルをハッシュ化して整合性を検証
sha256sum /path/to/file > file.sha256
sha256sum -c file.sha256
```

---

## 2. エンコーディング（暗号化ではない）

エンコーディングは秘密鍵なしで可逆変換できる — 形式を変えるだけで秘密性は変わらない。

| エンコーディング | 目的 | Linuxコマンド |
|---|---|---|
| Base64 | バイナリセーフなテキスト転送 | `echo -n 'text' \| base64` |
| Hex（xxd） | バイト確認 | `echo -n 'AB' \| xxd -p` |
| URLエンコード | HTTPクエリ文字列 | `python3 -c "import urllib.parse; print(urllib.parse.quote('a b'))"` |
| ROT13 | シーザー暗号（13文字シフト） | `echo 'text' \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` |

```bash
# Base64のエンコード→デコード
echo -n 'Kali Linux' | base64 | base64 -d

# hexダンプ
echo -n 'hello' | xxd
echo -n 'hello' | xxd -p        # hex文字列のみ
```

---

## 3. 対称暗号

同じ鍵で暗号化と復号を行う。高速。大量データに使用。

```bash
# AES-256-CBCでファイルを暗号化
openssl enc -aes-256-cbc -pbkdf2 -in plaintext.txt -out encrypted.bin

# 復号
openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -out decrypted.txt

# ランダムな256ビット鍵を生成（hex）
openssl rand -hex 32
```

---

## 4. 非対称暗号 / 公開鍵暗号

2つの鍵：**秘密鍵**（非公開）と**公開鍵**（自由に共有）。
- 公開鍵で暗号化 → 秘密鍵のみ復号可能
- 秘密鍵で署名 → 公開鍵を持つ誰でも検証可能

```bash
# RSA 2048ビットの鍵ペアを生成
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem

# 暗号化
openssl rsautl -encrypt -pubin -inkey public.pem -in msg.txt -out msg.enc

# 復号
openssl rsautl -decrypt -inkey private.pem -in msg.enc -out msg.txt

# 署名
openssl dgst -sha256 -sign private.pem -out sig.bin msg.txt

# 検証
openssl dgst -sha256 -verify public.pem -signature sig.bin msg.txt
```

---

## 5. まとめ

- **Hash** = 指紋、一方向、鍵なし
- **エンコーディング** = 形式変換、秘密なし、完全可逆
- **対称暗号** = 共有秘密鍵1つ、高速
- **非対称暗号** = 鍵ペア、低速、署名と鍵交換に使用
- **secp256k1** = BitcoinとEthereumが使用する楕円曲線
- **ed25519** = Solanaが使用する楕円曲線（高速、署名サイズ小）
