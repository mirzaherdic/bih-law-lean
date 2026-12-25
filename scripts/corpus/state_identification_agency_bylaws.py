#!/usr/bin/env python3
"""Ingests the state rulebooks on the registers of the Agency for Identification Documents (IDDEEA): access and content (MH-1720).

  python3 scripts/corpus/state_identification_agency_bylaws.py [--offline] [--only SLUG]

  - Pravilnik o načinu pristupa evidencijama i razmjeni podataka, 35/09: the Agency's PDF copy (sluzbenilist.ba gives the 2009
    issue without texts), with 55/15 applied by amend.py from scripts/corpus/amendments/state-<slug>.json;
  - Pravilnik o sadržaju i načinu vođenja evidencija, 55/15: the act page of sluzbenilist.ba.

The act pages of 55/15 are compared line by line with the free PDF of the issue; where they differ (REPAIRS, punctuation and
leading zeros only) the PDF is followed. The functions are those of state_travel_document_rules.py. --offline re-splits the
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

ACCESS = "pravilnik-o-nacinu-pristupa-evidencijama-i-razmjeni-podataka"
CONTENT = "pravilnik-o-sadrzaju-i-nacinu-vodjenja-evidencija"
FOLDER = ("https://www.iddeea.gov.ba/wp-content/uploads/WEB/ZAKONODAVSTVO/PODZAKONSKI%20AKTI/"
          "Evidencija%20sigurnost%20i%20razmjena%20podataka/")
AMENDING_AKT = "6lNgztz5k76kjn45hcd5SOY0="
CONTENT_AKT = "jvBF745032c="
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
SECOND = ("Zakona.\nIzrazi korišteni", "čl. 2")

CHECKED = (
    "Amendments: the act lists of Službeni glasnik BiH 2008–2026 (gazette_toc.py --gazette bih, patterns 'EVIDENCIJAMA I "
    "RAZMJENI', 'VOĐENJA EVIDENCIJA', 'PRISTUPA EVIDENCIJ', 'IDENTIFIKACION', 'RAZMJENI PODATAKA', read 2026-12-25) list {found}. "
    "Issues whose page lists no act and whose PDF was not conclusive are not covered; the act's section in "
    "corpus/sources/state--registers-and-travel.md (MH-1720) lists them.")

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
}


def akt_lines(folder: Path, akt: str, offline: bool) -> list[str]:
    """The lines of an act page of 55/15, corrected by REPAIRS, each found in the PDF of the issue."""
    data = rules.raw(folder, "akt-55-15.html", rules.AKT + akt, offline)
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
    pdf = rules.printed(rules.raw(folder, "55-15.pdf", rules.issue_url("55/15"), offline))
    missing = [line for line in lines if rules.squeeze(line) not in pdf]
    if missing:
        raise SystemExit(f"{folder.name}: not in the issue's PDF: {missing}")
    return lines


def build(slug: str, offline: bool) -> None:
    spec, log = ACTS[slug], []
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    if slug == ACCESS:
        copy = FOLDER + "2/pravilnik_o_nacinu_pristupa_evidencijama_i_razmjeni_podataka_35-09_bos.pdf"
        lines = pdf_text.pdf_lines(rules.raw(folder, "iddeea.pdf", copy, offline))
        text = "\n".join(lines[:next(i for i, line in enumerate(lines) if END.match(line))])
        for old, new in JOINED:
            if text.count(old) != 1:
                raise SystemExit(f"{slug}: {old!r} found {text.count(old)} times")
            text = text.replace(old, new)
        lines = text.split("\n")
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
        articles = fetch_act.split_articles(rules.title_lines(akt_lines(folder, CONTENT_AKT, offline)))
        articles = [a for a in articles if a["article"].startswith("čl.")]
        urls = [rules.AKT + CONTENT_AKT, rules.issue_url("55/15"),
                FOLDER + "3/PravilnikSadrzajuNacinuVodjenjaEvidencija_55-15_bos.pdf"]
        expected = list(range(1, 63))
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
