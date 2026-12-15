#!/usr/bin/env python3
"""Ingests implementing bylaws of the banking and AML laws (roadmap phase 4, banking and AML sweep, stage 1b; MH-118).

  python3 scripts/corpus/banking_bylaws.py [--offline] [--only KEY]

  state-aml-rulebook  Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti
                      (Council of Ministers, Službeni glasnik BiH 8/26): the act page on sluzbenilist.ba.
  state-aml-npo       Uputstvo o primjeni ciljanih i proporcionalnih mjera prema rizičnim neprofitnim organizacijama …
                      (Council of Ministers, 35/26): the act page on sluzbenilist.ba.
  fbih-licence        Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke
                      (Agencija za bankarstvo FBiH, Službene novine Federacije BiH 90/17): the Agency's PDF (fba.ba).
  fbih-related        Odluka o uslovima i ograničenjima u obavljanju poslova s licima u posebnom odnosu s bankom i obavezi
                      banke o obavještavanju Agencije … (89/24): the Agency's PDF.
  fbih-credit-risk    Odluka o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka (100/25): the
                      Agency's PDF.
  rs-aml              Одлука о управљању ризиком од прања новца и финансирања терористичких активности (Агенција за
                      банкарство Републике Српске, Službeni glasnik Republike Srpske 22/24): the Agency's PDF (abrs.ba).
  rs-licence          Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају
                      дјелатност у Републици Српској (96/25), with its amendment 18/26 applied: the Agency's PDFs.
  rs-related          Одлука о пословању банака са лицима у посебном односу са банком (109/24), with its amendment 115/24
                      (a scan with no text layer, transcribed from a rendering) applied: the Agency's PDFs.

Scope and choice: corpus/SOURCES.md, 'Banking and AML bylaws (MH-118)', lists the bylaws found in the act lists of the
three gazettes and which were left for MH-321. Brčko District has no banking or AML bylaws of its own: its
Zakon o bankama leaves licensing and supervision to the two entity banking agencies (čl. 2, 9), whose decisions apply to
the banks they licensed, and AML is a state matter.

Texts: the state acts from their free act pages on sluzbenilist.ba (as procurement_bylaws.py). The FBiH and RS banking
agencies' decisions are published in Službene novine FBiH and Službeni glasnik Republike Srpske, whose act texts need a
subscription; the agencies post each decision as adopted by their Management Board (Upravni odbor / Управни одбор), PDFs
with a text layer, which are taken (not compared with the gazette page). The build is procurement.build_act (rank
"bylaw"); amending acts are applied by amend.py (scripts/corpus/amendments/<jurisdiction>-<slug>.json), every inserted
text looked up in the amending act. Forms, annexes and questionnaires printed after the signature are not ingested.
--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import re
import ssl
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
FBA = "https://www.fba.ba"
ABRS = "https://abrs.ba/wp-content/uploads/"
BIH_TOC = "act list of the issue on sluzbenilist.ba (gazette_toc.py, MH-118)"
FBIH_TOC = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-118)"
RS_TOC = "issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, MH-118)"

SL_SOURCE = ("Text: the act page of Službeni glasnik BiH {} on sluzbenilist.ba (free HTML). The page's hidden note 'Ovaj akt "
             "nije unešen na bosanskom jeziku.' is part of the page template, not of the act; the Latin text the page shows "
             "is the one taken.")
STATE_SCOPE = ("A state bylaw of the state Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti 13/24 "
               "(corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti), which binds the "
               "obliged entities of the whole country (čl. 5): it applies in FBiH, RS and Brčko District too.")
STATE_TOC = ("Amendments: the act lists of Službeni glasnik BiH 2024–2026 (gazette_toc.py --match PRANJ --match TERORIST, "
             "read 2026-12-15, MH-118) list no act amending this one. Issues whose page lists no act and whose PDF was not "
             "conclusive are not covered: 2024/001, 030, 045, 076; 2025/019, 027, 055, 061, 080; 2026/001, 005.")
FBA_SOURCE = ("Text: the Agency's PDF of the decision as adopted by its Upravni odbor (fba.ba, 'Podzakonski akti - Banke', "
              "{}; text layer, Bosnian), not the gazette page: Službene novine Federacije BiH has no free act text. Not "
              "compared with the gazette.")
FBA_SCOPE = ("Decision of the Upravni odbor of the Agencija za bankarstvo Federacije Bosne i Hercegovine (Zakon o Agenciji za "
             "bankarstvo FBiH 75/17 čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c). It binds banks with their seat in FBiH that "
             "hold the Agency's licence; banks licensed in FBiH that work in Brčko District are supervised by the Agency "
             "under the entity law (Brčko Zakon o bankama čl. 9).")
FBA_TOC = ("Amendments: the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py, issuing body Agencija za "
           "bankarstvo FBiH, read 2026-12-15, MH-118) list {}.")
ABRS_SOURCE = ("Text: the Agency's PDF of the decision as adopted by its Управни одбор (abrs.ba, 'Подзаконски акти - Банке', "
               "{}; text layer, Cyrillic), not the gazette page: Službeni glasnik Republike Srpske has no free act text. "
               "Not compared with the gazette.")
ABRS_SCOPE = ("Decision of the Управни одбор of the Агенција за банкарство Републике Српске (Zakon o Agenciji za bankarstvo "
              "Republike Srpske 59/13, 4/17 čl. 5 st. 1 tač. b, čl. 20 st. 2 tač. b, čl. 37). It binds banks with their "
              "seat in RS that hold the Agency's licence (and, where it says so, organisational parts of banks from FBiH "
              "and Brčko District).")
ABRS_TOC = ("Amendments: the tables of contents of Službeni glasnik Republike Srpske 2013–2026 (gazette_toc.py --gazette rs, "
            "issuing body Агенција за банкарство Републике Српске, read 2026-12-15, MH-118) list {}; the Agency's page "
            "lists the same.")

# A numbered section title on a line of its own right above an article heading (or above another such title):
# "1. Дозвола за рад банке", "1.1. Издавање дозволе за рад банке", "6.1.2. Документација …" (RS licensing decision).
SECTION = re.compile(r"^(\d+(?:\.\d+)*)\.\s+\S")
# The start of a paragraph or list item; any other line inside a paragraph continues the line above (see join_lines).
MARKER = re.compile(r"^(\(\d+\)|\d+\)|\d+(\.\d+)*\.\s|[a-zа-шђјљњћџ]{1,3}\)|[-–•]\s?|„|\")")


# www.fba.ba sends its server certificate without the intermediate (Sectigo Public Server Authentication CA DV R36), so a
# strict client cannot verify it (MH-118). The intermediate is fetched from the URL the certificate itself names
# (Authority Information Access) and added to the system's roots: verification stays on.
FBA_INTERMEDIATE = "http://crt.sectigo.com/SectigoPublicServerAuthenticationCADVR36.crt"


def fetch(url: str) -> bytes:
    context = ssl.create_default_context()
    if url.startswith(FBA):
        with urllib.request.urlopen(FBA_INTERMEDIATE, timeout=60) as response:
            context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180, context=context) as response:
        return response.read()


def source(act: dict, offline: bool) -> bytes:
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch(act["url"]))
    return path.read_bytes()


def agency_read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The decision's lines from the agency's PDF; scanned pages put in from their transcription ("insert": the
    transcribed lines go right before the line that starts with "before"); numbered section titles lifted out
    ("sections": True), to be put back into "section" by agency_fix."""
    lines = labour_bylaws.text_lines(act, source(act, offline))
    notes = []
    if act.get("insert"):
        before, page, text = act["insert"]
        hits = [i for i, line in enumerate(lines) if line.startswith(before)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: insert point {before!r} found {len(hits)} times")
        lines[hits[0]:hits[0]] = text
        notes.append(f"Page {page} of the PDF is a scan with no text layer; it was rendered (pdf.js) and transcribed by "
                     f"hand ({len(text)} lines, from {text[0][:40]!r} to {text[-1][:40]!r}; TRANSCRIBED_* in "
                     f"scripts/corpus/banking_bylaws.py).")
    for first in act.get("joins_division", []):   # a division title printed on two lines
        hits = [i for i, line in enumerate(lines[:-1]) if line == first]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: division line {first!r} found {len(hits)} times")
        lines[hits[0]:hits[0] + 2] = [lines[hits[0]] + " " + lines[hits[0] + 1]]
        notes.append(f"The division title {lines[hits[0]]!r} is printed on two lines; joined.")
    if act.get("sections"):
        out, pending, act["_sections"] = [], [], {}
        for line in lines:
            if SECTION.match(line) and len(line) < 320 and not line.rstrip().endswith((";", ",", ":", ".")):
                pending.append(line)
                continue
            heading = ARTICLE.match(line)
            if pending and heading:
                act["_sections"][f"čl. {heading.group(3)}{heading.group(4)}"] = pending
            elif pending:   # numbered lines not above an article: list items, put back
                out += pending
            pending = []
            out.append(line)
        lines = out
    return lines, notes


def agency_fix(act: dict, articles: list[dict]) -> list[str]:
    """Section titles back into "section"; titles printed on the first line of the text split off; lines of one
    sentence that the PDF breaks joined."""
    notes = []
    if act.get("sections"):
        path: list[str] = []
        part = None
        for a in articles:
            if a.get("part") != part:   # a new chapter (ГЛАВА) starts its own sections
                path, part = [], a.get("part")
            for title in act["_sections"].get(a["article"], []):
                depth = SECTION.match(title).group(1).count(".") + 1
                path = path[:depth - 1] + [title]
            if path:
                a["section"] = " / ".join(path)
        notes.append("Numbered section titles ('1. …', '1.1. …', '1.1.1. …') are recorded in 'section', the levels "
                     "joined by ' / '.")
    if act.get("heading_from_preamble"):   # the title of the first article, read as a second preamble line
        ident, title = act["heading_from_preamble"]
        pre, a = articles[0], next(a for a in articles if a["article"] == ident)
        if pre["article"] != "preambula" or pre["paragraphs"][-1] != title or a.get("heading"):
            raise SystemExit(f"{act['slug']}: no title {title!r} at the end of the preamble")
        a["heading"] = pre["paragraphs"].pop()
        notes.append(f"The title of {ident} ({title!r}) stands between the enacting sentence and the article; kept as "
                     "its heading, not as part of the preamble.")
    for ident, title in act.get("merged_titles", {}).items():
        a = next(a for a in articles if a["article"] == ident)
        first = a.get("heading") or a["paragraphs"][0]
        if not first.startswith(title + " "):
            raise SystemExit(f"{act['slug']}: {ident} does not start with the title {title!r}: {first[:60]!r}")
        rest = first[len(title) + 1:]
        if a.get("heading"):
            a["paragraphs"].insert(0, rest)
        else:
            a["paragraphs"][0] = rest
        a["heading"] = title
    if act.get("merged_titles"):
        notes.append("The PDF prints the title of " + ", ".join(act["merged_titles"]) + " on the line of the article's "
                     "first sentence; split off as the article's heading.")
    joined = []
    for a in articles:
        for k, text in enumerate(a["paragraphs"]):
            out = []
            for line in text.split("\n"):
                if out and not MARKER.match(line):
                    joined.append(f"{a['article']}: {out[-1][-25:]!r} + {line[:25]!r}")
                    out[-1] += " " + line
                else:
                    out.append(line)
            a["paragraphs"][k] = "\n".join(out)
    if joined:
        notes.append(f"Lines of one sentence or item that the PDF breaks (a line inside a paragraph that starts no "
                     f"paragraph or list item) joined with a space ({len(joined)}×): " + "; ".join(joined) + ".")
    return notes


# UO-215/25 (Službeni glasnik Republike Srpske 96/25), page 36 of the Agency's PDF: a scan with no text layer (the other
# 35 pages and the annex have one). Transcribed from a pdf.js rendering, a line per paragraph or list item.
TRANSCRIBED_96_25_P36 = [
    "(3) Издавањем сагласности Агенције за спровођење добровољне ликвидације банке престаје да важи дозвола за рад банке.",
    "(4) О захтјеву из става 2. овог члана Агенција ће одлучити у року од 60 дана од дана пријема захтјева са комплетном "
    "документацијом.",
    "18. Услови и поступак издавања претходне сагласности за продају имовине и обавеза банке или спајање банке у "
    "принудној ликвидацији",
    "Члан 41.",
    "(1) Ликвидациони управник дужан је да прибави сагласност Агенције прије спровођења продаје дијела или цјелокупне "
    "имовине и обавеза или прије продаје или спајања банке.",
    "(2) Продаја и преузимање дијела или цјелокупне имовине и обавеза банке врши се без сагласности депонената, других "
    "повјерилаца и дужника банке.",
    "(3) У случају да ликвидациони управник предложи продају банке, Агенцији доставља:",
    "1) писани извјештај о пословању банке у ликвидацији,",
    "2) приједлог елабората о економској оправданости продаје и",
    "3) приједлог одлуке о продаји банке.",
    "(4) Банка или друго лице овлашћено за обављање тих послова које купује банку у ликвидацији дужно је, уз акте "
    "ликвидационог управника из става 3. овог члана, Агенцији доставити:",
    "1) одлуку надлежног органа управљања о куповини банке у ликвидацији и",
    "2) елаборат о економској оправданости куповине са финансијском процјеном предметног правног посла, са посебним "
    "освртом утицаја куповине на њену финансијску позицију (планирани биланс стања и биланс успјеха).",
    "(5) У случају да ликвидациони управник предложи припајање или спајање банке другој банци, примјењује се у "
    "потпуности поступак и достављају потребни акти наведени у одредбама ове одлуке које регулишу статусне промјене банке.",
    "(6) Рјешење по захтјеву ликвидационог управника за продају, припајање или спајање другој банци или другом лицу "
    "овлашћеном за обављање тих послова Агенција ће донијети у року од 60 дана од дана пријема захтјева са комплетном "
    "документацијом.",
    "ГЛАВА III",
    "ЗАВРШНЕ ОДРЕДБЕ",
    "Члан 42.",
    "Ступањем на снагу ове одлуке престаје да важи Одлука о условима и поступку издавања дозвола, одобрења и сагласности "
    "банкама које обављају дјелатност у Републици Српској бр. УО-358/17, од 28.12.2017. године, УО-318/22, од 21.03.2022. "
    "године, УО-377/22, од 15.11.2022. године и УО-423/23, од 06.04.2023. године („Службени гласник Републике Српске“, "
    "бр. 4/18, 26/22, 117/22 и 35/23).",
    "Члан 43.",
    "Ова одлука ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске.“",
]

# Službeni glasnik Republike Srpske 115/24 (UO-134/24 of 25 December 2024): the Agency posts it as a one-page scan with
# no text layer (Izm1OdlPoslBanLicaPosOdnosSaBankom.pdf). Transcribed from a pdf.js rendering.
TRANSCRIBED_115_24 = (
    "На основу члана 110. Закона о банкама Републике Српске („Службени гласник Републике Српске“, бр. 4/17, 19/18, 54/19 и "
    "63/24), члана 5. став 1. тачка б, члана 20. став 2. тачка б. и члана 37. Закона о Агенцији за банкарство Републике "
    "Српске („Службени гласник Републике Српске“, број 59/13 и 4/17), члана 6. став 1. тачка б. и члана 19. став 1. тачка "
    "б. Статута Агенције за банкарство Републике Српске („Службени гласник Републике Српске“, број 63/17), Управни одбор "
    "Агенције за банкарство Републике Српске, на 13. сједници одржаној дана 25.12.2024. године доноси\n"
    "ОДЛУКУ О ИЗМЈЕНИ ОДЛУКЕ О ПОСЛОВАЊУ БАНАКА СА ЛИЦИМА У ПОСЕБНОМ ОДНОСУ СА БАНКОМ\n"
    "Члан 1.\n"
    "У Одлуци о пословању банака са лицима у посебном односу са банком („Службени гласник Републике Српске“ број 109/24) "
    "члан 3. став 1. тачка 3. мијења се и гласи:\n"
    "„3) да банка може без претходног одобрења надзорног одбора обављати пословне трансакције по основу закљученог "
    "правног посла са лицем у посебном односу које не доводе до настанка изложености банке према том лицу у току једне "
    "године у укупном износу до 100.000,00 КМ ако је у питању физичко лице или 250.000,00 КМ ако је у питању правно лице.“\n"
    "Члан 2.\n"
    "Ова одлука ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске“.\n"
    "Број: УО-134/24\nДатум, 25.12.2024. год.\nПРЕДСЈЕДНИК УПРАВНОГ ОДБОРА\nДејан Кустурић"
)

ACTS = {
    "state-aml-rulebook": {
        "jurisdiction": "state",
        "rank": "bylaw",
        "slug": "pravilnik-o-provodjenju-zakona-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
        "title": "Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
        "gazette": "Službeni glasnik BiH 8/26",
        "published": {"issue": "8/26", "date": "2026-02-03", "source": BIH_TOC},
        "url": SL + "dqohz4nh78h771NRZTYCg=",
        "start": "Na osnovu člana 17. i člana 22. stav 1. Zakona o Vijeću ministara",
        "end": "VM broj 216/25",
        "layout": {"preamble_start": "Na osnovu"},
        "amendments": [],
        "notes": [
            "Bylaw of the Council of Ministers of BiH (98th session, 29 December 2025, VM broj 216/25), on the proposal of "
            "the Ministry of Security, under Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti 13/24 "
            "čl. 101 st. 1; Službeni glasnik BiH 8/26 (3. 2. 2026); in force on the eighth day after publication (čl. 48). "
            + STATE_SCOPE,
            "It replaces the Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih "
            "aktivnosti 41/15 (amended 24/23), adopted under the repealed law 47/14; see its final provisions.",
            SL_SOURCE.format("8/26"),
            STATE_TOC,
        ],
    },
    "state-aml-npo": {
        "jurisdiction": "state",
        "rank": "bylaw",
        "slug": "uputstvo-o-primjeni-ciljanih-i-proporcionalnih-mjera-prema-rizicnim-neprofitnim-organizacijama-s-ciljem-"
                "sprecavanja-zloupotrebe-neprofitnih-organizacija-za-finansiranje-teroristickih-aktivnosti",
        "title": "Uputstvo o primjeni ciljanih i proporcionalnih mjera prema rizičnim neprofitnim organizacijama s ciljem "
                 "sprečavanja zloupotrebe neprofitnih organizacija za finansiranje terorističkih aktivnosti",
        "gazette": "Službeni glasnik BiH 35/26",
        "published": {"issue": "35/26", "date": "2026-05-19", "source": BIH_TOC},
        "url": SL + "d3LQnldnmaU=",
        "start": "Na osnovu člana 84. stav (2) Zakona o sprečavanju pranja novca",
        "end": "VM broj 83/26",
        "layout": {"preamble_start": "Na osnovu"},
        "amendments": [],
        "notes": [
            "Instruction of the Council of Ministers of BiH (108th session, 15 April 2026, VM broj 83/26), on the proposal "
            "of the Ministry of Justice, under Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti "
            "13/24 čl. 84 st. 2; Službeni glasnik BiH 35/26 (19. 5. 2026); in force on the eighth day after publication "
            "(čl. 27). " + STATE_SCOPE,
            SL_SOURCE.format("35/26"),
            "Kept as printed: čl. 13 numbers its paragraphs (1), (3), (4), (5), (6) (no (2); point h) of st. (1) is "
            "followed by st. (3)), and čl. 19 (1), (2), (3), (3), (4), (5).",
            STATE_TOC,
        ],
    },
    "fbih-licence": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-banke",
        "title": "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke",
        "gazette": "Službene novine Federacije BiH 90/17",
        "published": {"issue": "90/17", "date": "2017-11-22", "source": FBIH_TOC},
        "url": FBA + "/images/banke_podzakonski_2/Odluka_Izdavanje_i_ukidanje_bankarske_dozvole_bos.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "start": "Na osnovu člana 5. stav (1) tačka h)",
        "end": "Broj: U.O.-10-2/17",
        "drop": [("ODLUKU", "A - OPĆE ODREDBE")],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "merged_titles": {"čl. 1": "Predmet odluke", "čl. 2": "Cilj odluke", "čl. 6": "Podnošenje zahtjeva",
                          "čl. 17": "Stavljanje van snage", "čl. 18": "Stupanje na snagu"},
        "amendments": [],
        "also": [FBA + "/bs/odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-"
                       "bankebr-sluzbene-novine-federacije-bih-br9017"],
        "notes": [
            "Adopted at the session of 8 November 2017 (broj U.O.-10-2/17) under Zakon o Agenciji za bankarstvo FBiH "
            "čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c and Zakon o bankama 27/17 čl. 10, 13 and 248; Službene novine "
            "Federacije BiH 90/17 (22. 11. 2017); in force on the eighth day after publication (čl. 18). It replaced the "
            "Uputstvo za licenciranje i druge saglasnosti (čl. 17). " + FBA_SCOPE,
            FBA_SOURCE.format("page of the decision, PDF /images/banke_podzakonski_2/Odluka_Izdavanje_i_ukidanje_"
                              "bankarske_dozvole_bos.pdf"),
            "Kept as printed: čl. 7 numbers its paragraphs (1), (3), (4); the list of st. (1) ends with point r) and "
            "st. (3) follows (no (2) in the PDF).",
            "The questionnaire for candidates (Prilog 1, 'Upitnik') printed after the signature is not ingested. "
            "'lј' and 'nј' are typed with the Cyrillic 'ј' in some words ('upravlјanje', 'obavlјanje'), as in the PDF; "
            "kept.",
            "Adopted under the Zakon o bankama as it stood in 27/17; the law was amended by 22/25 and 59/26 and this "
            "decision was not amended since: where it cites the law, read it with corpus/fbih/zakon-o-bankama.",
            FBA_TOC.format("no act amending or repealing this decision"),
        ],
    },
    "fbih-related": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-uslovima-i-ogranicenjima-u-obavljanju-poslova-s-licima-u-posebnom-odnosu-s-bankom-i-obavezi-"
                "banke-o-obavjestavanju-agencije-za-bankarstvo-federacije-bosne-i-hercegovine",
        "title": "Odluka o uslovima i ograničenjima u obavljanju poslova s licima u posebnom odnosu s bankom i obavezi "
                 "banke o obavještavanju Agencije za bankarstvo Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 89/24",
        "published": {"issue": "89/24", "date": "2024-11-13", "source": FBIH_TOC},
        "url": FBA + "/upload/docs/2_odluka_o_usl_i_ogr_lica_u_pos_odnosu_i_obav_obavj_bos_05_11_24_mZG.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "start": "Na osnovu čl. 93. i 129. Zakona o bankama",
        "end": "Broj: U.O.-29-04/24",
        "drop": [("ODLUKU", "I. OPĆE ODREDBE")],
        "layout": {"preamble_start": "Na osnovu"},
        "amendments": [],
        "also": [FBA + "/bs/odluka-o-uslovima-i-ogranicenjima-u-obavljanju-poslova-s-licima"],
        "notes": [
            "Adopted at the session of 5 November 2024 (broj U.O.-29-04/24) under Zakon o bankama 27/17 čl. 93 and 129; "
            "Službene novine Federacije BiH 89/24 (13. 11. 2024); in force on the eighth day after publication, applied "
            "from 31 December 2024 (čl. 8). On that day the Odluka o poslovanju banke sa licima u posebnom odnosu s bankom "
            "81/17 ceased to apply (čl. 7). " + FBA_SCOPE,
            FBA_SOURCE.format("PDF /upload/docs/2_odluka_o_usl_i_ogr_lica_u_pos_odnosu_i_obav_obavj_bos_05_11_24_mZG.pdf"),
            "Adopted under the Zakon o bankama as it stood in 27/17 (its preamble cites 27/17 only); the law was amended by "
            "22/25 and 59/26: read the decision's references to it (čl. 2 tač. v, čl. 30, 93, 129) with "
            "corpus/fbih/zakon-o-bankama.",
            FBA_TOC.format("no act amending or repealing this decision"),
        ],
    },
    "rs-aml": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
        "title": "Одлука о управљању ризиком од прања новца и финансирања терористичких активности",
        "gazette": "Službeni glasnik Republike Srpske 22/24",
        "published": {"issue": "22/24", "date": "2024-03-08", "source": RS_TOC},
        "url": ABRS + "2024/03/OdlUprRizSPNFTA.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "start": "На основу члана 5. став 1. тачка б",
        "end": "Број: УО-60/24",
        "drop": [("ОДЛУКУ", "1. Опште одредбе")],
        "layout": {"preamble_start": "На основу", "title_below": True},
        "amendments": [],
        "also": ["https://abrs.ba/o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti/"],
        "notes": [
            "Broj УО-60/24; Službeni glasnik Republike Srpske 22/24 (8. 3. 2024). " + ABRS_SCOPE + " It implements, for the obliged entities the Agency supervises (banks, microcredit "
            "organisations, leasing companies and others it names in čl. 3), the state Zakon o sprečavanju pranja novca i "
            "finansiranja terorističkih aktivnosti 13/24 (corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-"
            "teroristickih-aktivnosti), which makes the entity banking agencies supervisors (čl. 93 of that law).",
            ABRS_SOURCE.format("'О спречавању прања новца и финансирања терористичких активности', PDF "
                               "/wp-content/uploads/2024/03/OdlUprRizSPNFTA.pdf"),
            "Article 1 lists the decision's subjects as items '(1)' … '(5)' after an introductory sentence; the items are "
            "kept as printed, each its own entry of 'paragraphs' after the sentence (the splitter reads '(n)' as a "
            "paragraph number).",
            ABRS_TOC.format("no act amending or repealing this decision"),
        ],
    },
    "rs-licence": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-uslovima-i-postupku-izdavanja-dozvola-odobrenja-i-saglasnosti-bankama-koje-obavljaju-"
                "djelatnost-u-republici-srpskoj",
        "title": "Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају дјелатност "
                 "у Републици Српској",
        "gazette": "Službeni glasnik Republike Srpske 96/25, 18/26",
        "published": {"issue": "96/25", "date": "2025-11-07", "source": RS_TOC},
        "url": ABRS + "2025/11/UO215OdlSaglLicenciranje04112025.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "insert": ("Прилог 1.", 36, TRANSCRIBED_96_25_P36),
        "sections": True,
        "start": "На основу чл. 13, 15, 20",
        "end": "Прилог 1.",
        "drop": [("ОДЛУКУ", "ГЛАВА I")],
        "joins_division": ["ИЗДАВАЊЕ, ОДБИЈАЊЕ ИЗДАВАЊА И ОДУЗИМАЊЕ ДОЗВОЛА, ОДОБРЕЊА И"],
        "layout": {"preamble_start": "На основу"},
        "amendments": [
            {"act": "18/26", "file": "18-26.pdf", "url": ABRS + "2026/03/UO254Izm1OdlSaglLicenciranje25022026.pdf"},
        ],
        "also": ["https://abrs.ba/category/podzakonski-akti/pod-banke/izdavanje-dozvole-za-rad/"],
        "notes": [
            "Decision of the Agency's Управни одбор (21st session, 4 November 2025, broj УО-215/25) under Zakon o bankama "
            "Republike Srpske čl. 13, 15, 20 … 267; Službeni glasnik Republike Srpske 96/25 (7. 11. 2025); in force on the "
            "eighth day after publication (čl. 43). It replaced the decision of the same title 4/18, 26/22, 117/22, 35/23 "
            "(čl. 42). " + ABRS_SCOPE,
            ABRS_SOURCE.format("'О условима и поступку издавања дозвола, одобрења и сагласности банкама', PDFs "
                               "/wp-content/uploads/2025/11/UO215OdlSaglLicenciranje04112025.pdf and, for the amendment, "
                               "/2026/03/UO254Izm1OdlSaglLicenciranje25022026.pdf"),
            "The questionnaire (Прилог 1, 'Упитник') printed after the articles is not ingested. In the PDF it stands "
            "between čl. 40 and the scanned last page; the order of the text is kept as the act numbers it.",
            "Not an official consolidated text: the Одлука о измјенама … (УО-254/26 of 25 February 2026; Službeni glasnik "
            "Republike Srpske 18/26, 3. 3. 2026, the act list naming it among the Agency's acts of that issue; in force on "
            "the eighth day after publication, its čl. 3) applied by scripts/corpus/banking_bylaws.py (amend.py).",
            ABRS_TOC.format("only the amending decision 18/26"),
        ],
    },
    "rs-related": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-poslovanju-banaka-sa-licima-u-posebnom-odnosu-sa-bankom",
        "title": "Одлука о пословању банака са лицима у посебном односу са банком",
        "gazette": "Službeni glasnik Republike Srpske 109/24, 115/24",
        "published": {"issue": "109/24", "date": "2024-12-17", "source": RS_TOC},
        "url": ABRS + "2024/12/OdlPoslBanLicaPosOdnosSaBankom.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "start": "На основу члана 110. Закона о банкама",
        "end": "Број: УО-124/24",
        "drop": [("О Д Л У К У", "Предмет")],
        "layout": {"preamble_start": "На основу", "title_above": True},
        "heading_from_preamble": ("čl. 1", "Предмет"),
        "amendments": [
            {"act": "115/24", "file": "115-24.pdf", "url": ABRS + "2025/01/Izm1OdlPoslBanLicaPosOdnosSaBankom.pdf",
             "transcription": TRANSCRIBED_115_24},
        ],
        "also": ["https://abrs.ba/category/podzakonski-akti/pod-banke/"],
        "notes": [
            "Decision of the Agency's Управни одбор (broj УО-124/24 of 10 December 2024) under Zakon o bankama Republike "
            "Srpske čl. 110; Službeni glasnik Republike Srpske 109/24 (17. 12. 2024); in force on the eighth day after "
            "publication, applied from 31 December 2024; from then the decision of the same subject 15/18, 99/20 ceased to "
            "apply (čl. 5). " + ABRS_SCOPE,
            ABRS_SOURCE.format("'О пословању банака са лицима у посебном односу са банком', PDF "
                               "/wp-content/uploads/2024/12/OdlPoslBanLicaPosOdnosSaBankom.pdf"),
            "Not an official consolidated text: the Одлука о измјени … (УО-134/24 of 25 December 2024; Službeni glasnik "
            "Republike Srpske 115/24, 30. 12. 2024; in force on the eighth day after publication) applied by "
            "scripts/corpus/banking_bylaws.py (amend.py). The Agency posts it as a one-page scan with no text layer "
            "(/wp-content/uploads/2025/01/Izm1OdlPoslBanLicaPosOdnosSaBankom.pdf); it was rendered and transcribed "
            "(TRANSCRIBED_115_24), and the inserted text checked against that transcription.",
            "Reading of 115/24: its čl. 1 replaces 'члан 3. став 1. тачка 3.' as a whole ('мијења се и гласи') with a "
            "single point; so the old point 3 with its two sub-points (1. transactions up to 100.000,00 / 250.000,00 KM, "
            "2. co-financing contracts with a person in a special relationship) is replaced and the second sub-point is "
            "gone.",
            ABRS_TOC.format("only the amending decision 115/24"),
        ],
    },
}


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
