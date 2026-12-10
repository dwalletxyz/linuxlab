# Laboratoire de Cryptographie Blockchain Niveau Intermédiaire — Guide d'étude

> **Sources :** Mastering Bitcoin (Andreas M. Antonopoulos), Mastering Ethereum (Antonopoulos & Gavin Wood), Documentation Solana (https://solana.com/docs)

Ce guide couvre l'ensemble du laboratoire intermédiaire : ses prérequis, comment
l'exécuter, et ce qu'enseigne chaque script. Le laboratoire intermédiaire se
situe entre le laboratoire débutant (`../blockchain/`) et le laboratoire avancé
(`../advanced/`). Chaque concept est tiré d'un chapitre canonique de l'une des
trois sources ci-dessus.

---

## Prérequis

| Outil | Version requise | Vérification |
|-------|----------------|--------------|
| openssl | 3.x | `openssl version` |
| python3 | 3.10+ | `python3 --version` |
| pycryptodome | toute version | `python3 -c "from Cryptodome.Hash import keccak"` |
| base58 (Python) | toute version | `python3 -c "import base58"` |

Tous les scripts s'exécutent hors ligne. Aucune connexion réseau, aucun état
de chaîne, aucun fonds de testnet — chaque clé, signature et empreinte est
générée localement dans un sous-répertoire `generated/` à côté des scripts.

```bash
# Verify all prerequisites in one go
openssl version
python3 --version
python3 -c "from Cryptodome.Hash import keccak; print('pycryptodome OK')"
python3 -c "import base58; print('base58 OK')"
```

---

## Carte des répertoires

```
medium/
├── README.md                   ← lab index
├── bitcoin/
│   ├── bip39-mnemonic.sh       ← BIP39: entropy → checksum → words → PBKDF2 seed
│   ├── hd-wallet.sh            ← BIP32: HMAC-SHA512 master key + child derivation
│   ├── script-types.sh         ← P2PKH / P2SH / P2WPKH address construction
│   ├── merkle-tree.sh          ← double-SHA256 Merkle tree + SPV proof concept
│   └── utxo-model.md           ← UTXO deep dive with worked numeric examples
├── ethereum/
│   ├── keystore.sh             ← secp256k1 → keccak256 → EIP-55 → keystore JSON
│   ├── rlp-encode.sh           ← RLP rules + full legacy tx encoding
│   ├── tx-structure.md         ← legacy/EIP-1559 fields, v formula, EIP-2718
│   ├── eip712-sign.sh          ← EIP-712 typeHash + domainSeparator + signing
│   └── abi-encode.sh           ← function selector + ABI calldata encoding
└── solana/
    ├── pda-derive.sh           ← SHA256 PDA derivation + bump seed search
    ├── spl-token.sh            ← 82-byte Mint account Borsh layout
    ├── versioned-tx.sh         ← v0 message construction (compact-u16, ALTs)
    └── ed25519-verify.sh       ← Ed25519 sign/verify + Solana precompile layout
```

---

## Objectifs pédagogiques

| Concept | Script | Chapitre du livre / Documentation |
|---------|--------|----------------------------------|
| Entropie BIP39 → mnémonique → mots | `bitcoin/bip39-mnemonic.sh` | MB Ch. 5 — Mnemonic Code Words |
| Dérivation de clés portefeuille HD BIP32 | `bitcoin/hd-wallet.sh` | MB Ch. 5 — HD Wallets |
| Types de scripts Bitcoin (P2PKH/P2SH/P2WPKH) | `bitcoin/script-types.sh` | MB Ch. 7 — Transactions |
| Construction de l'arbre de Merkle Bitcoin | `bitcoin/merkle-tree.sh` | MB Ch. 9 — The Blockchain |
| Modèle UTXO, frais et poids SegWit | `bitcoin/utxo-model.md` | MB Ch. 6 — Transactions |
| Keystore Ethereum + somme de contrôle EIP-55 | `ethereum/keystore.sh` | ME Ch. 5 — Keys, Addresses |
| Encodage RLP + protection EIP-155 contre le rejeu | `ethereum/rlp-encode.sh` | ME Appendix B, Ch. 5 |
| Structure des champs d'une transaction Ethereum | `ethereum/tx-structure.md` | ME Ch. 5 — Digital Signatures |
| Signature de données typées EIP-712 | `ethereum/eip712-sign.sh` | ME Ch. 5 — EIP-712 |
| Encodage calldata ABI | `ethereum/abi-encode.sh` | ME Ch. 8 — Smart Contracts |
| Dérivation PDA Solana + bump seed | `solana/pda-derive.sh` | Solana Docs — PDAs |
| Disposition du compte SPL Token Mint | `solana/spl-token.sh` | Solana Docs — SPL Token |
| Construction d'une transaction versionnée (v0) | `solana/versioned-tx.sh` | Solana Docs — Versioned Tx |
| Signature Ed25519 + disposition du précompile | `solana/ed25519-verify.sh` | Solana Docs — Ed25519 Program |

Chaque ligne est une boucle de rétroaction complète : lire le chapitre, exécuter
le script, lire la sortie hexadécimale, et la vérifier par rapport à la
description de l'algorithme dans le livre.

---

## Comment exécuter le laboratoire

Exécutez les scripts de chaque chaîne dans l'ordre. Bitcoin en premier :
`bip39-mnemonic.sh` produit le vocabulaire de graine que `hd-wallet.sh`
consomme, donc l'ordre est important pour la narration, même si les scripts
sont autosuffisants.

```bash
# Bitcoin
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh

# Ethereum
bash ethereum/keystore.sh
bash ethereum/rlp-encode.sh
bash ethereum/eip712-sign.sh
bash ethereum/abi-encode.sh

# Solana
bash solana/ed25519-verify.sh
bash solana/pda-derive.sh
bash solana/spl-token.sh
bash solana/versioned-tx.sh
```

Les deux plongées profondes en `.md` (`bitcoin/utxo-model.md` et
`ethereum/tx-structure.md`) sont des lectures, pas des scripts — ouvrez-les
en parallèle des exécutions.

Notes d'une exécution complète :

- `bip39-mnemonic.sh` vérifie le vecteur de test officiel BIP39
  (`abandon × 11 + about` → la graine de 64 octets commençant par `5eb00bbd...`)
  et affiche le résultat PBKDF2.
- `hd-wallet.sh` utilise cette même graine de vecteur de test, dérive la clé
  maître BIP32 `ce200fc53474d209...`, et parcourt le chemin `m/44'/0'/0'/0/0`.
- `script-types.sh` construit une adresse P2PKH (`1LEFVf6gvK84Y...`), une
  adresse P2SH (`3GtTZwLrVTgg...`), et un programme witness P2WPKH à partir
  d'une seule paire de clés.
- `merkle-tree.sh` construit un arbre à 5 feuilles (compte impair → règle de
  duplication du dernier nœud) et affiche la racine `dd37c8850d658b39...`.
- Les scripts Ethereum se terminent chacun par une étape de vérification :
  boucle MAC pour le keystore, vérification de signature pour EIP-712, et
  vérifications du nombre d'octets pour RLP et ABI.
- Les scripts Solana se terminent par des tests de falsification (rejet de
  mauvais message Ed25519) et une vérification structurelle (premier octet
  `0x80` pour un message v0).

---

## Ce que le niveau « Intermédiaire » ajoute par rapport au laboratoire débutant

Le laboratoire débutant (`../blockchain/`) couvre les primitives en isolation :
hacher une chaîne, générer une clé secp256k1, signer un message, encoder
en base58 un contenu. Le laboratoire intermédiaire assemble ces primitives dans
les structures que les vrais portefeuilles et nœuds utilisent :

- **Portefeuilles** : mnémoniques BIP39 et dérivation HD BIP32 — le mécanisme
  derrière la phrase de sauvegarde de 12/24 mots.
- **Adresses** : construction complète des scripts P2PKH/P2SH/P2WPKH, et
  l'adresse Ethereum avec somme de contrôle keccak256 → EIP-55.
- **Transactions** : transactions legacy encodées en RLP, protection EIP-155
  contre le rejeu, frais dynamiques EIP-1559, et format de message v0 de Solana.
- **Vérification** : arbres de Merkle et preuves SPV (comment les clients légers
  font confiance sans télécharger les blocs complets), et la disposition du
  précompile Ed25519 (comment Solana vérifie les signatures nativement).
- **Formats binaires** : calldata ABI, comptes SPL Mint sérialisés en Borsh,
  et compact-u16 — les encodages visibles dans les explorateurs de blocs.

En résumé : le laboratoire débutant répond à « qu'est-ce qu'un hash et une
signature ? » et le laboratoire intermédiaire répond à « comment Bitcoin,
Ethereum et Solana les utilisent-ils réellement ? »

---

## Ce que couvrira le laboratoire avancé

Le laboratoire avancé (`../advanced/`) poursuit la trajectoire :

- **Bitcoin Taproot** — signatures Schnorr, MAST, dépense par clé vs dépense par script.
- **Trie d'état Ethereum** — structure du Merkle Patricia Trie et preuves d'inclusion MPT.
- **Compression de compte Solana** — état de l'arbre de Merkle, arbres de Merkle concurrents.
- **Ponts inter-chaînes** — schémas de signature à seuil et leurs modèles de confiance.

---

## Liste de contrôle d'étude

- [ ] Expliquer pourquoi 128 bits d'entropie produisent exactement 12 mots BIP39.
- [ ] Dériver une clé enfant durcie depuis une clé maître et expliquer pourquoi le
      préfixe `0x00` diffère entre la dérivation durcie et normale.
- [ ] Construire une adresse P2PKH depuis une clé publique et vérifier l'octet de version.
- [ ] Parcourir un arbre de Merkle à 5 feuilles et expliquer la règle de duplication
      du dernier nœud.
- [ ] Calculer les frais d'une transaction à partir des entrées et sorties sans champ de frais.
- [ ] Produire une adresse EIP-55 avec somme de contrôle et expliquer la règle keccak256.
- [ ] Encoder en RLP une transaction legacy et localiser les champs chainId EIP-155.
- [ ] Énoncer la formule `v` EIP-155 et ce que chaque terme protège.
- [ ] Assembler un hash de signature EIP-712 à partir de typeHash + domainSeparator.
- [ ] Encoder en ABI `transfer(address,uint256)` et compter les 68 octets.
- [ ] Dériver un PDA, expliquer le bump seed, et pourquoi il doit être hors courbe.
- [ ] Décoder un compte SPL Mint de 82 octets champ par champ.
- [ ] Expliquer le compact-u16 et pourquoi Solana l'utilise pour les longueurs de tableaux.

---

## Références

- Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5, 8, Appendix B
- Documentation Solana — https://solana.com/docs
- BIP-39, BIP-32, BIP-44, BIP-141, BIP-173 — https://github.com/bitcoin/bips
- EIP-55, EIP-155, EIP-1559, EIP-2718, EIP-712 — https://eips.ethereum.org
