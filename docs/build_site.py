"""Build the website's manual page from docs/manual.md, and give every page the same header and footer.

The manual is written once, in docs/manual.md, which GitHub shows as it is. This script turns it into
site/manual.html, and writes the site's header and footer into every page between their markers
(<!-- site-header --> … <!-- /site-header -->, <!-- site-footer --> … <!-- /site-footer -->), so the navigation is the
same on each page. Run it after editing the manual or the header:

    python3 docs/build_site.py           # write the pages
    python3 docs/build_site.py --check   # change nothing; fail if a page is out of date (CI runs this)

It understands the Markdown the manual uses: headings, paragraphs, lists, fenced code, pipe tables, pictures on a line
of their own, and **bold**, *italic*, `code` and [links] inside text. Python 3.9 or later, nothing to install.
"""
import html
import pathlib
import re
import struct
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE = ROOT / "site"
MANUAL_MD = ROOT / "docs" / "manual.md"
MANUAL_HTML = SITE / "manual.html"
BASE = "https://jackson-cmd.github.io/claude-multi-desktop/"
REPO = "https://github.com/jackson-cmd/claude-multi-desktop"

NAV = [  # (label, path from the site root, or a full URL)
    ("Manual", "manual.html"),
    ("Install", "#install"),
    ("FAQ", "#faq"),
    ("Changelog", REPO + "/blob/main/CHANGELOG.md"),
    ("GitHub", REPO),
]


def href(target, prefix):
    if target.startswith("http"):
        return target
    if target.startswith("#"):                      # a section of the home page
        return (prefix or "./") + target
    return prefix + target


def header(prefix, current):
    links = []
    for label, target in NAV:
        cur = ' aria-current="page"' if target == current else ""
        links.append(f'      <a href="{href(target, prefix)}"{cur}>{label}</a>')
    return ("<!-- site-header -->\n"
            '<header class="site">\n'
            '  <div class="bar">\n'
            f'    <a class="brand" href="{prefix or "./"}"><img src="{prefix}icons/icon.svg" width="26" height="26" alt="">'
            "claude-multi-desktop</a>\n"
            '    <nav aria-label="Site">\n' + "\n".join(links) + "\n"
            "    </nav>\n"
            "  </div>\n"
            "</header>\n"
            "<!-- /site-header -->")


def footer(prefix):
    return ("<!-- site-footer -->\n"
            '<footer class="site">\n'
            '  <div class="cols">\n'
            "    <div>\n"
            "      <p><strong>claude-multi-desktop</strong></p>\n"
            "      <p>Several Claude Desktop accounts side by side on macOS, Windows and Linux. Free and open source under the MIT "
            "license.</p>\n"
            "    </div>\n"
            "    <div>\n"
            "      <p><strong>Learn</strong></p>\n"
            f'      <p><a href="{prefix}manual.html">Manual</a><br><a href="{REPO}/blob/main/docs/guide.md">Full guide</a>'
            f'<br><a href="{prefix}guides/two-claude-accounts-on-mac.html">Two accounts on a Mac</a>'
            f'<br><a href="{prefix}guides/two-claude-accounts-on-windows.html">Two accounts on Windows</a>'
            f'<br><a href="{prefix}guides/two-claude-accounts-on-linux.html">Two accounts on Linux</a>'
            f'<br><a href="{prefix}guides/claude-code-sessions-across-accounts.html">Sessions across accounts</a></p>\n'
            "    </div>\n"
            "    <div>\n"
            "      <p><strong>Project</strong></p>\n"
            f'      <p><a href="{REPO}/releases/latest">Latest release</a><br><a href="{REPO}/blob/main/CHANGELOG.md">'
            f'Changelog</a><br><a href="{REPO}/issues">Report a problem</a><br><a href="{REPO}">Source code</a></p>\n'
            "    </div>\n"
            "  </div>\n"
            "  <p class=\"fine\">An independent project, not affiliated with or endorsed by Anthropic. “Claude” is a "
            "trademark of Anthropic. Built for one person with a personal and a work account, for legitimate use only: "
            f'not for getting around usage limits or sharing accounts (<a href="{prefix or "./"}#disclaimer">disclaimer</a>).'
            "</p>\n"
            "</footer>\n"
            "<!-- /site-footer -->")


# ---------- Markdown ----------

def slug(text):
    """GitHub's anchor for a heading."""
    text = re.sub(r"[^\w\- ]", "", text.lower())
    return text.replace(" ", "-")


def link_target(url):
    if url.startswith(("http://", "https://", "#")):
        return url
    if url.startswith("../site/"):
        return url[len("../site/"):]
    path, _, anchor = url.partition("#")
    if path == "../README.md":
        return REPO + ("#" + anchor if anchor else "")
    if path.endswith(".md"):
        return f"{REPO}/blob/main/docs/{path}" + ("#" + anchor if anchor else "")
    raise SystemExit(f"manual.md: do not know where {url} goes on the website")


def inline(text):
    spans = []

    def keep(s):
        spans.append(s)
        return f"\x00{len(spans) - 1}\x00"

    text = re.sub(r"`([^`]+)`", lambda m: keep(f"<code>{html.escape(m.group(1))}</code>"), text)
    text = html.escape(text, quote=False)
    text = re.sub(r"\[([^\]]+)\]\(([^)]+)\)",
                  lambda m: f'<a href="{html.escape(link_target(m.group(2)))}">{m.group(1)}</a>', text)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(r"(?<![\w*])\*(?!\s)(.+?)(?<!\s)\*(?![\w*])", r"<em>\1</em>", text)
    return re.sub(r"\x00(\d+)\x00", lambda m: spans[int(m.group(1))], text)


def png_size(path):
    with open(path, "rb") as f:
        head = f.read(24)
    return struct.unpack(">II", head[16:24])


def figure(alt, src):
    target = link_target(src)
    w, h = png_size(SITE / target)
    return (f'<figure><img src="{html.escape(target)}" width="{w // 2}" height="{h // 2}" loading="lazy" '
            f'alt="{html.escape(alt)}"></figure>')


def table(rows):
    cells = [[c.strip() for c in r.strip().strip("|").split("|")] for r in rows]
    head, body = cells[0], cells[2:]
    out = ["<table>", "<tr>" + "".join(f"<th>{inline(c)}</th>" for c in head) + "</tr>"]
    out += ["<tr>" + "".join(f"<td>{inline(c)}</td>" for c in r) + "</tr>" for r in body]
    return "\n".join(out + ["</table>"])


def markdown(md):
    """Returns (title, lead paragraph, table of contents, body HTML)."""
    lines = md.split("\n")
    title, lead, toc, out = "", "", [], []
    i = 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
        elif line.startswith("# "):
            title = line[2:].strip()
            i += 1
        elif line.startswith("## "):
            text = line[3:].strip()
            out.append(f'<h2 id="{slug(text)}">{inline(text)}</h2>')
            i += 1
        elif line.startswith("```"):
            j = i + 1
            while not lines[j].startswith("```"):
                j += 1
            out.append("<pre><code>" + html.escape("\n".join(lines[i + 1:j])) + "</code></pre>")
            i = j + 1
        elif line.startswith("|"):
            j = i
            while j < len(lines) and lines[j].startswith("|"):
                j += 1
            out.append(table(lines[i:j]))
            i = j
        elif re.fullmatch(r"!\[[^\]]*\]\([^)]+\)", line.strip()):
            alt, src = re.fullmatch(r"!\[([^\]]*)\]\(([^)]+)\)", line.strip()).groups()
            out.append(figure(alt, src))
            i += 1
        elif re.match(r"(- |\d+\. )", line):
            ordered = not line.startswith("- ")
            start = int(line.split(".")[0]) if ordered else 1
            items = []
            while i < len(lines) and re.match(r"(- |\d+\. )", lines[i]):
                items.append(re.sub(r"^(- |\d+\. )", "", lines[i]))
                i += 1
                while i < len(lines) and lines[i].startswith("   ") and lines[i].strip():
                    items[-1] += " " + lines[i].strip()
                    i += 1
            if out and out[-1] == "<p><strong>Contents</strong></p>":   # the manual's own table of contents
                out.pop()
                toc = items
                continue
            tag = "ol" if ordered else "ul"
            attr = f' start="{start}"' if ordered and start != 1 else ""
            out.append(f"<{tag}{attr}>\n" + "\n".join(f"<li>{inline(t)}</li>" for t in items) + f"\n</{tag}>")
        else:
            j = i
            while j < len(lines) and lines[j].strip() and not re.match(r"(#|```|\||- |\d+\. |!\[)", lines[j]):
                j += 1
            text = " ".join(l.strip() for l in lines[i:j])
            if not lead and not out:
                lead = inline(text)
            else:
                out.append(f"<p>{inline(text)}</p>")
            i = j
    return title, lead, toc, "\n".join(out)


def manual_page():
    title, lead, toc, body = markdown(MANUAL_MD.read_text())
    toc_html = "\n".join(f"      <li>{inline(t)}</li>" for t in toc)
    plain = re.sub(r"<[^>]+>", "", lead)
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Manual: run multiple Claude Desktop accounts on one Mac | claude-multi-desktop</title>
<meta name="description" content="Step by step: install Claude Multi Desktop Bar, add a second Claude Desktop account, log in with your email, switch accounts, read usage, hand work between Claude Code sessions, set usage limits and update Claude.">
<link rel="canonical" href="{BASE}manual.html">
<link rel="stylesheet" href="style.css">
<meta property="og:type" content="article">
<meta property="og:title" content="{html.escape(title)}">
<meta property="og:description" content="{html.escape(plain)}">
<meta property="og:url" content="{BASE}manual.html">
<meta property="og:image" content="{BASE}assets/social.png">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="icons/favicon.ico" sizes="16x16 32x32 48x48">
<link rel="icon" href="icons/icon.svg" type="image/svg+xml">
<link rel="apple-touch-icon" href="icons/apple-touch-icon.png">
<link rel="manifest" href="manifest.webmanifest">
<script>if("serviceWorker"in navigator)addEventListener("load",function(){{navigator.serviceWorker.register("sw.js",{{updateViaCache:"none"}}).catch(function(){{}})}})</script>
</head>
<body>
{header("", "manual.html")}
<div class="doc">
  <aside class="toc" aria-label="On this page">
    <p>On this page</p>
    <ol>
{toc_html}
    </ol>
  </aside>
  <main class="article">
<h1>{inline(title)}</h1>
<p class="lead">{lead}</p>
<details class="toc-inline">
  <summary>Contents</summary>
  <ol>
{toc_html}
  </ol>
</details>
<!-- Made from docs/manual.md by docs/build_site.py; edit that file, not this one. -->
{body}
  </main>
</div>
{footer("")}
</body>
</html>
"""


def with_blocks(text, prefix, current):
    for name, block in (("site-header", header(prefix, current)), ("site-footer", footer(prefix))):
        pat = re.compile(rf"<!-- {name} -->.*?<!-- /{name} -->", re.S)
        if not pat.search(text):
            raise SystemExit(f"no <!-- {name} --> block")
        text = pat.sub(lambda m: block, text)
    return text


def main():
    check = "--check" in sys.argv[1:]
    pages = {MANUAL_HTML: manual_page()}
    for page in [SITE / "index.html", *sorted((SITE / "guides").glob("*.html"))]:
        prefix = "../" if page.parent.name == "guides" else ""
        current = "" if page.name == "index.html" else page.relative_to(SITE).as_posix()
        pages[page] = with_blocks(page.read_text(), prefix, current)
    stale = [p for p, text in pages.items() if not p.exists() or p.read_text() != text]
    for p in stale:
        if check:
            print(f"out of date: {p.relative_to(ROOT)} (run python3 docs/build_site.py)")
        else:
            p.write_text(pages[p])
            print(f"wrote {p.relative_to(ROOT)}")
    if check and stale:
        sys.exit(1)


if __name__ == "__main__":
    main()
