#!/usr/bin/env python3
"""Ingests the pedagogical standards of schools of Zeničko-dobojski kanton and its bylaws on school staff (MH-3204).

  zdk_school_standards.py [ACT …] [--offline] [--dump]

Eleven acts from the canton's own gazette files on zdk.ba (one PDF per issue, Bosnian edition, with a text layer); which
pages, and the notes, are in zdk_school_standards_acts.py. Ruled tables are read by their lines (bpk_standards.Table), a
row a line, its cells parted by ' | '; the rest is read column by column. The run stops unless the letters of the articles
are, in order, the letters of the pages, paragraph numbers run from (1), and list letters run from a) except where the act
lists the oddity. Acts later amended are then changed by scripts/corpus/amendments/canton-zenicko-dobojski-<slug>.json
(amend.py), and every inserted text must stand in the amending act. --dump prints the articles and writes nothing.
"""
import argparse
import dataclasses
import datetime as dt
import hashlib
import io
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import bpk_standards as bpk  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from zdk_school_standards_acts import ACTS, GAZETTE, ISSUES, JURISDICTION, LISTING, URL  # noqa: E402

CODE_POINTS = str.maketrans("ĉĈţŢĎĊ", "čČžŽđđ")
RUNNING = re.compile(r"^(?=.*– ?strana \d).*SLUŽBENE NOVINE ZENIČKO")


@dataclasses.dataclass
class Row:
    page: int
    column: int
    x: float
    x1: float
    y: float
    bold: bool
    text: str
    table: object = None


def read(raw: bytes, first: int, last: int) -> list[Row]:
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, True)
    out: list[Row] = []
    for number in range(first, last + 1):
        page = reader.pages[number]
        tables = [bpk.Table(*c) for c in bpk.clusters(*bpk.ruled_segments(reader, page))]
        tables = [t for t in tables if len(t.xs) > 1 and len(t.ys) > 1 and t.box[1] < 695]
        free = []
        for piece in interpreter.page(page):
            table = next((t for t in tables if t.holds(piece)), None)
            (table.add(piece) if table else free.append(piece))
        rows = []
        for line in pdf_text.to_lines(free):
            text = " ".join(pdf_text.unmark(line.text).translate(CODE_POINTS).split())
            if text and not RUNNING.search(text):
                rows.append(Row(number, 0, line.x0, line.x1, line.y, "Bold" in line.font_start, text))
        for t in tables:
            if t.pieces and any(p.text.strip() for ps in t.pieces.values() for p in ps):
                rows.append(Row(number, 0, t.box[0], t.box[2], t.box[3], False, "⟦table⟧", t))
        wide = sum(r.x < 280 and r.x1 > 310 for r in rows)
        if wide < 4:
            for r in rows:
                r.column = int(r.x > 283)
        out += sorted(rows, key=lambda r: (r.column, -round(r.y), r.x))
    return out


def table_lines(t) -> list[str]:
    out = []
    for row in t.rows([]):
        cells = [[" ".join(x.translate(CODE_POINTS).split()) for x in cell] for cell in row]
        if len(t.xs) == 2:
            out += [x for cell in cells for x in cell]
            continue
        line = " | ".join(" ".join(c) for c in cells)
        out.append(re.sub(r"( \|)+ *$", "", line))
    return out


ARTICLE = re.compile(r"^Član (\d+[a-z]?)\.?$")
PARAGRAPH = re.compile(r"^\((\d+)\)[.,]? ?")
ITEM = re.compile(r"^(?:9\. lj\)|[a-zčćđšž]{1,2}\)|\d{1,2}\)|\d{1,2}\. (?=[A-ZČĆĐŠŽ])|[-–•] )")
CITED = re.compile(r"^[a-zčćđšž\d]{1,2}\) ?(?:,|i [a-z\d]{1,2}\)|ovog |ovoga |stava )")
CITING = re.compile(r"\b(?:alinej\w*|tačk\w*|tač\.|stav\w*|član\w*)$")
LEVELS = (re.compile(r"^(DIO [A-ZČĆĐŠŽ]+|[IVX]+\.(?: |$))"), re.compile(r"^POGLAVLJE "), re.compile(r"^(ODJELJAK|Odjeljak) "))
LEADER = re.compile(r"\s*(?:\.{4,}|…[….]+)\s*")


def split(act: dict, rows: list[Row]) -> tuple[list[dict], dict]:
    articles: list[dict] = []
    log: dict = {"joins": [], "breaks": [], "cited": []}
    division = ["", "", ""]
    state, level, previous = "", 0, None
    edges = act["edges"]

    def join(a: str, b: str) -> str:
        if re.search(r"\w[-–]$", a):
            word = a.rsplit(" ", 1)[-1] + b.split(" ", 1)[0]
            log["joins"].append(word)
            return (a[:-1] if word in act.get("divided", ()) else a) + b
        return a + ("" if re.search(r"\w/$", a) else " ") + b

    for r in rows:
        text = r.text
        left = edges[r.column]
        m = ARTICLE.match(text)
        if m and (r.bold or r.x > left + 60 and m[1] == str(len(articles) + 1)):   # čl. 4 of the secondary supervision rulebook is set in plain type
            articles.append({"article": f"čl. {m[1]}", "part": " / ".join(filter(None, division)), "heading": "", "paragraphs": []})
            state, previous, number = "heading", None, 0
            continue
        found = next((i for i, p in enumerate(LEVELS) if p.match(text)), None) if r.bold else None
        if found is not None:
            division[found:] = [text] + [""] * (2 - found)
            state, level = "division", found
            continue
        if state == "division":
            if not r.bold:
                raise SystemExit(f"text under a division: {text}")
            division[level] = join(division[level], text)
            continue
        a = articles[-1]
        paragraphs = a["paragraphs"]
        opened = a["heading"].count("(") - a["heading"].count(")")
        if state == "heading" and not paragraphs and (opened > 0 or re.match(r"^\(\D", text) and not a["heading"]
                or r.bold and not a["heading"].startswith("(") and not PARAGRAPH.match(text)):
            a["heading"] = join(a["heading"], text).strip()
            continue
        if r.table:
            lines = table_lines(r.table)
            if paragraphs:
                paragraphs[-1] += "\n" + "\n".join(lines)
            else:
                paragraphs.append("\n".join(lines))
            state, previous = "body", r
            continue
        m = PARAGRAPH.match(text)
        gap = previous is not None and (previous.page, previous.column) == (r.page, r.column) and previous.y - r.y > 14
        if m and int(m[1]) == number + 1 and (r.x < left + 12 or not number or gap or previous.table):
            number += 1
            paragraphs.append(text)
        elif not paragraphs:
            paragraphs.append(text)
        elif ITEM.match(text) and not CITED.match(text) and not CITING.search(previous.text) and not (text.startswith("- ") and previous.text.endswith(" zvanje")):
            paragraphs[-1] += "\n" + text
        elif previous.table or gap or (previous.bold and not r.bold and re.search(r"^[^a-z]+$", previous.text)) or not number and r.x > left + 10 and previous.x < left + 4 and re.search(r"[.:;]$", previous.text):
            log["breaks"].append(f"{a['article']} {previous.text[-30:]} ‖ {text[:50]}")
            if number or ITEM.match(paragraphs[-1].rsplit("\n", 1)[-1]) and not gap:
                paragraphs[-1] += "\n" + text
            else:
                paragraphs.append(text)
        else:
            if m:
                log["cited"].append(f"{a['article']} {previous.text[-25:]} {text[:30]}")
            paragraphs[-1] = join(paragraphs[-1], text)
        state, previous = "body", r
    for a in articles:
        a["paragraphs"] = [LEADER.sub(" | ", p) for p in a["paragraphs"]]
        for k in ("part", "heading"):
            if not a[k]:
                del a[k]
    return articles, log


def letters(text: str) -> str:
    return re.sub(r"[\s|.…\xad-]", "", text)


def fetch(issue: str, slug: str, offline: bool) -> bytes:
    ident, date, sha, _ = ISSUES[issue]
    number, year = issue.split("/")
    path = ROOT / "corpus" / JURISDICTION / slug / "raw" / f"slzdk-{int(number):02d}-20{year}-bs.pdf"
    if not path.exists():
        if offline:
            raise SystemExit(f"{path}: not there")
        path.parent.mkdir(parents=True, exist_ok=True)
        request = urllib.request.Request(URL.format(ident), headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(request, timeout=300) as answer:
            path.write_bytes(answer.read())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{path}: not the file read")
    return raw


def span(rows: list[Row], start: str, end: str) -> list[Row]:
    first = next(i for i, r in enumerate(rows) if r.bold and r.text.startswith(start))
    last = next(i for i in range(first, len(rows)) if rows[i].text.startswith((end, "M I N I S T A R")))
    if not any(r.text.startswith(end) for r in rows[last:last + 3]):
        raise SystemExit(f"{end}: not the signature after the last article")
    return rows[first:last]


def page_letters(rows: list[Row]) -> str:
    out = []
    for r in rows:
        if r.table:
            lines = "".join(table_lines(r.table))
            inside = "".join(p.text for ps in r.table.pieces.values() for p in ps).translate(CODE_POINTS)
            if sorted(letters(lines)) != sorted(letters(pdf_text.unmark(inside))):
                raise SystemExit(f"page {r.page}: a table loses letters")
            out.append(lines)
        else:
            out.append(r.text)
    return letters("".join(out))


def check(act: dict, rows: list[Row], articles: list[dict]) -> None:
    kept, parts = "", ["", "", ""]
    for a in articles:
        now = a.get("part", "").split(" / ")
        kept += "".join(t for i, t in enumerate(now) if now[:i + 1] != parts[:i + 1])
        parts = now
        plain = a["article"].replace("čl.", "Član") + a.get("heading", "") + "".join(a["paragraphs"])
        kept += plain
    ours, page = letters(kept), page_letters(rows)
    if ours != page:
        k = next((i for i, (x, y) in enumerate(zip(ours, page)) if x != y), min(len(ours), len(page)))
        raise SystemExit(f"the letters differ at …{ours[k - 30:k + 30]} / {page[k - 30:k + 30]}")
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        raise SystemExit("the articles are not those expected")
    odd = [x for a in articles for x in sequence(a)]
    if odd != list(act.get("odd", ())):
        raise SystemExit(f"numbers out of order: {odd}")


def sequence(a: dict) -> list[str]:
    """The paragraph numbers and list letters of an article that do not run on from the first."""
    out = []
    numbers = [int(m[1]) for p in a["paragraphs"] if (m := PARAGRAPH.match(p))]
    if numbers != list(range(1, len(numbers) + 1)) or len(numbers) not in (0, len(a["paragraphs"])):
        out.append(f"{a['article']} paragraphs {numbers} of {len(a['paragraphs'])}")
    for p in a["paragraphs"]:
        labels = "".join(re.findall(r"^([a-z])\)", p, re.M))
        if labels not in ("abcdefghijklmnopqrstuvwxyz"[:len(labels)], "abcdefghijklmnoprstuvz"[:len(labels)]):
            out.append(f"{a['article']} items {labels}")
    return out


def amended(act: dict, articles: list[dict], offline: bool) -> tuple[list[dict], int]:
    path = HERE / "amendments" / f"{JURISDICTION}-{act['slug']}.json"
    edits = json.loads(path.read_text(encoding="utf8"))
    printed = "".join(page_letters(read(fetch(issue, act["slug"], offline), first, last)) for issue, first, last in act["amended"])
    for e in edits:
        new = [e.get("text", ""), e.get("new", ""), *e.get("paragraphs", ())]
        if "article" in e and isinstance(e["article"], dict):
            new += [e["article"].get("heading", ""), *e["article"]["paragraphs"]]
        for text in "\n".join(new).split("\n"):
            if letters(text) not in printed:
                raise SystemExit(f"{e['by']}: not in the amending act: {text[:80]}")
    try:
        amend.apply(articles, edits)
    except amend.EditError as error:
        raise SystemExit(str(error))
    return articles, len(edits)


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    rows = span(read(fetch(act["issue"], act["slug"], offline), *act["pages"]), act["start"], act["end"])
    articles, log = split(act, rows)
    if set(act.get("divided", ())) - set(log["joins"]):
        raise SystemExit(f"{key}: a divided word is not there")
    check(act, rows, articles)
    edits = 0
    if "amended" in act:
        articles, edits = amended(act, articles, offline)
    if dump:
        for a in articles:
            print(f"== {a['article']} [{a.get('part', '')}] {a.get('heading', '')}", *("¶ " + p for p in a["paragraphs"]), sep="\n")
        print(json.dumps(log, ensure_ascii=False, indent=1))
        print(edits, "edits", [x for a in articles for x in sequence(a)])
        return
    issues = [act["issue"], *dict.fromkeys(i for i, _, _ in act.get("amended", ()))]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{GAZETTE} {', '.join(issues)}",
        "source_urls": [*(URL.format(ISSUES[i][0]) for i in issues), LISTING],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "source_files": {i: {"date": ISSUES[i][1], "sha256": ISSUES[i][2]} for i in issues},
        "notes": act["notes"],
        "published": {"issue": act["issue"], "date": ISSUES[act["issue"]][1],
                      "source": f"the masthead of the issue ('{ISSUES[act['issue']][3]}')"},
    }
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    path = folder / "meta.json"
    if path.exists():
        before = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: before[k] for k in ("norms_partial", "validity") if k in before})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{JURISDICTION}/{act['slug']}: {count_articles(articles)} articles, {edits} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="ACT", help="of: " + ", ".join(ACTS))
    parser.add_argument("--offline", action="store_true", help="use only the files in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles, write nothing")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
