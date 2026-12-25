#!/usr/bin/env python3
"""Ingests the laws on the execution of the budget of Srednjobosanski kanton for 2024, 2025 and 2026 (MH-1842), whose čl. 21
sets the base of the salaries of the canton's administration and police.

  python3 scripts/corpus/sbk_budget_execution.py [--offline] [--only SLUG]

  * for 2024: Službene novine SBK 1/24, with 8/24 (item 867);
  * for 2025: 1/25, with 7/25 (item 784) and 9/25 (item 910);
  * for 2026: 1/26, with the correction 2/26 and 9/26 (item 723).

The later acts are applied by amend.py (scripts/corpus/amendments/canton-srednjobosanski-<slug>.json). Whole issues on the
Government's site, the Bosnian edition; read as sbk_spatial.py reads them, only the act's pages. --offline uses the issues
in each act's raw/ folder.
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
import sbk_spatial as sbk  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
GAZETTE_NAME = "Službene novine Srednjobosanskog kantona"
SITE = "https://www.sbk-ksb.gov.ba"
SLUG = "zakon-o-izvrsavanju-budzeta-srednjobosanskog-kantona-za-{}-godinu"
TITLE = "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za {}. godinu"

# path on the Government's site, date and masthead of each issue, SHA-256; the file names do not give the issue's number (8/24)
ISSUES = {
    "1/24": ("/media/documents/sluzbene/2024/Binder2.pdf", "2024-01-16", "Broj 1, 16. januara 2024.",
             "7e5ec2d3dbcf8b54ccac1c28369ba7405014bbeae7dbe511196c8725a98070cf"),
    "8/24": ("/media/documents/Binder1-sl%20Novine%20-%20B-H-S.pdf", "2024-07-12", "Broj 8, 12. jula 2024.",
             "da121e808dd31a21bc5ac921c0f3988d208faf4191638fac1e99421b68f5d950"),
    "1/25": ("/media/documents/novine%202025-1.pdf", "2025-01-06", "Broj 1, 6. januara 2025.",
             "26c2fc860781d50acf8167c91b2883587d6d879f4fcfde9a0a17ea4e704318c1"),
    "7/25": ("/media/documents/novine%207-25.pdf", "2025-05-30", "30. maja 2025. godine, Broj 7",
             "7af8002d8f91cd748a718433813b7bba37ee4a42a207c08189151ed21646fd54"),
    "9/25": ("/media/documents/novine%209-25.pdf", "2025-07-28", "28. jula 2025. godine, Broj 9",
             "2600643c5d4728997a7d21aa861d38ea25e2c4afb37cc43f862f704e500a9efb"),
    "1/26": ("/media/documents/novine%201-26.pdf", "2026-01-05", "Broj 1, 5. siječnja 2026. (the Croatian edition opens the issue)",
             "96f09129d747146b2254bdc52f94563d89c3209cd730e588a77b798dc7ff43f2"),
    "2/26": ("/media/documents/novine%202-26.pdf", "2026-01-29", "Broj 2, 29. januara 2026. (the Serbian edition opens the issue)",
             "6076e08c060a7633820927af664a77886457519253f82acbfbae90e37e5b34e3"),
    "9/26": ("/images/NOVINE/NOVINE%209-26_compressed.pdf", "2026-07-29", "Broj 9, 29. jula 2026.",
             "0a6b5e563e43e9d656a56ad4f22e8f8b9b4912958074c9c6bc0230ab137c2387"),
}
# "pages": 0-based pages read; "start": the line that opens the title
ACTS = {
    SLUG.format(2024): {"title": TITLE.format(2024), "issue": "1/24", "pages": (434, 449), "start": "Z A K O N", "letter_l": True,
                        "amendments": {"8/24": ((192, 197), "Z A K O N")}},
    SLUG.format(2025): {"title": TITLE.format(2025), "issue": "1/25", "pages": (180, 193), "start": "Z A K O N",
                        "amendments": {"7/25": ((146, 155), "ZAKON"), "9/25": ((148, 158), "Z A K O N")}},
    SLUG.format(2026): {"title": TITLE.format(2026), "issue": "1/26", "pages": (502, 516), "start": "ZAKON",
                        "fixes": (("s kazneno\n- popravnim", "s kazneno-popravnim"),),
                        "amendments": {"2/26": ((296, 306), "I S P R A V A K"), "9/26": ((117, 122), "ZAKON")}},
}
ITEM = re.compile(r"([a-zčćžšđ]{1,2}|\d{1,2})\) ")
CITED = re.compile(r"(\)|\bi|\bdo|stavova|tačaka),?$")   # a line that ends inside a list of cited items or paragraphs

BASE = (
    "Čl. 21 st. (2) sets the base for the salaries under the canton's Zakon o plaćama i naknadama u organima vlasti and under its "
    "Zakon o plaćama i naknadama policijskih službenika, both by name: {}. The coefficients of the police are in the police pay law.")
NOTES = {
    SLUG.format(2024): [
        "Published in 1/24 (promulgated by the Ukaz 01-02-1268/23 of 19. 12. 2023); in force on 17. 1. 2024, applied to the fiscal year 2024 (čl. 58). "
        "8/24 (item 867, in force on 13. 7. 2024) is applied. Its file on the site is named 'Binder1-sl Novine - B-H-S.pdf'; its masthead reads 'Broj 8'.",
        BASE.format("385,00 KM (point 1) as published; 410,00 KM 'a primjenjuje se od 1. jula 2024. godine' after 8/24 čl. 1, which put the new "
                    "amount in the place of the old, so the text here no longer shows the 385,00 KM of 1. 1. to 30. 6. 2024"),
        "The digit in '(1)' is typed with the letter l in most articles ('(l)', '(l )'), and in the items 'l)' of čl. 3; read '1'. 8/24 čl. 1 adds its words after the comma that "
        "replaces the sentence's full stop, that is after the clause on judges and prosecutors.",
    ],
    SLUG.format(2025): [
        "Published in 1/25 (promulgated by the Ukaz 01-02-1500/24 of 18. 12. 2024); in force on 7. 1. 2025, applied to the fiscal year 2025 (čl. 58). "
        "7/25 (item 784, in force on 31. 5. 2025) and 9/25 (item 910, in force on 29. 7. 2025) are applied.",
        BASE.format("425,00 KM (point 1) as published; 460,00 KM 'a primjenjuje se od 1. jula 2025. godine' after 9/25 čl. 1, which replaced the whole "
                    "paragraph, so the text here no longer shows the 425,00 KM of 1. 1. to 30. 6. 2025"),
        "7/25 gives its new paragraphs and items without their numbers inside the quotation marks; the number each is given is written before it. "
        "Kept as printed in 7/25: čl. 26 st. (2) has no verb; čl. 28 st. (5) names two positions and no rule; čl. 30 st. (6) 'iz tačke) stava (1)' (no letter) "
        "and 'iz stava (6) člana (2) ovog Zakona' (čl. 2 of 7/25, that is čl. 28 st. (6) of the law), the same in čl. 31 st. (6). In 9/25 "
        "the number '(2)' of čl. 21 st. (2) is printed after its first word ('„Za (2) obračunavanje'); written before it. "
        "Čl. 31 st. (1) has no tač. č), ć) and the like; 7/25 adds tač. r) to čl. 30 after p).",
    ],
    SLUG.format(2026): [
        "Published in 1/26 (promulgated by the Ukaz 01-02-1445/25 of 17. 12. 2025); in force on 6. 1. 2026, applied to the fiscal year 2026 (čl. 58). "
        "The correction 2/26 (Ispravak štamparske greške, Broj 03-02-09-1/26 of 14. 1. 2026: čl. 21 st. (7) cites st. (6), not (4)) and 9/26 (item 723, "
        "in force on 30. 7. 2026) are applied.",
        BASE.format("480,00 KM (point 1,0) as published; 500,00 KM 'a primjenjuje se od 1. jula 2026. godine' after 9/26 čl. 2, which replaced the whole "
                    "paragraph, so the text here no longer shows the 480,00 KM of 1. 1. to 30. 6. 2026"),
        "9/26 čl. 4 replaces the name 'Agencija za privatizaciju u Srednjobosanskom kantonu' in čl. 26 st. (1), which prints 'Agencije za privatizaciju "
        "Srednjobosanskog kantona'; the new name is put in the same case. After 9/26 čl. 25 st. (3) and (4) keep their references to st. (3) and "
        "(4), now one number too high. The file joins the lines of 'kazneno' / '- popravnim' (čl. 27).",
    ],
}
CHECK = (
    "Amendment check (2026-12-25, MH-1842): the text of the issues of 2024 to 2026 posted on the Government's site was searched for laws on "
    "the execution of the budget and for the numbers later acts cite the law with: {}.")
CHECKS = {
    SLUG.format(2024): CHECK.format("'1/24' to July 2024, then '1/24 i 8/24', to the end of the year"),
    SLUG.format(2025): CHECK.format("'1/25', '1/25 i 7/25', then '1/25, 7/25 i 9/25', to the end of the year"),
    SLUG.format(2026): CHECK.format("'1/26', '1/26 i 2/26 – ispravka teksta', then '1/26, 2/26 – ispravka teksta i 9/26'"),
}


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(SITE + ISSUES[number][0], folder / "raw" / f"sn-sbk-{number.replace('/', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[number][3]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {ISSUES[number][3]}")
    return raw


def text_lines(raw: bytes, pages: tuple[int, int], start: str) -> list[str]:
    """The act's lines, from the title that names the execution of the budget to the signature."""
    lines, hyphens = usk.joined_lines(sbk.some_pages(raw, *pages), breaks=sbk.BREAKS)
    first = next(i for i, line in enumerate(lines) if line == start and "IZVRŠAVANJU" in " ".join(lines[i + 1:i + 4]))
    end = next(i for i in range(first, len(lines)) if usk.SIGNATURE.match(lines[i]))
    return usk.rejoin(lines[first:end], hyphens, breaks=sbk.BREAKS)[0]


def tidy(paragraph: str, joined: list[str]) -> str:
    """Joins the lines the layout step left apart: a line stands alone only as a list item, not where the line before
    ends inside a citation."""
    lines = paragraph.split("\n")
    out = lines[:1]
    for line in lines[1:]:
        if ITEM.match(line) and not (CITED.search(out[-1]) and " " in out[-1][-12:] and re.search(r"\btačak|\bstav", out[-1])):
            out.append(line)
        else:
            joined.append(f"{out[-1][-20:]!r} / {line[:20]!r}")
            out[-1] += " " + line
    return "\n".join(out)


def bare(text: str) -> str:
    """The words alone: without quotation marks, commas and full stops, which the edits set around an inserted text."""
    return " " + " ".join(re.sub(r'[„“”".,]', " ", text).split()) + " "


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit inserts is found word for word (bare) in the amending act, without the paragraph number or item letter that 7/25
    prints outside the quotation marks; of a replacement,
    the words the old text does not have."""
    for edit in edits:
        if edit.get("inflected") or edit["op"] == "delete_paragraph" or "postaje stav" in edit.get("note", "") and edit["op"] == "replace":
            continue
        source = bare(texts[edit["by"].split()[0]])
        if edit["op"] == "replace":
            runs = []
            old = bare(edit["old"]).split()
            for line in edit["new"].split("\n"):
                new = bare(line).split()
                codes = difflib.SequenceMatcher(a=old, b=new, autojunk=False).get_opcodes()
                if line == edit["new"].split("\n")[0]:
                    runs += [" ".join(new[j1:j2]) for tag, _, _, j1, j2 in codes if tag in ("replace", "insert")]
                else:   # an added item
                    runs.append(line)
        else:
            runs = [edit["text"]]
        for words in runs:
            words = re.sub(r"^(\(\d+\)|[a-z]{1,2}\)) ", "", words)
            if bare(words) not in source:
                raise SystemExit(f"edit {edit['by']} {edit['article']}: {words!r} not in the text of the act")


def build(slug: str, offline: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    lines = text_lines(fetch(act["issue"], folder, offline), act["pages"], act["start"])
    if act.get("letter_l"):
        lines = [re.sub(r"^l\) (?=plaće i|primici|izdaci)", "1) ", re.sub(r"\(\s?l\s?\)", "(1)", line)) for line in lines]
    articles = usk.unmask(split_articles(usk.mask(lines)))
    joined: list[str] = []
    for wrong, right in act.get("fixes", ()):
        hits = [(a, i) for a in articles for i, p in enumerate(a["paragraphs"]) if wrong in p]
        if len(hits) != 1:
            raise SystemExit(f"{slug}: {wrong!r} found {len(hits)} times")
        a, i = hits[0]
        a["paragraphs"][i] = a["paragraphs"][i].replace(wrong, right)
    for a in articles:
        a["paragraphs"] = [tidy(p, joined) for p in a["paragraphs"]]
    if count_articles(articles) != 58 or check_sequence(articles):
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected 58; {check_sequence(articles)[:5]}")
    texts = {number: " ".join(" ".join(text_lines(fetch(number, folder, offline), *where)).split())
             for number, where in act["amendments"].items()}
    if "9/25" in texts:   # the paragraph number printed after the first word
        texts["9/25"] = texts["9/25"].replace("„Za (2) obračunavanje", "„(2) Za obračunavanje")
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    numbers = [act["issue"], *act["amendments"]]
    path = folder / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [SITE + ISSUES[n][0] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            "Not an official consolidated text: the law as published, with the later acts applied by scripts/corpus/amend.py from "
            f"scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each inserted text checked against the act's issue. The gazette prints each "
            "act in Bosnian, Croatian and Serbian; the Bosnian edition is read. The Ukaz, the enacting clause and the signature are left out.",
            f"Lines the layout step left apart, joined ({len(joined)}): " + "; ".join(joined) + ".",
            CHECKS[slug], "Edits applied: " + "; ".join(log) + ".",
        ],
        "published": {"issue": act["issue"], "date": ISSUES[act["issue"]][1], "source": f"the issue's masthead ('{ISSUES[act['issue']][2]}')"},
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits, {len(joined)} lines joined")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for slug in ACTS:
        if not args.only or slug == args.only:
            build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
