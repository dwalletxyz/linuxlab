# 📋 Linux Master Lab 速查表 — 中文

## 导航
```bash
pwd                    # 显示当前目录
ls -lahtr              # 列出所有文件
cd /path               # 切换目录
cd -                   # 返回上一目录
tree -La 2             # 树状显示
```

## 文件操作
```bash
cat file               # 显示文件内容
head -20 file          # 前20行
tail -f file           # 实时追踪文件
cp -r src dst          # 递归复制
mv old new             # 移动/重命名
rm -rf dir             # 删除目录
```

## 哈希与编码
```bash
md5sum file                       # MD5 哈希
sha256sum file                    # SHA256 哈希
echo -n '文本' | md5sum           # 哈希字符串
echo '文本' | base64              # Base64 编码
echo 'dGVrdA==' | base64 -d      # Base64 解码
echo -n 'AB' | xxd -p            # 十六进制编码
openssl rand -base64 32           # 随机密码
echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m'  # ROT13
```

## 区块链
```bash
# 比特币 — secp256k1 密钥
openssl ecparam -name secp256k1 -genkey -noout -out btc.pem

# 以太坊 — keccak-256
python3 -c "from Cryptodome.Hash import keccak; k=keccak.new(digest_bits=256); k.update(b'text'); print(k.hexdigest())"

# Solana — ed25519 密钥
openssl genpkey -algorithm ed25519 -out sol.pem
```

## 加密
```bash
openssl enc -aes-256-cbc -pbkdf2 -in plain.txt -out cipher.bin  # 加密
openssl enc -aes-256-cbc -pbkdf2 -d -in cipher.bin -out plain.txt  # 解密
openssl genrsa -out rsa.pem 2048  # 生成 RSA 密钥
```

## 哈希长度参考
| 长度 | 算法 |
|--------|-----------|
| 32 hex | MD5 |
| 40 hex | SHA-1 / RIPEMD-160 |
| 64 hex | SHA-256 / keccak-256 |
| 128 hex | SHA-512 |
| 42字符 (0x...) | 以太坊地址 |
| 26-34字符 (Base58) | 比特币 P2PKH 地址 |
| 43-44字符 (Base58) | Solana 地址 |
