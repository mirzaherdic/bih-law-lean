#!/usr/bin/env python3
"""Ingests eight implementing acts of Kanton Sarajevo on primary and secondary schools (MH-3008).

  python3 scripts/corpus/ks_school_bylaws.py [--offline] [--only KEY] [--lines]

Source: gazette pages of Službene novine Kantona Sarajevo posted by the Ministry for Upbringing and Education (mo.ks.gov.ba,
"Propisi ministarstva"), all with a text layer. ACTS (ks_school_bylaws_data.py) names for each act its base text and amending acts, each
with its address and SHA-256, the last line of its title and the line of its number, between which the text stands ("cut"), and the
breaks of the layout step put right by hand ("fixes", whitespace and line-end hyphens only). Amending acts are applied from scripts/corpus/amendments/canton-sarajevo-<slug>.json; every text an
edit writes is checked against the amending act (check_inserted). Some issues map č, Č, ž, Ž, đ to ĉ, Ĉ, ţ, Ţ, Ċ (LETTERS).

- Tightly justified columns are read with a smaller word gap (GAP); pdf_text's default runs words together there.
- Tables inside an article (criteria čl. 11, recognition čl. 6) are written row by row, cells joined by ' | ' ("rows"), and checked
  word by word against the text layer.
- Annexes 1 and 2 of the record rulebook, replaced by 3/25, are read from 3/25 by position on the page (record_annexes).
- Forms printed as images are in transcribed/canton-sarajevo-school-bylaws-forms.txt.

--offline uses the files already in raw/. --lines prints the act's lines before they are split, for reading.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402
from ks_school_bylaws_data import ACTS, READ  # noqa: E402

JURISDICTION = "canton-sarajevo"
NAME = "Službene novine Kantona Sarajevo"
MO = "https://mo.ks.gov.ba/sites/mo.ks.gov.ba/files/"
LETTERS = ("ĉĈţŢĊ", "čČžŽđ")
GAP = 0.12
# Compounds the issues divide at their own hyphen; every other hyphen at a line end is decided in "fixes".
KEPT = re.compile(r"(odgojno|edukacijsko|edukator|govorno|sportsko|gimnaziju|Opća|IPB|mjere|Husrev|e|kandidata)-(?=[\w\"])")
RUNNING = re.compile(r"^S L U [ŽŢ] B E N E N O V I N E$|KANTONA SARAJEVO.*Strana \d+$|Strana \d+ KANTONA SARAJEVO")
OPENING = re.compile(r"Član 1\.$|(POGLAVLJE )?I[ .]")   # what follows an act's title: its first article or division
FORMS = HERE / "transcribed" / "canton-sarajevo-school-bylaws-forms.txt"


def read(spec: dict, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(MO + spec["url"], folder / "raw" / f"{spec['issue'].replace('/', '-')}.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != spec["sha"]:
        raise SystemExit(f"{spec['url']}: the file is not the one read on {READ}")
    return raw


def page_lines(raw: bytes) -> list:
    pages = usk.translated(pdf_text.page_lines(raw, GAP), LETTERS)
    return [(bottom, top, [line for line in lines if not RUNNING.search(line.text)]) for bottom, top, lines in pages]


def cut(lines: list[str], title: str, number: str) -> list[str]:
    """The lines between the last line of the act's title and its number."""
    end = lines.index(number)
    start = max(i for i, line in enumerate(lines[:end]) if line == title and OPENING.match(lines[i + 1]))
    return lines[start + 1:end]


def fixed(text: str, fixes: list, what: str) -> str:
    for old, new, *count in fixes:
        if text.count(old) != (count[0] if count else 1):
            raise SystemExit(f"{what}: {old!r} found {text.count(old)} times")
        if re.sub(r"[\s-]", "", old) != re.sub(r"[\s|-]", "", new):
            raise SystemExit(f"{what}: {old!r} -> {new!r} changes more than spaces and hyphens")
        text = text.replace(old, new)
    return text


def act_lines(spec: dict, folder: Path, offline: bool) -> tuple[list[str], list[str]]:
    lines, hyphens = usk.joined_lines(page_lines(read(spec, folder, offline)))
    lines = cut(lines, *spec["cut"])
    if "moved" in spec:   # a table the page break put into the text of another article: back after the paragraph it belongs to
        start, after = spec["moved"]
        row = lines.pop(next(i for i, line in enumerate(lines) if line.startswith(start)))
        at = next(i for i, line in enumerate(lines) if line.endswith(after))
        lines[at] += " " + row
    lines, _, joined = usk.rejoin(lines, hyphens)
    text = fixed("\n".join(lines), spec.get("fixes", []), spec["url"])
    left = {f"{a}-{b}" for a, b in hyphens if re.search(rf"(?<!\w){re.escape(a)}-{re.escape(b)}", text) and not KEPT.search(f"{a}-{b}")}
    if left or re.search("[ĉĈţŢĊ]", text):
        raise SystemExit(f"{spec['url']}: hyphens at line ends undecided: {sorted(left)}, or a letter not put back")
    return text.split("\n"), joined


def rows(articles: list[dict], ident: str, paragraph: int, end: str, table: list[str]) -> None:
    """A table the text layer runs together, after the text of a paragraph that ends with `end`: its rows, with the same words."""
    article = next(a for a in articles if a["article"] == ident)
    text = article["paragraphs"][paragraph - 1]
    head = text[:text.index(end) + len(end)]

    def words(value):
        return sorted(re.findall(r"[^\s|]+", value))
    if words(text[len(head):]) != words(" ".join(table)):
        a, b = words(text[len(head):]), words(" ".join(table))
        raise SystemExit(f"{ident}: the table's words differ: {[w for w in a if w not in b]} {[w for w in b if w not in a]}")
    article["paragraphs"][paragraph - 1] = "\n".join([head, *table])


def forms(key: str) -> list[dict]:
    out: list[dict] = []
    for line in FORMS.read_text(encoding="utf8").splitlines():
        if line.startswith("==="):
            act, entry, heading = line[4:].split(" | ", 2)
            out.append({"act": act, "article": entry, "heading": heading, "paragraphs": []})
        elif not line.startswith("#"):
            out[-1]["paragraphs"].append(line)
    return [{k: v for k, v in f.items() if k != "act"} for f in out if f["act"] == key]


def join_text(lines: list, dashes: bool = True) -> str:
    """The printed lines of one cell or paragraph; a line that starts with '- ' starts a new line, and a hyphen at a line end divides a
    word except after the first parts listed here."""
    out = ""
    for line in lines:
        text = line.text
        if not out:
            out = text
        elif dashes and text.startswith("- "):
            out += "\n" + text
        elif out.endswith("-") and not out.endswith(" -"):
            keep = out.split()[-1] in ("e-", "odgojno-", "pedagoško-")
            out = (out if keep else out[:-1]) + text
        else:
            out += " " + text
    return out


def record_annexes(spec: dict, folder: Path, offline: bool) -> list[dict]:
    """Prilog 1 and 2 of 3/25. Prilog 1: a list in one column. Prilog 2: a table of two columns (name of the indicator, centred; its
    description, set at x = 145 or 390); a line left of the description column after a description line starts the next row."""
    lines = [(page, line) for page, (_, _, page_) in enumerate(page_lines(read(spec, folder, offline))) for line in page_]
    texts = [line.text for _, line in lines]
    first, second = texts.index("Prilog 1"), texts.index("PRILOG 2.")
    end = next(i for i in range(second, len(texts)) if texts[i].startswith("Na osnovu člana 66."))
    body = [line for _, line in lines[first + 1:second]]
    title = next(i for i, line in enumerate(body) if line.text.startswith("Primijećeni oblici"))
    paragraphs = [body[0].text, "Škola: ___", " ".join(line.text for line in body[3:title]), body[title].text]
    current: list = []
    for line in body[title + 1:]:
        if re.match(r"\d+\. ", line.text) and current:
            paragraphs.append(join_text(current))
            current = []
        current.append(line)
    paragraphs.append(join_text(current))
    form = forms("record")[0]
    one = {"article": "Prilog 1", "heading": "Evidencioni list", "paragraphs": paragraphs[1:] + [form["heading"], *form["paragraphs"]]}

    table = [line for _, line in lines[second + 1:end]]
    if table[1].text != "Opis primijećenog ponašanja":
        raise SystemExit("Prilog 2 does not start as read")
    cells: list[list] = []
    for line in table[2:]:
        left = line.x0 < 140 or 300 < line.x0 < 388
        if left and (not cells or cells[-1][1]):
            cells.append([[], []])
        cells[-1][0 if left else 1].append(line)
    out: list = []
    for name, text in ((join_text(name, False), join_text(text)) for name, text in cells):
        if name[0].islower():   # the row runs over a column break: the rest of both cells
            name, text = f"{out[-1][0]} {name}", f"{out.pop()[1]} {text}"
        out.append((name.replace("nezaintereso vana", "nezainteresovana"), text))   # a word wrapped in its narrow cell without a hyphen
    return [one, {"article": "Prilog 2", "heading": table[0].text, "paragraphs": [table[1].text] + [
        f"{name} | {text}" if text else name for name, text in out]}]


def amending_text(spec: dict, folder: Path, offline: bool) -> str:
    lines, _ = act_lines(spec, folder, offline)
    return " ".join(" ".join(lines).split())


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit writes stands in the amending act; words of the base text kept by a 'replace' are left out ('new' = 'old' +
    words, or words before it), and so is a comma or full stop the act orders in words."""
    for edit in edits:
        pieces = edit.get("paragraphs") or (edit["text"] if "text" in edit else edit["new"]).split("\n")
        for piece in pieces:
            for part in [piece] if "old" not in edit else edit.get("inserted", [piece]):
                if " ".join(part.split()) not in texts[edit["by"].split()[0]]:
                    raise SystemExit(f"{edit['by']}: {part!r} is not in the amending act")
                if "inserted" in edit and part not in edit["new"]:
                    raise SystemExit(f"{edit['by']}: {part!r} is not in the new text")


def build(key: str, act: dict, offline: bool, show: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    base, *amending = act["texts"]
    lines, joined = act_lines(base, folder, offline)
    if show:
        print("\n".join(lines))
        return
    articles = usk.unmask(split_articles(usk.mask(lines)))
    moved = zdk.split_headings(articles)
    zdk.check_words(lines, articles, {"title": act["title"], "starts": (lines[0],)})
    split = zdk.split_unnumbered([a for a in articles if a["article"] in act.get("unnumbered", ())])
    if check_sequence(articles) or count_articles(articles) != act["expected"] or any("heading" not in a for a in articles):
        raise SystemExit(f"{key}: {count_articles(articles)} articles, {check_sequence(articles)}, "
                         f"no heading: {[a['article'] for a in articles if 'heading' not in a]}")
    if act.get("flat"):   # 'II - …' under 'I DIO - …' is the next division, not a part of it (the act mixes both marks)
        for article in articles:
            article["part"] = article["part"].split(" / ")[-1]
    for table in act.get("rows", ()):
        rows(articles, *table)
    log: list[str] = []
    if amending and key != "record":   # 3/25 replaces the record rulebook's annexes only (record_annexes)
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{act['slug']}.json").read_text(encoding="utf8"))
        texts = {spec["issue"]: amending_text(spec, folder, offline) for spec in amending}
        check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    articles += record_annexes(amending[0], folder, offline) if key == "record" else forms(key)
    issues = [spec["issue"] for spec in act["texts"]]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{NAME} {', '.join(issues)}",
        "published": {"issue": base["issue"], "date": base["date"],
                      "source": "the running header of the gazette page and the act list of the issue on sluzbenilist.ba"},
        "source_urls": [MO + spec["url"] for spec in act["texts"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + [
            "Text as extracted (scripts/corpus/ks_school_bylaws.py, text layer of the gazette pages): enacting clause, title and signature "
            "left out, running headers dropped. Lines rejoined where the layout step broke a paragraph: "
            f"{'; '.join(joined) or 'none'}; by hand: {'; '.join(repr(f[0]) for f in base.get('fixes', [])) or 'none'}. Titles that ran into the "
            f"text, moved to the heading: {', '.join(moved) or 'none'}. Unnumbered paragraphs split off: {', '.join(split) or 'none'}.",
            *(["Edits applied: " + "; ".join(log) + "."] if log else []),
            f"Read {READ}. SHA-256: " + "; ".join(f"{spec['issue']} {spec['sha']}" for spec in act["texts"]) + "."],
    }
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{act['slug']}: {meta['articles']} articles, {len(articles)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    parser.add_argument("--only", choices=list(ACTS), help="one act")
    parser.add_argument("--lines", action="store_true", help="print the act's lines, write nothing")
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            build(key, act, args.offline, args.lines)
    return 0


if __name__ == "__main__":
    sys.exit(main())
