# 🔑 密码学基础 — Linux 工具

## 1. 哈希（Hashing）

哈希函数接收任意输入并返回固定长度的摘要。
特性：确定性（相同输入→相同输出）、单向性（不可逆）、雪崩效应（1位变化→完全不同的输出）。

| 算法 | 输出长度 | Linux 命令 |
|---|---|---|
| MD5 | 128位 / 32位十六进制 | `echo -n 'text' \| md5sum` |
| SHA-1 | 160位 / 40位十六进制 | `echo -n 'text' \| sha1sum` |
| SHA-256 | 256位 / 64位十六进制 | `echo -n 'text' \| sha256sum` |
| SHA-512 | 512位 / 128位十六进制 | `echo -n 'text' \| sha512sum` |
| RIPEMD-160 | 160位 / 40位十六进制 | `openssl dgst -ripemd160` |
| keccak-256 | 256位 / 64位十六进制 | 以太坊使用（不是SHA3-256！） |

```bash
# 对字符串进行哈希
echo -n 'hello' | sha256sum

# 对文件哈希并验证完整性
sha256sum /path/to/file > file.sha256
sha256sum -c file.sha256
```

---

## 2. 编码（不是加密）

编码是无需密钥的可逆变换——它改变格式，不改变机密性。

| 编码方式 | 用途 | Linux 命令 |
|---|---|---|
| Base64 | 二进制安全文本传输 | `echo -n 'text' \| base64` |
| 十六进制 (xxd) | 检查字节 | `echo -n 'AB' \| xxd -p` |
| URL 编码 | HTTP 查询字符串 | `python3 -c "import urllib.parse; print(urllib.parse.quote('a b'))"` |
| ROT13 | 凯撒密码（位移13） | `echo 'text' \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` |

```bash
# Base64 往返测试
echo -n 'Kali Linux' | base64 | base64 -d

# 十六进制转储
echo -n 'hello' | xxd
echo -n 'hello' | xxd -p        # 仅纯十六进制
```

---

## 3. 对称加密

用同一密钥进行加密和解密。速度快。用于大量数据。

```bash
# 使用 AES-256-CBC 加密文件
openssl enc -aes-256-cbc -pbkdf2 -in plaintext.txt -out encrypted.bin

# 解密
openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -out decrypted.txt

# 生成随机 256 位密钥（十六进制）
openssl rand -hex 32
```

---

## 4. 非对称加密 / 公钥密码学

两把密钥：**私钥**（保密）和**公钥**（自由共享）。
- 用公钥加密 → 只有私钥能解密
- 用私钥签名 → 任何拥有公钥的人都能验证

```bash
# 生成 RSA 2048 位密钥对
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem

# 加密
openssl rsautl -encrypt -pubin -inkey public.pem -in msg.txt -out msg.enc

# 解密
openssl rsautl -decrypt -inkey private.pem -in msg.enc -out msg.txt

# 签名
openssl dgst -sha256 -sign private.pem -out sig.bin msg.txt

# 验证
openssl dgst -sha256 -verify public.pem -signature sig.bin msg.txt
```

---

## 5. 核心要点

- **哈希** = 指纹，单向，无密钥
- **编码** = 格式转换，无机密，完全可逆
- **对称** = 一个共享密钥，速度快
- **非对称** = 密钥对，速度较慢，用于签名和密钥交换
- **secp256k1** = 比特币和以太坊使用的椭圆曲线
- **ed25519** = Solana 使用的椭圆曲线（更快，签名更小）
