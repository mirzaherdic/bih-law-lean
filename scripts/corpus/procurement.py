#!/usr/bin/env python3
"""Ingests the public procurement laws (roadmap phase 4, public procurement sweep, stage 1; MH-110).

  python3 scripts/corpus/procurement.py [--offline] [--only KEY]

  state-procurement  Zakon o javnim nabavkama (state): the 39/14 act page of Službeni glasnik BiH on sluzbenilist.ba
                     with 59/22 and 50/24 (their act pages) applied by amend.py.
  state-concessions  Zakon o koncesijama Bosne i Hercegovine (32/02): the Concessions Commission of BiH's copy on its
                     2007 site (koncesijebih.ba, Wayback Machine), with 56/04 (the Commission's PDF) applied (MH-305).
  fbih-concessions   Zakon o koncesijama (FBiH, 40/02): the Government of FBiH's old register (fbih_register.py), with
                     the Zakon o dopunama 61/06 (same register) applied (MH-305).

Why not the Parliamentary Assembly's unofficial consolidated text (parlament.ba, 'Neslužbeni prečišćeni tekst (juli
2024.)', lawId=1216): its PDF marks the text of each amending act by its type face, and its text layer still holds
text that 59/22 deleted (čl. 32 st. 6, čl. 39 st. 3, čl. 41 st. 3, čl. 55, čl. 56 st. 5, čl. 98 st. 3, čl. 107 and the
words 'Dio B' in čl. 8, 18, 98, 101, 111), presumably printed struck through, which a text layer cannot show. So the
law is rebuilt from the gazette text, and the consolidation was used only as a cross-check (MH-110: after the rebuild
every remaining difference was one of those deletions, a reading noted in meta.json, or a slip of the consolidation).

The amending acts' edits are in scripts/corpus/amendments/<jurisdiction>-<slug>.json; every inserted text is checked
against the amending act's page (labour_bylaws.apply_amendments). The annexes are not ingested (see the notes).
--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_act import ROOT, check_sequence, count_articles, split_articles  # noqa: E402
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
PARLAMENT = "https://www.parlament.ba/law/"
KKBIH = "https://koncesijebih.ba/"
KKBIH_2007 = "https://web.archive.org/web/{}id_/http://www.koncesijebih.ba:80/home/index.php?option=com_content&task=view&id={}&Itemid=30"
FBIH_REGISTER = fbih_register.BASE

STATE_CONCESSIONS_NOTES = [
    "Law of the Parliamentary Assembly of BiH (House of Representatives 16 September 2002, House of Peoples 30 September "
    "2002; PS BiH broj 86/02), Službeni glasnik BiH 32/02 (7 November 2002); in force on the eighth day after "
    "publication, and to be published in the gazettes of the entities and of Brčko District too (čl. 36). It ended the "
    "application of the Zakon o koncesijama, Službeni list SR BiH 27/91 (čl. 32 st. 4). It governs concessions in "
    "sectors of state competence and those whose concession good extends over both entities (čl. 1 st. 2); the "
    "entities' own concession laws govern the rest (FBiH: fbih/zakon-o-koncesijama).",
    "Text: Službeni glasnik BiH 32/02 has no free act text or issue PDF on sluzbenilist.ba (2002). The text taken is "
    "the copy the Komisija za koncesije Bosne i Hercegovine (the state body this law establishes, čl. 5) posted on its "
    "own site in 2007, read from the Wayback Machine (www.koncesijebih.ba/home/, snapshot 4 September 2007): retyped "
    "HTML, Bosnian version, headed by the gazette's page header 'Četvrtak, 7.novembra 2002. SLUŽBENI GLASNIK BiH Broj "
    "32 - Strana 1221'. It was compared word by word with the PDF the Commission posts today (koncesijebih.ba, 'Pravni "
    "okvir', retyped in Word in December 2024): they differ only in that the PDF drops 'Član' before '36.' and prints "
    "'86/'02' for '86/02'. Neither is a gazette page.",
    "Not an official consolidated text: 32/02 with the Zakon o izmjeni Zakona o koncesijama Bosne i Hercegovine 56/04 "
    "(Parliamentary Assembly, 4 and 23 November 2004, PSBiH broj 117/04; Službeni glasnik BiH 56/04 of 15 December "
    "2004; in force on the eighth day after publication) applied by scripts/corpus/procurement.py (amend.py, 1 edit). "
    "56/04 is taken from the Commission's PDF (Bosnian version: 'Vijeće ministara'); the Commission's 2007 page of it "
    "prints the Serbian version ('Savjet ministara', 'objaviće'), otherwise the same.",
    "Reading of 56/04: čl. 1 replaces čl. 31 st. 2 ('mijenja se i glasi'); the new paragraph is taken as quoted, "
    "'\"2. Predsjedavajućeg … u skladu sa članom 8. stav 1. Zakona\".', so it ends without a full stop (the stop after "
    "the closing quotation mark ends the amending sentence).",
    "Amendments: the act lists of Službeni glasnik BiH 2002–2026 (gazette_toc.py --match KONCESIJ, read 2026-12-15, "
    "MH-305) list no law amending this act other than 56/04; the other hits are appointments to the Commission, its "
    "rules (Poslovnik 75/06, Pravilnik o registru ugovora o koncesijama 55/12), the Dokument o politici dodjele "
    "koncesija (82/06) and decisions of the Council of Ministers. The Commission's legal page (2007, 2022 and today) "
    "and its report for 2024 also list 32/02 and 56/04 only. A bill to amend the law (Prijedlog zakona o izmjenama i "
    "dopunama Zakona o koncesijama BiH, filed 8 June 2006, parlament.ba lawId=1060) was not adopted (House of Peoples, "
    "30 July 2007). Issues whose page lists no act and whose PDF was not conclusive are not covered (gazette_toc.py "
    "prints them; 0 to 13 a year).",
    "Kept as published: čl. 4 st. 3 'između Bosne i Hercegovine i/ili Republike Srpske' (the Federation is not "
    "named); čl. 11 st. 2 'čine sredstava'; čl. 19 st. 1 tač. d) 'način rješavanja' and tač. e) 'u unutrašnjoj "
    "organizaciji'; čl. 26 st. 1 tač. i) ends with a full stop inside the list; čl. 24 st. 4 has no full stop.",
]
FBIH_CONCESSIONS_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 40/02; in force on the eighth day "
    "after publication (čl. 41). It governs concessions in matters of the Federation's exclusive competence (čl. 1); "
    "cantons were to pass their own concession laws within six months (čl. 40), and the state Zakon o koncesijama "
    "Bosne i Hercegovine (state/zakon-o-koncesijama-bosne-i-hercegovine) governs concessions of state competence.",
    "Text: Službene novine FBiH of 2002 and 2006 have no free act text on sluzbenilist.ba. The text taken is the "
    "Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2002/zakoni/37_bos.htm, Bosnian; "
    "scripts/corpus/fbih_register.py), its copy of the law as published, not a gazette page. The register also has a "
    "Croatian version (37_hrv.htm), not used. The act prints no paragraph numbers; the amending act and the law's own "
    "references ('stav 3. ovog člana', 'st. 4., 5. i 7') count paragraphs by position, as here.",
    "Not an official consolidated text: 40/02 with the Zakon o dopunama Zakona o koncesijama, Službene novine "
    "Federacije BiH 61/06 (register 2006/zakoni/41bos.htm; in force on the day after publication, its čl. 6), applied "
    "by scripts/corpus/procurement.py (amend.py, 6 edits). It adds the procedure for a concession whose good lies "
    "wholly or mainly in one municipality (čl. 5 st. 4: the Government decides with the prior consent of the "
    "municipal council; čl. 9: the Commission then sits with nine members, two of them from the council's list).",
    "Readings of 61/06: čl. 2 says it adds 'novi st. 3., 4. i 5.' to čl. 9, but its quoted text (Bosnian and "
    "Croatian versions of the register alike) prints two paragraphs ('Kada se pokreće … predmet koncesije.' and "
    "'Lista općinskog vijeća …'); they are kept as two (st. 3, 4), as printed; whether the gazette breaks the first "
    "after '… broji devet članova.' could not be checked. Inserted text is taken as quoted, without the full stop that "
    "follows the closing quotation mark ('»'.): čl. 5 st. 4, čl. 9 st. 4 ('… st. 4., 5. i 7'), čl. 12 st. 4 end "
    "without one. čl. 4 deletes the full stop at the end of čl. 15 st. 1 and adds 'i budžetima općina iz kojih su "
    "imenovani promjenljivi članovi', so that paragraph ends without one too. čl. 5 inserts the indent '-utvrđuje "
    "način donošenja odluka komisije …' after the second indent of čl. 21 st. 1 (written '- utvrđuje', a space after "
    "the dash; it ends with a full stop and is a verb phrase in a list of the matters the rules cover: as printed).",
    "Amendments: the Government's register lists no other law amending this act in 2002–2018 (fbih_register.py list, "
    "MH-305). The act lists of Službene novine FBiH on sluzbenilist.ba, 2002–2026 (gazette_toc.py --match KONCESIJ, read "
    "2026-12-15, MH-305) list 40/02 (21 August 2002) and 61/06 (16 October 2006) and no other law amending it; the "
    "other hits are concession decisions, appointments to the Commission, and working groups on a new or amended law "
    "(3/08, 10/09, 68/15, and 46/26 of 19 June 2026 for a new Zakon o koncesijama Federacije BiH). Issues 2012/072, "
    "2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and their PDFs were not conclusive (not covered).",
    "Kept as published: 'uvjetia' (čl. 2), 'turitički' (čl. 3), 'usaglašavaju uvjeti' (čl. 5 st. 2), 'Predsjednik "
    "zamjenik predsjednika' (čl. 10 st. 3), 'Parlamenu' (čl. 15 st. 4), 'djelatnosi' (čl. 34 st. 2), 'pema' and "
    "'dodjeljena' (čl. 29 st. 3), 'bogatstvo,dobro' (čl. 38); čl. 8 st. 2 ends without a full stop. Paragraph numbers "
    "in the 61/06 text and the law's references are by position (see above).",
]

ACTS = {
    "state-procurement": {
        "jurisdiction": "state",
        "slug": "zakon-o-javnim-nabavkama",
        "title": "Zakon o javnim nabavkama",
        "gazette": "Službeni glasnik BiH 39/14, 59/22, 50/24",
        "url": SL + "J6bozIhqbMs=",
        "start": "O JAVNIM NABAVKAMA",
        "end": "Broj 01,02-02-1-59/13",
        "amendments": [
            {"act": "59/22", "file": "59-22.html", "url": SL + "WSYn8ifsOUI="},
            {"act": "50/24", "file": "50-24.html", "url": SL + "AdO1PKmvmUk="},
        ],
        "also": [PARLAMENT + "LawDetails?lawId=1216"],
        "notes": [
            "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 39/14 (adopted by the House of Representatives "
            "on 13 March 2014 and the House of Peoples on 29 April 2014); in force on the eighth day after publication, "
            "applied six months later (čl. 125). It repealed the Zakon o javnim nabavkama Bosne i Hercegovine 49/04 … "
            "87/13 (čl. 124). Under čl. 125 st. 2 it is also published in the gazettes of the entities and of Brčko "
            "District: it binds the contracting authorities of every level (čl. 4, 5), so FBiH, RS and Brčko have no "
            "public procurement law of their own.",
            "Text: the act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML) of 39/14 and of the two amending "
            "laws, the Zakon o izmjenama i dopunama Zakona o javnim nabavkama 59/22 (Parliamentary Assembly, 27 July and "
            "29 August 2022) and 50/24 (19 July 2024). sluzbenilist.ba says each of the three acts 'was not entered in "
            "Bosnian' ('Ovaj akt nije unešen na bosanskom jeziku'); the Latin text the page shows is the one taken (its "
            "wording is Bosnian: 'definirati', 'općeg', 'sistem').",
            "Not an official consolidated text: 39/14 with 59/22 and 50/24 applied by scripts/corpus/procurement.py "
            "(amend.py, 168 edits). The Parliamentary Assembly's unofficial consolidated text ('Zakon o javnim nabavkama - "
            "Neslužbeni prečišćeni tekst (juli 2024.)', lawId=1216, which lists 39/14, 59/22 and 50/24) was not taken: "
            "its text layer still holds text 59/22 deleted (čl. 32 st. 6, čl. 39 st. 3, čl. 41 st. 3, čl. 55, čl. 56 st. "
            "5, čl. 98 st. 3, čl. 107; 'Dio B' in čl. 8, 18, 98, 101, 111; 'ustupi ili' in čl. 26; 'u svakoj od "
            "kategorija iz Aneksa II. Dio A' in čl. 37), presumably printed struck through. It was compared with the "
            "rebuilt text article by article: apart from those deletions they differ only where noted below, and in "
            "line breaks and quotation marks of the consolidation's PDF.",
            "Readings of the amending acts: 59/22 čl. 2 replaces 'al. 1) i 2)' of čl. 2 st. 1 tačka a); the two indents "
            "('- ugovor o javnoj nabavci, čiji su predmet …') that 39/14 prints under alineja 2) are taken as part of it "
            "and replaced too, as in the consolidation. 59/22 čl. 2 adds alineje 4) to 6) 'iza alineje 3)', after the "
            "sentence 'Pojam \"radovi\" …' that continues alineja 3). 59/22 čl. 11 replaces the last sentence of čl. 15 "
            "st. 2 tačka a) with text ending in ';' (kept; the consolidation prints '.'). 59/22 čl. 14 and 44 delete 'Dio "
            "B' in čl. 18 st. 2 and čl. 101 st. 4 ('iz Aneksa II., …'); 59/22 čl. 4 and 52 in čl. 8 st. 1 and čl. 111 st. "
            "2 too. 59/22 čl. 41 deletes 'Dio B' and the semicolon of čl. 98 st. 2 tačka a) and adds its words after "
            "'izabrana', so the point ends without punctuation (as in the consolidation). 59/22 čl. 54 replaces "
            "'prekršajnu prijavu kod nadležnog suda za prekršaje' in čl. 116 st. 1, where 39/14 has the words twice (URŽ "
            "and Agencija); like the consolidation, only the first (the URŽ sentence) is replaced, as the instruction "
            "says neither 'na oba mjesta' nor 'u cijelom tekstu'; the Agencija sentence keeps 'prekršajnu prijavu'. "
            "59/22 čl. 30 and 48 delete čl. 55 and čl. 107: kept as entries '(brisano)'. 59/22 čl. 33 inserts st. (3) to "
            "(13) in čl. 75; 59/22 čl. 59 b) applies the new čl. 75 st. (5) to (13) from the day 59/22 entered into "
            "force, its other changes three months later, and čl. 4a and 4b from BiH's accession to the European Union.",
            "Readings of 50/24: čl. 105 has one paragraph without a number ('Žalba sadrži: a) … j)'); 50/24 čl. 3 adds "
            "'novi stav (2)' after it, so the article reads 'Žalba sadrži: …' and '(2) Dokaz …' (the consolidation's "
            "footnote 2 notes the same). Likewise čl. 50, 51 and 110: a new '(2)' after an unnumbered first paragraph "
            "(59/22 čl. 26, 27, 51). 50/24 čl. 1 inserts 'uredna' after 'dopuštena' in čl. 100 st. 1, 4 and 6 and "
            "'neuredna' after 'nedopuštena' in st. 2, which gives 'dopuštena, uredna izjavljena' and 'dopuštena uredna "
            "i' (no comma, as printed by the consolidation too). čl. 100 st. 5 still cites 'stava (3)' after 50/24 made "
            "the former st. 3 st. 4 (50/24 does not change it).",
            "Kept as published: 'kandidatom/ ponuđačem' in čl. 45 st. 5 (59/22); 'lј' written with the Cyrillic 'ј' in "
            "words 59/22 inserts (čl. 28 st. 4 'objavlјuje', čl. 75 st. 5 'slјedeći', 'pažlјiv', 'cilј', čl. 90 "
            "'najbolјu', 'obavlјaju', 'dozvolјeno', 'zaklјučenim'); 'rang- listi' in čl. 72 (39/14); 'а)' with a "
            "Cyrillic 'а' in čl. 8 st. 4 (39/14).",
            "Annexes not ingested: Aneks I (list of works the law applies to, a table by group and class) and Aneks II "
            "(services; 39/14 printed parts A, B and C, 59/22 čl. 57 replaces it with one list 'Društvene i druge "
            "posebne usluge' by CPV code, JRJN), which the act pages print as tables whose cells the text breaks apart. "
            "Provisions citing them (čl. 2, 8, 10a, 101, 111) cite text not in this corpus.",
            "Amendments: the act lists of Službeni glasnik BiH 2014–2026 (gazette_toc.py --match 'JAVNIM NABAVKAMA', read "
            "2026-12-15, MH-110) list no law amending this act other than 59/22 and 50/24. The 'Zakon o dopuni Zakona o javnim "
            "nabavkama Bosne i Hercegovine' of 47/14 (17 June 2014) amends the repealed law of 2004 (49/04 … 87/13, čl. 49a), "
            "not this one (read on its act page). Issues whose page lists no act and whose PDF was not conclusive are not "
            "covered (gazette_toc.py prints them; 1 to 13 a year). Implementing bylaws are MH-111.",
        ],
    },
    "state-concessions": {
        "jurisdiction": "state",
        "slug": "zakon-o-koncesijama-bosne-i-hercegovine",
        "title": "Zakon o koncesijama Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 32/02, 56/04",
        "url": KKBIH_2007.format("20070904154235", 17),
        "start": "ZAKON O KONCESIJAMA BOSNE I HERCEGOVINE",
        "end": "PS BiH broj 86/02",
        "layout": {"numbered_paragraphs": True, "title_below": True},
        "published": {"issue": "32/02", "date": "2002-11-07",
                      "source": "act list of Službeni glasnik BiH 32/02 on sluzbenilist.ba (gazette_toc.py, MH-305); the "
                                "Commission's copy prints the gazette's page header 'Četvrtak, 7.novembra 2002. "
                                "SLUŽBENI GLASNIK BiH Broj 32 - Strana 1221'"},
        "amendments": [
            {"act": "56/04", "file": "56-04.pdf",
             "url": KKBIH + "wp-content/uploads/2024/12/ZAKON-o-izmjeni-zakona-o-koncesijama-BIH.pdf"},
        ],
        "also": [KKBIH + "wp-content/uploads/2024/12/ZAKON-o-koncesijama-BIH.pdf", KKBIH + "pravni-okvir-bs/",
                 KKBIH_2007.format("20070904105330", 19)],
        "notes": STATE_CONCESSIONS_NOTES,
    },
    "fbih-concessions": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-koncesijama",
        "title": "Zakon o koncesijama",
        "gazette": "Službene novine Federacije BiH 40/02, 61/06",
        "url": FBIH_REGISTER + "2002/zakoni/37_bos.htm",
        "reader": "fbih_register",
        "published": {"issue": "40/02", "date": "2002-08-21",
                      "source": "act list of Službene novine FBiH 40/02 on sluzbenilist.ba (gazette_toc.py, MH-305)"},
        "start": "ZAKON O KONCESIJAMA",
        "end_line": "Predsjedavajući",
        "dash_space": True,
        "layout": {"line_paragraphs": True, "title_above": True},
        "title_fixes": {"čl. 9": "Sastav Komisije"},
        "items_in_parentheses": True,
        "amendments": [
            {"act": "61/06", "file": "61-06.html", "url": FBIH_REGISTER + "2006/zakoni/41bos.htm"},
        ],
        "also": [FBIH_REGISTER + "2002/zakoni/37_hrv.htm", FBIH_REGISTER + "2006/zakoni/41hrv.htm"],
        "notes": FBIH_CONCESSIONS_NOTES,
    },
}


def folder(act: dict) -> Path:
    return ROOT / "corpus" / act["jurisdiction"] / act["slug"]


def reader(act: dict):
    """Turns a downloaded page of this act or of its amending acts into lines."""
    if act.get("reader") == "fbih_register":   # the Government of FBiH's old register: windows-1250 HTML
        return fbih_register.text_lines
    return lambda raw: labour_bylaws.text_lines(act, raw)


def prepare(act: dict, lines: list[str]) -> tuple[list[str], list[str]]:
    """Cuts the act's text out of its page and undoes what the page did to it; returns the lines and notes on it."""
    notes = []
    lines = labour_bylaws.cut(act, lines)
    if act.get("end_line"):   # the signature line, matched exactly ("Predsjedavajući" also starts a paragraph)
        lines = lines[:lines.index(act["end_line"])]
    if act.get("reader") == "fbih_register":
        lines, joins = fbih_register.unwrap(lines, numbers=False)
        if joins:
            notes.append(f"Lines the register's page breaks inside a sentence joined ({len(joins)}×): "
                         + "; ".join(joins) + ".")
    if act.get("dash_space"):   # "-da je …": an indent printed without a space after its dash
        spaced = [line for line in lines if re.match(r"-[^\s-]", line)]
        lines = [re.sub(r"^-(?=[^\s-])", "- ", line) for line in lines]
        if spaced:
            notes.append(f"A space put after the dash of indents printed without one ({len(spaced)}×): "
                         + "; ".join(repr(line[:20]) for line in spaced) + ".")
    return lines, notes


def fix_articles(act: dict, articles: list[dict]) -> list[str]:
    """Repairs of the split the page's layout needs; returns notes on them."""
    notes = []
    for ident, title in act.get("title_fixes", {}).items():   # a last sentence with no full stop read as a title
        i = next(k for k, a in enumerate(articles) if a["article"] == ident)
        heading = articles[i].get("heading", "")
        if not heading.endswith(" " + title):
            raise SystemExit(f"{act['slug']}: {ident} heading {heading!r} does not end with {title!r}")
        sentence = heading[:-len(title)].strip()
        articles[i]["heading"] = title
        articles[i - 1]["paragraphs"].append(sentence)
        notes.append(f"The last paragraph of {articles[i - 1]['article']} ({sentence[:40]!r} …) has no full stop and "
                     f"stands right above the title of {ident}; it is kept as that paragraph, not as part of the title.")
    if act.get("items_in_parentheses"):   # list items "(1) …" in an act whose paragraphs are not numbered
        joined = []
        for a in articles:
            out = []
            for text in a["paragraphs"]:
                if out and re.match(r"\(\d{1,2}\) ", text):
                    out[-1] += "\n" + text
                    if a["article"] not in joined:
                        joined.append(a["article"])
                else:
                    out.append(text)
            a["paragraphs"] = out
        if joined:
            notes.append("Paragraphs are not numbered; lines '(1) …' are list items of the paragraph above them (as "
                         "'1. …' and '- …' are), not paragraphs: " + ", ".join(joined) + ".")
    return notes


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    lines, notes = prepare(act, reader(act)(labour_bylaws.source(act, offline)))
    articles = split_articles(lines, **act.get("layout", {}))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{key}: irregular article sequence: {problems}")
    notes = list(act["notes"]) + notes + fix_articles(act, articles)
    log = labour_bylaws.apply_amendments(act, articles, offline, reader(act))
    notes.append(f"Amendments applied (amend.py, edits in scripts/corpus/amendments/{act['jurisdiction']}-{act['slug']}"
                 f".json; every inserted text was found in the amending act's page): " + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": "law",
        "gazette": act["gazette"],
        "source_urls": [act["url"]] + [a["url"] for a in act["amendments"]] + act.get("also", []),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    base = folder(act)
    if (base / "meta.json").exists():   # keep what later stages added (MH-63, MH-259)
        old = json.loads((base / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "published"):
            if old.get(k):
                meta[k] = old[k]
    if act.get("published"):
        meta["published"] = act["published"]
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in ACTS:
        if args.only in (None, key):
            build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
