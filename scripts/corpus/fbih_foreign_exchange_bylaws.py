#!/usr/bin/env python3
"""Ingests the implementing acts of the FBiH law on foreign exchange (Zakon o deviznom poslovanju, 47/10, 35/26) in force (MH-1870).

  python3 scripts/corpus/fbih_foreign_exchange_bylaws.py [--offline] [--only SLUG]

The texts are the Federal Ministry of Finance's DOCX files ('Zakoni', section 'Zakon o deviznom poslovanju',
https://www.fmf.gov.ba/Content/Read/zakoni). Each file is checked against its SHA-256, so a changed file stops the build.
The Odluka o fizičkom prenosu gotovine is divided into points 'I.' to 'XIV.', kept as 'čl. I' to 'čl. XIV'. Every word of the source is
checked to be in the entries. Python 3 standard library only.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import legal_domains  # noqa: E402

ISSUE = "MH-1870"
OPEN = "https://www.fmf.gov.ba/Content/Open/"
READ = "gazette_toc.py --gazette fbih --from 2010 --to 2026, read 2026-12-25 up to issue 100/26"
NOT_GAZETTE = ("Text: the Federal Ministry of Finance's DOCX file (fmf.gov.ba, 'Zakoni', section 'Zakon o deviznom poslovanju'), retyped, not the "
               "gazette page. The gazette pages need a subscription and were not read.")
LISTS = (f"Act lists of Službene novine FBiH on sluzbenilist.ba ({READ}): no amending act. Issues 2012/072, 2018/090, 2019/059, 061, "
         "2022/004 and 005 were not conclusive.")


def dates(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": f"act list of Službene novine FBiH {issue} on sluzbenilist.ba (gazette_toc.py, {ISSUE})"}


ACTS = [
    {
        "slug": "uredba-o-provodjenju-pojedinih-odredbi-zakona-o-deviznom-poslovanju",
        "title": "Uredba o provođenju pojedinih odredbi Zakona o deviznom poslovanju",
        "file": "102938", "sha": "cbc6fa73eefcef5500b51b037fafc989daa8bf1f9b53d55b2beb4336736e64d3",
        "issue": "91/26", "published": dates("91/26", "2026-11-18"), "layout": {}, "articles": 41,
        "notes": [
            "Government of the Federation of BiH; by its content for the law's čl. 4 st. 4, 7 st. 10, 30 st. 4 and 38 st. 6 (the file prints no preamble). The same issue 91/26 ended the four decisions of 58/10 it "
            "replaces (payment and collection in foreign currency and cash; residents' cash dealings with non-residents; exchange offices, with 49/11; accounts abroad, with 73/22), each by a decision of its own.",
            "In force 'danom donošenja' (čl. 41), before its publication on 18. 11. 2026. The day of adoption is not in the file.",
            "Kept as printed: čl. 1 tač. b names the Ministry twice in the same words; čl. 40 st. 1 speaks of approvals 'iz člana 4.', where the approval is in čl. 6 (čl. 40 st. 2 cites čl. 6); čl. 29 'otkupa i stranog gotovog novca'.",
        ],
    },
    {
        "slug": "pravilnik-o-postupku-otvaranja-i-vodjenja-deviznih-racuna-i-deviznih-stednih-uloga-rezidenata-u-banci",
        "title": "Pravilnik o postupku otvaranja i vođenja deviznih računa i deviznih štednih uloga rezidenata u banci",
        "file": "101074", "sha": "d7877b79b8528058e4e31c3c41200d80f34d7392ddcb58f92e1b17d8630feef4",
        "issue": "56/10", "published": dates("56/10", "2010-09-06"), "layout": {"line_paragraphs": True}, "articles": 15, "position": True,
        "replace": [("pohra-njeno", "pohranjeno")],
        "notes": [
            "Federal Ministry of Finance; law čl. 34. In force on the day after publication (čl. 15).",
            "Paragraphs are printed without numbers and cited by position.",
            "Kept as printed: čl. 14 st. 1 and 2 'ove odluke' beside 'ovog Pravilnika'; čl. 8 st. 2 'iz stava 1. ovog Pravilnika'.",
        ],
    },
    {
        "slug": "pravilnik-o-uslovima-i-nacinu-otvaranja-vodjenja-i-zatvaranja-racuna-nerezidenata-u-banci",
        "title": "Pravilnik o uslovima i načinu otvaranja, vođenja i zatvaranja računa nerezidenata u banci",
        "file": "101075", "sha": "000337642967bd617f8b83ed8a1fda9c3c14834cf5378e798c08378ece37a5d5",
        "issue": "56/10", "published": dates("56/10", "2010-09-06"), "layout": {"line_paragraphs": True}, "articles": 18, "position": True,
        "notes": [
            "Federal Ministry of Finance; law čl. 34. In force on the day after publication (čl. 18). It repealed the Pravilnik o uslovima otvaranja računa stranih lica 8/01 (čl. 17), not ingested.",
            "Paragraphs are printed without numbers and cited by position.",
            "Kept as printed: čl. 16 'u smislu Pravilnika iz stava 1. ovog člana', though the article has one paragraph and names no other rulebook; čl. 15 st. 1 'iz ove odluke'.",
        ],
    },
    {
        "slug": "pravilnik-o-izvjestavanju-o-kreditnim-poslovima-s-inostranstvom",
        "title": "Pravilnik o izvještavanju o kreditnim poslovima s inostranstvom",
        "file": "102939", "sha": "764cd7f59207761e15524d013115f6144db0fc67a9e7dc1983261004c6a507f1",
        "issue": "92/26", "published": dates("92/26", "2026-11-20"), "layout": {}, "articles": 16,
        "notes": [
            "Federal Ministry of Finance; law čl. 25 st. 3. In force on the eighth day after publication, applied from 1. 1. 2027 (čl. 16). From that day it ends the Pravilnik o načinu, rokovima i "
            "obrascima izvještavanja o kreditnim poslovima s inostranstvom 79/10, 47/20, 82/21 (čl. 15), not ingested.",
            "Not ingested: the Prilog (forms KP 1 to KP 5 with instructions), which is not in the file.",
        ],
        "validity": {
            "in_force": {"date": "2026-11-28", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 16",
                         "words": "Ovaj pravilnik stupa na snagu osmog dana od dana objavljivanja u"},
            "applies_from": {"date": "2027-01-01", "evidence": "text", "article": "čl. 16", "words": "a primjenjuje se od 1. januara 2027. godine"},
            "ends": {"unrepealed": f"act lists of Službene novine FBiH ({READ}): no repealing act"},
            "issue": ISSUE,
        },
    },
    {
        "slug": "odluka-o-fizickom-prenosu-gotovine",
        "title": "Odluka o fizičkom prenosu gotovine",
        "file": "102946", "sha": "dd54b7bd46be069560d2d27d26f96e08cf460790eaf6e4ba24ac96267c4b4867",
        "issue": "92/26", "published": dates("92/26", "2026-11-20"), "points": True, "articles": 14,
        "replace": [("novča-nica", "novčanica")],
        "notes": [
            "Government of the Federation of BiH; by its content for the law's čl. 28, 43, 44, 45 and 53 (the file prints no preamble). In force on the day after publication (point XIV). It ended the decision of the same title 100/25 (point XIII), not ingested.",
            "Divided into points 'I.' to 'XIV.', cited 'tačka III. ove odluke'; kept as 'čl. I' to 'čl. XIV'.",
            "Not ingested: the forms for declaring cash with their instructions (the Prilog; the Ministry's file https://www.fmf.gov.ba/Content/Open/102947).",
            "Point II st. 1 tač. b writes 'prenos', the law (čl. 2 tač. 21) 'prijenos': kept.",
        ],
    },
]


def split_points(lines: list[str]) -> list[dict]:
    """Points 'I.' … 'XIV.', each with paragraphs '(1)' …; other lines are list items of the paragraph above."""
    out: list[dict] = []
    for line in lines:
        if re.fullmatch(r"[IVX]+\.", line) and fetch_act.roman(line[:-1]) == len(out) + 1:
            out.append({"article": f"čl. {line[:-1]}", "paragraphs": []})
        elif not out[-1]["paragraphs"] or re.match(r"\(\d+\) ", line):
            out[-1]["paragraphs"].append(line)
        else:
            out[-1]["paragraphs"][-1] += "\n" + line
    return out


def squeeze(text: str) -> str:
    return re.sub(r"\s+", "", text)


def build(act: dict, offline: bool) -> None:
    folder = fetch_act.ROOT / "corpus" / "fbih" / act["slug"]
    path = folder / "raw" / f"{act['file']}.docx"
    raw = path.read_bytes() if offline else fetch_act.download(OPEN + act["file"])[0]
    if hashlib.sha256(raw).hexdigest() != act["sha"]:
        raise SystemExit(f"{act['slug']}: the file changed (SHA-256 {hashlib.sha256(raw).hexdigest()}); read it again")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    lines = [re.sub(r"\s+", " ", line).strip() for line in fetch_act.docx_lines(raw)]
    lines = [line for line in lines if line]
    notes = [NOT_GAZETTE, LISTS, *act["notes"]]
    for old, new in act.get("replace", []):
        if sum(line.count(old) for line in lines) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} is not there once")
        lines = [line.replace(old, new) for line in lines]
        notes.append(f"Hyphen of a line end removed: '{old}' read '{new}'.")
    first = "I." if act.get("points") else "Član 1."
    start = lines.index(first)
    if not act.get("points") and lines[start - 1].startswith("DIO "):
        start -= 1
    lines = lines[start:]
    articles = split_points(lines) if act.get("points") else fetch_act.split_articles(lines, **act["layout"])
    problems = [] if act.get("points") else fetch_act.check_sequence(articles)
    if problems or len(articles) != act["articles"]:
        raise SystemExit(f"{act['slug']}: {len(articles)} articles, {problems}")
    # Every line of the source is in the entries: a paragraph line, a heading or a division title.
    kept = squeeze("".join(a.get("part", "") + a.get("section", "") + a.get("heading", "") + "".join(a["paragraphs"]) for a in articles))
    lost = [line for line in lines if squeeze(line) not in kept and not re.fullmatch(r"Član \d+\.|[IVX]+\.", line)]
    if lost:
        raise SystemExit(f"{act['slug']}: lines lost: {lost}")
    meta = {
        "title": act["title"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": f"Službene novine Federacije BiH {act['issue']}",
        "source_urls": [OPEN + act["file"]], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles), "notes": notes, "published": act["published"],
    }
    if act.get("position"):
        meta["paragraphs_by_position"] = True
    if act.get("validity"):
        meta["validity"] = act["validity"]
    old = folder / "meta.json"
    if old.exists():
        before = json.loads(old.read_text(encoding="utf8"))
        if before.get("norms_partial"):
            meta["norms_partial"] = before["norms_partial"]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    if not (folder / "domains.json").exists():
        legal_domains.write_domains(folder, ["Banking and anti-money laundering"], ISSUE)
    print(f"corpus/fbih/{act['slug']}: {len(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS])
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
