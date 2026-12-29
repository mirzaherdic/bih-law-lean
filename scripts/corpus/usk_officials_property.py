#!/usr/bin/env python3
"""Ingests the Una-Sana law on declaring and checking the property of holders of public office and its decree (MH-2922).

  python3 scripts/corpus/usk_officials_property.py [--offline] [--only KEY] [--dump]

  * li    the law in force: the consolidated text 17/22 with 10/23 and 20/24 applied
  * li17  the consolidated text 17/22 (7/21 with 1/22) as published
  * li7   the law as published in 7/21
  * di    the decree on the Register in force: 20/22 with 15/24 applied
  * di20  the decree as published in 20/22

The issues are read and cut by cantonal_weapons_order.py (same gazette and layout). The amending acts are applied by
amend.py from amendments/<jurisdiction>-<slug>.json; every inserted text is checked to be in the amending act.
--offline uses the files in each act's raw/ folder; --dump prints the articles before the amendments.
Notes: usk_officials_property_notes.py; sources: corpus/sources/canton-unsko-sanski.md, MH-2922.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import cantonal_weapons_order as cwo  # noqa: E402
import fetch_act  # noqa: E402
import usk_officials_property_notes as notes  # noqa: E402

USK = cwo.USK
# issue: (archive id, SHA-256, day, words of the masthead)
ISSUES = {
    "7/21": (534, "e7e7e8a86ba5cad62291780a7a12682c72f2c936c308a1de819d42f4d31b4db0", "2021-02-25", "Četvrtak, 25. februar 2021. … Godina XXV - Broj 7"),
    "17/22": (581, "60724f15927f6b7f648323fc5c2cfa99d0ef77cdf87e0d9fb34372a9ccf906f0", "2022-06-02", "Četvrtak 2. juna 2022. … Godina XXVI – Broj 17"),
    "10/23": (618, "a0c641c08c2213c23048438ccf134798f48f9cfd58b51cd487a2e522e489a237", "2023-06-05", "Ponedjeljak, 5. juna 2023. … Godina XXVII – Broj 10"),
    "20/24": (658, "a7f617f68d00b668e33428c4367f7ef2eaad9e4e3626f5565ba5d7154adc49e3", "2024-07-26", "Petak, 26. jula 2024. … Godina XXVIII – Broj 20"),
    "20/22": (584, "cb953e4ccdb1363f52c5728d1cf9b6916e77cc972083cdaba2aea35bff716a71", "2022-06-22", "Srijeda 22. juna 2022. … Godina XXVI – Broj 20"),
    "15/24": (653, "cb16cb61f2aebf149b864d86d291c2d98686e9858a5c7a21bfe1f1f20a61f3c7", "2024-06-03", "Ponedjeljak, 3. juna 2024. … Godina XXVIII – Broj 15"),
}
LAW = "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu"
DECREE = ("Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca javnih "
          "funkcija u Unsko-sanskom kantonu")
LAW_SLUG = "zakon-o-prijavljivanju-i-postupku-provjere-podataka-o-imovini-nosioca-javnih-funkcija-u-unsko-sanskom-kantonu"
DECREE_SLUG = "uredba-o-uspostavljanju-i-vodjenju-registra-licnih-podataka-o-imovini-nosioca-javnih-funkcija-u-unsko-sanskom-kantonu"
LAW_17 = {"canton": USK, "issue": "17/22", "item": "759.", "start": "ZAKON O PRIJAVLJIVANJU I", "expected": 31,
          "breaks": ("-položen",)}
DECREE_20 = {"canton": USK, "issue": "20/22", "item": "918.", "start": "U R E D B U", "expected": 33,
             "continues": ("Zakona, datum prijema", "Zakona, ima tretman", "Zakona.", "2023. godine uspostaviti")}
ACTS = {
    "li": LAW_17 | {"slug": LAW_SLUG, "title": LAW, "rank": "law", "amendments": [("10/23", "430."), ("20/24", "885.")], "after": 35},
    "li17": LAW_17 | {"slug": LAW_SLUG + "-17-22", "title": LAW + " (17/22)", "rank": "law", "amendments": []},
    "li7": {"canton": USK, "issue": "7/21", "item": "239.", "start": "ZAKON O PRIJAVLJIVANJU I", "expected": 28,
            "slug": LAW_SLUG + "-7-21", "title": LAW + " (7/21)", "rank": "law", "amendments": []},
    "di": DECREE_20 | {"slug": DECREE_SLUG, "title": DECREE, "rank": "bylaw", "amendments": [("15/24", "588.")], "after": 32},
    "di20": DECREE_20 | {"slug": DECREE_SLUG + "-20-22", "title": DECREE + " (20/22)", "rank": "bylaw", "amendments": []},
}
# paragraph numbers misprinted so that the paragraph is read as a line of the one before: (article, as printed, as cited)
MISPRINTED = {"20/22": [("čl. 16", "( 4) U slučaju", "(4) U slučaju")]}
cwo.KEYS["i"] = "IMOVIN"   # the word of the title that tells the amending act from the issue's other acts
cwo.ISSUES |= {(USK, issue): cwo.usk.GAZETTE + f"do.php?form=download&id={source[0]}" for issue, source in ISSUES.items()}


def fetch(act: dict, issue: str, offline: bool) -> bytes:
    raw = cwo.raw_file(act, issue, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[issue][1]:
        raise SystemExit(f"{issue}: SHA-256 {digest}, expected {ISSUES[issue][1]}")
    return raw


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    base, issues = act["issue"], [act["issue"]] + [n for n, _ in act["amendments"]]
    articles, report = cwo.base_articles(act, fetch(act, base, offline))
    for ident, printed, cited in MISPRINTED.get(base, ()):
        paragraphs = next(a for a in articles if a["article"] == ident)["paragraphs"]
        i = next(i for i, text in enumerate(paragraphs) if "\n" + printed in text)
        before, after = paragraphs[i].split("\n" + printed)
        paragraphs[i:i + 1] = [before, cited + after]
    if dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            for i, p in enumerate(a["paragraphs"], 1):
                print(f"[{i}] {p}")
        print("JOINED", *report["joined"], sep="\n  ")
        return
    if fetch_act.count_articles(articles) != act["expected"]:
        raise SystemExit(f"{key}: {fetch_act.count_articles(articles)} articles, expected {act['expected']}")
    log = []
    if act["amendments"]:
        texts = {n: cwo.amending_text(act, key, n, item, fetch(act, n, offline)) for n, item in act["amendments"]}
        edits = json.loads((HERE / "amendments" / f"{USK}-{act['slug']}.json").read_text(encoding="utf8"))
        cwo.usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    count = fetch_act.count_articles(articles)
    problems = fetch_act.check_sequence(articles)
    if problems or count != act.get("after", act["expected"]):
        raise SystemExit(f"{key}: {count} articles; {problems[:5]}")
    first = "7/21" if act["title"].startswith(LAW) else base   # the consolidated text is not the law's first publication
    day, masthead = ISSUES[first][2:]
    gazette = [base + (" – prečišćeni tekst" if base == "17/22" else "")] + issues[1:]
    meta = {
        "title": act["title"], "jurisdiction": USK, "rank": act["rank"],
        "gazette": f"{cwo.GAZETTES[USK]} " + ", ".join(gazette),
        "source_urls": [cwo.url(USK, n) for n in issues],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": key == "li17", "articles": count,
        "published": {"issue": first, "date": day, "source": f"the issue's masthead ('{masthead}')"},
        "source_files": {n: {"name": f"unsko-sanski_{n.replace('/', '-20')}.pdf", "sha256": ISSUES[n][1]} for n in issues},
    }
    if key in notes.CONSOLIDATION:
        meta["consolidation"] = notes.CONSOLIDATION[key]
    meta["notes"] = notes.NOTES[key] + [
        "Text as extracted (scripts/corpus/usk_officials_property.py): the issue's text layer, running headers and page numbers "
        "dropped; the enacting clause, the title and the signature are left out. Lines rejoined where the layout broke a "
        f"paragraph ({len(report['joined'])}): " + "; ".join(report["joined"]) + "."
    ] + (["Edits applied: " + "; ".join(log) + "."] if log else [])
    folder = ROOT / "corpus" / USK / act["slug"]
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{USK}/{act['slug']}: {count} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendments")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
