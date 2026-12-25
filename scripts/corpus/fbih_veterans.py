#!/usr/bin/env python3
"""Ingests the FBiH law on the rights of veterans and members of their families, 33/04 to 6/26 (MH-1589).

  python3 scripts/corpus/fbih_veterans.py [--offline]

The base text is the federal veterans' ministry's copy of 33/04 (text layer), corrected to the gazette pages, which are
scans the ministry also publishes. The amending acts are applied from the edit list in amendments/; those with a readable
copy (70/07, 9/10, 90/17, 6/26) are checked against it, the others (56/05, both laws of 29/22, 60/24) against a
transcription of the gazette scan in transcribed/. The files come from the Internet Archive's copies of fmbi.gov.ba (6/26:
the Parliament's own file). Python 3 standard library only.
"""
import argparse
import html
import json
import re
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

SLUG = "zakon-o-pravima-branilaca-i-clanova-njihovih-porodica"
KEY = f"fbih-{SLUG}"


def archived(stamp: str, path: str) -> str:
    return f"https://web.archive.org/web/{stamp}id_/https://fmbi.gov.ba/wp-content/uploads/{path}"


BASE = archived("20220104162945", "2004/06/ZAKON-O-PRAVIMA-BRANILACA-1.pdf")
SCANS = [
    archived("20240714092316", "2024/02/1.osnovni-tekst-Zakon-o-pravima-branilaca-i-cl.nj_.porodica-Sl.novine-FBiH-broj-33-iz-2004.pdf"),
    archived("20240714092750", "2024/02/3.Zakon-o-izmj.i-dop.-Zakona-o-pr.-br.-i-cl.nj_.porodica-Sl.nov_.FBiH-broj-70-iz-2007.pdf"),
    archived("20240716155349", "2024/02/5.Zakon-o-izmjenama-i-dop.-Zakona-o-pr.br_.i-cl.nj_.porodica-Sl.nov_.FBiH-broj-9-iz-2010.pdf"),
    archived("20240715222642", "2024/02/4.Zakon-o-izmj.-i-dop.-Zakona-o-pr.br_.-i-cl.-nj.porodica-Sl.novIne-FBiH-broj-90-iz-2017.pdf"),
    archived("20260515141403", "2024/02/6.Zakon-o-izmjeni-Zakona-o-pravima-branilaca-i-cl.nj_.porodica-Sl.novine-FBiH-broj-29-iz-2022.-2.pdf"),
]
AMENDMENTS = [
    {"act": "56/05", "file": "56-05.pdf", "scan": True,
     "url": archived("20240715172036", "2024/02/2.Ispravak-teksta-Zakona-o-pr.branilaca-i-cl.nj_.porodica-Sl.novine-FBiH-broj-56-iz-2005.pdf")},
    {"act": "70/07", "file": "70-07.pdf", "letters": {"Ď": "đ"}, "words": {"stižu pravo": "stiču pravo"},
     "url": archived("20220104162717", "2007/07/Izmjene-zakona-o-pravima-branilaca-2007.pdf")},
    {"act": "9/10", "file": "9-10.pdf", "letters": {"Ď": "đ", "~": "č", "|": "đ", "^": "Č"},
     "url": archived("20220104162548", "2010/02/Izmjene-zakona-2010.pdf")},
    {"act": "90/17", "file": "90-17.docx",
     "url": archived("20260124062215", "2020/04/Zakon-o-izmjenama-i-dopunama-zakona-o-pravima-branilaca-i-%C4%8Dlanova-njihovih-porodica.docx")},
    {"act": "29/22", "file": "29-22.pdf", "scan": True,
     "url": archived("20240714211601", "2024/02/5.Zakon-o-izmj.-i-dop.Zakona-o-pr.br_.i-cl.nj_.porodica-Sl.nov_.FBiH-broj-29-iz-2022-1.pdf")},
    {"act": "60/24", "file": "60-24.pdf", "scan": True,
     "url": archived("20250402120035", "2024/09/Zakon-o-izmjenama-Zakona-o-pr.-br.-i-clanovima-njihovih-porodica-60-24.pdf")},
    {"act": "6/26", "file": "6-26.pdf",
     "url": "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2026/Zakon%20PRAVA%20BRANILACA%20I%20NJIH_PORODICA%20-%20BOS.pdf"},
]
# The copy's letters its font maps wrongly, and its typography where the gazette prints otherwise.
LETTERS = str.maketrans("ĉĈţŢĊ«»", "čČžŽđ\"\"")
# (old, new, count): words the copy changed against the gazette page.
TO_GAZETTE = [
    ("u daljnjem tekstu", "u daljem tekstu", 5),
    ("branilačkoinvalidske zaštite", "branilačko-invalidske zaštite", 1),
    ("uđbenike", "udbenike", 1),
]
# Titles the copy breaks over two lines.
TITLES = ("NESTALOG", "PROVOĐENJEM OVOG ZAKONA", "POTREBNIH ZA")
GROUPS = ["II|100", "III|90", "IV|80", "V|70", "VI|60", "VII|50", "VIII|40", "IX|30", "X|20"]
ARTICLE_10 = ("Prema procentu invaliditeta ratni vojni invalidi razvrstavaju se u deset grupa invaliditeta i to:\n"
              "I grupa - invalidi sa 100% invaliditeta I. stupnja, kojima je za redovan život potrebna njega i pomoć od druge osobe;\n"
              + "\n".join("{} grupa - invalidi sa {}% invaliditeta".format(*g.split("|")) + (";" if g != "X|20" else ".") for g in GROUPS))
RATES = [("I", 100), ("II", 73), ("III", 55), ("IV", 43), ("V", 32), ("VI", 18), ("VII", 13), ("VIII", 7), ("IX", 6), ("X", 5)]
REPEAL_90 = {"čl. 8a": ("90/17 čl. 3", "Član 8a. briše se."), "čl. 19a": ("90/17 čl. 5", "Član 19a. briše se.")}
NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 33/04 (19. 6. 2004, pp. 1171-1179, Bosnian text), in "
    "force on 20. 6. 2004 (čl. 70), with every later change: the correction 56/05 (21. 9. 2005) and the amending laws 70/07 (1. 10. 2007), "
    "9/10 (26. 2. 2010), 90/17 (22. 11. 2017), two laws in 29/22 (14. 4. 2022: act 608 with 19 articles, act 611 for čl. 14), 60/24 (2. 8. 2024, "
    "applied from 1. 7. 2024) and 6/26 (24. 1. 2026, applied from 1. 1. 2026). MH-1589.",
    "Act lists of Službene novine FBiH 2004 to 100/26 read on 2026-12-24 (gazette_toc.py): no other act amends or repeals the law, and "
    "no judgment of the Constitutional Court of the Federation on it is listed by title.",
    "Base text: the federal veterans' ministry's copy (fmbi.gov.ba, ZAKON-O-PRAVIMA-BRANILACA-1.pdf, Internet Archive). It holds the law as "
    "published in 2004, with none of the later changes. It was compared with the gazette scans and the gazette's words are kept: 'u daljem tekstu' "
    "(copy 'u daljnjem tekstu'), 'branilačko-invalidske' (čl. 1), the table of čl. 10 ('I. stupnja', 'od druge osobe'), quotation marks and hyphens "
    "in titles. Copy and gazette both print, and the text keeps: 'sljedi' (čl. 16, 21, 29), 'okolostima' (čl. 35), 'protivpravani' (čl. 56), 'u Bosni "
    "Hercegovini' (čl. 62), 'nestalih branioca' (čl. 64).",
    "Čl. 10 and 12 print the groups as tables; each row is a line here. In čl. 57 the sentence 'Koeficijent se izračunava …' belongs to the "
    "old st. 4 in the gazette (the copy starts a paragraph with it), so 70/07 čl. 14 deletes exactly the three paragraphs after st. 3.",
    "56/05, both laws of 29/22 and 60/24 are scans without text and are transcribed in scripts/corpus/transcribed/; the readable copies of 70/07, 9/10 "
    "and 90/17 were compared with the scans of their pages. In 70/07 čl. 10 the copy's 'stižu pravo' is 'stiču pravo' in the gazette. 6/26 was read in the text "
    "the Parliament publishes as adopted; its gazette page was not read, only its entry in the act list ('Ukaz o proglašenju').",
    "Paragraphs are not numbered in the law and are cited by position. The amending laws print '(2)', '(3)', '(5)' before some new paragraphs of čl. 12, 21, 22 "
    "and 57, whose other paragraphs carry no number; those labels are left out. Čl. 21a, 28 and 28a are numbered throughout and keep theirs.",
    "Deleted articles: čl. 7 (29/22) and čl. 8a and 19a, the income census 9/10 inserted and 90/17 deleted, are kept empty. Čl. 30 and 55b still "
    "refer to čl. 7.",
    "References the amendments left behind: čl. 32 st. 3 and čl. 35 st. 2 name 'član 3. stav 5.' (56/05) for the peacetime military invalid, "
    "who is in st. 6 since 90/17 (st. 5 is now a rule for the medical commission); čl. 46 names 'član 21. st. 5. i 6.' and čl. 21 st. 6 names 'st. 5. i 6. "
    "ovog člana' for the paragraphs that are st. 4 and 5 since 90/17 čl. 6.",
    "Changes whose directive does not fit the text to the letter: 29/22 čl. 9 replaces 'prethodnog stava' in čl. 21b by 'u smislu člana 21a. ovog zakona', "
    "though the text already says 'u smislu' before it; the words are put in once. It also replaces 'tri' by 'jedna', which gives 'najmanje jedna godine'. "
    "70/07 čl. 16 adds words after 'Zakona' in čl. 60 st. 3 with no conjunction. 90/17 čl. 10 prints a full stop after the words "
    "added inside the sentence of čl. 44; it is left out. 29/22 čl. 12 deletes 'demobiliziranog branioca i djeci demobiliziranih branilaca' in čl. 27 st. 3 and leaves the "
    "comma before it. 29/22 čl. 5 prints 'nakom'. 6/26 čl. 2 adds a full stop that closes čl. 31a.",
    "Own rules of the amending laws not part of this text: 70/07 čl. 18 (čl. 21 st. 4 to 7, 21a to 21c, 22 st. 7, 31a, 31b, 57 st. 3 and 57a apply from 1. 1. 2008), "
    "9/10 čl. 6 (census, spent), 60/24 čl. 3 and 6/26 čl. 4 (application dates above).",
    "The base of the benefits (čl. 12 st. 2, 910,00 KM from 15. 4. 2022) is adjusted by decisions of the Government of the Federation (čl. 57 st. 3); the amount in force "
    "is in those decisions, not here.",
    "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-8/13 of 1. 10. 2013 (95/13) reviewed čl. 1 of an "
    "amending law and čl. 43 and 45; 90/17 has since replaced both articles and deleted the income census (čl. "
    "8a, 19a), so no provision changed. The judgment itself was not read; it is known from the Court's own list "
    "of judgments not carried out (letter S-16-1/20 of 25. 2. 2020, parlamentfbih.gov.ba, "
    "'odg_aner_5_sjednica.pdf').",
]
ACT = {
    "slug": SLUG, "jurisdiction": "fbih", "rank": "law",
    "title": "Zakon o pravima branilaca i članova njihovih porodica",
    "gazette": "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26",
    "url": BASE, "urls": [BASE, SCANS[0]], "file": "source.pdf", "also": SCANS[1:],
    "start": "ZAKON", "layout": {"line_paragraphs": True}, "notes": NOTES, "amendments": AMENDMENTS,
    "published": {"issue": "33/04", "date": "2004-06-19", "source": "the gazette page itself (Broj 33, Subota, 19. 6. 2004.)"},
    "repealed": ["čl. 7", *REPEAL_90],
}


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = [line.translate(LETTERS) for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))]
    end = next(i for i, line in enumerate(lines) if line.startswith("Ovaj Zakon stupa na snagu narednog dana"))
    out: list[str] = []
    for line in lines[:end + 1]:
        line = re.sub(r"^([IVX]+) ?– ?(?=[A-ZČĆŽŠĐ])", r"\1 - ", line).replace(" – ", " - ")
        if out and re.match(r"[IVX]+ - ", out[-1]) and out[-1].endswith(TITLES):
            out[-1] += " " + line
        else:
            out.append(line)
    text = "\n".join(out)
    for old, new, count in TO_GAZETTE:
        if text.count(old) != count:
            raise SystemExit(f"{old!r} found {text.count(old)} times, not {count}")
        text = text.replace(old, new)
    # The table of čl. 12: its rows would be read as titles of divisions, so they are checked here and set in fix().
    table = re.search(r"\nGrupa Procent \(%\)\n(.*?)(?=\n2\. Dodatak za njegu)", text, re.S)
    printed = re.findall(r"([IVX]+)\. (\d+) ?%", table.group(1))
    if printed != [(g, str(p)) for g, p in RATES]:
        raise SystemExit(f"čl. 12: {printed}")
    return (text[:table.start()] + "\n(tabela)." + text[table.end():]).split("\n"), []


def fix(act: dict, articles: list[dict]) -> list[str]:
    by_id = {a["article"]: a for a in articles}
    ten, twelve, fifty7 = (by_id[k]["paragraphs"] for k in ("čl. 10", "čl. 12", "čl. 57"))
    if len(re.findall(r"grupa - invalidi", "\n".join(ten))) != 10 or twelve[3:] != ["(tabela)."] or not twelve[2].endswith("i iznosi:"):
        raise SystemExit("čl. 10 or 12 is not as read")
    by_id["čl. 10"]["paragraphs"] = [ARTICLE_10]
    by_id["čl. 12"]["paragraphs"] = twelve[:2] + ["\n".join([twelve[2], "Grupa | Procent (%)"] + [f"{g}. | {p}%" for g, p in RATES])]
    i = next(k for k, p in enumerate(fifty7) if p.startswith("Koeficijent se izračunava"))
    fifty7[i - 1] += " " + fifty7.pop(i)
    return []


def docx_text(path: Path) -> str:
    xml = zipfile.ZipFile(path).read("word/document.xml").decode("utf8")
    return html.unescape(re.sub(r"<[^>]+>", "", re.sub(r"</w:p>|<w:br[^>]*/>", "\n", xml)))


def amending_text(amendment: dict) -> str:
    if amendment.get("scan"):
        return (HERE / "transcribed" / f"{KEY}-{amendment['act'].replace('/', '-')}.txt").read_text(encoding="utf8")
    path = labour_bylaws.folder(ACT) / "raw" / amendment["file"]
    text = docx_text(path) if path.suffix == ".docx" else "\n".join(labour_bylaws.text_lines(ACT, path.read_bytes()))
    for old, new in {**amendment.get("letters", {}), **amendment.get("words", {})}.items():
        text = text.replace(old, new)
    return text


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read raw/ instead of downloading")
    offline = parser.parse_args().offline
    folder = labour_bylaws.folder(ACT)
    if not offline:
        (folder / "raw").mkdir(parents=True, exist_ok=True)
        for item in [{"file": ACT["file"], "url": BASE}, *AMENDMENTS]:
            (folder / "raw" / item["file"]).write_bytes(labour_bylaws.fetch(item["url"]))
    amendments = [{**a, "transcription": amending_text(a)} for a in AMENDMENTS]
    repealed = {"čl. 7": {"by": "29/22 čl. 2", "kind": "act",
                          "footnote": 'Naziv poglavlja "II - PRAVA DEMOBILIZIRANIH BRANILACA" i član 7. brišu se.'}}
    repealed |= {k: {"by": by, "kind": "act", "footnote": words} for k, (by, words) in REPEAL_90.items()}
    procurement.build_act({**ACT, "amendments": amendments, "repealed": repealed, "read": read, "fix": fix}, True)
    path = folder / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
