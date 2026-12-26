#!/usr/bin/env python3
"""Ingests the RS Zakon o upravnim sporovima (MH-2316).

  python3 scripts/corpus/rs_administrative_disputes.py [--offline] [--compare]

No official consolidated text exists on a free official site (the gazette's e-RP database is paid), so the act is built as the
other RS laws are, by rs_education.build: the National Assembly's adopted Latin text (109/05, narodnaskupstinars.net) is
split, compared word by word, then with case and punctuation too ("strict"), with the Government of RS's Cyrillic copy of
the text as promulgated (vladars.net, read via the Wayback Machine), and the only amending law (63/11, whose adopted text is
printed on the Assembly's own page) is applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-upravnim-sporovima.json. No gazette page of either law was found.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the Government's copy, including the extraction artefacts the check ignores.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
COPY = "https://web.archive.org/web/20071115005921id_/http://www.vladars.net/pdf/zakon_o_upravnim_sporovima.pdf"

NOTES = [
    "Law of the National Assembly of Republika Srpska, adopted on 16 November 2005 (Broj: 01-722/05), promulgated by the decree of "
    "the President of the Republic of 29 November 2005 (Broj: 01-020-688/05), Službeni glasnik Republike Srpske 109/05 (8 December "
    "2005). In force on the eighth day after publication (čl. 69); it repealed the Zakon o upravnim sporovima 12/94.",
    "Not an official consolidated text: none exists on a free official site (the gazette's e-RP database is paid). The text is 109/05 "
    "with the Zakon o izmjenama i dopunama Zakona o upravnim sporovima 63/11 (21 June 2011; adopted 2 June 2011; in force on the eighth day after "
    "publication) applied by hand: čl. 14 st. 4 replaced, čl. 18, 24 st. 2 and 31 st. 3 changed, čl. 18 st. 2 and čl. 49a added, čl. "
    "49 replaced.",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2005 to 124/26 (gazette_toc.py --match 'UPRAVNIM "
    "SPOROVIMA' --match 'UPRAVNOM SPORU', read 2026-12-26) name these two laws and no other. Issues whose page lists no act "
    "and whose PDF was not conclusive are not covered: 2006/048, 055, 080, 089, 096, 114; 2007/021, 025, 033; 2008/050, "
    "058, 082, 109, 119; 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; "
    "2020/113; 2021/003; 2022/116; 2024/074, 104. 63/11 cites the law as 'broj 109/05', so no amendment came before it.",
    "Base text: the National Assembly's adopted text (.doc), compared with the Government of RS's Cyrillic copy (vladars.net, "
    "'zakon_o_upravnim_sporovima.pdf', made on 13 January 2006, read via the Wayback Machine) word by word, with case and "
    "punctuation, and corrected to that copy ('text_fixes' in the recipe). The copy is not a gazette page: it has no masthead, but it "
    "opens with the number 1246 and prints the decree of promulgation. No gazette page of 109/05 or 63/11 was found. The text of 63/11 "
    "is printed on the Assembly's own page, with no file attached; its Latin text types the letter 'e' in most words as the Cyrillic "
    "'е', read here as 'e'.",
    "The law numbers no paragraph and cites them by position. The line breaks are those of the Assembly's .doc. In čl. 24, 26, 32, 38 "
    "and 65 the text layer of the Government's copy ends a line after a full stop or colon at the right margin; it is not read as a new paragraph.",
    "Kept as published: čl. 65 st. 1 numbers its items '1.' to '8.' where the other lists have '1)'; ’ćutanja administracije‘ with "
    "its quotation marks (čl. 49a st. 3); 'pojedinačinim' (čl. 53); and references that do not fit the numbering: čl. 56 st. 1 (the action is in čl. "
    "55, not 54), čl. 60 st. 1 (čl. 55, not 52), čl. 61 st. 3 (čl. 60 st. 1, not 59), čl. 62 (čl. 61 st. 1, not 60), čl. 65 st. 1 "
    "items 4 (čl. 38, not 37 st. 3), 6 (čl. 52, not 51 st. 1), 7 (čl. 61, not 60) and 8 (čl. 64, not 63). The Assembly's text and "
    "the Government's copy both print them so.",
    "Decisions of the Constitutional Court of RS on this law were looked for only by a web search and in the citations of later "
    "court decisions, which name '109/05 i 63/11' and no decision; one could have been missed.",
]
# (article, the adopted text's words, the words of the Government's copy): the copy is the text as promulgated
COPY_WORDING = [
    ("čl. 2", "spor,", "spor"),
    ("čl. 4", "–", "-"),
    ("čl. 8", "zakona,", "zakona"),
    ("čl. 9", "protiv akata donesenih u stvarima u", "1) protiv akata donesenih u stvarima u"),
    ("čl. 9", "protiv akata donesenih u stvarima o", "2) protiv akata donesenih u stvarima o"),
    ("čl. 9", "u stvarima o kojima neposredno", "3) u stvarima o kojima neposredno"),
    ("čl. 9", "odlučuje", "odlučuju"),
    ("čl. 9", "tačaka", "t."),
    ("čl. 9", "člana,", "člana"),
    ("čl. 10", "ako akt", "1) ako akt"),
    ("čl. 10", "ništavim;", "ništavnim;"),
    ("čl. 10", "ako u aktu", "2) ako u aktu"),
    ("čl. 10", "ako je akt", "3) ako je akt"),
    ("čl. 10", "ako u upravnom", "4) ako u upravnom"),
    ("čl. 10", "ako je nadležni", "5) ako je nadležni"),
    ("čl. 11", "povraćaj", "povrat"),
    ("čl. 12", "koja", "koji"),
    ("čl. 12", "ima zadatak", "imaju zadatak"),
    ("čl. 12", "štiti", "štite"),
    ("čl. 12", "članova,", "članova"),
    ("čl. 12", "koje", "neko"),
    ("čl. 12", "organizacija", "organizacija,"),
    ("čl. 12", "člana, može", "člana može"),
    ("čl. 13", "upravom", "upravnom"),
    ("čl. 13", "lice),", "lice)"),
    ("čl. 14", "sprječava", "sprečava"),
    ("čl. 14", "stavova", "st."),
    ("čl. 14", "člana sud", "člana. Sud"),
    ("čl. 14", "dana računajući", "dana, računajući"),
    ("čl. 15", "stranci,", "stranci"),
    ("čl. 16", "pošiljkom,", "pošiljkom"),
    ("čl. 16", "sudu nego", "sudu, nego"),
    ("čl. 16", "slobode,", "slobode"),
    ("čl. 16", "nalaze,", "nalaze"),
    ("čl. 17", "utvrđenim", "utvrđenom"),
    ("čl. 19", "iznijeti", "iznijeti,"),
    ("čl. 20", "odluke, u kom", "odluke. U tom"),
    ("čl. 22", "da je", "1) da je"),
    ("čl. 22", "da akt", "2) da akt"),
    ("čl. 22", "da upravnim", "3) da upravnim"),
    ("čl. 22", "da se protiv", "4) da se protiv"),
    ("čl. 22", "da se radi", "5) da se radi"),
    ("čl. 22", "da već", "6) da već"),
    ("čl. 22", "akt ;", "akt;"),
    ("čl. 23", "8", "osam"),
    ("čl. 26", "zapisnik koji", "zapisnik, koji"),
    ("čl. 29", "rješiti", "riješiti"),
    ("čl. 30", "ništavost", "ništavnost"),
    ("čl. 31", "nemože", "ne može"),
    ("čl. 31", "stav 2.", "st. 2."),
    ("čl. 31", "presude", "presude."),
    ("čl. 32", "punomoćnici,", "punomoćnici"),
    ("čl. 33", "vijeća odnosno", "vijeća, odnosno"),
    ("čl. 33", "pravno-relevantni", "pravno relevantni"),
    ("čl. 33", "–", "-"),
    ("čl. 35", "zahtjev),", "zahtjev)"),
    ("čl. 38", "neovlašteno lice,", "neovlašćeno lice"),
    ("čl. 38", "će na", "na"),
    ("čl. 38", "zatražiti", "će zatražiti"),
    ("čl. 39", "zakona,", "zakona"),
    ("čl. 40", "usvaja,", "usvaja"),
    ("čl. 41", "ako stranka sazna", "1) ako stranka sazna"),
    ("čl. 41", "ako je odluka suda", "2) ako je odluka suda"),
    ("čl. 41", "stranake,", "stranke,"),
    ("čl. 41", "ako je odluka zasnovana", "3) ako je odluka zasnovana"),
    ("čl. 41", "ako je isprava", "4) ako je isprava"),
    ("čl. 41", "ako stranka nađe", "5) ako stranka nađe"),
    ("čl. 41", "ako stranci", "6) ako stranci,"),
    ("čl. 41", "tačaka", "t."),
    ("čl. 41", "punomoćnika ;", "punomoćnika;"),
    ("čl. 42", "proteku 5 godina", "proteku pet godina"),
    ("čl. 42", "od 5 godina", "od pet godina"),
    ("čl. 42", "tačaka", "t."),
    ("čl. 44", "presuda", "1) presuda"),
    ("čl. 44", "zakonski", "2) zakonski"),
    ("čl. 44", "okolnosti iz", "3) okolnosti iz"),
    ("čl. 44", "u kom pravcu", "4) u kom pravcu"),
    ("čl. 45", "člana", "člana,"),
    ("čl. 46", "pa", "po"),
    ("čl. 46", "rješiće", "riješiće"),
    ("čl. 48", "primjeniti", "primijeniti"),
    ("čl. 49", "–", "-"),
    ("čl. 51", "shatanju", "shvatanju"),
    ("čl. 52", "7", "sedam"),
    ("čl. 52", "–", "-"),
    ("čl. 52", "ZAJAMČENIH", "ZAJEMČENIH"),
    ("čl. 53", "zajamčene", "zajemčene"),
    ("čl. 54", "pojedinaca zajamčenih Ustavom,", "pojedinaca zajemčenih Ustavom,"),
    ("čl. 54", "prava zajamčenih Ustavom,", "prava zajemčenih Ustavom,"),
    ("čl. 55", "zajamčenih", "zajemčenih"),
    ("čl. 55", "sprječava", "sprečava"),
    ("čl. 56", "čije je", "čiji su"),
    ("čl. 56", "povrijeđeno", "povrijeđeni"),
    ("čl. 56", "zakona,", "zakona"),
    ("čl. 56", "koje je", "koga je"),
    ("čl. 56", "licu odnosno", "licu, odnosno"),
    ("čl. 56", "koja", "koje"),
    ("čl. 56", "učinila,", "učinilo,"),
    ("čl. 59", "postupka", "postupka,"),
    ("čl. 61", "preduzeti,", "preduzeti"),
    ("čl. 61", "organ", "organ,"),
    ("čl. 61", "lice odnosno", "lice, odnosno"),
    ("čl. 62", "8", "osam"),
    ("čl. 63", "slučaja,", "slučaja"),
    ("čl. 64", "organu", "organu,"),
    ("čl. 64", "–", "-"),
    ("čl. 65", "ako po", "1. ako po"),
    ("čl. 65", "ako ne dostavi", "2. ako ne dostavi"),
    ("čl. 65", "ako ne donese odluku", "3. ako ne donese odluku"),
    ("čl. 65", "ako sud", "4. ako sud"),
    ("čl. 65", "ako ne donese novi", "5. ako ne donese novi"),
    ("čl. 65", "suda odnosno", "suda, odnosno"),
    ("čl. 65", "ako ne donese poslije", "6. ako ne donese poslije"),
    ("čl. 65", "ako ne izvrši", "7. ako ne izvrši"),
    ("čl. 65", "60. stav 1.", "60. st. 1."),
    ("čl. 65", "za neizvršenja", "8. za neizvršenja"),
    ("čl. 65", "( član 63).", "(član 63.)."),
    ("čl. 66", "samouprave,", "samouprave"),
    ("čl. 66", "–", "-"),
    ("čl. 67", "(\"Službeni", "(“Službeni"),
    ("čl. 67", "Srpske\", broj", "Srpske”, br."),
    ("čl. 67", "zakona, Vrhovni", "zakona Vrhovni"),
    ("čl. 68", "završen,", "završen"),
    ("čl. 68", "(\"Službeni", "(“Službeni"),
    ("čl. 68", "Srpske\", broj", "Srpske”, br."),
    ("čl. 69", "(«Službeni", "(“Službeni"),
    ("čl. 69", "Srpske»,", "Srpske”,"),
    ("čl. 69", "«Službenom", "“Službenom"),
    ("čl. 69", "Srpske».", "Srpske”."),
]


def by_line(act: dict, articles: list[dict]) -> list[str]:
    """The law numbers no paragraph and cites them by position ("stav 2. ovog člana"): each printed line that is not a
    list item ("1)", "1.") is a paragraph of its own."""
    for article in articles:
        out = []
        for line in "\n".join(article["paragraphs"]).split("\n"):
            if out and re.match(r"\d+[.)] ", line):
                out[-1] += "\n" + line
            else:
                out.append(line)
        article["paragraphs"] = out
    return []


ACTS = [
    {
        "slug": "zakon-o-upravnim-sporovima",
        "strict": True,
        "fix": by_line,
        "title": "Zakon o upravnim sporovima",
        "gazette": "Službeni glasnik Republike Srpske 109/05, 63/11",
        "published": {"issue": "109/05", "date": "2005-12-08",
                      "source": "act list of Službeni glasnik Republike Srpske 109/2005 on online.slglasnik.org (MH-2316)"},
        "base": {"act": "109/05", "url": rs_education.ASSEMBLY + "zakon_o_upravnim_sporovima_0.zip",
                 "file": "zakon_o_upravnim_sporovima_0.zip"},
        "base_copy": "the Government's copy of 109/05",
        "gazette_pages": {
            "109/05": {"url": COPY, "file": "109-05.pdf", "start": "ЗАКОН\nО УПРАВНИМ СПОРОВИМА", "end": "Број: 01-722/05"},
        },
        "amendments": [
            # the Assembly's page types the letter 'e' of its Latin text as the Cyrillic 'е'
            {"act": "63/11", "url": LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-upravnim-sporovima", "file": "63-11.html",
             "start": "Član 1.\nU Zakonu o upravnim sporovima", "end": "\nČlan 7.\nOvaj zakon stupa",
             "gazette_wording_all": [("\u0435", "e", 91)]},
        ],
        "line_fixes": [("Broj: 01- 722 /05 PREDSJEDNIK", None), ("Datum, 16. novembar 2005. godine NARODNE SKUPŠTINE", None),
                       ("Dušan Stojičić", None), ("19", None)],
        "join_lines": ["VII – POSTUPAK ZAŠTITE SLOBODA I PRAVA"],
        "text_fixes": COPY_WORDING,
        "corrections": [],
        "notes": NOTES,
        "recipe": "rs_administrative_disputes.py",
        "other_urls": [LIST + "zakon-o-upravnim-sporovima"],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the Government's copy")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
        path = rs_education.folder(act) / "meta.json"
        meta = json.loads(path.read_text(encoding="utf8"))
        meta["paragraphs_by_position"] = True
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
