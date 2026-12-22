#!/usr/bin/env python3
"""Ingests the state laws on border control, the Border Police, residence and aliens (MH-878).

  python3 scripts/corpus/state_border_residence.py [--offline] [KEY …]        KEY: kontrola, policija, prebivaliste, stranci

- kontrola: Zakon o graničnoj kontroli (7/25), the act page of Službeni glasnik BiH;
- policija: Zakon o Graničnoj policiji BiH (50/04, 27/07, 59/09), the Parliamentary Assembly's unofficial consolidated text;
- prebivaliste: Zakon o prebivalištu i boravištu državljana BiH (32/01), IDDEEA's PDF, with 56/08 and 58/15 applied by
  amend.py (scripts/corpus/amendments/state-<slug>.json);
- stranci: Zakon o strancima (88/15, 34/21, 63/23), the Parliamentary Assembly's unofficial consolidated text.

The build is procurement.py's (build_act); the notes are in state_border_residence_notes.py. Python 3 standard library
and the vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import state_border_residence_notes as notes  # noqa: E402
import struck_text  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
PARLIAMENT = "https://www.parlament.ba/law/"
IDDEEA = "https://www.iddeea.gov.ba/wp-content/uploads/WEB/ZAKONODAVSTVO/ZAKONI/3/"
PROSECUTOR = "https://www.tuzilastvobih.gov.ba/files/docs/"
LISTS = "act list of Službeni glasnik BiH {} on sluzbenilist.ba (gazette_toc.py, MH-878)"
REFERENCE = re.compile(r"\([^\d)]|\(\d+\)(, \(\d| i \(\d)|\d+\., \d")   # a cited title or a list of numbers, never a new line
NEW_LINE = re.compile(r"\(\d+\)|\d+[a-z]?[.)] |[a-zčćđšž]{1,2}\) |[-–•] ")

MIDDLE = re.compile(r"\(\d+\)(,| i \(| ovog )|bb\) i |bb\) ovog |l\) i m\) ")   # in the aliens law: a reference the page breaks


def join_lines(act: dict, articles: list[dict]) -> list[str]:
    """Joins a line the page breaks inside a sentence: it starts no list item and is lower-case, a reference's
    middle, or named by the act."""
    joins = []
    named = act.get("joins", [])
    for a in articles:
        out: list[str] = []
        for text in a["paragraphs"]:
            lines = text.split("\n")
            kept: list[str] = []
            for line in lines:
                above = kept[-1] if kept else out[-1] if out else ""
                hit = above and (REFERENCE.match(line) or not NEW_LINE.match(line)) and (
                    line[0].islower() or REFERENCE.match(line) or any(above.endswith(x) and line.startswith(y) for x, y in named))
                if hit:
                    joins.append(f"{a['article']} {above[-20:]!r} + {line[:20]!r}")
                    if kept:
                        kept[-1] += " " + line
                    else:
                        out[-1] += " " + line
                else:
                    kept.append(line)
            if kept:
                out.append("\n".join(kept))
        a["paragraphs"] = out
    return [f"Lines the page breaks inside a sentence joined ({len(joins)}×): " + "; ".join(joins) + "."] if joins else []


def with_headings(act: dict, articles: list[dict]) -> list[str]:
    """The Border Police law prints each article's title without parentheses, as the first line of its text."""
    for a in articles:
        if a["paragraphs"] == ["(brisano)"]:
            continue
        title, *rest = a["paragraphs"][0].split("\n")
        if title.startswith("(") or title.endswith((".", ":")):
            raise SystemExit(f"{act['slug']}: {a['article']} has no title line: {title[:60]!r}")
        a["heading"] = title
        a["paragraphs"] = (["\n".join(rest)] if rest else []) + a.pop("paragraphs")[1:]
    return ["The titles of the articles, printed without parentheses, are kept as headings."] + join_lines(act, articles)


def with_deleted(deleted: dict):
    """Reads the consolidated PDF and puts '(brisano)' entries where it leaves a deleted article out."""
    def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
        path = procurement.folder(act) / "raw" / "source.pdf"
        if not offline:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(labour_bylaws.fetch(act["url"]))
        out = []
        for line in labour_bylaws.text_lines(act, path.read_bytes()):
            for number, before in deleted.items():
                if line == before:
                    out += [f"Član {number}.", "(brisano)"]
            out.append(line)
        return out, []
    return read


PDF_SLIPS = [("takvih poslovaili", "takvih poslova ili"),        # čl. 78 tač. d)
             ("(7) Zahtjev Zahtjev za", "(7) Zahtjev za")]      # čl. 84; 63/23 prints the word once


def without_struck(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """Reads the consolidated PDF without the words it prints struck through (the words 34/21 and 63/23 delete)."""
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(act["url"]))
    lines = struck_text.without_struck(struck_text.struck_lines(path.read_bytes()))
    out: list[str] = []
    for line in lines:
        line = re.sub(r" (?=[,;.](?: |$))", "", line)
        for printed, meant in PDF_SLIPS:
            line = line.replace(printed, meant)
        if MIDDLE.match(line):   # "… člana 19. (Opći uslovi za ulazak) st." / "(1), (3), (5) i (6) ovog zakona"
            out[-1] += " " + line
        else:
            out.append(line)
    return out, []


CONSOLIDATION = {
    "status": "unofficial",
    "by": "Parliamentary Assembly of BiH",
    "by_bs": "Parlamentarna skupština BiH",
}

ACTS = {
    "kontrola": {
        "jurisdiction": "state",
        "slug": "zakon-o-granicnoj-kontroli",
        "title": "Zakon o graničnoj kontroli",
        "gazette": "Službeni glasnik BiH 7/25",
        "url": GAZETTE + "Xj3WJohz4nh78h77Vs38U=",
        "published": {"issue": "7/25", "date": "2025-02-14", "source": LISTS.format("7/25")},
        "consolidated": False,
        "start": "Poglavlje I. Opće odredbe",
        "end_line": "Broj 01,02-02-1-2546/24",
        "fix": join_lines,
        "amendments": [],
        "notes": notes.KONTROLA,
    },
    "policija": {
        "jurisdiction": "state",
        "slug": "zakon-o-granicnoj-policiji-bosne-i-hercegovine",
        "title": "Zakon o Graničnoj policiji Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 50/04, 27/07, 59/09",
        "url": PARLIAMENT + "DownloadDocument?lawDocumentId=afdb46f7-8970-4a0a-b9e5-1bfadc29413c&langTag=bs",
        "published": {"issue": "50/04", "date": "2004-11-09", "source": LISTS.format("50/04")},
        "consolidated": True,
        "read": with_deleted({"17": "IV – SARADNJA", "23": "Član 23a."}),
        "start": "I - OPĆE ODREDBE",
        "end_line": "*",
        "joins": [("tekstu:", "Ministarstvo)"), ("zaposlenika u", "GPBiH"), ("poteškoće za", "GPBiH,"),
                  ("dužnosti GPBiH,", "GPBiH može"), ("načelnika", "GPBiH, nastavlja")],
        "fix": with_headings,
        "amendments": [],
        "also": [PARLIAMENT + "LawDetails?lawId=1181",
                 PROSECUTOR + "zakoni/dgs/Zakon_o_Drzavnoj_granicnoj_sluzbi_DGS_50_04_bos.pdf",
                 PROSECUTOR + "zakoni/dgs/Zakon_o_Drzavnoj_granicnoj_sluzbi_izmjene_27_07_bos1.pdf",
                 PROSECUTOR + "Zakon_o_Granicnoj_policiji_BiH_izmjene_i_dopune_59_09_bos.pdf"],
        "consolidation": {**CONSOLIDATION, "label": "Neslužbeni prečišćeni tekst (april 2021.)",
                          "evidence": "an unofficial text for internal use"},
        "notes": notes.POLICIJA,
    },
    "prebivaliste": {
        "jurisdiction": "state",
        "slug": "zakon-o-prebivalistu-i-boravistu-drzavljana-bosne-i-hercegovine",
        "title": "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 32/01, 56/08, 58/15",
        "url": IDDEEA + "zakon_o_prebivalistu_i_boravistu_drzavljana_bosne_i_hercegovine_32_01_bos.pdf",
        "published": {"issue": "32/01", "date": "2001-12-28", "source": LISTS.format("32/01")},
        "consolidated": False,
        "start": "Poglavlje I - OPŠTE ODREDBE",
        "end_line": "PS BiH broj 67/01 25.oktobra 2001. godine, Sarajevo",
        "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d+\. \S")},
        "amendments": [
            {"act": "56/08", "file": "56-08.pdf",
             "url": IDDEEA + "zakon_o_izmjenama_i_dopunama_zakona_o_prebivalistu_i_boravistu_drzavljana_bih_56_08_bos.pdf"},
            {"act": "58/15", "file": "58-15.html", "url": GAZETTE + "WOEzlrIHjn4="}],
        "also": ["https://www.iddeea.gov.ba/bs/zakoni-vezani-za-rad-agencije/"],
        "paragraphs_by_position": True,
        "notes": notes.PREBIVALISTE,
    },
    "stranci": {
        "jurisdiction": "state",
        "slug": "zakon-o-strancima",
        "title": "Zakon o strancima",
        "gazette": "Službeni glasnik BiH 88/15, 34/21, 63/23",
        "url": PARLIAMENT + "DownloadDocument?lawDocumentId=7ba8788c-a9c6-4356-a126-04713c8691c7&langTag=bs",
        "published": {"issue": "88/15", "date": "2015-11-17", "source": LISTS.format("88/15")},
        "consolidated": True,
        "read": without_struck,
        "start": "POGLAVLJE I. OPĆE ODREDBE",
        "end_line": "*",
        "joins": [("(Odjeljak B.", "Zaštita stranaca"), ("Poglavlja VII.", "Međunarodna")],
        "fix": join_lines,
        "amendments": [],
        "also": [PARLIAMENT + "LawDetails?lawId=1210", GAZETTE + "3aua6XIxtBk=", GAZETTE + "7PdCuohz4nh78h77zwDqg=",
                 GAZETTE + "0SqRdMx8RS0="],
        "consolidation": {**CONSOLIDATION, "label": "Neslužbeni prečišćeni tekst (novembar 2023.)",
                          "evidence": "an unofficial text for internal use"},
        "notes": notes.STRANCI,
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("keys", nargs="*", metavar="KEY", help="default: all")
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.keys or ACTS:
        act = ACTS[key]
        procurement.build_act(act, args.offline)
        path = procurement.folder(act) / "meta.json"
        meta = json.loads(path.read_text(encoding="utf8"))
        for k in ("consolidation", "paragraphs_by_position"):
            if act.get(k):
                meta[k] = act[k]
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
