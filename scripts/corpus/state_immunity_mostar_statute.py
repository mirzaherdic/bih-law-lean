#!/usr/bin/env python3
"""Ingests the state Zakon o imunitetu BiH (Službeni glasnik BiH 37/03, 75/09) and the Statut Grada Mostara (4/04, 8/09) (MH-2868).

  python3 scripts/corpus/state_immunity_mostar_statute.py [--offline] [--only immunity|mostar]

The immunity law and its amending law are the Ministry of Justice's retyped copies (Internet Archive), the Statute is the
City's own PDF of the text the High Representative enacted, its amendment the High Representative's decision of 14. 12. 2009
on ohr.int. No gazette page of any of them was read. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
LIBRARY = "http://www.mpr.gov.ba/biblioteka/zakoni/bs/"
ARCHIVE = "https://web.archive.org/web/"
STATUTE = "https://www.mostar.ba/storage/2022/02/Statut-Grada-Mostara.pdf"
OHR = "https://www.ohr.int/odluka-kojom-se-proglasava-statut-grada-mostara/"
OHR_2009 = "https://www.ohr.int/odluka-kojom-se-donosi-izmjena-statuta-grada-mostara-3/"
U909 = "https://www.ustavnisud.ba/uploads/odluke/_bs/U-9-09-386218.pdf"
REVIEW = "https://www.ustavnisud.ba/uploads/documents/pregled-izvrsenja-u-odluka-fbih-kantoni-gradovi-hr_1752761770.pdf"

IMMUNITY_NOTES = [
    "Law of the Parliamentary Assembly of BiH (PSBiH 96/03, sessions of 10. 9. and 30. 9. 2003), Službeni glasnik BiH 37/03, with the "
    "amending law (PSBiH 421/09), 75/09 (22. 9. 2009), applied by hand. čl. 9: in force 'odmah'; the text does not say from which day, so "
    "no date of entry into force is given here. 75/09 čl. 5: in force on the eighth day after publication.",
    "75/09 čl. 1 cites the law as 'br. 32/02 i 37/03': 32/02 is the High Representative's law of the same title, which the "
    "Parliament's law followed. It was not read here and is not ingested.",
    "Text: the Ministry of Justice's library of laws, retyped copies in the Internet Archive, not gazette pages; the gazette gives the "
    "texts of 37/03 and 75/09 to subscribers only. The file name of 37/03 ends in 'BJ' and that of 75/09 in '-bs' (Bosnian edition).",
    "75/09 čl. 4 inserts čl. 8a, which ends the rulebook on the courts' procedure (22/08). It also replaced čl. 6 and 7, on whose old "
    "second sentence ('propisuje nadležno ministarstvo') that rulebook rested. The new čl. 8a says 'Stupanjem na snagu ovog Zakona': "
    "the amending law is meant.",
    "Constitutional Court of BiH, U-24/03 of 22. 9. 2004: čl. 6 st. 2, čl. 7 st. 2 and čl. 8 of the text of 37/03 are in conformity with the "
    "Constitution (the Court's register of state acts, opci-akti-institucija-bih-bs_1784323904.pdf, ustavnisud.ba). The decision itself "
    "was not read. čl. 6 and 7 have since been replaced.",
    "Amendment check: the act lists of Službeni glasnik BiH 2000-2026 on sluzbenilist.ba (gazette_toc.py --gazette bih --match IMUNITET, read "
    "2026-12-29) name 32/02, 37/03, 22/08 (the rulebook) and 75/09, no later amending or repealing act; 67 issues were not conclusive "
    "(listed in corpus/sources/state--courts-and-officials.md, MH-2317).",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana').",
]

STATUTE_NOTES = [
    "Statute of the City of Mostar, enacted by the High Representative's decision of 28. 1. 2004, Gradski službeni glasnik Grada Mostara "
    "4/04 and Službene novine HNK 1/04 (numbers as the High Representative's decision of 14. 12. 2009 gives them), in force 15. 3. 2004 (čl. 57), "
    "'na privremenoj osnovi' until the City Council adopts it unchanged. The decision's operative part is the entry 'odluka'; its "
    "recitals are left out. Filed under the canton in which the city lies, as the corpus has no legal order for cities.",
    "NOT CONSOLIDATED TO DATE. Applied: the High Representative's amendment of čl. 44 st. 5 of 14. 12. 2009, Službeni glasnik Grada Mostara "
    "8/09. NOT found and NOT applied: a second 'Odluka o izmjeni Statuta', Službeni glasnik Grada Mostara 15/10, which the city's own acts cite "
    "beside it ('broj 8/09 i 15/10', Službeni glasnik Grada Mostara 11/2022). What it changes is not known.",
    "Constitutional Court of BiH, U-9/09 of 26. 11. 2010 (Službeni glasnik BiH 48/11, 16. 6. 2011; read on the Court's site): čl. 17 st. 1, "
    "first sentence ('U svakom gradskom području se biraju po tri (3) vijećnika'), is contrary to the Constitution; so are čl. 7 st. 1 and 3, čl. 15 "
    "st. 2, čl. 17 st. 1 and čl. 38 st. 1, on which the further proceedings were adjourned until the Election Law is changed; the rest of čl. 7, "
    "15, 17 and 38, and čl. 16, 44 and 45, are in conformity. The decision does not say that provisions of the Statute cease to be "
    "in force, and the ruling of 18. 1. 2012 (Službeni glasnik BiH 15/12), as the Court reports it in a later decision, ended provisions of "
    "the Election Law only. The Court's review of the execution of its decisions (file of July 2025) lists it as not executed: the Council debated "
    "amendments on 23. 2. and 14. 11. 2023 and did not adopt them. The text is therefore kept as published.",
    "Constitutional Court of FBiH, 2026: press reports of July 2026 say that it found čl. 25 st. 2 and čl. 51 of the Statute, with provisions of "
    "the Council's rules of procedure, contrary to the Constitution of the Federation (no place for the Others). The judgment was "
    "not found, so its number, words and effect are not known and nothing is changed here.",
    "Text: the PDF on the City's site, compared by program with the Bosnian page of ohr.int: the same words. It is not a gazette page. The "
    "map of the electoral units that čl. 15 st. 2 makes part of the Statute (Gradski službeni glasnik 1/96) is not in either.",
    "Kept as published: 'petnaeast' (čl. 16 st. 2), 'incijative' (čl. 10 st. 3), 'Komisje' (title of čl. 38), 'tesktu' (čl. 51 st. 2), 'kadrovksi' (čl. 43 st. 1), "
    "'Gradski odbor' for the City Council (čl. 56 st. 6). čl. 35 st. 6 cites čl. IV.A.18a of the Constitution of the Federation, which "
    "Amendment CXIX (79/22) deleted.",
]

# Words both copies print run together, with the spaces of the words themselves (no letter changed).
SPACES = [
    ("Javnapreduzeća", "Javna preduzeća"),
    ("Brojpredstavnika", "Broj predstavnika"),
    ("AkoGradučestvujeupreduzeću", "Ako Grad učestvuje u preduzeću"),
    ("Unutrašnjinadzorjenezavisnaiobjektivnafunkcijaprocjenenadzoranadfinansijskim",
     "Unutrašnji nadzor je nezavisna i objektivna funkcija procjene nadzora nad finansijskim"),
    ("materijalnimiračunovodstvenimposlovanjembudžetskihkorisnika", "materijalnim i računovodstvenim poslovanjem budžetskih korisnika"),
    ("tenadzakonitošćuisvrsihodnošćuupotrebebudžetskihsredstava", "te nad zakonitošću i svrsihodnošću upotrebe budžetskih sredstava"),
    ("auciljupravilne", "a u cilju pravilne"),
    ("namjenskeiefikasneupotreberesursa", "namjenske i efikasne upotrebe resursa"),
    ("Službazaunutrašnjinadzorimadirektanpristup", "Služba za unutrašnji nadzor ima direktan pristup"),
    ("zafinansije, Gradskojupravi, institucijamaGrada, tesvimdrugimkorisnicimabudžeta",
     "za finansije, Gradskoj upravi, institucijama Grada, te svim drugim korisnicima budžeta"),
    ("Službomzaunutrašnjinadzorrukovodišef Službe unutrašnjegnadzora",
     "Službom za unutrašnji nadzor rukovodi šef Službe unutrašnjeg nadzora"),
    ("Unutrašnjinadzor", "Unutrašnji nadzor"),   # the title of čl. 55, after the longer words that begin with it
]
# Titles the PDF's lines run into the article's text.
TITLES = [("Opće odredbe Organi Grada", "Opće odredbe\nOrgani Grada"), ("Kvorum Gradsko vijeće", "Kvorum\nGradsko vijeće")]


def read_statute(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    text = "\n".join(labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)))
    for old, new in SPACES + TITLES:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    lines = text.split("\n")
    first = lines.index("Statut Grada Mostara koji se nalazi u daljem tekstu čini sastavni dio ove Odluke i stupa na snagu 15. marta, 2004. godine.")
    act["decision"] = lines[first:lines.index("Sarajevo, 28. januar, 2004.")]
    return lines, [f"Words that both copies print run together (čl. 53 to 55) are written apart, no letter changed ({len(SPACES)}×). "
                   "Titles of čl. 13 and 32 that stand on the line of the text are kept as titles."]


def fix_statute(act: dict, articles: list[dict]) -> list[str]:
    chapter = ""
    for a in articles:   # the page prints "Dio I" and "Drugi dio" inside GLAVA II; the splitter nests the chapters under them
        number = int(a["article"].split()[1])
        chapter = next((p for p in a["part"].split(" / ") if p.startswith("GLAVA")), chapter)
        a["part"] = chapter + (" / Dio I: Gradsko vijeće" if 14 <= number <= 41 else
                               " / Drugi dio: Gradonačelnik" if 42 <= number <= 51 else "")
    articles.insert(0, {"article": "odluka", "heading": "Odluka kojom se proglašava Statut Grada Mostara", "paragraphs": act["decision"]})
    return []


ACTS = {
    "immunity": {
        "jurisdiction": "state",
        "slug": "zakon-o-imunitetu-bosne-i-hercegovine",
        "title": "Zakon o imunitetu Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 37/03, 75/09",
        "url": f"{ARCHIVE}2016id_/{LIBRARY}Zakon%20o%20imunitetu%20BJ.pdf",
        "start": "Član 1.",
        "end": "PS BiH broj 96/03",
        "layout": {"line_paragraphs": True, "title_below": True},
        "amendments": [{"act": "75/09", "file": "75-09.pdf",
                        "url": f"{ARCHIVE}2020id_/{LIBRARY}Izmjene%20zakona%20o%20imunitetu-bs.pdf"}],
        "notes": IMMUNITY_NOTES,
        "published": {"issue": "37/03", "date": "2003-11-22",
                      "source": "act list of Službeni glasnik BiH 37/03 on sluzbenilist.ba (gazette_toc.py, MH-2868)"},
        "by_position": True,
    },
    "mostar": {
        "jurisdiction": "canton-hercegovacko-neretvanski",
        "slug": "statut-grada-mostara",
        "title": "Statut Grada Mostara",
        "rank": "bylaw",
        "gazette": "Gradski službeni glasnik Grada Mostara 4/04; Službeni glasnik Grada Mostara 8/09",
        "url": STATUTE,
        "urls": [STATUTE, OHR],
        "also": [U909, REVIEW],
        "read": read_statute,
        "start": "GLAVA I: OPĆE ODREDBE",
        "layout": {"numbered_paragraphs": True, "title_below": True},
        "fix": fix_statute,
        "amendments": [{"act": "8/09", "file": "8-09.html", "url": OHR_2009}],
        "notes": STATUTE_NOTES,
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
            if act.get("by_position"):
                path = procurement.folder(act) / "meta.json"
                meta = json.loads(path.read_text(encoding="utf8"))
                meta["paragraphs_by_position"] = True
                path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
