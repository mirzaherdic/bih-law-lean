#!/usr/bin/env python3
"""Ingests the two FBiH rulebooks under the foster care law 19/17 (MH-1568).

  python3 scripts/corpus/fbih_foster_care_bylaws.py [housing|register …] [--offline]

- housing: 31/18, housing and material conditions for foster care;
- register: 35/18, the central register of foster care.
Source: the gazette pages (text layer, Bosnian text) on the site of the Kanton Sarajevo ministry for labour and social policy.
The file of 35/18 begins at the title: the preamble stands on a page it does not have. --offline reads the files in raw/.
Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fbih_increased_risk import section, titled  # noqa: E402
from fbih_register_bylaws import squeeze  # noqa: E402
from fbih_register_bylaws_2 import folder, lines_of, raw_file  # noqa: E402
from fbih_register_bylaws_3 import marked  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

SITE = "https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/"
DATED = "running header of the gazette pages; the act list of Službene novine FBiH (gazette_toc.py, MH-1548) gives the same day"
LISTS = ("Act lists of Službene novine FBiH 2018-2026 (gazette_toc.py --gazette fbih, HRANITELJ, UDOMITELJ; MH-1548, 2026-12-24): no amendment; not "
         "conclusive 2018/090, 2019/059 and 061, 2022/004 and 005.")
ACTS = {
    "housing": {
        "slug": "pravilnik-o-stambenim-i-materijalnim-uslovima-za-obavljanje-hraniteljstva-u-federaciji-bosne-i-hercegovine",
        "name": "Pravilnik o stambenim i materijalnim uslovima za obavljanje hraniteljstva u Federaciji Bosne i Hercegovine",
        "issue": "31/18", "date": "2018-04-25", "file": "31_18.pdf", "articles": 11,
        "start": "Na osnovu člana 17. stav (1) tačka i)", "end": "\nBroj 05-02/3-737/18",
        "parts": ["I - OSNOVNE ODREDBE", "II - OPĆI USLOVI ZA OBAVLJANJE HRANITELJSTVA", "III - POSEBNI USLOVI ZA OBAVLJANJE HRANITELJSTVA ZA DJECU",
                  "IV - POSEBNI USLOVI ZA OBAVLJANJE HRANITELJSTVA ZA ODRASLE OSOBE", "V - ZAVRŠNA ODREDBA"],
        "notes": [
            "Issued by the Federal Minister of Labour and Social Policy under čl. 17 st. 1 i) and čl. 58 st. 1 of the foster care law 19/17. Službene "
            "novine Federacije BiH 31/18 (25. 4. 2018), act no. 571; in force on the eighth day after publication (čl. 11), 3. 5. 2018. (MH-1568)",
            "Text: the gazette pages 101-102 (text layer), Bosnian text, on the site of the Kanton Sarajevo ministry for labour and social policy.",
            LISTS],
    },
    "register": {
        "slug": "pravilnik-o-centralnom-registru-u-oblasti-hraniteljstva-u-federaciji-bosne-i-hercegovine",
        "name": "Pravilnik o centralnom registru u oblasti hraniteljstva u Federaciji Bosne i Hercegovine",
        "issue": "35/18", "date": "2018-05-09", "file": "35_18.pdf", "articles": 8,
        "start": "PRAVILNIK\nO CENTRALNOM REGISTRU", "end": "\nBroj 05-02/3-688/18",
        "parts": ["I - OPĆE ODREDBE", "II - SADRŽAJ CENTRALNOG REGISTRA", "III - ZAVRŠNA ODREDBA"],
        "notes": [
            "Issued by the Federal Minister of Labour and Social Policy under čl. 51 st. 4 and čl. 58 st. 5 of the foster care law 19/17. Službene novine "
            "Federacije BiH 35/18 (9. 5. 2018); in force on the eighth day after publication (čl. 8), 17. 5. 2018. (MH-1568)",
            "Text: the gazette pages 159-160 (text layer), Bosnian text, on the site of the Kanton Sarajevo ministry for labour and social policy. The file "
            "begins at the title, so there is no 'preambula'; the legal basis is read in the Croatian text on p. 153 (act no. 671; an OCR copy "
            "of the Federal Ministry of Trade, Wayback Machine).",
            "Printed as they are: 'bavljanje hraniteljstvom' (čl. 4 st. 1), 'nepovoljnih situacije' (čl. 7, point 4 g). The lists of čl. 5 and 7 have "
            "numbered groups ('1.') with lettered items.",
            LISTS],
    },
}
ITEM = re.compile(r"(?:[a-z]\)|-|\d\.) ")


def split(text: str, act: dict) -> list[dict]:
    head, body = text.split("\n@part ", 1)
    preamble, title = ("\n" + head).split("\nPRAVILNIK\n", 1)
    if squeeze("PRAVILNIK " + title).lower() != squeeze(act["name"]).lower():
        raise SystemExit(f"title not as expected: {title}")
    preamble = preamble.strip().replace("\n", " ")
    articles = [{"article": "preambula", "paragraphs": [preamble]}] if preamble else []
    part = ""
    for line in filter(None, map(str.strip, ("@part " + body).split("\n"))):
        if line.startswith("@part "):
            part = line[6:]
        elif found := re.fullmatch(r"Član (\d+)\.", line):
            articles.append({"article": f"čl. {found[1]}", "part": part, "heading": "", "paragraphs": []})
        elif not articles[-1]["heading"]:
            articles[-1]["heading"], rest = titled(line)
            articles[-1]["paragraphs"] += [rest] if rest else []
        elif re.match(r"\(\d+\) ", line) or not articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"].append(line)
        else:
            articles[-1]["paragraphs"][-1] += ("\n" if ITEM.match(line) else " ") + line
    return articles


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    raw = raw_file(act["slug"], act["file"], SITE + act["file"], offline)
    lines = [x for x in lines_of(raw, act["file"]) if "SLUŽBENE NOVINE FEDERACIJE BiH" not in x]   # running headers
    text = section("\n".join(lines), act["start"], act["end"])
    articles = split(marked(text, [("part", title) for title in act["parts"]]), act)
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["articles"]:
        raise SystemExit(f"irregular sequence: {problems} ({count_articles(articles)})")
    meta = {
        "title": act["name"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": f"Službene novine Federacije BiH {act['issue']}",
        "published": {"issue": act["issue"], "date": act["date"], "source": DATED},
        "source_urls": [SITE + act["file"]], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": act["notes"],
    }
    with (folder(act["slug"]) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder(act["slug"]) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{act['slug']}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="ACT", choices=[*ACTS, []], help="housing, register (default: both)")
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
