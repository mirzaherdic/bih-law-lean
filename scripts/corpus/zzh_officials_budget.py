#!/usr/bin/env python3
"""Ingests the elected officials' rights law and the 2026 budget execution law of Županija Zapadnohercegovačka (MH-993).

  python3 scripts/corpus/zzh_officials_budget.py [--offline] [--dump] [SLUG ...]

Two acts, neither with a consolidated text; sources, SHA-256 and amendment checks in
corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: elected officials' rights and 2026 budget execution laws (MH-993)":

  * Zakon o pravima izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika u institucijama vlasti: 8/07 with 18/11,
    5/17 and 26/22, all four in one recognised scan of the gazette pages. A first-line indent starts a paragraph; FIXES
    holds the letters the text layer misreads, each read on the page image.
  * Zakon o izvršavanju Proračuna ŽZH za 2026. godinu: 28/25 with 14/26, gazette pages with a text layer, assembled by
    zzh_civil_service.assemble.

The amending laws are applied by amend.py (scripts/corpus/amendments/); every word an edit inserts is looked for in the
amending laws.
"""
import argparse
import datetime as dt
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
import zzh_civil_service as civil  # noqa: E402
import zzh_gazette  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
RIGHTS = "zakon-o-pravima-izabranih-duznosnika-nositelja-izvrsnih-funkcija-i-savjetnika-u-zupaniji-zapadnohercegovackoj"
BUDGET = "zakon-o-izvrsavanju-proracuna-zupanije-zapadnohercegovacke-za-2026-godinu"

FILES = {   # name: (URL, SHA-256)
    "nn-zzh-8-2007-26-2022-mp.pdf": (
        "https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-007-1.pdf",
        "c57bcc25e4dc0c839bfc33903f448cd001fe75a32e0bd26b556243a6f13460d7"),
    "nn-zzh-28-2025.pdf": (
        "https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1045_zakon-o-izvrsenju-proracuna-26-28-25.pdf",
        "ad98fb82e58d61f5f3769e63666b9331b25cdb462e5b408c242974bbafaeac0f"),
    "nn-zzh-14-2026-proracun.pdf": (
        "https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1046_zakon-o-izvrsenju-proracuna-26-14-26.pdf",
        "2e8187f86be0cdac30030c98db4701fb6810979062d79104dac6fcf6d0158293"),
}

# What the text layer of 8/07 misreads (read on the page image): each is met once
FIXES = [("izvršjiih", "izvršnih"), ("SkupStine", "Skupštine"), ("dužnosnici’ i", "dužnosnici i"),
         ("O dBavljanju", "u obavljanju"), ("0 načinjenim", "o načinjenim"), ("1 namještenike", "i namještenike")]
# Words of the edits the amending laws' text layer misreads or splits (read on the page image)
READ = {RIGHTS: {"ga", "je", "rješenjem"}, BUDGET: set()}

civil.ONE_COLUMN[BUDGET] = ()
civil.HYPHENS[BUDGET] = ("05-ispr",)


def fetch(name: str, slug: str, offline: bool) -> bytes:
    url, sha = FILES[name]
    path = ROOT / "corpus" / JURISDICTION / slug / "raw" / name
    if not (offline and path.exists()):
        req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != sha:
        raise SystemExit(f"{name}: SHA-256 {digest}, not {sha}: the file changed")
    return data


def rights_articles(rows: list) -> list[dict]:
    """The 2007 law. Paragraphs open 12 to 18 pt inside the column, dash items too; an item's next line stands further in."""
    start = next(i for i, r in enumerate(rows) if r.text == "I. TEMELJNE ODREDBE")
    end = next(i for i in range(start, len(rows)) if rows[i].text == "Bosna i Hercegovina")
    lefts: dict[tuple[int, bool], float] = {}
    for r in rows[start:end]:
        key = (r.page, r.x0 > 294)
        lefts[key] = min(lefts.get(key, 999.0), r.label_x or r.x0)
    lefts[(1, True)] = min(r.x0 for r in rows if r.page == 1 and r.x0 > 294)
    articles: list[dict] = []
    titles = {"part": "", "section": ""}
    open_title = ""     # the title the last line belongs to
    for r in rows[start:end]:
        text = " ".join(r.text.split())
        if m := re.match(r"^\W*Članak (\d+)\.?$", text):
            articles.append({"article": f"čl. {m.group(1)}", "part": titles["part"]}
                            | ({"section": titles["section"]} if titles["section"] else {}) | {"paragraphs": []})
            open_title = ""
            continue
        indent = r.x0 - lefts[(r.page, r.x0 > 294)]
        if re.match(r"^[IV]+\. [A-ZČĆĐŠŽ ,]+$", text):
            titles.update(part=text, section="")
            open_title = "part"
            continue
        in_list = articles and articles[-1]["article"] == "čl. 7" and articles[-1]["paragraphs"] \
            and not text.startswith("11. ")
        if re.match(r"^\d+\. [A-ZČĆĐŠŽ]", text) and not in_list:
            titles["section"] = text
            open_title = "section"
            continue
        if open_title:
            titles[open_title] += " " + text
            continue
        paragraphs = articles[-1]["paragraphs"]
        text = re.sub(r" ?\.{4,} ?", " | ", text)     # the dot leaders of čl. 7
        if r.label == "-":
            paragraphs[-1] += f"\n- {text}"
        elif in_list and (re.match(r"^\d\. ", text) or text == "Koeficijent"):
            paragraphs[-1] += ("\n" if text != "Koeficijent" else " | ") + text
        elif not paragraphs or 11 < indent < 19:
            paragraphs.append(text)
        else:
            paragraphs[-1] += " " + text
    met = dict.fromkeys(FIXES, 0)
    for a in articles:
        for i, p in enumerate(a["paragraphs"]):
            for fix in FIXES:
                met[fix] += p.count(fix[0])
                p = p.replace(*fix)
            a["paragraphs"][i] = p
    if wrong := [k for k, n in met.items() if n != 1]:
        raise SystemExit(f"fixes not met once: {wrong}")
    return articles


def budget_articles(rows: list, show: bool) -> list[dict]:
    start = next(i for i, r in enumerate(rows) if r.text == "ZA 2026. GODINU") + 1
    end = next(i for i, r in enumerate(rows) if r.text.startswith("Broj: 01-02-1-XXIV-1545/25"))
    end = max(i for i in range(start, end) if rows[i].text == "Bosna i Hercegovina")
    for r in rows[start:end]:
        if re.match(r"^[ab]\) [A-Z]+:$", r.text):   # čl. 7: two items set in bold, no titles
            r.font = "plain"
    articles, log = civil.assemble(rows[start:end], BUDGET)
    if show:
        print(json.dumps(log, ensure_ascii=False, indent=1))
    elif log["hyphens"]:
        raise SystemExit(f"line-end hyphens to read on the page: {log['hyphens']}")
    return articles


def check_edits(slug: str, edits: list[dict], law: str) -> None:
    """Every word an edit inserts is in the amending laws, in the words it replaces, or read on the page (READ)."""
    known = set(civil.words(law)) | READ[slug]
    for e in edits:
        article = e.get("article") if isinstance(e.get("article"), dict) else {}
        new = [e.get("new", ""), e.get("text", ""), *e.get("paragraphs", []), *article.get("paragraphs", [])]
        if missing := set(civil.words("\n".join(new))) - known - set(civil.words(e.get("old", ""))):
            raise SystemExit(f"{e['by']}: words not in the amending law: {missing}")


def build_articles(slug: str, offline: bool, show: bool) -> list[dict]:
    if slug == RIGHTS:
        rows = zzh_gazette.rows(fetch("nn-zzh-8-2007-26-2022-mp.pdf", slug, offline))
        articles, law = rights_articles(rows), "\n".join(r.full for r in rows if r.page > 4)
    else:
        articles = budget_articles(zzh_gazette.rows(fetch("nn-zzh-28-2025.pdf", slug, offline)), show)
        law = "\n".join(r.full for r in zzh_gazette.rows(fetch("nn-zzh-14-2026-proracun.pdf", slug, offline)))
    if len(articles) != {RIGHTS: 30, BUDGET: 65}[slug]:
        raise SystemExit(f"{slug}: {len(articles)} articles in the base text")
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    check_edits(slug, edits, law)
    amend.apply(articles, edits)
    if problems := check_sequence(articles):
        raise SystemExit(f"{slug}: {problems}")
    return articles


ACTS: dict[str, dict] = {
    RIGHTS: {
        "title": "Zakon o pravima izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika u institucijama vlasti u "
                 "Županiji Zapadnohercegovačkoj",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 8/07, 18/11, 5/17, 26/22",
        "paragraphs_by_position": True,
        "files": ["nn-zzh-8-2007-26-2022-mp.pdf"],
        "published": {"issue": "8/07", "date": "2007-06-29",
                      "source": "the masthead of the gazette page ('STRANICA 214 - BROJ 8 … PETAK 29. LIPNJA 2007.')"},
        "notes": [
            "Original text: 8/07 of 29. 6. 2007 (item 207, pp. 214-217; adopted at the Assembly's 8th session, 26. 6. 2007, "
            "Broj: 01-VIII-345/07); in force on the eighth day after publication (čl. 30: 7. 7. 2007). Amended by 18/11 of "
            "29. 12. 2011 (item 369, pp. 430-431, Broj: 01-02-1-XI-1085/11; eighth day, 6. 1. 2012), 5/17 of 10. 4. 2017 (item "
            "130, p. 139, Broj: 01-02-1-XXIII-404/17; eighth day, 18. 4. 2017) and 26/22 of 15. 9. 2022 (item 577, pp. "
            "1228-1229, Broj: 01-02-1-XXXII-918/22; eighth day, 23. 9. 2022). No official consolidated text was found: the three "
            "laws are applied here (scripts/corpus/amend.py; every inserted word found in the amending laws).",
            "Ended: the provisions on pay, allowances and other material rights. The Zakon o plaćama i naknadama korisnika "
            "Proračuna Županije Zapadnohercegovačke (14/26, in corpus/), čl. 57 st. (1) c): 'Danom primjene ovoga Zakona "
            "prestaju važiti: … odredbe Zakona o pravima izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika … koje se "
            "odnose na plaće, naknade i druga materijalna prava izabranih dužnosnika, nositelja izvršnih funkcija i "
            "savjetnika', applied from 1. 6. 2026 (its čl. 60). It lists no articles. Read here as the whole of chapter II, čl. 4 "
            "to 23 ('Pravo na plaću, naknadu plaće i drugih materijalnih troškova'); their text stays and their norms carry the "
            "condition. Chapters I, III and IV (status of advisers, years of service, employment rights, annual leave) are not "
            "read as ended; čl. 1 st. 1 still names pay as the law's subject. By čl. 58 of that law, proceedings on allowances "
            "and other material rights begun before it entered into force (18. 6. 2026) end under the earlier provisions.",
            "Source of the words: a recognised scan of the gazette pages of all four issues, with neighbouring acts (the canton's "
            "Ministry of Justice and Administration, mpiuzzh.gov.ba). Pages 1 to 6 and 8 of the file were read on the page image "
            "as well (rendered with a browser's PDF viewer); page 7 (5/17) in the text layer only. Six misread places of 8/07 "
            "were set to the page (FIXES in scripts/corpus/zzh_officials_budget.py). In čl. 7 the dot leaders before a "
            "coefficient, and the column title 'Koeficijent', are written ' | '.",
            "The law of 2007 numbers no paragraph and cites them by position; the amending laws number the ones they write, so "
            "an amended article can mix both (čl. 10, 11).",
            "How the amending laws were read: 18/11 čl. 2 deletes 'i Federaciji Bosne i Hercegovine' in čl. 2, where the words "
            "stand twice: both are deleted. 18/11 čl. 3 replaces 'stavak (2)' of čl. 3 with the definition of advisers, which was "
            "its third paragraph: read as st. 3 (without effect today, 26/22 replaced the article). 18/11 čl. 6 adds 'bez "
            "položajnog dodatka' after 'plaće' in čl. 9 st. 1. 5/17 čl. 1 deletes čl. 10 st. 3 without renumbering; 26/22 čl. 3 "
            "deletes 'stavak 4)' and makes st. (5) st. (3): the paragraph on the monthly payment is now the third (printed "
            "without a number). 26/22 čl. 2 calls items a) and b) of čl. 3a st. (1) 'stavci'.",
            "Provision of 18/11 that changes no text, kept out of the articles: čl. 9: 'Danom stupanja na snagu ovog Zakona "
            "prestaju važiti propisi kojim su bila regulirana prava i obveze savjetnika u institucijama vlasti u Županiji "
            "Zapadnohercegovačkoj.'",
            "References left behind, as printed: čl. 3b cites 'članka 3. stavka (1) točke 1. i članka 3. stavka (2) točke 1. i "
            "2.' and čl. 23 st. 1 'članka 3. stavka (1) točka 1.', but 26/22 letters the items of čl. 3 (a) to d); a) and b)), and "
            "its a) stands where the first item stood; 26/22 gave the deputy president's advisers to čl. 3a (item c)), not to "
            "čl. 3b. Čl. 3a st. (1) cites 'članka 7. stavka (1) točke 3.', in chapter II.",
            "Printed as published: three sections of chapter II carry the number '11.' (before čl. 8, 9 and 10; the sequence "
            "asks for 2., 3. and 4.), and 11. comes again before čl. 22; the title 'U ŽUPANIJI ZAPADNHERCEGOVAČKOJ'; čl. 3 st. "
            "(3) 'savjetnici, predsjednika'; čl. 3a st. (1) a) 'imenuju' and 'b).', b) 'od nositelja iz članka 3.' (without "
            "'funkcije'), st. (5) 'pod zakonski' and 'radim mjestom'; čl. 8 'koju je ostvario'; čl. 11 st. 3 'iz ovog obavlja se'; "
            "čl. 24 'sukadno'.",
            "Amendment check (2026-12-23, MH-993): the Ministry of Justice and Administration lists the law with 8/07, 18/11, "
            "5/17 and 26/22, and the pay law of 10. 6. 2026 (14/26 čl. 57 st. (1) c)) cites the same four issues. The gazette's "
            "own lists need a login and were not read.",
        ],
    },
    BUDGET: {
        "title": "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26",
        "files": ["nn-zzh-28-2025.pdf", "nn-zzh-14-2026-proracun.pdf"],
        "published": {"issue": "28/25", "date": "2025-12-22",
                      "source": "the masthead of the gazette page ('STRANICA 2182 - BROJ 28 PONEDJELJAK 22. PROSINCA 2025.')"},
        "notes": [
            "Original text: 28/25 of 22. 12. 2025 (item 785, pp. 2182-2193; adopted at the Assembly's 24th session on the same "
            "day, Broj: 01-02-1-XXIV-1545/25); in force on the day after publication (čl. 65: 23. 12. 2025), applied to the fiscal "
            "year 2026. Amended by 14/26 of 10. 6. 2026 (item 518, pp. 830-831; 26th session, 10. 6. 2026, Broj: "
            "01-02-1-XXVI-671/26; eighth day, 18. 6. 2026). No official consolidated text was found: 14/26 is applied here "
            "(scripts/corpus/amend.py; every inserted word found in the amending law).",
            "The base of the salary: čl. 29 st. (2), inserted by 14/26, sets for 2026 the base (680,00 KM gross) and the point "
            "(1,00; 1,10 for employees) of čl. 5 of the Zakon o plaćama i naknadama korisnika Proračuna (14/26, in corpus/), for "
            "the officials, civil servants, employees, police officers and school staff. They apply 'od dana primjene "
            "županijskog zakona kojim se reguliraju plaće i naknade', which is 1. 6. 2026 (čl. 60 of that law), before the "
            "amending law itself entered into force.",
            "Source: the gazette's pages with a text layer, posted by the canton's inspection administration (uip-zzh.com, "
            "'Legislativa'). Text as read (scripts/corpus/zzh_officials_budget.py): printed lines joined; the quotation marks "
            "(two apostrophes, '\"', ',,') and their gaps as printed.",
            "How 14/26 was read: its čl. 2 to 6 and 9 to 12 add 8/26 to the citations of the Zakon o proračunima (30/20, 41/23, "
            "12/25); čl. 8 adds 8/26 to the Zakon o socijalnoj zaštiti in čl. 36 st. (1). Its čl. 7 replaces st. (1) of čl. 29, "
            "inserts st. (2) and (3), renumbers (2) to (8) as (4) to (10) and replaces the last, which no longer gives the "
            "Government the base of the salary, only the meal and annual leave allowances.",
            "Reference left behind: čl. 29 st. (9) (before 14/26 st. (7)) still exempts vocational and music schools from "
            "'stavka (5) i (6) ovoga članka'. The rules on contracts for services it means are now st. (7) and (8); st. (5) and "
            "(6) are the notice of employment changes and the Government's consent to hiring. Kept as printed; its norm says so.",
            "Printed as published: 'Član 34.', 'Član 39.' and 'Član 49.' among 'Članak'; the division before čl. 47 is 'VI. "
            "PODNOŠENJE …' without 'POGLAVLJE'; čl. 13 st. (3) 'Županiji Zapadnohercegovačke' and a citation without its closing "
            "marks; čl. 34 'duže su otvoriti' (st. (8)) and unpaired quotation marks (st. (2), (7), (8)), as in čl. 36 and 37; čl. 41 "
            "st. (11) 'Ministarstvo zaštite okoliša'; čl. 49 asks for quarterly reports twice a year; čl. 59 and 60 have nearly "
            "the same title.",
            "Amendment check (2026-12-23, MH-993): the inspection administration lists the law with 28/25 and 14/26 only. The "
            "gazette's own lists need a login and were not read.",
        ],
    },
}


def build(slug: str, offline: bool, show: bool) -> None:
    act = ACTS[slug]
    articles = build_articles(slug, offline, show)
    if show:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']} | {a.get('section')}] {a.get('heading')}"] + a["paragraphs"]))
        return
    folder = ROOT / "corpus" / JURISDICTION / slug
    meta = {"title": act["title"], "jurisdiction": JURISDICTION, "rank": "law", "gazette": act["gazette"],
            "source_urls": [FILES[f][0] for f in act["files"]],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False}
    if act.get("paragraphs_by_position"):
        meta["paragraphs_by_position"] = True
    meta |= {"articles": count_articles(articles), "notes": act["notes"], "published": act["published"]}
    order = ("article", "part", "section", "heading", "paragraphs")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if k in a}, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{slug}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("slugs", nargs="*", metavar="SLUG", help="default: both acts")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles and the assembly's decisions")
    args = parser.parse_args()
    for slug in args.slugs or ACTS:
        build(slug, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
