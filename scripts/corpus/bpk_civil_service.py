#!/usr/bin/env python3
"""Ingests the civil service law of Bosansko-podrinjski kanton Goražde (MH-934) from Službene novine
Bosansko-podrinjskog kantona Goražde.

  python3 scripts/corpus/bpk_civil_service.py [--offline] [--dump] [--compare]

Закон о државној служби у Босанско-подрињском кантону Горажде (Zakon o državnoj službi), 3/18, item 114, with the amending laws
6/20 (item 407, Serbian) and 5/24 (item 534, Bosnian) applied by amend.py from
amendments/canton-bosansko-podrinjski-<slug>.json, each inserted text checked against the amending law's gazette text.
3/18 is printed once, in Serbian, in Cyrillic; the issues are read with the functions of bpk_education.py. The
Assembly posts its own Latin copy of the text it adopted (WITNESS). That copy is not the text of the corpus: it settles
the hyphens at line ends (a word it prints whole was divided by the gazette), and --compare lists every word in which
the two differ, article by article.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import bpk_education as edu  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from bpk_civil_service_notes import NOTES  # noqa: E402
from fetch_act import count_articles  # noqa: E402

SLUG = "zakon-o-drzavnoj-sluzbi-u-bosansko-podrinjskom-kantonu-gorazde"
FOLDER = ROOT / "corpus" / edu.JURISDICTION / SLUG
ISSUE = "3/18"
edu.ISSUES[ISSUE] = ("https://www.bpkg.gov.ba/media/images/2011/07/novine-3-18.pdf", "2018-02-06",
                     "Година XXI– Број 3, 06.фебруар/вељача 2018.",
                     "003ca66989cdfca2f4325ea44c2aac691a20c010705e4553972ba886e7fe26da")
edu.ISSUES["6/20"] = ("https://www.bpkg.gov.ba/media/images/2020/06/novine-6-20.pdf", "2020-06-03",
                      "Година XXIII– Брoj 6, 03. јун/липањ 2020.",
                      "b15d6ff3fc5d706d8163634a371dabceca9f03d30e9ad71ece0989accb8b90c9")
edu.ISSUES["5/24"] = ("https://bpkg.gov.ba/media/images/2024/05/novine-05-24.pdf", "2024-05-21",
                      "Godina XXVII–Broj 5, 21. maj/svibanj 2024.",
                      "19453b735bdc1e5d19153d13b202e489331254edf49eccfc0b8a82b68dcf8bf9")
AMENDMENTS = {"6/20": (range(33, 36), "ДРЖАВНОЈ СЛУЖБИ"), "5/24": (range(0, 4), "DRŽAVNOJ SLUŽBI")}  # pages, title words
EDITS = HERE / "amendments" / f"{edu.JURISDICTION}-{SLUG}.json"
WITNESS = ("https://www.bpkg.gov.ba/media/images/2011/05/ZAKON-O-DR%C5%BDAVNOJ-SLU%C5%BDBI-31.-REDOVNA-SJEDNICA.pdf",
           "5902ca98ed35c2fd88df5419b8307678f5781bd5a4b42f0bc19fa35bef8b7bd1")

ACT = {
    "title": "Закон о државној служби у Босанско-подрињском кантону Горажде",
    "issue": ISSUE, "item": "114", "key": "ДРЖАВНОЈ СЛУЖБИ", "expected": 80,
    # čl. 27 st. (2): 'ставови (1), (2),' / '(3) и (4) именују се' at a line end, which the splitter reads as a paragraph '(3)'
    "rejoin": (("члана 22. ставови (1), (2),", "(3) и (4) именују се"),),
}

PAGES = range(32)
LETTERS = {"љ": "lj", "њ": "nj", "џ": "dž", **dict(zip("абвгдђежзијклмнопрстћуфхцчш", "abvgdđežzijklmnoprstćufhcčš"))}


def latin(text: str) -> str:
    return "".join(LETTERS.get(c, c) for c in text.lower())


def cyrillic(word: str) -> str:
    word = word.lower()
    for a, b in (("lj", "љ"), ("nj", "њ"), ("dž", "џ")):
        word = word.replace(a, b)
    back = {v: k for k, v in LETTERS.items() if len(v) == 1}
    return "".join(back.get(c, c) for c in word)


def witness_text(offline: bool) -> str:
    raw = usk.fetch(WITNESS[0], FOLDER / "raw" / "skupstina-zakon-o-drzavnoj-sluzbi.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != WITNESS[1]:
        raise SystemExit("the Assembly's copy differs from the file read in MH-934")
    text = "\n".join(page.extract_text() for page in pdf_text.pypdf.PdfReader(io.BytesIO(raw)).pages)
    return text[text.index("Z A K O N"):]


def split_fines(articles: list[dict]) -> None:
    """čl. 73 prints each paragraph '- Новчаном казном …' (one without its dash) and cites the first as 'став (1) овог
    члана': each is a paragraph of its own; the items а) to е) stay with the last."""
    a = next(a for a in articles if a["article"] == "čl. 73")
    a["paragraphs"] = re.split(r"\n(?=(?:- )?Новчаном казном )", "\n".join(a["paragraphs"]))
    if len(a["paragraphs"]) != 7:
        raise SystemExit(f"čl. 73: {len(a['paragraphs'])} paragraphs, expected 7")


def compare(articles: list[dict], witness: str) -> list[str]:
    """Every difference in words between the gazette's text (transliterated) and the Assembly's copy."""
    parts = re.split(r"(?m)^\s*Član\s+(\d+)\.\s*$", witness)
    other = {f"čl. {n}": body for n, body in zip(parts[1::2], parts[2::2])}
    word = re.compile(r"\w+")
    out = []
    for a in articles:
        x = word.findall(latin(" ".join([a.get("heading", "")] + a["paragraphs"])))
        body = re.split(r"\n\s*POGLAVLJE |\n\s*Broj\s*:", other.pop(a["article"], ""))[0]
        y = word.findall(body.lower())
        for tag, i, j, k, m in difflib.SequenceMatcher(None, x, y, autojunk=False).get_opcodes():
            if tag != "equal" and "".join(x[i:j]) != "".join(y[k:m]):
                out.append(f"{a['article']}: {' '.join(x[max(0, i - 2):j + 1])!r} | {' '.join(y[max(0, k - 2):m + 1])!r}")
    return out + [f"only in the Assembly's copy: {n}" for n in other]


def some_pages(raw: bytes, pages: range) -> bytes:
    """The issue's pages that print the law, as a file of their own: the whole issue takes minutes to read."""
    reader, writer, out = pdf_text.pypdf.PdfReader(io.BytesIO(raw)), pdf_text.pypdf.PdfWriter(), io.BytesIO()
    for i in pages:
        writer.add_page(reader.pages[i])
    writer.write(out)
    return out.getvalue()


def build(offline: bool, dump: bool, show: bool) -> int:
    raw = some_pages(edu.fetch(ISSUE, FOLDER, offline), PAGES)
    witness = witness_text(offline)
    act = {**ACT, "witness_words": sorted({cyrillic(w) for w in re.findall(r"[^\W\d_]+", witness)})}
    articles, report = edu.act_articles(ISSUE, raw, act)
    split_fines(articles)
    if dump:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False, indent=1))
        print(json.dumps(report, ensure_ascii=False, indent=1))
        return 0
    if show:
        print("\n".join(compare(articles, witness)))
        return 0
    if count_articles(articles) != ACT["expected"]:
        raise SystemExit(f"{count_articles(articles)} articles, expected {ACT['expected']}")
    texts = {n: edu.amending_text(some_pages(edu.fetch(n, FOLDER, offline), pages), key, 0, n)
             for n, (pages, key) in AMENDMENTS.items()}
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    edu.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    issue = edu.ISSUES[ISSUE]
    meta = {
        "title": ACT["title"],
        "jurisdiction": edu.JURISDICTION,
        "rank": "law",
        "gazette": f"{edu.GAZETTE_NAME} " + ", ".join([ISSUE, *AMENDMENTS]),
        "source_urls": [issue[0], *(edu.ISSUES[n][0] for n in AMENDMENTS), WITNESS[0]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends: the gazette divides words almost anywhere and also breaks compounds after their "
            "hyphen. A hyphen was dropped where the issue or the Assembly's Latin copy prints the joined word; kept as a "
            f"compound's ({len(report['kept'])}): " + ", ".join(report["kept"]) + f". Divided words joined: "
            f"{len(report['divided'])}.",
            "Edits applied: " + "; ".join(log) + ".",
        ],
        "repealed": {"čl. 33": {"by": "6/20 čl. 3", "footnote": "Члан 33. се брише."}},
        "published": {"issue": ISSUE, "date": issue[1], "source": f"the issue's masthead ('{issue[2]}')"},
    }
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles; {len(report['joined'])} lines joined, "
          f"{len(report['divided'])} words joined; {len(log)} edits")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files already in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles and the reading report, write nothing")
    parser.add_argument("--compare", action="store_true", help="list the differences from the Assembly's copy")
    args = parser.parse_args()
    (FOLDER / "raw").mkdir(parents=True, exist_ok=True)
    return build(args.offline, args.dump, args.compare)


if __name__ == "__main__":
    sys.exit(main())
