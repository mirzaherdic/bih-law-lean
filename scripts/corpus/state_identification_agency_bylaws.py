#!/usr/bin/env python3
"""Ingests the state bylaws on the registers of the Agency for Identification Documents (IDDEEA): access and content (MH-1720),
the rules of access to its systems, the fee for access and the technical protection of personal data (MH-1733).

  python3 scripts/corpus/state_identification_agency_bylaws.py [--offline] [--only SLUG]

  - Pravilnik o načinu pristupa evidencijama i razmjeni podataka, 35/09: the Agency's PDF copy (sluzbenilist.ba gives the 2009
    issue without texts), with 55/15 applied by amend.py from scripts/corpus/amendments/state-<slug>.json;
  - Pravilnik o sadržaju i načinu vođenja evidencija, 55/15: the act page of sluzbenilist.ba;
  - Uputstvo o tehničkim i operativnim pravilima pristupa sistemima Agencije, 31/25: the act page;
  - Odluka o visini naknade za pristup podacima iz evidencija Agencije, 43/10: the act page;
  - Pravilnik o načinu čuvanja i posebnim mjerama tehničke zaštite ličnih podataka, 67/09: the Agency's PDF copy.

The act pages are compared line by line with the free PDF of the issue (43/10 is set in a YU font, decoded by yu_font.py); where
those of 55/15 differ (REPAIRS, punctuation and leading zeros only) the PDF is followed. The functions are those of state_travel_document_rules.py. --offline re-splits the
originals in raw/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402
import yu_font  # noqa: E402

ACCESS = "pravilnik-o-nacinu-pristupa-evidencijama-i-razmjeni-podataka"
CONTENT = "pravilnik-o-sadrzaju-i-nacinu-vodjenja-evidencija"
SYSTEMS = "uputstvo-o-tehnickim-i-operativnim-pravilima-pristupa-sistemima-agencije-za-identifikacione-dokumente"
FEE = "odluka-o-visini-naknade-za-pristup-podacima-iz-evidencija-agencije-za-identifikacione-dokumente"
PROTECTION = "pravilnik-o-nacinu-cuvanja-i-posebnim-mjerama-tehnicke-zastite-licnih-podataka"
FOLDER = ("https://www.iddeea.gov.ba/wp-content/uploads/WEB/ZAKONODAVSTVO/PODZAKONSKI%20AKTI/"
          "Evidencija%20sigurnost%20i%20razmjena%20podataka/")
AMENDING_AKT = "6lNgztz5k76kjn45hcd5SOY0="
CONTENT_AKT = "jvBF745032c="
PAGES = {CONTENT: (CONTENT_AKT, "55/15"), SYSTEMS: ("OSccoiNJpfE=", "31/25"), FEE: ("PW57zSQDe5Q=", "43/10")}
YU_ISSUES = {"43/10"}
AGENCY_COPIES = {CONTENT: "3/PravilnikSadrzajuNacinuVodjenjaEvidencija_55-15_bos.pdf",
                 FEE: "1/Odluka_o_visini_naknade_za_pristup_podacima_iz_evidencija_IDDEEA-e_43-10_bos.pdf",
                 PROTECTION: "4/Pravilnik_o_nacinu_cuvanja_i_posebnim_mjerama_tehnicke_zastite_licnih_podataka_67-09_bos.pdf"}
END = re.compile(r"(?:VM )?[Bb]roj:? \d")

# The act page's line (its start), its words, and the words of the gazette's PDF.
REPAIRS = [
    ("(2) Osim evidencija propisanih", "23/01, 07/02, 09/02, 20/02, 25/02, 04/04,", "23/01, 7/02, 9/02, 20/02, 25/02, 4/04,"),
    ("a) Provođenje Zakona o prebivalištu", "56/08).;", "56/08);"),
    ("i) status prebivališta (text, 50);", "50);", "50)."),
    ("a) provođenje Zakona o putnim ispravama", "60/13).", "60/13);"),
    ("f) evidencija lica koje imaju boravište van", "Hercegovine;", "Hercegovine."),
    ("a) provođenje Zakona o prekršajima u BiH.", "BiH.", "BiH,"),
    ("c) dostavljanje informacija iz ove evidencije", "BiH,", "BiH."),
    ("cc) iznos troškova postupka (text, 100);", "100);", "100)."),
    ("cc) Podaci o putnoj ispravi na osnovu koje", "500);", "500)."),
    ("kk) telefon, mobilni telefon, fax, e-mail pravnog lica (text, 150);", "150);", "150)."),
]

# Line ends of the Agency's copy of 35/09 that break a sentence (joined), and the second paragraph of čl. 2, which 55/15 cites as "stav (2)".
JOINED = [("tekstu:\nZakon)", "tekstu: Zakon)"), ("članom 9.\nZakona", "članom 9. Zakona")]
# Lines the Agency's copy of 67/09 breaks.
PROTECTION_JOINED = [("obrađivati\n- raspoloživost;", "obrađivati - raspoloživost;"), ("AUTOMATSKOJ\nOBRADI", "AUTOMATSKOJ OBRADI")]
SECOND = ("Zakona.\nIzrazi korišteni", "čl. 2")

CHECKED = (
    "Amendments: the act lists of Službeni glasnik BiH 2008–2026 (gazette_toc.py --gazette bih, patterns 'EVIDENCIJAMA I "
    "RAZMJENI', 'VOĐENJA EVIDENCIJA', 'PRISTUPA EVIDENCIJ', 'IDENTIFIKACION', 'RAZMJENI PODATAKA', read 2026-12-25) list {found}. "
    "Issues whose page lists no act and whose PDF was not conclusive are not covered; the act's section in "
    "corpus/sources/state--registers-and-travel.md (MH-1720) lists them.")

CHECKED_1733 = (
    "Amendments: the act lists of Službeni glasnik BiH 2005–2026 (gazette_toc.py --gazette bih, patterns 'PRISTUP', 'IDENTIFIKACION', "
    "'ZASTIT.*(PODATAKA|LICNIH)', 'EVIDENCIJA AGENCIJE', 'NAKNAD.*PODA', read 2026-12-25) show {found}. Issues whose page lists no act and "
    "whose PDF was not conclusive are not covered; the act's section in corpus/sources/state--registers-and-travel.md (MH-1733) lists them.")

ACTS = {
    ACCESS: {
        "title": "Pravilnik o načinu pristupa evidencijama i razmjeni podataka", "gazette": "35/09, 55/15", "articles": 18,
        "published": {"issue": "35/09", "date": "2009-05-05", "source": "the act list of the issue on sluzbenilist.ba ('broj 35/09 [5.5.2009.]')"},
        "notes": [
            "Bylaw of the director of the Agency for Identification Documents, Registers and Data Exchange of BiH, with the consent of the "
            "Council of Ministers, under čl. 23 st. 2 tač. b of the Zakon o Agenciji (56/08; corpus/state/zakon-o-agenciji-za-"
            "identifikacione-dokumente-evidenciju-i-razmjenu-podataka-bosne-i-hercegovine). Signed 15. 4. 2009, Broj 15/01-02-2-262/08.",
            "In force: čl. 17 says from the day the Council of Ministers gives its consent (the preamble names its session of 12. 2. 2009), before "
            "the publication of 5. 5. 2009. It replaced the Uputstvo o načinu i postupku razmjene podataka (100/06).",
            "Text of 35/09: the Agency's PDF copy (iddeea.gov.ba, 'Podzakonski akti'), not a gazette page; sluzbenilist.ba gives the 2009 issue "
            "without texts and its PDF needs a subscription, so it was not compared with the gazette. The copy has no čl. 11 (čl. 10 is "
            "followed by čl. 12); 55/15 čl. 10 inserted one.",
            "55/15 (17. 6. 2015, Broj 15/02-2-209/15) from its act page, every line found in the free PDF of the issue; in force eight days after "
            "publication (13. 7. 2015), 21. 7. 2015. How it was read: čl. 9 deletes a parenthesis of čl. 10 st. 1 that it quotes with the slip "
            "'zvršni'; čl. 11 has the full stop after 'za obradu i pristup podacima' (čl. 13 st. 1 tač. i) and the comma before 'odnosno elektronski "
            "medij' (tač. e) as punctuation of the instruction, and the new texts of tač. f and g, printed without a letter, keep theirs; the "
            "words 'mijenja se' inside the new čl. 9 st. 3 are kept as printed.",
            "References left behind by 55/15, kept as printed: čl. 11 st. 5 has transfers abroad made 'na način propisan članom 5. stav (1)', but the "
            "new čl. 5 has one unnumbered paragraph on who may have permanent access (the way of delivery is in čl. 8 st. 4); čl. 13 st. 4 "
            "cites the agreement of čl. 6 for legal and natural persons, whose agreement is that of čl. 7a.",
            "The forms (Obrazac broj 1, Obrazac broj 2, the SGT form) are left out. Printing slips are kept ("
            "'tehnički preduslova', 'zahjeva', 'sporovođenje', 'pristupne tačku', 'zaštitli').",
            CHECKED.format(found="35/09, 55/15 and no later act that amends or repeals it"),
        ]},
    CONTENT: {
        "title": "Pravilnik o sadržaju i načinu vođenja evidencija", "gazette": "55/15", "articles": 62,
        "published": {"issue": "55/15", "date": "2015-07-13", "source": "the act list of the issue on sluzbenilist.ba ('broj 55/15 [13.7.2015.]')"},
        "notes": [
            "Bylaw of the Council of Ministers of BiH on the proposal of the Agency's director, under čl. 23 st. 1 tač. b (and čl. 21) of the Zakon o "
            "Agenciji (56/08; corpus/state/zakon-o-agenciji-za-identifikacione-dokumente-evidenciju-i-razmjenu-podataka-bosne-i-"
            "hercegovine), adopted at the session of 2. 6. 2015. In force on the eighth day after publication (čl. 62), 21. 7. 2015.",
            "A new act, not an amendment: čl. 61 repealed the rulebook of the same title of 35/09, which is not in corpus/.",
            "Text: the act page of sluzbenilist.ba (Bosnian edition), compared line by line with the free PDF of the issue; ten lines of the page "
            "differ from it in punctuation or leading zeros ('07/02' for '7/02') and follow the PDF. The Agency's copy is a cut of the "
            "same gazette pages.",
            "Kept as printed: čl. 44 without a full stop after the number, čl. 55 without a lead-in sentence, čl. 50 with a paragraph '(2)' and no "
            "'(1)', 'zasposlenja', 'registaciju', 'regsitaciju', 'Pravilnikom mjerama zaštite'.",
            CHECKED.format(found="35/09, 55/15 and no later act that amends or repeals it"),
        ]},
    SYSTEMS: {
        "title": "Uputstvo o tehničkim i operativnim pravilima pristupa sistemima Agencije za identifikacione dokumente, evidenciju i razmjenu "
                 "podataka Bosne i Hercegovine", "gazette": "31/25", "articles": 8,
        "published": {"issue": "31/25", "date": "2025-05-27", "source": "the act list of the issue on sluzbenilist.ba ('broj 31/25 [27.5.2025.]')"},
        "notes": [
            "Bylaw of the director of the Agency for Identification Documents, Registers and Data Exchange of BiH (IDDEEA), under čl. 9 st. 2 and "
            "čl. 19 st. 2 tač. a of the Zakon o Agenciji (56/08) and čl. 13 tač. l of the Pravilnik o načinu pristupa evidencijama i razmjeni "
            "podataka (35/09, 55/15), both in corpus/state/. Signed 14. 5. 2025, Broj 15-03-02-2-825-2/2025. In force on the eighth day after "
            "publication (čl. 8), 4. 6. 2025. It repeals nothing and does not amend the rulebook on access.",
            "Text: the act page of sluzbenilist.ba, every line found in the free PDF of the issue (Bosnian edition). The page says 'Ovaj akt nije "
            "unešen na bosanskom jeziku' and still carries the Bosnian text.",
            "Kept as printed: 'softerska', 'atentifikaciju', 'slijedeća', 'odgovarajuće tehničke dokumentacije', the full stop at the end of čl. 2 tač. f "
            "inside a list, and čl. 2 tač. j, whose own list is lettered a) to f) again.",
            CHECKED_1733.format(found="no act that amends or repeals 31/25"),
        ]},
    FEE: {
        "title": "Odluka o visini naknade za pristup podacima iz evidencija Agencije za identifikacione dokumente, evidenciju i razmjenu podataka "
                 "Bosne i Hercegovine", "gazette": "43/10", "articles": 6,
        "published": {"issue": "43/10", "date": "2010-05-25", "source": "the act list of the issue on sluzbenilist.ba ('broj 43/10 [25.5.2010.]')"},
        "notes": [
            "Decision of the Council of Ministers of BiH under čl. 4 st. 3 of the Zakon o Agenciji (56/08) and čl. 16 of the Pravilnik o načinu pristupa "
            "evidencijama i razmjeni podataka (35/09), both in corpus/state/, adopted on 29. 4. 2010, VM broj 101/10. In force on the eighth day "
            "after publication (čl. 6), 2. 6. 2010. It repealed the decision on fees for data from the central record of citizens (82/05).",
            "Text: the act page of sluzbenilist.ba, every line found in the free PDF of the issue (YU font, decoded) and in the Agency's copy.",
            "Kept as printed: 'pušalnu naknadu' (paušalnu, čl. 2 st. 2; the Bosnian, Croatian and Serbian editions all print it so).",
            CHECKED_1733.format(found="no act that amends or repeals 43/10"),
        ]},
    PROTECTION: {
        "title": "Pravilnik o načinu čuvanja i posebnim mjerama tehničke zaštite ličnih podataka", "gazette": "67/09", "articles": 21,
        "published": {"issue": "67/09", "date": "2009-08-25", "source": "the act list of the issue on sluzbenilist.ba ('broj 67/09 [25.8.2009.]')"},
        "notes": [
            "NO LONGER IN FORCE. The Zakon o zaštiti ličnih podataka 12/25 (published 28. 2. 2025; act page of sluzbenilist.ba, "
            "https://www.sluzbenilist.ba/page/akt/aCRNh0ohz4nh78h77P7BE=, read 2026-12-25; in corpus/state/ since MH-1424), čl. 119 st. 2: 'Početkom primjene ovog zakona "
            "prestaju važiti podzakonski akti doneseni na osnovu zakona iz stava (1) ovog člana: … i Pravilnik o načinu čuvanja i posebnim mjerama "
            "tehničke zaštite ličnih podataka (\"Službeni glasnik BiH\", broj 67/09).' čl. 120: 'stupa na snagu osmog dana od dana objavljivanja …, a "
            "primjenjuje se nakon isteka 210 dana od dana stupanja na snagu', so the rulebook ended at the beginning of October 2025. Its norms "
            "governed until then; compare them only with acts of that time.",
            "Bylaw of the Council of Ministers of BiH under čl. 11 of the earlier Zakon o zaštiti ličnih podataka (49/06, cited in the preamble as "
            "'49/07'), adopted on 2. 7. 2009, VM broj 176/09. It binds every controller and processor of personal data, not only the Agency. In force on "
            "the eighth day after publication (čl. 21), 2. 9. 2009. It repealed the Pravilnik o sigurnosti podataka (39/02).",
            "Text: the Agency's PDF copy (iddeea.gov.ba, 'Podzakonski akti'), not a gazette page; sluzbenilist.ba gives the 2009 issue without texts and "
            "its PDF needs a subscription, so it was not compared with the gazette.",
            "Kept as printed: 'podatka' for 'podataka' (čl. 4 st. 3, 5 st. 3, 7 st. 1), 'uptrebu', 'evidentiran-transparentnost', a '(1)' as the only "
            "paragraph of čl. 20.",
            CHECKED_1733.format(found="for 67/09 only the repeal by 12/25"),
        ]},
}


def copy_text(folder: Path, url: str, joined: list[tuple[str, str]], offline: bool) -> list[str]:
    """The lines of the Agency's PDF copy of an act, up to its number and signature, with its broken lines joined."""
    lines = pdf_text.pdf_lines(rules.raw(folder, "iddeea.pdf", url, offline))
    text = "\n".join(lines[:next(i for i, line in enumerate(lines) if END.match(line))])
    for old, new in joined:
        if text.count(old) != 1:
            raise SystemExit(f"{folder.name}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n")


def akt_lines(folder: Path, akt: str, offline: bool, issue: str = "55/15") -> list[str]:
    """The lines of an act page (of 55/15 corrected by REPAIRS), each found in the PDF of the issue."""
    stem = issue.replace("/", "-")
    data = rules.raw(folder, f"akt-{stem}.html", rules.AKT + akt, offline)
    lines = fetch_act.lines_of(data, "akt.html", "text/html")
    first = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    last = next(i for i, line in enumerate(lines) if i > first and END.match(line))
    lines = lines[first:last]
    if akt == CONTENT_AKT:
        for start, old, new in REPAIRS:
            found = [i for i, line in enumerate(lines) if line.startswith(start)]
            if len(found) != 1 or lines[found[0]].count(old) != 1:
                raise SystemExit(f"repair does not fit: {start!r}")
            lines[found[0]] = lines[found[0]].replace(old, new)
    data = rules.raw(folder, f"{stem}.pdf", rules.issue_url(issue), offline)
    if issue in YU_ISSUES:  # decode() reads the 'w' of 'web' as 'nj' on both sides
        pdf = rules.squeeze(yu_font.decode(" ".join(pdf_text.pdf_lines(data))))
        missing = [line for line in lines if rules.squeeze(yu_font.decode(line)) not in pdf]
    else:
        pdf = rules.printed(data)
        missing = [line for line in lines if rules.squeeze(line) not in pdf]
    if missing:
        raise SystemExit(f"{folder.name}: not in the issue's PDF: {missing}")
    return lines


def build(slug: str, offline: bool) -> None:
    spec, log = ACTS[slug], []
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    if slug == ACCESS:
        copy = FOLDER + "2/pravilnik_o_nacinu_pristupa_evidencijama_i_razmjeni_podataka_35-09_bos.pdf"
        lines = copy_text(folder, copy, JOINED, offline)
        articles = fetch_act.split_articles(rules.title_lines(lines), allow_irregular=True)  # no čl. 11 before 55/15
        texts = {"55/15": rules.squeeze(" ".join(akt_lines(folder, AMENDING_AKT, offline)))}
        edits = json.loads((HERE / "amendments" / f"state-{slug}.json").read_text(encoding="utf8"))
        articles = [a for a in articles if a["article"].startswith("čl.")]
        words, article = SECOND
        entry = next(a for a in articles if a["article"] == article)
        entry["paragraphs"] = "\0".join(entry["paragraphs"]).replace(words, words.replace("\n", "\0")).split("\0")
        rules.check_edits(edits, texts)
        log = amend.apply(articles, edits)
        urls = [copy, rules.AKT + AMENDING_AKT, rules.issue_url("55/15")]
        expected = [*range(1, 8), "7a", *range(8, 18)]
    else:
        urls = [FOLDER + AGENCY_COPIES[slug]] if slug in AGENCY_COPIES else []
        if slug in PAGES:
            akt, issue = PAGES[slug]
            lines = akt_lines(folder, akt, offline, issue)
            urls = [rules.AKT + akt, rules.issue_url(issue), *urls]
        else:
            lines = copy_text(folder, urls[0], PROTECTION_JOINED, offline)
        articles = fetch_act.split_articles(rules.title_lines(lines))
        articles = [a for a in articles if a["article"].startswith("čl.")]
        expected = list(range(1, spec["articles"] + 1))
    if [a["article"] for a in articles] != [f"čl. {n}" for n in expected]:
        raise SystemExit(f"{slug}: unexpected articles {[a['article'] for a in articles]}")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw", "gazette": "Službeni glasnik BiH " + spec["gazette"],
        "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles), "published": spec["published"],
        "notes": spec["notes"] + ([f"Amendments applied (edits in scripts/corpus/amendments/state-{slug}.json): " + "; ".join(log) + "."]
                                  if log else []),
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS), action="append", help="build this act only")
    args = parser.parse_args()
    for slug in args.only or ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
