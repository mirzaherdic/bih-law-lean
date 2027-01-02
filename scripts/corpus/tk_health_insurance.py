#!/usr/bin/env python3
"""Ingests the health insurance bylaws of Tuzlanski kanton on co-payment, medical devices and sick pay (MH-3400) from
Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_health_insurance.py [--offline] [--only SLUG]

  - co-payment: decision 10/23 with its price list, refund of the premium of 2023 (11/23), money for the institute (15/23);
  - medical devices: decree 11/22 with 17/22, 2/24 and 3/26; the list for 2026 (1/26);
  - sick pay: rulebook 7/22 with 19/23, 8/25 and 18/25; lowest pay of 2022 (10/22); control instruction 17/17.

Source: the whole issues on the Assembly's site (tk_health_insurance_acts.json; its keys are those of tk_school_staff.py, whose
reader of an act between its title and its signature is used here). Edit lists: amendments/canton-tuzlanski-<slug>.json.

Two annexes are ruled tables, read by their ruling lines (bpk_standards.Table): one paragraph per numbered row, its cells joined by
" | " in the order of the columns (an empty cell stays empty), the unnumbered rows under it on lines of their own. A cell drawn
over several numbered rows is written in each of them. A row without a number after such rows is a paragraph of its own.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import bpk_standards as bpk  # noqa: E402
import tk_education as tk  # noqa: E402
import tk_school_staff as staff  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

pdf_text = usk.pdf_text
READ = "2027-01-02"
DATA = json.loads((HERE / "tk_health_insurance_acts.json").read_text(encoding="utf8"))
ISSUES, ACTS = DATA["issues"], DATA["acts"]
staff.ISSUES = ISSUES
LABEL = re.compile(r"^([-–•]\s|\d{1,2}[.)]\s|[a-zčćđšž]\)\s)")
OWN = "-"     # in the first column: the row has a number cell of its own, left empty
BOTTOM = 70     # 1/26 draws rows under the edge of the placed table, where a page cuts them off; the next page prints them
ROW = re.compile(r"^(\d+|[IVX]+)\.?$")


def cell_text(pieces: list, right: float, hyphens: list) -> str:
    """The cell's printed lines: a list item, a line after a gap and a sentence after a short line start a new one."""
    out: list[str] = []
    before = None
    for line in sorted(pdf_text.to_lines(pieces), key=lambda ln: (-round(ln.y), ln.x0)):     # drawn in any order
        text = " ".join(pdf_text.unmark(line.text).split())
        if not text:
            continue
        new = before is None or before.y - line.y > 2 and (LABEL.match(text) or before.y - line.y > 1.6 * line.size or (
            text[0].isupper() and re.search(r"[.:;]$", out[-1]) and before.x1 < right - 25))
        if new:
            out.append(text)
        else:
            out[-1] = usk.join(out[-1], text, hyphens)
        before = line
    return "\n".join(out)


def table_rows(table, columns: list[float], hyphens: list) -> list[list[str]]:
    """Each row as one text per column of the head (`columns`: their left edges); a cell that reaches over several numbered
    rows is given to each of them."""
    last, shown = len(table.xs) - 1, [r for r in range(len(table.ys) - 1) if table.ys[r] > BOTTOM]
    def column(c: int) -> int:
        return max(i for i, x in enumerate(columns) if x <= table.xs[c] + 8)
    numbered = {}
    for r in shown:
        number = cell_text(table.pieces.get((r, 0), []), table.xs[1], []) if table.owner[r, 0] == (r, 0) else ""
        numbered[r] = bool(ROW.match(number))
    out = []
    for r in shown:
        row, used = [""] * len(columns), set()
        for c in range(last):
            owner = table.owner[r, c]
            if owner in used or owner[0] != r and not (numbered[r] and owner[1] == c and c):
                continue
            used.add(owner)
            right = max(table.xs[k + 1] for (q, k), o in table.owner.items() if o == owner)
            text = cell_text(table.pieces.get(owner, []), right, hyphens if owner[0] == r else [])
            if text:
                at = column(c)
                row[at] = f"{row[at]} {text}".strip()
        if any(row):
            out.append([row[0] or ("" if table.owner[r, 0] != (r, 0) else OWN), *row[1:]])
    return out


def table_entry(number: str, raw: bytes, spec: dict) -> tuple[dict, list]:
    """The annex entry of the ruled tables on the pages first … end - 1 of the issue."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, False)     # the text layer calls the table's letters white
    hyphens, paragraphs, head = [], [], None
    for page in reader.pages[spec["pages"][0]:spec["pages"][1]]:
        tables = [t for t in (bpk.Table(*c) for c in bpk.clusters(*bpk.ruled_segments(reader, page))) if t.box[2] - t.box[0] > 300]
        rest = []
        for piece in interpreter.page(page):
            table = next((t for t in tables if t.holds(piece)), None)
            (table.add if table else rest.append)(piece)
        things = [(t.box[3], t) for t in tables if t.pieces]
        things += [(line.y, line) for line in pdf_text.to_lines(rest) if re.search(spec["titles"], line.text)]
        for _, thing in sorted(things, key=lambda t: -t[0]):
            if not isinstance(thing, bpk.Table):
                title = re.sub(r"^([IVX]+) ", r"\1 | ", " ".join(thing.text.split()))
                if paragraphs[-1] != title:
                    paragraphs.append(title)
                continue
            strange = [x for x in thing.xs[:-1] if not any(abs(x - e) < 8 for e in spec["columns"] + spec.get("inner", []))]
            if strange:
                raise SystemExit(f"{number}: columns {thing.xs}")
            for row in table_rows(thing, spec["columns"], hyphens):
                if row[0].startswith("Redni broj"):     # the head, printed again on each page
                    line = " | ".join(cell.replace("\n", " ") for cell in row)
                    if head is None:
                        head = line
                        paragraphs.append(line)
                    elif line != head:
                        raise SystemExit(f"{number}: another head: {line}")
                elif row[0] not in ("", OWN) and not ROW.match(row[0]):
                    raise SystemExit(f"{number}: first cell {row[0]!r}")
                elif re.match(r"[IVX]", row[0]):
                    title = " | ".join(filter(None, row))
                    if paragraphs[-1] != title:     # a heading cut off at the foot of a page is printed again on the next
                        paragraphs.append(title)
                elif row[0] not in ("", OWN):
                    paragraphs.append(" | ".join(row))
                else:
                    text = re.sub(r"(?: \| )+$", "", re.sub(r"^(?: \| )+", "", " | ".join(row[1:])))
                    if row[0] == OWN and spec.get("notes") and not LABEL.match(text):
                        paragraphs.append(text)
                    else:
                        paragraphs[-1] += "\n" + text
    for old, new in spec.get("fixes", []):
        found = sum(p.count(old) for p in paragraphs)
        if found != 1:
            raise SystemExit(f"{number}: {old!r} found {found} times")
        paragraphs = [p.replace(old, new) for p in paragraphs]
    numbers = [int(m[1]) for p in paragraphs if (m := re.match(r"(\d+)\.? \| ", p))]
    if numbers != list(range(1, spec["rows"] + 1)):
        raise SystemExit(f"{number}: rows {numbers}")
    return {"article": spec["entry"], "heading": spec["heading"], "paragraphs": paragraphs}, sorted({f"{a}-{b}" for a, b in hyphens})


def build(slug: str, act: dict, offline: bool) -> None:
    folder = ROOT / "corpus" / tk.JURISDICTION / slug
    first, *later = act["issues"]
    numbers = [issue["number"] for issue in act["issues"]]
    lines, joined, kept = staff.act_lines(first, folder, offline)
    if "cut" in act:     # the table between two articles is read from its ruling lines
        begin, end = (next(i for i, line in enumerate(lines) if re.match(pattern, line)) for pattern in act["cut"])
        lines[begin + 1:end] = ["Tabela."]
    if act.get("points"):
        lines = [re.sub(r"^([IVX]+)\.$", r"Član \1.", line) for line in lines]
    articles = usk.unmask(split_articles(usk.mask(lines), allow_irregular=True))
    tk.latin_ids(articles)
    for entry in articles:
        if "cut" in act and entry["paragraphs"] == ["Tabela."]:     # the article's only words are the table's title, in capitals
            entry["paragraphs"] = list(act["cut_text"])
    for article, heading in act.get("headings", {}).items():
        entry = next(a for a in articles if a["article"] == article)
        if entry["paragraphs"][0] != heading:
            raise SystemExit(f"{slug}: {article} does not begin with {heading!r}")
        entry["paragraphs"].pop(0)
        entry.update({"heading": heading, "paragraphs": entry.pop("paragraphs")})
    problems = [p for p in check_sequence(articles) if p not in act.get("sequence", [])]
    if problems or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, {problems}")
    written = re.sub(r"\s", "", json.dumps(articles, ensure_ascii=False).replace("\\n", "").replace('\\"', '"'))
    for line in lines:   # nothing lost by the splitter
        if line != "Tabela." and not re.fullmatch(r"(Član|Članak|Члан) (\d+|[IVX]+)\.?", line) and re.sub(r"\s", "", line) not in written:
            raise SystemExit(f"{slug}: line lost: {line!r}")
    log = []
    if later:
        edits = json.loads((HERE / "amendments" / f"{tk.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {i["number"]: " ".join(" ".join(staff.act_lines(i, folder, offline)[0]).split()) for i in later})
        log = amend.apply(articles, edits)
    for spec in act.get("tables", []):
        entry, hyphens = table_entry(numbers[0], (folder / "raw" / tk.raw_name(numbers[0])).read_bytes(), spec)
        articles.append(entry)
        kept += hyphens
    urls = [tk.SITE + ISSUES[n]["file"] for n in numbers]
    meta = {
        "title": act["title"], "jurisdiction": tk.JURISDICTION, "rank": "bylaw",
        "gazette": f"{tk.GAZETTE_NAME} {', '.join(numbers)}",
        "published": {"issue": numbers[0], "date": ISSUES[numbers[0]]["date"], "source": f"the masthead of the issue, {urls[0]}"},
        "source_urls": urls,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + [
            f"Source: the whole issues of {tk.GAZETTE_NAME} on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'): "
            + "; ".join(f"{n} of {ISSUES[n]['date']}, SHA-256 {ISSUES[n]['sha256']}" for n in numbers) + f". Read {READ}. (MH-3400)",
            "Text as extracted (scripts/corpus/tk_health_insurance.py): running headers dropped, the enacting clause and title above "
            "the articles and the signature left out. Words divided at a line end, joined: "
            + (", ".join(first.get("divided", [])) or "none") + "; line-end hyphens kept as a compound's: "
            + (", ".join(kept) or "none")
            + ". Lines rejoined where the layout step broke a paragraph: " + ("; ".join(joined) or "none") + ".",
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity", "consolidation") if key in previous})
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, ACTS[slug], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
