#!/usr/bin/env python3
"""Ingests the rulebooks under the research law of Tuzlanski kanton (Zakon o naučnoistraživačkom radu, 14/17; MH-1265) from
Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_research_bylaws.py [--offline] [--only SLUG]

  - entry of research organisations in the Register: 15/18 (item 801), amended by 18/22 (item 1111);
  - verification of the work of research organisations: 16/18 (item 901);
  - entry of persons in the Register of researchers: 17/18 (item 1023), amended by 20/22 (item 1144) and 4/26 (item 352);
  - Register of legal and natural persons developing technologies: 18/18 (item 1087), amended by 3/26 (item 284).

Source: the whole issues on the Assembly's site; only the pages of each act are read (`pages`, 0-based first and end). An act
runs from the line after its title to its signature; the forms (obrasci) printed after the signature are left out. The
amending rulebooks are applied by amend.py from scripts/corpus/amendments/canton-tuzlanski-<slug>.json, and every word an
edit inserts is checked to be in the amending rulebook. --offline uses the issues already in raw/.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import sbk_spatial as spatial  # noqa: E402  (some_pages)
import tk_education as tk  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

READ = "2026-12-24"
END = re.compile(r"^(B o s n a i|BOSNA I HERCEGOVINA)")

# Each issue: file on the Assembly's site, SHA-256 of the file read, date (masthead), pages of the act (first, end), words the
# line under its title starts with.
ISSUES = {
    "15/18": ("2018/Sluzbene%20novine%20TK%20br.%2015%20-%202018.pdf",
              "59a54da34305471af4adfb8d8601f65a2ebeb8e90b14aa924844d1179eacbbd5", "2018-10-19", (104, 108),
              "o uslovima i postupku upisa naučnoistaživačkih"),
    "18/22": ("2022/Slu%C5%BEbene%20novineTK%20BR.%2018-2022%20(1).pdf",
              "94ebab05557d5e58a0cf4c4c025cd4f2ac0d49efe7e736d07fa01db0ec5b3709", "2022-11-02", (126, 129),
              "o izmjenama i dopunama Pravilnika o uslovima i postupku upisa naučnoistraživačkih"),
    "16/18": ("2018/SluzbeneNovineTK%20BR.16-2018.pdf",
              "68f8f260df91b9db2a5e162a0e50e69f90b0352d0755eeae878738ba75464bac", "2018-11-29", (44, 47),
              "o načinu provjere rada"),
    "17/18": ("2018/SluzbeneNovineTK%20BR.17-2018.pdf",
              "a698bbf957b19c5959c75502eeaf66879e6bd06b4f092947da4902d5c2360f51", "2018-12-25", (42, 45),
              "o uslovima i postupku upisa lica u Registar"),
    "20/22": ("2022/Slu%C5%BEbene%20novineTK%20BR.%2020-2022.pdf",
              "ce01f72ba9a06110a3c185239ebfc846c41427cc12e7887480839c4dbf4ce8d5", "2022-11-21", (7, 10),
              "o izmjenama Pravilnika o uslovima i postupku upisa lica u Registar"),
    "4/26": ("2026/Sluzbene_novine_TK_BR_4-2026.pdf",
             "633a55214d5498baa880514407de48923e06580d006798eaf12f4ed7706bc1ca", "2026-03-23", (50, 55),
             "o izmjenama i dopunama Pravilnika o uvjetima i postupku upisa osoba"),
    "18/18": ("2018/Sluzbene%20novine%20TK%20broj%2018%20web.pdf",
              "6e08feab5a8942e5152e1221dfbf1cc5f451f3190eb0033daa95d49e692f6ec1", "2018-12-28", (92, 98),
              "o postupku upisa u Registar"),
    "3/26": ("2026/Sluzbene_novine_TK_BR_3-2026.pdf",
             "ec0710c7feca1885190fe201ef4ba1ea626a7e4eed04966b23d117b6002df7cf", "2026-02-26", (39, 42),
             "o izmjeni i dopuni Pravilnika o postupku upisa"),
}

# "fixes": lines as read, and the lines they are written as (a division title printed over several lines, a citation the layout
# broke at 'a) i' / 'b)'); "divided": words the gazette divides at a line end, joined without the hyphen.
ACTS = json.loads((HERE / "tk_research_bylaws_acts.json").read_text(encoding="utf8"))
HEADER = 785   # the running header's baseline is above it, every other line below; in 16/18 and 17/18 some stand lower
RUNNING = re.compile(r"Broj \d+ - Strana \d+")


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(tk.SITE + ISSUES[number][0], folder / "raw" / tk.raw_name(number), offline)
    if hashlib.sha256(raw).hexdigest() != ISSUES[number][1]:
        raise SystemExit(f"{number}: the file is not the one read on {READ}")
    return raw


def act_lines(number: str, folder: Path, offline: bool, act: dict) -> tuple[list[str], list[str], list[str]]:
    """The act's lines between its title and its signature, broken paragraphs rejoined; the breaks joined; the hyphens kept."""
    pages = [(bottom, top, [line for line in lines if line.y < HEADER and not RUNNING.search(line.text)])
             for bottom, top, lines in spatial.some_pages(fetch(number, folder, offline), *ISSUES[number][3])]
    lines, hyphens = usk.joined_lines(pages)
    start = next(i for i, line in enumerate(lines) if line.startswith(ISSUES[number][4]))
    end = next(i for i in range(start, len(lines)) if END.match(lines[i]))
    body, _, joined = usk.rejoin(lines[start + 1:end], hyphens)
    text = unicodedata.normalize("NFC", "\n".join(body))   # 4/26 types some 'Č' as C with a combining caron
    if number == act["issues"][0]:
        for old, new in act["fixes"] + [[word, word.replace("-", "", 1)] for word in act["divided"]]:
            if text.count(old) != 1:
                raise SystemExit(f"{number}: {old!r} found {text.count(old)} times")
            text = text.replace(old, new)
    return text.split("\n"), joined, sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})


def build(slug: str, act: dict, offline: bool) -> None:
    folder = ROOT / "corpus" / tk.JURISDICTION / slug
    first, *later = act["issues"]
    lines, joined, kept = act_lines(first, folder, offline, act)
    articles = usk.unmask(split_articles(usk.mask(lines)))
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, {check_sequence(articles)}")
    written = re.sub(r"\s", "", json.dumps(articles, ensure_ascii=False).replace("\\n", "").replace('\\"', '"'))
    for line in lines:   # nothing lost by the splitter
        if not re.fullmatch(r"Član \d+\.", line) and re.sub(r"\s", "", line) not in written:
            raise SystemExit(f"{slug}: line lost: {line!r}")
    for article in articles:   # "I. OPĆI DIO" is a division beside II, III, …, not the part that holds them
        if article.get("part", "").startswith("I. OPĆI DIO / "):
            article["part"] = article["part"].removeprefix("I. OPĆI DIO / ")
    log = []
    if later:
        edits = json.loads((HERE / "amendments" / f"{tk.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {n: " ".join(" ".join(act_lines(n, folder, offline, act)[0]).split()) for n in later})
        log = amend.apply(articles, edits)
    urls = [tk.SITE + ISSUES[n][0] for n in act["issues"]]
    meta = {
        "title": act["title"], "jurisdiction": tk.JURISDICTION, "rank": "bylaw",
        "gazette": f"{tk.GAZETTE_NAME} {', '.join(act['issues'])}",
        "published": {"issue": first, "date": ISSUES[first][2], "source": f"the masthead of the issue, {urls[0]}"},
        "source_urls": urls,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + [
            f"Source: the whole issues of {tk.GAZETTE_NAME} on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'): "
            + "; ".join(f"{n} of {ISSUES[n][2]}, SHA-256 {ISSUES[n][1]}" for n in act["issues"]) + f". Read {READ}. (MH-1265)",
            "Text as extracted (scripts/corpus/tk_research_bylaws.py): running headers dropped, the enacting clause and title above "
            "the articles, the signature and the forms after it left out. Words divided at a line end, joined: "
            + (", ".join(act["divided"]) or "none") + "; line-end hyphens kept as a compound's: " + (", ".join(kept) or "none")
            + ". Lines rejoined where the layout step broke a paragraph: " + ("; ".join(joined) or "none") + ".",
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("consolidation", "norms_partial", "validity") if key in previous})
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, ACTS[slug], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
