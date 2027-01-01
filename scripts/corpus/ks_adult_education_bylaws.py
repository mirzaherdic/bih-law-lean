#!/usr/bin/env python3
"""Ingests the two rulebooks of Kanton Sarajevo on adult education in Službene novine KS 12/26 (MH-3181): public documents, and
andragogic documentation and records.

  python3 scripts/corpus/ks_adult_education_bylaws.py [--offline] [--only documents|records]

Source: gazette pages posted by the Ministry for Upbringing and Education (mo.ks.gov.ba). They have no text layer: the letters are
filled outlines, read with zzh_reader.py and the glyph table outline_glyphs/ks-sluzbene-novine-12-26.json, and the forms are images,
transcribed by eye in transcribed/canton-sarajevo-adult-education-forms.txt.

Lines become paragraphs by where they start, measured from the column's left edge (the leftmost line; the gazette indents by 20 points):
a paragraph '(N)' at the edge or, in an article whose text is set as indented paragraphs, at one indent; an item 'a)' at one; a sub-item
'1)' at two. Every other line continues the one before. Checked: article and item sequences, and the words against the printed lines.

--offline uses the files already in each act's raw/ folder.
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

import usk_education as usk  # noqa: E402
import zzh_reader  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
ISSUE, DATE, READ = "12/26", "2026-03-26", "2027-01-01"
MO = "https://mo.ks.gov.ba/sites/mo.ks.gov.ba/files/2026-03/"
TABLE = HERE / "outline_glyphs" / "ks-sluzbene-novine-12-26.json"
FORMS = HERE / "transcribed" / "canton-sarajevo-adult-education-forms.txt"
HEADER_Y = 742.0        # the running header of these pages stands above it
COMPOUND = re.compile(r"\bOO-$")   # a form's own hyphen at a line end; every other one divides a word
SKIPPED = {("documents", "čl. 10", 6, "l"), ("records", "čl. 3", 1, "q")}   # letters the act itself leaves out
ALPHABET = "abcdefghijklmnopqrstuvz"

ACTS = {
    "documents": {
        "slug": "pravilnik-o-formi-i-sadrzaju-javnih-isprava-u-obrazovanju-odraslih",
        "title": "Pravilnik o formi i sadržaju javnih isprava u obrazovanju odraslih",
        "url": MO + "Pravilnik%20o%20formi%20i%20sadr%C5%BEaju%20javnih%20isprava%20u%20OO.pdf",
        "sha": "322c2848e4d55bfc452999bbe01d6ba54f342abe069fd0a4b60aacf4dd2c7a18",
        "pages": 8, "number": "Broj 11-04/03-34-47236/26", "expected": 32, "forms": 14,
        "notes": [
            "In force since 27. 3. 2026, the day after publication (čl. 32); čl. 31 repeals the rulebook of the same name 3/22. The act lists "
            "of Službene novine KS 2026 up to 51/26 name no amendment or repeal.",
            "Two sets of forms: IO-1, IO-2, IO-4, IO-5, IO-7, IO-8 and IO-9 until the canton's information system is used, OOI1 to OOI7 "
            "from then on (čl. 30). The gazette prints no IO-3 and no IO-6.",
            "Printed so, kept: 'Oganizatora' (čl. 7 st. 5 a), 'Kanton Sarajevo' for 'Kantona' (čl. 3 st. 3), no item l) in čl. 10 st. 6, "
            "'zaštitu od sprečavanja zloupotrebe' (čl. 12, 26), '\" Službenim' (čl. 32).",
        ],
    },
    "records": {
        "slug": "pravilnik-o-sadrzaju-i-nacinu-vodjenja-i-cuvanja-andragoske-dokumentacije-i-evidencije",
        "title": "Pravilnik o sadržaju i načinu vođenja i čuvanja andragoške dokumentacije i evidencije",
        "url": MO + "PRAVILNIK%20O%20SADRZAJU%20-%20ANDRAGO%C5%A0KE%20DOKUMENTACIJE.pdf",
        "sha": "6771bf4a38034555b2b82b4230c385ac78c0765c711e5500b9cca495e20a7b8b",
        "pages": 14, "number": "Broj 11-04/03-34-47237/26", "expected": 52, "forms": 20,
        "notes": [
            "In force since 27. 3. 2026, the day after publication (čl. 52); čl. 51 repeals the rulebook of the same name 3/22. The act lists "
            "of Službene novine KS 2026 up to 51/26 name no amendment or repeal.",
            "Division II and the forms OO-1 and OO-2 hold until the canton's information system is used, division III and OO1 to OO11 from "
            "then on (čl. 50). Seven forms printed between OO-1 and OO1 carry no mark: their entries are named by the form's title. The "
            "register printed between OO3 and OO5 carries none either; its entry is named Obrazac OO4 from its place and čl. 30 st. 9. Its "
            "printed title is that of the register of primary education, which čl. 30 does not say.",
            "Printed so, kept: čl. 7 st. 5 names form OO-1 for the second register book, whose form is marked OO-2; no item q) in čl. 3 "
            "st. 1; 'naziv programa obrazovanje' (čl. 5), 'Prestanak važenja ranijeg popisa' (čl. 51), and in the forms 'osnovnogobrazovanja', "
            "'Drugii strani jezik', 'upisanih u za dva, tri ili četiri obrazovna perioda', Mjesto rođenja twice (OO-1).",
        ],
    },
}


def act_lines(key: str, act: dict, folder: Path, offline: bool) -> list[dict]:
    """The printed lines from the first division to the act's number, each with 'indent', its steps of 20 points from the column's edge."""
    raw = usk.fetch(act["url"], folder / "raw" / "12-26.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != act["sha"]:
        raise SystemExit(f"{act['url']}: the file is not the one read on {READ}")
    zzh_reader.HEADER_Y = HEADER_Y
    lines = zzh_reader.printed_lines(raw, zzh_reader.load(TABLE, raw), range(1, act["pages"] + 1))
    edges: dict = {}
    for line in lines:
        where = line["page"], line["column"]
        edges[where] = min(edges.get(where, 999.0), line["x0"])
    for line in lines:
        line["indent"] = round((line["x0"] - edges[line["page"], line["column"]]) / 20)
    texts = [line["text"] for line in lines]
    end = next(i for i, text in enumerate(texts) if text.startswith(act["number"]))
    start = max(i for i in range(end) if texts[i].startswith("I - "))
    if any(zzh_reader.UNKNOWN in text for text in texts[start:end]):
        raise SystemExit(f"{key}: a shape without a label")
    return lines[start:end]


def joined(left: str, right: str) -> str:
    if left.endswith("-") and not left.endswith(" -"):
        return (left if COMPOUND.search(left) else left[:-1]) + right
    return f"{left} {right}"


def parse(lines: list[dict]) -> list[dict]:
    articles: list[dict] = []
    part, state = "", "text"   # what the line before belongs to: a division's title, an article's heading, or text
    for line in lines:
        text, indent = line["text"], line["indent"]
        article = articles[-1] if articles else None
        number = re.fullmatch(r"Član (\d+)\.", text)
        if line["bold"]:
            part = joined(part, text) if state == "part" else text
            state = "part"
        elif number:
            articles.append({"article": f"čl. {number.group(1)}", "part": part, "heading": "", "paragraphs": []})
            state = "opened"
        elif state in ("opened", "heading"):
            article["heading"] = joined(article["heading"], text) if state == "heading" else text
            state = "text" if text.endswith(")") else "heading"
        else:
            paragraphs = article["paragraphs"]
            # '(1) ovog člana' after 'iz stava' is a wrapped citation
            paragraph = re.match(r"\(\d+\) ", text) and indent <= 1 and not (paragraphs and paragraphs[-1].endswith("stava"))
            item = re.match(r"[a-zčćžšđ]\) ", text) and indent == 1 or re.match(r"\d+\) ", text) and indent == 2
            if not paragraphs or paragraph:
                paragraphs.append(text)
            elif item:
                paragraphs[-1] += "\n" + text
            else:
                paragraphs[-1] = joined(paragraphs[-1], text)
    for article in articles:
        if not re.fullmatch(r"\(.+\)", article["heading"]):
            raise SystemExit(f"{article['article']}: no heading")
        article["heading"] = article["heading"][1:-1]
    return articles


def check(key: str, act: dict, lines: list[dict], articles: list[dict]) -> None:
    problems = check_sequence(articles)
    if count_articles(articles) != act["expected"]:
        problems.append(f"{count_articles(articles)} articles")

    def letters(texts: list[str]) -> str:   # the order of the whole text, without the spaces and line-end hyphens a join decides
        return re.sub(r"[\s-]", "", "".join(texts))
    read, part = [], None
    for article in articles:
        if article["part"] != part:
            part = article["part"]
            read.append(part)
        read += [f"Član {article['article'][4:]}.", f"({article['heading']})", *article["paragraphs"]]
    if letters(read) != letters([line["text"] for line in lines]):
        problems.append("the text differs from the printed lines")
    for article in articles:
        numbers = [int(m.group(1)) for p in article["paragraphs"] if (m := re.match(r"\((\d+)\) ", p))]
        if numbers and numbers != list(range(1, len(article["paragraphs"]) + 1)):
            problems.append(f"{article['article']}: paragraphs {numbers}")
        for paragraph in article["paragraphs"]:
            number = re.match(r"\((\d+)\) ", paragraph)
            letter, sub = -1, 0
            for row in paragraph.split("\n")[1:]:
                label = row.split(")")[0]
                if label.isdigit():
                    sub += 1
                    if int(label) != sub:
                        problems.append(f"{article['article']}: {row!r}")
                    continue
                letter, sub = letter + 1, 0
                if (key, article["article"], int(number.group(1)) if number else 1, ALPHABET[letter]) in SKIPPED:
                    letter += 1
                if label != ALPHABET[letter]:
                    problems.append(f"{article['article']}: {row!r} where {ALPHABET[letter]}) is due")
    if problems:
        raise SystemExit(f"{key}: " + "\n".join(problems))


def forms(key: str) -> list[dict]:
    out: list[dict] = []
    for line in FORMS.read_text(encoding="utf8").splitlines():
        if line.startswith("==="):
            act, entry, heading = line[4:].split(" | ", 2)
            out.append({"act": act, "article": entry, "heading": heading, "paragraphs": []})
        elif not line.startswith("#"):
            out[-1]["paragraphs"].append(line)
    return [{k: v for k, v in form.items() if k != "act"} for form in out if form["act"] == key]


def build(key: str, act: dict, offline: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    lines = act_lines(key, act, folder, offline)
    articles = parse(lines)
    check(key, act, lines, articles)
    attached = forms(key)
    if len(attached) != act["forms"]:
        raise SystemExit(f"{key}: {len(attached)} forms")
    entries = articles + attached
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"Službene novine Kantona Sarajevo {ISSUE}",
        "published": {"issue": ISSUE, "date": DATE,
                      "source": "the running header of the gazette page and the act list of the issue on sluzbenilist.ba"},
        "source_urls": [act["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + [
            "The gazette pages have no text layer. The articles are read from the letters' outlines (scripts/corpus/ks_adult_education_bylaws.py, "
            "outline_glyphs/ks-sluzbene-novine-12-26.json); enacting clause, title and signature left out. The forms are images transcribed by "
            "eye, one paragraph per printed line or table row: cells joined by ' | ', '___' for a blank, empty rows left out.",
            f"Read {READ}. SHA-256: {act['sha']}."],
    }
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    print(f"{act['slug']}: {meta['articles']} articles, {len(entries)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    parser.add_argument("--only", choices=list(ACTS), help="one act")
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            build(key, act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
