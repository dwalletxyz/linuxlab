# 📋 Linux Master Lab チートシート — 日本語

## ナビゲーション
```bash
pwd                    # 現在のディレクトリを表示
ls -lahtr              # 全ファイルをリスト
cd /path               # ディレクトリ移動
cd -                   # 前のディレクトリに戻る
tree -La 2             # ツリー表示
```

## ファイル操作
```bash
cat file               # ファイルを表示
head -20 file          # 最初の20行
tail -f file           # ファイルをライブで追跡
cp -r src dst          # 再帰的にコピー
mv old new             # 移動/名前変更
rm -rf dir             # ディレクトリを削除
```

## ハッシュとエンコード
```bash
md5sum file                       # MD5ハッシュ
sha256sum file                    # SHA256ハッシュ
echo -n 'テキスト' | md5sum       # 文字列をハッシュ
echo 'テキスト' | base64          # Base64エンコード
echo 'dGVrdA==' | base64 -d      # Base64デコード
echo -n 'AB' | xxd -p            # 16進エンコード
openssl rand -base64 32           # ランダムパスワード
echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m'  # ROT13
```

## ブロックチェーン
```bash
# Bitcoin — secp256k1鍵
openssl ecparam -name secp256k1 -genkey -noout -out btc.pem

# Ethereum — keccak-256
python3 -c "from Cryptodome.Hash import keccak; k=keccak.new(digest_bits=256); k.update(b'text'); print(k.hexdigest())"

# Solana — ed25519鍵
openssl genpkey -algorithm ed25519 -out sol.pem
```

## 暗号化
```bash
openssl enc -aes-256-cbc -pbkdf2 -in plain.txt -out cipher.bin  # 暗号化
openssl enc -aes-256-cbc -pbkdf2 -d -in cipher.bin -out plain.txt  # 復号
openssl genrsa -out rsa.pem 2048  # RSA鍵生成
```

## ハッシュ長クイックリファレンス
| 長さ | アルゴリズム |
|--------|-----------|
| 32 hex | MD5 |
| 40 hex | SHA-1 / RIPEMD-160 |
| 64 hex | SHA-256 / keccak-256 |
| 128 hex | SHA-512 |
| 42文字 (0x...) | Ethereumアドレス |
| 26-34文字 (Base58) | Bitcoin P2PKHアドレス |
| 43-44文字 (Base58) | Solanaアドレス |
