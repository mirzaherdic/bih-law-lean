#!/usr/bin/env python3
"""Ingests the Zakon o državnoj službi u Kantonu Sarajevo (MH-822) from Službene novine Kantona Sarajevo.

  python3 scripts/corpus/ks_civil_service.py [--offline] [--base] [--dump]

The law 31/16 with its amending laws 45/19 and 6/25 applied by amend.py from
scripts/corpus/amendments/canton-sarajevo-zakon-o-drzavnoj-sluzbi-u-kantonu-sarajevo.json
(corpus/sources/canton-sarajevo.md, "Kanton Sarajevo: civil service law (MH-822)").

Source: one PDF of the canton's Ministry of Justice and Administration (mpu.ks.gov.ba, 'Propisi') holding the gazette
pages of the three laws. 31/16 and 45/19 are drawn in the old YU font, 6/25 has proper Unicode without the YU code
points, so one translation reads the whole file. The layout steps are those of ks_internal_affairs.py.

--offline uses the file in the act's raw/ folder; --base prints the articles before the edits; --dump prints the
amending laws' texts.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import ks_internal_affairs as ks  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

SLUG = "zakon-o-drzavnoj-sluzbi-u-kantonu-sarajevo"
FOLDER = ks.ROOT / "corpus" / ks.JURISDICTION / SLUG
EDITS = HERE / "amendments" / f"{ks.JURISDICTION}-{SLUG}.json"
KEY = "31/16, 45/19, 6/25"
ks.FILES[KEY] = {
    "url": "https://mpu.ks.gov.ba/sites/mpu.ks.gov.ba/files/2025-02/Zakon%20o%20dr%C5%BEavnoj%20slu%C5%BEbi%20u%20"
           "Kantonu%20Sarajevo_0.pdf",
    "file": "mpu-ks-zakon-o-drzavnoj-sluzbi-31-16-45-19-6-25.pdf", "font": ks.YU,
    "sha256": "7c50adfa640faa1eff3fc1032283d053a6e35b29b747022a135c11502f804d0e"}
ACT = {
    "title": "Zakon o državnoj službi u Kantonu Sarajevo",
    "start": "O DRŽAVNOJ SLUŽBI U KANTONU SARAJEVO", "signature": "Broj 01-02-24457/16",
    "drop": ("Godina XXI – Broj 31", "Četvrtak, 4. augusta 2016. godine", "SARAJEVO ISSN 1512-7052"),
    # set so tightly that the text layer has no word gap (read on the page)
    "spaces": (("čl. 24", "mjestanakojejeraspoređen.", "mjesta na koje je raspoređen."),),
    "compounds": (), "divided": (), "rejoin": (("čl. 43", "stav (1) tač. b) do", "i) ovog zakona"),),
}
AMENDMENTS = ["45/19", "6/25"]
START = "SLUŽBI U KANTONU SARAJEVO"
ks.AMENDING[SLUG] = {
    "45/19": {"files": [KEY], "start": START, "signature": "Broj 01-02-39074/19", "opens": "(Dopuna člana 22.)"},
    "6/25": {"files": [KEY], "start": START, "signature": "Broj 01-02-4980/25", "opens": "(Izmjena i dopuna člana 9.)"},
}


def amending_text(number: str, lines: list[str], hyphens) -> str:
    """The amending law from its title to its signature. Both have the same title line, so the start is the one whose
    čl. 1 opens as the law's does (ks_internal_affairs.amending_text expects one title per file)."""
    spec = ks.AMENDING[SLUG][number]
    starts = [i for i in range(2, len(lines)) if lines[i] == START and lines[i - 2] == "ZAKON"
              and lines[i + 2].startswith(spec["opens"])]
    if len(starts) != 1:
        raise SystemExit(f"{number}: {len(starts)} starts")
    body = lines[starts[0]:]
    body = body[:next(i for i, line in enumerate(body) if spec["signature"] in line)]
    body, _ = ks.zdk.resolve_hyphens(body, hyphens, {"title": f"{SLUG} {number}", "compounds": COMPOUNDS.get(number, ()),
                                                     "divided": ()})
    return ks.normal(" ".join(body))


# 6/25 čl. 1 breaks 'radno-pravni' at a line end; the law (čl. 1, 9) and the Assembly's copy of 6/25 print the hyphen.
COMPOUNDS = {"6/25": ("radno-pravni",)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--base", action="store_true")
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    # the 2016 pages print the gazette's name unspaced above the running header
    ks.RUNNING = re.compile(ks.RUNNING.pattern[:-2] + r"|SLUŽBENE NOVINE)$")
    raw = ks.fetch(KEY, FOLDER, args.offline)
    lines, hyphens = ks.lines_of(raw, ks.YU)
    texts = {n: amending_text(n, lines, hyphens) for n in AMENDMENTS}
    if args.dump:
        for n, text in texts.items():
            print(f"=== {n}\n{text}")
        return 0
    articles, report = ks.act_articles(raw, ACT, ks.YU)
    if args.base:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        print({k: v for k, v in report.items() if v}, file=sys.stderr)
        return 0
    base_count = count_articles(articles)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    ks.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"after the amendments: {problems[:5]}")
    print(f"{SLUG}: {base_count} articles in the base text, {count_articles(articles)} after {len(log)} edits")
    write(articles, report, log)
    return 0


def write(articles: list[dict], report: dict, log: list[str]) -> None:
    hyphens = sorted(set(sum(report["hyphens"].values(), [])))
    meta = {
        "title": ACT["title"], "jurisdiction": ks.JURISDICTION, "rank": "law",
        "gazette": f"{ks.GAZETTE_NAME} 31/16, 45/19, 6/25",
        "source_urls": [ks.FILES[KEY]["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [f"Layout: lines rejoined ({len(report['joined'])})"
                          + (": " + "; ".join(report["joined"]) if report["joined"] else "")
                          + "; hyphens at line ends dropped" + (f" ({', '.join(hyphens)})" if hyphens else ": none")
                          + ("; article titles printed on the line of the text, moved to the heading: "
                             + ", ".join(report["headings"]) if report["headings"] else "") + ".",
                          "Edits applied: " + "; ".join(log) + "."],
        "published": {"issue": "31/16", "date": "2016-08-04",
                      "source": "the issue's masthead ('Godina XXI – Broj 31', 'Četvrtak, 4. augusta 2016. godine') and "
                                "the act list on sluzbenilist.ba (4.8.2016.)"},
    }
    FOLDER.mkdir(parents=True, exist_ok=True)
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path = FOLDER / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity", "consolidation"):
            if key in previous:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


NOTES = [
    "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo adopted it on 27. 7. 2016 and published "
    "it in Službene novine Kantona Sarajevo 31/16 of 4. 8. 2016 (Broj 01-02-24457/16), with the amending laws 45/19 "
    "(adopted 30. 10. 2019, Broj 01-02-39074/19) and 6/25 (adopted 11. 2. 2025, Broj 01-02-4980/25) applied by "
    "scripts/corpus/amend.py (MH-822), each inserted text checked against the amending law's text. 6/25 čl. 24 authorises "
    "the Assembly's Zakonodavno-pravna komisija to establish a consolidated text within six months; none is in the act "
    "lists to 50/26.",
    "Source: one PDF of the Ministry of Justice and Administration of Kanton Sarajevo (list 'Propisi', "
    "https://mpu.ks.gov.ba/propisi, read 2026-12-22) with the gazette pages of the three laws. Compared word for word with "
    "other official copies: 31/16 and 45/19 posted by ms.ks.gov.ba (9 430 and 364 words, no difference), 6/25 posted by "
    "mrsri.ks.gov.ba (no difference) and the Assembly's text of 6/25 (skupstina.ks.gov.ba, no difference in words apart "
    "from list labels its Word file numbers automatically).",
    "Entry into force: the eighth day after publication (31/16 čl. 80; 45/19 čl. 6; 6/25 čl. 25): 31/16 on 12. 8. 2016, "
    "45/19 (14. 11. 2019) on 22. 11. 2019, 6/25 (13. 2. 2025) on 21. 2. 2025. 45/19 čl. 5 and 6/25 čl. 23 keep proceedings "
    "begun before them under the law they began under; 6/25 čl. 22 sets 60 days for the Government to harmonise its "
    "decree 39/16, 10/17 and 90 days more for the rulebooks on internal organisation.",
    "Text as extracted (scripts/corpus/ks_civil_service.py): 31/16 and 45/19 use the old YU font (latin-yu), decoded as in "
    "ks_internal_affairs.py; 6/25 has proper Unicode. The enacting clause and the signature are left out. čl. 24 st. (2) "
    "prints 'mjesta na koje je raspoređen' without word gaps in the text layer; written with its spaces.",
    "Kept as printed: 'unutarašnjoj' (čl. 10 st. (3)), 'organizacinih' (čl. 12), 'sužbenika' (čl. 55), 'atkom' and "
    "'Gradonačlenik' (čl. 59), 'postupka' for 'postupak' (čl. 57 st. (1)), 'nastanke' (čl. 73 st. (6)); čl. 57 st. (1) "
    "opens with a small letter since 45/19 čl. 3 deleted the words before it; čl. 27 st. (5) reads 'će/može biti "
    "razriješeno' and 'iz člana 22. st.(1) i (2) ovog člana'. The second sentence of čl. 26 st. (3) is printed as an "
    "unnumbered paragraph and kept as a line of st. (3).",
    "Amendment check (2026-12-22, MH-822): the act lists of every issue of Službene novine Kantona Sarajevo 1996–50/26 "
    "(scripts/corpus/gazette_toc.py --gazette ks; unchecked issues named in corpus/sources/canton-sarajevo.md): after 31/16 "
    "only 45/19 and 6/25. The Constitutional Court of BiH rejected as inadmissible a request to review čl. 9 st. (2), 20 "
    "to 23, 27 and 75 (U 20/22, 22. 9. 2022).",
]

if __name__ == "__main__":
    sys.exit(main())
