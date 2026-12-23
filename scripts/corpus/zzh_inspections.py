#!/usr/bin/env python3
"""Ingests the inspections law of Županija Zapadnohercegovačka (MH-992).

  python3 scripts/corpus/zzh_inspections.py [--offline] [--dump] [--compare] [--law]

Zakon o inspekcijama Županije Zapadnohercegovačke: 4/09 with 12/25 applied (no consolidated text found). Sources, SHA-256
and amendment check: corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: inspections law (MH-992)".

  * 4/09: the inspection administration's copy with a text layer gives the text; the Ministry of Justice and
    Administration's scan with recognised text is its witness (--compare lists the words that differ).
  * 12/25: the gazette pages with a text layer, applied by amend.py (scripts/corpus/amendments/…). Every word an edit
    inserts is looked for in the amending law (--law prints it as read).

A paragraph is a line that opens with '(N)' inside the column's edge (a '(1)' at the edge is a citation broken over two
lines); 'a)', '1)' and '-' start an item, a new line of the paragraph.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import zzh_gazette  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
SLUG = "zakon-o-inspekcijama-zupanije-zapadnohercegovacke"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
BASE, LAW, SCAN = "nn-zzh-4-2009-uip.pdf", "nn-zzh-12-2025.pdf", "nn-zzh-4-2009-12-2025-mp.pdf"
FILES = {   # name: (URL, SHA-256)
    BASE: ("https://uip-zzh.com/files/zakoni/23/4-09a.pdf",
           "b98899bdb1f05730a6355b66086e9462075baa17c723f2d77153c1f7b2c82934"),
    LAW: ("https://uip-zzh.com/files/zakoni/2025/12-25.pdf",
          "90bd9cfeff495571ca00bf1e62c9a341782f5a105e1b6a3ab1ec59a0f649a63d"),
    SCAN: ("https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-inspekcija-4-09-12-25.pdf",
           "5de12b121529f338b24ce8ecd016996548fa63d2d9114a211d10eb81dff95ee8"),
}
PART = re.compile(r"^[IVX]+\s?[.–-]")
SECTION = re.compile(r"^[A-H][).] ")
ARTICLE = re.compile(r"^Članak\s*(\d+)\s*([a-d]?)\s*\.?$")
FIXES = [      # (article, as the lines are read, as printed): the dash continues item b), it starts no item
    ("čl. 53", "u upravnom postupku\n- stručni nadzor;", "u upravnom postupku – stručni nadzor;"),
]
NOTES = [
    "Original text: 4/09 of 18. 3. 2009 (item 74, from p. 190; adopted at the Assembly's 23rd session, 16. 3. 2009, Broj: "
    "01-XXIII-172/09); in force on the eighth day after publication (čl. 192: 26. 3. 2009). Amended by 12/25 of 3. 6. 2025 "
    "(item 449, from p. 694; 21st session, 3. 6. 2025, Broj: 01-02-2-XXI-598/25; čl. 66: eighth day, 11. 6. 2025). 12/25 čl. 65 empowers "
    "an Assembly commission to establish a consolidated text; none was found, so 12/25 is applied here (scripts/corpus/amend.py; "
    "every inserted word is in the amending law).",
    "Source of the words: the inspection administration's copy of 4/09 with a text layer (uip-zzh.com), compared word by word with the "
    "recognised text of the Ministry of Justice and Administration's scan of the gazette pages (mpiuzzh.gov.ba): every difference is a "
    "misreading of the scan. 12/25 is read from gazette pages with a text layer. The page images were not rendered.",
    "Numbering as printed: čl. 17, 19 and 53 number only their second paragraph; čl. 121 got a paragraph '(2)' from 12/25 čl. 36 "
    "beside an unnumbered first one; čl. 60 prints '(2)' twice and čl. 50, as replaced by 12/25 čl. 21, '(3)' twice. In čl. 53 item b) "
    "the text after the line break, '- stručni nadzor', is read as part of the item.",
    "How 12/25 was read: čl. 8 replaces 'Zakon o državnim službenicima' in čl. 24, 31, 37, 45 and 46 in the case of each place; čl. 6 "
    "leaves čl. 21 with a comma where the predicate of the relative clause ('uređuju odnos') stood; čl. 19 deletes 'Razrješenje i', and "
    "čl. 46 is given a capital letter; čl. 24 prints the new item l) of čl. 65 as '1)' and čl. 14 the word 'termoenergetski' with a "
    "break in it; čl. 35 and 55 insert articles 117a, 117b and 170a to 170d, the latter under a new title H). The deletion of čl. 42 "
    "(dismissal) leaves dismissal to the civil service law (čl. 9).",
    "Provisions of 12/25 that change no text, kept out of the articles: čl. 62: 'Ravnatelj Županijske uprave će u roku od 90 dana od dana "
    "stupanja na snagu ovog Zakona donijeti Pravilnik iz članka 28. ovog Zakona.'; čl. 63: 'Ravnatelj Županijske uprave će u roku od 60 "
    "dana od dana stupanja na snagu ovog Zakona uskladiti pravilnik o unutarnjem ustrojstvu s odredbama ovog Zakona.'; čl. 64: 'Postupci "
    "koji nisu pravomoćno okončani do stupanja na snagu ovog Zakona završiti će se po odredbama propisa koji je bio na snazi u vrijeme "
    "pokretanja postupka.'; čl. 65 and 66 (consolidated text, entry into force).",
    "Ended: čl. 40 (the inspectors' pay supplements of up to 30%). The Zakon o plaćama i naknadama korisnika Proračuna Županije "
    "Zapadnohercegovačke (14/26, in corpus/), čl. 57 st. (1) g): 'Danom primjene ovoga Zakona prestaju važiti: … odredbe članka 40. "
    "Zakona o inspekcijama Županije Zapadnohercegovačke', applied from 1. 6. 2026 (its čl. 60). The text stays here and the norms carry "
    "the condition.",
    "References as printed, not corrected: čl. 177 st. (1) d) cites čl. 116 st. (1) for not naming a person to take part, a duty 12/25 "
    "čl. 34 removed from that paragraph, and čl. 178 still fines the person so named; čl. 177 st. (1) h) no longer cites čl. 135 and 136; "
    "čl. 179 fines 'prekršaj iz članka 137.', which is a power of the inspector (an oral ban on finding more than two misdemeanours).",
    "Printed as published: čl. 2 and 19 'slijedeće'; čl. 53 'socijale zaštite'; čl. 60 'izrađuje,vodi'; čl. 69 'elektoenergetske', "
    "'prjenos', 'namjenjeni'; the heading of čl. 86 'Obveza davanje'; čl. 116 st. (2) 'odgovornoj osobi … koji'; čl. 146 st. (8) 'koja na odlaže' "
    "(read: 'ne odlaže'); čl. 147 'materijala sredstva', 'iz stavka (1) ovog članka robe'; čl. 162 st. (4) 'zahtjeva duži rok', st. (6) "
    "'Troškovi … snosi'; čl. 177a st. (1) '20,000,00 KM' (read: 20.000,00 KM); čl. 76a st. (3), 111 and 161 st. (3) as inserted.",
    "Amendment check (2026-12-23, MH-992): the inspection administration and the Ministry of Justice and Administration list the law with "
    "4/09 and 12/25, and the pay law of 10. 6. 2026 (14/26 čl. 57 st. (1) g)) cites the same two issues. The gazette's own lists need a "
    "login and were not read.",
]


def fetch(name: str, offline: bool) -> bytes:
    url, sha = FILES[name]
    path = FOLDER / "raw" / name
    if not (offline and path.exists()):
        req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=60) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != sha:
        raise SystemExit(f"{name}: SHA-256 {digest}, not {sha}: the file changed")
    return data


def base_articles(rows: list) -> list[dict]:
    start = next(i for i, r in enumerate(rows) if r.text.startswith("I. OPĆE ODREDBE"))
    end = next(i for i in range(start, len(rows)) if rows[i].text.startswith("Bosna i Hercegovina"))
    lefts: dict[tuple[int, bool], float] = {}
    for r in rows[start:end]:
        if not r.bold and not r.label:
            key = (r.page, r.x0 > 294)
            lefts[key] = min(lefts.get(key, 9999.0), r.x0)
    articles: list[dict] = []
    part = section = title = ""
    for r in rows[start:end]:
        text = " ".join(r.full.split())
        item = re.match(r"^(?:[a-z]|\d+)\) ", text)      # a bold label before plain words is no title
        plain = ARTICLE.match(text) or (title == "heading" and not r.label and ")" not in articles[-1]["heading"])
        if (r.bold and not item) or plain:      # čl. 179 sets its number and title in plain type
            if m := ARTICLE.match(text):
                articles.append({"article": f"čl. {m.group(1)}{m.group(2)}", "part": part}
                                | ({"section": section} if section else {}) | {"heading": "", "paragraphs": []})
                title = "heading"
            elif PART.match(text):
                part, section, title = text, "", "part"
            elif SECTION.match(text):
                section, title = text, "section"
            elif title == "part":
                part += " " + text
            elif title == "section":
                section += " " + text
            elif title == "heading":
                articles[-1]["heading"] = f"{articles[-1]['heading']} {text}".strip()
            else:
                raise SystemExit(f"p.{r.page}: bold line {text!r}")
            continue
        title = ""
        paragraphs = articles[-1]["paragraphs"]
        left = lefts[(r.page, r.x0 > 294)]
        numbered = re.match(r"^\(\d+\)$", r.label)
        if not paragraphs or (numbered and r.label_x > left + 6):
            paragraphs.append(text)
        elif item or (r.label and not numbered):
            paragraphs[-1] += "\n" + text
        else:
            paragraphs[-1] += " " + text
    for ident, old, new in FIXES:
        a = articles[amend.find(articles, ident)]
        fields = [a["heading"], *a["paragraphs"]]
        if (n := sum(f.count(old) for f in fields)) != 1:
            raise SystemExit(f"{ident}: fix {old!r} met {n} times")
        a["heading"], *a["paragraphs"] = [f.replace(old, new) for f in fields]
    return articles


def words(text: str) -> list[str]:
    return re.findall(r"\w+", text)


def compare(articles: list[dict], offline: bool) -> None:
    """The words in which the recognised scan of 4/09 differs from the text."""
    mine = words("\n".join("\n".join([a["heading"], *a["paragraphs"]]) for a in articles))
    rows = zzh_gazette.rows(fetch(SCAN, offline))
    start = next(i for i, r in enumerate(rows) if "OPĆE ODREDBE" in r.text)
    end = next(i for i, r in enumerate(rows) if "172/09" in r.text)
    theirs = words("\n".join(r.full for r in rows[start:end] if not ARTICLE.match(r.text)))
    for tag, i, j, k, m in difflib.SequenceMatcher(None, mine, theirs, autojunk=False).get_opcodes():
        if tag != "equal" and "".join(mine[i:j]) != "".join(theirs[k:m]):
            print(f"{' '.join(mine[max(0, i - 3):i])} [{' '.join(mine[i:j])}] ~ [{' '.join(theirs[k:m])}]")


def law_text(offline: bool) -> str:
    """The amending law's lines, its ligatures and soft hyphens undone."""
    text = "\n".join(r.full for r in zzh_gazette.rows(fetch(LAW, offline)))
    text = text.replace("ﬁ", "fi").replace("\u00ad", "").replace("¬", "")
    return re.sub(r"(\w)-\n(?=[a-zčćđšž])", r"\1", text)


def check_edits(edits: list[dict], law: str) -> None:
    """Every word an edit inserts is in the amending law (or in the words it replaces)."""
    known = set(words(law))
    for e in edits:
        article = e.get("article") if isinstance(e.get("article"), dict) else {}
        new = [e.get("new", ""), e.get("text", ""), *e.get("paragraphs", []), *article.get("paragraphs", []),
               article.get("section", ""), article.get("heading", "")]
        if missing := {w for w in words("\n".join(new)) if w not in known} - set(words(e.get("old", ""))) - INFLECTED:
            raise SystemExit(f"{e['by']}: words not in the amending law: {missing}")


INFLECTED = {"Suspenzija"}      # čl. 46 opens with the word once 'Razrješenje i' is gone


def build(args: argparse.Namespace) -> None:
    if args.law:
        print(law_text(args.offline))
        return
    articles = base_articles(zzh_gazette.rows(fetch(BASE, args.offline)))
    if len(articles) != 192:
        raise SystemExit(f"{len(articles)} articles in the base text")
    if args.compare:
        compare(articles, args.offline)
        return
    path = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
    edits = json.loads(path.read_text(encoding="utf8"))
    check_edits(edits, law_text(args.offline))
    amend.apply(articles, edits)
    if problems := [p for p in check_sequence(articles) if p.split(' has no text')[0] not in REPEALED]:
        raise SystemExit(f"{problems}")
    if args.dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']} | {a.get('section')}] {a.get('heading')}"] + a["paragraphs"]))
        return
    meta = {"title": "Zakon o inspekcijama Županije Zapadnohercegovačke", "jurisdiction": JURISDICTION, "rank": "law",
            "gazette": "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25",
            "source_urls": [url for url, _ in FILES.values()],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": count_articles(articles), "notes": NOTES, "repealed": REPEALED,
            "published": {"issue": "4/09", "date": "2009-03-18",
                          "source": "the masthead of the gazette page ('STRANICA 190 - BROJ 4 … SRIJEDA, 18. OŽUJKA 2009.')"}}
    order = ("article", "part", "section", "heading", "paragraphs")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if a.get(k) or k == "paragraphs"}, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {count_articles(articles)} articles")


REPEALED = {"čl. 42": {"by": "12/25 čl. 16", "footnote": "Članak 42. briše se."}}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles")
    parser.add_argument("--compare", action="store_true", help="list the words in which the scan differs from the 4/09 text")
    parser.add_argument("--law", action="store_true", help="print the amending law's lines")
    build(parser.parse_args())
    return 0


if __name__ == "__main__":
    sys.exit(main())
