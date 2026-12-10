# Implementation Plan — Medium Lab in Viewer + Full Translation

FEAT artifacts (authoritative, with steps/verification per feature) live in
`.agents/tasks/task-medium-lab-viewer/` (task.json, context.json, features/FEAT-001..005).
This file is the ordered plan summary and the fallback for the original workflow loop.

- [ ] 1. Author 4 English study guides (FEAT-001).
      Create `day-10-crypto/translations/en/` and write medium-overview.md (from
      medium/README.md), medium-bitcoin.md (from medium/bitcoin/README.md + utxo-model.md),
      medium-ethereum.md (from medium/ethereum/README.md + tx-structure.md), medium-solana.md
      (from medium/solana/README.md). Each 150-400 lines: concepts, worked examples, commands,
      book-chapter references. Style follows day-10-crypto/notes/bitcoin-crypto.md.
      Files: day-10-crypto/translations/en/medium-{overview,bitcoin,ethereum,solana}.md
      Verify: `wc -l` shows 150-400 per file; fenced-code counts balanced.

- [ ] 2. Extend the web viewer (FEAT-002).
      In `web-viewer/server.py`: add 4 DOCS keys + DOC_ICONS entries, new DOC_GROUP
      "🧪 Medium Lab (Deeper)", add "en" as first LANGUAGES entry (English/English/🇬🇧),
      make render_home's "10 documents" a dynamic per-language count of *.md files in
      translations/<code>/, and add English fallback in do_GET (missing translation →
      render translations/en/<key>.md with notice "This document is not yet translated in
      <language> — showing English"; 404 only if English is missing too).
      Files: web-viewer/server.py
      Verify: `python3 -c "import ast; ast.parse(open('web-viewer/server.py').read())"`;
      start server; curl /, /en/medium-overview (200, English content), /km/medium-bitcoin
      (200, fallback notice), /fr/btc-features (200, unchanged); kill server.

- [ ] 3. Translate into French and Indonesian (FEAT-003).
      8 complete files under translations/fr/ and translations/id/ — headings, prose,
      table headers translated; code blocks, commands, hex, inline code kept in English.
      Files: translations/{fr,id}/medium-{overview,bitcoin,ethereum,solana}.md
      Verify: curl all 8 /{fr,id}/medium-* URLs → 200, translated prose, no fallback notice.

- [ ] 4. Translate into Japanese, Korean, Chinese (FEAT-004).
      12 complete files under translations/{ja,ko,zh}/, same rules; protocol terms
      (BIP32, RLP, PDA, Ed25519…) stay in Latin script.
      Files: translations/{ja,ko,zh}/medium-{overview,bitcoin,ethereum,solana}.md
      Verify: curl all 12 /{ja,ko,zh}/medium-* URLs → 200, no fallback notice.

- [ ] 5. Translate into Khmer (FEAT-005).
      4 complete files under translations/km/, Khmer prose with Latin technical terms
      inline (match existing km/btc-features.md style); code fences untouched.
      Files: translations/km/medium-{overview,bitcoin,ethereum,solana}.md
      Verify: curl 4 /km/medium-* URLs → 200; km language card shows 14 documents.

- [ ] 6. Final integration + URL matrix (convergence).
      Full build/test: ast.parse, start server, curl home + every language × new doc key
      (7 langs × 4 docs = 28 URLs) + spot-check 6 original docs → all 200 with real
      content; kill server; report URL matrix.
      Verify: 34/34 URLs return 200 with expected content.

Design decisions (made during exploration):
- English sources go in a new `translations/en/` dir so the fallback logic and the
  future convention are uniform; existing English notes stay in `notes/` untouched.
- Fallback is language-aware only at the missing-file branch; `en` itself gets no
  fallback (en file must exist or 404).
- Translations grouped fr+id / ja+ko+zh / km to balance feature size and style similarity.
- Repo has no build system; verification is ast.parse + live curl matrix.
- Commits are local on `main`; never push.
