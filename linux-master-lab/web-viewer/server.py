#!/usr/bin/env python3
"""
Linux Master Lab — Translation Web Viewer
Run:  python3 server.py
Open: http://localhost:8765
"""
import http.server
import socketserver
import os
import json
import urllib.parse
import markdown
from pathlib import Path

PORT = 8765
LAB_DIR   = Path(__file__).parent.parent
TRANS_DIR = LAB_DIR / "day-10-crypto" / "translations"

LANGUAGES = {
    "en": {"name": "English",       "english": "English",   "flag": "🇬🇧"},
    "km": {"name": "ភាសាខ្មែរ", "english": "Khmer",      "flag": "🇰🇭"},
    "id": {"name": "Bahasa Indonesia","english":"Indonesian","flag": "🇮🇩"},
    "ja": {"name": "日本語",         "english": "Japanese", "flag": "🇯🇵"},
    "ko": {"name": "한국어",         "english": "Korean",   "flag": "🇰🇷"},
    "zh": {"name": "中文",           "english": "Chinese",  "flag": "🇨🇳"},
    "fr": {"name": "Français",       "english": "French",   "flag": "🇫🇷"},
}

DOCS = {
    "crypto-basics":   "Cryptography Basics",
    "bitcoin-crypto":  "Bitcoin Crypto Stack",
    "ethereum-crypto": "Ethereum Crypto Stack",
    "solana-crypto":   "Solana Crypto Stack",
    "lab-readme":      "Lab Overview",
    "day10-readme":    "Day 10 Overview",
    "cheatsheet":      "Cheat Sheet",
    "btc-features":    "Bitcoin Full Features",
    "eth-features":    "Ethereum Full Features",
    "sol-features":    "Solana Full Features",
    "medium-overview":  "Medium Lab Overview",
    "medium-bitcoin":   "Bitcoin Medium Lab",
    "medium-ethereum":  "Ethereum Medium Lab",
    "medium-solana":    "Solana Medium Lab",
}

DOC_ICONS = {
    "crypto-basics":   "🔑",
    "bitcoin-crypto":  "₿",
    "ethereum-crypto": "Ξ",
    "solana-crypto":   "◎",
    "lab-readme":      "🧪",
    "day10-readme":    "📋",
    "cheatsheet":      "📌",
    "btc-features":    "₿",
    "eth-features":    "Ξ",
    "sol-features":    "◎",
    "medium-overview":  "🧭",
    "medium-bitcoin":   "₿",
    "medium-ethereum":  "Ξ",
    "medium-solana":    "◎",
}

DOC_GROUPS = {
    "🔐 Cryptography Notes":   ["crypto-basics","bitcoin-crypto","ethereum-crypto","solana-crypto"],
    "📁 Lab Documents":        ["lab-readme","day10-readme","cheatsheet"],
    "⛓ Blockchain Features":  ["btc-features","eth-features","sol-features"],
    "🧪 Medium Lab (Deeper)": ["medium-overview","medium-bitcoin","medium-ethereum","medium-solana"],
}

HTML_TEMPLATE = """\
<!DOCTYPE html>
<html lang="{lang}">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>{title} — Linux Master Lab</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Khmer:wght@400;600&family=Noto+Sans+JP&family=Noto+Sans+KR&family=Noto+Sans+SC&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">
  <style>
    :root {{
      --bg:        #0d1117;
      --bg2:       #161b22;
      --bg3:       #21262d;
      --border:    #30363d;
      --text:      #e6edf3;
      --text2:     #8b949e;
      --accent:    #58a6ff;
      --accent2:   #3fb950;
      --accent3:   #d29922;
      --btc:       #f7931a;
      --eth:       #627eea;
      --sol:       #9945ff;
      --code-bg:   #161b22;
      --sidebar-w: 280px;
    }}
    * {{ box-sizing: border-box; margin: 0; padding: 0; }}
    html {{ scroll-behavior: smooth; }}

    body {{
      background: var(--bg);
      color: var(--text);
      font-family: 'Inter', 'Noto Sans Khmer', 'Noto Sans JP',
                   'Noto Sans KR', 'Noto Sans SC', sans-serif;
      font-size: 15px;
      line-height: 1.8;
      display: flex;
      min-height: 100vh;
    }}

    /* ── Sidebar ── */
    #sidebar {{
      width: var(--sidebar-w);
      min-width: var(--sidebar-w);
      background: var(--bg2);
      border-right: 1px solid var(--border);
      height: 100vh;
      position: sticky;
      top: 0;
      overflow-y: auto;
      display: flex;
      flex-direction: column;
    }}

    .sidebar-logo {{
      padding: 20px 16px 12px;
      border-bottom: 1px solid var(--border);
    }}
    .sidebar-logo h1 {{
      font-size: 13px;
      font-weight: 600;
      color: var(--accent);
      letter-spacing: .5px;
      text-transform: uppercase;
    }}
    .sidebar-logo p {{
      font-size: 11px;
      color: var(--text2);
      margin-top: 2px;
    }}

    .lang-tabs {{
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 4px;
      padding: 10px 10px 6px;
      border-bottom: 1px solid var(--border);
    }}
    .lang-tab {{
      text-align: center;
      padding: 5px 2px;
      border-radius: 6px;
      cursor: pointer;
      text-decoration: none;
      color: var(--text2);
      font-size: 11px;
      font-weight: 500;
      border: 1px solid transparent;
      transition: all .15s;
    }}
    .lang-tab:hover {{ background: var(--bg3); color: var(--text); }}
    .lang-tab.active {{
      background: var(--accent);
      color: #fff;
      border-color: var(--accent);
    }}
    .lang-tab .flag {{ font-size: 16px; display: block; margin-bottom: 2px; }}
    .lang-tab .code {{ font-size: 10px; opacity: .8; }}

    .nav-group {{
      padding: 10px 10px 0;
    }}
    .nav-group-title {{
      font-size: 10px;
      font-weight: 600;
      text-transform: uppercase;
      letter-spacing: .8px;
      color: var(--text2);
      padding: 6px 6px 4px;
    }}
    .nav-link {{
      display: flex;
      align-items: center;
      gap: 8px;
      padding: 7px 10px;
      border-radius: 6px;
      text-decoration: none;
      color: var(--text2);
      font-size: 13px;
      transition: all .15s;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }}
    .nav-link:hover {{ background: var(--bg3); color: var(--text); }}
    .nav-link.active {{ background: var(--bg3); color: var(--accent); font-weight: 500; }}
    .nav-icon {{ font-size: 13px; flex-shrink: 0; }}

    /* ── Main content ── */
    #main {{
      flex: 1;
      display: flex;
      flex-direction: column;
      overflow: hidden;
    }}

    .topbar {{
      background: var(--bg2);
      border-bottom: 1px solid var(--border);
      padding: 12px 32px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      position: sticky;
      top: 0;
      z-index: 10;
    }}
    .topbar-title {{
      font-size: 14px;
      font-weight: 600;
      color: var(--text);
    }}
    .topbar-lang {{
      font-size: 12px;
      color: var(--text2);
      background: var(--bg3);
      padding: 3px 10px;
      border-radius: 20px;
      border: 1px solid var(--border);
    }}

    .content-wrap {{
      flex: 1;
      overflow-y: auto;
      padding: 36px 48px 60px;
      max-width: 900px;
      width: 100%;
    }}

    /* ── Home page ── */
    .home-hero {{
      text-align: center;
      padding: 48px 0 32px;
    }}
    .home-hero h1 {{
      font-size: 28px;
      font-weight: 700;
      background: linear-gradient(135deg, var(--accent), var(--accent2));
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      background-clip: text;
      margin-bottom: 8px;
    }}
    .home-hero p {{
      color: var(--text2);
      font-size: 15px;
    }}
    .lang-cards {{
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
      gap: 16px;
      margin-top: 32px;
    }}
    .lang-card {{
      background: var(--bg2);
      border: 1px solid var(--border);
      border-radius: 12px;
      padding: 20px;
      text-decoration: none;
      color: var(--text);
      transition: all .2s;
      display: block;
    }}
    .lang-card:hover {{
      border-color: var(--accent);
      transform: translateY(-2px);
      box-shadow: 0 8px 24px rgba(0,0,0,.4);
    }}
    .lang-card .card-flag {{ font-size: 32px; margin-bottom: 10px; }}
    .lang-card .card-name {{ font-size: 18px; font-weight: 600; margin-bottom: 2px; }}
    .lang-card .card-en   {{ font-size: 12px; color: var(--text2); }}
    .lang-card .card-count {{ font-size: 11px; color: var(--accent2); margin-top: 8px; }}

    /* ── Markdown styles ── */
    .md-body {{ line-height: 1.9; }}

    .md-body h1 {{
      font-size: 26px;
      font-weight: 700;
      border-bottom: 2px solid var(--border);
      padding-bottom: 10px;
      margin: 0 0 24px;
      color: var(--text);
    }}
    .md-body h2 {{
      font-size: 19px;
      font-weight: 600;
      margin: 32px 0 12px;
      color: var(--accent);
      display: flex;
      align-items: center;
      gap: 8px;
    }}
    .md-body h2::before {{
      content: '';
      display: inline-block;
      width: 3px;
      height: 18px;
      background: var(--accent);
      border-radius: 2px;
    }}
    .md-body h3 {{
      font-size: 15px;
      font-weight: 600;
      margin: 20px 0 8px;
      color: var(--accent2);
    }}
    .md-body p {{ margin: 0 0 14px; }}
    .md-body ul, .md-body ol {{
      margin: 0 0 14px 20px;
    }}
    .md-body li {{ margin-bottom: 4px; }}
    .md-body strong {{ color: var(--text); font-weight: 600; }}
    .md-body em {{ color: var(--accent3); font-style: italic; }}
    .md-body hr {{
      border: none;
      border-top: 1px solid var(--border);
      margin: 28px 0;
    }}
    .md-body blockquote {{
      border-left: 3px solid var(--accent3);
      padding: 8px 16px;
      margin: 16px 0;
      background: rgba(210,153,34,.08);
      border-radius: 0 8px 8px 0;
      color: var(--accent3);
    }}

    /* code */
    .md-body code {{
      background: var(--code-bg);
      border: 1px solid var(--border);
      border-radius: 4px;
      padding: 2px 6px;
      font-family: 'JetBrains Mono','Fira Code','Cascadia Code',monospace;
      font-size: 13px;
      color: #ff7b72;
    }}
    .md-body pre {{
      background: var(--code-bg);
      border: 1px solid var(--border);
      border-radius: 10px;
      padding: 18px 20px;
      overflow-x: auto;
      margin: 16px 0;
      position: relative;
    }}
    .md-body pre code {{
      background: none;
      border: none;
      padding: 0;
      color: #a5d6ff;
      font-size: 13px;
      line-height: 1.6;
    }}

    /* tables */
    .md-body table {{
      width: 100%;
      border-collapse: collapse;
      margin: 16px 0;
      border-radius: 8px;
      overflow: hidden;
      border: 1px solid var(--border);
    }}
    .md-body th {{
      background: var(--bg3);
      color: var(--accent);
      font-size: 12px;
      font-weight: 600;
      text-transform: uppercase;
      letter-spacing: .5px;
      padding: 10px 14px;
      text-align: left;
      border-bottom: 1px solid var(--border);
    }}
    .md-body td {{
      padding: 9px 14px;
      border-bottom: 1px solid var(--border);
      font-size: 14px;
      vertical-align: top;
    }}
    .md-body tr:last-child td {{ border-bottom: none; }}
    .md-body tr:nth-child(even) td {{ background: rgba(255,255,255,.02); }}
    .md-body tr:hover td {{ background: rgba(88,166,255,.05); }}

    /* Khmer specific */
    :lang(km), [lang="km"] {{
      font-family: 'Noto Sans Khmer', 'Noto Sans', sans-serif;
      font-size: 16px;
      line-height: 2.1;
    }}

    /* ── Responsive ── */
    @media (max-width: 700px) {{
      #sidebar {{ display: none; }}
      .content-wrap {{ padding: 20px 16px 40px; }}
    }}
  </style>
</head>
<body>
  <nav id="sidebar">
    <div class="sidebar-logo">
      <h1>🧪 Linux Master Lab</h1>
      <p>Translation Viewer</p>
    </div>

    <div class="lang-tabs">
      {lang_tabs}
    </div>

    <div id="nav-links">
      {nav_links}
    </div>
  </nav>

  <div id="main">
    <div class="topbar">
      <span class="topbar-title">{topbar_title}</span>
      <span class="topbar-lang">{topbar_lang}</span>
    </div>
    <div class="content-wrap">
      {body}
    </div>
  </div>
</body>
</html>
"""

def build_lang_tabs(active_lang):
    tabs = []
    for code, info in LANGUAGES.items():
        cls = "lang-tab active" if code == active_lang else "lang-tab"
        tabs.append(
            f'<a class="{cls}" href="/{code}">'
            f'<span class="flag">{info["flag"]}</span>'
            f'<span class="code">{code.upper()}</span>'
            f'</a>'
        )
    return "\n".join(tabs)

def build_nav_links(active_lang, active_doc):
    if not active_lang:
        return ""
    links = []
    for group_name, keys in DOC_GROUPS.items():
        links.append(f'<div class="nav-group">')
        links.append(f'<div class="nav-group-title">{group_name}</div>')
        for key in keys:
            icon  = DOC_ICONS.get(key, "📄")
            label = DOCS.get(key, key)
            cls   = "nav-link active" if key == active_doc else "nav-link"
            links.append(
                f'<a class="{cls}" href="/{active_lang}/{key}" title="{label}">'
                f'<span class="nav-icon">{icon}</span>{label}'
                f'</a>'
            )
        links.append('</div>')
    return "\n".join(links)

def count_docs(code):
    """Number of .md translation files for a language code (0 if dir missing)."""
    try:
        return sum(1 for _ in (TRANS_DIR / code).glob("*.md"))
    except OSError:
        return 0

def render_home():
    cards = []
    for code, info in LANGUAGES.items():
        cards.append(
            f'<a class="lang-card" href="/{code}">'
            f'<div class="card-flag">{info["flag"]}</div>'
            f'<div class="card-name">{info["name"]}</div>'
            f'<div class="card-en">{info["english"]}</div>'
            f'<div class="card-count">{count_docs(code)} documents</div>'
            f'</a>'
        )
    return (
        '<div class="home-hero">'
        '<h1>🌍 Linux Master Lab Translations</h1>'
        '<p>Select a language to explore cryptography &amp; blockchain content</p>'
        '</div>'
        '<div class="lang-cards">' + "\n".join(cards) + "</div>"
    )

def render_lang_home(lang_code):
    info  = LANGUAGES.get(lang_code, {})
    name  = info.get("name", lang_code)
    flag  = info.get("flag", "")
    links = []
    for group_name, keys in DOC_GROUPS.items():
        links.append(f'<h3 style="color:var(--text2);font-size:12px;text-transform:uppercase;letter-spacing:.8px;margin:24px 0 10px;">{group_name}</h3>')
        links.append('<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:10px;">')
        for key in keys:
            icon  = DOC_ICONS.get(key, "📄")
            label = DOCS.get(key, key)
            links.append(
                f'<a href="/{lang_code}/{key}" style="'
                f'display:flex;align-items:center;gap:10px;padding:12px 14px;'
                f'background:var(--bg2);border:1px solid var(--border);border-radius:8px;'
                f'text-decoration:none;color:var(--text);font-size:13px;'
                f'transition:all .15s;" '
                f'onmouseover="this.style.borderColor=\'var(--accent)\'" '
                f'onmouseout="this.style.borderColor=\'var(--border)\'">'
                f'<span style="font-size:18px">{icon}</span>{label}'
                f'</a>'
            )
        links.append("</div>")
    body = (
        f'<h1 style="font-size:28px;margin-bottom:4px">{flag} {name}</h1>'
        f'<p style="color:var(--text2);margin-bottom:8px">{info.get("english","")} — select a document below</p>'
        + "\n".join(links)
    )
    return body

def md_to_html(md_text):
    return markdown.markdown(
        md_text,
        extensions=["tables", "fenced_code", "codehilite", "toc"],
        extension_configs={
            "codehilite": {"css_class": "highlight", "guess_lang": False},
        }
    )

def build_page(lang_code, doc_key, body_html, title):
    lang_attr = lang_code if lang_code else "en"
    lang_info = LANGUAGES.get(lang_code, {})
    lang_name = f'{lang_info.get("flag","🌍")} {lang_info.get("name","")} — {lang_info.get("english","")}'
    return HTML_TEMPLATE.format(
        lang        = lang_attr,
        title       = title,
        lang_tabs   = build_lang_tabs(lang_code),
        nav_links   = build_nav_links(lang_code, doc_key),
        topbar_title= title,
        topbar_lang = lang_name if lang_code else "Linux Master Lab",
        body        = body_html,
    )

class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass   # silence request logs

    def send_html(self, html, code=200):
        enc = html.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type",   "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(enc)))
        self.end_headers()
        self.wfile.write(enc)

    def do_GET(self):
        path  = urllib.parse.unquote(self.path.rstrip("/")) or "/"
        parts = [p for p in path.split("/") if p]

        # ── / home ──
        if not parts:
            html = build_page("", "", render_home(), "Linux Master Lab Translations")
            self.send_html(html)
            return

        lang_code = parts[0]
        if lang_code not in LANGUAGES:
            self.send_html("<h1>Not found</h1>", 404)
            return

        # ── /lang home ──
        if len(parts) == 1:
            body  = render_lang_home(lang_code)
            info  = LANGUAGES[lang_code]
            title = f'{info["flag"]} {info["name"]} — {info["english"]}'
            html  = build_page(lang_code, "", body, title)
            self.send_html(html)
            return

        # ── /lang/doc ──
        doc_key = parts[1]
        if doc_key not in DOCS:
            self.send_html("<h1>Document not found</h1>", 404)
            return

        md_file = TRANS_DIR / lang_code / f"{doc_key}.md"
        fallback = False
        if not md_file.exists():
            en_file = TRANS_DIR / "en" / f"{doc_key}.md"
            if en_file.exists():
                md_file  = en_file
                fallback = True
            else:
                self.send_html(
                    f'<div style="padding:40px;color:#e6edf3;font-family:sans-serif">'
                    f'<h2>Translation not available</h2>'
                    f'<p style="color:#8b949e">File: {md_file}</p></div>',
                    404
                )
                return

        md_text  = md_file.read_text(encoding="utf-8")
        body_md  = md_to_html(md_text)
        notice = ""
        if fallback:
            lang_name = LANGUAGES[lang_code]["english"]
            notice = (
                f'<div style="margin-bottom:20px;padding:10px 16px;'
                f'background:rgba(210,153,34,.08);border:1px solid var(--border);'
                f'border-left:3px solid #d29922;border-radius:0 8px 8px 0;'
                f'color:#d29922;font-size:14px;">'
                f'⚠️ This document is not yet translated in {lang_name} — showing English.</div>'
            )
        content_lang = "en" if fallback else lang_code
        body_html = f'{notice}<article class="md-body" lang="{content_lang}">{body_md}</article>'
        title = f'{DOC_ICONS.get(doc_key,"")} {DOCS[doc_key]}'
        html  = build_page(lang_code, doc_key, body_html, title)
        self.send_html(html)

if __name__ == "__main__":
    os.chdir(str(Path(__file__).parent))
    with socketserver.TCPServer(("", PORT), Handler) as httpd:
        httpd.allow_reuse_address = True
        print(f"\n  🌍 Linux Master Lab — Translation Viewer")
        print(f"  ─────────────────────────────────────────")
        print(f"  Open in browser:  http://localhost:{PORT}")
        print(f"  Press Ctrl+C to stop.\n")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\n  Server stopped.")
