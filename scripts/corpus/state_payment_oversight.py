#!/usr/bin/env python3
"""Ingests two decisions of the Central Bank under its decision on oversight of payment systems 76/22 (MH-3411).

  python3 scripts/corpus/state_payment_oversight.py [--offline]        --offline: split the originals in raw/

The methodology of oversight and the decision on the data payment systems report are published only on the Bank's site, as DOCX.
List labels are Word numbering (fetch_act.WordNumbering). Each text is compared with the second copy in the Bank's register of
regulations. Prilog 1 of the methodology is a table per principle: each becomes an entry "Prilog 1.<number of the principle>", with the
principle as its first paragraph, then one paragraph per cell: a key consideration, and the questions beside it. Prilog 2 is one table,
one paragraph per row. Python 3 standard library only.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
import zipfile
from pathlib import Path
from xml.etree import ElementTree

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402

ROOT = HERE.parent.parent
W = fetch_act.W
SITE = "https://www.cbbh.ba/content/DownloadAttachment/?id={}&langTag=bs"
REGISTER = "https://www.cbbh.ba/content/DownloadDocument?id={}"
PAGE = "https://www.cbbh.ba/Content/Read/1240?lang=bs"
PRINCIPLES = [1, 2, 3, 4, 5, 7, 8, 9, 12, 13, 15, 16, 17, 18, 19, 21, 22, 23]   # 76/22 čl. 7 st. 3
CHECK = ("Amendment check (2027-01-02, MH-3411): the Bank's page on oversight (" + PAGE + ") and its register of regulations "
         "(https://www.cbbh.ba/RegistryRegulations?lang=bs) show one version and no amendment. The acts of the Central Bank in the act lists of "
         "Službeni glasnik BiH 2022-2026 (gazette_toc.py --gazette bih --match . --body 'CENTRALNA BANKA', 2026 to its 90th issue) have neither "
         "the decision nor an amendment of it; nor do those of Službene novine FBiH and Službeni glasnik RS 2022-2026. Issues listing no act whose PDF was not conclusive are named in corpus/sources/state--banking.md.")

ACTS = {
    "odluka-o-metodologiji-nadgledanja-platnih-sistema": {
        "title": "Odluka o metodologiji nadgledanja platnih sistema",
        "id": "9810b1e2-e83a-4b42-b315-1a326e95bbf8", "register": "48324b98-6c55-410f-95e5-638171b6caa0",
        "number": "UV-122-01-1-1909-10/22", "date": "27. 10. 2022", "articles": 12, "signature": "Predsjedavajući",
        "notes": [
            "Decision UV-122-01-1-1909-10/22 of 27. 10. 2022 under čl. 2 st. 3 tač. c, čl. 7 tač. b, čl. 58 and 70 of the Zakon o Centralnoj "
            "banci and čl. 6 and 21 of the decision on oversight 76/22. In force the eighth day after publication on the Bank's site, and "
            "applied from 1. 1. 2023 (čl. 12). The day it was put on the site is not known: the page shows 11. 1. 2024 for this file and "
            "for the decision 76/22 alike, and the file was saved on 15. 12. 2023, so both are days of a later upload.",
            "Prilog 1 is printed as 18 tables, one per principle. Each is an entry 'Prilog 1.<number of the principle>' here (the numbers are "
            "those of the principles; 6, 10, 11, 14, 20 and 24 are not taken over, as in 76/22 čl. 7 st. 3). First paragraph: the "
            "principle. Then one paragraph per cell: a key consideration ('Ključno razmatranje N'), and after it the questions "
            "'P.<principle>.<consideration>.<n>' that stand beside it, with their sub-titles.",
            "Prilog 2 is one table: a row 'Ključno razmatranje N | SZPS | ZPS | OPS' says with X to which class of system the consideration "
            "applies; an empty cell stays empty between the bars.",
            "Kept as printed: the questions of Princip 4, Ključno razmatranje 4 are numbered P.4.7.1 and P.4.7.2; 'revelantnih' (Prilog 1.2), "
            "'aranžamani' (1.1), 'odgovorajuće' (1.17), 'redosljed' beside 'redoslijed' (1.13), 'obveze' beside 'obaveze' (1.12), 'preuzeti "
            "aktivnosti' (1.19); paragraphs without a full stop in Prilog 1.19. The preamble cites čl. 2 'stav 3.'."],
    },
    "odluka-o-dostavljanju-podataka-o-funkcionisanju-platnog-sistema": {
        "title": "Odluka o dostavljanju podataka o funkcionisanju platnog sistema",
        "id": "4433de72-1f00-4da4-98a5-78f12056a23b", "register": "5bcce864-82ae-451e-8407-60b79802d6d7",
        "number": "UV-122-02-1-1505-4/24", "date": "14. 8. 2024", "articles": 9, "signature": "Predsjedavajuća",
        "notes": [
            "Decision UV-122-02-1-1505-4/24 of 14. 8. 2024 under čl. 2 st. 3 tač. c, čl. 7 tač. b, čl. 58, 68 and 70 of the Zakon o Centralnoj "
            "banci and čl. 5, 12, 14 and 21 of the decision on oversight 76/22.",
            "Čl. 9: in force the eighth day after publication on the Bank's intranet page ('intranet-stranici'), and published 'i na "
            "internet-stranici' too. The Serbian edition on the same site says the same ('на интранет страници'), so it is no slip of one "
            "edition. The day of publication on the intranet is not known; the public page shows 5. 8. 2025 for the file, which was last saved on "
            "4. 9. 2024.",
            "The Croatian page gives no file for this decision (the address answers with a short text).",
            "Kept as printed: 'Odluke o nadgledanje funkcionisanja' (čl. 1), 'dokumenata vezani' (čl. 4 st. 1 tač. b), 'Izvještaj … se "
            "dostavljaju' (čl. 3 st. 2), 'preduzetnih' (čl. 5 st. 4); čl. 3 st. 1 tač. h writes '2000,00' beside '5.000,00'; čl. 4 st. 1 tač. h ends "
            "without a semicolon."],
    },
}


def squeeze(lines: list[str]) -> str:
    return re.sub(r"\s", "", "".join(lines))


def cells(row: ElementTree.Element) -> list[list[str]]:
    """The lines of each cell of a table row; a Word paragraph is a line, its numbering is not expected in the annexes."""
    return [fetch_act.normalise("\n".join("".join(" " if n.tag == f"{W}tab" else n.text or "" for n in p.iter() if n.tag in (f"{W}t", f"{W}tab"))
                                          for p in cell.iter(f"{W}p"))) for cell in row.iter(f"{W}tc")]


def numbered_cells(raw: bytes) -> list[list[list[list[str]]]]:
    """Every table of the document as rows of cells of lines, with Word's list labels in the text."""
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        root = ElementTree.fromstring(z.read("word/document.xml"))
        numbering = fetch_act.WordNumbering(z.read("word/numbering.xml"))
    for p in root.iter(f"{W}p"):   # in document order: the counters run through the whole text
        label = numbering.label(p)
        if label:
            first = next((t for t in p.iter(f"{W}t")), None)
            if first is not None:
                first.text = f"{label} {first.text or ''}"
    return [[cells(row) for row in table.iter(f"{W}tr")] for table in root.iter(f"{W}tbl")]


def annexes(raw: bytes) -> list[dict]:
    *principles, applied = numbered_cells(raw)
    entries = []
    for number, table in zip(PRINCIPLES, principles, strict=True):
        (title, *statement), = table[0]
        if not title.startswith(f"Princip {number}. ") or not statement:
            raise SystemExit(f"unexpected principle {title!r}")
        paragraphs = ["\n".join(statement)]
        for row in table[1:]:
            if len(row) != 2 or row[0] and not row[0][0].startswith("Ključno razmatranje"):
                raise SystemExit(f"{title}: unexpected row {row}")
            paragraphs += ["\n".join(cell) for cell in row if cell]
        entries.append({"article": f"Prilog 1.{number}", "heading": title, "paragraphs": paragraphs})
    rows = []
    for row in applied[2:]:
        row = [" ".join(cell) for cell in row]
        if row[0].startswith("Princip "):
            rows.append(row[0])
        elif re.fullmatch(r"Ključno razmatranje \d", row[0]) and len(row) == 5 and not row[1] and set(row[2:]) <= {"X", ""}:
            rows.append(" | ".join([row[0], *row[2:]]).strip())
        else:
            raise SystemExit(f"Prilog 2: unexpected row {row}")
    if applied[0] != [["PRINCIPI"], ["PLATNI SISTEM"]] or applied[1] != [[], ["SZPS"], ["ZPS"], ["OPS"]]:
        raise SystemExit("Prilog 2: unexpected header")
    entries.append({"article": "Prilog 2", "heading": "Principi i ključna razmatranja za procjenu usklađenosti shodno klasifikaciji platnog sistema",
                    "paragraphs": ["Legenda:\nSZPS - Sistemski značajni platni sistemi\nZPS - Značajni platni sistemi\nOPS - Ostali platni sistemi",
                                   "PRINCIPI | PLATNI SISTEM", "| SZPS | ZPS | OPS", *rows]})
    return entries


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    files = {"odluka.docx": SITE.format(spec["id"]), "registar.docx": REGISTER.format(spec["register"])}
    for name, url in files.items():
        if not offline:
            (folder / "raw").mkdir(parents=True, exist_ok=True)
            (folder / "raw" / name).write_bytes(fetch_act.download(url)[0])
    raw, other = ((folder / "raw" / name).read_bytes() for name in files)
    lines = fetch_act.lines_of(raw, "odluka.docx", "", True)
    if squeeze(lines) != squeeze(fetch_act.lines_of(other, "registar.docx", "", True)):
        raise SystemExit(f"{slug}: the copy in the register differs")
    end = lines.index(spec["signature"])
    if not any(spec["number"] in line for line in lines[end:end + 3]):
        raise SystemExit(f"{slug}: no signature")
    start = lines.index("Član 1.")
    while lines[start - 1].startswith("DIO "):
        start -= 1
    articles = fetch_act.split_articles(lines[start:end])
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, spec["articles"] + 1)]:
        raise SystemExit(f"{slug}: unexpected articles")
    if any(line.startswith("Prilog 1.") for line in lines):
        first = next(i for i, line in enumerate(lines) if line.startswith("Prilog 1."))
        entries = annexes(raw)
        kept = squeeze([x for e in entries for x in (e["heading"], *e["paragraphs"])])
        # nothing of the annexes is lost: the same characters, apart from the two title lines and the bars between cells
        title = next(i for i, line in enumerate(lines) if line.startswith("Prilog 2."))
        source = squeeze(lines[first + 1:title] + [entries[-1]["heading"]] + lines[title + 1:])
        if kept.replace("|", "") != source:
            raise SystemExit(f"{slug}: the annexes do not have the source's text")
        articles += entries
    if "\ufffd" in json.dumps(articles, ensure_ascii=False):
        raise SystemExit(f"{slug}: unreadable character")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    source = (f"Source: the DOCX on the Bank's page 'Nadgledanje platnih sistema' ({PAGE}), {files['odluka.docx']}; its list labels are Word numbering, "
              f"written into the text. The Bank's register of regulations has the same text ({files['registar.docx']}), compared character by "
              "character, spaces apart.")
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw",
        "gazette": f"not in Službeni glasnik BiH; published on the Central Bank's site (no. {spec['number']}, {spec['date']})",
        "source_urls": list(files.values()),
        "fetched_at": old["fetched_at"] if offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "notes": [spec["notes"][0], source, *spec["notes"][1:], CHECK],
    }
    for key in ("norms_partial", "validity"):
        if old.get(key):
            meta[key] = old[key]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"state/{slug}: {meta['articles']} articles, {len(articles)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    for slug in ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
