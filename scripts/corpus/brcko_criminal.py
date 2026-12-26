#!/usr/bin/env python3
"""Ingests Brčko District's Krivični zakon and its law on children and juveniles in criminal proceedings (MH-2315).

  python3 scripts/corpus/brcko_criminal.py [--offline] [--only code|juveniles]

The Assembly's register of laws (skupstinabd.ba) holds both as PDFs with a text layer. The code is the consolidated text of
the Assembly's Legislative Commission (19/20) with 3/24 and 14/24 applied by amend.py from
scripts/corpus/amendments/brcko-krivicni-zakon-brcko-distrikta-bosne-i-hercegovine.json, every inserted text looked up in the
amending law's PDF. The juvenile law is 44/11, never amended. The build is procurement.py's (build_act).
Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

CODE = "Krivic--ni zakon Brc--ko Distrikta BiH"
JUVENILES = "Zakon o zas--titi i postupanju sa djecom i maloljetnicima u krivic--nom postupku"
# Lines of 19/20 where the article's number is printed "Člana N"
SUSPENDED = "Opoziv uslovne osude zbog neispunjenja izrečenih obaveza"
SUBTITLE = re.compile(r"(\d\.){2,3} [A-ZČĆŽŠĐ]|3\. Izvršenje zavodskih")
DELETED_208 = ("Članovi 208 (Iskorištavanje djeteta ili maloljetnika radi pornografije), 209 (Upoznavanje djeteta s "
               "pornografijom) i 210 (rodoskrvnuće) se brišu.")
SAME_LINE = {"179b": "Prisilni nestanak", "236a": "Zloupotreba u postupku javne nabavke",
             "237a": "Primanje i davanje mita u postupku stečaja"}   # printed without the word 'Član'
# Lines (their opening words) that the PDF breaks inside a sentence
JOINS = ["zatvora, može biti oslobođen izdržavanja kazne zatvora", "kaznit će se kaznom zatvora od jedne do deset godina.",
         "godine.", "objektima, transportnom sistemu", "kaznit će se kaznom zatvora od šest mjeseci do pet godina."]
JOINS_JUVENILES = ["23. godinom života."]
BELOW = {78: "Oduzimanje predmeta", 199: "Finansiranje terorističkih djelatnosti", 265: "Pranje novca"}


def replace_line(lines: list[str], old: str, new: list[str]) -> None:
    if lines.count(old) != 1:
        raise SystemExit(f"line {old!r} found {lines.count(old)} times")
    i = lines.index(old)
    lines[i:i + 1] = new


def join(lines: list[str], starts: list[str]) -> None:
    """Joins the lines that open with these words to the line above, whose sentence they continue."""
    for start in starts:
        found = [i for i, line in enumerate(lines) if line.startswith(start)]
        if len(found) != 1:
            raise SystemExit(f"line {start!r} found {len(found)} times")
        lines[found[0] - 1:found[0] + 1] = [lines[found[0] - 1] + " " + lines[found[0]]]


def read_code(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    replace_line(lines, "Člana 24", ["Član 24"])
    replace_line(lines, "Člana 95", ["Član 95"])
    replace_line(lines, SUSPENDED + " Člana 66", [SUSPENDED, "Član 66"])
    for number, title in SAME_LINE.items():
        replace_line(lines, f"{title} {number}", [title, f"Član {number}"])
    join(lines, JOINS)
    for number, title in BELOW.items():
        i = lines.index(f"Član {number}")
        if lines[i + 1] != title:
            raise SystemExit(f"čl. {number}: no title under the number: {lines[i + 1]!r}")
        lines[i], lines[i + 1] = lines[i + 1], lines[i]
    spaced = [i for i, line in enumerate(lines) if re.match(r"\( \d+\) ?", line)]
    for i in spaced:
        lines[i] = re.sub(r"^\( (\d+)\) ?", r"(\1) ", lines[i])
    return lines, [
        "Lines set right for the split: čl. 24, 66 and 95 are printed 'Člana N' (čl. 66 on the line of its title); čl. 78, 199 and "
        f"265 have their title under the number, not above it; {len(spaced)} paragraph numbers printed '( 1)'; čl. 179b, 236a and "
        "237a are printed as the title and the number on one line, without the word 'Član'; lines broken inside a sentence are joined "
        "in čl. 45 st. 1, 156 st. 3, 159 st. 1, 198 st. 4 and 202 st. 2."]


def read_juveniles(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines, split = [], 0
    for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)):
        parts = re.split(r"(?<=,) (?=(?:lj|nj|š)\) )", line)   # an item printed on the line of the item before it
        split += len(parts) - 1
        lines += parts
    join(lines, JOINS_JUVENILES)
    return lines, [f"Items lj), nj) and š), printed on the line of the item before them in čl. 12, 151 and 184, stand on lines of their "
                   f"own here ({split}×); čl. 14, broken inside its sentence, is joined."]


def fix_code(act: dict, articles: list[dict]) -> list[str]:
    a = next(a for a in articles if a["article"] == "čl. 302")
    a["paragraphs"] = a["paragraphs"][0].split("\n")
    if len(a["paragraphs"]) != 2 or "iz stava 1" not in a["paragraphs"][1]:
        raise SystemExit(f"čl. 302: {a['paragraphs']}")
    return ["The two paragraphs of čl. 302 are printed without numbers; the second cites the first as 'stav 1'. The second sentence of "
            "čl. 387 st. 2 ('Kaznom iz stava 2 …') stands on a line of its own without a number, though st. 3 and 4 count it as st. 3."]


def fix_juveniles(act: dict, articles: list[dict]) -> list[str]:
    """Moves the numbered titles the splitter leaves at the end of the article above them to the articles they head."""
    found, section = [], None
    for a in articles:
        if section and a["section"] == section[0]:   # no title the splitter knows since: the moved titles still hold
            a["section"] = " / ".join(section[1:])
        elif section:
            section = None
        lines = a["paragraphs"][-1].split("\n")
        titles = []
        while SUBTITLE.match(lines[-1]):
            titles.insert(0, lines.pop())
        if not titles:
            continue
        a["paragraphs"][-1] = "\n".join(lines)
        found += titles
        base = section[0] if section else a["section"]
        path = list(section[1:]) if section else [a["section"]]
        for title in titles:
            depth = title.split(" ")[0].count(".")
            path = path[:depth - 1] + [title]
        section = [base] + path
    if len(found) != 11:
        raise SystemExit(f"{act['slug']}: {len(found)} titles moved: {found}")
    return ["The numbered titles inside chapter V (" + "; ".join(repr(t) for t in found) + ") stand on lines the splitter reads "
            "into the article above; they are set as section titles of the articles they head."]


NOTES_CODE = [
    "Law of the Assembly of Brčko District BiH (10/03, in force 1 July 2003), amended by 6/05, 21/10, 9/13, 26/16, 13/17 and 50/18 "
    "(čl. 395 of the consolidated text gives the dates each entered into force). It defines the offences the District's courts "
    "try beside those of the Krivični zakon BiH, and the general part for them.",
    "Text: the consolidated text ('prečišćeni tekst') the Legislative Commission of the Assembly established on 25 February 2020 "
    "(broj 01-02-209-4/20), Službeni glasnik Brčko distrikta BiH 19/20; PDF with a text layer from the Assembly's register "
    "(skupstinabd.ba), read 2026-12-26.",
    "Not an official consolidated text as a whole: 19/20 with the Zakon o dopuni 3/24 (adopted 17 January 2024, broj 01-02-185/24; "
    "čl. 376b) and the Zakon o izmjenama i dopunama 14/24 (adopted 14 March 2024, broj 01-02-1452/24), applied here. "
    "14/24 is in force on the eighth day after publication (its čl. 42). The register's folder holds no later act. The District's "
    "gazette has no free act lists, so the days of publication were not found and an act the register lacks cannot be excluded.",
    "Deleted articles: 41a, 79 to 109 and 113 keep the consolidated text's printed note of their deletion ('Član 79 brisan …'; the "
    "note in čl. 41a says 'zkona'); chapter X has only such articles. 160, 204, 206 and 208 to 210, deleted by 14/24, keep their "
    "title without text ('repealed').",
    "14/24 čl. 1, 24, 26: the new definition of the child (čl. 2 st. 13: under 18) replaces the old one (under 14), and the "
    "definition of the juvenile (st. 14) is replaced by one of the younger adult. čl. 10, 14, 167 and 202 still say 'maloljetnik', "
    "which čl. 2 no longer defines: 14/24 does not touch those words. In čl. 207a st. 2 and 5 the deletion of 'i 2' leaves 'stavova 1' "
    "(in st. 5 the words stand twice; both were deleted). The new title of čl. 9 ends with a full stop.",
    "As published: čl. 394 cites 'člana 391 (Prestanak važenja bivšeg zakona)', which is čl. 393 of the consolidated text; čl. 125a "
    "st. 5 cites the register 'iz stava 1', which st. 4 sets up; čl. 339 st. 2 'kazna zatvora pet godina zatvora'.",
]

NOTES_JUVENILES = [
    "Law of the Assembly of Brčko District BiH, adopted on 10 November 2011 (Broj: 01-02-479/11), Službeni glasnik Brčko distrikta "
    "BiH 44/11. In force on the eighth day after publication and applied one year after that (čl. 201). The District's gazette has "
    "no free act lists, so the day of publication was not found.",
    "The text is the law as published in 44/11; no amending law was found. The Assembly's register (skupstinabd.ba, read 2026-12-26) "
    "holds only 44/11 in the law's folder.",
    "Compared word by word with the copy on the courts' portal (portalfo1.pravosudje.ba, vijest/download/22227): the same words.",
]

ACT_CODE = {
    "jurisdiction": "brcko",
    "slug": "krivicni-zakon-brcko-distrikta-bosne-i-hercegovine",
    "title": "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    "gazette": "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
    "url": brcko_url(CODE, "05B19-20 Krivic--ni zakon -precisceni tekst.pdf"),
    "read": read_code,
    "start": "KRIVIČNI ZAKON",
    "end": None,
    "layout": {"title_above": True},
    "fix": fix_code,
    "repealed": {
        "čl. 160": {"by": "14/24 čl. 8", "footnote": "Član 160 se briše."},
        "čl. 204": {"by": "14/24 čl. 21", "footnote": "Član 204 se briše."},
        "čl. 206": {"by": "14/24 čl. 23", "footnote": "Član 206 se briše."},
        **{f"čl. {n}": {"by": "14/24 čl. 27", "footnote": DELETED_208} for n in (208, 209, 210)}},
    "amendments": [
        {"act": "3/24", "file": "3-24.pdf", "url": brcko_url(CODE, "06B3-24  Zakon o dopuni Krivic+nog zakona.pdf")},
        {"act": "14/24", "file": "14-24.pdf",
         "url": brcko_url(CODE, "07B14-24 Zakon o izmjenama i dopunama Krivic--nog zakona BD BiH.pdf")},
    ],
    "also": [brcko_page(CODE)],
    "notes": NOTES_CODE,
}

ACT_JUVENILES = {
    "jurisdiction": "brcko",
    "slug": "zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku-brcko-distrikta-bosne-i-hercegovine",
    "title": "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    "gazette": "Službeni glasnik Brčko distrikta BiH 44/11",
    "url": brcko_url(JUVENILES, "000 44-11 Zakon o zas--titi i postupanju sa djecom i maloljetnicima u krivic--nom postupku.pdf"),
    "read": read_juveniles,
    "start": "Na osnovu",
    "end": "Broj: 01-02-479",
    "fix": fix_juveniles,
    "amendments": [],
    "also": [brcko_page(JUVENILES)],
    "consolidated": True,
    "consolidation": {
        "status": "as_published", "by": "Assembly of Brčko District BiH",
        "by_bs": "Skupština Brčko distrikta BiH",
        "evidence": "The text is the law as published in 44/11; no amending law was found."},
    "notes": NOTES_JUVENILES,
}
ACTS = {"code": ACT_CODE, "juveniles": ACT_JUVENILES}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
