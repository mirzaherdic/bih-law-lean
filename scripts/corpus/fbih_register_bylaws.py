#!/usr/bin/env python3
"""Ingests the FBiH Uputstvo o načinu vođenja matičnih knjiga (Službene novine FBiH 51/13) as amended (MH-972).

  python3 scripts/corpus/fbih_register_bylaws.py [--offline]

The instruction of the Federal Minister of the Interior under the Zakon o matičnim knjigama (37/12) čl. 79, with 55/13, 82/13
and 6/15 applied by amend.py from scripts/corpus/amendments/fbih-<slug>.json. Source: the Federal Ministry of the Interior
(fmup.gov.ba), PDFs of the gazette pages with a text layer; each issue prints a Croatian, a Serbian and a Bosnian text, the
Bosnian is taken. The instruction is divided into points ('1.' to '199.'), stored as 'čl. N'; its paragraphs are not numbered
and are cited by position. Every text an edit puts in is looked up in the amending act's Bosnian text. The forms and the
address lists printed after the acts are left out. --offline reads the files in raw/. Python 3 standard library only.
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
import pdf_text  # noqa: E402
from fbih_register_bylaws_notes import NOTES  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles  # noqa: E402

SLUG = "uputstvo-o-nacinu-vodjenja-maticnih-knjiga"
FILES_URL = "https://www.fmup.gov.ba/files/"
FILES = {
    "51-13.pdf": "51 13Uputstvo o načinu vođenja matičnih knjiga.pdf",
    "55-13.pdf": "55 13Uputstvo o izmjenama i dopunama uputstva o načinu vođenja matičnih knjiga.pdf",
    "82-13.pdf": "82 13Uputstvo o izmjenama i dopunama uputstvao načinu vođenja matičnih knjiga.pdf",
    "6-15.pdf": "6 15Uputstvo o izmjenama i dopunama uputstva o načinu vođenja matičnih knjiga.pdf",
}
RUNNING = re.compile(r"(?:Broj \w+ [-–] (?:Strana|Stranica) \d+ SLUŽBENE NOVINE FEDERACIJE BiH \w+, [\d. ]+\d{4}\.|"
                     r"\w+, [\d. ]+\d{4}\. SLUŽBENE NOVINE FEDERACIJE BiH Broj \w+ [-–] (?:Strana|Stranica) \d+)\s*")
PART = re.compile(r"[IVX]+ - [A-ZČĆŽŠĐ ,]+$")
CAPITALS = re.compile(r"[A-ZČĆŽŠĐ ,]+$")
ITEM = re.compile(r"(?:[a-zčćžšđ]\) |- )")
POINT = re.compile(r"(\d+)\. ([A-ZČĆŽŠĐ].*)$")
LETTERED = re.compile(r"(?:dž|nj|[a-zčćžšđ])\) [A-ZČĆŽŠĐ]")
NUMBERED = re.compile(r"\d+[.)] [A-ZČĆŽŠĐ]")
# A line that ends inside a citation goes on on the next line, whatever that begins with.
CITATION_END = re.compile(r"\b(?:čl|st|tač|br)[.:]$|\b(?:do|i)$")
CITED_NUMBER = re.compile(r"\b(?:član\w*|stav\w*|tačk\w*|st\.|čl\.|tač\.|do|i) \d+\w?\.$")
CITED_ACT = re.compile(r"(?:Zakona|Porodičnog zakona|\(ispravljanje)")
# Paragraphs the page breaks after a full stop: how the broken-off line starts. In points 30, 50, 163 and 176 the Bosnian column
# begins a new line where the Croatian (30) and the Serbian text (50, 163, 176) run on, and 6/15 counts the paragraphs as those texts do.
BROKEN = ("Federacija).", "Datum upisa i potpis matičara.\".", "To lice ima pravo da traži promjenu", "Sravnjivanje se uvijek vrši prije",
          "Izvod se izdaje na lično ime koje su", "Zahtjev se podnosi općinskoj, odnosno gradskoj službi za upravu",
          "U rješenju se određuje podatak koji je važeći")
# Points whose lettered items hold paragraphs of their own ('tački 15. potačka a) stav 5.'): one paragraph in all.
NESTED = {"čl. 15", "čl. 94"}


def folder() -> Path:
    return ROOT / "corpus" / "fbih" / SLUG


def raw_file(name: str, offline: bool) -> bytes:
    path = folder() / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        request = urllib.request.Request(url(name), headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=110) as response:
            path.write_bytes(response.read())
    return path.read_bytes()


def url(name: str) -> str:
    return FILES_URL + urllib.parse.quote(FILES[name])


def bosnian(raw: bytes) -> list[str]:
    """The lines of the Bosnian text, from its preamble to the minister's signature."""
    lines = [RUNNING.sub("", line).strip() for line in pdf_text.pdf_lines(raw)]
    lines = [re.sub(r"\s+", " ", line) for line in lines if line]
    title = [i for i, line in enumerate(lines) if line == "UPUTSTVO" and "Zakona o matičnim knjigama" in " ".join(lines[max(0, i - 3):i])]
    if len(title) != 1:
        raise SystemExit(f"{len(title)} Bosnian texts, expected 1")
    start = max(i for i in range(title[0]) if lines[i].startswith("Na osnovu člana 79."))
    end = next(i for i in range(title[0], len(lines)) if lines[i].startswith("Broj 01-03-02"))
    return lines[start:end]


def joined(lines: list[str]) -> list[str]:
    """Paragraphs the page breaks (a column or a page ends, a line begins with a number) put together."""
    out: list[str] = []
    for line in (part for text in lines for part in re.split(r"(?<= i) (?=- [a-z])", text)):   # '… i - da pokreće …'
        if out and not PART.match(out[-1]) and not CAPITALS.match(line) and (
                (re.match(r"[a-zčćžšđ]", line) and not ITEM.match(line) and not LETTERED.match(line))
                or CITATION_END.search(out[-1]) and not ITEM.match(line) or CITED_NUMBER.search(out[-1]) and CITED_ACT.match(line) or line.startswith(BROKEN)
                or not re.search(r"[.:;,\"”)]$", out[-1]) and not NUMBERED.match(out[-1]) and not LETTERED.match(out[-1])
                and not ITEM.match(line) and not NUMBERED.match(line)):
            out[-1] += " " + line
        elif out and CAPITALS.match(line) and PART.match(out[-1]):   # a chapter title on two or three lines
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    title = lines.index("UPUTSTVO")
    preamble = " ".join(lines[:title])
    first = next(i for i, line in enumerate(lines) if PART.match(line))
    if " ".join(lines[title:first]) != "UPUTSTVO O NAČINU VOĐENJA MATIČNIH KNJIGA":
        raise SystemExit(f"title not as expected: {lines[title:first]}")
    articles: list[dict] = [{"article": "preambula", "paragraphs": [preamble]}]
    part = numbered = lettered = ""
    for line in joined(lines[first:]):
        current = articles[-1]
        point = POINT.match(line)
        if PART.match(line):
            part, numbered, lettered = line, "", ""
        elif point and int(point[1]) == len(articles):
            section = " / ".join(t for t in (numbered, lettered) if t)
            articles.append({"article": f"čl. {point[1]}", "part": part} | ({"section": section} if section else {})
                            | {"paragraphs": [point[2]]})
        elif NUMBERED.match(line) and not line.endswith("."):
            numbered, lettered = line, ""
        elif LETTERED.match(line) and not re.search(r"[.;:,]$", line) or line.startswith(("b) Podaci o licima", "a) Podaci o licima")):
            lettered = line
        elif ITEM.match(line) or current["article"] in NESTED or line.startswith('"'):
            current["paragraphs"][-1] += "\n" + line
        else:
            current["paragraphs"].append(line)
    return articles


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–\"“”'‘’]", "", text)


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit puts in must stand in the amending act ('inserts': the words it prints, where the edit adds context)."""
    for edit in edits:
        new = [edit[k] for k in ("text", "new") if edit.get(k)] + edit.get("paragraphs", [])
        if edit["op"] == "insert_article":
            new += edit["article"]["paragraphs"]
        for line in "\n".join(edit.get("inserts", new)).split("\n"):
            if squeeze(line).rstrip(".,;") not in texts[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: not in the amending act: {line[:100]!r}")


def build(offline: bool) -> None:
    articles = split(bosnian(raw_file("51-13.pdf", offline)))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != 199:
        raise SystemExit(f"irregular sequence: {problems} ({count_articles(articles)})")
    edits = json.loads((HERE / "amendments" / f"fbih-{SLUG}.json").read_text(encoding="utf8"))
    check_edits(edits, {f"{n}/{y}": squeeze(" ".join(bosnian(raw_file(f"{n}-{y}.pdf", offline))))
                        for n, y in (("55", "13"), ("82", "13"), ("6", "15"))})
    log = amend.apply(articles, edits)
    meta = {
        "title": "Uputstvo o načinu vođenja matičnih knjiga", "jurisdiction": "fbih", "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15",
        "published": {"issue": "51/13", "date": "2013-07-03",
                      "source": "the gazette page's running header ('Srijeda, 3. 7. 2013.')"},
        "source_urls": [url(name) for name in FILES],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "paragraphs_by_position": True,
        "repealed": {"čl. 74": {"by": "6/15 tač. 44", "footnote": "Tačka 74. briše se."}},
        "notes": NOTES + [f"Amendments applied (edits in scripts/corpus/amendments/fbih-{SLUG}.json): " + "; ".join(log) + "."],
    }
    with (folder() / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder() / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{SLUG}: {meta['articles']} points, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    build(parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
