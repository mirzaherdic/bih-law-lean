#!/usr/bin/env python3
"""Ingests three ŽZH rulebooks on schools: assessment of pupils, pedagogical supervision, school boards (MH-3188).

  python3 scripts/corpus/zzh_school_rulebooks.py [--files DIR] [--dump]

The base texts are in issues 12/18, 13/18 and 15/18 of Narodne novine Županije Zapadnohercegovačke, whole issues with a text layer from
the Assembly's archive (`zzh_pay_base.archive`, open to guests), read with zzh_gazette.py. The amendment of the assessment rulebook,
24/26, is the Ministry's file of the gazette pages, traced to filled paths: read glyph by glyph with zzh_reader.py and the glyph tables
of the earlier files of the same kind. Every file is checked by SHA-256 and kept in raw/. amend.py applies the edit lists in
amendments/; each text an edit inserts is looked for in the amending act. The two tables of absences (čl. 49 and 50 of the assessment
rulebook) are written here row by row, and their cells compared with the page's.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from dataclasses import replace
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import zzh_gazette as zg  # noqa: E402
import zzh_pay_base as zp  # noqa: E402
import zzh_reader  # noqa: E402
import zzh_spatial as zs  # noqa: E402
from zzh_school_rulebooks_notes import NOTES  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
AMENDMENT_URL = "https://mozkszzh.gov.ba/wp-content/uploads/2026/12/Pravilnik-Anamarija.pdf"
FILES = {
    "12/18": ("2018-06-18", "bb89f0bf599d6a2a0fdd54cd92848b3f4f6a89569a3aab84d2f576bbaa4cd0d9"),
    "13/18": ("2018-07-03", "8f5c5eb8c4f1d196cf779962ad2354205d804306a30d74668c6471fdcffc4860"),
    "15/18": ("2018-08-21", "3f2f028ff84ba404107d22ab39fed982db646c2c0da86edf33539e6775ec6190"),
    "24/26": ("2026-11-23", "2f983caccaa53a5739601fe1c6f307beddada8efef884b091a1596bbcf7b3aa0"),
}
GLYPH_TABLES = ("zzh-narodne-novine-7-24.json", "zzh-narodne-novine-education.json", "zzh-narodne-novine-other-education.json")

HEAD = "Obrazovno razdoblje | Neopravdani izostanci | Vladanje - "
SECOND = "DRUGO OBRAZOVNO RAZDOBLJE UKUPNO S PRVIM"
TABLES = {
    "čl. 49": [HEAD + "pedagoško-stegovna mjera", "PRVO OBRAZOVNO RAZDOBLJE | DO 2 | UZORNO", "PRVO OBRAZOVNO RAZDOBLJE | 3 – 7 | DOBAR – OPOMENA",
               "PRVO OBRAZOVNO RAZDOBLJE | 8 – 10 | LOŠE – UKOR", "PRVO OBRAZOVNO RAZDOBLJE | 11 – 14 | LOŠE – STROGI UKOR",
               "PRVO OBRAZOVNO RAZDOBLJE | 15 | LOŠE - PREMJEŠTAJ", f"{SECOND} | DO 4 | UZORNO", f"{SECOND} | 5 – 9 | DOBAR – OPOMENA",
               f"{SECOND} | 10 – 12 | LOŠE – UKOR", f"{SECOND} | 13 – 16 | LOŠE – STROGI UKOR", f"{SECOND} | 17 | LOŠE - PREMJEŠTAJ"],
    "čl. 50": [HEAD + "pedagoška mjera", "PRVO OBRAZOVNO RAZDOBLJE | DO 4 | UZORNO", "PRVO OBRAZOVNO RAZDOBLJE | 5 – 8 | DOBAR – OPOMENA",
               "PRVO OBRAZOVNO RAZDOBLJE | 9 – 12 | LOŠE – UKOR", "PRVO OBRAZOVNO RAZDOBLJE | 13 – 16 | LOŠE – OPOMENA PRED ISKLJUČENJE",
               "PRVO OBRAZOVNO RAZDOBLJE | 17 | LOŠE - ISKLJUČENJE", f"{SECOND} | DO 7 | UZORNO", f"{SECOND} | 8 – 11 | DOBAR – OPOMENA",
               f"{SECOND} | 12 – 15 | LOŠE – UKOR", f"{SECOND} | 16 – 20 | LOŠE – OPOMENA PREDISKLJUČENJE", f"{SECOND} | 21 | LOŠE - ISKLJUČENJE"],
}
ACTS = {
    "pravilnik-o-nacinu-pracenja-i-ocjenjivanja-ucenika-u-osnovnoj-i-srednjoj-skoli": {
        "title": "Pravilnik o načinu praćenja i ocjenjivanja učenika u osnovnoj i srednjoj školi",
        "issues": ["15/18", "24/26"], "start": ("PRAVILNIK", "O NAČINU PRAĆENJA I OCJENJIVANJA"), "articles": 55,
        "levels": ((r"POGLAVLJE\b", 0),)},
    "pravilnik-o-strucno-pedagoskom-nadzoru": {
        "title": "Pravilnik o stručno-pedagoškom nadzoru",
        "issues": ["15/18"], "start": ("PRAVILNIK", "O STRUČNO-PEDAGOŠKOM NADZORU"), "articles": 22,
        "levels": ((r"[IVX]+\. ", 0),)},
    "pravilnik-o-utvrdjivanju-uvjeta-za-izbor-i-imenovanje-clanova-skolskih-odbora-osnovnih-i-srednjih-skola": {
        "title": "Pravilnik o utvrđivanju uvjeta za izbor i imenovanje članova školskih odbora osnovnih i srednjih škola u Županiji Zapadnohercegovačkoj",
        "issues": ["12/18", "13/18"], "start": ("PRAVILNIK", "O UTVRĐIVANJU UVJETA ZA IZBOR I"), "articles": 4,
        "levels": ()},
}
# Hyphens at a line end that belong to the word (the acts print each of them inside a line too).
COMPOUNDS = ("odgojno-obrazovnim", "odgojno-obrazovnoga", "odgojno-obrazovnom", "stručno-pedagoškog", "stručno-pedagoškom",
             "stručno-pedagoški")

_join = zg.join_text


def join_text(line: str, text: str, compounds: tuple[str, ...], log: list[str]) -> str:
    """zzh_gazette.join_text, but 'učitelj/' at a line end takes the next word without a space, as the acts print it inside a line."""
    return line + text if line.endswith("/") else _join(line, text, compounds, log)


zg.join_text = join_text


def read(number: str, folder: Path, given: "Path | None") -> bytes:
    n, yy = number.split("/")
    name = f"zzh-20{yy}-{n}.pdf"
    path = folder / "raw" / name
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        if given:
            data = (given / name).read_bytes()
        elif number == "24/26":
            req = urllib.request.Request(AMENDMENT_URL, headers={"User-Agent": fetch_act.USER_AGENT})
            with urllib.request.urlopen(req, timeout=180) as r:
                data = r.read()
        else:
            data = zp.archive("20" + yy, n)
        path.write_bytes(data)
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != FILES[number][1]:
        raise SystemExit(f"{path}: not the file read in MH-3188 (SHA-256)")
    return raw


def act_rows(raw: bytes, start: tuple[str, str]) -> tuple[list, dict]:
    """The rows from the act's title to its signature block, and the column edges of the issue."""
    rows = zg.rows(raw)
    at = [i for i, (a, b) in enumerate(zip(rows, rows[1:])) if a.bold and b.bold and (a.text, b.text) == start]
    if len(at) != 1:
        raise SystemExit(f"title {start} found {len(at)} times")
    end = next(i for i in range(at[0], len(rows)) if rows[i].text == "Bosna i Hercegovina")
    cut, edges = rows[at[0]:end], zg.column_edges(rows[at[0]:end])
    for i, r in enumerate(cut):
        if r.text == "Članak 39..":   # printed with two full stops
            cut[i] = replace(r, text="Članak 39.")
        if r.label == "(1)" and cut[i - 1].text.endswith("iz stavka"):   # a citation wrapped to a new line, not a label
            cut[i] = replace(r, label="", text="(1) " + r.text)
        elif r.label == "-" and cut[i - 1].text.endswith("u daljnjem tekstu"):   # '(u daljnjem tekstu' / '- učenik)'
            cut[i] = replace(r, label="", text="- " + r.text)
        elif r.label.startswith("("):   # '(N)' is always a paragraph here, set with a first-line indent: move it to the column's edge
            cut[i] = replace(r, label_x=edges[r.page, 0 if r.label_x < 290 else 1][0])
    return cut, edges


def cells(rows: list[str]) -> list[str]:
    """The words of a table, repeated cells of the first column once, in alphabetical order."""
    first, out = None, []
    for row in rows:
        a, *rest = row.split(" | ")
        out += ([] if a == first else a.split()) + " ".join(rest).split()
        first = a
    return sorted(out)


def split_tables(cut: list) -> tuple[list, dict[str, list[str]]]:
    """Takes the rows of the two tables out of the act's rows."""
    rest, printed, article, inside = [], {}, "", False
    for r in cut:
        if r.bold and (m := zg.ARTICLE.match(r.text)):
            article, inside = f"čl. {m[1]}", False
        if r.text.startswith("Obrazovno razdoblje Neopravdani"):
            inside = True
        if inside and not r.bold:
            printed.setdefault(article, []).append(r.full)
        else:
            inside = False
            rest.append(r)
    return rest, printed


def base(slug: str, raw: bytes) -> tuple[list[dict], zg.Assembly]:
    act = ACTS[slug]
    cut, edges = act_rows(raw, act["start"])
    cut, printed = split_tables(cut)
    # the act's title: rows before the first division or article
    first = next(i for i, r in enumerate(cut) if r.bold and (zg.ARTICLE.match(r.text)
                                                          or any(re.match(k, r.text) for k, _ in act["levels"])))
    built = zg.build(cut[first:], edges, COMPOUNDS, levels=act["levels"])
    for article in built.articles:
        if article["article"] in printed:
            table = TABLES[article["article"]]
            if cells(table) != sorted(" ".join(printed.pop(article["article"])).split()):
                raise SystemExit(f"{slug} {article['article']}: the table differs from the page")
            article["paragraphs"][-1] += "\n" + "\n".join(table)
    if printed or [a["article"] for a in built.articles] != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        raise SystemExit(f"{slug}: tables left {list(printed)} or articles out of order")
    return built.articles, built


def amending_text(number: str, raw: bytes) -> str:
    if number == "24/26":
        table: dict = {}
        for name in GLYPH_TABLES:
            for row in json.loads((HERE / "outline_glyphs" / name).read_text(encoding="utf8"))["glyphs"]:
                table.setdefault(row["key"], row)
        text = "\n".join(zzh_reader.logical_lines(zzh_reader.printed_lines(raw, table)))
        text = text[text.index("PRAVILNIK\nO IZMJENAMA"):text.index("Broj: 07-06-02-35-3/26")]
        if zzh_reader.UNKNOWN in text:
            raise SystemExit("24/26: a glyph with no label")
        return text
    cut, _ = act_rows(raw, ("O IZMJENI PRAVILNIKA", "O UTVRĐIVANJU UVJETA ZA IZBOR I"))
    return "\n".join(r.full for r in cut)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--files", type=Path, help="folder with the files already downloaded (zzh-YYYY-N.pdf)")
    parser.add_argument("--dump", action="store_true", help="print the amending texts and the paragraph and hyphen decisions; write nothing")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        folder = ROOT / "corpus" / JURISDICTION / slug
        raws = {n: read(n, folder, args.files) for n in act["issues"]}
        articles, built = base(slug, raws[act["issues"][0]])
        texts = {n: amending_text(n, raws[n]) for n in act["issues"][1:]}
        if args.dump:
            print(f"== {slug}\nbreaks: {built.breaks}\nhyphens: {sorted(set(built.hyphens))}", *texts.values(), sep="\n")
            continue
        log = []
        if texts:
            edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
            zs.check_inserted([e for e in edits if not e.get("relabel")], texts)
            log = amend.apply(articles, edits)
        number = act["issues"][0]
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{GAZETTE} " + ", ".join(act["issues"]),
            "source_urls": [zp.ARCHIVE] + ([AMENDMENT_URL] if "24/26" in texts else []),
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": len(articles),
            "published": {"issue": number, "date": FILES[number][0], "source": "the issue's masthead"},
            "source_files": {n: {"date": FILES[n][0], "sha256": FILES[n][1]} for n in act["issues"]},
            "notes": NOTES[slug] + ([f"Edits applied: {'; '.join(log)}."] if log else []),
        }
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
