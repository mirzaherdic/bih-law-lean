#!/usr/bin/env python3
"""Ingests two decrees of the Government of Županija Zapadnohercegovačka under čl. 27 st. (5) of the pay law 14/26 (MH-1900).

  python3 scripts/corpus/zzh_pay_decrees.py [--files DIR]

Gazette pages with a text layer, posted by the canton's inspection administration (uip-zzh.com, 'Legislativa'): the decree on
allowances that are not salary (16/26, item 611) and the decree on the allowance for standby (17/26, item 617). Pages are read by
zzh_gazette.rows and assembled as in zzh_labour.py: '(N)' starts a paragraph when N is the next number, a letter label an item,
every other line continues the one before.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import fetch_act  # noqa: E402
import zzh_gazette  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
BASE = "https://uip-zzh.com/Datoteke/Legislativa/"
CITED = re.compile(r"(?i)\b(stav\w*|i|od|do|točk\w*)$")
PARAGRAPH = re.compile(r"^\((\d{1,2})\)\s*(\S.*)$")
ITEM = re.compile(r"^([a-zčćđšž]\)|-)\s*\S")
AMENDMENT_CHECK = ("Amendment check (2027-01-02, MH-1900): the inspection administration lists the decree with this issue alone; "
                   "the gazette's issues of 2026 are open to subscribers only and were not read.")
ACTS = {
    "uredba-o-naknadama-koje-nemaju-karakter-place": {
        "file": "6_20261109_1123_naknade-16-26.pdf",
        "sha": "29d3cc86c24fbf53f9c140bb1caedbd7164d54d75048236ddb06b4ca927a8758",
        "title": "Uredba o naknadama koje nemaju karakter plaće", "issue": "16/26", "date": "2026-07-16", "articles": 10,
        "masthead": "the masthead of the issue's pages ('ČETVRTAK 16. SRPNJA 2026. STRANICA 1029 - BROJ 16')",
        "notes": [
            "Source: gazette pages 1029 to 1031 (item 611) with a text layer. Adopted by the Government at its 102nd session on 7. 7. 2026 (Broj: 01-887-1/26-102), in force that day and applied from 1. 6. 2026 (čl. 10). "
            "It executes čl. 12 st. (3), 18 st. (2), 27 st. (5), 34 st. (2), 35 st. (12), 36 st. (2) and 39 st. (2) of the pay law of budget users 14/26; standby has a decree of its own (17/26).",
            "Printed so: čl. 2 a) ends night work at 7,00 (the law, čl. 2 st. (1) k), at 6:00); čl. 5 st. (1) has two items 'c)'.",
        ]},
    "uredba-o-utvrdjivanju-naknade-za-pripravnost-za-rad-drzavnih-sluzbenika-i-namjestenika-u-tijelima-drzavne-sluzbe": {
        "file": "6_20261111_1229_pripravnost-17-26.pdf",
        "sha": "5b50cc6b9319c705f4f9b597cb2655e03fdf90647bb4a7ddbc1a93ff6bda7520",
        "title": "Uredba o utvrđivanju naknade za pripravnost za rad državnih službenika i namještenika u tijelima državne službe u Županiji Zapadnohercegovačkoj",
        "issue": "17/26", "date": "2026-07-27", "articles": 7,
        "masthead": "the masthead of the issue's pages ('PONEDJELJAK 27. SRPNJA 2026. STRANICA 1055 - BROJ 17')",
        "notes": [
            "Source: gazette pages 1055 and 1056 (item 617) with a text layer. Adopted by the Government at its 104th session on 22. 7. 2026 (Broj: 01-980-1/26-104), in force on the day after publication (28. 7. 2026) and applied from 1. 7. 2026 (čl. 7). "
            "It executes čl. 27 st. (5) of the pay law of budget users 14/26. The decree for the courts and the prosecutor's office (item 618, from p. 1056) is not ingested.",
            "Printed so: čl. 1 st. (2) calls the act 'ove Odluke'. Hyphens the page keeps inside words from an older line break ('dr-žavne', 'poz-van', 'poslo-va', 'službe-nika', 'raspo-ređuje') are dropped.",
        ]},
}
STRAY = {"dr-žav": "držav", "poz-van": "pozvan", "poslo-va": "poslova", "službe-nika": "službenika", "raspo-ređuje": "raspoređuje"}


def fetch(act: dict, folder: Path, given: "Path | None") -> bytes:
    path = folder / "raw" / act["file"]
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        if given:
            path.write_bytes((given / act["file"]).read_bytes())
        else:
            req = urllib.request.Request(BASE + act["file"], headers={"User-Agent": fetch_act.USER_AGENT})
            with urllib.request.urlopen(req, timeout=120) as r:
                path.write_bytes(r.read())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != act["sha"]:
        raise SystemExit(f"{path}: not the file read in MH-1900 (SHA-256)")
    return raw


def read(raw: bytes, count: int) -> list[dict]:
    rows = zzh_gazette.rows(raw)
    start = next(i for i, r in enumerate(rows) if re.match(r"^Članak 1\.?$", " ".join(r.text.split())))
    end = next(i for i in range(start, len(rows)) if rows[i].text.startswith("Bosna i Hercegovina"))
    articles: list[dict] = []
    state = "body"
    for r in rows[start:end]:
        text = " ".join(r.full.split())
        if re.search(r"NARODNE NOVINE|STRANICA\s+\d+|Ž U P A N I J E", text):
            continue
        if m := re.match(r"^Članak (\d+)\.?$", text):
            articles.append({"article": f"čl. {m[1]}", "heading": "", "lines": []})
            state = "heading"
            continue
        a = articles[-1]
        if state == "heading":
            a["heading"] = (a["heading"] + " " + text).strip()
            if text.endswith(")"):
                state = "body"
            continue
        lines = a["lines"]
        last = max((int(PARAGRAPH.match(x)[1]) for x in lines if PARAGRAPH.match(x)), default=0)
        m = PARAGRAPH.match(text)
        if not lines or (m and int(m[1]) == last + 1 and not CITED.search(lines[-1])):
            lines.append(f"({m[1]}) {m[2]}" if m else text)
        elif not m and ITEM.match(text) and not CITED.search(lines[-1]):
            lines.append("\n" + text)
        else:
            lines[-1] = zzh_gazette.join_text(lines[-1], text, (), [])
    for a in articles:
        body = "\x00".join(a.pop("lines")).replace("\x00\n", "\n")
        for old, new in STRAY.items():
            body = body.replace(old, new)
        a["paragraphs"] = body.split("\x00")
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, count + 1)]:
        raise SystemExit(f"articles: {[a['article'] for a in articles]}")
    return articles


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--files", type=Path, help="folder with the two files already downloaded")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        folder = ROOT / "corpus" / JURISDICTION / slug
        folder.mkdir(parents=True, exist_ok=True)
        articles = read(fetch(act, folder, args.files), act["articles"])
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
            "gazette": f"Narodne novine Županije Zapadnohercegovačke {act['issue']}", "source_urls": [BASE + act["file"]],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False,
            "articles": len(articles), "published": {"issue": act["issue"], "date": act["date"], "source": act["masthead"]},
            "notes": [*act["notes"], AMENDMENT_CHECK],
        }
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
