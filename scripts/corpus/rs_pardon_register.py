#!/usr/bin/env python3
"""Ingests four RS laws around the criminal code: pardon 31/25, the register of persons convicted of sexual abuse of children 28/23,
amnesty 61/18 and the protection of witnesses 48/03 (MH-2826).

  python3 scripts/corpus/rs_pardon_register.py [--offline] [--only SLUG]

The first three are the National Assembly's adopted texts (a Word file in a ZIP), the fourth the PDF the RS Ministry of the Interior
posted. All were read from the Internet Archive's copies of those official files (the Assembly's site refused every connection on
2026-12-29, the Ministry's no longer has the file); the Archive answers 503 to a browser's user agent, so the plain one of
urllib is sent. Each file is tied to its SHA-256. The build is procurement.py's (build_act). --offline splits the originals in raw/.
"""
import argparse
import hashlib
import io
import re
import sys
import time
import urllib.error
import urllib.request
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import doc_text  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402

ARCHIVE = "https://web.archive.org/web/"
ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
GAZETTE = "Službeni glasnik Republike Srpske "
UNREAD = ("2003: 4, 25, 46, 72; 2004: 79; 2006: 48, 55, 80, 89, 96, 114; 2007: 21, 25, 33; 2008: 50, 58, 82, 109, 119; 2010: 45, 48, 51, 130; "
          "2012: 50, 80, 108; 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104")
PUBLISHED = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-2826: '{}')"
ADOPTED = {"status": "as_published", "by": "National Assembly of Republika Srpska", "by_bs": "Narodna skupština Republike Srpske",
           "evidence": "one gazette issue, no amendment"}
TITLES = {   # titles of articles of 48/03 that the page breaks into two lines
    "Свједочење путем техничких уређаја за пренос слике и": "звука",
    "Ограничење права оптуженог и његовог браниоца да": "прегледа списе и документацију",
}


def download(url: str) -> bytes:
    for attempt in range(60):   # the runner's connections drop for seconds at a time (MH-116)
        try:
            with urllib.request.urlopen(url, timeout=60) as response:
                return response.read()
        except OSError as error:
            if isinstance(error, urllib.error.HTTPError) and error.code < 500:
                raise
            time.sleep(1)
    raise SystemExit(f"cannot read {url}")


def original(act: dict, offline: bool) -> bytes:
    path = procurement.folder(act) / "raw" / ("source.pdf" if ".pdf" in act["url"] else "source.zip")
    if not offline:
        raw = download(act["url"])
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != act["sha256"]:
        raise SystemExit(f"{act['slug']}: not the file that was read: {hashlib.sha256(raw).hexdigest()}")
    return raw


def word(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    with zipfile.ZipFile(io.BytesIO(original(act, offline))) as archive:
        name, = archive.namelist()
        raw = archive.read(name)
    if name.endswith(".docx"):
        lines = fetch_act.docx_lines(raw)
    else:   # the list numbers of a .doc are in its list styles
        lines = [part for text in doc_text.doc_paragraphs(raw) for part in text.split("\n")]
    lines = [re.sub(r"\s+", " ", line).strip() for line in lines]
    return replaced(act, [line for line in lines if line]), []


def replaced(act: dict, lines: list[str]) -> list[str]:
    text = "\n".join(lines)
    for old, new, count in act.get("replace", []):
        if text.count(old) != count:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n")


def pdf(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The Ministry's PDF: justified lines of a retyped law, joined into paragraphs; an article's title is under its number."""
    lines, alone = [], False   # alone: the next line does not continue this one
    for line in pdf_text.pdf_lines(original(act, offline)):
        above = lines[-1] if lines else ""
        if above in TITLES:
            if line != TITLES[above]:
                raise SystemExit(f"title {above!r} goes on {line!r}")
            lines[-1] = above + " " + line
        elif alone or re.match(r"Члан \d+\.$|ГЛАВА |\(\d+\) |[а-ш]\) |Број: ", line):
            lines.append(line)
            # "ГЛАВА I", its title, "Члан 1." and the article's title stand on lines of their own
            alone = bool(re.match(r"Члан \d+\.$|ГЛАВА ", line) or re.match(r"Члан \d+\.$|ГЛАВА ", above))
        else:
            lines[-1:] = [(above + " " + line).strip()]
    first = lines.index("ГЛАВА I")
    return ["ГЛАВА I - " + lines[first + 1]] + lines[first + 2:], []


PARDON = {
    "jurisdiction": "rs",
    "slug": "zakon-o-pomilovanju",
    "title": "Zakon o pomilovanju",
    "gazette": GAZETTE + "31/25",
    "published": {"issue": "31/25", "date": "2025-04-04", "source": PUBLISHED.format("31/25", "031/2025 [04. април 2025.]")},
    "url": ARCHIVE + "20250614061851id_/" + ASSEMBLY + "cir/usvojeni_zakoni/zakon_o_pomilovanju.zip",
    "sha256": "d1fd56833807068c36dae85c6607687058bc521e0c5b358cdd66e1e4f47815ef",
    "also": [LIST + "zakon-o-pomilovanju-0", "https://www.tuzilastvobih.gov.ba/files/docs/Krivicni_zakonik_izmjene_i_dopune_31_25_s.pdf"],
    "read": word,
    "replace": [("са\u200cдјететом", "са дјететом", 1), ("\u200c", "", 15)],
    "start": "Члан 1.", "end": "Број: 02/1-021-443/25",
    "consolidation": ADOPTED, "consolidated": True, "amendments": [],
    "notes": [
        "Law of the National Assembly of Republika Srpska, adopted on 26 March 2025 (Broj: 02/1-021-443/25), Službeni glasnik Republike Srpske 31/25 of 4 April 2025, in force on the eighth day after publication (čl. 23). It "
        "repealed the Zakon o pomilovanju, 34/06 (čl. 22), which is not in corpus/.",
        "Text: one gazette issue, no amendment. The words are the National Assembly's adopted Cyrillic text (a DOCX in a ZIP), read on 2026-12-29 from the Internet Archive's copy of the file on the Assembly's site, which refused "
        "every connection that day.",
        "Gazette check: page 3 of 31/25 (čl. 16 st. 1 tač. 3 to čl. 23), at the head of the Prosecutor's Office of BiH's copy of the criminal code's amendment of the same issue, was compared word for word: the same words. The "
        "gazette's page 2 (čl. 1 to 16) was not found, so the printed law may differ there in small ways.",
        "Normalised: a zero-width character the file puts inside 'дјела', 'дјеце' and 'дјетета' is removed (15 places); in čl. 4 st. 1 it stands instead of the space in 'са дјететом'.",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 2025 and 2026, to issue 124/2026 (gazette_toc.py --match POMILOV, 2026-12-29), name no act that amends it.",
        "Čl. 4 st. 1 names Glava XXIII of the criminal code and its čl. 172, 175 and 180 as the code stood in 2025.",
    ],
}
REGISTER = {
    "jurisdiction": "rs",
    "slug": "zakon-o-posebnom-registru-lica-pravosnazno-osudjenih-za-krivicna-djela-seksualne-zloupotrebe-i-iskoristavanja-djece",
    "title": "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece",
    "gazette": GAZETTE + "28/23",
    "published": {"issue": "28/23", "date": "2023-03-23", "source": PUBLISHED.format("28/23", "028/2023 [23. март 2023.]")},
    "url": ARCHIVE + "2025id_/" + ASSEMBLY + "lat/usvojeni_zakoni/lat%20Zakon%20seksualne%20zloupotrebe...djece_.zip",
    "sha256": "7f0609a58c1cf723f0e072861791431f615a66278f8132a2baff529ad1d360b4",
    "also": [LIST + "zakon-o-posebnom-registru-lica-pravosna%C5%BEno-osu%C4%91enih-za-krivi%C4%8Dna-djela-seksualne-zloupotrebe-i-iskori%C5%A1tavanja-djece-0"],
    "read": word,
    "start": "Član 1.", "end": "Broj: 02/1-021-251/23",
    "consolidation": ADOPTED, "consolidated": True, "amendments": [],
    "notes": [
        "Law of the National Assembly of Republika Srpska, adopted on 16 March 2023 (Broj: 02/1-021-251/23), Službeni glasnik Republike Srpske 28/23 of 23 March 2023, in force on the eighth day after publication (čl. 19). It "
        "repealed the law of the same title, 31/18, 51/21 (decision of the Constitutional Court of Republika Srpska) and 61/21 (čl. 18), which is not in corpus/.",
        "Text: one gazette issue, no amendment. The words are the National Assembly's adopted Latin text (a DOCX in a ZIP), read on 2026-12-29 from the Internet Archive's copy of the file on the Assembly's site, which refused every "
        "connection that day. No gazette page was found, so the printed law may differ in small ways.",
        "Compared with an unofficial copy of the law on a law firm's site (not a source): the same words, except 'podatke o pravnim posljedicama osude' in čl. 6 st. 1 tač. 9, where the copy has 'podaci', a dash and some commas.",
        "The gazette 27/23 of the same day has the Assembly's decision that there is a general interest in the retroactive effect of a provision of this law; the draft of that decision, sent to the Assembly with the bill, names čl. 4 (persons convicted under laws no longer in force). The decision as printed was not read.",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 2023 to 2026, to issue 124/2026 (gazette_toc.py --match 'POSEBNOM REGISTRU' --match SEKSUALN, 2026-12-29), name no act that amends it and no rulebook made "
        "under it. Issues that list no act and whose PDF was not conclusive: 2024/074, 2024/104.",
    ],
}
AMNESTY = {
    "jurisdiction": "rs",
    "slug": "zakon-o-amnestiji",
    "title": "Zakon o amnestiji",
    "gazette": GAZETTE + "61/18",
    "published": {"issue": "61/18", "date": "2018-07-06", "source": PUBLISHED.format("61/18", "061/2018 [06. јул 2018.]")},
    "url": ARCHIVE + "20251129094138id_/" + ASSEMBLY + "cir/Zakon%20o%20amnestiji.zip",
    "sha256": "0782d61bfc720437472379d3565a4407035bad60bd44922853cae4e3fe735a1d",
    "also": [LIST + "zakon-o-amnestiji-0"],
    "read": word,
    "start": "Члан 1.", "end": "Број: 02/1-021- 665 /18",
    "consolidation": ADOPTED, "consolidated": True, "amendments": [],
    "notes": [
        "Law of the National Assembly of Republika Srpska, adopted on 21 June 2018 (Broj: 02/1-021-665/18), Službeni glasnik Republike Srpske 61/18 of 6 July 2018, in force on the eighth day after publication (čl. 12). It repealed "
        "the Zakon o amnestiji, 95/05 (čl. 11), which is not in corpus/.",
        "Why it is ingested: it can still apply. It reduces prison sentences that were final when it entered into force, also those not yet begun (čl. 1); the court decides of its own motion or on request (čl. 7 st. 1), and neither čl. 6 "
        "st. 2 nor čl. 9 st. 1 sets a last day for the request.",
        "Text: one gazette issue, no amendment. The words are the National Assembly's adopted Cyrillic text (a Word 97 file in a ZIP), read on 2026-12-29 from the Internet Archive's copy of the file on the Assembly's site, which "
        "refused every connection that day. No gazette page was found, so the printed law may differ in small ways.",
        "The file keeps the numbers of the paragraphs and items as Word list numbering; doc_text.doc_paragraphs writes them into the text (čl. 5 st. 1 tač. 1 to 7, which st. 2 cites as 'т. 6) и 7)').",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 2018 to 2026, to issue 124/2026 (gazette_toc.py --match AMNESTI, 2026-12-29), name no act that amends or repeals it. Issues that list no act and whose PDF was not "
        "conclusive: 2018/110, 2020/113, 2021/003, 2022/116, 2024/074, 2024/104.",
        "Kept as printed: 'њевогом' for 'његовом' (čl. 7 st. 3), offences against official duty listed twice in čl. 5 st. 1 tač. 6 and 7.",
    ],
}
WITNESSES = {
    "jurisdiction": "rs",
    "slug": "zakon-o-zastiti-svjedoka-u-krivicnom-postupku",
    "title": "Zakon o zaštiti svjedoka u krivičnom postupku",
    "gazette": GAZETTE + "48/03",
    "published": {"issue": "48/03", "date": "2003-06-24", "source": PUBLISHED.format("48/03", "048/2003 [24. јун 2003.]")},
    "url": ARCHIVE + "20111027063206id_/http://www.mup.vladars.net/zakoni/rs_cir/ZAKON%20O%20ZASTITI%20SVJEDOKA%20U%20KRIVICNOM%20POSTUPKU%20(Sluzbeni%20glasnik%20RS,%20broj:%2048.03).pdf",
    "sha256": "d982d5f78d39c47f58c6e2aeb5d3ebec0b5dd54cd079f0f6eb20cb3d372f1257",
    "read": pdf,
    "layout": {"title_below": True},
    "start": "ГЛАВА I - ", "end": "Број: 01-449/03",
    "consolidation": {**ADOPTED, "by": "Ministry of the Interior of Republika Srpska", "by_bs": "Ministarstvo unutrašnjih poslova Republike Srpske"},
    "consolidated": True, "amendments": [],
    "notes": [
        "Law of the National Assembly of Republika Srpska, adopted on 28 May 2003 (Broj: 01-449/03), Službeni glasnik Republike Srpske 48/03 of 24 June 2003, in force on 1 July 2003 (čl. 27).",
        "Text: one gazette issue, no amendment. The words are those of the PDF the RS Ministry of the Interior posted (a retyped Cyrillic text of September 2010, not the gazette page), read on 2026-12-29 from the Internet Archive's copy "
        "of 27 October 2011. Its last line, 'Уграђене измјене и допуне:' (amendments worked in), names none. The gazette page was not found, so the printed law may differ in small ways. The Ministry's 'rs_lat' file is the same Cyrillic text.",
        "The PDF prints justified lines; they are joined into paragraphs, and the title under each article's number is its heading.",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 2003 to 2026, to issue 124/2026 (gazette_toc.py --match SVJEDO --match SVEDO, 2026-12-29), name no act that amends or repeals it. Issues that list no act and whose "
        "PDF was not conclusive: " + UNREAD + ".",
        "Čl. 10 st. 4 and čl. 17 st. 2 cite čl. 24 st. 5 of the Law on Criminal Procedure of 2003 (50/03), not the law in force (53/12).",
        "The juvenile justice law (13/10, čl. 186 st. 5, in corpus/) applies this law to child victims.",
        "Rules of the Supreme Court of Republika Srpska under čl. 25: 102/04, then 64/13 (Poslovnik o primjeni mjera zaštite svjedoka u sudovima Republike Srpske); no free official text was found.",
    ],
}
ACTS = [PARDON, REGISTER, AMNESTY, WITNESSES]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", metavar="SLUG")
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
