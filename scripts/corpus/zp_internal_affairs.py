#!/usr/bin/env python3
"""Ingests the internal affairs laws of Županija Posavska (Posavski kanton; roadmap phase 5, MH-161) from Narodne novine
Županije Posavske.

  python3 scripts/corpus/zp_internal_affairs.py [--only SLUG] [--dump]

The canton's laws on internal affairs and police officials, each in its current version (corpus/sources/canton-posavski.md,
"Županija Posavska: internal affairs laws (MH-161)"):

  * Zakon o unutarnjim poslovima Županije Posavske, 14/21 (adopted 1. 10. 2021; repealed the law of 4/96 … 14/20);
  * Zakon o policijskim službenicima Županije Posavske, 17/25 (adopted 17. 12. 2025; repealed the law of 8/07 …
    11/20).

Neither has been amended (the issues to 15/26 searched). Source and reading as in zp_education.py, whose functions
this recipe uses: the whole issue from the Government's Proton Drive share (read with proton_drive.py into the act's
raw/ folder when missing, checked by SHA-256), the two justified columns rejoined into paragraphs where a line reaches
its column's right edge (zp_education.paragraph_lines; both acts number their paragraphs '(1)' and their list items
'a)'), wrong code points of the 2021 fonts corrected, running headers dropped, the act cut from its title to the line
before the signature block and split with fetch_act.split_articles. --dump prints the act's lines before the split.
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

import zp_education as zp  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = zp.JURISDICTION

ISSUES = {
    "14/21": {"file": "nn-zp-2021-14.pdf", "folder": "2021", "name": "Narodne novine ŽP br. 14_ .pdf",
              "date": "2021-10-05", "masthead": "Godina 26 Broj 14 Orašje, 5. listopada 2021. godine",
              "sha256": "da6d237c383be990462167deb15619b3701d723ab89113eeb3ce1807b3345633", "translate": zp.WRONG},
    "17/25": {"file": "nn-zp-2025-17.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 17.pdf",
              "date": "2025-12-20", "masthead": "Godina 30 Broj 17 Orašje, 20. prosinca 2025. godine",
              "sha256": "10edb8a441c964db33a3349ff578f184fb297322331fa5ffe701fadd6aa9edac", "translate": None},
}

ACTS = {
    "zakon-o-unutarnjim-poslovima-zupanije-posavske": {
        "title": "Zakon o unutarnjim poslovima Županije Posavske",
        "issue": "14/21", "start": "ZAKON", "skip": ["O UNUTARNJIM POSLOVIMA ŽUPANIJE", "POSAVSKE"],
        "adopted": "1. 10. 2021", "in_force": "13. 10. 2021", "number": "01-02-79/21",
        "expected": 87, "splits": [
            {"join": "Uprave policije i policijskih službenika)", "reason": "čl. 5: an article title printed over two lines, the second read as text"},
            {"join": "Upravom policije)", "reason": "čl. 24: an article title printed over two lines, the second read as text"},
            {"join": "Bosni i Hercegovini)", "reason": "čl. 73: an article title printed over two lines, the second read as text"},
        ],
    },
    "zakon-o-policijskim-sluzbenicima-zupanije-posavske": {
        "title": "Zakon o policijskim službenicima Županije Posavske",
        "issue": "17/25", "start": "ZAKON", "skip": ["O POLICIJSKIM SLUŽBENICIMA ŽUPANIJE", "POSAVSKE"],
        "adopted": "17. 12. 2025", "in_force": "28. 12. 2025", "number": "01-02-93/25",
        "expected": 140, "splits": [
            # čl. 119 st. (3): the table of fines, one line per row (header, then 'od 5 do 9' … 'od 25 ili više'), the
            # cells of a row separated by spaces as the page sets them; its header cells of two lines each read cell
            # by cell
            {"join": "Najniža kazna utemeljena", "reason": "čl. 119 st. 3: the table's header, 'Bodovi' and the two "
                                                          "cells of two lines each, on one line"},
            *({"at": row, "reason": "čl. 119 st. 3: a row of the table"} for row in (
                "od 5 do 9 Kazna", "od 10 do 14 Kazna", "od 15 do 19 Kazna", "od 20 do 24 Kazna",
                "od 25 ili više Kazna")),
            {"at": "(4) Za 20 i više bodova", "reason": "čl. 119: st. 4, printed below the table"},
            {"join": "Policijskog odbora)", "reason": "čl. 135: an article title printed over two lines, the second read as text"},
        ],
    },
}


def read_issue(folder: Path, number: str) -> bytes:
    issue = ISSUES[number]
    path = folder / "raw" / issue["file"]
    if not path.exists():
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(issue["folder"].split("/") + [issue["name"]])))
    raw = path.read_bytes()
    digest = hashlib.sha256(raw).hexdigest()
    if digest != issue["sha256"]:
        raise SystemExit(f"{path}: SHA-256 {digest}, expected {issue['sha256']}")
    return raw


def cut_nth(lines: list[str], start: str, skip: list[str]) -> list[str]:
    """zp_education.cut at the occurrence of `start` that the `skip` lines follow (an issue prints several laws)."""
    occurrence = 0
    for i, line in enumerate(lines):
        if line == start:
            occurrence += 1
            if lines[i + 1:i + 1 + len(skip)] == skip:
                return zp.cut(lines, start, skip, occurrence)
    raise SystemExit(f"title {start!r} + {skip!r} not found")


def act_lines(slug: str) -> tuple[list[str], dict]:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    issue = ISSUES[act["issue"]]
    lines, hyphens, counts = zp.paragraph_lines(read_issue(folder, act["issue"]), issue["translate"])
    lines = cut_nth(lines, act["start"], act["skip"])
    lines = zp.apply_splits(lines, act["splits"])
    text = "\n".join(lines)
    return lines, {"hyphens": sorted({h for h in hyphens if h in text}), "counts": dict(counts)}


def build(slug: str, dump: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    lines, report = act_lines(slug)
    if dump:
        print("\n".join(lines))
        return 0
    articles = split_articles(lines, line_paragraphs=False)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{slug}: {problems[:5]}")
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    issue = ISSUES[act["issue"]]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{zp.GAZETTE_NAME} {act['issue']}",
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": act["issue"], "date": issue["date"],
                      "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_files": {act["issue"]: {"folder": issue["folder"], "name": issue["name"], "sha256": issue["sha256"]}},
        "notes": NOTES[slug] + [
            SOURCE_NOTE,
            "Text as extracted (scripts/corpus/zp_internal_affairs.py, with the layout functions of zp_education.py): "
            "the issue's text layer; lines joined into paragraphs where a line reaches its column's right edge (the "
            "columns are justified, so a line that stops short ends its paragraph); running headers and page numbers "
            "dropped; the enacting clause above the title and the signature block below the last article left out.",
            *([f"Paragraph boundaries set by hand where the layout does not show them, each read on the page: "
               + "; ".join(f"{s.get('at') or s.get('join') or s.get('respace')!r} ({s['reason']})" for s in act["splits"])
               + "."] if act["splits"] else []),
            *(["Characters the issue's fonts map to wrong code points were corrected before the lines were joined: "
               + ", ".join(f"'{a}' to '{b}' ({report['counts'][a]}× in the issue)"
                           for a, b in zip(*issue["translate"]) if report["counts"].get(a))
               + " ('Ċ' and 'Ď' both stand for a lower-case 'đ'; U+F02D is the list dash of the Symbol font)."]
              if issue["translate"] else []),
            *([f"Hyphens at line ends were kept: the gazette divides no word at a line end (every line of the act that "
               f"ends in a hyphen ends in the first part of a compound or of an abbreviation's case ending). Compounds "
               f"so joined ({len(report['hyphens'])}): " + ", ".join(report["hyphens"]) + "."]
              if report["hyphens"] else []),
            AMENDMENT_CHECK[slug],
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity", "repealed"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
    return 0


SOURCE_NOTE = (
    "Source: the whole issue of Narodne novine Županije Posavske posted by the Government of Županija Posavska: "
    "www.zupanijaposavska.ba ('Vlada' → 'Narodne Novine') links a Proton Drive share (source_urls) holding each issue as "
    "a PDF, one folder per period; the share is end-to-end encrypted, its files read with scripts/corpus/proton_drive.py "
    "and identified by their folder, name and SHA-256 in source_files. No other official copy was found.")

AMENDMENT_CHECK = {
    "zakon-o-unutarnjim-poslovima-zupanije-posavske": (
        "Amendment check (2026-12-19, MH-161): the chronological registers in the share for 2021 to 2025 and the text of "
        "every issue of Narodne novine of 2021 to 2026 (1/26 to 15/26, the last in the share on 2026-12-19) were searched "
        "for 'unutarnjim poslovima': no amending law, consolidated text or correction of the act; issues of 2026 cite it "
        "as '14/21' (2/26, 3/26, 4/26, 6/26, 10/26, 13/26, 15/26). Decisions of the Constitutional Court of the Federation "
        "published only in Službene novine FBiH were not searched; its judgment of 29. 1. 2026 printed in 4/26 (the term "
        "'županija' in the canton's Zakon o poljoprivrednom zemljištu and in all acts of authorities in the Federation is "
        "not in conformity with the FBiH Constitution) changes no word of this act, whose text is kept as published."),
    "zakon-o-policijskim-sluzbenicima-zupanije-posavske": (
        "Amendment check (2026-12-19, MH-161): the text of every issue of Narodne novine of 2026 (1/26 to 15/26, the last "
        "in the share on 2026-12-19) was searched for 'policijskim službenicima': no amending law, consolidated text or "
        "correction of the act; issues of 2026 cite it as '17/25' (2/26, 6/26, 8/26, 10/26, 13/26). The judgment of the "
        "Constitutional Court of the Federation of 29. 1. 2026 printed in 4/26 on the term 'županija' changes no word of "
        "this act, whose text is kept as published."),
}

NOTES: dict[str, list[str]] = {
    "zakon-o-unutarnjim-poslovima-zupanije-posavske": [
        "The original act (Narodne novine Županije Posavske 14/21, 5 October 2021; adopted by the Assembly on 1. 10. 2021, "
        "Broj: 01-02-79/21; in force on the eighth day after publication, čl. 87, i.e. 13. 10. 2021). It repealed the "
        "Zakon o unutarnjim poslovima Županije Posavske 4/96, 2/02, 4/02, 5/02, 8/02, 2/07, 2/13, 4/13 and 14/20 (čl. 86 "
        "st. 1). Not amended (MH-161).",
        "Words the gazette prints without the space between them are kept as printed (the glyphs abut on the page, and "
        "the text layer holds neither a space nor a gap), among them: 'Hercegovinite' (čl. 1), 'osobeobvezni' (čl. 5), "
        "'poslovinužni' (čl. 10 tač. i1), 'policijeistekao', 'policijebude', 'policijenije', 'policijeosobe', "
        "'policijeduže' (čl. 25), 'imanajmanje', 'društvenihili' (čl. 28), 'odboraiz', 'odbornastavlja', 'najdulješest' "
        "(čl. 30), 'Skupštinaće' (čl. 32), 'policijekandidat' (čl. 36), 'policijetraje', 'policijekoja' (čl. 41), "
        "'policijena', 'izstavka' (čl. 42), 'policijepropisom' (čl. 52), 'policijeiz' (čl. 83), 'policijedonijeti', "
        "'članka69', 'članka17' (čl. 84). Norm quotes copy them as printed.",
        "čl. 10 lists items after 'z)' as 'a1)' to 'i1)' (no tač. form). The act cites its own provisions also in "
        "the compact form 'članka 22.(1)b)', 'članka 34.(1)h)', where čl. 22 and čl. 34 have no numbered paragraphs (the "
        "items of the article are meant); kept as printed.",
    ],
    "zakon-o-policijskim-sluzbenicima-zupanije-posavske": [
        "The original act (Narodne novine Županije Posavske 17/25, 20 December 2025; adopted by the Assembly on "
        "17. 12. 2025; in force on the eighth day after publication, čl. 140, i.e. 28. 12. 2025). It repealed the Zakon o "
        "policijskim službenicima Županije Posavske 8/07, 2/08, 1/12, 2/13, 3/18 and 11/20 (čl. 139 st. 1). Not amended "
        "(MH-161).",
        "Kept as printed: čl. 38 prints the two items of its st. 1 ('ako bi moglo doći do:') as paragraphs '(2) "
        "ugrožavanja …' and '(3) b)ugrožavanja …', so its later paragraphs are numbered (4) to (6); čl. 124 prints its "
        "first paragraph '(1) (1)Pokretanje …'; čl. 119 st. 3 is a table of fines (a header and five rows, one line each, "
        "the cells separated by spaces as the page sets them); lists of čl. 41 st. 1 and čl. 114 st. 1 go on after 'z)' "
        "with 'a1)', 'b1)', … (no tač. form).",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true", help="print the act's lines before the split and stop")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only and slug != args.only:
            continue
        build(slug, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
