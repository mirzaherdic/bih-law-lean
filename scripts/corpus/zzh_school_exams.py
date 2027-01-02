#!/usr/bin/env python3
"""Ingests the ŽZH rulebooks on pupils' exams, the professional exam, staff qualifications, gifted pupils and pupils with difficulties (MH-3498).

  python3 scripts/corpus/zzh_school_exams.py [--files DIR] [--log] [SLUG ...]

Seven acts come from whole issues of Narodne novine Županije Zapadnohercegovačke (the Assembly's guest archive, text layer), read with
zzh_gazette.py and assembled by zzh_education_bylaws.assemble; rows are first put in column order, since 3/09 draws a signature of the left
column after the right one. 21/26 (pupils with difficulties) is newer than the guest archive: the Ministry posts its pages traced to
filled paths, read glyph by glyph with zzh_reader.py and the glyph tables of the earlier files; its two annexes are set in other fonts and
were transcribed from renderings (transcribed/). Files are checked by SHA-256 and kept in raw/. The preschool rulebook has 7/12 and 11/12
applied with amend.py. Titles, notes and layout facts: zzh_school_exams_notes.py. --log prints every joined hyphen and paragraph break.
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
import zzh_education_bylaws as eb  # noqa: E402
import zzh_gazette as zg  # noqa: E402
import zzh_pay_base as zp  # noqa: E402
import zzh_reader  # noqa: E402
import zzh_spatial as zs  # noqa: E402
from zzh_school_exams_notes import ACTS, GAZETTE, ISSUES, MINISTRY  # noqa: E402
from zzh_social_protection import download  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
GLYPH_TABLES = ("zzh-narodne-novine-7-24.json", "zzh-narodne-novine-education.json", "zzh-narodne-novine-other-education.json")
_rows: dict[str, list] = {}


def read(number: str, folder: Path, given: "Path | None") -> bytes:
    n, yy = number.split("/")
    _, sha, file = ISSUES[number]
    path = folder / "raw" / f"zzh-20{yy}-{n}.pdf"
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes((given / path.name).read_bytes() if given else download(MINISTRY + file) if file else zp.archive("20" + yy, n))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{path}: not the file read in MH-3498 (SHA-256)")
    return raw


def traced_rows(raw: bytes) -> list:
    """The printed lines of a traced file as zzh_gazette rows."""
    table: dict = {}
    for name in GLYPH_TABLES:
        for row in json.loads((HERE / "outline_glyphs" / name).read_text(encoding="utf8"))["glyphs"]:
            table.setdefault(row["key"], row)
    out = []
    for ln in zzh_reader.printed_lines(raw, table):
        text, label = ln["text"].strip(), ""
        if not ln["bold"] and (m := re.match(r"^(\(\d{1,2}\)|[a-zčćšžđ]\)|-|–)\s*(\S.*)$", text)):
            label, text = m[1], m[2]
        bold = ln["bold"] or text == "(Predmet)"   # the title of čl. 1, which the reader does not find bold
        out.append(zg.Row(ln["page"], ln["x0"], ln["x1"], ln["y"], "Bold" if bold else "", text, label, ln["x0"] if label else 0.0))
    return out


def issue_rows(number: str, raw: bytes) -> list:
    if number not in _rows:
        rows = traced_rows(raw) if ISSUES[number][2] else zg.rows(raw)
        _rows[number] = sorted(rows, key=lambda r: (r.page, (r.label_x or r.x0) > 290, -r.y))   # stable: a label stays with its line
    return _rows[number]


def program(rows: list, pages: range) -> list[str]:
    """An annex set over the whole width: a bold line, a label or 'N. ' starts a paragraph; bold lines in a row are one title."""
    out: list[str] = []
    bold = False
    for r in sorted((r for r in rows if r.page in pages), key=lambda r: (r.page, -r.y)):
        text = re.sub(r"\s+", " ", r.full).strip()
        starts = eb.ITEM.match(text) or re.match(r"^(DIO [IVX]+\.|\d\. ?\d?\.? [A-ZČĆŠŽĐ]{3})", text)
        if not out or starts or r.bold != bold or re.match(r"^(Pravni izvori|Primjeri mogućih)", text):
            out.append(text)
        else:
            out[-1] = eb.join(out[-1], text, [])
        bold = r.bold
    return out


def annexes(name: str) -> list[dict]:
    """Annexes of a transcription: '@ Prilog I | title' opens one, every other line is a paragraph, a line starting with '+ ' a further line of it."""
    out: list[dict] = []
    for line in (HERE / "transcribed" / f"{JURISDICTION}-{name}.txt").read_text(encoding="utf8").splitlines():
        if not line.strip() or line.startswith(("#", "===")):
            continue
        if line.startswith("@ "):
            article, heading = line[2:].split(" | ")
            out.append({"article": article, "heading": heading, "paragraphs": []})
        elif line.startswith("+ "):
            out[-1]["paragraphs"][-1] += "\n" + line[2:]
        else:
            out[-1]["paragraphs"].append(line)
    return out


def with_numbers(rows: list) -> list:
    """3/09 draws some subjects as 'Tjelesna i' and, on the same line, '27. zdravstvena kultura' or '100.' with a number set left of the text:
    one row 'number, first text, rest'. A bold '(1) …' is text and not the title of its article."""
    out: list = []
    for r in rows:
        text = r.full
        found = re.match(r"^(\d{1,3}\.)(?: (.*))?$", text)
        last = out[-1] if out else None
        if found and last and last.page == r.page and abs(last.y - r.y) < 1 and 5 < last.x0 - r.x0 < 30 and not re.match(r"\d|-", last.full):
            r = zg.Row(r.page, last.x0, max(last.x1, r.x1), r.y, r.font, " ".join(filter(None, (last.full, found[2]))), found[1], r.x0)
            out.pop()
        elif r.bold and text.startswith("(1) "):
            r = zg.Row(r.page, r.x0, r.x1, r.y, "", r.text, r.label, r.label_x)
        out.append(r)
    return out


def base(slug: str, act: dict, rows: list, log: list[str]) -> list[dict]:
    """The act's articles; `rows` of its notes replaces single printed rows ("" drops one), each exactly once, then `fixes` in the text."""
    fixed, kept = [], []
    for r in rows:
        for old, new in act.get("rows", {}).get(r.page, ()):
            if r.full == old:
                label = re.match(r"^(\d{1,2}\.|-) (.*)$", new)
                r = zg.Row(r.page, r.x0, r.x1, r.y, r.font, label[2] if label else new, label[1] if label else "", r.label_x or (r.x0 if label else 0.0))
                fixed.append(old)
        if r.full:
            kept.append(r)
    wanted = [old for page in act.get("rows", {}).values() for old, _ in page]
    if sorted(fixed) != sorted(wanted):
        raise SystemExit(f"{slug}: row corrections not used once each: {set(wanted) ^ set(fixed) or 'repeated'}")
    if act.get("numbers_apart"):
        kept = with_numbers(kept)
    item, page = act["cut"]
    if "title_row" in act:
        at = next(i for i, r in enumerate(kept) if r.page == page and r.bold and r.full == act["title_row"])
        kept.insert(at, zg.Row(page, 0.0, 0.0, 0.0, "Bold", item, "", 0.0))
    articles = eb.assemble(eb.cut(kept, item, page), act, log)
    fixes = list(act.get("fixes", ()))
    for a in articles:
        if "part" in act and "part" not in a:
            a.update({"part": act["part"], "paragraphs": a.pop("paragraphs")})
        text = "¶".join(a["paragraphs"]).replace("¬", "")   # a soft hyphen of the setting
        if act.get("numbers_apart"):   # '1.1.Računalstvo' after an item
            text = re.sub(r" (\d{1,2}\.\d\.? ?[A-ZČĆŠŽĐ])", r"\n\1", text)
        for old, new in act.get("hyphens", {}).items():
            text = text.replace(old, new)
        for fix in [f for f in fixes if f[0] == a["article"]]:
            if text.count(fix[1]) != 1:
                raise SystemExit(f"{slug} {a['article']}: {fix[1]!r} found {text.count(fix[1])} times")
            text = text.replace(fix[1], fix[2])
            fixes.remove(fix)
        a["paragraphs"] = text.split("¶")
    if fixes:
        raise SystemExit(f"{slug}: no article for {fixes}")
    return articles


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("slugs", nargs="*", help="only these acts")
    parser.add_argument("--files", type=Path, help="folder with the files already downloaded (zzh-YYYY-N.pdf)")
    parser.add_argument("--log", action="store_true", help="print the joins and paragraph breaks")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        if args.slugs and slug not in args.slugs:
            continue
        folder, log = ROOT / "corpus" / JURISDICTION / slug, []
        raws = {n: read(n, folder, args.files) for n in act["issues"]}
        rows = issue_rows(act["issues"][0], raws[act["issues"][0]])
        articles = base(slug, act, rows, log)
        for a in articles:
            if zzh_reader.UNKNOWN in json.dumps(a, ensure_ascii=False):
                raise SystemExit(f"{slug} {a['article']}: a glyph with no label")
        numbers = [int(a["article"][4:]) for a in articles]
        if numbers != act["articles"]:
            raise SystemExit(f"{slug}: articles {numbers}")
        applied = []
        if len(act["issues"]) > 1:
            edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
            texts = {n: re.sub("[«»]", "", "\n".join(r.full for r in issue_rows(n, raws[n]))) for n in act["issues"][1:]}
            zs.check_inserted([e for e in edits if not e.get("relabel")], texts)
            applied = amend.apply(articles, edits)
        count = len(articles)
        if "program" in act:
            first, last, title = act["program"]
            text = program(rows, range(first, last + 1))
            articles.append({"article": "Prilog 1", "heading": title, "paragraphs": text[text.index("DIO I. - OPĆI DIO PROGRAMA"):]})
        if "annexes" in act:
            articles += annexes(act["annexes"])
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{GAZETTE} " + ", ".join(act["issues"]),
            "source_urls": [MINISTRY + ISSUES[n][2] for n in act["issues"] if ISSUES[n][2]] or [zp.ARCHIVE],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": count,
            **({"paragraphs_by_position": True} if act.get("by_position") else {}),
            "published": {"issue": act["issues"][0], "date": ISSUES[act["issues"][0]][0], "source": "the issue's masthead"},
            "source_files": {n: {"date": ISSUES[n][0], "pages": p, "sha256": ISSUES[n][1]} for n, p in zip(act["issues"], act["pages"])},
            "notes": act["notes"] + ([f"Edits applied: {'; '.join(applied)}."] if applied else []),
        }
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} entries, {len(applied)} edits")
        if args.log:
            print("\n".join(f"    {line}" for line in log))
    return 0


if __name__ == "__main__":
    sys.exit(main())
