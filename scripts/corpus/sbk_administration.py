#!/usr/bin/env python3
"""Ingests the law of Srednjobosanski kanton on the organisation of its administration (MH-1365, MH-1737).

  python3 scripts/corpus/sbk_administration.py [--offline]

Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona,
Službene novine Srednjobosanskog kantona 15/12 (item 473, 34 articles), with the Zakon o izmjeni i dopuni 11/19 (item
695: 'mladih' in čl. 4 tač. h), čl. 12 replaced) applied by amend.py. The correction 17/12 ('ispravka teksta') was found on
no site and is not applied (corpus/sources/canton-srednjobosanski.md, "SBK: organisation of the administration").

Sources, both the Bosnian edition: the whole issue 15/12 (sbk_issue_15_12.py) and the whole issue 11/19 on the Government's
site, read as sbk_spatial.py reads the gazette's files. Until MH-1737 the base was the Government's extract of 15/12 in the
Wayback Machine, which departs from the issue in a few words (NOTES).
--offline uses the files in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import sbk_issue_15_12 as issue  # noqa: E402
import sbk_spatial as sbk  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SLUG = "zakon-o-organizovanju-i-djelokrugu-kantonalnih-ministarstava-i-drugih-tijela-kantonalne-uprave-srednjobosanskog-kantona"
TITLE = ("Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave "
         "Srednjobosanskog kantona")
FILES = {
    "11/19": ("https://www.sbk-ksb.gov.ba/media/documents/sluzbene/2019/Sluzbene%20novine%20SBK%20br.11.pdf",
              "sn-sbk-11-2019.pdf", "964c9bb371192d77c8a8efaaa2f7bd67bb3a9408226121a10d3f2e468f4353cd"),
}
PAGES = (70, 79)         # of the file of 15/12: the law, from item 473 to the signature
# the paragraph number '(1)' typed with the letter l
FIXES = ("(l) Kantonalna uprava za inspekcijske", "(l) Samostalne kantonalne")
# the issue's first-page masthead and the next page's running header, which stand inside čl. 2 of 11/19
MASTHEAD = ["Broj 11", "31. oktobra 2019.", "T R A V N I K", "Godina: XXIII.",
            "Broj 11 – stranica 2932 SREDNJOBOSANSKOG KANTONA 31. oktobra 2019. godine"]

NOTES = [
    "Original text: 15/12 of 7. 12. 2012 (item 473; adopted by the Assembly at its XVIII session on 30. 10. 2012, Broj: 01-02-533/12 of "
    "2. 11. 2012; promulgated by the Ukaz of the same day, item 472, Broj: 01-02-532/12). In force on the eighth day after publication "
    "(čl. 34), 15. 12. 2012. It repealed the Zakon o kantonalnim ministarstvima i drugim tijelima kantonalne uprave (8/03, consolidated "
    "text, and 14/03; čl. 33).",
    "Read since MH-1737 in the whole issue 15/12 (found in MH-1731), the left column. Before that the base was the Government's extract, a file "
    "with the Ukaz and the law only. Compared word by word, the issue differs from the extract in five articles, never in a rule: 'pretpristupne' "
    "for 'predpristupne' and 'energetske efikasnosti' for 'efikasnost' (čl. 8), 'prirodu, te' for 'prirodu; te' (čl. 9), 'okoliša i Inspekcija' "
    "for 'okoliša, Inspekcija' (čl. 14 st. (2) tač. d)), 'evidencije, te' for 'evidencije; te' (čl. 16), 'Inspekcije zaštite okoliša' for "
    "'Inspekcije za zaštitu okoliša' (čl. 25 tač. c)). Čl. 4 and 12, which 11/19 changed, were the same in both.",
    "**The correction 17/12 is missing.** Acts of the canton cite the law with '17/12 – ispravka teksta' (2014 to 5/26); the issue "
    "17/12 is on no site found, so what it corrects is unknown. The text here is 15/12 as printed.",
    "Amended by the Zakon o izmjeni i dopuni 11/19 (item 695, pp. 2931-2932; Assembly, VII session, 24. 9. 2019, Broj: "
    "01-02-779/19; issue of 31. 10. 2019; in force on the eighth day, 8. 11. 2019): 'mladih' added in čl. 4 tač. h), čl. 12 replaced with its "
    "title. No consolidated text was found: 11/19 is applied here by amend.py.",
    "What it says of the police: čl. 5 gives the Ministarstvo unutrašnjih poslova the internal affairs, 'organizovanje, naoružavanje, "
    "opremanje … policije' among them, and names no Uprava policije. The cantonal administrations it founds are the four of čl. 13 "
    "(independent) and the Kantonalna uprava za šumarstvo (čl. 9 st. (2), within a ministry).",
    "Printed as published: '(l)' typed with the letter l in čl. 14 and 18 is read '(1)'; 'poljoprivrede,vodoprivrede' and 'inspekcije ,' "
    "(čl. 25), 'kantonalnih ministarstva' (čl. 21). The title of čl. 12 in 15/12 ('nauke kulture') went with 11/19.",
    "Bosnian edition of both issues; 11/19 was read beside its Croatian edition ('Zakon o ustrojstvu i djelokrugu …'): the same content. "
    "Enacting clause and signature left out. Hyphens at line ends are the compounds' own.",
    "Amendment check (2026-12-24, MH-1365): the text of the 225 issue files of 2013 to 13/26 posted by the Government (1, 2, 4 and 5 only "
    "of 2013) and of 14/26 was searched for the title in Bosnian and Croatian: 11/19 is the only amending law. The Government planned "
    "further ones (work programmes 2/16, 5/19, 5/23, 4/24, 4/25, 4/26); none was adopted in the issues read. Not read: the "
    "issues of late 2012 and those of 2013 not posted; 2/17 parts II and III (no text layer).",
]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    url, name, sha256 = FILES[number]
    raw = usk.fetch(url, folder / "raw" / name, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha256:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {sha256}")
    return raw


def base_articles(raw: bytes) -> list[dict]:
    lines = issue.paragraphs(issue.read(raw), *PAGES, "I. OSNOVNE ODREDBE", "Broj: 01-02-533/12")
    for start in FIXES:
        found = [i for i, line in enumerate(lines) if line.startswith(start)]
        if len(found) != 1:
            raise SystemExit(f"15/12: a line starting {start!r} found {len(found)} times")
        lines[found[0]] = "(1)" + lines[found[0]][3:]
    articles = usk.unmask(split_articles(usk.mask(lines), lettered_titles=True))
    if check_sequence(articles) or count_articles(articles) != 34 or not all(a.get("heading") for a in articles):
        raise SystemExit(f"{count_articles(articles)} articles, expected 34, each with its title: {check_sequence(articles)[:5]}")
    return articles


def amending_text(raw: bytes) -> str:
    lines, _ = usk.joined_lines(sbk.some_pages(raw, 0, 3))
    lines = sbk.cut(lines, "695", "Z A K O N")
    at = lines.index(MASTHEAD[0])
    if lines[at:at + len(MASTHEAD)] != MASTHEAD or not lines[at - 1].endswith("stručno-"):
        raise SystemExit("11/19: the masthead inside čl. 2 is not where it was read")
    lines[at - 1:at + len(MASTHEAD) + 1] = [lines[at - 1] + lines[at + len(MASTHEAD)]]
    return " ".join(" ".join(lines).split())


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    articles = base_articles(issue.fetch(folder, args.offline))
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {"11/19": amending_text(fetch("11/19", folder, args.offline))})
    log = amend.apply(articles, edits)
    path = folder / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": "Službene novine Srednjobosanskog kantona 15/12, 11/19",
        "published": issue.PUBLISHED,
        "source_urls": [issue.URL, issue.ORIGINAL] + [url for url, _, _ in FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": NOTES + ["Edits applied: " + "; ".join(log) + "."],
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text(
        "".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
