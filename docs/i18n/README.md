# Translations

The README and the website's home page exist in English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch and Português. English is written by hand. The other languages are built from it by `docs/i18n.py`.

The translations were made by machine and checked by a second model. Only 简体中文 was read through by a person. If a sentence reads wrong in your language, a correction is welcome: this page says how.

## How it works

`docs/i18n.py` cuts `README.md` and `site/index.html` into pieces: a paragraph, a heading, a list, a table, a label. Each file here, such as `zh-CN.json`, maps an English piece to its translation. The script puts the translations back in place and writes `docs/readme/README.LANG.md`, `site/LANG/index.html` and the Download buttons in `site/assets/`. A piece without a translation stays in English, so a page is never broken, only partly English.

`terms.json` holds each language's word for the tool's main terms (account, session, launcher and so on), so that one thing has one name on every page.

## Fix a translation

Edit the translation in `docs/i18n/LANG.json`, then run:

```bash
python3 docs/i18n.py
```

Commit the JSON file and the files the script rewrote. Do not edit `docs/readme/` or `site/LANG/` by hand: the next run would overwrite the change, and CI fails when they differ from what the script writes (`python3 docs/i18n.py --check`).

The script refuses a translation that lost a link, a piece of code, a tag, a number or a line. That keeps every command and link the same in all languages.

## After the English text changes

A changed English piece has no translation yet and shows in English. List what is missing:

```bash
python3 docs/i18n.py todo zh-CN
```

Translate the pieces it prints, put them in a JSON file as `{"english": "translation"}` and merge them:

```bash
python3 docs/i18n.py add zh-CN translated.json
```

`python3 docs/i18n.py prune` drops translations of pieces that no longer exist.

## Add a language

Add its code and name to `LANGS` in `docs/i18n.py`, create `docs/i18n/CODE.json` as above and run the script. The website offers the new language in its language row and sends visitors whose browser asks for it to that page.
