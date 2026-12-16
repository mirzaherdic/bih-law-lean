#!/usr/bin/env python3
"""Ingests the state Zakon o azilu (Službeni glasnik BiH 11/16) with its Ispravka (16/16) applied (MH-415).

  python3 scripts/corpus/state_asylum.py [--offline]

The law is the parent law of the Pravilnik o načinu ostvarivanja zdravstvenog osiguranja osoba kojima je priznata
međunarodna zaštita u Bosni i Hercegovini (16/17, 17/26; MH-126). Both texts are the free act pages of Službeni glasnik
BiH on sluzbenilist.ba. fetch_act.py splits the law; the Ispravka is applied by amend.py from
scripts/corpus/amendments/state-zakon-o-azilu.json after checking that every inserted text is in the Ispravka's page
(labour_bylaws.apply_amendments). --offline re-splits the pages already downloaded to corpus/state/zakon-o-azilu/raw/.
Python 3 standard library only.
"""
import argparse
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws as lb  # noqa: E402
from fetch_act import ROOT  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-azilu",
    "title": "Zakon o azilu",
    "gazette": "Službeni glasnik BiH 11/16, 16/16",
    "url": SL + "inCqYohz4nh78h77PG4gI=",
    "amendments": [{"act": "16/16", "file": "16-16.html", "url": SL + "c2pUXEz6Nok="}],
}
PUBLISHED = {"issue": "11/16", "date": "2016-02-19",
             "source": "the issue page of Službeni glasnik BiH 11/16 on sluzbenilist.ba ('Broj 11/16 19.2.2016.')"}
NOTES = [
    "Law of the Parliamentary Assembly of BiH, adopted by the House of Representatives and the House of Peoples "
    "(Broj 01,02-02-1-12/15, 9. februara 2016.), published in Službeni glasnik BiH 11/16 (19. 2. 2016, the issue page "
    "on sluzbenilist.ba); in force on the eighth day after publication (čl. 83). It ended Chapter VII ('Međunarodna i "
    "privremena zaštita (azil)') of the Zakon o kretanju i boravku stranaca i azilu (36/08, 87/12; čl. 82 st. 1).",
    "Text: the act page of Službeni glasnik BiH 11/16 on sluzbenilist.ba (free HTML), split by fetch_act.py.",
    "Ispravka Zakona o azilu (Službeni glasnik BiH 16/16, 8. 3. 2016; the secretaries of both Houses, 29. februara "
    "2016.; act page on sluzbenilist.ba), applied here: in čl. 13 st. 1, čl. 14 st. 1 and čl. 63 st. 1 the mark "
    "'2. (1) k)' is replaced by '2. (1) n)'. The mark keeps the '(1)' of a paragraph čl. 2 does not number (čl. 2 is "
    "one paragraph with items a) to ii); item n) defines the family members), as the Ispravka writes it.",
    "Amendments: the act lists of Službeni glasnik BiH 2016–2026 (gazette_toc.py --match AZIL --match "
    "'MEĐUNARODN.*ZAŠTIT', read 2026-12-16, MH-415; 972 issues) list the law (11/16), its Ispravka (16/16) and no act "
    "amending it. They list bylaws under it, not ingested: the Pravilnik o azilu of the Ministry of Security (69/16) and "
    "its Pravilnik o dopunama (75/21), the Council of Ministers' Pravilnik o standardima funkcioniranja i drugim "
    "pitanjima značajnim za rad centra za prihvat i smještaj tražilaca azila (85/22), and the health insurance "
    "Pravilnik (16/17, 17/26; in corpus/). 57 issues list no act and their PDFs were not conclusive (2016: 027 050 "
    "073; 2017: 031 061 063 065; 2018: 073; 2019: 018 031 047 049 051 057 058 067 071; 2020: 003 005 009 011 019 037 "
    "042 050; 2021: 037 055 072; 2022: 002 007 009 020 032 034 036 048 052 058 061 063 088; 2023: 033 067 069 073 089; "
    "2024: 001 030 045 076; 2025: 019 027 055 061 080; 2026: 001 005).",
    "Kept as published: the definitions of čl. 2 end with a stray closing quote ('… ženskih spolnih organa.\"'); čl. 2 item o) 'volja lica bez državljanstva' (the "
    "definition of the intention to apply names stateless persons only); čl. 21 st. 2 and čl. 58 print their items "
    "'(a)', '(b)'; čl. 27 prints item a) with a Cyrillic 'а'; čl. 7, 46, 54 and 55 cite provisions by the law's "
    "short form ('čl. 21. (1)', '53. (1) a)', '41. (6)'), including provisions that do not exist (čl. 53 has no "
    "paragraphs, čl. 41 no paragraph (6)); čl. 54 st. 6 'Izuzetno od stava (4)' (st. 4 bars removal; the exception fits st. 5, the right to state reasons) and 'g), h) i) i j)'; čl. 52 st. 1 tač. b 'džavljanstvo'; čl. 54 st. 2 'vaćanja'; čl. 43 st. 6 "
    "'supsdijarne'; čl. 73 st. 4 'zaštititi'; čl. 78 st. 1 tač. f 'zadravstvenu'; čl. 66 st. 3 'Tražiocu'.",
]


def build(offline: bool) -> None:
    base = lb.folder(ACT)
    raw = base / "raw" / "source.html"
    if not offline:
        raw.parent.mkdir(parents=True, exist_ok=True)
        raw.write_bytes(lb.fetch(ACT["url"]))
    command = [sys.executable, str(HERE / "fetch_act.py"), ACT["url"], "--file", str(raw), "--force",
               "--jurisdiction", ACT["jurisdiction"], "--slug", ACT["slug"], "--title", ACT["title"],
               "--gazette", ACT["gazette"], "--rank", "law"]
    subprocess.run(command, check=True, stdout=subprocess.DEVNULL)
    articles = [json.loads(line) for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    log = lb.apply_amendments(ACT, articles, offline)
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["source_urls"] = [ACT["url"]] + [a["url"] for a in ACT["amendments"]]
    meta["published"] = PUBLISHED
    meta["notes"] = NOTES + [
        "Ispravka applied by scripts/corpus/state_asylum.py (amend.py, edits in scripts/corpus/amendments/"
        "state-zakon-o-azilu.json; every inserted text was found in the Ispravka): " + "; ".join(log) + "."]
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the pages in raw/ instead of downloading")
    build(parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
