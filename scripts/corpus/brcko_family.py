#!/usr/bin/env python3
"""Ingests the Porodični zakon Brčko distrikta Bosne i Hercegovine 23/07 (MH-2319).

  python3 scripts/corpus/brcko_family.py [--offline] [--compare]

The Assembly's register of laws (skupstinabd.ba) holds the original text only, in a Bosnian and a Serbian edition, and no
later act. The Bosnian PDF is read here and split by procurement.build_act.

--offline re-splits the original already in the act's raw/ folder. --compare compares the numbers printed in each article
(paragraphs, cited articles, time limits, ages, amounts) with the Serbian edition's (raw/23-07-sr.pdf).
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
FOLDER = "Porodic--ni zakon Brc--ko Distrikta BiH"
FILE = "000 23-07 Porodic--ni zakon Brc--ko Distrikta BiH.pdf"
SERBIAN = brcko_url(FOLDER, FILE).replace("/3-zakon/ba/", "/3-zakon/sr/")

# Starts of lines that the PDF breaks off from the sentence above them.
CONTINUED = ["članova 29 i 30 i članove od 228", "25. godine života.", "člana, a najkasnije do navršene 18. godine",
             "iz stava 1 ovog člana.", "dana od dana pravosnažnosti rješenja dostaviti", "će odlučiti o smještaju djeteta u drugu",
             "će urediti Organ starateljstva.", "čuvanje i odgoj djeteta ustanovi ili osobi", "čuvanje i odgoj djeteta povjeriti drugoj",
             "člana, određuje namjenu", "čuvanja maloljetnog štićenika bez", "će u roku od 30 dana od dana prijema odluke",
             "člana na prijedlog Odjeljenja", "26. godine života.", "će uzeti u obzir sva njena", "člana revizija nije", "165);"]
# paragraph numbers printed without the opening parenthesis: (article, number)
HALF = [("44", 1), ("44", 2), ("64", 2), ("146", 2), ("166", 2)]

NOTES = [
    "Law of the Assembly of Brčko District BiH, adopted on 14 June 2007 (Broj: 0-02-022-66/07), Službeni glasnik Brčko distrikta "
    "BiH 23/07; its own title is 'Porodični zakon Brčko distrikta BiH'. In force on the eighth day after publication, applied "
    "three months after that (čl. 294). The District's gazette has no free act lists, so the day of publication was not found.",
    "Text: the Bosnian PDF of the Assembly's register of laws (skupstinabd.ba, read 2026-12-26), the only act in the law's folder: "
    "no amending law, correction or consolidated text. A web search found none either.",
    "The Serbian edition in the same register was compared by the numbers printed in each article (brcko_family.py --compare). About 33 "
    "articles differ, where the Bosnian text writes a number in words and the Serbian in digits; no difference in a number was seen.",
    "As published: two chapters are numbered VI ('STARATELJSTVO', čl. 141, and 'IZDRŽAVANJE', čl. 192). Slips are kept: "
    "'povodadrugog' (čl. 210), 'zapisničarom' for the notary (čl. 52 st. 1), 'uzdržavanja' and 'izvršavanja' for izdržavanje "
    "(čl. 283), 'pravednog' (title of čl. 274), and the penal provision's references in čl. 290 st. 1 (e) and f) cite čl. 136, "
    "h) čl. 165).",
]
LETTERS = "ABCDEFGHI"


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    for start in CONTINUED:
        hits = [i for i, x in enumerate(lines) if x.startswith(start)]
        if len(hits) != 1:
            raise SystemExit(f"{start!r} starts {len(hits)} lines")
        lines[hits[0] - 1:hits[0] + 1] = [lines[hits[0] - 1] + " " + lines[hits[0]]]
    out: list[str] = []
    article, half, dots = "", 0, 0
    for x in lines:
        m = re.fullmatch(r"Član (\d+)", x)
        article = m.group(1) if m else article
        if x == ".":   # a full stop alone on a line, printed after a sentence
            dots += 1
            if not out[-1].endswith("."):
                raise SystemExit("a lone full stop after an unfinished sentence")
            continue
        m = re.match(r"(\d)\) ", x)
        if m and (article, int(m.group(1))) in HALF:
            half += 1
            x = "(" + x
        x = re.sub(r"^(\(\d\))(?=\S)", r"\1 ", x)
        m = re.match(r"([A-I])\) (?=[A-ZČĆŽŠĐ])", x)   # 'A) Zajedničke odredbe', read by the splitter as '1. …' (fix)
        out.append(f"{LETTERS.index(m.group(1)) + 1}. {x[3:]}" if m else x)
    if (half, dots) != (len(HALF), 2):
        raise SystemExit(f"{half} half-printed paragraph numbers and {dots} lone full stops")
    return out, ["Lines the PDF breaks inside a sentence joined: " + "; ".join(repr(x[:30]) for x in CONTINUED) + ". Paragraph "
                 "numbers printed '1)' or '2)' are written '(1)', '(2)' (" + ", ".join(f"čl. {a} st. {n}" for a, n in HALF)
                 + "). A full stop alone on a line (čl. 57, 62) is dropped."]


def fix(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:
        if a.get("section"):
            a["section"] = re.sub(r"^(\d)\. ", lambda m: LETTERS[int(m.group(1)) - 1] + ") ", a["section"])
    return []


ACT = {
    "jurisdiction": "brcko",
    "slug": "porodicni-zakon-brcko-distrikta-bosne-i-hercegovine",
    "title": "Porodični zakon Brčko distrikta Bosne i Hercegovine",
    "gazette": "Službeni glasnik Brčko distrikta BiH 23/07",
    "url": brcko_url(FOLDER, FILE),
    "read": read,
    "fix": fix,
    "start": "GLAVA I - OSNOVNE ODREDBE",
    "end": "Predsjednik Broj: 0-02-022-66/07",
    "layout": {"title_below": True},
    "amendments": [],
    "also": [SERBIAN, brcko_page(FOLDER)],
    "notes": NOTES,
}


def numbers(text: str) -> list[str]:
    return sorted(re.findall(r"\d+", text))


def compare() -> None:
    folder = procurement.folder(ACT)
    ours = {a["article"][4:]: " ".join(a["paragraphs"]) for a in map(json.loads, (folder / "articles.jsonl").open(encoding="utf8"))}
    lines = labour_bylaws.text_lines(ACT, (folder / "raw" / "23-07-sr.pdf").read_bytes())
    theirs: dict[str, str] = {}
    article = ""
    for x in lines:
        m = re.fullmatch(r"Члан (\d+)\.?", x)
        if m:
            article = m.group(1)
        elif article:
            theirs[article] = theirs.get(article, "") + " " + x
    print(f"{len(ours)} articles, {len(theirs)} in the Serbian edition")
    for n in ours:
        a, b = numbers(ours[n]), numbers(theirs.get(n, ""))
        if a != b:
            print(f"čl. {n}: {a} | {b}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="compare the printed numbers with the Serbian edition")
    args = parser.parse_args()
    if args.compare:
        compare()
    else:
        procurement.build_act(ACT, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
