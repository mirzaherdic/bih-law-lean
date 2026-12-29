#!/usr/bin/env python3
"""Ingests the Central Election Commission's by-laws on candidacy, mandates, indirect elections and media (Tier 2; MH-2866).

  python3 scripts/corpus/state_election_mandates.py [--only KEY] [--offline] [--compare]

  candidacy  Pravilnik o prijavi i uvjetima za ovjeru političkog subjekta, 32/26.
  eizbori    Uputstvo o postupku dostavljanja, prijema, obrade i arhiviranja prijave političkog subjekta elektronskim putem, 31/24.
  indirect   Uputstvo o postupku provođenja posrednih izbora, clean text 78/26.
  mandates   Uputstvo o dodjeli i prestanku mandata, 32/26.
  dormant    Uputstvo o stavljanju mandata u mirovanje, clean text 81/26, corrected by 84/26, with 83/26 applied.
  assets     Uputstvo o izgledu i načinu ispunjavanja obrasca izjave o imovinskom stanju, 32/26.
  lots       Uputstvo o postupku žrijebanja političkih subjekata, 32/26.
  media      Pravilnik o medijskom predstavljanju i javnom oglašavanju, 32/26.

The texts are the free act pages of sluzbenilist.ba. --compare looks up every line in the free PDF of the whole issue
(whitespace, dashes and quotation marks removed; case kept), prints the lines it does not find and stops. The PDFs of
31/24 and 32/26 have over 100 MB; each takes a minute to read. The build is procurement.py's (build_act). Python 3 standard library only
(and the vendored pypdf for --compare).
"""
import argparse
import contextlib
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
from fetch_act import html_lines  # noqa: E402

AKT = "https://www.sluzbenilist.ba/page/akt/"
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=1&GodinaIzdanja=2026"
CYRILLIC = str.maketrans("аеојсрхАЕОЈСРХКМТВН", "aeojcpxAEOJCPXKMTBH")
WORD = re.compile(r"\w+")
SIGNED = re.compile(r"Broj 05-1-")
PUBLISHED = {"date": "2026-05-07", "issue": "32/26",
             "source": "act list of Službeni glasnik BiH 32/26 on sluzbenilist.ba (gazette_toc.py, MH-2866)"}
ISSUE_2024 = ISSUE.replace("2026", "2024")
LISTS = ("Act lists of Službeni glasnik BiH 2026 to 89/26 (gazette_toc.py, 2026-12-29): {}. The pages of 1/26 and 5/26, both earlier than "
         "this act, list no act.")
PAGE = ("Source: the act page of sluzbenilist.ba (free HTML), Bosnian text, compared line by line with the free PDF of the issue "
        "(state_election_mandates.py --compare). Cyrillic letters that stand in Latin words are written in Latin. ")
LAW = "the Izborni zakon BiH (corpus/state/izborni-zakon-bosne-i-hercegovine)"
COMMISSION = "Centralna izborna komisija Bosne i Hercegovine"
MISSING = Path(__file__).resolve().with_name("state_election_asset_declaration.txt")   # lines the page of 32/26 leaves out
FEDERATION = ('"Službenim novinama FBiH"', '"Službenim novinama Federacije BiH"')   # the closing article, as the PDF prints it
CHILDREN = 'c) U stavku "Rashodi i druge obaveze djece'


def latin_word(match: "re.Match") -> str:
    """A word whose Cyrillic letters all look like Latin ones is Latin ('koje' with Cyrillic 'е')."""
    word = match[0].translate(CYRILLIC)
    return match[0] if re.search(r"[\u0400-\u04ff]", word) else word


def reader(raw: bytes) -> list[str]:
    return [WORD.sub(latin_word, line.replace("\u037e", ";")) for line in html_lines(raw)]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines from its first chapter (or article) to the signature, with the page's own faults put right."""
    lines = reader(labour_bylaws.source(act, offline))
    lines = lines[lines.index(act["first"]):]
    text = "\n".join(lines[:next(i for i, line in enumerate(lines) if SIGNED.match(line))])
    for old, new in act.get("faults", []):
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    act["start"] = "(tekst akta)"   # a mark of our own, cut again by procurement.prepare
    return [act["start"], *text.replace("POGLAVLjE", "POGLAVLJE").split("\n")], []


def whole(act: dict, articles: list[dict]) -> list[str]:
    """Puts back the list items the splitter takes for titles (act["lists"]: a list whose items end without a comma, last in its
    article) and checks that every line of the text stands in the articles, their titles or their divisions."""
    lines = read(act, True)[0][1:]
    for ident in act.get("lists", []):
        i = next(k for k, a in enumerate(articles) if a["article"] == ident)
        first = lines.index(f"Član {ident[4:]}.") + 2   # the heading and the title of the article
        body = []
        for line in lines[first:]:
            if body and not re.match(r"[a-z]\) ", line):
                break
            body.append(line)
        articles[i]["paragraphs"] = ["\n".join(body)]
        for a in articles[i + 1:]:
            if a.get("section") in body:
                del a["section"]
    kept = {line for a in articles for text in a["paragraphs"] for line in text.split("\n")}
    kept |= {a.get("heading", "") for a in articles} | {t for a in articles for t in a.get("part", "").split(" / ")}
    kept |= {f"Član {a['article'][4:]}." for a in articles}
    lost = [line for line in lines if line not in kept]
    if lost or any(a.get("section") for a in articles):
        raise SystemExit(f"{act['slug']}: lines lost or read as titles: {lost}")
    return []


def clean_text(session: str) -> dict:
    return {"status": "official", "by": "Central Election Commission of BiH", "by_bs": COMMISSION, "label": "Prečišćeni tekst",
            "evidence": f"The Central Election Commission, which made the instruction, established this clean text at its {session} session"}


ACTS = {
    "candidacy": {
        "slug": "pravilnik-o-prijavi-i-uvjetima-za-ovjeru-politickog-subjekta-za-ucesce-na-opcim-izborima-2026-godine",
        "title": "Pravilnik o prijavi i uvjetima za ovjeru političkog subjekta za učešće na Općim izborima 2026. godine",
        "gazette": "Službeni glasnik BiH 32/26",
        "url": AKT + "9PD8QuLfluE=",
        "issue": "32",
        "first": "Član 1.",
        "faults": [("4.19 stav (4) i 4.24 Izbornog za\n", "4.19 stav (4) i 4.24 Izbornog zakona BiH)\n"),
                   FEDERATION],
        "notes": [
            f"Rulebook of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 of {LAW}, 6. 5. 2026 (Broj 05-1-02-2-709-1/26), Službeni "
            "glasnik BiH 32/26 (7. 5. 2026): applications for certification, fees, signatures of support and candidate lists for the general "
            "elections of 4 October 2026. In force on the day it was made (čl. 15); it replaces 31/24 for the local elections of 2024 (čl. 14).",
            PAGE + "The page cuts off the title of čl. 2 after 'Izbornog za'; its end '…kona BiH)' is taken from the PDF, and so is "
            "'Federacije BiH' in čl. 15, where the page has 'FBiH'.",
            "Kept as printed: typing slips ('političkog subjekata', 'članovim', 'političko subjekta', 'ogran'); the preamble cites 52/22 among the "
            "amendments of the election law, where the Commission's other by-laws of the day cite 51/22.",
            "The forms and the instruction on placing candidates of the less represented sex (čl. 12) are not ingested; the page and the PDF do not print them with the text.",
            LISTS.format("no act amends or repeals this rulebook"),
        ],
    },
    "eizbori": {
        "slug": "uputstvo-o-postupku-dostavljanja-prijema-obrade-i-arhiviranja-prijave-politickog-subjekta-elektronskim-putem",
        "title": "Uputstvo o postupku dostavljanja, prijema, obrade i arhiviranja prijave političkog subjekta elektronskim putem",
        "gazette": "Službeni glasnik BiH 31/24",
        "url": AKT + "dAaEozGICgU=",
        "issue": "31",
        "pdf": ISSUE_2024.format(31),
        "first": "POGLAVLJE I. OPĆE ODREDBE",
        "published": {"date": "2024-05-08", "issue": "31/24",
                      "source": "act list of Službeni glasnik BiH 31/24 on sluzbenilist.ba (gazette_toc.py, MH-2866)"},
        "notes": [
            f"Instruction of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 and čl. 4.1 of {LAW}, 3. 5. 2024 (Broj 05-1-02-2-595-1/24), "
            "Službeni glasnik BiH 31/24 (8. 5. 2024): applications of parties and candidates through the portal e-Izbori. In force on the day it was made (čl. 20). "
            "Made before the local elections of 2024, whose rulebook it cites (čl. 8, 9, 12), but not limited to them: the rulebook 32/26 for the general elections of "
            "2026 applies it by name (čl. 2 st. 2, čl. 3 st. 2, čl. 5 st. 5).",
            PAGE.strip(),
            "Kept as printed: čl. 12 st. 4 cites 'stava (5)' for the change of status that st. 3 sets; čl. 13 has one item 1) under g); čl. 8 st. 7 ends without a full "
            "stop; typing slips ('politčkog', 'Podnosioc', 'mjenjati').",
            "Act lists of Službeni glasnik BiH 2024 to 2026 (89/26; gazette_toc.py, 2026-12-29): no act amends or repeals this instruction. Pages that list no "
            "act: 45/24 and 76/24 after it, 1/26 and 5/26, and the issues of 2025 named in documentation/tier2/mh-2786.md.",
        ],
    },
    "indirect": {
        "slug": "uputstvo-o-postupku-provodjenja-posrednih-izbora-za-organe-vlasti-u-bosni-i-hercegovini-obuhvacenih-izbornim-zakonom-"
                "bosne-i-hercegovine",
        "title": "Uputstvo o postupku provođenja posrednih izbora za organe vlasti u Bosni i Hercegovini obuhvaćenih Izbornim zakonom Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 32/26, 78/26",
        "url": AKT + "QMohz4nh78h771UCjfGaM=",
        "issue": "78",
        "first": "POGLAVLjE I. UVODNE NAPOMENE",
        "faults": [("\nČlan 103.a\n", "\nČlan 103a.\n"), ("potpredsjednikea", "potpredsjednika")],
        "lists": ["čl. 103a"],
        "consolidated": True,
        "consolidation": clean_text("85th"),
        "also": [AKT + "fNPQeDF9l04=", AKT + "1Xgztz5k76kjn45hAuwkxrQE=", ISSUE.format(78)],
        "notes": [
            f"Instruction of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2, 6, 10 and 12 of {LAW}: indirect elections for "
            "the House of Peoples of BiH, the House of Peoples of FBiH, the Council of Peoples of RS, the President and Vice-Presidents of FBiH, the City "
            "Council and mayor of Sarajevo and the Assembly of East Sarajevo. Not limited to one election cycle; it replaces 75/22, 83/22 and 31/24 (čl. 105).",
            "The text is the 'Prečišćeni tekst' of 78/26 (3. 11. 2026). The Central Election Commission, which made the instruction, established this "
            "clean text at its 85th session, on 3. 11. 2026 (Broj 05-1-02-2-727-3/26). It covers the original 32/26 (7. 5. 2026) and the amendments "
            "78/26 (Broj 05-1-02-2-727-2/26). Both were read and compared with it: the amendments only name the forms in the articles and add čl. 103a, and nothing else "
            "differs but the paragraph number '(1)' that 32/26 prints in čl. 85, the title of čl. 103a and the closing čl. 106 and 107.",
            "Dates: 32/26 was in force on the day it was made, 6. 5. 2026; the amendments and the clean text on 3. 11. 2026 (čl. 107).",
            PAGE + "The page writes 'POGLAVLjE' in six chapter titles and 'potpredsjednikea' in čl. 103a tač. n; the PDF has 'POGLAVLJE' and "
            "'potpredsjednika'. 'Član 103.a', so printed, is read as čl. 103a, as the amending act numbers it.",
            "Kept as printed: 'IX. PRELAZNE I ZAVRŠNE ODREDBE' has no word 'POGLAVLJE'; čl. 83 st. 1 cites '17a' for 1.7a of the election law; čl. 103a "
            "tač. k describes the form VN RS 3 as the ballot for the House of Peoples of FBiH, though čl. 51 uses it for the Council of Peoples of RS; "
            "čl. 78 and 100 st. 3 speak of delegates where st. 2 has councillors; typing slips ('četir', 'dostavljaja', 'dodijeli').",
            "The amending act names st. 2 of čl. 33 and 51 for words that stand in st. 1; the clean text has them in st. 1.",
            "The forms (čl. 103a) are not ingested.",
            LISTS.format("the amendments and the clean text in 78/26, no other act on this instruction"),
        ],
    },
    "mandates": {
        "slug": "uputstvo-o-dodjeli-i-prestanku-mandata",
        "title": "Uputstvo o dodjeli i prestanku mandata",
        "gazette": "Službeni glasnik BiH 32/26",
        "url": AKT + "pMqIl0O5xGc=",
        "issue": "32",
        "first": "POGLAVLJE I. UVODNE NAPOMENE",
        "faults": [("odnosno članom 13.6 Izbornog\nzakona BiH", "odnosno članom 13.6 Izbornog zakona BiH")],
        "lists": ["čl. 18"],
        "notes": [
            f"Instruction of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 and čl. 1.10 st. 3, 9.5, 9.6, 9.8 and 13.5 of {LAW}, "
            "6. 5. 2026 (Broj 05-1-02-2-721-1/26), Službeni glasnik BiH 32/26 (7. 5. 2026): the lot, the end of mandates and their transfer to the "
            "next candidate. In force on the day it was made (čl. 21). Not limited to one election; it replaces 27/22, 77/22, 78/22, 26/24, 31/24 and 13/25 (čl. 20).",
            PAGE + "A line break inside čl. 15 st. 2 ('Izbornog / zakona BiH') is removed.",
            "Ties: čl. 3 orders a lot for equal quotients in the distribution of mandates and for filling the seats kept for constituent peoples and Others. "
            "Its title names čl. 9.8, 9.12, 9.7, 11.7, 13.5, 13.14, 19.6 and 9.15 and chapters 10 B and 11 A of the election law, not čl. 8.1 or 12.3 (Presidency; "
            "President of RS), and no article speaks of an equal number of votes in a majority election (BIH-0533, BIH-2298).",
            "Kept as printed: čl. 7 st. 1 numbers its sub-items '1)' under a) and '1)', '2)' under b); 'utvrdit će telefonskom razgovoru', 'Izbornoj komisija'; čl. 20 "
            "ends without a full stop.",
            "The forms OB-1, PPU-1 and PPU-2 (čl. 18) are not ingested.",
            LISTS.format("no act amends or repeals this instruction"),
        ],
    },
    "dormant": {
        "slug": "uputstvo-o-stavljanju-mandata-u-mirovanje-i-aktiviranju-mandata-u-mirovanju",
        "title": "Uputstvo o stavljanju mandata u mirovanje i aktiviranju mandata u mirovanju",
        "gazette": "Službeni glasnik BiH 32/26, 78/26, 81/26, 83/26, 84/26",
        "url": AKT + "WoXoUCZK1m0=",
        "issue": "81",
        "first": "POGLAVLJE I. UVODNE NAPOMENE",
        "faults": [("\nČlan 9.\n(Stupanje na snagu", "\nČlan 10.\n(Stupanje na snagu"), ("\nČlan 8.\n(Propisi obuhvaćeni", "\nČlan 9.\n(Propisi obuhvaćeni")],
        "consolidated": False,
        "amendments": [{"act": "83/26", "file": "83-26.html", "url": AKT + "ullDBxxUxTw="}],
        "also": [AKT + "zWrkJHngztz5k76kjn45hLkQ=", AKT + "CUhSTsFxtOg=", AKT + "Yohz4nh78h77zUWmzu10Y=", ISSUE.format(81), ISSUE.format(83), ISSUE.format(84)],
        "notes": [
            f"Instruction of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 and čl. 1.8a, 1.8b and 1.8c of {LAW}: a member of a "
            "legislature who takes an executive office lets the mandate rest. Not limited to one election.",
            "Not an official consolidated text of what is in force. The base is the Commission's 'Prečišćeni tekst' 81/26 (10. 11. 2026; made 5. 11. 2026 at its 86th session, Broj "
            "05-1-02-2-722-3/26), which covers the original 32/26 (7. 5. 2026) and the amendments 78/26 (3. 11. 2026). The correction 84/26 (20. 11. 2026) is applied "
            "to its numbering (the second 'Član 8.' is čl. 9, 'Član 9.' is čl. 10) and the later amendments 83/26 (17. 11. 2026) are applied by this project.",
            "32/26 and 78/26 were read and compared with the clean text, which differs from the two applied together in a few words: čl. 6 st. 5 'u skladu s "
            "odredbom člana 9.7a' where 78/26 has 'analogno rješenjima iz člana 9.7a'; čl. 3 st. 4 'objavljuje se' for 'bit će objavljena'; čl. 5 'iz člana 3. stav "
            "(7)', as in 32/26, where 78/26 wrote 'dosadašnjeg stava (7)' (83/26 makes it st. 9). It adds čl. 9 on the acts it covers.",
            "Dates: 32/26 in force 6. 5. 2026, 78/26 on 3. 11. 2026, 83/26 on its publication, 17. 11. 2026 (its čl. 4). Before 78/26 every request had to be "
            "made before the constituent session (32/26 čl. 3 st. 5, deleted), and the head of the legislature also signed the request to reactivate (čl. 4 st. 2).",
            PAGE + "The page of 32/26 garbles the title line of čl. 5 ('Član 5.E trajanja …'); the clean text has it right.",
            "Kept as printed: 'organa vlasi' (čl. 6 st. 2), 'dodjeljuje mandata' (čl. 3 st. 8). Čl. 5 speaks of čl. 3 st. 2 for the persons whose mandates rest, "
            "though a request under st. 1 leads to the same.",
            "The forms PPU-1, MM-1 and MM-2 (čl. 7) are not ingested.",
            LISTS.format("the original in 32/26, the amendments in 78/26 and 83/26, the clean text in 81/26 and its correction in 84/26, no other act on this instruction"),
        ],
    },
    "assets": {
        "slug": "uputstvo-o-izgledu-i-nacinu-ispunjavanja-obrasca-izjave-o-imovinskom-stanju",
        "title": "Uputstvo o izgledu i načinu ispunjavanja obrasca Izjave o imovinskom stanju",
        "gazette": "Službeni glasnik BiH 32/26",
        "url": AKT + "9JyVDAtcUug=",
        "issue": "32",
        "first": "Član 1.",
        "faults": [("\n" + CHILDREN, "\n" + MISSING.read_text(encoding="utf8") + CHILDREN)],
        "notes": [
            f"Instruction of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 and čl. 15.8 st. 3 of {LAW}, 6. 5. 2026 (Broj "
            "05-1-02-2-723-1/26), Službeni glasnik BiH 32/26 (7. 5. 2026): the declaration of assets of elected officials. In force on the day it was made "
            "(čl. 10). Not limited to one election; it replaces 56/17, 4/21 and 31/24 (čl. 9).",
            PAGE + "The page leaves out a run of 32 lines of čl. 7, from st. 2 tač. b to st. 4 tač. b. They are taken from the text layer of the "
            "PDF of 32/26 (scripts/corpus/state_election_asset_declaration.txt), two line breaks inside sentences removed.",
            "Kept as printed: čl. 7 st. 2 goes from item b) to items 1) and 2); the example '156.000.000 KM' in st. 1 tač. f.",
            "The form itself is not ingested.",
            LISTS.format("no act amends or repeals this instruction"),
        ],
    },
    "lots": {
        "slug": "uputstvo-o-postupku-zrijebanja-politickih-subjekata-za-utvrdjivanje-redoslijeda-na-glasackom-listicu",
        "title": "Uputstvo o postupku žrijebanja političkih subjekata za utvrđivanje redoslijeda na glasačkom listiću",
        "gazette": "Službeni glasnik BiH 32/26",
        "url": AKT + "UYRohz4nh78h77hAiaogztz5k76kjn45hc=",
        "issue": "32",
        "first": "Član 1.",
        "notes": [
            f"Instruction of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 and čl. 5.15 st. 2 of {LAW}, 6. 5. 2026 (Broj "
            "05-1-02-2-719-1/26), Službeni glasnik BiH 32/26 (7. 5. 2026): the lot for the order of parties on the ballot. In force on the day it was made (čl. 12). "
            "Not limited to one election; it replaces 31/24 (čl. 11).",
            PAGE.strip(),
            "Kept as printed: čl. 11 'Danom stupanja ovog Uputstva' (without 'na snagu').",
            LISTS.format("no act amends or repeals this instruction"),
        ],
    },
    "media": {
        "slug": "pravilnik-o-medijskom-predstavljanju-i-javnom-oglasavanju-politickih-subjekata-u-izbornom-periodu",
        "title": "Pravilnik o medijskom predstavljanju i javnom oglašavanju političkih subjekata u izbornom periodu",
        "gazette": "Službeni glasnik BiH 32/26",
        "url": AKT + "kmBOW9Fs04o=",
        "issue": "32",
        "first": "POGLAVLJE I. UVODNE NAPOMENE",
        "faults": [FEDERATION],
        "notes": [
            f"Rulebook of the Central Election Commission of BiH under čl. 16.18 of {LAW}, 6. 5. 2026 (Broj 05-1-02-2-713-1/26), Službeni glasnik BiH "
            "32/26 (7. 5. 2026): media coverage and paid political advertising from the calling of an election to its confirmed results. In force on the day it was made "
            "(čl. 21). Not limited to one election; it replaces 31/24 (čl. 20).",
            PAGE + "'Federacije BiH' in čl. 21 is taken from the PDF; the page has 'FBiH'.",
            "Kept as printed: 'ima se pravo obratiti' (čl. 13 st. 8), 'obavijest' for 'obavijestiti' (čl. 17 st. 3).",
            LISTS.format("no act amends or repeals this rulebook"),
        ],
    },
}


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–­\"“”„ʻʼ']", "", text).translate(CYRILLIC)


def compare(keys: list[str]) -> None:
    printed: dict[str, str] = {}
    for key in keys:
        act = ACTS[key]
        issue = act["issue"]
        if issue not in printed:
            with contextlib.redirect_stderr(io.StringIO()):
                printed[issue] = squeeze(" ".join(pdf_text.pdf_lines(labour_bylaws.fetch(act["pdf"]))))
        lines = read(act, False)[0][1:]
        missing = [line for line in lines if squeeze(line) not in printed[issue]]
        print(f"== {key}: {len(lines)} lines, {len(missing)} not found in the PDF of issue {issue}", *missing, sep="\n")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="look the lines up in the issues' PDFs, and stop")
    args = parser.parse_args()
    keys = [args.only] if args.only else list(ACTS)
    for act in ACTS.values():
        act.setdefault("amendments", [])
        act.setdefault("pdf", ISSUE.format(act["issue"]))
        act.setdefault("also", [act["pdf"]])
        act.setdefault("published", PUBLISHED)
        act.update(jurisdiction="state", rank="bylaw", read=read, reader=reader, fix=whole)
    if args.compare:
        compare(keys)
        return 0
    for key in keys:
        procurement.build_act(ACTS[key], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
