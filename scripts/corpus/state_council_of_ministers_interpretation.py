#!/usr/bin/env python3
"""Ingests the High Representative's authentic interpretation 94/07 of the amendments 81/07 to the state law on the Council of
Ministers (MH-2128).

  python3 scripts/corpus/state_council_of_ministers_interpretation.py [--offline]

Entries: "preambula" (recitals), "odluka" (the decision's operative text, without numbered articles) and "Prilog" (the interpretation,
one paragraph per numbered point, what follows a point joined to it by line breaks; its lettered titles are paragraphs of their own).
Nothing is applied to the law's text. --offline splits the page in raw/source.html. Python 3 standard library.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from fetch_act import download, html_lines  # noqa: E402

URL = ("https://www.ohr.int/odluka-o-donosenju-autenticnog-tumacenja-zakona-o-izmjenama-i-dopunama-zakona-o-vijecu-ministara-"
       "bosne-i-hercegovine/")
SLUG = "odluka-o-donosenju-autenticnog-tumacenja-zakona-o-izmjenama-i-dopunama-zakona-o-vijecu-ministara-bosne-i-hercegovine"
FOLDER = HERE.parents[1] / "corpus" / "state" / SLUG
TITLE = "Odluka o donošenju Autentičnog tumačenja Zakona o izmjenama i dopunama Zakona o Vijeću ministara Bosne i Hercegovine"
HEADING = "Autentično tumačenje"
OF_LAW = "Zakona o izmjenama i dopunama Zakona o Vijeću ministara Bosne i Hercegovine donesenog Odlukom visokog predstavnika od 19. listopada 2007. godine"
SUBTITLE = re.compile(r"(?:[a-d]|ii?)\)\s")
POINT = re.compile(r"(\d+)\.\s")
NOTES = [
    "Decision of the High Representative (Miroslav Lajčák) of 3. 12. 2007, published in Službeni glasnik BiH 94/07 (10. 12. 2007, read in the act lists in "
    "MH-2116). It makes the attached authentic interpretation a part of the law amending the Zakon o Vijeću ministara (81/07), with the force of law, "
    "from the day 81/07 entered into force.",
    "Text: the page on ohr.int, worded in Croatian ('listopada', 'sukladno'), though it quotes the law partly in its Bosnian words. Not checked against the "
    "gazette page of 94/07.",
    "It applies 'na privremenom osnovu' until the Parliamentary Assembly adopts it with 81/07 unchanged. The act lists searched in MH-2116 "
    "name no act by which the Assembly did so.",
    "It changes no words of the law (corpus/state/zakon-o-vijecu-ministara-bosne-i-hercegovine): it reads its čl. 6, 12, 14, 15, 16, 18 and 32.",
    "'(zatamnjeni dio naglašen)' refers to words the page prints in bold; the bold type is not kept here.",
    "The place, date and signature are left out. The page prints no number of the decision.",
]


def split(lines: list[str]) -> list[dict]:
    """The entries of the act from the lines of the page."""
    start = next(i for i, line in enumerate(lines) if line.startswith("Koristeći se ovlastima"))
    end = next(i for i, line in enumerate(lines) if i > start and line == "Saopćenja za javnost")
    body = [line.strip() for line in lines[start:end]]
    enacting = next(i for i, line in enumerate(body) if line.startswith("ODLUKU"))
    signed = next(i for i, line in enumerate(body) if line.startswith("Sarajevo,"))
    title = body.index(HEADING, signed)
    if body[title + 1] != OF_LAW:
        raise SystemExit(f"unexpected title: {body[title + 1]!r}")
    paragraphs: list[str] = []
    expected, after_title = 1, False
    for line in body[title + 2:]:
        point = POINT.match(line)
        if point and int(point[1]) == expected:
            paragraphs.append(line)
            expected, after_title = expected + 1, False
        elif SUBTITLE.match(line):
            paragraphs.append(line)
            after_title = True
        elif after_title:
            raise SystemExit(f"text between a title and a point: {line!r}")
        else:
            paragraphs[-1] += "\n" + line
    if expected != 20:
        raise SystemExit(f"{expected - 1} points read, 19 expected")
    return [{"article": "preambula", "paragraphs": body[:enacting]},
            {"article": "odluka", "heading": body[enacting], "paragraphs": body[enacting + 1:signed]},
            {"article": "Prilog", "heading": f"{HEADING} {OF_LAW}", "paragraphs": paragraphs}]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split raw/source.html instead of downloading")
    args = parser.parse_args()
    raw = FOLDER / "raw" / "source.html"
    if not args.offline:
        raw.parent.mkdir(parents=True, exist_ok=True)
        raw.write_bytes(download(URL)[0])
    entries = split(html_lines(raw.read_bytes()))
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for entry in entries:
            f.write(json.dumps(entry, ensure_ascii=False) + "\n")
    meta = {"title": TITLE, "jurisdiction": "state", "rank": "law", "gazette": "Službeni glasnik BiH 94/07", "source_urls": [URL],
            "fetched_at": dt.datetime.fromtimestamp(raw.stat().st_mtime, dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": 0, "notes": NOTES}
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {len(entries[2]['paragraphs'])} paragraphs in the interpretation")
    return 0


if __name__ == "__main__":
    sys.exit(main())
