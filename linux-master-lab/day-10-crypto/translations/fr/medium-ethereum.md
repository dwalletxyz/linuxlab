# Ethereum — Guide d'étude du laboratoire intermédiaire

> **Source :** Mastering Ethereum, Andreas M. Antonopoulos & Gavin Wood — Ch. 5 (Clés, adresses, signatures numériques), Ch. 8 (Contrats intelligents), Appendix B (Encodage RLP)

Ce guide parcourt la génération du keystore, l'encodage RLP et des transactions,
la signature typée EIP-712 et le calldata ABI, avec l'hexadécimal réel d'une
exécution du laboratoire.

---

## Fichiers et correspondance des chapitres

| Fichier | Description | Chapitre du livre |
|---------|-------------|-------------------|
| `keystore.sh` | clé secp256k1 → keccak256 → adresse EIP-55 → KDF scrypt → JSON keystore | Ch. 5 — Keys, Addresses |
| `rlp-encode.sh` | Règles d'encodage RLP en Python, encode une tx legacy complète, hash de signature | Appendix B — RLP Encoding |
| `tx-structure.md` | Champs tx legacy vs EIP-1559, formule v, ecrecover, enveloppe typée | Ch. 5 — Digital Signatures |
| `eip712-sign.sh` | EIP-712 typeHash, domainSeparator, hashStruct, préfixe 0x1901, signature | Ch. 5 — EIP-712 Typed Data |
| `abi-encode.sh` | Sélecteur de fonction, encodage ABI statique, head/tail dynamique (string) | Ch. 8 — Smart Contracts |

```bash
bash ethereum/keystore.sh      # keypair + keystore JSON structure
bash ethereum/rlp-encode.sh    # legacy transaction RLP encoding
bash ethereum/eip712-sign.sh   # build and sign a typed-data hash
bash ethereum/abi-encode.sh     # ERC-20 transfer() calldata
```

---

## keccak256 — le bon hachage

Ethereum utilise **keccak256**, la soumission originale de Keccak antérieure à
la finalisation SHA-3 par le NIST, avec un remplissage de séparation de domaine
différent. Le `hashlib.sha3_256` de Python est SHA3-256 et produit une
**sortie différente** pour la même entrée. Le laboratoire utilise
`pycryptodome` :

```python
from Cryptodome.Hash import keccak
k = keccak.new(digest_bits=256)
k.update(data)
k.digest()
```

Toute adresse ou sélecteur calculé avec `sha3_256` sera simplement faux.

---

## Dérivation d'adresse et EIP-55

1. Générer une clé privée secp256k1 (32 octets).
2. Dériver la clé publique **non compressée** (65 octets), retirer le préfixe `04` →
   64 octets bruts (x, y).
3. `keccak256(pubkey)` → prendre les **20 derniers octets** = adresse brute.
4. Appliquer la somme de contrôle à casse mixte EIP-55.

Depuis une exécution de `keystore.sh` :

```
Private key: d84a19f388711e7339dba56dbc80c7da9591ac0ffef0e65ee5f46d0e8703865b
Pubkey x:    513a56ebeecba85fa28d3fe61b2f6609bcf7cad2178b15ccbffc9cc9edd39e25
Pubkey y:    87d6ce1ef81108d9dd4e80c19667d4325d9ec19cfe7ca1f23ca73a4366b33cff
keccak256(pubkey): de99349acd6c0664d0ecd3b78a59ba3c311de0d4cddbc6f8f034541dc0801f16
Raw address:       8a59ba3c311de0d4cddbc6f8f034541dc0801f16
EIP-55:            0x8A59ba3c311DE0d4CddbC6F8F034541DC0801f16
```

**Règle EIP-55 :** mettre l'adresse en minuscules, calculer
`keccak256(chaîne_hexadécimale_minuscule)`, et mettre en majuscule chaque
lettre hexadécimale dont le demi-octet correspondant du hash est ≥ 8. Cela
intègre une somme de contrôle dans la casse — une faute de frappe dans une
adresse avec somme de contrôle échoue à la vérification du hash.

---

## Keystore (Web3 Secret Storage v3)

Le fichier keystore chiffre la clé privée avec AES-128-CTR, où la clé de
chiffrement est étirée depuis un mot de passe avec **scrypt** :

```
derived_key = scrypt(password, salt, n, r, p, dklen=32)
cipher_key  = derived_key[0:16]
MAC         = keccak256(derived_key[16:32] || ciphertext)
```

Depuis le laboratoire (n=1024 pour la vitesse ; la production utilise n=262144) :

```json
{
  "version": 3,
  "id": "6016a308-97a8-4a7c-a196-f9dc8da5b7a3",
  "address": "8A59ba3c311DE0d4CddbC6F8F034541DC0801f16",
  "crypto": {
    "cipher": "aes-128-ctr",
    "cipherparams": { "iv": "420e7b32ef5735cde6f8d54ba1210242" },
    "ciphertext": "c7921e12a1096923f954e5f76a65763268f184082ea63c4d9aaf8482b8cce749",
    "kdf": "scrypt",
    "kdfparams": { "dklen": 32, "n": 1024, "r": 8, "p": 1,
      "salt": "d604ad8e7b9b683412b730db957793847fe838808231515b89fc29028936c219" },
    "mac": "49baaec78700738abf72c0f78675eab43ec4058c9bfbce256979baae149d148e"
  }
}
```

La démo se termine par un **test de falsification** : inverser un seul octet du
texte chiffré fait échouer la vérification MAC, et sans le MAC une mauvaise clé
privée serait déchiffrée en silence. Le MAC est la couche d'intégrité ; scrypt
est la couche de coût contre la force brute.

---

## Encodage RLP

RLP (Recursive Length Prefix) est la sérialisation universelle d'Ethereum —
les transactions, blocs, nœuds du trie d'état, reçus et messages devp2p
l'utilisent tous. Il a exactement deux types, les chaînes d'octets et les
listes, et le tag de type est intégré dans le premier octet :

| Règle | Entrée | Sortie |
|-------|--------|--------|
| 1 | octet unique 0x00–0x7f | lui-même (`0x01` → `01`) |
| 2 | chaîne de 0–55 octets | `0x80+len` + données (`'dog'` → `83646f67`) |
| 3 | chaîne > 55 octets | `0xb7+len_de_len` + len + données |
| 4 | charge de liste ≤ 55 octets | `0xc0+len_totale` + éléments |
| 5 | charge de liste > 55 octets | `0xf7+len_de_len` + len + éléments |

Les entiers sont en octets gros-boutistes minimaux avec les zéros de tête
retirés, et **l'entier 0 s'encode comme la chaîne vide `0x80`, pas `0x00`.**

### Encodage complet d'une transaction legacy (EIP-155, chainId = 1)

Champs : nonce=0, gasPrice=20 Gwei, gasLimit=21000,
to=`d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`, valeur=1 ETH, data vide.
EIP-155 ajoute `[chainId, 0, 0]` avant le hachage :

```
RLP encoded tx (45 bytes):
ec808504a817c80082520894d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c880de0b6b3a764000080018080

First byte 0xec = 0xc0 + 0x2c → short list, payload 44 bytes
Signing hash = keccak256(RLP tx):
45b62aaa50b56f800f4701f9fc62b1daea3c70b61e69abc906f8fb6e05e9888c
```

---

## Le champ `v` et la protection EIP-155 contre le rejeu

La récupération ECDSA produit un `recovery_id` de 0 ou 1. Avant EIP-155 :

```
v = 27 + recovery_id          → 27 or 28
```

La même transaction signée pouvait alors être rejouée sur n'importe quel fork.
EIP-155 (Spurious Dragon, octobre 2016) intègre le chain ID dans `v` :

```
v = chainId × 2 + 35 + recovery_id
```

| Chaîne | chainId | recovery_id 0 | recovery_id 1 |
|--------|---------|--------------|---------------|
| Mainnet | 1 | v = 37 | v = 38 |
| Goerli | 5 | v = 45 | v = 46 |

Une transaction mainnet (v=37/38) est invalide sur BSC (chainId 56) car la
récupération produit un expéditeur différent ou échoue carrément.

### ecrecover — d'où vient l'expéditeur

Les transactions ne contiennent **pas** la clé publique de l'expéditeur.
Les nœuds la calculent :

1. Extraire `recovery_id` depuis `v`.
2. Récupérer la clé publique depuis `(r, s, hash)` sur secp256k1.
3. `keccak256(pubkey)` → 20 derniers octets = adresse de l'expéditeur.

Cela économise ~33 octets par transaction par rapport à l'intégration de la clé.

---

## EIP-1559 (Type 2) et EIP-2718

EIP-1559 (hard fork London, août 2021) remplace `gasPrice` par :

| Champ | Description |
|-------|-------------|
| `chainId` | explicite, n'est plus encodé dans `v` |
| `maxPriorityFeePerGas` | pourboire au mineur |
| `maxFeePerGas` | plafond du frais total par unité de gaz |
| `accessList` | entrées `[adresse, [storageKeys]]` pré-chauffées |

```
effective_fee = min(maxFeePerGas, baseFee + maxPriorityFeePerGas)
```

Le `baseFee` est brûlé ; seul le frais de priorité atteint le mineur. Dans les
transactions de type 2, `v` vaut simplement 0 ou 1 (recovery_id, sans encodage
de chaîne).

**EIP-2718** enveloppe tout dans une enveloppe typée :

```
typed_tx = type_byte || rlp(fields)

Legacy  — no prefix (starts 0xc0–0xff, an RLP list byte)
Type 1  — 0x01 (EIP-2930, access list)
Type 2  — 0x02 (EIP-1559)
```

### Exemple de signature complet

chainId 1, nonce 5, gasPrice 20 Gwei, gasLimit 21000,
to `0xd3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c`, valeur 1 ETH :

```
Step 1  signing_hash = keccak256(rlp([nonce, gasPrice, gasLimit,
                                       to, value, data, chainId, 0, 0]))
Step 2  (r, s, rec_id) = secp256k1_sign(signing_hash, privkey)
        v = 1 × 2 + 35 + rec_id  →  37 or 38
Step 3  raw_tx = rlp([nonce, gasPrice, gasLimit, to, value, data, v, r, s])
        tx_hash = keccak256(raw_tx)      ← the block-explorer hash
```

---

## Signature de données typées EIP-712

EIP-712 permet aux portefeuilles d'afficher des données structurées
(« Transfert à : 0xd3cd... Montant : 1 ETH ») au lieu d'un hash opaque.
Trois couches de séparation :

- **typeHash** — s'engage sur le schéma de la structure (évite la confusion de types).
- **domainSeparator** — s'engage sur le nom de la dApp + chainId (évite le
  rejeu de signature entre applications).
- **préfixe `0x1901`** — l'octet `0x19` d'EIP-191 plus `0x01`, empêchant que les
  octets signés forment une transaction RLP valide.

Depuis une exécution de `eip712-sign.sh` (domaine `LabDApp`, chainId 1) :

```
typeHash(Transfer(address to,uint256 amount)):
    c078646723bf20f8e2b15448254992f091e1224e4a97df3afabb94146bc40314
typeHash(EIP712Domain(string name,uint256 chainId)):
    cc85e4a69ca54da41cc4383bb845cbd1e15ef8a13557a6bed09b8bea2a0d92ff

domainSeparator: ef575a0232bc119f312b385df119f99e012a88235b6ade958d5a8ef79e2e6512
hashStruct:      0ea866c9cdd0ea32c13844b5d29c904f8e511d69be80b6648aed68726a88fbb7
final hash = keccak256(0x1901 || domainSeparator || hashStruct):
             900f8edcb47ccd2e4b3751965eb7b632f2707999e42a192c3ab566078f07ebb2
```

Le portefeuille signe le hash final de 32 octets **directement** — avec openssl
c'est `pkeyutl -sign -rawin`, pas `dgst -sha256 -sign`, qui pré-hacherait et
produirait une signature invalide. Le laboratoire vérifie la signature contre le
hash brut à la fin.

---

## Encodage ABI

L'ABI est la convention d'appel binaire des contrats. Le calldata est
`[sélecteur de 4 octets][arguments encodés]`, où le sélecteur est les 4
premiers octets de `keccak256(signature_canonique)`.

### Statique : transfer(address,uint256)

```
keccak256("transfer(address,uint256)"):
    a9059cbb2ab09eb219583f4a59a5d0623ade346d962bcd4e46b11da047c9049b
selector: a9059cbb            ← the well-known ERC-20 transfer selector

arg1 address ab8483f64d9c6d1ecf9b849ae677dd3315835cb2 (left-padded to 32)
    000000000000000000000000ab8483f64d9c6d1ecf9b849ae677dd3315835cb2
arg2 uint256 1000 × 10^18
    00000000000000000000000000000000000000000000003635c9adc5dea00000

calldata (68 bytes = 4 + 32 + 32):
a9059cbb000000000000000000000000ab8483f64d9c6d1ecf9b849ae677dd3315835cb2
00000000000000000000000000000000000000000000003635c9adc5dea00000
```

### Dynamique : setMessage(string)

Les types dynamiques (string, bytes, tableaux) utilisent l'encodage head/tail —
un décalage de 32 octets dans la tête pointe vers `longueur + données` dans la
queue :

```
selector:  368b8772
offset:    0000...0020   (32 — data starts right after the head)
length:    0000...000e   (14 bytes)
data:      48656c6c6f20457468657265756d  'Hello Ethereum' + zero padding
```

Les types statiques occupent toujours exactement 32 octets ; `address` est
rempli de zéros à **gauche** (c'est un entier non signé, pas une chaîne d'octets).

---

## Points clés à retenir

- keccak256 ≠ SHA3-256 — le remplissage diffère ; utilisez le keccak de pycryptodome.
- Adresse = 20 derniers octets de keccak256(pubkey non compressée sans préfixe 04).
- La somme de contrôle EIP-55 vit dans la casse, vérifiée via keccak256 de la
  forme minuscule.
- RLP n'a que des chaînes et des listes ; l'entier 0 est la chaîne vide (0x80).
- EIP-155 : signer avec `[chainId, 0, 0]` ajouté, publier avec `v` les
  remplaçant ; `v = chainId × 2 + 35 + recovery_id`.
- ecrecover reconstruit l'expéditeur — aucune clé publique n'est stockée sur la chaîne.
- Hash final EIP-712 = `keccak256(0x1901 || domainSeparator || hashStruct)`,
  signé brut.
- ABI : sélecteur + emplacements de 32 octets ; les types dynamiques utilisent
  offset+longueur+données.

---

## Références

- Mastering Ethereum, Antonopoulos & Wood — Ch. 5, 6, 8, Appendix B
- EIP-55, EIP-155, EIP-712, EIP-1559, EIP-2718 — https://eips.ethereum.org
- Web3 Secret Storage Definition (keystore v3) — https://github.com/ethereum/wiki
