#!/usr/bin/env python3
"""Make the README and the website's home page in other languages from the English ones.

English is written by hand, in README.md and site/index.html. Each piece of their text (a paragraph, a heading, a list,
a table, a label) is looked up in docs/i18n/LANG.json, which maps the English piece to its translation. A piece that
has no translation stays in English. From that this script writes, for every language in LANGS:

    docs/readme/README.LANG.md        the README
    site/LANG/index.html              the home page (the folder name is in lower case)
    site/assets/download-*.LANG.svg   the three Download buttons

and, in the English files, the parts that list the languages: the row of links in README.md, and in site/index.html the
row of links, the hreflang links and the script that sends a first-time visitor to the page in their browser's
language. site/sitemap.xml lists the pages too.

    python3 docs/i18n.py                 # write the files
    python3 docs/i18n.py --check         # change nothing; fail if a file is out of date (CI runs this)
    python3 docs/i18n.py todo LANG       # print, as a JSON list, the English pieces that have no translation yet
    python3 docs/i18n.py add LANG FILE   # merge {"english": "translation", ...} from FILE, after checking each pair
    python3 docs/i18n.py prune           # drop translations of pieces that are no longer in the English files

Translating happens outside this script, with whatever you like, from the list that `todo` prints. `add` refuses a
translation that lost a link, a piece of code, a tag, a number or a line, so no command changes with the language.
Run docs/build_site.py first when the header or the footer changed. Python 3.9 or later, nothing to install.
"""
import collections
import html
import html.parser
import json
import pathlib
import re
import sys
import unicodedata

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE = ROOT / "site"
MEMORY = ROOT / "docs" / "i18n"
READMES = ROOT / "docs" / "readme"
BASE = "https://jackson-cmd.github.io/claude-multi-desktop/"
REPO = "https://github.com/jackson-cmd/claude-multi-desktop"

LANGS = [  # (code, the language's own name); the website's folder is the code in lower case
    ("zh-CN", "简体中文"),
    ("zh-TW", "繁體中文"),
    ("ja", "日本語"),
    ("ko", "한국어"),
    ("es", "Español"),
    ("fr", "Français"),
    ("de", "Deutsch"),
    ("pt-BR", "Português"),
]
BUTTONS = [("macos", "Download for macOS"), ("windows", "Download for Windows"), ("linux", "Download for Linux")]
TALL = 32                                           # the buttons' height, also the height the README gives them
NOTE = f"This page is a translation. The [English README]({REPO}#readme) is the reference."


def folder(code):
    return code.lower()


# ---------- the translations ----------

def memory(code):
    path = MEMORY / f"{code}.json"
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def save_memory(code, pairs):
    MEMORY.mkdir(parents=True, exist_ok=True)
    text = json.dumps(dict(sorted(pairs.items())), ensure_ascii=False, indent=1) + "\n"
    (MEMORY / f"{code}.json").write_text(text, encoding="utf-8")


def bare(text):
    """The text with its tags, code and links taken out: what a translator changes."""
    text = re.sub(r"<code>.*?</code>|`[^`\n]+`", " ", text, flags=re.S)
    text = re.sub(r"</?[a-zA-Z][^>]*>", " ", text)
    return re.sub(r"\]\([^)\s]+\)", "]", text)


def has_words(text):
    return bool(re.search(r"[^\W\d_]{2}", bare(text)))


def problems(src, dst):
    """Why dst cannot stand in for src; empty when it can."""
    found = []
    if not dst.strip() or dst != dst.strip():
        return ["empty, or spaces around it"]

    def same(name, pattern, flags=0):
        a = collections.Counter(re.findall(pattern, src, flags))
        b = collections.Counter(re.findall(pattern, dst, flags))
        if a != b:
            found.append(f"{name} differ: {sorted((a - b).elements())[:3]} missing, {sorted((b - a).elements())[:3]} new")

    same("code spans", r"`[^`\n]+`")
    same("code elements", r"<code>.*?</code>", re.S)
    same("link targets", r"\]\(([^)\s]+)\)")
    same("tags", r"</?[a-zA-Z][^>]*>")
    a, b = src.split("\n"), dst.split("\n")
    if len(a) != len(b):
        found.append(f"{len(a)} lines became {len(b)}")
    else:
        lead = re.compile(r"\s*(?:[-*] |\d+\. |> ?|#{1,6} |\|)?")
        for x, y in zip(a, b):
            if lead.match(x).group(0) != lead.match(y).group(0) or x.count("|") != y.count("|"):
                found.append(f"a line starts differently or has other columns: {y[:50]!r}")
                break
    if dst.count("**") != src.count("**"):
        found.append("another number of **")
    for kept in set(KEPT.findall(src)):
        if kept not in dst:
            found.append(f"{kept!r} is gone or changed")
    for number in set(re.findall(r"\d+(?:\.\d+)+|\d{3,}", bare(src))):
        if number not in dst and not (number.count(".") == 1 and number.replace(".", ",") in dst):   # $9.99 is 9,99 $ in French
            found.append(f"the number {number} is gone")
    def loose(text):   # a bare &, < or > would break the page where the English piece has none
        return re.search(r"&(?!#?\w+;)|[<>]", re.sub(r"</?[a-zA-Z][^>]*>|`[^`\n]+`", "", text))

    if loose(dst) and not loose(src):
        found.append("a bare &, < or >")
    return found


KEPT = re.compile(r"claude-multi-desktop (?:add|open|list|status|update|quit|peers|separate|share|remove|bar|icon|rename|doctor)\b"
                  r"(?: (?:Work|NAME|--[a-z][a-z-]+))*|\b(?:share|separate|remove) Work\b(?: --[a-z][a-z-]+)*|"
                  r"~/[A-Za-z0-9_./-]*[A-Za-z0-9_]|--[a-z][a-z-]+|CLAUDE\.md|ListAgents|SendMessage")


def lookup(pairs, src):
    dst = pairs.get(src)
    return dst if dst and not problems(src, dst) else src


# ---------- the README ----------

def md_blocks(text):
    """The text as blocks, and each blank line between them as a block of its own: "".join(blocks) is the text."""
    blocks, cur, fence = [], "", False
    for line in text.splitlines(keepends=True):
        if line.startswith("```"):
            fence = not fence
        if line.strip() or fence:
            cur += line
            continue
        if cur:
            blocks.append(cur)
            cur = ""
        blocks.append(line)
    if cur:
        blocks.append(cur)
    return blocks


def md_kind(block):
    body = block.strip("\n")
    if not body:
        return "blank"
    if body.startswith("```"):
        return "code"
    if body.startswith("<"):
        return "html"
    if all(line.startswith("[![") for line in body.split("\n")):
        return "badges"
    return "text"


SUMMARY = re.compile(r"(<summary>)(.*?)(</summary>)", re.S)


def readme_pieces(text):
    pieces = []
    for block in md_blocks(text):
        kind = md_kind(block)
        if kind == "text":
            pieces.append(block.strip("\n"))
        elif kind == "html":
            pieces += [m.group(2) for m in SUMMARY.finditer(block)]
            pieces += [html.unescape(m.group(2)) for m in ATTR.finditer(block)]
    return pieces


def slug(heading, seen):
    """GitHub's anchor for a heading; seen counts the anchors given out so far."""
    text = re.sub(r"`|\*\*|\[([^\]]*)\]\([^)]*\)", lambda m: m.group(1) or "", heading)
    text = re.sub(r"[^\w\- ]", "", text.strip().lower()).replace(" ", "-")
    n = seen.get(text, 0)
    seen[text] = n + 1
    return text if n == 0 else f"{text}-{n}"


def language_row(current, link):
    cells = ["**English**" if current == "en" else f"[English]({link('en')})"]
    for code, name in LANGS:
        cells.append(f"**{name}**" if code == current else f"[{name}]({link(code)})")
    return "<!-- languages -->\n" + " | ".join(cells) + "\n<!-- /languages -->"


def readme_link(code):
    return f"{REPO}#readme" if code == "en" else f"{REPO}/blob/main/docs/readme/README.{code}.md"


LANG_BLOCK = re.compile(r"<!-- languages -->.*?<!-- /languages -->", re.S)


def english_readme(text):
    if not LANG_BLOCK.search(text):
        raise SystemExit("README.md: no <!-- languages --> block under the title")
    return LANG_BLOCK.sub(lambda m: language_row("en", readme_link), text)


def translated_readme(text, code, pairs):
    out, anchors, seen_en, seen_to = [], {}, {}, {}
    for block in md_blocks(text):
        kind, body = md_kind(block), block.strip("\n")
        tail = block[len(block.rstrip("\n")):]
        if kind == "text":
            new = lookup(pairs, body)
            if body.startswith("#"):
                anchors[slug(body.lstrip("# "), seen_en)] = slug(new.lstrip("# "), seen_to)
            out.append(new + tail)
        elif kind == "html":
            new = SUMMARY.sub(lambda m: m.group(1) + lookup(pairs, m.group(2)) + m.group(3), body)
            if LANG_BLOCK.search(new):
                new = LANG_BLOCK.sub(lambda m: language_row(code, readme_link) + "\n\n" + lookup(pairs, NOTE), new)
            new = ATTR.sub(lambda m: m.group(1) + html.escape(lookup(pairs, html.unescape(m.group(2)))) + m.group(3), new)
            for key, _ in BUTTONS:
                new = new.replace(f"assets/download-{key}.svg", f"assets/download-{key}.{folder(code)}.svg")
            out.append(new + tail)
        else:
            out.append(block)
    result = "".join(out)
    result = re.sub(r"\]\(#([^)\s]+)\)", lambda m: f"](#{anchors.get(m.group(1), m.group(1))})", result)
    return result.replace(f"]({BASE})", f"]({BASE}{folder(code)}/)")


# ---------- the home page ----------

BLOCKS = {"p", "h1", "h2", "h3", "h4", "li", "td", "th", "summary", "figcaption", "dt", "dd"}
SKIP = {"script", "style", "pre", "head"}
VOID = {"meta", "link", "img", "br", "hr", "input", "source", "track", "wbr", "area", "base", "col", "embed"}
META = re.compile(r'(<meta (?:name|property)="(?:description|og:title|og:description|og:image:alt|twitter:title|'
                  r'twitter:description)" content=")([^"]*)(")')
TITLE = re.compile(r"(<title>)(.*?)(</title>)", re.S)
ATTR = re.compile(r'\b((?:alt|aria-label)=")([^"]+)(")')
JSONLD = re.compile(r'(<script type="application/ld\+json">)(.*?)(</script>)', re.S)


class Spans(html.parser.HTMLParser):
    """Where the pieces of text are in a page: (start, end) of each innermost block, and of text outside any block."""

    def __init__(self, text):
        super().__init__(convert_charrefs=False)
        self.text, self.stack, self.spans = text, [], []
        self.lines = [0]
        for line in text.split("\n"):
            self.lines.append(self.lines[-1] + len(line) + 1)
        self.feed(text)
        self.close()
        if self.stack:
            raise SystemExit(f"index.html: <{self.stack[-1][0]}> is never closed")

    def here(self):
        line, col = self.getpos()
        return self.lines[line - 1] + col

    def handle_starttag(self, tag, attrs):
        if tag in VOID:
            return
        if tag in BLOCKS:
            for entry in self.stack:
                entry[2] = True                      # it holds another block, so it is not a piece itself
        self.stack.append([tag, self.here() + len(self.get_starttag_text()), False])

    def handle_endtag(self, tag):
        if tag in VOID:
            return
        if not self.stack or self.stack[-1][0] != tag:
            raise SystemExit(f"index.html: </{tag}> at {self.getpos()} closes nothing")
        name, start, holds_block = self.stack.pop()
        if name in BLOCKS and not holds_block and not self.inside(SKIP):
            self.spans.append((start, self.here()))

    def handle_data(self, data):
        if data.strip() and not self.inside(SKIP | BLOCKS):
            start = self.here() + len(data) - len(data.lstrip())
            self.spans.append((start, start + len(data.strip())))

    def inside(self, tags):
        return any(entry[0] in tags for entry in self.stack)


def body_spans(page):
    """(start, end) of every piece of the page's body that has words, in order, trimmed."""
    spans = []
    for start, end in sorted(Spans(page).spans):
        inner = page[start:end]
        lead = len(inner) - len(inner.lstrip())
        inner = inner.strip()
        if has_words(inner):
            spans.append((start + lead, start + lead + len(inner)))
    return spans


def jsonld_strings(node, out):
    """The strings of a JSON-LD block that a visitor reads: questions, answers and descriptions."""
    if isinstance(node, dict):
        for key, value in node.items():
            if isinstance(value, str) and (key in ("description", "text") or (key == "name" and node.get("@type") == "Question")):
                out.append((node, key))
            else:
                jsonld_strings(value, out)
    elif isinstance(node, list):
        for value in node:
            jsonld_strings(value, out)
    return out


def set_block(page, name, content):
    pat = re.compile(rf"<!-- {name} -->.*?<!-- /{name} -->", re.S)
    if not pat.search(page):
        raise SystemExit(f"site/index.html: no <!-- {name} --> block")
    return pat.sub(lambda m: f"<!-- {name} -->{content}<!-- /{name} -->", page)


def page_pieces(page):
    page = set_block(set_block(page, "languages", ""), "autolang", "")
    pieces = [html.unescape(m.group(2)) for m in TITLE.finditer(page)]
    pieces += [html.unescape(m.group(2)) for m in META.finditer(page)]
    for m in JSONLD.finditer(page):
        pieces += [node[key] for node, key in jsonld_strings(json.loads(m.group(2)), [])]
    pieces += [page[a:b] for a, b in body_spans(page)]
    pieces += [html.unescape(m.group(2)) for m in ATTR.finditer(page[page.index("<body"):])]
    return pieces


def hreflang():
    rows = [f'<link rel="alternate" hreflang="en" href="{BASE}">']
    rows += [f'<link rel="alternate" hreflang="{code}" href="{BASE}{folder(code)}/">' for code, _ in LANGS]
    rows.append(f'<link rel="alternate" hreflang="x-default" href="{BASE}">')
    return "\n" + "\n".join(rows) + "\n"


def autolang():
    """On the English page only: go to the language the visitor chose before, or else to the browser's."""
    have = json.dumps([folder(code) for code, _ in LANGS], separators=(",", ":"))
    return ("\n<script>\n(function () {\n"
            "  try {\n"
            f"    var have = {have}, to = localStorage.getItem(\"lang\");\n"
            "    if (!to) {\n"
            "      var tags = navigator.languages || [navigator.language];\n"
            "      for (var i = 0; i < tags.length && !to; i++) {\n"
            "        var t = String(tags[i] || \"\").toLowerCase(), first = t.split(\"-\")[0];\n"
            "        if (first === \"en\") to = \"en\";\n"
            "        else if (first === \"zh\") to = /hant|tw|hk|mo/.test(t) ? \"zh-tw\" : \"zh-cn\";\n"
            "        else if (first === \"pt\") to = \"pt-br\";\n"
            "        else if (have.indexOf(first) >= 0) to = first;\n"
            "      }\n"
            "    }\n"
            "    var at = have.indexOf(to);   // the folder comes from this list, never from what was stored\n"
            "    if (at >= 0) location.replace(have[at] + \"/\" + location.search + location.hash);\n"
            "  } catch (e) {}\n"
            "})();\n</script>\n")


def switcher(current):
    """The row of languages under the header. A click is remembered, so the English page stays English after it."""
    up = "" if current == "en" else "../"
    rows = []
    for code, name in [("en", "English")] + LANGS:
        target = "./" if code == current else (up or "./") if code == "en" else f"{up}{folder(code)}/"
        cur = ' aria-current="true"' if code == current else ""
        rows.append(f'  <a href="{target}" data-lang="{folder(code)}" lang="{code}" hreflang="{code}"{cur}>{name}</a>')
    return ('\n<nav class="langs" aria-label="Language">\n' + "\n".join(rows) + "\n</nav>\n"
            '<script>document.querySelector(".langs").addEventListener("click",function(e){var a=e.target.closest("a[data-lang]");'
            'if(a)try{localStorage.setItem("lang",a.getAttribute("data-lang"))}catch(x){}})</script>\n')


def english_page(page):
    page = set_block(page, "hreflang", hreflang())
    page = set_block(page, "autolang", autolang())
    return set_block(page, "languages", switcher("en"))


def relative(m):
    name, value = m.group(1), m.group(2)
    if value.startswith(("http://", "https://", "#", "mailto:", "data:", "/", "../")) or value == "./" or value.startswith("./#"):
        return m.group(0)
    return f'{name}="../{value[2:] if value.startswith("./") else value}"'


def translated_page(page, code, pairs):
    page = set_block(set_block(page, "languages", ""), "autolang", "")
    out, at = [], 0
    for start, end in body_spans(page):
        out += [page[at:start], lookup(pairs, page[start:end])]
        at = end
    page = "".join(out) + page[at:]

    def plain(m):
        return m.group(1) + html.escape(lookup(pairs, html.unescape(m.group(2)))) + m.group(3)

    def structured(m):
        data = json.loads(m.group(2))
        for node, key in jsonld_strings(data, []):
            node[key] = lookup(pairs, node[key])
        return m.group(1) + "\n" + json.dumps(data, ensure_ascii=False, indent=2).replace("</", "<\\/") + "\n" + m.group(3)

    head, body = page[:page.index("<body")], page[page.index("<body"):]
    head = JSONLD.sub(structured, META.sub(plain, TITLE.sub(plain, head)))
    page = head + ATTR.sub(plain, body)
    here = f"{BASE}{folder(code)}/"
    page = page.replace('<html lang="en">', f'<html lang="{code}">', 1)
    page = page.replace(f'<link rel="canonical" href="{BASE}">', f'<link rel="canonical" href="{here}">', 1)
    page = page.replace(f'<meta property="og:url" content="{BASE}">', f'<meta property="og:url" content="{here}">', 1)
    page = re.sub(r'\b(href|src|poster)="([^"]*)"', relative, page)
    page = page.replace('register("sw.js"', 'register("../sw.js"')
    page = set_block(page, "hreflang", hreflang())
    page = set_block(page, "languages", switcher(code))
    return page.replace("<!-- autolang --><!-- /autolang -->\n", "")


# ---------- the Download buttons ----------

# How wide a letter is in a bold sans-serif, in thousandths of the font size (Helvetica Bold's figures, which the
# system fonts stay close to). The label is then set to exactly that width, so the space around it is the same
# on every system whatever font it has.
NARROW = {**dict.fromkeys("ijlI", 278), **dict.fromkeys("ft", 333), "r": 389, " ": 278}
WIDE = {"m": 889, "w": 778, "M": 833, "W": 944, "G": 778, "O": 778, "Q": 778}


def advance(ch):
    if unicodedata.east_asian_width(ch) in "WF":
        return 1000
    base = unicodedata.normalize("NFD", ch)[0]
    if base in NARROW or base in WIDE:
        return NARROW.get(base) or WIDE[base]
    return 685 if base.isupper() else 585 if base.isalnum() else 400


def button(label):
    """A green button 32 high, the size of GitHub's own buttons, as wide as its label."""
    long = int(sum(advance(ch) for ch in label) * 14 / 1000 + 0.5)
    width = 34 + long + 14
    text = html.escape(label)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{TALL}" viewBox="0 0 {width} {TALL}" role="img" aria-label="{text}">\n'
            f"  <title>{text}</title>\n"
            f'  <rect width="{width}" height="{TALL}" rx="6" fill="#1f883d"/>\n'
            '  <path d="M20 8.5v10m-4.5-4 4.5 4.5 4.5-4.5M14 23.5h12" fill="none" stroke="#fff" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>\n'
            f'  <text x="34" y="21" textLength="{long}" font-family="-apple-system,BlinkMacSystemFont,\'Segoe UI\',Helvetica,Arial,sans-serif" '
            f'font-size="14" font-weight="600" fill="#fff">{text}</text>\n'
            "</svg>\n")


# ---------- everything ----------

def all_pieces():
    readme = (ROOT / "README.md").read_text(encoding="utf-8")
    page = (SITE / "index.html").read_text(encoding="utf-8")
    seen, out = set(), []
    for piece in readme_pieces(LANG_BLOCK.sub("", readme)) + [NOTE] + [label for _, label in BUTTONS] + page_pieces(page):
        if piece not in seen and has_words(piece):
            seen.add(piece)
            out.append(piece)
    return out


def sitemap(text):
    home = re.search(rf"<url><loc>{re.escape(BASE)}</loc><lastmod>([^<]+)</lastmod></url>", text)
    if not home:
        raise SystemExit("site/sitemap.xml: the home page is not listed")
    rows = "".join(f"\n  <url><loc>{BASE}{folder(code)}/</loc><lastmod>{home.group(1)}</lastmod></url>" for code, _ in LANGS)
    pat = re.compile(r"<!-- languages -->.*?<!-- /languages -->", re.S)
    if not pat.search(text):
        raise SystemExit("site/sitemap.xml: no <!-- languages --> block")
    return pat.sub(lambda m: f"<!-- languages -->{rows}\n  <!-- /languages -->", text)


def outputs():
    readme = english_readme((ROOT / "README.md").read_text(encoding="utf-8"))
    page = english_page((SITE / "index.html").read_text(encoding="utf-8"))
    files = {ROOT / "README.md": readme, SITE / "index.html": page,
             SITE / "sitemap.xml": sitemap((SITE / "sitemap.xml").read_text(encoding="utf-8"))}
    for key, label in BUTTONS:                      # the English buttons come from the same drawing
        files[SITE / "assets" / f"download-{key}.svg"] = button(label)
    if re.search(r"\]\((?!https?://|#|mailto:)", readme):
        raise SystemExit("README.md: a link that is not a full URL would break in docs/readme/")
    for code, _ in LANGS:
        pairs = memory(code)
        files[READMES / f"README.{code}.md"] = translated_readme(readme, code, pairs)
        files[SITE / folder(code) / "index.html"] = translated_page(page, code, pairs)
        for key, label in BUTTONS:
            files[SITE / "assets" / f"download-{key}.{folder(code)}.svg"] = button(lookup(pairs, label))
    return files


def main():
    args = sys.argv[1:]
    codes = [code for code, _ in LANGS]
    if args[:1] == ["todo"] and args[1:2] and args[1] in codes:
        pairs = memory(args[1])
        print(json.dumps([p for p in all_pieces() if p not in pairs or problems(p, pairs[p])], ensure_ascii=False, indent=1))
        return
    if args[:1] == ["add"] and len(args) == 3 and args[1] in codes:
        pairs, wanted, bad = memory(args[1]), set(all_pieces()), 0
        for src, dst in json.loads(pathlib.Path(args[2]).read_text(encoding="utf-8")).items():
            why = ["not a piece of the English files"] if src not in wanted else problems(src, dst)
            if why:
                bad += 1
                print(f"refused: {src[:60]!r}: {'; '.join(why)}", file=sys.stderr)
            else:
                pairs[src] = dst
        save_memory(args[1], pairs)
        print(f"{args[1]}: {len(pairs)} translations, {bad} refused")
        return
    if args == ["prune"]:
        wanted = set(all_pieces())
        for code in codes:
            pairs = memory(code)
            save_memory(code, {src: dst for src, dst in pairs.items() if src in wanted})
        return
    if args not in ([], ["--check"]):
        raise SystemExit(__doc__)
    files = outputs()
    stale = [p for p, text in files.items() if not p.exists() or p.read_text(encoding="utf-8") != text]
    for p in stale:
        if args:
            print(f"out of date: {p.relative_to(ROOT)} (run python3 docs/i18n.py)")
        else:
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(files[p], encoding="utf-8")
            print(f"wrote {p.relative_to(ROOT)}")
    if args and stale:
        sys.exit(1)


if __name__ == "__main__":
    main()
