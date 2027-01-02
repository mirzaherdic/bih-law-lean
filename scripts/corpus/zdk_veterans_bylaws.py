#!/usr/bin/env python3
"""Ingests the Zenica-Doboj bylaws on veterans' supplementary rights, maternity pay, health insurance of uninsured persons and
funeral costs of civilian war victims (MH-3285).

  python3 scripts/corpus/zdk_veterans_bylaws.py [--offline] [--only SLUG] [--dump] [--joins]

Source: the Bosnian edition of the whole issues of Službene novine ZDK on zdk.ba, checked by SHA-256. An act is read from the PDF
pages it stands on (ACTS "pages"), from its first bold line after the title to its number ('Broj:'). The issues set a gap between
paragraphs and items: a line after a gap, or at the top of a column with a label or after a full stop, opens a block; a block
is an item if it has an item's label, else a paragraph. Other lines continue the block. Every letter kept is compared with the
letters of the pages, in order. Hyphens at a line end stay but for the words in DIVIDED (--joins lists them all).
The forms of the maternity instruction are transcribed (ACTS "forms") and checked letter by letter against the pages, out of order.
Acts, settings and notes: zdk_veterans_bylaws_acts.py. --offline uses the issues in raw/; --dump prints and writes nothing.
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

import pdf_text  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from pypdf import PdfReader, PdfWriter  # noqa: E402
from zdk_veterans_bylaws_acts import ACTS, CHECK, DIVIDED, ISSUES  # noqa: E402

JURISDICTION = "canton-zenicko-dobojski"
GAZETTE = "Službene novine Zeničko-dobojskog kantona"
LISTING = "https://zdk.ba/preuzimanja/sluzbene-novine"
URL = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId={}"
LEFT = (51, 298)   # the text columns' left edges, the same in all the issues read
RUNNING = re.compile(r"SLUŽBENE NOVINE ZENIČKO")
ARTICLE = re.compile(r"^Član (\d+[a-z]?)\.$")
LABEL = re.compile(r"^(?:[a-z]\)|\d{1,2}[.)]|-)$")
ITEM = re.compile(r"^(?:[a-z]\)|\d{1,2}[.)]|-) (?!godin)")
PARAGRAPH = re.compile(r"^\(\d{1,2}\) ")
PARTS = (re.compile(r"^DIO "), re.compile(r"^POGLAVLJE "), re.compile(r"^Odjeljak "))


class Row:
    def __init__(self, page: int, column: int, line):
        self.page, self.column, self.x, self.y = page, column, line.x0 - LEFT[column], line.y
        self.bold = "Bold" in line.font_start
        self.text = " ".join(line.text.split())


def fetch(issue: str, slug: str, offline: bool) -> bytes:
    """The issue, kept in the raw/ folder of the first act read from it."""
    spec = ISSUES[issue]
    first = next(s for s, a in ACTS.items() if a["issue"] == issue)
    path = ROOT / "corpus" / JURISDICTION / first / "raw" / f"{spec['name']}.pdf"
    if not path.exists():
        if offline:
            raise SystemExit(f"{path}: not there")
        path.parent.mkdir(parents=True, exist_ok=True)
        request = urllib.request.Request(URL.format(spec["id"]), headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(request, timeout=200) as answer:
            path.write_bytes(answer.read())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != spec["sha256"]:
        raise SystemExit(f"{path}: not the file read")
    return raw


def page_lines(raw: bytes, first: int, last: int) -> list:
    reader, writer = PdfReader(io.BytesIO(raw)), PdfWriter()
    for page in reader.pages[first - 1:last]:
        writer.add_page(page)
    out = io.BytesIO()
    writer.write(out)
    return [lines for _, _, lines in pdf_text.page_lines(out.getvalue())]


def rows(act: dict, pages: list) -> list[Row]:
    """The act's lines in reading order, a label drawn apart put back before the line on its baseline."""
    out: list[Row] = []
    for number, lines in enumerate(pages):
        found = [Row(number, int(line.x0 > LEFT[1] - 6), line) for line in lines if not RUNNING.search(line.text)]
        labels = [r for r in found if LABEL.match(r.text)]
        for label in labels:
            beside = [r for r in found if r.column == label.column and abs(r.y - label.y) < 1.5 and r.x > label.x]
            if len(beside) == 1:
                beside[0].text, beside[0].x = f"{label.text} {beside[0].text}", label.x
                found.remove(label)
        out += sorted(found, key=lambda r: (r.column, -r.y, r.x))
    start = next(i for i, r in enumerate(out) if r.text == act["item"])
    start = next(i for i in range(start, len(out)) if out[i].bold and (PARTS[0].match(out[i].text) or ARTICLE.match(out[i].text)))
    end = next(i for i in range(start, len(out)) if out[i].text.startswith("Broj: "))
    return out[start:end]


def join(a: str, b: str, joins: list[str]) -> str:
    if a.endswith("-") and not a.endswith(" -"):
        word = a.rsplit(" ", 1)[-1] + b.split(" ", 1)[0]
        joins.append(word)
        return a[:-1] + b if word.strip(",.;:()„“\"") in DIVIDED else a + b
    return a + b if re.search(r"\w/$", a) else f"{a} {b}"


def split(act: dict, found: list[Row]) -> tuple[list[dict], list[str], list[str]]:
    articles: list[dict] = []
    joins: list[str] = []
    seen: list[str] = []
    part = ["", "", ""]
    title = previous = None
    for r in found:
        text = r.text
        above = previous and previous.page == r.page and previous.column == r.column
        gap = previous.y - r.y if above else None
        level = next((i for i, p in enumerate(PARTS) if p.match(text)), None) if r.bold else None
        if r.bold and (m := ARTICLE.match(text)):
            articles.append({"article": f"čl. {m[1]}", "part": " / ".join(filter(None, part)), "heading": "", "paragraphs": []})
            title = None
        elif level is not None:
            part[level:] = [text] + [""] * (2 - level)
            title = level
        elif r.bold and title is not None:
            part[title] = join(part[title], text, joins)
        elif not articles[-1]["paragraphs"] and (r.bold or articles[-1]["heading"][-1:] not in ("", ")") or
                                                 not articles[-1]["heading"] and text.startswith("(") and not PARAGRAPH.match(text)):
            articles[-1]["heading"] = join(articles[-1]["heading"], text, joins).strip()
        elif r.bold:
            raise SystemExit(f"bold line inside {articles[-1]['article']}: {text}")
        else:
            paragraphs = articles[-1]["paragraphs"]
            labelled = PARAGRAPH.match(text) or ITEM.match(text)
            where = f"{articles[-1]['article']} {text[:60]!r}"
            opens = not paragraphs or (gap > 13 if above else bool(labelled) or previous.text.endswith((".", ";", ":")) and r.x > 12)
            if labelled and not opens:
                seen.append(f"label inside a block: {where}")
            if where in act.get("continues", ()):
                opens = False
            if where in act.get("opens", ()):
                opens = True
            if not opens:
                paragraphs[-1] = join(paragraphs[-1], text, joins)
            elif ITEM.match(text) and paragraphs:
                paragraphs[-1] += "\n" + text
            else:
                if paragraphs and not PARAGRAPH.match(text):
                    seen.append(f"unnumbered paragraph: {where} after {previous.text[-30:]!r}")
                paragraphs.append(text)
            if not above and not labelled and paragraphs:
                seen.append(f"top of a column, {'opens' if opens else 'continues'}: {where} after {previous.text[-30:]!r}")
        previous = r
    for a in articles:
        for key in ("part", "heading"):
            if not a[key]:
                del a[key]
    return articles, joins, seen


def letters(text: str) -> str:
    return re.sub(r"[\s|\u00ad-]", "", text)


def check(act: dict, found: list[Row], articles: list[dict]) -> None:
    kept, parts = "", ["", "", ""]
    for a in articles:
        now = a.get("part", "").split(" / ")
        kept += "".join(title for title in now if title not in parts)
        parts = now
        kept += a["article"].replace("čl.", "Član") + "." + a.get("heading", "") + "".join(a["paragraphs"])
    ours, page = letters(kept), letters("".join(r.text for r in found))
    if ours != page:
        k = next((i for i, (x, y) in enumerate(zip(ours, page)) if x != y), min(len(ours), len(page)))
        raise SystemExit(f"{act['title']}: the letters differ at …{ours[max(0, k - 30):k + 30]} / {page[max(0, k - 30):k + 30]}")
    printed = [a["article"] for a in articles]
    if printed != [f"čl. {n}" for n in act["numbers"]]:
        raise SystemExit(f"{act['title']}: articles {printed}")
    for a in articles:
        numbers = [int(m[1]) for p in a["paragraphs"] if (m := re.match(r"^\((\d+)\) ", p))]
        if numbers != list(range(1, len(numbers) + 1)):
            raise SystemExit(f"{act['title']}: {a['article']}: paragraphs {numbers}")
        for p in a["paragraphs"]:
            items = "".join(re.findall(r"^([a-z])\) ", p, re.M))
            if items not in ("abcdefghijklmnopqrstuvwxyz"[:len(items)], "abcdefghijklmnoprstuvz"[:len(items)], act.get("labels", {}).get(a["article"])):
                raise SystemExit(f"{act['title']}: {a['article']}: items {items}")


def check_forms(act: dict, raw: bytes) -> None:
    """A form's transcription holds the letters of its pages, whatever the order of the cells."""
    for form in act.get("forms", ()):
        first, last = form["pages"]
        page = Counter(re.sub(r"[\W_\uf000-\uf8ff]+", "", "".join(
            line.text for lines in page_lines(raw, first, last) for line in lines if not RUNNING.search(line.text))))
        ours = Counter(re.sub(r"[\W_]+", "", form["article"] + form["heading"] + "".join(form["paragraphs"])))
        if page != ours:
            raise SystemExit(f"{act['title']}: {form['article']}: on the page only {page - ours}, in the transcription only {ours - page}")


def build(slug: str, args) -> None:
    act = ACTS[slug]
    raw = fetch(act["issue"], slug, args.offline)
    found = rows(act, page_lines(raw, *act["pages"]))
    articles, joins, seen = split(act, found)
    if args.joins:
        print(*sorted({f"{w}{'   DIVIDED' if w.strip(',.;:()') in DIVIDED else ''}" for w in joins}), sep="\n")
        return
    if args.dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('heading', '')}", *("¶ " + p for p in a["paragraphs"]), sep="\n")
        print("SEEN", *seen, sep="\n  ")
    check(act, found, articles)
    check_forms(act, raw)
    if args.dump:
        return
    articles += [{k: form[k] for k in ("article", "heading", "paragraphs")} for form in act.get("forms", ())]
    issue = ISSUES[act["issue"]]
    kept = sorted({w.strip(",.;:()„“\"") for w in joins} - set(DIVIDED))
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{GAZETTE} {act['issue']}",
        "published": {"issue": act["issue"], "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_urls": [URL.format(issue["id"]), LISTING],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": [
            f"{GAZETTE} {act['issue']} ({issue['date']}), item {act['item'].rstrip('.')}, p. {act['printed']}. {act['adopted']}",
            *act["notes"], CHECK,
            f"Source: the whole issue, Bosnian edition, on zdk.ba (SHA-256 {issue['sha256']}). Text layer as extracted, every letter compared "
            "with the pages; the enacting clause, the title and the signature are left out. Compounds broken at a line end after their own "
            f"hyphen, which stays: {', '.join(kept) or 'none'}. Recipe: scripts/corpus/zdk_veterans_bylaws.py."],
    }
    folder = ROOT / "corpus" / JURISDICTION / slug
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{JURISDICTION}/{slug}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true", help="print the articles, write nothing")
    parser.add_argument("--joins", action="store_true", help="list the words broken at a line end")
    args = parser.parse_args()
    for slug in [args.only] if args.only else ACTS:
        build(slug, args)
    return 0


if __name__ == "__main__":
    sys.exit(main())
