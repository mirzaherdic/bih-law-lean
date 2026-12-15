#!/usr/bin/env python3
"""Ingests the public procurement laws (roadmap phase 4, public procurement sweep, stage 1; MH-110).

  python3 scripts/corpus/procurement.py [--offline] [--only KEY]

  state-procurement  Zakon o javnim nabavkama (state): the 39/14 act page of Službeni glasnik BiH on sluzbenilist.ba
                     with 59/22 and 50/24 (their act pages) applied by amend.py.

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
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_act import ROOT, check_sequence, count_articles, split_articles  # noqa: E402
import labour_bylaws  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
PARLAMENT = "https://www.parlament.ba/law/"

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
}


def folder(act: dict) -> Path:
    return ROOT / "corpus" / act["jurisdiction"] / act["slug"]


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    lines = labour_bylaws.cut(act, labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)))
    articles = split_articles(lines)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{key}: irregular article sequence: {problems}")
    notes = list(act["notes"])
    log = labour_bylaws.apply_amendments(act, articles, offline)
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
