#!/usr/bin/env python3
"""The menu bar app's text in other languages.

The Swift files hold the English text inside L("…") (strings.swift explains). This script reads every L(…) out of
them, keeps the translations in packaging/menubar/i18n/LANG.json (English text → translation) and writes the tables
the app reads. A value the app puts into a text is {1}, {2}, … on both sides. Text without a translation stays English.
The two pages of the Mac installer (packaging/pkg) and the note in the disk image (packaging/dmg) are translated from
the same files, paragraph by paragraph. packaging/menubar/i18n/notes.json tells a translator what a short text is.

    python3 packaging/menubar/strings.py lproj DIR     # write DIR/LANG.lproj/Localizable.strings (build.sh does)
    python3 packaging/menubar/strings.py docs DIR      # write DIR/LANG.lproj/welcome.html and conclusion.html for the
                                                       # installer, and DIR/If macOS blocks the app.txt in every language
    python3 packaging/menubar/strings.py pseudo FILE   # a table that puts every text in [[ ]], for the tests
    python3 packaging/menubar/strings.py --check       # fail if a translation is unusable or belongs to no text
    python3 packaging/menubar/strings.py todo LANG     # the English texts without a translation, as a JSON list
    python3 packaging/menubar/strings.py add LANG FILE # merge {"english": "translation", ...}, checking each pair
    python3 packaging/menubar/strings.py prune         # drop translations of texts the app no longer has

Python 3.9 or later, nothing to install.
"""
import collections
import json
import pathlib
import plistlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
MEMORY = HERE / "i18n"
PKG = HERE.parent / "pkg"
NOTE = HERE.parent / "dmg" / "If macOS blocks the app.txt"
PAGES = ["welcome.html", "conclusion.html"]
BLOCK = re.compile(r"(<(h3|p|li)>)(.*?)(</\2>)", re.S)
SOURCES = ["main.swift", "live.swift", "settings.swift", "limits.swift", "updater.swift", "hotkey.swift", "signin.swift"]
LANGS = [  # (code, the language's own name, the folder macOS looks in)
    ("zh-CN", "简体中文", "zh-Hans"),
    ("zh-TW", "繁體中文", "zh-Hant"),
    ("ja", "日本語", "ja"),
    ("ko", "한국어", "ko"),
    ("es", "Español", "es"),
    ("fr", "Français", "fr"),
    ("de", "Deutsch", "de"),
    ("pt-BR", "Português", "pt-BR"),
]


def literal_end(src, i):
    """src[i] opens a "…" literal: the index after its closing quote. \\(…) may hold literals of its own."""
    j = i + 1
    while src[j] != '"':
        if src[j] == "\\" and src[j + 1] == "(":
            depth, j = 1, j + 2
            while depth:
                if src[j] == '"':
                    j = literal_end(src, j)
                    continue
                depth += (src[j] == "(") - (src[j] == ")")
                j += 1
            continue
        j += 2 if src[j] == "\\" else 1
    return j + 1


def literal_text(lit, count):
    """What L makes of one literal: its text with each \\(…) as {n}; count is the number of values so far."""
    out, j, body = "", 0, lit[1:-1]
    while j < len(body):
        c = body[j]
        if c != "\\":
            out += c
            j += 1
            continue
        n = body[j + 1]
        if n == "(":
            depth, k = 1, j + 2
            while depth:
                if body[k] == '"':
                    k = literal_end(body, k)
                    continue
                depth += (body[k] == "(") - (body[k] == ")")
                k += 1
            count += 1
            out += "{%d}" % count
            j = k
        elif n == "u":
            close = body.index("}", j)
            out += chr(int(body[j + 3:close], 16))
            j = close + 1
        else:
            out += {"n": "\n", "t": "\t", "r": "\r", "0": "\0"}.get(n, n)
            j += 2
    return out, count


CALL = re.compile(r"(?<![A-Za-z0-9_.])L\(")
SENSE = re.compile(r',\s*sense:\s*"([a-z ]+)"\s*\)')
SENSED = re.compile(r"^(.*\S) \(([a-z ]+)\)$")          # a text that is a word in one of its senses


def texts_of(src):
    """The text of every L(…) call in a Swift file, as the app looks it up."""
    found, i = [], 0
    while True:
        m = CALL.search(src, i)
        if not m:
            return found
        line_start = src.rfind("\n", 0, m.start()) + 1
        if "//" in src[line_start:m.start()]:               # a comment that mentions L("…")
            i = m.end()
            continue
        j, key, count = m.end(), "", 0
        while True:
            while src[j].isspace():
                j += 1
            if src[j] != '"':
                raise SystemExit(f"L( is followed by something that is no literal: {src[m.start():j + 20]!r}")
            end = literal_end(src, j)
            piece, count = literal_text(src[j:end], count)
            key += piece
            j = end
            while src[j].isspace():
                j += 1
            sense = SENSE.match(src, j)
            if sense:                                           # L("Open", sense: "state") is the text "Open (state)"
                key, j = f"{key} ({sense.group(1)})", sense.end() - 1
            elif src[j] == ",":
                j += 1
                continue
            if src[j] != ")":
                raise SystemExit(f"L(…) holds more than literals: {src[m.start():j + 20]!r}")
            break
        if key.strip():
            found.append(key.strip())
        i = j


def app_pieces():
    seen, out = set(), []
    for name in SOURCES:
        for text in texts_of((HERE / name).read_text(encoding="utf-8")):
            if text not in seen:
                seen.add(text)
                out.append(text)
    return out


def all_pieces():
    out = app_pieces()
    for page in PAGES:
        out += [m.group(3) for m in BLOCK.finditer((PKG / page).read_text(encoding="utf-8"))]
    out += [line for line in NOTE.read_text(encoding="utf-8").split("\n") if line.strip()]
    return list(dict.fromkeys(out))


def notes():
    path = MEMORY / "notes.json"
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def memory(code):
    path = MEMORY / f"{code}.json"
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def save_memory(code, pairs):
    MEMORY.mkdir(parents=True, exist_ok=True)
    text = json.dumps(dict(sorted(pairs.items())), ensure_ascii=False, indent=1) + "\n"
    (MEMORY / f"{code}.json").write_text(text, encoding="utf-8")


KEEP = re.compile(r"\{\d+\}|[⌘⌥⌃⇧→•·]|~/[A-Za-z0-9_./-]*[A-Za-z0-9_]|--[a-z][a-z-]+|CLAUDE\.md|claude\.ai|Claude\.app|"
                  r"claude-multi-desktop|\d+")


SPELLED = {"two": "2", "three": "3", "four": "4", "five": "5", "six": "6", "seven": "7", "eight": "8", "nine": "9", "ten": "10"}


def problems(src, dst):
    """Why dst cannot stand in for src; empty when it can."""
    found = []
    if not dst.strip() or dst != dst.strip():
        return ["empty, or spaces around it"]
    if SENSED.match(src) and "(" not in SENSED.match(src).group(1) and re.search(r"[(（]", dst):
        found.append("translate the word only, without the sense in parentheses")
    a, b = collections.Counter(KEEP.findall(src)), collections.Counter(KEEP.findall(dst))
    a.pop("1", None)                                # "its 1 session" may be said without the figure
    b.pop("1", None)
    for word, figure in SPELLED.items():            # "every five minutes" may be written with the figure
        if re.search(rf"\b{word}\b", src, flags=re.I) and b[figure] > a[figure]:
            b[figure] = a[figure]
    a, b = +a, +b
    if a != b:
        found.append(f"values, keys, paths or numbers differ: {sorted((a - b).elements())[:4]} missing, {sorted((b - a).elements())[:4]} new")
    if src.count("\n") != dst.count("\n"):
        found.append("another number of line breaks")
    if src.endswith("…") != dst.endswith("…"):
        found.append("the … at the end marks a menu item that asks first: keep it as the source has it")
    if src.startswith("•") != dst.startswith("•"):
        found.append("the • at the start")
    step = re.match(r"\d+\. ", src)
    if step and not dst.startswith(step.group(0)):
        found.append(f"it must start with {step.group(0)!r}")
    tags = re.compile(r"</?[a-zA-Z][^>]*>|<code>.*?</code>", re.S)
    if collections.Counter(tags.findall(src)) != collections.Counter(tags.findall(dst)):
        found.append("the tags or the code inside <code> differ")
    if "<" in src and not re.search(r"&(?!#?\w+;)", src) and re.search(r"&(?!#?\w+;)", dst):
        found.append("a bare &")
    return found


def table(code):
    pairs, wanted = memory(code), set(all_pieces())
    return {src: dst for src, dst in pairs.items() if src in wanted and dst != src and not problems(src, dst)}


def write_docs(out):
    note = NOTE.read_text(encoding="utf-8").rstrip("\n")
    parts = [note]
    for code, own, name in [("en", "English", "en")] + LANGS:
        pairs = {} if code == "en" else table(code)
        (out / f"{name}.lproj").mkdir(parents=True, exist_ok=True)
        for page in PAGES:
            text = (PKG / page).read_text(encoding="utf-8")
            text = BLOCK.sub(lambda m: m.group(1) + pairs.get(m.group(3), m.group(3)) + m.group(4), text)
            (out / f"{name}.lproj" / page).write_text(text, encoding="utf-8")
        lines = [pairs.get(line, line) for line in note.split("\n")]
        if lines != note.split("\n"):
            parts.append(f"{'―' * 30}\n{own}\n\n" + "\n".join(lines))
    (out / NOTE.name).write_text("\n\n\n".join(parts) + "\n", encoding="utf-8")


def main():
    args = sys.argv[1:]
    codes = [code for code, _, _ in LANGS]
    if args[:1] == ["lproj"] and len(args) == 2:
        out = pathlib.Path(args[1])
        for code, _, name in [("en", "English", "en")] + LANGS:
            (out / f"{name}.lproj").mkdir(parents=True, exist_ok=True)
            with open(out / f"{name}.lproj" / "Localizable.strings", "wb") as f:
                plistlib.dump({} if code == "en" else table(code), f, sort_keys=True)
        return
    if args[:1] == ["docs"] and len(args) == 2:
        write_docs(pathlib.Path(args[1]))
        return
    if args[:1] == ["pseudo"] and len(args) == 2:
        with open(args[1], "wb") as f:
            plistlib.dump({text: f"[[{text}]]" for text in app_pieces()}, f, sort_keys=True)
        return
    if args[:1] == ["todo"] and args[1:2] and args[1] in codes:
        pairs = memory(args[1])
        print(json.dumps([p for p in all_pieces() if p not in pairs or problems(p, pairs[p])], ensure_ascii=False, indent=1))
        return
    if args[:1] == ["add"] and len(args) == 3 and args[1] in codes:
        pairs, wanted, bad = memory(args[1]), set(all_pieces()), 0
        for src, dst in json.loads(pathlib.Path(args[2]).read_text(encoding="utf-8")).items():
            why = ["not a text of the app"] if src not in wanted else problems(src, dst)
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
            save_memory(code, {src: dst for src, dst in memory(code).items() if src in wanted})
        return
    if args == ["--check"]:
        wanted, bad = set(all_pieces()), 0
        for code in codes:
            for src, dst in memory(code).items():
                why = ["belongs to no text of the app (run strings.py prune)"] if src not in wanted else problems(src, dst)
                if why:
                    bad += 1
                    print(f"{code}: {src[:60]!r}: {'; '.join(why)}")
        print(f"{len(wanted)} texts, {len(codes)} languages, {bad} problems")
        sys.exit(1 if bad else 0)
    raise SystemExit(__doc__)


if __name__ == "__main__":
    main()
