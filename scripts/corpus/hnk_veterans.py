#!/usr/bin/env python3
"""Ingests the law of Hercegovačko-neretvanski kanton on the supplementary rights of veterans (MH-3051).

  python3 scripts/corpus/hnk_veterans.py [--offline] [--compare]

Zakon o dopunskim pravima branilaca i članova njihovih porodica, Službene novine HNK 6/18, with 4/21, 7/22 and 11/23 applied by
amend.py. The Ministry for veterans posts one PDF of the gazette pages: 6/18, 4/21 and 7/22 have a text layer, 11/23 is a scan,
transcribed under transcribed/. The articles' titles are plain lines the reader joins to the text: TITLES lists those.

--compare prints the word differences from the unofficial consolidated text on the City of Mostar's site.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import doc_text  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import ARTICLE, check_sequence, count_articles, split_articles  # noqa: E402

usk.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
JURISDICTION = "canton-hercegovacko-neretvanski"
SLUG = "zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica"
REGISTER = "https://mb.hnzk.ba/hr/mbhnz-akti-4"
ASSETS = ("https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/"
          "org_cmnfsxps500f2012sa8oavfbh/assets/2026-05-26/")
FILES = {
    "gazette-pages-bs.pdf": (ASSETS + "zakon-o-dopunskim-pravima-branilaca-i-lanova-njihovih-porodi-d171ac2e.pdf",
                             "bbbbb30b954fd49df022f66b7151cec3e45de9dff3103adc15d9d5b0e4139d81"),
    "mostar-consolidated.doc": ("https://mostar.ba/storage/2024/10/Zakon-o-dopunskim-pravima-branitelja-i-clanova-njihovih-"
                                "obitelji-u-HNZ-K.doc", "ce2911abdba5be88675a143a0a04fd422bb0d92da666bf3a4698cb78bfb187db"),
}
TITLES = {
    1: "Predmet Zakona", 4: "Prava utvrđena ovim zakonom i prioriteti za ostvarivanje prava", 5: "Prava kojima se poboljšava kvaliteta života",
    6: "Prava iz oblasti zdravstva", 11: "Prava pri školovanju", 12: "Pravo na prednost kod upisa u obrazovne ustanove",
    13: "Pravo na prednost kod smještaja u studentske domove", 14: "Pravo na prednost pri stipendiranju",
    15: "Pravo na olakšice kod plaćanja naknada u obrazovnim ustanovama", 16: "Pravo na doškolovanje, stručno osposobljavanje i prekvalifikaciju",
    17: "Pravo na prednost pri zapošljavanju",
    20: "Pravo na pomoć u projektima samozapošljavanja, otvaranja radnih mjesta drugih oblika radnog angažiranja",
    24: "Uslovi i prioriteti stambenog zbrinjavanja", 29: "Prava nakon smrti korisnika", 34: "Ostala prava branilaca i članova njihovih porodica",
    35: "Pravo na jednokratnu novčanu pomoć za stanje socijalne i druge vanredne potrebe",
    36: "Pravo na prednost bez čekanja u redu u javnim ustanovama", 37: "Pravo na prednost kod smještaja u staračke domove",
    39: "Pravo na novčanu pomoć za obilježavanje značajnih datuma, očuvanje digniteta i vrijednosti odbrambeno-oslobodilačkog rata",
    40: "Obaveze korisnika prava", 43: "Akti koje donosi nadležni organ jedinica lokalne samouprave", 45: "Prestanak prava",
    47: "Ažuriranje podataka", 50: "Kaznene odredbe za prekršaj pravnih lica", 51: "Kaznene odredbe za odgovorno lice",
    52: "Osiguranje novčanih sredstava", 53: "Druga prava u nadležnosti jedinica lokalne samouprave", 54: "Usklađivanje normativnih akata",
    55: "Započeti postupci", 56: "Nastavak primjene propisa", 57: "Prestanak važenja dosadašnjeg Zakona", 58: "Stupanje na snagu zakona",
}
DIVISIONS = ("DIO ", "POGLAVLJE ")
SUBDIVISION = re.compile(r"^(Odjeljak [A-C]\.|Pododjeljak \d\.)")
# compounds broken at a line end, and words the text layer runs together
LAYER = [("Hercegovačkoneretvansk", "Hercegovačko-neretvansk"), ("odbrambenooslobodilačk", "odbrambeno-oslobodilačk"),
         ("banjskoklimatsk", "banjsko-klimatsk"), ("demobilisanogbranioca", "demobilisanog branioca"), ("cijene1m2", "cijene 1m2"),
         ("porodicenezaposlenog", "porodice nezaposlenog"), ("ispunjavauslove", "ispunjava uslove"), ("d)stava", "d) stava")]


def fetch(name: str, offline: bool) -> bytes:
    url, sha = FILES[name]
    raw = usk.fetch(url, ROOT / "corpus" / JURISDICTION / SLUG / "raw" / name, offline)
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{name}: not the file read in MH-3051")
    return raw


def gazette_lines(raw: bytes) -> list[str]:
    """The PDF's paragraphs, without the running headers; LAYER put right; an item the page
    starts on a line of its own ('b)prava …') and the reader joined to the item above goes back to its own line."""
    lines = []
    for line in pdf_text.pdf_lines(raw, ARTICLE):
        for old, new in LAYER:
            line = line.replace(old, new)
        if re.fullmatch(r"(\d+\. \w+, \d{4}\.)( ?Broj \d+ ?- Strana +\d+)?( SLUŽBENE NOVINE)?|SLUŽBENE NOVINE|"
                        r"Broj \d+ ?- Strana +\d+( SLUŽBENE NOVINE)?|Hercegovačko-neretvanskog kantona", line):
            continue
        line = re.sub(r"(?<=[,;.):]) ([a-g]\))(?=[A-Za-zčćžšđ]\w)", r"\n\1", line)
        lines += [re.sub(r"^([a-g]\))(?=\S)", r"\1 ", x) for x in line.split("\n")]
    joined: list[str] = []
    for line in lines:   # a paragraph broken at the foot of a column goes on in small letters or with a number
        if joined and re.match(r"[a-zčćžšđ]+[ ,]", line) and not joined[-1].endswith((".", ":", ";")) and not re.match(r"[a-g][.)] ", line):
            joined[-1] += " " + line
        else:
            joined.append(line)
    return joined


def base(lines: list[str]) -> list[dict]:
    start = next(i for i, x in enumerate(lines) if x.startswith("DIO PRVI"))
    end = next(i for i in range(start, len(lines)) if lines[i].startswith("Bosna i Hercegovina"))
    part: dict[str, str] = {}
    entries: list[dict] = []
    division = ""
    i = start
    while i < end:
        line = lines[i]
        number = re.fullmatch(r"Član (\d+)\.", line)
        if number:
            division = ""
            n = int(number.group(1))
            i += 1
            if n in TITLES:
                if not lines[i].startswith(TITLES[n] + " "):
                    raise SystemExit(f"čl. {n}: {lines[i][:90]!r}")
                heading, lines[i] = TITLES[n], lines[i][len(TITLES[n]) + 1:]
            else:
                heading = lines[i]
                i += 1
            entries.append({"article": f"čl. {n}", "part": " / ".join(part.values()), "heading": heading, "paragraphs": []})
            continue
        sub = SUBDIVISION.match(line)
        if line.startswith(DIVISIONS) or sub:
            division = "1" if line.startswith("DIO") else "2" if line.startswith("POG") else "3" if line.startswith("Odj") else "4"
            part = {k: v for k, v in part.items() if k < division}
            part[division] = re.sub(r"^(DIO [A-ZČĆŽŠĐ]+) ?[-–] ?", r"\1 - ", re.sub(r"^(Pododjeljak \d\.)(?=\S)", r"\1 ", line))
        elif division in ("1", "2") and line == line.upper():
            part[division] += " " + line
        elif re.match(r"\(\d+\) ", line) or not entries[-1]["paragraphs"]:
            entries[-1]["paragraphs"].append(line)
        else:
            entries[-1]["paragraphs"][-1] += "\n" + line
        i += 1
    return entries


def amending(lines: list[str], number: str) -> str:
    """The text of the amending law signed under `number`, white space collapsed."""
    end = next(i for i, x in enumerate(lines) if x.startswith(f"Broj: {number}"))
    start = max(i for i in range(end) if lines[i] == "ZAKON")
    return " ".join(" ".join(lines[start:end]).split())


NOTES = [
    "Original text: Službene novine HNK 6/18 of 1. 8. 2018 (item 331, pp. 9–18; Assembly, 10. 7. 2018, Broj: 02-01-XXXII-164/18). In force on the "
    "eighth day after its publication (čl. 58): 9. 8. 2018. Its čl. 57 ends the law of the same name (8/06) and its by-laws.",
    "Amended by 4/21 of 8. 6. 2021 (item 222; Broj: 02-01-115/21 of 31. 5. 2021), in force 16. 6. 2021: minors who joined the war, "
    "schooling (čl. 12, 15, 16), purchase of flats (čl. 25), geriatric centres (čl. 34, 37), the subsistence allowance (čl. 39a–39d), eight days to appeal (čl. 44).",
    "Amended by 7/22 of 2. 8. 2022 (item 417; Broj: 02-01-140/22), in force 10. 8. 2022: čl. 8, 17, 18, 20, 30, 31; čl. 39a and 39c replaced.",
    "Amended by 11/23 of 10. 10. 2023 (Broj: 02-01-117/23 of 3. 10. 2023), in force 18. 10. 2023: čl. 18 st. 1, and 6 KM for 5 KM in čl. 39a, paid from 1. 1. 2024 "
    "(st. 5). Its own čl. 2, not part of this text: the Government adopts the act of čl. 18 st. (1) within 60 days of its entry into force.",
    "Source: one PDF of the Bosnian gazette pages posted by the canton's Ministry for veterans (https://mb.hnzk.ba/hr/mbhnz-akti-4). 6/18, 4/21 and 7/22 have a "
    "text layer; 11/23 is a page image, transcribed by hand (scripts/corpus/transcribed/). The amending laws are applied edit by edit; every inserted text is checked "
    "to be in the amending law. The result was compared word by word with the unofficial consolidated text on the City of Mostar's site: they differ only in that "
    "copy's typing errors and in the place of the words of 4/21 čl. 9 (next note).",
    "4/21 čl. 9 puts words in čl. 25 st. (6) 'iza riječi: „samouprave“', but the paragraph has that word twice. They are placed after the second, 'stanova u vlasništvu "
    "jedinica lokalne samouprave', where the genitive 'odnosno dodijele istih' continues 'pravo kupovine'; the City of Mostar's copy places them after the first, "
    "and the Ministry's unofficial text of 10. 1. 2024 prints a different sentence, the start of čl. 26, in that place.",
    "Čl. 25 st. (3), as replaced by 4/21, runs four years 'od dana stupanja na snagu ovog Zakona'; the text does not say whether that is the law of 2018 or the amending law.",
    "Printed so and kept: 'jedinca lokalne samouprave' (čl. 1), 'demoblisanih' (čl. 12), 'Zakona o upravnog postupka' (čl. 44), 'po imovine ili kapitala' (čl. 39c), the letters "
    "'a.'–'e.' of čl. 39a, cited as 'tačaka b), c)…', 'navršene 53 godina', and full stops inside the lists of čl. 20 and 34. Words the text layer runs together "
    "or whose hyphen fell at a line end are put right.",
    "Amendment check (MH-3051, 2026-12-29): the Ministry's list of 26. 5. 2026 names 6/18, 4/21, 7/22 and 11/23; the Assembly's posts from August 2025 to "
    "23. 12. 2026 name no later amendment.",
    "File read (SHA-256): " + "; ".join(f"{url.rsplit('/', 1)[1]} {sha}" for url, sha in FILES.values()) + ".",
]


def compare(articles: list[dict], offline: bool) -> None:
    ours = " ".join(" ".join([a["article"].replace("čl.", "Član") + ".", a["heading"], *a["paragraphs"]]) for a in articles)
    theirs = doc_text.doc_text(fetch("mostar-consolidated.doc", offline))
    def words(text: str) -> list[str]:
        text = re.sub(r"(?m)^(DIO|POGLAVLJE|Odjeljak|Pododjeljak) .*$", "", text)
        return re.findall(r"\w+|[%²]", text)
    a, b = words(ours), words(theirs[theirs.index("Član 1."):theirs.index("Samostalni član")])
    for op, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if op != "equal":
            print(f"{' '.join(a[max(0, i - 4):i])} [{' '.join(a[i:j])} | {' '.join(b[k:m])}]")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in raw/")
    parser.add_argument("--compare", action="store_true")
    args = parser.parse_args()
    lines = gazette_lines(fetch("gazette-pages-bs.pdf", args.offline))
    articles = base(lines)
    scan = (HERE / "transcribed" / f"{JURISDICTION}-zakon-o-izmjeni-i-dopunama-zakona-o-dopunskim-pravima-branilaca-11-23.txt").read_text(encoding="utf8")
    texts = {"4/21": amending(lines, "02-01-115/21"), "7/22": amending(lines, "02-01-140/22"), "11/23": " ".join(scan.split())}
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted([e for e in edits if not e.get("read")], texts)
    log = amend.apply(articles, edits)
    problems = check_sequence(articles)
    if problems or count_articles(articles) != 62:
        raise SystemExit(f"{count_articles(articles)} articles; {problems[:5]}")
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for a in articles:
            out.write(json.dumps({k: a[k] for k in ("article", "part", "heading", "paragraphs") if a.get(k)}, ensure_ascii=False) + "\n")
    meta = {
        "title": "Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu",
        "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": "Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23",
        "published": {"issue": "6/18", "date": "2018-08-01", "source": "the running header of the issue's pages: '1. avgust, 2018. Broj 6 - Strana 10'"},
        "source_urls": [FILES["gazette-pages-bs.pdf"][0]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": NOTES + [f"Edits applied ({len(log)}): " + "; ".join(log) + "."],
    }
    path = folder / "meta.json"
    if path.exists():
        old = json.loads(path.read_text(encoding="utf8"))
        meta |= {k: old[k] for k in ("norms_partial", "validity", "consolidation") if k in old}
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")
    if args.compare:
        compare(articles, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
