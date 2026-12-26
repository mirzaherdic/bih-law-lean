#!/usr/bin/env python3
"""Ingests Srednjobosanski kanton's decree on police allowances and its police collective agreement (MH-2217).

  python3 scripts/corpus/sbk_police_allowances.py [--offline]

From whole issues of Službene novine Srednjobosanskog kantona on the Government's site, Bosnian edition, only the acts' pages read:

  * Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika (13/26, item 951), made under čl. 31 of the police pay law;
    it prints two articles 'Član 24.', kept as two entries;
  * Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova (7/25, item 792, 80 articles) with its annex, the criteria for surplus staff;
  * Sporazum o produženju važenja of that agreement (8/26, item 714, 3 articles).

7/25 prints several list items on one line ('a)smrt …b)njegovanje …') and labels without a space ('(1)Na'): each item gets a line and each label a space
(`ITEMS`, `DASHES`); no other character changes, which `same_text` checks. --offline uses the file in each act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import sbk_spatial as sbk  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SITE = "https://www.sbk-ksb.gov.ba"
RUNNING = re.compile(r"^(\d+\. \w+ 202\d\. godine.*|SLUŽBENE NOVINE|SREDNJOBOSANSKOG KANTONA|Broj \d+ [–̶-] ?[Ss]tranica \d+.*)$")
EDITION = "Bosnian edition; the Croatian one was not compared throughout. Preamble and signatures left out."
AGREEMENT = "kolektivni-ugovor-za-policijske-sluzbenike-u-ministarstvu-unutrasnjih-poslova-srednjobosanskog-kantona"

ITEMS = ("čl. 28", "čl. 29", "čl. 38", "čl. 39", "čl. 54", "čl. 68", "čl. 70", "čl. 71")   # 'a)…b)…' printed on one line
DASHES = ("čl. 26", "čl. 50")                                                               # '-…-…' printed on one line

PART_V = "V PLATE, DODACI NA PLATE I NAKNADE PO OSNOVU RADA"
SECTIONS = [("čl. 32", PART_V + "\na) Plata", "a) Plata"), ("čl. 35", "b) Dodaci na platu", "b) Dodaci na platu"),   # (the article above the title, as printed, title)
            ("čl. 38", "c) Naknade po osnovu rada", "c) Naknade po osnovu rada")]

ACTS = {
    "uredba-o-nacinu-ostvarivanja-prava-na-naknade-i-dodatke-na-platu-policijskih-sluzbenika": {
        "title": "Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika Srednjobosanskog kantona",
        "issue": "13/26", "url": SITE + "/images/NOVINE/Binder1%20sluzbene%20novine%2013-26.pdf", "file": "sn-sbk-13-26.pdf",
        "sha256": "7c86275b3c253ab0056c5c645466767824ccb9f305a52fbf57445f9da5be41b1", "pages": (184, 189),
        "first": "DIO PRVI - OPĆE ODREDBE", "signature": "Broj:01-02-8390/2026", "articles": 26, "twice": "čl. 24",
        "joins": [("sa stavovima\n(1) i (2) člana 19.", "sa stavovima (1) i (2) člana 19."), ("iz člana 11.\nZakona, policijski", "iz člana 11. Zakona, policijski"),
                  ("trajanja toga rada.\nKorištenje odobrenih", "trajanja toga rada. Korištenje odobrenih")],
        "published": {"issue": "13/26", "date": "2026-11-13", "source": "the running header of the issue's pages ('Broj 13 – Stranica 3923 … 13. novembra 2026. godine'); its "
                      "masthead prints '13. oktobra 2026.', before the session of 29. 10. 2026 at which the decree was adopted"},
        "notes": [
            "Published in 13/26 (13. 11. 2026, item 951, pp. 3922-3926; adopted by the Government at its 143rd session on 29. 10. 2026, Broj: 01-02-8390/2026). In force on the day after its adoption, 30. 10. 2026 (čl. 25), two weeks before it was published.",
            "Legal basis printed above the title: čl. 31 of the police pay law (11/11, 5/14, 6/19, 8/26).",
            "It ends the decree of the same title (14/11, 10/14, 9/19, 10/25), not in the corpus; that decree was also amended by 5/22, which this one does not name. The transport table of 10/25 stays in use (first čl. 24 st. (2)).",
            "It names no allowance for work on Saturdays, Sundays or other free days: čl. 3 st. (1) lists the allowances of the pay law, čl. 8 st. (1) sends overtime, night work and state holidays to its čl. 17 (MH-2217, BIH-2050).",
            "Printed as published: two articles 'Član 24.' (transitional period; end of earlier acts), then 'Član 25.'; čl. 3 st. (1) has dashes where its st. (2) cites 'tačke d)' (the decree of 14/11 had letters); 'sljedeće naknade' without 'na'; 'naknada za obok'; "
            "'porodiljni', 'rodiljski' and 'porodiljnom dopustu'; čl. 7 st. (2) 'sitema'; čl. 12 'skolopljen'; čl. 13 st. (6) names a 'Tabela 1.' that is not printed with the decree; čl. 13 st. (13) 'Komisija iz stava (1)', the commission being that of st. (12); "
            "čl. 19 b) 'invalidosti'; čl. 20 st. (6) 'pojednom'.",
            "Amendment check (2026-12-26, MH-2217): the texts of 14/26 and 15/26 hold no act amending, correcting or ending it.", EDITION],
    },
    AGREEMENT: {
        "title": "Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
        "issue": "7/25", "url": SITE + "/media/documents/novine%207-25.pdf", "file": "sn-sbk-07-25.pdf",
        "sha256": "7af8002d8f91cd748a718433813b7bba37ee4a42a207c08189151ed21646fd54", "pages": (169, 179),
        "first": "I OPĆE ODREDBE", "signature": "UZ PRETHODNU SAGLASNOST", "articles": 80, "tidy": True,
        "joins": [("NA RADUTE\nZAŠTITA", "NA RADUTE ZAŠTITA"), ("PO OSNOVU\nRADA", "PO OSNOVU RADA"), ("PRAĆENJE PRIMJENE\nKOLEKTIVNOG", "PRAĆENJE PRIMJENE KOLEKTIVNOG"),
                  ("od 01. 05.\n2025.godine.", "od 01. 05. 2025.godine."), ("polici-je", "policije")],
        "published": {"issue": "7/25", "date": "2025-05-30", "source": "the running header of the issue's pages ('30. maja 2025. godine Broj 7')"},
        "notes": [
            "Published in 7/25 (30. 5. 2025, item 792, pp. 2854-2863; signed by the minister of internal affairs, with the Government's prior consent, and the union of the police and employees of the Ministry on 14. 5. 2025, Broj: 01-30-2-730/25 and 34/25 of 15. 5. 2025). Applied from 1. 5. 2025 (čl. 80), before it was signed.",
            "Term: one year (čl. 74 st. (1)) and, if not extended in time, 90 more days (st. (2)). Extended by the agreement in 8/26 (item 714, signed 14. 7. 2026) from 1. 8. 2026; its end is 31. 7. 2026 in the Bosnian and 31. 7. 2027 in the Croatian edition, so the Bosnian year is read as a misprint (that act's notes).",
            "It sets increases of the basic salary for night work, state holidays and overtime (čl. 38) and none for Saturdays, Sundays or other free days; čl. 18 st. (3) gives another day of rest for work on days of weekly rest (MH-2217, BIH-2050). The agreement of 2022 (3/22, extended by 6/23, not in the corpus) has the same čl. 38.",
            "An agreement has rank `bylaw`, as the schema has none for it (MH-1053).",
            "List items printed on one line stand on lines of their own, and a space follows each label ('(1)Na' is '(1) Na'); čl. 34's table is one line per pay grade, 'grade | rank | coefficient'.",
            "Printed as published: čl. 5 st. (1) has a second, unnumbered paragraph; the title of part IV 'NA RADUTE ZAŠTITA'; čl. 40 st. (2) 'iz stava (19) ovoga članka' for st. (1); čl. 49 and 52 '(l)' for '(1)'; čl. 52 'fininansijsku'; the only paragraph '(1)' of čl. 38.",
            EDITION],
    },
    "sporazum-o-produzenju-vazenja-kolektivnog-ugovora-za-policijske-sluzbenike": {
        "title": "Sporazum o produženju važenja Kolektivnog ugovora za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
        "issue": "8/26", "url": SITE + "/images/NOVINE/NOVINE%208-26.pdf", "file": "sn-sbk-08-26.pdf",
        "sha256": "98845d86212d2d9f3781ae4967a3aae5ac5e4b272989d57e36790f844f24ee57", "pages": (205, 207),
        "first": "Član 1.", "signature": "Broj: 01-30-2-730/25", "articles": 3,
        "joins": [("od 1. augusta\n2026. godine", "od 1. augusta 2026. godine"), ("zadržava po četiri\n(4).", "zadržava po četiri (4).")],
        "published": {"issue": "8/26", "date": "2026-07-27", "source": "the issue's date as read for the police pay law's amendment in the same issue (MH-977)"},
        "notes": [
            "Published in 8/26 (27. 7. 2026, item 714; signed on 14. 7. 2026 by the minister of internal affairs, with the Government's prior consent, and the union, Broj: 01-30-2-730/25 and 37/26).",
            "Čl. 1 prints the period 'od 1. augusta 2026. godine do 31. jula 2026. godine', which ends before it begins. The Croatian edition of the same issue prints 'od 1. kolovoza 2026. godine do 31. srpnja 2027. godine': the Bosnian year is a misprint for 2027. Kept as printed.",
            "It extends the agreement of 7/25 (in the corpus).", EDITION],
    },
}


def squeeze(text: str) -> str:
    return re.sub(r"[\s|]", "", text)


def tidied(article: dict) -> list[str]:
    """The article's paragraphs with one list item a line and a space after each label (7/25)."""
    out = []
    for paragraph in article["paragraphs"]:
        text = paragraph
        if article["article"] in ITEMS:
            text = re.sub(r" (?=[a-j]\)\S)", "\n", text)
        if article["article"] in DASHES:
            text = re.sub(r" (?=-[a-zčćđšž])", "\n", text)
        text = re.sub(r"(?m)^(\((?:\d+|l)\)|[a-j]\)|-)(?=\S)", r"\1 ", text)
        if article["article"] == "čl. 34":
            text = re.sub(r"\s*\b([IVX]+ platni razred)\s+(.+?)\s+(\d,\d\d)", r"\n\1 | \2 | \3", text)
            if text.count("\n") != 10:
                raise SystemExit(f"čl. 34: {text.count(chr(10))} pay grades, expected 10")
        if squeeze(text) != squeeze(paragraph):
            raise SystemExit(f"{article['article']}: tidying changed the text")
        out.append(text)
    return out


def titled(articles: list[dict]) -> None:
    """Moves part V's title and its lettered subtitles from the end of the article above to `part` and `section` of the articles they open (čl. 33 to 53)."""
    number = {a["article"]: i for i, a in enumerate(articles)}
    ends = [number[above] for above, _, _ in SECTIONS[1:]] + [number["čl. 53"]]
    for (above, printed, title), last in zip(SECTIONS, ends):
        paragraphs = articles[number[above]]["paragraphs"]
        if not paragraphs[-1].endswith("\n" + printed):
            raise SystemExit(f"{above}: {title!r} is not at its end")
        paragraphs[-1] = paragraphs[-1][:-len(printed) - 1]
        for article in articles[number[above] + 1:last + 1]:
            entry = {"article": article["article"], "part": PART_V, "section": title, **{k: v for k, v in article.items() if k not in ("article", "part")}}
            article.clear()
            article.update(entry)


def criteria(lines: list[str]) -> dict:
    """The annex printed after the signatures of 7/25: a scoring table, one line per printed line."""
    start = lines.index("K R I T E R I J U M I")
    end = next(i for i, line in enumerate(lines) if line.startswith("6. zaposlenik samac"))
    text = "\n".join(lines[start + 1:end + 1])
    for broken in ("DRUGE RADNE\nKARAKTERISTIKE", "od 6. aprila\n1992."):
        if text.count(broken) != 1:
            raise SystemExit(f"annex: {broken!r} not found")
        text = text.replace(broken, broken.replace("\n", " "))
    rows = text.split("\n")
    return {"article": "Kriterijumi", "heading": "Kriterijumi " + " ".join(rows[:2]).lower().replace("ministarstvu", "Ministarstvu"), "paragraphs": rows[2:]}


def build(slug: str, act: dict, offline: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = usk.fetch(act["url"], folder / "raw" / act["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != act["sha256"]:
        raise SystemExit(f"{act['issue']}: SHA-256 {digest}, expected {act['sha256']}")
    pages = [(bottom, top, [line for line in lines if not RUNNING.match(line.text)]) for bottom, top, lines in sbk.some_pages(raw, *act["pages"])]
    lines, hyphens = usk.joined_lines(pages, breaks=sbk.BREAKS)
    title = next(i for i, line in enumerate(lines) if "NAKNADE I DODATKE NA PLATU" in line or line.startswith("ZA POLICIJSKE SLUŽBENIKE"))
    start = lines.index(act["first"], title)
    end = next(i for i, line in enumerate(lines) if i > start and line.startswith(act["signature"]))
    text = "\n".join(usk.rejoin(lines[start:end], hyphens, breaks=sbk.BREAKS)[0])
    for broken, whole in act["joins"]:
        if text.count(broken) != 1:
            raise SystemExit(f"{slug}: {broken!r} found {text.count(broken)} times")
        text = text.replace(broken, whole)
    articles = usk.unmask(split_articles(usk.mask(text.split("\n")), allow_irregular="twice" in act))
    ids = [a["article"] for a in articles]
    single = [a for i, a in enumerate(articles) if not (a["article"] == act.get("twice") and a["article"] in ids[:i])]
    if len(articles) != act["articles"] or check_sequence(single) or (len(single) != len(articles)) != ("twice" in act):
        raise SystemExit(f"{slug}: {len(articles)} articles, expected {act['articles']}; {check_sequence(single)[:5]}")
    if act.get("tidy"):
        titled(articles)
        for article in articles:
            article["paragraphs"] = tidied(article)
        articles.append(criteria(lines[end:]))
    path = folder / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": f"Službene novine Srednjobosanskog kantona {act['issue']}", "source_urls": [act["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": act["notes"], "published": act["published"],
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(articles)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        build(slug, act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
