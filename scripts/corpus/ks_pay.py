#!/usr/bin/env python3
"""Ingests the pay laws of Kanton Sarajevo (MH-881) from Službene novine Kantona Sarajevo.

  python3 scripts/corpus/ks_pay.py [--offline] [--only SLUG] [--base] [--dump]

  * Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo, 5/19, with the amending laws 40/22 and 6/25;
  * Zakon o policijskim službenicima Kantona Sarajevo, 25/06, with 4/08: an excerpt of its pay provisions, čl. 84-96,
    which the law that repealed it (38/18 čl. 133 st. (2)) keeps in force until a police pay law is adopted, except
    čl. 94 st. (1) tač. a) and i).

Amendments applied by amend.py from scripts/corpus/amendments/canton-sarajevo-<slug>.json. Sources and quirks:
corpus/sources/canton-sarajevo.md, "Kanton Sarajevo: pay laws (MH-881)". Layout steps: ks_internal_affairs.py.
40/22 was posted only as scans: transcribed (scripts/corpus/transcribed/).

--offline uses the files in each act's raw/ folder; --base prints the articles before the edits; --dump prints the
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

PAY = "zakon-o-placama-i-naknadama-u-organima-vlasti-kantona-sarajevo"
POLICE = "zakon-o-policijskim-sluzbenicima-kantona-sarajevo-25-06"
REPEALING = "zakon-o-policijskim-sluzbenicima-kantona-sarajevo"
TRANSCRIBED = HERE / "transcribed" / ("canton-sarajevo-zakon-o-izmjeni-zakona-o-placama-i-naknadama-u-organima-vlasti-"
                                      "40-22.txt")
MF = "https://mf.ks.gov.ba/sites/mf.ks.gov.ba/files/"
OLD = "http://mup.ks.gov.ba/sites/mup.ks.gov.ba/files/"
ks.FILES.update({
    "5/19": {"url": MF + "2023-11/5-19.pdf", "file": "mf-ks-5-19.pdf", "font": ks.YU,
             "sha256": "36173b4db4584f65d37a46301555ec31e393ab80591fb8a5539dc5a91a2b34f1"},
    "40/22": {"url": MF + "2023-11/40-22_0.pdf", "file": "mf-ks-40-22-0.pdf", "font": None,
              "sha256": "77cc6c87507929488d85d3915d4fdfa6e38c0dbf9f4e64c92246c09eed84801e"},
    "6/25": {"url": "https://mup.ks.gov.ba/sites/default/files/2025-02/Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o"
                    "%20pla%C4%87ama%20i%20naknadama%20u%20organima%20vlasti.pdf",
             "file": "mup-ks-zakon-o-izmjenama-zakona-o-placama-6-25.pdf", "font": None,
             "sha256": "7a8e947646ac28d7256f638c2a956cecebb253631fc350a6a561a6b6bbefbfec"},
    "25/06": {"url": "https://web.archive.org/web/20180219193517id_/" + OLD
                     + "Zakon%20o%20policijskim%20sluzb.%20K%20Sa%204-08%20i%2025-06.pdf",
              "file": "mup-ks-zakon-o-policijskim-sluzb-25-06-wayback.pdf", "font": ks.YU,
              "sha256": "6a4742fa501b6403661633ff6bb736331263b86d8166d1791c57571445de5e21"},
    "4/08": {"url": "https://web.archive.org/web/20180219191207id_/" + OLD + "408.pdf",
             "file": "mup-ks-4-08-wayback.pdf", "font": ks.YU,
             "sha256": "b72c5a8ea4643696c2dd1b3bfe0699eca8a7acc0c186bb6d6f32b83887cf5e72"},
})
# 5/19 prints 'Broj 5– Strana 3' with no space before the dash
ks.RUNNING = re.compile(ks.RUNNING.pattern[:-2] + r"|.*\d{4}\. KANTONA SARAJEVO Broj \d+ ?[–-] Strana \d+"
                                                  r"|Broj \d+ ?[–-] Strana \d+ KANTONA SARAJEVO .*\d{4}\.)$")

ACTS = {
    PAY: {
        "title": "Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo", "file": "5/19",
        "start": "O PLAĆAMA I NAKNADAMA U ORGANIMA VLASTI", "signature": "Broj 01-02-1655/19",
        "drop": ("Godina XXIV – Broj 5", "Četvrtak, 31. januara 2019. godine", "SARAJEVO ISSN 1512-7052"),
        "compounds": (), "divided": (), "rejoin": (), "amendments": ["40/22", "6/25"],
        "published": {"issue": "5/19", "date": "2019-01-31",
                      "source": "the issue's masthead ('Godina XXIV – Broj 5', 'Četvrtak, 31. januara 2019. godine') and "
                                "the act list on sluzbenilist.ba (31.1.2019)"},
    },
    POLICE: {
        "title": "Zakon o policijskim službenicima Kantona Sarajevo (25/06)", "file": "25/06",
        "start": "O POLICIJSKIM SLUŽBENICIMA KANTONA SARAJEVO", "signature": "Broj 01-02-25645/06",
        "spaces": (("čl. 90", "preko- vremeno", "prekovremeno"),),   # a word division left inside a line of the source
        "compounds": (), "divided": (), "rejoin": (), "amendments": ["4/08"], "keep": (84, 96),
        "published": {"issue": "25/06", "date": "2006-08-31",
                      "source": "the masthead the copy prints ('Godina XI - Broj 25', 'Četvrtak, 31. augusta 2006. "
                                "godine') and the act list on sluzbenilist.ba (31.8.2006)"},
    },
}

# amending law: the last line of its title, its signature
AMENDING = {"6/25": ("SARAJEVO", "Broj 01-02-4987/25"), "4/08": ("SARAJEVO", "Broj 01-02-2767/08")}

# The pay table of čl. 19, which the text layer runs together, one line per row as printed.
ROWS_19 = ("I šef unutrašnje", "II viši samostalni", "III samostalni", "IV šef unutrašnje", "V viši referent",
           "VI referent", "VII pomoćni")


def amending_text(number: str, folder: Path, offline: bool) -> str:
    if number == "40/22":
        ks.fetch(number, folder, offline)   # the scan the transcription was made from
        text = TRANSCRIBED.read_text(encoding="utf8")
        return ks.normal(" ".join(line for line in text.splitlines() if not line.startswith("=== ")))
    title, signature = AMENDING[number]
    lines, _ = ks.lines_of(ks.fetch(number, folder, offline), ks.FILES[number]["font"])
    starts = [i for i in range(1, len(lines)) if lines[i] == title and lines[i + 1] == "Član 1."]
    if len(starts) != 1:
        raise SystemExit(f"{number}: {len(starts)} starts")
    end = next(i for i in range(starts[0], len(lines)) if signature in lines[i])
    return ks.normal(" ".join(lines[starts[0] + 1:end]))


def split_rows(articles: list[dict]) -> None:
    a = next(a for a in articles if a["article"] == "čl. 19")
    text = a["paragraphs"][0]
    for row in ROWS_19:
        if text.count(f" {row}") != 1:
            raise SystemExit(f"čl. 19: row {row!r} not found once")
        text = text.replace(f" {row}", f"\n{row}")
    a["paragraphs"][0] = text


def excerpt(articles: list[dict], keep: tuple[int, int]) -> tuple[list[dict], dict]:
    numbers = [int(re.match(r"čl\. (\d+)$", a["article"]).group(1)) for a in articles]
    first, last = keep
    kept = [a for a, n in zip(articles, numbers) if first <= n <= last]
    for a in kept:   # the source prints 'DIO TREĆI -' and the title on two lines, which the splitter joins with ' - '
        a["part"] = a["part"].replace("DIO TREĆI - - ", "DIO TREĆI - ")
    return kept, {"chapters": list(dict.fromkeys(a["part"] for a in kept)),
                  "left_out": [[numbers[0], first - 1], [last + 1, numbers[-1]]],
                  "note": "Only the pay provisions (POGLAVLJE VI, čl. 84-96) are ingested: the rest of the law was repealed "
                          "by 38/18 čl. 133 st. (1). The articles numbered in 'left_out' (from, to; with čl. 38a, inserted "
                          "by 4/08) are not."}


def build(slug: str, args) -> None:
    act = ACTS[slug]
    folder = ks.ROOT / "corpus" / ks.JURISDICTION / slug
    texts = {n: amending_text(n, folder, args.offline) for n in act["amendments"]}
    if slug == POLICE:
        repealing = [json.loads(line) for line in (ks.ROOT / "corpus" / ks.JURISDICTION / REPEALING / "articles.jsonl")
                     .read_text(encoding="utf8").splitlines()]
        texts["38/18"] = ks.normal(" ".join(next(a for a in repealing if a["article"] == "čl. 133")["paragraphs"]))
        if "izuzev odredbi iz člana 94. stav (1) tačka a) i tačka i)" not in texts["38/18"]:
            raise SystemExit("38/18 čl. 133 does not read as expected")
    if args.dump:
        for n, text in texts.items():
            print(f"=== {n}\n{text}")
        return
    articles, report = ks.act_articles(ks.fetch(act["file"], folder, args.offline), act, ks.FILES[act["file"]]["font"])
    base_count, cut = count_articles(articles), None
    if slug == PAY:
        split_rows(articles)
    else:
        articles, cut = excerpt(articles, act["keep"])
    if args.base:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        return
    edits = json.loads((HERE / "amendments" / f"{ks.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    ks.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    problems = [p for p in check_sequence(articles) if not cut]
    if problems:
        raise SystemExit(f"after the amendments: {problems[:5]}")
    print(f"{slug}: {base_count} articles in the base text, {count_articles(articles)} written, {len(log)} edits")
    write(slug, act, articles, report, log, cut, folder)


def write(slug, act, articles, report, log, cut, folder) -> None:
    meta = {
        "title": act["title"], "jurisdiction": ks.JURISDICTION, "rank": "law",
        "gazette": f"{ks.GAZETTE_NAME} " + ", ".join([act["file"]] + act["amendments"]),
        "source_urls": [ks.FILES[k]["url"] for k in [act["file"]] + act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": NOTES[slug] + ["Edits applied: " + "; ".join(log) + "."],
        "published": act["published"],
    }
    if cut:
        meta["excerpt"] = cut
    elif report["joined"]:
        meta["notes"].insert(-1, "Lines rejoined where a table cell, a column or a page ends: "
                             + "; ".join(report["joined"]) + ".")
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity", "consolidation"):
            if key in previous:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


CHECK = ("Amendment check (2026-12-22): the act lists of every issue of Službene novine Kantona Sarajevo 1996–50/26, read in "
         "MH-822 (scripts/corpus/gazette_toc.py --gazette ks, patterns 'PLA[CT]' and 'POLICIJSK'; unchecked issues named in "
         "corpus/sources/canton-sarajevo.md), ")
NOTES = {
    PAY: [
        "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo adopted it on 23. 1. 2019 and "
        "published it in Službene novine Kantona Sarajevo 5/19 of 31. 1. 2019 (Broj 01-02-1655/19), with the amending laws "
        "40/22 (adopted 4. 10. 2022, Broj 01-02-40905/22) and 6/25 (adopted 11. 2. 2025, Broj 01-02-4987/25) applied by "
        "scripts/corpus/amend.py (MH-881), each inserted text checked against the amending law's text.",
        "Constitutional Court of BiH, U-7/24 (19 September 2024, Službeni glasnik BiH 68/24 of 18 October 2024; "
        "MH-238): the provision it cites as 'član 18. stav 2. alineja 3.' of this law (5/19 and 40/22) is, for "
        "the judicial associates of the Cantonal Court in Sarajevo assigned to court departments and doing the "
        "most complex work, not in conformity with čl. II/4 of the Constitution of BiH; the Assembly had six "
        "months to change the law, and on 2 July 2026, after 6/25, the Court found that it had not carried out "
        "the decision (the Court's overview of rulings on FBiH and cantonal acts, ustavnisud.ba, read "
        "2026-12-23). The decision orders a change and annuls no words, so the text stays. Čl. 18 st. (2) as "
        "printed has no indents, so which row of the table is meant was not decided here.",
        "Sources: gazette pages posted by the canton's Ministry of Finance (5/19, 40/22) and Ministry of Internal Affairs "
        "(6/25). 5/19: old YU font (latin-yu), decoded. 40/22: scan with no text layer, transcribed from the gazette page "
        "(p. 6 of the issue) and read against the Ministry of Internal Affairs' print of the same act from sluzbenilist.ba; "
        "that print has 'organzacija' in čl. 2 st. (2), the page 'organizacija'. 6/25: text layer; its page 12 read against "
        "the Ministry of Finance's scan. 40/22 changed only the table of čl. 9 st. (1), which 6/25 replaced again.",
        "Entry into force: 5/19 on 1. 2. 2019 ('narednog dana od dana objavljivanja', čl. 50); 40/22 (6. 10. 2022) on "
        "14. 10. 2022 and 6/25 (13. 2. 2025) on 21. 2. 2025, the eighth day after publication. Their own transitional "
        "provisions are not written into the text: 40/22 čl. 2 and 6/25 čl. 9 give the heads of the authorities 30 days to "
        "align the pay rulebooks; 40/22 čl. 2 st. (2) gives the Government 15 days more for the individual acts on the "
        "coefficients of the heads of independent administrative organisations.",
        "Tables (čl. 9, 18, 19): one line per row, 'grade position coefficient'; where a grade has several positions, their "
        "dashes stay in the row.",
        "Kept as printed: 'ovoj zakon' (čl. 3), 'srazmjemo' (čl. 6 st. (6)), 'ito' (čl. 34 st. (1)), items a) and b) in "
        "place of paragraphs (čl. 16), 'c) Zbog' with a capital letter (čl. 22 st. (1)); čl. 2 has one unnumbered paragraph, "
        "which 6/25 čl. 1 cites as 'stav (1)'.",
        CHECK + "list after 5/19 only 40/22 and 6/25.",
    ],
    POLICE: [
        "EXCERPT AND REPEALED LAW KEPT IN PART: only čl. 84–96 (POGLAVLJE VI - PRIMANJA POLICIJSKIH SLUŽBENIKA) are "
        "ingested. The Zakon o policijskim službenicima Kantona Sarajevo 38/18 (in corpus/) repealed this law in čl. 133 "
        "st. (1) and in st. (2) keeps these articles applied 'do donošenja Zakona o platama i naknadama policijskih "
        "službenika Kantona Sarajevo, izuzev odredbi iz člana 94. stav (1) tačka a) i tačka i)'. No such pay law is in the "
        "act lists to 50/26. The gazette number in the title was added by the project to tell the two laws apart.",
        "Base: the law as adopted on 31. 8. 2006 and published in Službene novine Kantona Sarajevo 25/06 of 31. 8. 2006 "
        "(Broj 01-02-25645/06), with the Zakon o izmjenama i dopunama 4/08 (the act list dates the issue 30. 1. 2008; Broj "
        "01-02-2767/08) applied: of its nine articles only čl. 4 (čl. 86 tačka b), 0,5% to 0,6%) falls in the excerpt. "
        "čl. 94 st. (1) tač. a) and i) are removed by the edits named after 38/18 čl. 133 st. (2) (in force 21. 9. 2018); the "
        "other items keep their letters.",
        "Source: the Ministry of Internal Affairs' files as its page 'Zakon o policijskim službenicima Kantona Sarajevo' "
        "linked them until the new law, read from the Wayback Machine (snapshots of 19. 2. 2018); the Ministry's site no longer "
        "has them. Both are Word copies of the gazette text (one column, the masthead and signature kept), not images of "
        "the gazette pages, which were not found: check a quotation against the gazette before relying on its exact wording.",
        "The copy prints 'preko- vremeno' (čl. 90), a line-end division of the gazette left inside a line; written "
        "'prekovremeno'. Kept as printed: 'netoplaće' (čl. 93, 94), 'člana 95.' cited in čl. 85 st. (4) as the bylaw.",
        "References to articles left out: čl. 38 st. (3) (the close family, čl. 93 and 94) and čl. 64 (internal transfer, "
        "čl. 91) of the old law, repealed by 38/18.",
        CHECK + "list after 25/06 only 4/08 and the new law 38/18 with its amendments.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--base", action="store_true")
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only in (None, slug):
            build(slug, args)
    return 0


if __name__ == "__main__":
    sys.exit(main())
