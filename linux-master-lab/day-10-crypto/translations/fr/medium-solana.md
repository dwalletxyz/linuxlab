# Solana — Guide d'étude du laboratoire intermédiaire

> **Source :** Documentation Solana — https://solana.com/docs (PDAs, SPL Token, Versioned Transactions, Ed25519 Program)

Ce guide couvre les primitives cryptographiques de Solana : les adresses
dérivées de programme (PDA), la disposition binaire du SPL Token Mint, la
construction de transactions versionnées (v0), et la signature Ed25519 avec la
disposition du précompile natif, avec les octets réels d'une exécution du
laboratoire.

---

## Fichiers et correspondance de la documentation

| Fichier | Description | Référence documentation |
|---------|-------------|--------------------------|
| `pda-derive.sh` | SHA256(seeds ‖ bump ‖ program_id ‖ "ProgramDerivedAddress"), recherche du bump, vérification hors courbe | Solana Docs — Program Derived Addresses |
| `spl-token.sh` | Disposition Borsh d'un compte Mint (82 octets), COption, pack/unpack de structure, concept d'ATA | Solana Docs — SPL Token Program |
| `versioned-tx.sh` | Construction du message v0 : préfixe de version, compact-u16, en-tête, comptes, instructions, ALTs | Solana Docs — Versioned Transactions |
| `ed25519-verify.sh` | Signer+vérifier Ed25519 avec openssl, test de falsification, disposition des données d'instruction Ed25519Program | Solana Docs — Ed25519 Program |

```bash
# Run in this order — simplest first
bash solana/ed25519-verify.sh   # core Ed25519 sign/verify
bash solana/pda-derive.sh       # the off-curve search loop
bash solana/spl-token.sh        # binary account layout
bash solana/versioned-tx.sh     # full v0 transaction assembly
```

Prérequis : `openssl` 3.x (prise en charge Ed25519 dans `genpkey`), `python3`
3.10+, et seulement `struct`/`hashlib` de la bibliothèque standard pour le
travail de disposition binaire.

---

## Signatures Ed25519

Chaque paire de clés de portefeuille Solana est une paire de clés **Ed25519** :
la courbe de Twisted Edwards sur GF(2²⁵⁵−19), avec une signature
déterministe — le nonce est dérivé de la clé + le message (SHA-512 en interne),
donc la même clé et le même message produisent toujours la même signature,
contrairement à l'ECDSA secp256k1 qui a besoin d'un `k` aléatoire sécurisé.

Depuis une exécution de `ed25519-verify.sh` :

```
Public key (32 bytes): 14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message: 'Authorize transfer of 50 SOL'

Signature (64 bytes):
587d6d58feaf2460f095e91b428decc9ea2759b1075f2e4f5a96b2bed8cea590
3bea188a0f7426ffa8e33ef3caf9b36bfcd7ed5f5ee537cdfa30641a4bf9b109

✅ Verified
Tampered message → ❌ verification fails (one bit is enough)
```

La particularité d'openssl : Ed25519 doit être signé avec
`pkeyutl -sign -rawin`. Sans `-rawin`, openssl pré-hache l'entrée, et Ed25519
hache déjà le message en interne — une signature pré-hachée est simplement fausse.

```bash
# Generate and use an Ed25519 keypair
openssl genpkey -algorithm ed25519 -out ed-priv.pem
openssl pkey -in ed-priv.pem -pubout -out ed-pub.pem

# Sign raw message bytes (no pre-hash)
openssl pkeyutl -sign -inkey ed-priv.pem -rawin -in msg.txt -out sig.bin
openssl pkeyutl -verify -pubin -inkey ed-pub.pem -rawin -in msg.txt -sigfile sig.bin
```

### Disposition des données d'instruction Ed25519Program

Le programme `Ed25519SigVerify111...111` de Solana est un **précompile natif** —
il s'exécute dans le runtime Solana (Rust), pas comme du bytecode BPF, donc la
vérification de signature ne coûte aucun calcul BPF. Les données d'instruction
sont un en-tête de 16 octets suivi de (ou pointant vers) la signature, la clé
publique et le message :

```
Header (16 bytes): 01ff1000ffff5000ffff70001c00ffff
Signature (64 B):  587d6d58feaf2460f095e91b428decc9...
Pubkey  (32 B):    14d7c9fd260264c321f6af3f87f5d15ceb19b1c28313e2c3599e45f2cb64ea7b
Message (28 B):     417574686f72697a65207472616e73666572206f6620353020534f4c
Total: 140 bytes
```

Champs de l'en-tête :

| Champ | Valeur de la démo | Signification |
|-------|------------------|---------------|
| num_signatures | 1 | combien de signatures à vérifier |
| padding | 0xff | inutilisé |
| sig_offset | 16 | la signature commence juste après l'en-tête |
| sig_ix_index | 0xffff | les données vivent dans **cette** instruction |
| pubkey_offset | 80 | après en-tête (16) + signature (64) |
| pubkey_ix_index | 0xffff | cette instruction |
| msg_offset | 112 | après en-tête + sig + pubkey |
| msg_size | 28 | longueur du message |
| msg_ix_index | 0xffff | cette instruction |

`0xffff` en tant qu'index d'instruction signifie « dans cette même
instruction » ; tout autre index pointe vers les données d'une autre
instruction, ce qui permet la vérification par lot de plusieurs signatures
dans une transaction. Si une vérification échoue, toute la transaction échoue.

---

## Adresses dérivées de programme (PDAs)

Un PDA est une adresse de compte déterministe **sans clé privée** — c'est
délibérément un point hors courbe, donc aucune signature Ed25519 ne peut
jamais l'autoriser. Seul le programme propriétaire peut agir pour lui, via
`invoke_signed` avec les seeds d'origine.

```
PDA = SHA256(seed_1 ‖ seed_2 ‖ ... ‖ bump ‖ program_id ‖ b"ProgramDerivedAddress")
```

La recherche du **bump seed** commence à 255 et décrémente jusqu'à ce que le
hachage ne soit pas un point Ed25519 valide :

```
bump=255: 7f805b9ddcfbb223348de2a0876ef58f...  on_curve=False
✅ Off-curve point found at bump=255 (typical — 1–2 tries)

PDA: 7f805b9ddcfbb223348de2a0876ef58f80f4e0caf5acc71fa0d78fb0b854ee97
```

Le bump est stocké et réutilisé — aucune recherche à l'exécution. La
vérification de courbe du laboratoire est une approximation de démonstration ;
Solana en production utilise le `CompressedEdwardsY::decompress()` de
`curve25519-dalek` pour le test complet hors courbe.

### Comptes de jetons associés (ATAs)

Un ATA est le compte de jeton canonique pour une paire (portefeuille, mint),
un PDA dérivé par le programme ATA avec les seeds :

```
seeds = [ wallet_address (32 B), token_program_id (32 B), mint_address (32 B) ]
pda   = find_program_address(seeds, ata_program_id)
```

Chaque portefeuille possède donc exactement un compte canonique par type de
jeton — les expéditeurs n'ont jamais besoin de demander « quel compte
utilisez-vous ? »

---

## Disposition du compte SPL Token Mint

Les données de compte Solana sont du binaire brut sérialisé avec **Borsh**.
L'écosystème de jetons a trois types de comptes : Mint (décrit le jeton),
Token (solde par propriétaire), et le portefeuille (compte système détenant
du SOL).

Un compte Mint fait exactement **82 octets** :

| Décalage | Octets | Champ | Notes |
|----------|--------|-------|-------|
| 0 | 4 | tag mint_authority | COption : `01000000` = Some, `00000000` = None |
| 4 | 32 | pubkey mint_authority | pubkey ed25519, zéros si None |
| 36 | 8 | supply | u64 petit-boutiste |
| 44 | 1 | decimals | u8 (6 = type USDC) |
| 45 | 1 | is_initialized | bool |
| 46 | 4 | tag freeze_authority | discriminant COption |
| 50 | 32 | pubkey freeze_authority | zéros si None |

Notez que le **COption** utilise un discriminant u32 Borsh de 4 octets, pas un
tag `Option` Rust de 1 octet.

Depuis une exécution de `spl-token.sh` (autorité de mint
`4906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9`,
offre de 1 000 000 000 000 unités brutes, décimales 6) :

```
Binary Mint account (82 bytes):
010000004906bb921ffaec7e46a8a44b776476c7aa39f516d4c020a5d67d6f58468d76a9
0010a5d4e8000000060100000000000000000000000000000000000000000000000000
00000000000000

  [0:4]   01000000        tag = Some
  [4:36]  4906bb92...     mint_authority pubkey
  [36:44] 0010a5d4e8000000  supply = 1,000,000,000,000 raw units
  [44]    06              decimals = 6
  [45]    01              is_initialized = True
  [46:50] 00000000        freeze_authority = None
```

Désérialisé : l'offre est en unités brutes ; divisez par 10^décimales pour le
montant lisible (1 000 000 000 000 / 10⁶ = 1 000 000,00 jetons). Les comptes
de jetons (le type solde par portefeuille) font 165 octets.

---

## Transactions versionnées (v0) et compact-u16

Solana a deux formats de message. Les messages **Legacy** commencent
directement par l'en-tête de 3 octets. Les messages **Versioned** commencent
par `0x80 | version`, donc les messages v0 commencent par l'octet `0x80`.
La version 0 ajoute une liste d'Address Lookup Table (ALT) à la fin.

```
0x80 = 1000 0000 → high bit: versioned; low 7 bits: version 0
```

### compact-u16

L'entier de longueur variable de Solana pour les longueurs de tableaux :

| Valeur | Encodage |
|--------|----------|
| 0 | `00` |
| 127 | `7f` |
| 128 | `8001` |
| 255 | `ff01` |
| 300 | `ac02` |

Un seul octet pour 0–127 ; deux octets (avec bit de continuation) pour
128–16383. La plupart des listes sont courtes, donc cela économise un octet
dans le cas courant.

### Assemblage du message v0

Depuis `versioned-tx.sh` — un message à 1 signature, 2 comptes, 1 instruction :

```
Version prefix:     80                  ← 0x80 | 0
Message header:     010001              ← 1 signer, 0 readonly-signed,
                                          1 readonly-unsigned
Accounts:           02 000102... 000000...   ← compact-u16 count + keys
Blockhash:          5012105b1954fc68a57054beb4c17000b75869a9be4ffc60841c6d7336d9a22e
Instruction:        01 02 00 0c 02 0000006400000000000000
                    program_id_index=1 (System Program)
                    accounts count=2
                    data length=12
                    data: 020000006400000000000000  ← discriminant 2 (Transfer),
                          lamports = 100
ALT count:          00                  ← no tables in this simple tx
```

Le premier octet d'instruction est un **index d'id de programme** dans le
tableau de comptes du message, puis la liste compact-u16 d'indices de comptes,
puis la longueur compact-u16 des données + les données. Le blockhash vient
des ~150 derniers blocs ; une transaction expire (environ 90 secondes) si
elle n'est pas incluse à temps.

**Address Lookup Tables** : une adresse de table de 32 octets remplace
jusqu'à 256 comptes, donc les grandes transactions DeFi peuvent référencer
de nombreux comptes de protocole sans dépasser la limite de taille de paquet
UDP de 1232 octets.

```
First byte of the assembled transaction: 0x80
✅ Verified: versioned message, v0
```

---

## Approches Ethereum vs Solana

| Aspect | Ethereum | Solana |
|--------|---------|--------|
| Algorithme de signature | secp256k1 / ECDSA | Ed25519 / EdDSA |
| Signature déterministe | Non (k aléatoire sécurisé requis) | Oui (nonce de clé+message) |
| Comptes possédés par programme | mapping de stockage dans le contrat | PDA (adresse dérivée hors courbe) |
| Standard de jeton | ERC-20 (code de contrat) | SPL Token (programme natif, état binaire) |
| Sérialisation des tx | RLP | Borsh + compact-u16 |
| Vérification de signature | ecrecover dans l'EVM | précompile Ed25519, natif |

---

## Points clés à retenir

- Les PDAs sont hors courbe par construction : `SHA256(seeds ‖ bump ‖ program_id ‖
  "ProgramDerivedAddress")`, bump cherché à partir de 255 en descendant.
- Les programmes autorisent les PDAs avec `invoke_signed` + le bump seed
  stocké ; aucune clé privée n'existe pour un PDA.
- Les ATAs donnent à chaque paire (portefeuille, mint) un compte de jeton
  canonique unique.
- Un compte Mint est un blob Borsh fixe de 82 octets ; COption est un
  discriminant de 4 octets ; l'offre est en unités brutes sur 10^décimales.
- v0 = premier octet `0x80` ; compact-u16 encode 0–127 en un octet.
- Les ALTs regroupent jusqu'à 256 comptes derrière une référence de 32 octets,
  gardant les messages sous la limite de 1232 octets.
- Ed25519 est déterministe ; openssl a besoin de `-rawin` ; le précompile
  Ed25519Program vérifie via des décalages, `0xffff` signifiant « cette
  instruction ».

---

## Références

- Documentation Solana — https://solana.com/docs (Program Derived Addresses, SPL
  Token, Versioned Transactions, Ed25519 Program)
- Code source du SPL Token Program — https://github.com/solana-labs/solana-program-library
- Spécification Borsh — https://borsh.io
- RFC 8032 — Ed25519 (Edwards-Curve Digital Signature Algorithm)
