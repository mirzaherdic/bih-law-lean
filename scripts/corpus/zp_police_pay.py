#!/usr/bin/env python3
"""Ingests the pay decree and the collective agreement for the police of Županija Posavska (MH-1818).

  python3 scripts/corpus/zp_police_pay.py [--only decree|agreement] [--dump]

  decree     Uredba o plaćama, dodacima i naknadama policijskih službenika Županije Posavske, Narodne novine ŽP 11/14, with the
             amending decrees 7/15, 16/19, 4/22, 8/23 and the correction 8/15 applied by amend.py (edit list in amendments/);
  agreement  Kolektivni ugovor za policijske službenike u MUP-u ŽP, 7/25, as published.

Source and lines as in zp_education.py, whose functions this recipe uses: whole issues from the Government's Proton Drive share,
checked by SHA-256, only the pages of the act read, lines joined into paragraphs where a line reaches its column's right edge, wrong
code points of the issues' fonts corrected. Every text an edit writes must stand in the amending decree it names.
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

import amend  # noqa: E402
import usk_education as usk  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from zp_police_pay_notes import NOTES  # noqa: E402

DECREE_TITLE = "o plaćama, dodacima i naknadama policijskih službenika Županije Posavske"
ACTS = {
    "decree": {
        "slug": "uredba-o-placama-dodacima-i-naknadama-policijskih-sluzbenika-zupanije-posavske",
        "title": "Uredba " + DECREE_TITLE,
        "numbers": [n for n in range(1, 22) if n != 6],     # the gazette prints no čl. 6
        "date": "2014-12-31", "masthead": "Godina 19 Broj 11 Orašje, 31. prosinac 2014. godine",
        "issues": {
            "11/14": ("2010-2019/2014", "Narodne Novine NN Broj 11-14.pdf", (6, 10),
                      "66092e87bbc2516c75d9516f3bf02cd24fa2089b8d7da371a546b72b321ae0f7"),
            "7/15": ("2010-2019/2015", "Narodne Novine NN Broj 7-15.pdf", (1, 1),
                     "72e0a9b79ab7b11cb743d4b6e49b9a369370a7bd4d18512dbae90a1838f6d1c3"),
            "8/15": ("2010-2019/2015", "Narodne Novine NN Broj 8-15.pdf", (21, 21),
                     "e67cfda23edf5671e365ddc96d51720723a771176e385a67da64fcf4e291d0fc"),
            "16/19": ("2010-2019/2019", "Narodne novine ŽP br. 16_", (1, 2),
                      "f548234e2b07fa35424e09d99616230495f5375fd81646fe2807ae4d8c8f28f5"),
            "4/22": ("2022", "Narodne novine ŽP br. 4_ .pdf", (2, 2),
                     "108e858df3e76cb96fe7090f563528cb49decfbd365eb57b039e6dfd4c0ff016"),
            "8/23": ("2023", "Narodne novine ŽP br. 8_.pdf", (6, 7),
                     "53434bd8d2c51f51a11a21c7c7ac3d905ecb8737e46cb07f8bc9f6e9403607f6"),
        },
    },
    "agreement": {
        "slug": "kolektivni-ugovor-za-policijske-sluzbenike-u-ministarstvu-unutarnjih-poslova-zupanije-posavske",
        "title": "Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske",
        "numbers": list(range(1, 79)),
        "date": "2025-06-09", "masthead": "Godina 30 Broj 7 Orašje, 9. lipnja 2025. godine",
        "issues": {
            "7/25": ("2025", "Narodne novine ŽP br. 7.pdf", (3, 14),
                     "bd4a0d91b1deee234ad8e35a257ba66ae2fa370619e6abd0541f58e24e536c6f"),
        },
    },
}
ARTICLE = re.compile(r"^Članak (\d+)\.?$")
RUNNING = re.compile(r" ?(?:Stranica \| \d+ NARODNE NOVINE Županije Posavske [\d. ]+ Broj \d+"
                     r"|Broj \d+ [\d. ]+ NARODNE NOVINE Županije Posavske Stranica \| \d+) ?")
PART = re.compile(r"^[IVX]+(?:\.| -) ?[A-ZČĆŽŠĐ]")
SECTION = re.compile(r"^\d\. [A-ZČĆŽŠĐ][^.;]*$")
ROW = re.compile(r"(\d{1,2}\.) ([IVX]+\. platni razred) (\D+?) (\d{1,2},\d)(?= |$)")
HEADER = "Redni broj Platni razred Čin Koeficijent "
# a line of figures the layout step cut from the item before it (agreement čl. 6 i): '22,00-' / '06,00 sati'
CUT = re.compile(r"\d-$")


def read_issue(folder: Path, number: str, issue: tuple) -> bytes:
    path = folder / "raw" / f"nn-zp-{number.replace('/', '-')}.pdf"
    if not path.exists():
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(issue[0].split("/") + [issue[1]])))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != issue[3]:
        raise SystemExit(f"{path}: not the file read in MH-1818")
    return raw


def act_lines(name: str, number: str) -> tuple[list[str], list[str]]:
    """The lines of the act (base or amending) from its title to the signature, and the hyphens kept at line ends."""
    act = ACTS[name]
    folder = ROOT / "corpus" / zp.JURISDICTION / act["slug"]
    issue = act["issues"][number]
    lines, hyphens, _ = zp.paragraph_lines(zps.pages_of(read_issue(folder, number, issue), *issue[2]), zp.WRONG)
    lines = [RUNNING.sub(" ", line).strip() for line in lines]
    if name == "agreement":
        start = lines.index("KOLEKTIVNI UGOVOR")
        end = next(i for i in range(start, len(lines)) if lines[i].startswith("Broj: "))
        return lines[start - 1:end], hyphens
    title = DECREE_TITLE.rpartition(" ")[0]     # the title of an amending decree breaks before its last word
    starts = [i for i, line in enumerate(lines) if title in line and re.fullmatch(r"UREDB[UE]|ISPRAVKA UREDBE", lines[i - 1])]
    if len(starts) != 1:
        raise SystemExit(f"{number}: the decree's title found {len(starts)} times")
    text = lines[starts[0] + 1:]
    end = next(i for i, line in enumerate(text) if line.endswith("Bosna i Hercegovina"))
    return [*text[:end], *filter(None, [text[end].removesuffix("Bosna i Hercegovina").strip()])], hyphens


def bare(text: str) -> str:
    """The text without spaces and quotation marks: an amending decree closes its quotation before the full stop (8/23)."""
    return re.sub(r"[\s„“”\"]", "", text)


def table(line: str) -> str:
    """The table of the decree's čl. 3, which the text layer runs together, one row per line."""
    rows = ROW.findall(line[len(HEADER):])
    if len(rows) != 10 or HEADER + " ".join(" ".join(r) for r in rows) != line:
        raise SystemExit(f"čl. 3: {len(rows)} rows read, or text left over")
    return "\n".join(" | ".join(r) for r in [("Redni broj", "Platni razred", "Čin", "Koeficijent"), *rows])


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = section = ""
    for line in lines:
        found = ARTICLE.match(line)
        if found:
            articles.append({"article": f"čl. {found[1]}", **({"part": part} if part else {}), **({"section": section} if section else {}),
                             "paragraphs": []})
        elif PART.match(line):
            part, section = line, ""
        elif part and articles and articles[-1].get("part") != part and line.isupper():   # the title's second line
            part += " " + line
        elif SECTION.match(line):
            section = line
        else:
            a = articles[-1]
            paragraphs = a["paragraphs"]
            if not paragraphs and "heading" not in a and re.match(r"^\(\D.*\)$", line):
                a["heading"] = line
                a["paragraphs"] = a.pop("paragraphs")
            elif line.startswith(HEADER):
                paragraphs[-1] += "\n" + table(line)
            elif paragraphs and CUT.search(paragraphs[-1]):
                paragraphs[-1] += line
            elif paragraphs and not re.match(r"^\(\d+\) ", line):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
    return articles


def build(name: str, dump: bool) -> None:
    act = ACTS[name]
    folder = ROOT / "corpus" / zp.JURISDICTION / act["slug"]
    base, *amending = act["issues"]
    lines, hyphens = act_lines(name, base)
    preamble = None
    if name == "agreement":
        preamble, lines = lines[0], lines[lines.index("I. OPĆE ODREDBE"):]
    articles = split(lines)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in act["numbers"]]:
        raise SystemExit(f"{name}: irregular sequence: {[a['article'] for a in articles]}")
    log = []
    if amending:
        texts = {n: " ".join(act_lines(name, n)[0]) for n in amending}
        edits = json.loads((HERE / "amendments" / f"{zp.JURISDICTION}-{act['slug']}.json").read_text(encoding="utf8"))
        for edit in edits:
            for words in usk.inserted(edit):
                if bare(words) not in bare(texts[edit["by"].split()[0]]):
                    raise SystemExit(f"edit {edit['by']} {edit['article']}: {words[:90]!r} not in the amending decree")
        if dump:
            print(json.dumps(texts, ensure_ascii=False, indent=1))
        log = amend.apply(articles, edits)
    if preamble:
        articles.insert(0, {"article": "preambula", "paragraphs": [preamble]})
    if dump:
        print("\n".join(json.dumps(a, ensure_ascii=False) for a in articles), "\nHYPHENS", hyphens)
        return
    meta = {
        "title": act["title"], "jurisdiction": zp.JURISDICTION, "rank": "bylaw",
        "gazette": "Narodne novine Županije Posavske " + ", ".join(act["issues"]),
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "published": {"issue": base, "date": act["date"], "source": f"the issue's masthead ('{act['masthead']}')"},
        "source_files": {n: {"folder": i[0], "name": i[1], "pages": list(i[2]), "sha256": i[3]} for n, i in act["issues"].items()},
        "notes": NOTES[name] + ([f"Edits applied ({len(log)}): " + "; ".join(log) + "."] if log else []),
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=list(ACTS))
    parser.add_argument("--dump", action="store_true", help="print the articles, write nothing")
    args = parser.parse_args()
    for name in [args.only] if args.only else ACTS:
        build(name, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
