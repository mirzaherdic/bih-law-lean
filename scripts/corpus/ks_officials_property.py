#!/usr/bin/env python3
"""Ingests the Kanton Sarajevo law on declaring and checking the property of holders of public office (18/19, 12/22) and the
decree on its Register (25/19, 19/22), each in both versions that applied (MH-2921).

  python3 scripts/corpus/ks_officials_property.py [--offline] [--dump law|decree]

  * 18/19 and 25/19: gazette pages with a text layer in the Latin YU font (word gaps from 0.08 em, ks_internal_affairs);
  * 12/22: text layer whose fonts map č, Č, ž, Ž, đ to ĉ, Ĉ, ţ, Ţ, Ċ;
  * 19/22: a scan without text, transcribed in scripts/corpus/transcribed/; the forms printed after 18/19 and 12/22 are
    images, transcribed there too, and are the entry 'Prilog' of the law.

Folder SLUG holds the act as amended (amend.py, scripts/corpus/amendments/), folder SLUG-18-19 or SLUG-25-19 the act as first
published. Every inserted text must stand in the amending act. --offline uses the files in the current version's raw/.
Sources: corpus/sources/canton-sarajevo--constitution-and-government.md (MH-2921).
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
import fetch_act  # noqa: E402
import ks_internal_affairs as ks  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from ks_officials_property_notes import NOTES  # noqa: E402

CANTON = "canton-sarajevo"
LETTERS = ("ĉĈţŢĊ", "čČžŽđ")
ARCHIVE = "https://web.archive.org/web/20241110{}id_/https://propisi.ks.gov.ba/sites/propisi.ks.gov.ba/files/{}.pdf"
FILES = {   # file in raw/ -> (address, SHA-256)
    "18-19-i-12-22.pdf": (
        "https://mpu.ks.gov.ba/sites/mpu.ks.gov.ba/files/2023-10/zakona_o_prijavljivanju_i_postupku_provjere_podataka_o_imovini_"
        "nosioca_javnih_funkcija_u_kantonu_sarajevo.pdf", "75115004a06798a4be5d79a49366e0fe1403267fa1563fae55cb641719789640"),
    "25-19.pdf": (ARCHIVE.format("085920", "25-19"), "6e33bf1748af46304fa432ea93c4f724cf83c6784065bcb20fab24e6f4da9109"),
    "19-22.pdf": (ARCHIVE.format("090057", "19-22_1"), "0d709ce025a1db5a03e3e76c4054e53b9c36ebea9afb016a319bc086fa375701"),
}
MASTHEAD = re.compile(r"^(Petak, 3\. maja 2019\. godine|Četvrtak, 20\. juna 2019\. godine|SARAJEVO ISSN 1512-7052)$")
# "start", "end": first line of the text and the line after it; "joins": breaks of the layout step inside a paragraph or
# word, read on the page (text before, text after); every one must be found once (or as often as given)
ACTS = {
    "law": {
        "slug": "zakon-o-prijavljivanju-i-postupku-provjere-podataka-o-imovini-nosioca-javnih-funkcija-u-kantonu-sarajevo",
        "title": "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo",
        "rank": "law", "first": "18/19", "second": "12/22", "expected": 29, "after": 32,
        "files": {"18/19": "18-19-i-12-22.pdf", "12/22": "18-19-i-12-22.pdf"}, "pages": {"18/19": (0, 6), "12/22": (6, 11)},
        "start": "POGLAVLJE I - OPĆE ODREDBE", "end": "Broj 01-02-17658/19",
        "joins": [("brisanje i blokiranje podataka) Nosilac", "brisanje i blokiranje podataka)\nNosilac"),
                  ("zaposleno/ imenovano", "zaposleno/imenovano"), ("finansij-skim", "finansijskim")],
        "published": ("2019-05-03", "the issue's masthead ('Godina XXIV – Broj 18', 'Petak, 3. maja 2019. godine')"),
        "repealed": {"čl. 26": {"by": "12/22 čl. 13", "footnote": "Član 26. se briše."}},
    },
    "decree": {
        "slug": "uredba-o-uspostavljanju-i-vodjenju-registra-licnih-podataka-o-imovini-i-postupku-provjere-imovine-nosioca-javnih-"
                "funkcija-u-kantonu-sarajevo",
        "title": "Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca javnih "
                 "funkcija u Kantonu Sarajevo",
        "rank": "bylaw", "first": "25/19", "second": "19/22", "expected": 34, "after": 34,
        "files": {"25/19": "25-19.pdf", "19/22": "19-22.pdf"}, "pages": {"25/19": (0, 4)},
        "start": "POGLAVLJE I - OSNOVNE ODREDBE", "end": "Broj 02-05-23496-3/19",
        "joins": [("15. i 17.\nZakona i dio je", "15. i 17. Zakona i dio je"), ("podrazumije-vaju", "podrazumijevaju", 2),
                  ("da-tum", "datum"), ("organ/ institucija", "organ/institucija"), ("posebno.\nTekst", "posebno. Tekst"),
                  ("br.\n2/98", "br. 2/98"), ("15. i 17.\nZakona, izvorima", "15. i 17. Zakona, izvorima"),
                  ("kopije.\nOriginal", "kopije. Original")],
        "published": ("2019-06-20", "the issue's masthead ('Godina XXIV – Broj 25', 'Četvrtak, 20. juna 2019. godine')"),
    },
}


def fetch(name: str, offline: bool, folder: Path) -> bytes:
    url, sha = FILES[name]
    raw = usk.fetch(url, folder / "raw" / name, offline)
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{name}: not the file read in MH-2921")
    return raw


def layer(raw: bytes, pages: tuple[int, int], font) -> list[str]:
    """The paragraph lines of those pages of a gazette PDF, letters put back, running headers and mastheads dropped."""
    gap = ks.SPACE_GAP if font == ks.YU else pdf_text.SPACE_GAP
    read = usk.translated(pdf_text.page_lines(raw, gap, skip_white=True)[slice(*pages)], font)
    read = [(b, t, [line for line in lines if not ks.RUNNING.match(line.text.strip())]) for b, t, lines in read]
    lines, _, _ = usk.rejoin(*usk.joined_lines(read))
    return [line for line in lines if not MASTHEAD.match(line)]


def transcription(name: str) -> list[str]:
    path = HERE / "transcribed" / f"{CANTON}-{name}.txt"
    return [line for line in path.read_text(encoding="utf8").splitlines() if line and not line.startswith(("#", "==="))]


def base_articles(act: dict, raw: bytes) -> list[dict]:
    lines = layer(raw, act["pages"][act["first"]], ks.YU)
    text = "\n".join(lines[lines.index(act["start"]):lines.index(act["end"])])
    for before, after, *times in act["joins"]:
        if text.count(before) != (times or [1])[0]:
            raise SystemExit(f"{before!r} found {text.count(before)} times")
        text = text.replace(before, after)
    lines = text.split("\n")
    articles = usk.unmask(fetch_act.split_articles(usk.mask(lines), allow_irregular=True))
    written = re.sub(r"\s", "", "".join(v if isinstance(v, str) else "".join(v) for a in articles for v in a.values()))
    for line in lines:   # nothing lost by the splitter
        if not re.fullmatch(r"Član \d+\.", line) and re.sub(r"\s", "", line) not in written:
            raise SystemExit(f"line lost: {line!r}")
    return articles


def amending_text(act: dict, raw: bytes) -> str:
    issue = act["second"]
    lines = (layer(raw, act["pages"][issue], LETTERS) if issue in act["pages"]
             else transcription(f"{act['slug']}-{issue.replace('/', '-')}"))
    return " ".join(" ".join(lines).split())


def form(act: dict, issue: str) -> dict:
    return {"article": "Prilog", "heading": "OBRAZAC PRIJAVE IMOVINE",
            "paragraphs": transcription(f"{act['slug']}-{issue.replace('/', '-')}-obrazac")}


def write(key: str, act: dict, slug: str, title: str, issues: list[str], articles: list[dict], log: list[str]) -> None:
    n, repealed = fetch_act.count_articles(articles), act.get("repealed", {}) if len(issues) > 1 else {}
    problems = [p for p in fetch_act.check_sequence(articles) if p not in {f"{a} has no text" for a in repealed}]
    if problems or n != (act["after"] if len(issues) > 1 else act["expected"]):
        raise SystemExit(f"{slug}: {n} articles; {problems[:5]}")
    names = list(dict.fromkeys(act["files"][i] for i in issues))
    date, source = act["published"]
    meta = {
        "title": title, "jurisdiction": CANTON, "rank": act["rank"],
        "gazette": f"Službene novine Kantona Sarajevo {', '.join(issues)}",
        "source_urls": [FILES[name][0] for name in names],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": n, "published": {"issue": issues[0], "date": date, "source": source},
        "source_files": {name: FILES[name][1] for name in names},
    }
    if repealed:
        meta["repealed"] = repealed
    meta["notes"] = NOTES[key][len(issues) - 1] + NOTES[key][2] + (["Edits applied: " + "; ".join(log) + "."] if log else [])
    folder = ROOT / "corpus" / CANTON / slug
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    entries = articles + ([form(act, issues[-1])] if key == "law" else [])
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in entries), encoding="utf8")
    print(f"{CANTON}/{slug}: {n} articles, {len(log)} edits")


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    slug, first, second = act["slug"], act["first"], act["second"]
    folder = ROOT / "corpus" / CANTON / slug
    raws = {name: fetch(name, offline, folder) for name in dict.fromkeys(act["files"].values())}
    articles = base_articles(act, raws[act["files"][first]])
    if dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print("\n".join(f"[{i}] {p}" for i, p in enumerate(a["paragraphs"], 1)))
        return
    write(key, act, f"{slug}-{first.replace('/', '-')}", f"{act['title']} ({first})", [first], articles, [])
    edits = json.loads((HERE / "amendments" / f"{CANTON}-{slug}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {second: amending_text(act, raws[act["files"][second]])})
    write(key, act, slug, act["title"], [first, second], articles, amend.apply(articles, edits))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--dump", choices=ACTS, help="print the articles as first published instead of writing")
    args = parser.parse_args()
    for key in [args.dump] if args.dump else ACTS:
        build(key, args.offline, bool(args.dump))
    return 0


if __name__ == "__main__":
    sys.exit(main())
