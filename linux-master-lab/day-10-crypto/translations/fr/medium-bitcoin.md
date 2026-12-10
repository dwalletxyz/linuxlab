# Bitcoin — Guide d'étude du laboratoire intermédiaire

> **Source :** Mastering Bitcoin, Andreas M. Antonopoulos — Ch. 5 (Portefeuilles), Ch. 6 (Transactions), Ch. 7 (Transactions avancées et scripting), Ch. 9 (La Blockchain)

Ce guide parcourt les quatre scripts Bitcoin du laboratoire intermédiaire et
la plongée approfondie dans le modèle UTXO, avec l'hexadécimal réel et les
adresses produits lors d'une exécution du laboratoire.

---

## Fichiers et correspondance des chapitres

| Fichier | Description | Chapitre du livre |
|---------|-------------|-------------------|
| `bip39-mnemonic.sh` | BIP39 : entropie → somme de contrôle → découpage en 11 bits → indices de mots → graine PBKDF2 | Ch. 5 — Mnemonic Code Words |
| `hd-wallet.sh` | Dérivation de la clé maître HMAC-SHA512, clés enfant durcies vs normales, chemin BIP44 | Ch. 5 — HD Wallets (BIP-32/BIP-44) |
| `script-types.sh` | Construction d'adresses P2PKH (1...), P2SH (3...), P2WPKH (bc1q...) | Ch. 7 — Advanced Transactions and Scripting |
| `merkle-tree.sh` | Arbre de Merkle double-SHA256, règle de duplication de feuille, concept de preuve SPV | Ch. 9 — The Blockchain (Merkle Trees) |
| `utxo-model.md` | Plongée approfondie dans le modèle UTXO : entrées, sorties, frais, monnaie, comparaison avec le modèle de compte Ethereum | Ch. 6 — Transactions |

```bash
# Run in this order — bip39 produces the seed hd-wallet consumes
bash bitcoin/bip39-mnemonic.sh
bash bitcoin/hd-wallet.sh
bash bitcoin/script-types.sh
bash bitcoin/merkle-tree.sh
```

---

## Génération du mnémonique BIP39

Un mnémonique BIP39 est une sauvegarde lisible par un humain pour la graine
d'un portefeuille. Le pipeline :

1. Générer 128 bits d'entropie (16 octets aléatoires → 12 mots ; 256 bits → 24 mots).
2. Calculer `SHA256(entropie)` et prendre les premiers `ENT/32` bits (4 bits pour
   une entropie de 128 bits) comme somme de contrôle.
3. Concaténer les bits d'entropie + les bits de somme de contrôle → 132 bits.
4. Diviser en 12 groupes de 11 bits ; chaque groupe de 11 bits est un indice (0–2047)
   dans la liste de 2048 mots BIP39.
5. Étirer le mnémonique en une graine de 512 bits avec
   `PBKDF2-HMAC-SHA512(mnémonique, phrase_secrète, 2048 itérations)`.

Depuis une exécution de `bip39-mnemonic.sh` :

```
Entropy (hex, 128 bits):  43cdeea6e5dc45c8be49c3d87f2316b7
SHA256(entropy):          1d814ce7eb701750672006d9318f565d...
Checksum (first 4 bits):  0001

Word  1: bits=01000011110  → index= 542
Word  2: bits=01101111011  → index= 891
Word  3: bits=10101001101  → index=1357
...12 words total (each word encodes 11 bits of the 132)
```

Le vecteur de test officiel BIP39 que le script vérifie :

```
Mnemonic: abandon abandon abandon abandon abandon abandon
          abandon abandon abandon abandon abandon about
Password: (empty)
PBKDF2-SHA512 seed (64 bytes):
5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc1
9a5ac40b389cd370d086206dec8aa6c43daea6690f20ad3d8d48b2d2ce9e38e4
```

Les 4 bits de somme de contrôle représentent environ 1/33 de l'entropie, donc
un mot mal saisi est détecté avec une forte probabilité lors de la restauration.
La phrase secrète (souvent appelée le « 25e mot ») ajoute un second secret qui
n'est jamais écrit avec le mnémonique.

---

## Dérivation du portefeuille HD BIP32

Une seule graine de 64 octets génère un arbre entier de paires de clés. La
primitive centrale est HMAC-SHA512 :

```
I = HMAC-SHA512(key = chain_code, data = parent_key_material || index)
IL (left 32 bytes) = child private key
IR (right 32 bytes) = child chain code
```

La clé maître est initialisée avec une clé HMAC fixe :

```
I = HMAC-SHA512(key = 'Bitcoin seed', data = seed)
```

Depuis `hd-wallet.sh`, en utilisant la graine du vecteur de test BIP39 :

```
Master private key (IL): ce200fc53474d209adbba6b9b4696a2bc3fb507bfb97ab8f7422aaff29ef459c
Master chain code (IR):  69174b4beb0ad18a6e9eed6c8fcb0f97689fde5262741d2726653e8dfa63a323
Compressed pubkey:       0208456cb247fa452d3e5d5264dfb77802049d23b52ea6c230e932f19e88c8a4c8
hash160(pubkey):         31295dee8f890dad76dfc347ede49002aa6b4c1e
```

### Dérivation durcie vs normale

| Dérivation | Plage d'index | Données HMAC | Dérivable depuis la clé publique parent ? |
|---|---|---|---|
| Normale | 0 … 2³¹−1 | `pubkey (33 octets) \|\| index` | Oui |
| Durcie | 2³¹ … 2³²−1 | `0x00 \|\| privkey (32 octets) \|\| index` | Non |

Le préfixe `0x00` complète la clé privée de 32 octets à la largeur de 33 octets
d'une clé publique compressée, rendant les deux formats de données sans
ambiguïté. Les clés durcies protègent le parent : une clé publique étendue
divulguée (pubkey + code de chaîne) peut dériver des enfants normaux mais pas
les enfants durcis, donc les niveaux durcis constituent la frontière de sécurité
de l'arbre.

### Chemins BIP44

```
m / purpose' / coin_type' / account' / change / address_index
m / 44'      / 0'         / 0'       / 0      / 0
```

- `44'` — but BIP44
- `0'` — type de monnaie 0 = Bitcoin mainnet
- `0'` — compte 0
- `0` — monnaie : 0 = adresses de réception, 1 = adresses de change
- `0` — indice d'adresse 0

Les portefeuilles comme Electrum, Ledger et Trezor restaurent un portefeuille
entier depuis la graine en rejouant ce chemin de façon déterministe.

---

## Types de script : P2PKH, P2SH, P2WPKH

Le Script de Bitcoin est un langage à pile, intentionnellement non Turing-complet.
Les scripts de verrouillage (`scriptPubKey`) s'engagent sur des conditions de
dépense ; les scripts de déverrouillage (`scriptSig`/witness) les satisfont.

Depuis une exécution de `script-types.sh`, tout depuis une seule paire de clés :

```
Compressed public key: 024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf54
```

### P2PKH — Payer au hachage de clé publique

```
scriptPubKey = OP_DUP OP_HASH160 <hash160(pubkey)> OP_EQUALVERIFY OP_CHECKSIG
hex: 76a914d2ebe57d8bc5fe5751c45babb3d535fe26116f8288ac

hash160 = RIPEMD160(SHA256(pubkey)) = d2ebe57d8bc5fe5751c45babb3d535fe26116f82
Address = Base58Check(0x00 || hash160) = 1LEFVf6gvK84YeuBAxDdGtgFR6gozxxXZ3
```

L'octet de version `0x00` produit le `1` initial.

### P2SH — Payer au hachage de script (BIP16)

P2SH s'engage sur le *hachage d'un script de rachat*, cachant les conditions
jusqu'au moment de la dépense (le multisig est l'utilisation classique) :

```
Redeem script (1-of-1 multisig):
5121024f323dc6e9f267b132d71b8958fcbca8ad18b98425835002f5a39df6fd2eaf5451ae
  OP_1 (0x51) <pubkey> OP_1 (0x51) OP_CHECKMULTISIG (0xae)

hash160(redeemScript) = a6b3de95d8e2620425c1a51fc210932176b8147d
scriptPubKey: a914a6b3de95d8e2620425c1a51fc210932176b8147d87
Address = Base58Check(0x05 || hash160) = 3GtTZwLrVTggntUsZWbzRPCj3txSui7Mm1
```

L'octet de version `0x05` produit le `3` initial.

### P2WPKH — Payer au hachage de clé publique witness (SegWit, BIP141)

```
scriptPubKey = OP_0 <20-byte witness program>
hex: 0014d2ebe57d8bc5fe5751c45babb3d535fe26116f82
```

`0x00` est la version du witness, `0x14` pousse le hash160 de 20 octets.
L'encodage Bech32 (BIP173) transforme cela en une adresse `bc1q...` via
la conversion en groupes de 5 bits et une somme de contrôle BCH sur la
partie lisible `bc`. SegWit déplace les données de signature dans un champ
witness séparé, ce qui corrige la malléabilité des transactions et réduit
le poids des octets witness dans le calcul du poids (voir la section UTXO).

---

## Arbres de Merkle et preuves SPV

Chaque en-tête de bloc porte une racine de Merkle de 32 octets s'engageant
sur toutes les transactions. Chaque nœud interne est :

```
node = SHA256(SHA256(left || right))
```

**Règle des niveaux impairs :** lorsqu'un niveau a un nombre impair de nœuds,
le dernier nœud est dupliqué. Cette règle du client Satoshi était à l'origine
de CVE-2012-2459 (malléabilité de l'arbre de Merkle), donc les clients SPV
doivent aussi vérifier l'unicité des TXID.

Depuis `merkle-tree.sh` (5 feuilles, deux événements de duplication) :

```
Level 1: b848364e57d18acd...  94f482e7a33133b6...  1a8d7b67833ca467...
Level 2: 7ed712814b3876463ae3a583777f2b7cd17fd8f8838e73eb5c81b5ff1ca37a9d
         fe766c04d834cd050976f729154cd64d0886910520382a7fd96844ebfcfe0297
MERKLE ROOT: dd37c8850d658b39db71aa00d1e8354c952c6070aebfcdc46d095de074bf9c73
```

La preuve SPV pour le TXID 2 nécessite seulement 3 hachages de frères —
`O(log2 N)`, environ 12 hachages pour un bloc de 4096 transactions. Un
client SPV (BIP37, et les filtres de blocs de BIP157/158) vérifie l'inclusion
d'une transaction par rapport à la racine de Merkle dans l'en-tête de 80
octets sans télécharger le bloc.

---

## Modèle UTXO — Exemples pratiques

> Mastering Bitcoin Ch. 6. Traitement complet dans `medium/bitcoin/utxo-model.md`.

Bitcoin n'a pas de comptes ni de soldes — seulement des sorties de transaction
non dépensées (UTXOs), chacune étant un morceau indivisible de satoshis verrouillé
sur un script. Le solde d'un portefeuille est la somme des UTXOs que ses clés
peuvent dépenser.

### Transaction à 3 entrées et 2 sorties

Alice envoie 0,75 BTC à Bob depuis trois UTXOs qu'elle possède :

| UTXO | txid | vout | Valeur (satoshis) |
|------|------|------|-------------------|
| A | `aa1234...` | 0 | 30 000 000 (0,30 BTC) |
| B | `bb5678...` | 1 | 25 000 000 (0,25 BTC) |
| C | `cc9abc...` | 0 | 22 000 000 (0,22 BTC) |
| **Total en entrée** | | | **77 000 000 (0,77 BTC)** |

| Sortie | Destinataire | Valeur (satoshis) |
|--------|-------------|-------------------|
| 0 | Bob (paiement) | 75 000 000 (0,75 BTC) |
| 1 | Alice (monnaie) | 1 800 000 (0,018 BTC) |
| **Total en sortie** | | **76 800 000 (0,768 BTC)** |

```
fee = sum(inputs) − sum(outputs)
fee = 77,000,000 − 76,800,000
fee = 200,000 satoshis (0.002 BTC)
```

Les frais sont implicites — il n'y a pas de champ de frais dans la transaction
brute. Les mineurs collectent tout ce que les entrées dépassent les sorties.
Une transaction est invalide si les sorties dépassent les entrées.

### Monnaie et sélection des pièces

Un UTXO ne peut pas être partiellement dépensé, donc Alice dépense les 0,77 BTC
entiers et se renvoie 0,018 BTC comme monnaie vers une nouvelle adresse de change
HD. La sélection des pièces du portefeuille fait un compromis entre la taille des
frais (moins d'entrées = transaction plus petite = frais moins élevés) et la
confidentialité (combiner des UTXOs les relie publiquement à un seul propriétaire).

### Maturité de la coinbase

La première transaction du bloc (coinbase) n'a pas d'entrée et crée la subvention
de bloc (3,125 BTC après la réduction de moitié de 2024) plus tous les frais. Ses
sorties ne peuvent pas être dépensées avant que 100 blocs supplémentaires se
confirment, protégeant contre la double dépense de pièces nouvellement créées lors
d'une réorganisation.

### Modèle UTXO vs modèle de compte

| Aspect | Bitcoin (UTXO) | Ethereum (Compte) |
|--------|---------------|-------------------|
| Unité fondamentale | Sortie non dépensée | Solde du compte |
| Parallélisme | Facile — UTXOs indépendants | Difficile — état partagé |
| Confidentialité | Meilleure — nombreuses adresses naturelles | Moins bonne — une adresse réutilisée |
| Prévention de la double dépense | UTXO dépensé une fois | Nonce évite le rejeu |
| Preuve pour client léger | Preuve d'inclusion Merkle | Preuve via trie d'état |

### Poids d'une transaction SegWit

Depuis BIP141 (2017), la taille est mesurée en poids, pas en octets :

```
weight = base_size × 4 + witness_size × 1
```

Un envoi P2WPKH simple : base ~41 octets (poids 164) + witness ~107 octets
(poids 107) = 271 voctets, contre ~192 octets pour P2PKH legacy. Les données
witness comptent pour ¼ du poids, c'est pourquoi SegWit a réduit les frais
effectifs pour ses utilisateurs et augmenté la capacité effective des blocs
à ~1,7–2 Mo.

---

## Points clés à retenir

- 128 bits d'entropie + 4 bits de somme de contrôle = 132 bits = 12 × indices de mots sur 11 bits.
- HMAC-SHA512 avec la clé littérale `'Bitcoin seed'` initialise la clé maître BIP32 ;
  le code de chaîne est l'ajustement unidirectionnel.
- Les enfants durcis (`i ≥ 2³¹`) ne peuvent pas être dérivés depuis la clé publique
  parent ; les enfants normaux le peuvent.
- P2PKH/P2SH/P2WPKH ne diffèrent que sur *ce à quoi* le script s'engage : hachage
  de pubkey, hachage de redeem-script, ou programme witness.
- Les arbres de Merkle utilisent double-SHA256 et dupliquent le dernier nœud aux
  niveaux impairs.
- Les frais sont implicites : `fee = sum(inputs) − sum(outputs)`.
- Poids `= base × 4 + witness × 1` sous SegWit.

---

## Références

- Mastering Bitcoin, 3e éd., Andreas M. Antonopoulos — Ch. 5, 6, 7, 9
- BIP-32, BIP-39, BIP-44 — https://github.com/bitcoin/bips
- BIP-141 (SegWit), BIP-173 (Bech32) — https://github.com/bitcoin/bips
- CVE-2012-2459 — Contexte de la malléabilité de l'arbre de Merkle
