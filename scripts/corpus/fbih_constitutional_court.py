#!/usr/bin/env python3
"""Ingests the FBiH Zakon o postupku pred Ustavnim sudom Federacije BiH (Službene novine FBiH 6/95, 37/03) (MH-1723).

  python3 scripts/corpus/fbih_constitutional_court.py [--offline]

Both texts are the Constitutional Court of FBiH's own copies in Serbian (Cyrillic), read in the Internet Archive; the amending law was
found in no other copy. The base text is compared word by word with the Court's Bosnian page (`compare`). The build is
procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import difflib
import html
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import cyrillic  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

SITE = "http://www.ustavnisudfbih.ba"
BASE = f"https://web.archive.org/web/20181222152938id_/{SITE}:80/sr/dokumenti/zakon_o_postupku.pdf"
AMENDING = f"https://web.archive.org/web/20181222152858id_/{SITE}:80/sr/dokumenti/zakon_o_izmjenama_zakona_o_postupku.pdf"
BOSNIAN = f"https://web.archive.org/web/20040715194416id_/{SITE}:80/bos/osnov/zakon.html"
LATIN_A = re.compile(r"A(?=[а-яђјљњћџА-ЯЂЈЉЊЋЏ])|(?<=[а-яђјљњћџА-ЯЂЈЉЊЋЏ])A")
SPACES = [("која јепредмет", "која је предмет"), ("кантона,односно општине", "кантона, односно општине")]

NOTES = [
    "Law of the Constituent Assembly of the Federation of BiH of 19. 9. 1995, promulgated on 14. 10. 1995 (No. US-01-467/95), Službene novine "
    "Federacije BiH 6/95. The day of publication was not found (the free act lists start in 1996), so no date of entry into force is given (čl. 52: "
    "the eighth day from publication). Amended once: 37/03 (31. 7. 2003), in force the day after publication (its čl. 14).",
    "Text: the Constitutional Court of FBiH's own copies of 6/95 and of 37/03 in Serbian (Cyrillic), Internet Archive's copies of 22. 12. 2018; not "
    "gazette pages. The gazette pages were not read. The Court's Bosnian page of 6/95 (15. 7. 2004) was compared word by word: the same provisions; "
    "the differences are of language only ('osigurava' for 'obezbjeđuje', 'osoba' for 'lice', 'tijelo' for 'organ'). No Bosnian copy of "
    "37/03 was found, so the whole act is kept in Cyrillic; its title here is the gazette's Latin one.",
    "The capital 'A' the copies type in Latin letters inside Cyrillic words ('ЗAКОН', 'Aко') is read as Cyrillic; 'IV.A.18' is kept. Two missing "
    "spaces put in ('која јепредмет', čl. 22; 'кантона,односно', čl. 30). Kept as printed: 'Станке' and 'захјев' (čl. 33), 'одучено' (čl. 50).",
    "37/03 čl. 5 (čl. 43): 'у шестом реду, иза ријечи ''интереса'' ставља се тачка, а остали дио текста брише се'. The word stands four times in čl. 43. "
    "The line numbers of 37/03 (čl. 1, 7, 8) fit a gazette column of 56 to 59 letters, where line 6 has 'постојања виталних интереса, друге податке': "
    "the text is cut there, so the signature and the seal of the applicant are no longer asked for. The gazette page was not seen.",
    "37/03 čl. 8 (čl. 46): 'у трећем и четвртом реду ријеч ''Предсједник'' замјењује се ријечима: ''један од потпредсједника'''. Read as a slip for "
    "'Потпредсједник': that word stands in lines 3 and 4 of a column of that width and čl. 7 changes it so in čl. 45. Taken literally, the President of the "
    "Federation would not be a party to the proceedings for their own removal.",
    "37/03 čl. 1 says that 'и српског језика' replaces the full stop of čl. 4 st. 2; the full stop is kept at the end of the sentence. 37/03 čl. 2 quotes 'виталног "
    "интереса' where čl. 9 has 'виталних интереса'. 37/03 čl. 11 leaves the quotation of čl. 49 open.",
    "References left behind by later changes of the Constitution, kept as printed: čl. 35 and 39 cite čl. IV.C.10 (3) for constitutional questions "
    "referred by courts, which is st. 4 today (st. 3 is now the protection of local self-government; the Constitution's own čl. IV.C.11 to 13 "
    "have the same old number); čl. 42a and 42b cite Amendment XL (čl. IV.A.18a), which Amendment CXIX (79/22) deleted, its content now in čl. IV.A.18 "
    "(Amendment CXVIII). čl. 36 and 39 name the Human Rights Court, which čl. IV.C.10 no longer names.",
    "Amendment check: act lists of Službene novine FBiH 1996-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, 'USTAVNIM SUDOM', 'USTAVNOM SUDU', "
    "read 2026-12-25): 37/03 is the only amending act; the Court itself cites the law as '6/95 i 37/03' in 20/26 (13. 3. 2026). Issues 2012/072, 2018/090, "
    "2019/059, 061, 2022/004, 005 were not conclusive.",
    "Paragraphs are not numbered and are cited by position ('става 1. овог члана').",
]


def clean(lines: list[str]) -> list[str]:
    out = []
    for line in lines:
        line = LATIN_A.sub("А", line)
        for old, new in SPACES:
            line = line.replace(old, new)
        out.append(line)
    return out


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    return clean(labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))), []


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-postupku-pred-ustavnim-sudom-federacije-bosne-i-hercegovine",
    "title": "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 6/95, 37/03",
    "url": BASE,
    "urls": [f"{SITE}/sr/dokumenti/zakon_o_postupku.pdf", BASE],
    "also": [BOSNIAN],
    "read": read,
    "start": "I - ОПШТЕ ОДРЕДБЕ",
    "end_line": "Предсједавајући Уставотворном скупштином,",
    "layout": {"line_paragraphs": True},
    "amendments": [{"act": "37/03", "url": AMENDING, "file": "37-03.pdf"}],
    "notes": NOTES,
}


def compare(articles: list[str]) -> None:
    """Prints where the base text, in Latin letters, and the Court's Bosnian page differ (a reader judges the list)."""
    page = labour_bylaws.fetch(BOSNIAN).decode("cp1250")
    page = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", page)))
    page = page[page.index("I - OPĆE"):page.index("Predsjedavajući Ustavotvornom")]
    left, right = " ".join(cyrillic.read(a) for a in articles).split(), page.split()
    for tag, a, b, c, d in difflib.SequenceMatcher(None, left, right, autojunk=False).get_opcodes():
        if tag != "equal":
            print(" ".join(left[a:b]), "|", " ".join(right[c:d]))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="only list the differences from the Court's Bosnian page")
    args = parser.parse_args()
    if args.compare:
        lines = read(ACT, args.offline)[0]
        compare(lines[lines.index(ACT["start"]):lines.index(ACT["end_line"])])
        return 0
    reader = procurement.reader
    procurement.reader = lambda act: (lambda raw: clean(reader(act)(raw)))   # the amending law's Latin 'A' too
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
