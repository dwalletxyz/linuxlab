# 🔐 第10天 — 密码学与区块链实验室

## 概述

本模块涵盖经典的 Linux 密码工具，以及对三大主要区块链网络（**比特币**、**以太坊**、**Solana**）密码学基础的深度探讨。

---

## 📁 目录结构

```
day-10-crypto/
├── exercise.sh       ← 评分练习（10个任务）
├── notes/            ← 参考笔记
├── hashes/           ← 哈希算法演示
├── keys/             ← 密钥对生成
├── blockchain/
│   ├── bitcoin/      ← 比特币脚本与文档
│   ├── ethereum/     ← 以太坊脚本与文档
│   └── solana/       ← Solana 脚本与文档
├── challenges/       ← 3个 CTF 挑战
├── tools/            ← 哈希识别器与编码工具
└── translations/     ← 6种语言翻译
```

---

## 🚀 快速开始

```bash
bash exercise.sh                             # 评分练习
bash menu.sh                                 # 第10天完整菜单
bash blockchain/bitcoin/btc-address.sh       # 比特币地址推导
bash blockchain/ethereum/eth-address.sh      # 以太坊地址推导
bash blockchain/solana/sol-keygen.sh         # Solana 密钥对生成
```

---

## 🎯 学习目标

| 主题 | 命令 |
|---|---|
| 哈希 | md5sum, sha1sum, sha256sum, sha512sum |
| 编码 | base64, xxd, printf |
| 对称加密 | openssl enc |
| 非对称加密 | openssl genrsa, openssl ec, openssl genpkey |
| 数字签名 | openssl dgst -sign / -verify |
| 比特币 | secp256k1, ECDSA, SHA256, RIPEMD160, Base58Check |
| 以太坊 | secp256k1, ECDSA, keccak256, EIP-191 |
| Solana | ed25519, Curve25519, base58 密钥对 |
