#!/usr/bin/env python3
"""Ingests the laws on free legal aid of Kanton Sarajevo, Zeničko-dobojski and Tuzlanski kanton (MH-2886).

  python3 scripts/corpus/cantonal_legal_aid.py [--act ks|zdk|zdk-forms|zdk-days|tk] [--offline] [--dump]

  * ks:        Zakon o pružanju besplatne pravne pomoći 1/12 with 26/14, 40/17, 19/23 applied by amend.py;
  * zdk:       Zakon o pružanju besplatne pravne pomoći 1/14, as published;
  * zdk-forms: Pravilnik o obrascima, načinu vođenja i sadržaju evidencija … 2/14 (item 237), with its forms;
  * zdk-days:  Pravilnik o obavljanju uredovnih dana Kantonalnog zavoda za pravnu pomoć 2/14 (item 238);
  * tk:        Zakon o pružanju besplatne pravne pomoći 17/23, as published.

Sources, pages, fixes and notes: cantonal_legal_aid_notes.py; what was searched: corpus/sources/several--legal-aid.md.
Only the pages of the act are read (the TK issue has 361). Every line of those pages between the act's first and last
line must come out in the articles, spaces and hyphens aside. The words an edit inserts must stand in the amending
laws' text layer. The forms are transcribed (transcribed/…-obrasci-…) and compared word for word with the text layer.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
import urllib.request
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
from cantonal_legal_aid_notes import ACTS, FONT  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402
from yu_font import decode  # noqa: E402

PROTECT = re.compile(r"(?:Član|Članak|Ĉlan|\^lan) \d+\. ?$")
HEADING = re.compile(r"Član(?:ak)? (\d+)\.$")
RUNNING = re.compile(r"^S L U \S B E N E|Strana \d|strana \d|^SLU[ŽŢ@]BENE NOVINE\b|^(?:Petak|Ponedjeljak), .* god\.$|^TUZLANSKOG KANTONA .* god\.$")
PART = re.compile(r"(DIO|POGLAVLJE|ODJELJAK|[IVX]+\.) ?[^a-zčćđšž]*$")
LEVEL = {"DIO": 0, "POGLAVLJE": 1, "ODJELJAK": 2}


def fetch(act: dict, folder: Path, offline: bool) -> bytes:
    path = folder / "raw" / act["file"]
    if not (offline and path.exists()):
        req = urllib.request.Request(act["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    if (digest := hashlib.sha256(data).hexdigest()) != act["sha256"]:
        raise SystemExit(f"{act['file']}: SHA-256 {digest}, not {act['sha256']}: the file changed")
    return data


def cut(raw: bytes, first: int, last: int) -> bytes:
    """The PDF's pages first to last, counted from 1, as a PDF."""
    reader, writer = pdf_text.pypdf.PdfReader(io.BytesIO(raw)), pdf_text.pypdf.PdfWriter()
    for page in reader.pages[first - 1:last]:
        writer.add_page(page)
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


def letters(text: str, yu: bool) -> str:
    text = decode(text) if yu else text.translate(FONT)
    return " ".join(text.split())


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-\u00ad]", "", text)


def between(lines: list[str], act: dict) -> list[str]:
    title = next(i for i, t in enumerate(lines) if act["title_line"] in t)
    start = next(i for i in range(title, len(lines)) if lines[i].startswith(act["first_line"]))
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(act["end"]))
    return lines[start:end]


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    parts: list[str] = []
    title = False           # the line before was a division title, which may go on
    for t in lines:
        if m := HEADING.match(t):
            articles.append({"article": f"čl. {m.group(1)}", "part": " / ".join(parts), "paragraphs": []})
            title = False
            continue
        if m := PART.match(t):
            level = LEVEL.get(m.group(1), 0)
            parts = [p for p in parts if LEVEL.get(p.split()[0], 0) < level] + [t]
            title = True
            continue
        if title:
            parts[-1] += " " + t
            continue
        a = articles[-1]
        if not a["paragraphs"] and "heading" not in a and (m := re.match(r"(\([^)\d][^)]*\)) ?", t)):
            a["heading"], t = m.group(1), t[m.end():]
            if not t:
                continue
        paragraphs = a["paragraphs"]
        if not paragraphs or re.match(r"\(\d+\) ", t):
            paragraphs.append(t)
        elif re.match(r"[a-z]\) ", t):
            paragraphs[-1] += "\n" + t
        elif t[0].islower() or t[0].isdigit() or not re.search(r"(?<!tekstu)[.:;]$", paragraphs[-1]):
            paragraphs[-1] += " " + t       # a paragraph cut by the end of a column or page
        else:
            raise SystemExit(f"{a['article']}: neither a paragraph, an item nor a continuation: {t!r}")
    return articles


def printed(articles: list[dict]) -> str:
    out, before = "", []
    for a in articles:
        now = a["part"].split(" / ") if a["part"] else []
        shared = 0
        while shared < min(len(now), len(before)) and now[shared] == before[shared]:
            shared += 1
        out += "".join(now[shared:]) + "Član" + a["article"][4:] + "." + a.get("heading", "") + "".join(a["paragraphs"])
        before = now
    return squeeze(out)


def base_articles(act: dict, raw: bytes) -> list[dict]:
    pages = cut(raw, *act["pages"])
    yu = act.get("yu", False)
    lines = [letters(t, yu) for t in pdf_text.pdf_lines(pages, PROTECT)]
    text = "\n".join(t for t in lines if not RUNNING.search(t))
    text = re.sub(r"(?<=\S) (Član \d+\.)(?=\n)", r"\n\1", text)     # a heading joined to the paragraph above it
    for old, new in act["layout"]:      # line breaks only: the words stay the same
        if text.count(old) != 1 or squeeze(old) != squeeze(new):
            raise SystemExit(f"layout fix met {text.count(old)} times, or changes words: {old!r}")
        text = text.replace(old, new)
    articles = split(between(text.split("\n"), act))
    laid_out = [letters(line.text, yu) for _, _, page in pdf_text.page_lines(pages) for line in page]
    source = squeeze("".join(between([t for t in laid_out if not RUNNING.search(t)], act))).replace("Članak", "Član")
    if (result := printed(articles)) != source:
        at = next((i for i, (a, b) in enumerate(zip(result, source)) if a != b), min(len(result), len(source)))
        raise SystemExit(f"differs from the pages: …{result[at - 40:at + 60]!r}\n not {source[at - 40:at + 60]!r}")
    for old, new, count in act["fixes"]:
        met = 0
        for a in articles:
            for key in ("part", "heading"):
                if key in a:
                    met += a[key].count(old)
                    a[key] = a[key].replace(old, new)
            met += sum(p.count(old) for p in a["paragraphs"])
            a["paragraphs"] = [p.replace(old, new) for p in a["paragraphs"]]
        if met != count:
            raise SystemExit(f"fix met {met} times, not {count}: {old!r}")
    return articles


def apply_amendments(act: dict, articles: list[dict], raw: bytes) -> None:
    edits = json.loads((HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
    law = ""
    for page, yu in act["amending_pages"]:
        law += "".join(letters(line.text, yu) for _, _, ls in pdf_text.page_lines(cut(raw, page, page)) for line in ls)
    law = squeeze(law)
    for e in edits:
        new = e.get("new", e.get("text", ""))
        inserted = new.split("\n")[-1] if "\n" in new else new
        if squeeze(inserted).rstrip(".") not in law:      # the stop can stand after the quotation mark
            raise SystemExit(f"{e['by']}: not in the amending law: {inserted!r}")
    amend.apply(articles, edits)


def forms(act: dict, raw: bytes) -> list[dict]:
    out: list[dict] = []
    for t in (HERE / "transcribed" / act["forms"]).read_text(encoding="utf8").splitlines():
        if t.startswith("=== "):
            name, _, heading = t[4:].partition(" |")
            out.append({"article": name} | ({"heading": heading.strip()} if heading.strip() else {}) | {"paragraphs": []})
        else:
            out[-1]["paragraphs"].append(t)

    def bag(text: str) -> Counter:
        return Counter(re.findall(r"[^\W_]", text))
    pages = pdf_text.page_lines(cut(raw, *act["form_pages"]))
    layer = "\n".join(letters(line.text, False) for _, _, ls in pages for line in ls if not RUNNING.search(line.text))
    if diff := (bag("".join("".join(f["paragraphs"]) for f in out)), bag(layer)):
        if diff[0] != diff[1]:
            raise SystemExit(f"forms: letters too many {diff[0] - diff[1]}, missing {diff[1] - diff[0]}")
    known = squeeze(layer)
    for f in out:
        for word in re.findall(r"[^\W\d_]{3,}", " ".join(f["paragraphs"])):
            if word not in known:
                print(f"{f['article']}: {word!r} is divided on the page")
    return out


def build(act: dict, offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    raw = fetch(act, folder, offline)
    articles = base_articles(act, raw)
    if "amending_pages" in act:
        apply_amendments(act, articles, raw)
    if problems := check_sequence(articles):
        raise SystemExit(f"{problems}")
    if len(articles) != act["articles"]:
        raise SystemExit(f"{len(articles)} articles, not {act['articles']}")
    if "forms" in act:
        articles += forms(act, raw)
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a.get('part')}] {a.get('heading')}"] + [f"¶ {p}" for p in a["paragraphs"]]))
        return
    meta = {"title": act["title"], "jurisdiction": act["jurisdiction"], "rank": act["rank"], "gazette": act["gazette"],
            "source_urls": [act["url"]], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "published": act["published"], "consolidated": False, "articles": count_articles(articles), "notes": act["notes"]}
    order = ("article", "part", "section", "heading", "paragraphs")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if a.get(k)}, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['jurisdiction']}/{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--act", choices=sorted(ACTS), help="one act only")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles, write nothing")
    args = parser.parse_args()
    for key in [args.act] if args.act else ACTS:
        build(ACTS[key], args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
