#!/usr/bin/env python3
"""Ingests the state Zakon o ministarstvima i drugim organima uprave Bosne i Hercegovine (MH-479).

  python3 scripts/corpus/state_ministries.py [--offline]

The text is the Parliamentary Assembly's unofficial consolidated text (januar 2019., 5/03 … 83/17; parlament.ba
lawId=1153), split by fetch_act.py. Then:
  - the footnote on the consolidation, printed inside čl. 2, is taken out and the sentence of čl. 2 it breaks is
    joined (fetch_act.py --replace, recorded in meta.json notes);
  - čl. 17 st. 1 lists the independent administrative organisations as items "1." … "25.", which fetch_act.py
    reads as paragraphs (an item starting with a capital letter); they are joined back to their lead-in;
  - the 83/17 deletion of čl. 17 st. 1 tač. 9 (Regulatorna agencija za komunikacije), which the consolidated text
    does not carry out, is applied by amend.py from
    scripts/corpus/amendments/state-zakon-o-ministarstvima-i-drugim-organima-uprave-bosne-i-hercegovine.json.
meta.json gets the notes on what was checked against the amending acts (čl. 12 in full), `published`, `validity`
and `norms_partial` (norms only for čl. 12, the Ministry for Human Rights and Refugees, read for BIH-0164).
--offline re-splits the PDF already downloaded to raw/. Python 3 standard library only.
"""
import argparse
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
from fetch_act import ROOT, download, lines_of  # noqa: E402

SLUG = "zakon-o-ministarstvima-i-drugim-organima-uprave-bosne-i-hercegovine"
TITLE = "Zakon o ministarstvima i drugim organima uprave Bosne i Hercegovine"
GAZETTE = ("Službeni glasnik BiH 5/03, 42/03, 26/04, 42/04, 45/06, 88/07, 35/09, 59/09, 103/09, 87/12, 6/13, "
           "19/16, 83/17")
URL = "https://www.parlament.ba/law/DownloadDocument?lawDocumentId=de8d9cb7-fcb5-4cf7-918d-06cd842616f2&langTag=bs"
PAGE = "https://www.parlament.ba/law/LawDetails?lawId=1153"
SL = "https://www.sluzbenilist.ba/page/akt/"
MPR = "https://web.archive.org/web/2020id_/http://www.mpr.gov.ba/biblioteka/zakoni/bs/"
SOURCES = {
    "5/03": MPR + "Zakon%20o%20ministarstvima%20i%20drugim%20organima%20uprave%20BiH%20-%205-03.pdf",
    "26/04": MPR + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20ministarstvima%20-%2026-04.pdf",
    "42/04": MPR + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20ministarstvima%20-%2042-04.pdf",
    "59/09": MPR + "Izm%20i%20dop%20Zak%20o%20min%20BJ%2059_09.pdf",
    "87/12": SL + "ohz4nh78h77tpb9Aohz4nh78h778gXs=",
    "19/16": SL + "ym83YWE0lO4=",
    "83/17": SL + "FsTHshJ7vjU=",
}
EDITS = HERE / "amendments" / f"state-{SLUG}.json"
FOOTNOTE = "1Neslužbeni prečišćeni tekst sadrži"
CL2_BROKEN = ("Poslove uprave iz nadležnosti BiH obavljaju: ministarstva, upravne organizacije kao samostalne upravne "
              "organizacije, upravne organizacije u sastavu ministarstva, kao i druge")
CL2_REST = "institucije BiH osnovane posebnim zakonom ili kojima je posebnim zakonom povjereno obavljanje poslova uprave."
DISCLAIMER = ("Ovaj neslužbeni prečišćeni tekst služi za internu upotrebu i na isti se ne može pozivati prilikom "
              "službene upotrebe.")

PUBLISHED = {"issue": "5/03", "date": "2003-03-07",
             "source": "the issue page of Službeni glasnik BiH 5/03 on sluzbenilist.ba ('Broj 5/03 7.3.2003.'; "
                       "gazette_toc.py, MH-479)"}
EIGHTH = "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u \"Službenom glasniku BiH\"."
EIGHTH_NAKON = ("Ovaj zakon stupa na snagu osmog dana nakon objavljivanja u \"Službenom glasniku BiH\", a objavit će se "
                "i u službenim glasilima entiteta i Brčko Distrikta Bosne i Hercegovine.")
FROM_IN_FORCE = "the act names no other day of application: applied from its entry into force"

AMENDING_ACTS = [
    {"act": "42/04", "title": "Zakon o izmjenama i dopunama Zakona o ministarstvima i drugim organima uprave Bosne i "
                              "Hercegovine",
     "number": None, "article": "čl. 3", "paragraphs": [EIGHTH_NAKON],
     "source": SOURCES["42/04"] + " (Ministry of Justice of BiH, its law library, via the Wayback Machine; text layer "
               "in a Latin YU font, decoded with yu_font.decode: 'objavit }e' is 'objavit će'; read 2026-12-17)",
     "issue": "MH-479"},
    {"act": "87/12", "title": "Zakon o izmjenama i dopunama Zakona o ministarstvima i drugim organima uprave Bosne i "
                              "Hercegovine",
     "number": "01,02-02-1-30/12", "article": "čl. 3", "paragraphs": [EIGHTH],
     "source": SOURCES["87/12"] + " (act page of Službeni glasnik BiH 87/12 on sluzbenilist.ba, read 2026-12-17)",
     "issue": "MH-479"},
]


def reckoned(date: str, article: str, words: str) -> dict:
    return {"date": date, "evidence": "reckoned", "rule": "published_plus_8", "article": article, "words": words}


def applies(date: str, article: str, words: str) -> dict:
    return {"date": date, "evidence": "reckoned", "rule": "from_in_force", "article": article, "words": words,
            "note": FROM_IN_FORCE}


SCAN = ("the act lists of Službeni glasnik BiH 2003–2026 (gazette_toc.py --gazette bih --match MINISTARSTVIMA --match "
        "'ORGANIMA UPRAVE', read 2026-12-17, MH-479) list the law (5/03) and the twelve amending laws the consolidated "
        "text includes (42/03, 26/04, 42/04, 45/06, 88/07, 35/09, 59/09, 103/09, 87/12, 6/13, 19/16, 83/17), and no "
        "later act amending or repealing it")

VALIDITY = {
    "in_force": reckoned("2003-03-15", "čl. 32", EIGHTH),
    "applies_from": applies("2003-03-15", "čl. 32", EIGHTH),
    "ends": {"unrepealed": SCAN + "; issues whose page lists no act and whose PDF was not conclusive are listed in "
                                  "meta.json notes ('Amendments')."},
    "provisions": [
        {"provisions": ["čl. 12 st. 2"], "by": "42/04",
         "published": {"issue": "42/04", "date": "2004-09-10",
                       "source": "the issue page of Službeni glasnik BiH 42/04 on sluzbenilist.ba ('Broj 42/04 "
                                 "10.9.2004.'; gazette_toc.py, MH-479)"},
         "in_force": reckoned("2004-09-18", "čl. 3", EIGHTH_NAKON),
         "applies_from": applies("2004-09-18", "čl. 3", EIGHTH_NAKON),
         "note": "42/04 čl. 2 inserts čl. 12 st. 2 (housing policy, reconstruction and sustainable return); its čl. 1 "
                 "inserted two items in st. 1, which 87/12 changed again (the group below)"},
        {"provisions": ["čl. 12 st. 1"], "by": "87/12",
         "published": {"issue": "87/12", "date": "2012-11-05",
                       "source": "the issue page of Službeni glasnik BiH 87/12 on sluzbenilist.ba ('Broj 87/12 "
                                 "5.11.2012.'; gazette_toc.py, MH-479)"},
         "in_force": reckoned("2012-11-13", "čl. 3", EIGHTH),
         "applies_from": applies("2012-11-13", "čl. 3", EIGHTH),
         "note": "čl. 12 st. 1 was changed by 26/04 (čl. 1, 2), 42/04 (čl. 1), 59/09 (čl. 1) and last by 87/12 (čl. 1 "
                 "inserts the item on readmission, čl. 2 extends the item on data); its current wording is 87/12's. "
                 "The item on refugees and persons under subsidiary protection is 59/09's wording (in force "
                 "2009-08-05: 59/09 published 2009-07-28, 'osmog dana od dana objavljivanja', its čl. 2), the "
                 "provision BIH-0164 turns on"},
    ],
    "note": "provisions lists only čl. 12, the one article whose norms are extracted (norms_partial); the other articles "
            "the amending laws changed keep the act's dates here although they took effect later. The amending laws "
            "name no day of application other than their entry into force.",
    "issue": "MH-479",
}

NOTES = [
    "Law of the Parliamentary Assembly of BiH, published in Službeni glasnik BiH 5/03 (7. 3. 2003, the issue page on "
    "sluzbenilist.ba); in force on the eighth day after publication (čl. 32). Amended by 42/03, 26/04, 42/04, 45/06, "
    "88/07, 35/09, 59/09, 103/09, 87/12, 6/13, 19/16 and 83/17.",
    "Text: Parliamentary Assembly of BiH, 'Zakon o ministarstvima i drugim organima uprave Bosne i Hercegovine - "
    "Neslužbeni prečišćeni tekst (januar 2019.)' (parlament.ba lawId=1153), PDF with a text layer; its footnote lists "
    "the law and the twelve amending laws (each marked in its own typeface, not kept) and says the text is for internal "
    "use and cannot be relied on in official use. An unofficial consolidated text, so findings cite the gazette numbers. "
    "The amending laws' final articles printed after čl. 32 are cut. The May 2016 version (lawId=1080) has the same "
    "čl. 12.",
    "Checked against the amending acts: čl. 12 (Ministry for Human Rights and Refugees) in full. Rebuilt from the 5/03 "
    "text with 26/04 čl. 1-2, 42/04 čl. 1-2, 59/09 čl. 1 and 87/12 čl. 1-2 applied, it agrees word for word with the "
    "consolidated text except (a) the item on refugees, where the copy of 59/09 reads 'staranje o pravima i pitanjima "
    "izbjeglica i lica pod supsidijarnom zaštitom u BiH nakon utvrđivanja njihovog statusa.' and the consolidated text "
    "'briga o pravima …': kept as the consolidated text prints it, because the copy of 59/09 is a retyped file whose "
    "language edition is not stated (the same library's copy of 103/09 is in the Serbian edition: 'Savjet ministara') "
    "and the Bosnian gazette edition of 59/09 is not free (sluzbenilist.ba gives no act text for 2009 and the issue PDF "
    "needs a login); the norm's quote leaves the word out; and (b) final punctuation of that item and of st. 2. Sources "
    "of the amending acts: the Ministry of Justice of BiH's law library (mpr.gov.ba/biblioteka/zakoni/bs/, through the "
    "Wayback Machine; mpr.gov.ba itself times out): 5/03, 42/03, 26/04, 42/04, 45/06, 88/07, 35/09, 59/09, 103/09 (the "
    "2004 files in a Latin YU font, read with yu_font.decode); the act pages of Službeni glasnik BiH on sluzbenilist.ba: "
    "87/12, 6/13, 19/16, 83/17 (each 'Ovaj akt nije unešen na bosanskom jeziku': another language edition is shown). "
    "Of these, only 26/04, 42/04, 59/09 and 87/12 change čl. 12.",
    "87/12 čl. 2 changes 'alineja 17.' of čl. 12 st. 1 after its čl. 1 has inserted a new item 13: read, as the "
    "consolidated text does, as the item that was 17 before that insertion (the item on data, now 18), because čl. 2 "
    "itself ends 'Dosadašnja alineja 17. postaje alineja 18.', and the words it adds ('kao i korištenje podataka u svrhu "
    "zaštite individualnih ljudskih prava') continue the item on data.",
    "Also compared: the text 19/16 wrote (čl. 11 st. 1 last item, čl. 23) and 83/17 wrote in čl. 13 st. 1 (a new "
    "item 5 on free legal aid, and words added to 'alineja 9') is in the consolidated text word for word, apart from a "
    "capital 'F' and final punctuation. The consolidated text adds 83/17's words ('kao i poslove inspekcijskog nadzora "
    "nad izvršavanjem Zakona koji se odnosi na rad udruženja građana i fondacija …') to the item on extradition, item 9 "
    "after the new item 5; 83/17 čl. 1 ends 'Dosadašnje alineje od 5. do 11. postaju alineje od 6. do 12.', which reads "
    "'alineja 9' in the numbering before the insertion, the item on administrative inspection (now 10). Kept as the "
    "consolidated text prints it; čl. 13 is not extracted. 6/13 deleted "
    "čl. 17 st. 1 tač. 22 as the consolidated text shows. 83/17 čl. 2 also deletes čl. 17 st. 1 tač. 9 ('Regulatorna "
    "agencija za komunikacije Bosne i Hercegovine', the 2016 consolidated text's item 9) and renumbers tač. 10 to 26 as "
    "9 to 25; the 2019 consolidated text renumbers the items but still prints the deleted one as a second '9.': "
    "deleted here (amend.py). The other articles are as the consolidated text prints them and were not compared.",
    "Paragraphs are not numbered: each line that is not a list item is one paragraph (fetch_act.py --line-paragraphs); "
    "the act and its amending laws cite them by position ('stava 1. ovog člana', 'u članu 12. stav 1.'), so norms cite "
    "them as st. 1, st. 2. Lists are printed with dashes (alineje) or '1.' … (čl. 17 st. 1, joined to its lead-in here).",
    "Kept as published: čl. 12 st. 2 'akitivnosti' (so in 42/04); čl. 15 st. 3 'dukumente'; čl. 7 ends its list "
    "'Ministarstvo civilnih poslova,' / 'Ministarstvo odbrane.'; čl. 14 st. 1 items 8 and 9 start with a capital "
    "('Kreira, stara se …', 'Uređuje procedure …', so in 26/04).",
]

NORMS_PARTIAL = ("MH-479: norms extracted only for čl. 12 (competences of the Ministry for Human Rights and Refugees), "
                 "read for candidate BIH-0164: whether the Ministry's competences reach health care of refugees beyond "
                 "the insurance of the Pravilnik (16/17, 17/26). Every item of čl. 12 st. 1 and st. 2 has a norm; the "
                 "rest of the act is not extracted.")


def join_numbered_items(articles: list[dict]) -> int:
    """Joins čl. 17's items "1." … "25." (read as paragraphs) to the lead-in paragraph."""
    article = next(a for a in articles if a["article"] == "čl. 17")
    paragraphs = article["paragraphs"]
    assert paragraphs[0] == "Samostalne upravne organizacije su:", paragraphs[0]
    k = 1
    while k < len(paragraphs) and paragraphs[k].split(" ", 1)[0].rstrip(".").isdigit():
        k += 1
    article["paragraphs"] = ["\n".join(paragraphs[:k])] + paragraphs[k:]
    assert len(article["paragraphs"]) == 3, len(article["paragraphs"])
    return k - 1


def build(offline: bool) -> None:
    base = ROOT / "corpus" / "state" / SLUG
    raw = base / "raw" / "source.pdf"
    if not offline:
        raw.parent.mkdir(parents=True, exist_ok=True)
        raw.write_bytes(download(URL)[0])
    lines = lines_of(raw.read_bytes(), raw.name, "application/pdf")
    footnote = next(line for line in lines if line.startswith(FOOTNOTE))
    command = [sys.executable, str(HERE / "fetch_act.py"), URL, "--file", str(raw), "--force",
               "--jurisdiction", "state", "--slug", SLUG, "--title", TITLE, "--gazette", GAZETTE, "--rank", "law",
               "--consolidated", "--from", "I - OPĆE ODREDBE", "--line-paragraphs",
               "--replace", footnote, "", "--replace", DISCLAIMER, "",
               "--replace", CL2_BROKEN, CL2_BROKEN + " " + CL2_REST, "--replace", CL2_REST, "",
               "--join", "V - RUKOVOĐENJE MINISTARSTVIMA", "--join", "VI - ORGANIZACIJA, PROGRAM RADA"]
    subprocess.run(command, check=True, stdout=subprocess.DEVNULL)
    articles = [json.loads(line) for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    items = join_numbered_items(articles)
    log = amend.apply(articles, json.loads(EDITS.read_text(encoding="utf8")))
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    fetch_notes = [n if not n.startswith("Extracted line '" + FOOTNOTE) else
                   "Extracted line '" + FOOTNOTE + " …' (the footnote on the consolidation, printed inside čl. 2) "
                   "removed (1×)." for n in meta["notes"]]
    meta["source_urls"] = [URL, PAGE] + list(SOURCES.values())
    meta["published"] = PUBLISHED
    meta["notes"] = NOTES + fetch_notes + [
        f"čl. 17 st. 1: its {items} items '1.' … read as paragraphs by fetch_act.py are joined to the lead-in "
        "(state_ministries.py).",
        "Applied by amend.py (scripts/corpus/amendments/state-" + SLUG + ".json): " + "; ".join(log) + ".",
        "Amendments: " + SCAN + ". "
        "2,219 issues read; 66 list no act and their PDFs were not conclusive (2007: 017 025; 2013: 016; 2014: 091; "
        "2015: 015 047 049 064 066; 2016: 027 050 073; 2017: 031 061 063 065; 2018: 073; 2019: 018 031 047 049 051 057 "
        "058 067 071; 2020: 003 005 009 011 019 037 042 050; 2021: 037 055 072; 2022: 002 007 009 020 032 034 036 048 "
        "052 058 061 063 088; 2023: 033 067 069 073 089; 2024: 001 030 045 076; 2025: 019 027 055 061 080; 2026: 001 "
        "005). The act lists show bylaws of the Council of Ministers on the ministries (working hours, holidays, flags), "
        "not amendments.",
    ]
    meta["validity"] = VALIDITY
    meta["norms_partial"] = NORMS_PARTIAL
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    with (base / "amending_acts.jsonl").open("w", encoding="utf8") as f:
        for a in AMENDING_ACTS:
            f.write(json.dumps({k: v for k, v in a.items() if v is not None}, ensure_ascii=False) + "\n")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the PDF in raw/ instead of downloading")
    build(parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
