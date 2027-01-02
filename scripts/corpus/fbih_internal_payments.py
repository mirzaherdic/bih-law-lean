#!/usr/bin/env python3
"""Ingests the FBiH acts on internal payments, cash payments and payment transactions (MH-3146).

  python3 scripts/corpus/fbih_internal_payments.py [--offline] [--only SLUG]

The texts are the Federal Ministry of Finance's DOCX files ('Zakoni', https://www.fmf.gov.ba/Content/Read/zakoni), its unofficial consolidations
where an act was amended. Each file is checked against its SHA-256, so a changed file stops the build. Three layouts: 'act' (fetch_act's
split), 'titled' (law 32/00: a title line under each heading, paragraphs '1)' or '(1)'), 'points' (instructions divided into points '1.' …, kept as
'čl. 1' …). Every word of the source is checked to be in the entries. Python 3 standard library only.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import legal_domains  # noqa: E402

ISSUE = "MH-3146"
PAGE = "https://www.fmf.gov.ba/Content/Read/zakoni"
OPEN = "https://www.fmf.gov.ba/Content/Open/"
READ = "gazette_toc.py --gazette fbih --from 2000 --to 2026, read 2027-01-01 up to issue 101/26"
LISTS = (f"Act lists of Službene novine FBiH on sluzbenilist.ba ({READ}): no amendment but those named here. Issues 2012/072, 2018/090, 2019/059, 061, "
         "2022/004 and 005 were not conclusive.")
CONSOLIDATED = ("Text: the Federal Ministry of Finance's DOCX file (fmf.gov.ba, 'Zakoni'), headed 'prečišćena neslužbena verzija'; the project did not apply the amendments. The gazette pages need a "
                "subscription and were not read.")
RETYPED = "Text: the Federal Ministry of Finance's DOCX file (fmf.gov.ba, 'Zakoni'), retyped, not the gazette page. The gazette pages need a subscription and were not read."
CONSOLIDATION = {"status": "unofficial", "by": "Federal Ministry of Finance", "by_bs": "Federalno ministarstvo finansija", "label": "prečišćena neslužbena verzija",
                 "evidence": "headed 'prečišćena neslužbena verzija'"}
UNDER = ("Federal Ministry of Finance, under čl. 38 of the Zakon o platnim transakcijama 32/00, 28/03. The Zakon o platnim uslugama 59/26 ends that law on the day its application starts (its čl. 138, 139: six months "
        "after 13. 8. 2026); čl. 136 st. 1 orders a new act on payment orders in three months. None is in the act lists to 101/26")
BASE = UNDER + ", and no act names the end of this one."
POINTS = "Divided into points '1.', '2.' …, cited 'tačka 3. ovog uputstva'; kept as 'čl. 1' …, the number not repeated in the text."


def listed(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": f"act list of Službene novine FBiH {issue} on sluzbenilist.ba (gazette_toc.py, {ISSUE})"}


ACTS = [
    {
        "slug": "zakon-o-unutrasnjem-platnom-prometu", "title": "Zakon o unutrašnjem platnom prometu", "rank": "law", "layout": "act",
        "file": "100979?n=Zakon_o_unutrašnjem_platnom_prometu.docx", "sha": "d6abad730ffb9952e995d72d17efa93d2074dbe29c48c4ee83d1ae9fe12a9f77",
        "gazette": "48/15, 79/15 (ispravka), 4/21", "published": listed("48/15", "2015-06-24"), "articles": 54, "start": "I. OSNOVNE ODREDBE", "consolidated": True,
        "notes": [
            "No longer in force: the Zakon o računima za plaćanje 59/26 (čl. 68, 69) ended it on 13. 8. 2026. That law (corpus/fbih/zakon-o-racunima-za-placanje) keeps the older bylaws until new ones are made, where they do not contradict it (čl. 66 st. 3, 67 st. 4).",
            "4/21 (19. 1. 2021) inserted čl. 4a, 8a, 8b, 8c, 9a, 12a, 12b, 38a, 38b and 41a and changed čl. 7 st. 2, 9 st. 1 and 38; 79/15 (14. 10. 2015) corrects čl. 40 st. 5 of the Bosnian text.",
            "Checked: compared word by word with 48/15 as published (the Tax Administration's PDF on pufbih.ba), every difference is a change that 79/15 or 4/21 orders, letter case aside. 4/21 was read in its Croatian text, so its "
            "inserted articles are compared by meaning.",
            "Čl. 42 gives this law precedence over other laws on payments, čl. 39 of the Zakon o platnim transakcijama 32/00 gives it to that law.",
            "Kept as printed: čl. 12a st. 1 has no item d), as in 4/21; čl. 38 st. 5, 7 and 9 cite st. 3, 5 and 7, where the offences are in st. 4, 6 and 8 (and no responsible person is fined for st. 2); čl. 38 st. 2 'Stav', 'St.', 'Ovog' in "
            "capitals; čl. 12a st. 1 tač. n 'ovoga stavka'; čl. 32 st. 2 'je Dozvoljeno'; čl. 14 st. 2 'stava 1.' and čl. 8 st. 1 'stav 4.' without brackets.",
        ],
        "validity": {
            "in_force": {"date": "2015-07-02", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 44", "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u"},
            "applies_from": {"date": "2015-07-02", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 44", "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u"},
            "ends": {
                "date": "2026-08-13", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 69", "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u",
                "repealed_by": {"act": "fbih/zakon-o-racunima-za-placanje", "article": "čl. 68", "words": "Stupanjem na snagu ovog zakona prestaje da važi Zakon o unutrašnjem platnom prometu",
                                "published": {**listed("59/26", "2026-08-05"), "source": "act list of Službene novine FBiH 59/26 on sluzbenilist.ba (gazette_toc.py, MH-3419)"}}},
            "issue": ISSUE,
            "note": "The dates are those of the law as first published; the wording of 4/21 is in force from 27 January 2021, čl. 4a st. 3 applied six months later (4/21, final article). The amending acts are not in the corpus.",
        },
    },
    {
        "slug": "uredba-o-uslovima-i-nacinu-placanja-gotovim-novcem", "title": "Uredba o uslovima i načinu plaćanja gotovim novcem", "rank": "bylaw", "layout": "act",
        "file": "100980?n=Uredba_o_uslovima_i_načinu_plaćanja_gotovim_novcem.docx", "sha": "c3e3cbc71ac42edc28bdd3877349c1ae362ebb6bf14beffc892dc697fab6d6c7",
        "gazette": "72/15, 82/15", "published": listed("72/15", "2015-09-18"), "articles": 11, "start": "Član 1.", "consolidated": True,
        "notes": [
            "Government of the Federation of BiH, under čl. 15 st. 2 of the Zakon o unutrašnjem platnom prometu 48/15. That law ended on 13. 8. 2026 (Zakon o računima za plaćanje 59/26, čl. 68); the decree is applied until the "
            "Government makes a new one under čl. 36 st. 8 of 59/26, where it does not contradict that law (59/26 čl. 66 st. 1, 3). No new decree is in the act lists to 101/26.",
            "82/15 (23. 10. 2015) is in force from the day after its publication. Checked: compared word by word with 72/15 as published (the Tax Administration's PDF on pufbih.ba), every difference is a change that 82/15 orders.",
            "Kept as printed: the first paragraph of čl. 8 has no '(1)', though st. 3 cites 'stav (1)'; čl. 10 st. 1 tač. f cites čl. 4 for the cash limit, which čl. 7 sets too; čl. 10 st. 1 'prekšaj'; čl. 3 st. 1 tač. i ends with 'i' though "
            "tač. k follows tač. j.",
        ],
    },
    {
        "slug": "zakon-o-platnim-transakcijama", "title": "Zakon o platnim transakcijama", "rank": "law", "layout": "titled",
        "file": "101015?n=Zakon_o_platnim_transakcijama.docx", "sha": "0edc43415545eb90f09bf0ad424ff81217fcb57067f785a9a9aea8b147f5d983",
        "gazette": "32/00, 28/03", "published": listed("32/00", "2000-08-30"), "articles": 40, "start": "I - OPĆE ODREDBE", "consolidated": True, "untitled": ["36", "38"],
        "replace": [("treću stranu.U skladu", "treću stranu. U skladu"), ("s krajnjom nepažnjom,odgovorna", "s krajnjom nepažnjom, odgovorna"), ("jednosta- vnim", "jednostavnim"), ('1)"Račun"', '1) "Račun"')],
        "notes": [
            "In force until the Zakon o platnim uslugama 59/26 starts to apply (its čl. 138, 139; ingest: MH-3142).",
            "28/03 was published on 26. 6. 2003. Its text and the gazette pages of 32/00 were not found, so the consolidation is not checked against them.",
            "Čl. 39 gives this law precedence over the law on internal payments, čl. 42 of the Zakon o unutrašnjem platnom prometu 48/15 (in force to 12. 8. 2026) gives it to that law. The law of 2000 that čl. 39 names ended with 56/04.",
            "Paragraphs are printed '1)' in čl. 4 to 29 and 38, '(1)' in čl. 13, 30 to 37; points of čl. 2 and 29 '1)'.",
            "Kept as printed: the title of čl. 5 breaks off ('Unutarbankarski transfer (intra) i'); čl. 35 has a '(1)' and no st. 2; 'Član 39' without a full stop; čl. 36 and 38 without a title; capital 'I' for 'i' in čl. 1; 'credita' and 'credit'; čl. 7 st. 2 'stava jedan'.",
        ],
        "validity": {
            "in_force": {"date": "2000-09-07", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 40", "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u"},
            "applies_from": {"date": "2000-09-07", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 40", "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u"},
            "ends": {
                "unknown": "it ends on the day the Zakon o platnim uslugama 59/26 starts to apply (its čl. 138), 'nakon isteka šest mjeseci' from 13 August 2026 (čl. 139), which leads to 13 or 14 February 2027; validity.py has no rule that counts months",
                "decided_by": "a month-counting rule in scripts/corpus/validity.py, or an official statement of the day"},
            "issue": ISSUE,
        },
    },
    {
        "slug": "uputstvo-o-formi-i-sadrzaju-naloga-za-placanje-i-procedurama-za-izvrsenje-platnih-transakcija",
        "title": "Uputstvo o formi i sadržaju naloga za plaćanje i procedurama za izvršenje platnih transakcija", "rank": "bylaw", "layout": "points",
        "file": "101021?n=Uputstvo_o_formi_i_sadržaju_naloga_za_plaćanje_i_procedurama_za_izvršenje_platnih_transakcija-pnv.docx",
        "sha": "0b418f06d44313476f55bf193f652d6badd7e7d998aa9f3c919845418eae5817",
        "gazette": "55/00, 2/01, 45/02, 7/04, 11/04 (ispravka), 30/19", "published": listed("55/00", "2000-12-27"), "articles": 10, "start": "I - OPĆE OREDBE", "consolidated": True, "first_unnumbered": True,
        "replace": [("informa- cionom", "informacionom"), ('sa"račun primaoca"', 'sa "račun primaoca"')],
        "notes": [
            BASE, POINTS,
            "The opening sentence under 'I - OPĆE OREDBE' has no number in the file; it is kept as 'čl. 1', since the next point is 2.",
            "Point 4 holds the whole of part III: two lists '1)' and '2)' whose sub-points 1, 2, 2a, 3, 4, 4a, 5, 6 and 1, 2 are its paragraphs, so 'tačka 2) 1.' is the sub-point 1 under '2) Elektronska forma platnog naloga'. Points 5 to 10 follow in part IV.",
            "Tables of sub-points '1) 3.' (fields of the form) and '2) 2.' (SWIFT and SEPA format) are written line by line, cell after cell.",
            "Not ingested: the pictures of the forms (sub-points '1) 1.', '1) 4a.' and '2) 1.').",
            "Amendments: 2/01 (27. 1. 2001), 45/02 (20. 9. 2002), 7/04 (6. 2. 2004), 11/04 (27. 2. 2004, correction), 30/19 (8. 5. 2019). Their texts were not found.",
            "Kept as printed: 'OREDBE'; 'pupunjen', 'proslijeđuje'; sub-point '1) 6.' has items a) to g) and i), and its item b) lists codes 0 to 3 where the table names 0 to 2; sub-point '1) 4.' cites 'poglavlja II, tačka 3.'.",
        ],
    },
    {
        "slug": "instrukcija-o-strukturi-racuna-za-obavljanje-platnih-transakcija", "title": "Instrukcija o strukturi računa za obavljanje platnih transakcija", "rank": "bylaw", "layout": "lines",
        "file": "101018?n=Instrukcija_o_strukturi_računa_za_obavljanje_platnih_transakcija.docx", "sha": "478c9f3f9e62659ba8a330440ec5cf945bc41aacd8d88d73f785ad2e6277c5d8",
        "gazette": "52/00", "published": listed("52/00", "2000-12-12"),
        "articles": 5, "start": "Član 1.",
        "items": r"(XXX YYY|\d+\. korak:|\d+\) slučaj|transakcijski račun broj)",
        "notes": [
            UNDER + ".",
            "No longer in force: the Ministry's Pravilnik o primjeni pojedinih odredbi Zakona o računima za plaćanje 99/26 (corpus/fbih/pravilnik-o-primjeni-pojedinih-odredbi-zakona-o-racunima-za-placanje, čl. 51, 52) ended it on 1. 1. 2027; "
            "its Prilog I sets the structure of the account anew.",
            "Paragraphs are printed without numbers and cited by position; the steps of the calculation and the two worked examples are list items of čl. 2.",
            "Kept as printed: in the second example of čl. 2, step 4, '6000123458600' lacks a zero of step 1's number.",
        ],
        "validity": {
            "in_force": {"date": "2000-12-13", "evidence": "text", "article": "čl. 5", "words": "Ova instrukcija stupa na snagu narednog dana od dana objave", "note": "the day after the publication of 52/00 (2000-12-12)"},
            "applies_from": {"date": "2000-12-13", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 5", "words": "Ova instrukcija stupa na snagu narednog dana od dana objave"},
            "ends": {
                "date": "2027-01-01", "evidence": "text", "article": "čl. 52", "words": "a primjenjivat će se od 1.1.2027. godine",
                "repealed_by": {"act": "fbih/pravilnik-o-primjeni-pojedinih-odredbi-zakona-o-racunima-za-placanje", "article": "čl. 51",
                                "words": "Početkom primjene ovog pravilnika prestaje da važi Instrukcija o strukturi računa za obavljanje platnih transakcija",
                                "published": {**listed("99/26", "2026-12-18"), "source": "act list of Službene novine FBiH 99/26 on sluzbenilist.ba (gazette_toc.py, MH-3419)"}}},
            "issue": "MH-3419",
        },
    },
    {
        "slug": "uputstvo-o-obavezi-banke-prilikom-otvaranja-bankovnog-racuna-za-obavljanje-unutrasnjih-platnih-transakcija",
        "title": "Uputstvo o obavezi banke prilikom otvaranja bankovnog računa za obavljanje unutrašnjih platnih transakcija", "rank": "bylaw", "layout": "points",
        "file": "101020?n=Uputstvo_o_obavezi_banke_prilikom_otvaranja_bankovnog_računa_za_obavljanje_unutrašnjih_platnih_transakcija.docx",
        "sha": "f5f4db0d96a83c4c874c1f0fb81755b302f7c886d7ed74a655d8fabbb58bcebd",
        "gazette": "56/00, 46/03", "published": listed("56/00", "2000-12-29"), "articles": 7, "start": "1. ", "consolidated": True,
        "notes": [
            BASE, POINTS,
            "The act lists show two more amendments that the file's heading does not name: 9/01 (23. 3. 2001) and 28/01 (3. 7. 2001). Their texts were not found, so whether the consolidation holds them is not known. 46/03 was published on 12. 9. 2003.",
            "Transitional by content: it moves the clients' accounts from the Zavod za platni promet to the banks from 5. 1. 2001, with dates to 31. 12. 2003.",
            "Kept as printed: point 2 'utvrditi' for 'utvrdi', 'zahtijev'.",
        ],
    },
    {
        "slug": "uputstvo-o-uspostavljanju-jedinstvenog-registra-imaoca-racuna-u-komercijalnim-bankama",
        "title": "Uputstvo o uspostavljanju Jedinstvenog registra imaoca računa u komercijalnim bankama, te sadržaju i načinu vođenja registra računa u Federaciji Bosne i Hercegovine", "rank": "bylaw", "layout": "points",
        "file": "101019?n=Uputstvo_o_uspostavljanju_jedinstvenog_registra_imaoca_računa_u_komercijalnim_bankama_te_sadržaju_i_načinu_vođenja_registra_računa_u_FBiH_14.docx",
        "sha": "73833769816ca07d17f6421796c4ff09e2459260fdc7ba72a64320fb9ba3727b",
        "gazette": "14/01", "published": listed("14/01", "2001-04-24"), "articles": 10, "start": "I - OPĆE ODREDBE", "replace": [("3.U registar", "3. U registar"), ("djelatnosti , otvoreni", "djelatnosti, otvoreni")],
        "notes": [
            BASE, POINTS,
            "No act in the lists ends it, but a later register has taken its place: čl. 9 of the Zakon o unutrašnjem platnom prometu 48/15 gave the register of accounts to the FIA, this act leaves it to the Tax Administration. Whether anything of it still applies is for the candidate search.",
            "Point 9 cites the Uputstvo o otvaranju i zatvaranju računa za obavljanje platnih transakcija i vođenje evidencije 55/00 (amended by 61/05, 62/11), replaced by the instructions of 83/15, which 100/26 ended.",
        ],
    },
    {
        "slug": "instrukcija-o-strukturi-i-upotrebi-medjunarodnog-broja-bankovnog-racuna-iban", "title": "Instrukcija o strukturi i upotrebi međunarodnog broja bankovnog računa (IBAN)", "rank": "bylaw", "layout": "lines",
        "file": "101016?n=Instrukcija_o_strukturi_i_upotrebi_međunarodnog_broja_bankovnog_računa_(IBAN).docx", "sha": "2604512d31d366985119d85566822ecb32602bf292036c611ed9e94d51d88dca",
        "gazette": "4/07", "published": listed("4/07", "2007-01-22"), "articles": 8, "start": "Član 1.", "items": r"([a-c]1?\) )", "annex": "Prilog broj: 1",
        "notes": [
            BASE, "Paragraphs are printed without numbers and cited by position. The Prilog broj 1 (calculation and check of the control number, table of letters) is the entry 'Prilog 1', one line of the source per line.",
            "The Central Bank published its own instruction of the same title, Službeni glasnik BiH 43/09 (2. 6. 2009; also listed in Službene novine FBiH 38/09 of 10. 6. 2009). Its text was not found in the searches of this issue; whether it takes the place of this act is open.",
            "Kept as printed: čl. 2 st. 2 'stava 1. ove tačke'; Prilog 1 'BBBPPPKKKKKKKKCCBAOO' with the letter O for zero and '(97+l)' with the letter l.",
        ],
    },
]


def squeeze(text: str) -> str:
    return re.sub(r"\s+", "", text)


def download(act: dict) -> bytes:
    """The server answers only a request that names the page it is linked from."""
    number, name = act["file"].split("?n=")
    request = urllib.request.Request(OPEN + number + "?n=" + urllib.parse.quote(name), headers={"User-Agent": "Mozilla/5.0", "Referer": PAGE})
    with urllib.request.urlopen(request, timeout=60) as answer:
        return answer.read()


def attach(paragraphs: list[str], line: str, new: bool) -> None:
    if new or not paragraphs:
        paragraphs.append(line)
    else:
        paragraphs[-1] += "\n" + line


def split_titled(lines: list[str], untitled: list[str]) -> list[dict]:
    """Law 32/00: 'Član N.' with the title on the next line. '1)' opens a paragraph, but after an opening sentence that ends with ':' a list item."""
    out, part = [], ""
    for i, line in enumerate(lines):
        if found := re.fullmatch(r"Član (\d+)\.?", line):
            out.append({"article": f"čl. {found[1]}", "part": part, "heading": "" if found[1] in untitled else lines[i + 1], "paragraphs": []})
        elif re.match(r"[IVX]+ - [A-ZČĆŠŽĐ]", line):
            part = line
        elif re.fullmatch(r"Član \d+\.?", lines[i - 1]) and out[-1]["heading"]:
            continue
        else:
            old = out[-1]["paragraphs"]
            listing = bool(old) and not re.match(r"\(?1\) ", old[0]) and old[0].split("\n")[0].endswith(":")
            numbered = re.match(r"\(?\d+\) ", line) and not listing
            unnumbered = out[-1]["article"] == "čl. 39"
            attach(old, line, bool(numbered or unnumbered))
    return out


def split_points(lines: list[str], first_unnumbered: bool) -> list[dict]:
    """Points '1. …'; in part III of 55/00 the sub-points start again at 1, so a point counts only when it is the next number of its part."""
    out, part, sub = [], "", False
    for line in lines:
        if re.match(r"[IVX]+ - [A-ZČĆŠŽĐ]", line):
            part, sub = line, False
            continue
        found = re.match(r"(\d+)\. ?(.*)", line)
        if first_unnumbered and not out:
            out.append({"article": "čl. 1", "part": part, "heading": "", "paragraphs": [line]})
        elif found and not sub and int(found[1]) == len(out) + 1:
            titled = part.startswith("II - VRSTE")   # a short title after the number, the text on the next line
            out.append({"article": f"čl. {found[1]}", "part": part, "heading": found[2] if titled else "", "paragraphs": [] if titled else [found[2]]})
            sub = part.startswith("III - FORMA")
        elif sub:
            attach(out[-1]["paragraphs"], line, bool(re.match(r"\d+[a-z]?\. |[12]\) (Pisana forma obrasca|Elektronska forma platnog)", line)))
        else:
            old = out[-1]["paragraphs"]
            attach(old, line, bool(old) and not old[-1].split("\n")[0].endswith(":"))
    return out


def split_lines(lines: list[str], items: str, annex: str | None) -> list[dict]:
    """Articles without titles whose unnumbered lines are paragraphs, except the list items `items`; an annex in one entry."""
    out = []
    for line in lines:
        if found := re.fullmatch(r"Član (\d+)\.", line):
            out.append({"article": f"čl. {found[1]}", "part": "", "heading": "", "paragraphs": []})
        elif line == annex:
            out.append({"article": "Prilog 1", "part": "", "heading": "", "paragraphs": []})
        else:
            attach(out[-1]["paragraphs"], line, out[-1]["article"] != "Prilog 1" and not re.match(items, line))
    return out


def build(act: dict, offline: bool) -> None:
    slug = act["slug"]
    folder = fetch_act.ROOT / "corpus" / "fbih" / slug
    path = folder / "raw" / act["file"].split("?n=")[1]
    raw = path.read_bytes() if offline else download(act)
    if hashlib.sha256(raw).hexdigest() != act["sha"]:
        raise SystemExit(f"{slug}: the file changed (SHA-256 {hashlib.sha256(raw).hexdigest()}); read it again")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    lines = [re.sub(r"\s+", " ", line).strip() for line in fetch_act.docx_lines(raw)]
    lines = [line for line in lines if line]
    notes = [CONSOLIDATED if act.get("consolidated") else RETYPED, LISTS, *act["notes"]]
    for old, new in act.get("replace", []):
        if sum(line.count(old) for line in lines) != 1:
            raise SystemExit(f"{slug}: {old!r} is not there once")
        lines = [line.replace(old, new) for line in lines]
    if act.get("replace"):
        notes.append("Spacing and line-end hyphens set right: " + "; ".join(f"'{old}' read '{new}'" for old, new in act["replace"]) + ".")
    lines = lines[next(i for i, line in enumerate(lines) if line.startswith(act["start"])):]
    if act["layout"] == "act":
        articles = fetch_act.split_articles(lines)
    elif act["layout"] == "titled":
        articles = split_titled(lines, act["untitled"])
    elif act["layout"] == "points":
        articles = split_points(lines, bool(act.get("first_unnumbered")))
    else:
        articles = split_lines(lines, act["items"], act.get("annex"))
    numbered = [a for a in articles if a["article"].startswith("čl. ")]
    problems = fetch_act.check_sequence(numbered)
    if problems or len(numbered) != act["articles"]:
        raise SystemExit(f"{slug}: {len(numbered)} articles, {problems}")
    # Every line of the source is in the entries.
    kept = squeeze("".join(a.get("part", "") + a.get("section", "") + a.get("heading", "") + "".join(a["paragraphs"]) for a in articles))
    bare = [re.sub(r"^\d+\. ?", "", line) if act["layout"] == "points" else line for line in lines]
    lost = [line for line in bare if squeeze(line) not in kept and not re.fullmatch(r"Član \d+[a-z]?\.?", line) and line != act.get("annex")]
    if lost:
        raise SystemExit(f"{slug}: lines lost: {lost}")
    meta = {
        "title": act["title"], "jurisdiction": "fbih", "rank": act["rank"], "gazette": f"Službene novine Federacije BiH {act['gazette']}",
        "source_urls": [OPEN + act["file"]], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": bool(act.get("consolidated")),
    }
    if act.get("consolidated"):
        meta["consolidation"] = CONSOLIDATION
    meta |= {"articles": len(numbered), "notes": notes, "published": act["published"]}
    if act["layout"] in ("lines", "points"):
        meta["paragraphs_by_position"] = True
    if act.get("validity"):
        meta["validity"] = act["validity"]
    old = folder / "meta.json"
    if old.exists() and (partial := json.loads(old.read_text(encoding="utf8")).get("norms_partial")):
        meta["norms_partial"] = partial
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    if not (folder / "domains.json").exists():
        legal_domains.write_domains(folder, ["Banking and anti-money laundering"], ISSUE)
    print(f"corpus/fbih/{slug}: {len(numbered)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS])
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
