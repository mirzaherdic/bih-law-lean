#!/usr/bin/env python3
"""Ingests three FBiH rulebooks on registers as amended (MH-1025): inspection, the electronic base, entry of citizenship.

  python3 scripts/corpus/fbih_register_bylaws_2.py [inspection|base|citizenship …] [--offline]

Under the Zakon o matičnim knjigama (37/12) and the Zakon o državljanstvu FBiH (34/16):
- inspection: 63/12 with 101/13 and 1/21; unnumbered paragraphs, cited by position (the later acts insert numbered ones);
- base: 31/22 as published (the text of 103/24 was not found);
- citizenship: 85/16 with 38/22 and 26/25.
Sources: PDFs of the gazette pages (and, for 63/12, a Word copy of them) on the Federal Ministry of the Interior's site; 26/25 is
on a gazette page the Federal Ministry of Health posts. The Bosnian text of the three is taken. Amendments are applied by amend.py
from scripts/corpus/amendments/fbih-<slug>.json; each text an edit puts in is looked up in the amending act. The forms printed after
the acts are left out. --offline reads the files in raw/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import doc_text  # noqa: E402
import pdf_text  # noqa: E402
from fbih_register_bylaws import RUNNING, squeeze  # noqa: E402
from fbih_register_bylaws_2_notes import ACTS  # noqa: E402
from fetch_act import ROOT, check_sequence, count_articles  # noqa: E402

AGENT = "Mozilla/5.0 (X11; Linux x86_64) corpus-fetcher"
ARTICLE = re.compile(r"(?:(?P<before>.*\S) )?Član (?P<n>\d+)\.$")
PART = re.compile(r"[IVX]+ ?[-–] ?[A-ZČĆŽŠĐ]")
CAPITALS = re.compile(r"[A-ZČĆŽŠĐ ,]+(?:JCR-a)?$")
PARAGRAPH = re.compile(r"\(\d+\) ")
ITEM = re.compile(r"(?:dž|lj|nj|[a-zčćžšđ]{1,2}|\d+|[ivx]+)\) |- |\([a-z]\) |[A-G](?:\.| ?-) ")
# Second and later items "ii)" of a field, which the PDF text runs on.
SUB_ITEM = re.compile(r"([.;]) ((?:i{2,3}|iv|vi{1,3}|ix)\) [A-ZČĆŽŠĐ])")
# "… po članu 5." / "Zakona prilažu se": the line ends inside a citation, or the next one starts with the cited act's name or with
# the rest of a list of numbers.
CITED = re.compile(r"(?:\b(?:čl|st|tač|br|broj|član\w*|stav\w*|tačk\w*|stupanja na snagu Zakona \(5)\.?:?|\b(?:do|i|od|ili)|\d+\.,?|\d,)$")


def folder(slug: str) -> Path:
    return ROOT / "corpus" / "fbih" / slug


def raw_file(slug: str, name: str, url: str, offline: bool) -> bytes:
    path = folder(slug) / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        request = urllib.request.Request(urllib.parse.quote(url, safe=":/%"), headers={"User-Agent": AGENT})
        with urllib.request.urlopen(request, timeout=110) as response:
            path.write_bytes(response.read())
    return path.read_bytes()


def lines_of(raw: bytes, name: str) -> list[str]:
    lines = doc_text.doc_paragraphs(raw) if name.endswith(".doc") else pdf_text.pdf_lines(raw)
    lines = [re.sub(r"\s+", " ", RUNNING.sub("", line)).strip() for line in lines]
    return [line for line in lines if line and not re.search(r"СЛУЖБЕНЕ НОВИНЕ ФЕДЕРАЦИЈЕ", line)]


def bosnian(lines: list[str], start: str, title: str, end: str) -> list[str]:
    """The Bosnian text: from the line beginning with `start` whose title follows, to the line beginning with `end`."""
    begins = [i for i, line in enumerate(lines) if line.startswith(start) and title in squeeze(" ".join(lines[i:i + 9]))]
    if len(begins) != 1:
        raise SystemExit(f"{len(begins)} Bosnian texts, expected 1")
    stop = next(i for i in range(begins[0], len(lines)) if lines[i].startswith(end))
    return lines[begins[0]:stop]


def fixed(text: str, fixes: list) -> str:
    for old, new, count in fixes:
        if text.count(old) != count:
            raise SystemExit(f"fix {old!r}: {text.count(old)} places, expected {count}")
        text = text.replace(old, new)
    return SUB_ITEM.sub(r"\1\n\2", text)


def heading(text: str) -> tuple[str, str]:
    """An article's title in parentheses, and the text the line goes on with."""
    if not text.startswith("("):
        return "", text
    depth = 0
    for i, c in enumerate(re.sub(r"(tačka [a-z])\)", r"\1.", text)):
        depth += (c == "(") - (c == ")")
        if not depth:
            return text[:i + 1], text[i + 1:].strip()
    return "", text


def split(lines: list[str], act: dict) -> list[dict]:
    first = next(i for i, line in enumerate(lines) if PART.match(line))
    title = next(i for i, line in enumerate(lines) if line == "PRAVILNIK")
    if squeeze(" ".join(lines[title:first])).lower() != squeeze(act["title"]).lower():
        raise SystemExit(f"title not as expected: {lines[title:first]}")
    articles = [{"article": "preambula", "paragraphs": [" ".join(lines[:title])]}]
    part = section = ""
    numbered = False
    for line in lines[first:]:
        found = ARTICLE.match(line)
        paragraphs = articles[-1]["paragraphs"]
        if found and int(found["n"]) == len(articles):
            before = found["before"] or ""
            if CAPITALS.match(before):
                part += " " + before
            elif before:
                section = before
            articles.append({"article": f"čl. {found['n']}", "part": part} | ({"section": section} if section else {}) | {"paragraphs": []})
            numbered = False
        elif PART.match(line):
            part, section = line, ""
        elif CAPITALS.match(line) and (not paragraphs or part != articles[-1]["part"]):
            part += " " + line
        elif line in act["sections"]:
            section = line
        elif not paragraphs and "heading" not in articles[-1] and act["headings"]:
            if line.startswith("(") and not PARAGRAPH.match(line) and not heading(line)[0]:
                raise SystemExit(f"title not closed: {line}")
            title_, rest = heading(line)
            if PARAGRAPH.match(line) or not title_:
                raise SystemExit(f"no title: {articles[-1]['article']}: {line[:80]}")
            articles[-1]["heading"] = title_
            if rest:
                paragraphs.append(rest)
        elif next_paragraph(line, len(paragraphs) + 1) and (not paragraphs or numbered):
            paragraphs.append(line)
            numbered = True
        elif not paragraphs:
            paragraphs.append(line)
        elif continues(paragraphs[-1], line):
            paragraphs[-1] += " " + line
        elif ITEM.match(line) or numbered or act["one_paragraph"]:
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    return articles


def next_paragraph(line: str, number: int) -> bool:
    """A line "(N) Text" that is paragraph N, not the end of a citation ("st. (1) i" / "(2) Zakona")."""
    return bool(re.match(rf"\({number}\) [A-ZČĆŽŠĐ]", line)) and not line.startswith(f"({number}) Zakona")


def continues(before: str, line: str) -> bool:
    if ITEM.match(line) or line.startswith("ID "):   # a code table's header row
        return False
    last = before.rsplit("\n", 1)[-1]
    if last.count("(") > last.count(")") or last.count("[") > last.count("]") or line.startswith("Tip podatka"):
        return True
    return (bool(CITED.search(before)) or not re.search(r"[.:;,\"”)]$", before) or bool(re.match(r"[a-zčćžšđ]", line))
            or before.endswith(","))


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit puts in must stand in the amending act ('inserts': the words it prints, where the edit adds context)."""
    for edit in edits:
        new = [edit[k] for k in ("text", "new") if edit.get(k)] + edit.get("paragraphs", [])
        if edit["op"] == "insert_article":
            new += edit["article"]["paragraphs"]
        for line in "\n".join(edit.get("inserts", new)).split("\n"):
            if squeeze(line).rstrip(".,;") not in texts[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: not in the amending act: {line[:100]!r}")


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    slug, base = act["slug"], act["files"][0]
    lines = lines_of(raw_file(slug, base["name"], base["url"], offline), base["name"])
    lines = act["order"](lines) if "order" in act else lines
    text = fixed("\n".join(bosnian(lines, base["start"], base["title"], base["end"])), act["fixes"])
    articles = split(text.split("\n"), act)
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["articles"]:
        raise SystemExit(f"irregular sequence: {problems} ({count_articles(articles)})")
    edits_file = HERE / "amendments" / f"fbih-{slug}.json"
    log = []
    if len(act["files"]) > 1:
        edits = json.loads(edits_file.read_text(encoding="utf8"))
        texts = {}
        for f in act["files"][1:]:
            found = lines_of(raw_file(slug, f["name"], f["url"], offline), f["name"])
            texts[f["issue"]] = squeeze(" ".join(bosnian(found, f["start"], f["title"], f["end"])))
        check_edits(edits, texts)
        log = amend.apply(articles, edits)
    meta = {
        "title": act["name"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": act["gazette"], "published": act["published"],
        "source_urls": [urllib.parse.quote(f["url"], safe=":/%") for f in act["files"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
    } | ({"paragraphs_by_position": True} if act.get("by_position") else {}) | {"notes": act["notes"] + (
        [f"Amendments applied (edits in scripts/corpus/amendments/fbih-{slug}.json): " + "; ".join(log) + "."] if log else [])}
    with (folder(slug) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder(slug) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{slug}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="ACT", help="inspection, base or citizenship (default: all)")
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
