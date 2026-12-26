#!/usr/bin/env python3
"""Ingests the law on obligations (Zakon o obligacionim odnosima) as applied in Republika Srpska and in Brčko (MH-2320).

  python3 scripts/corpus/rs_brcko_obligations.py [--offline] [--only rs|brcko]

Both are the SFRJ law of 1978 (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89); no public body of either was found that
publishes its text. The base is the copy the FBiH law was built from (fbih_obligations.py: the Serbian Government's
Anti-Corruption Council), which includes SRJ 31/93:

- rs: RS 17/93 made the same changes as SRJ 31/93, so the copy gives the RS text. Left out are the articles RS deleted
  or worded otherwise and those in which the copies disagree. 74/04 is applied from the National Assembly's page.
- brcko: the SFRJ law without entity amendments (Supervisory Order of 4 August 2006, par. 1 and 5(a)). Left out is
  every article 31/93 reworded.

meta.json 'excerpt' names the articles left out and 'notes' the evidence. Python 3 standard library.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fbih_obligations as fbih  # noqa: E402
import labour_bylaws  # noqa: E402
import rs_brcko_obligations_notes as notes  # noqa: E402

ORDER = ("https://www.ohr.int/supervisory-order-abolishing-entity-legislation-within-brcko-district-and-declaring-the-"
         "inter-entity-boundary-line-to-be-of-no-further-legal-significance-within-the-district/")
SFRJ = "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89"
ACTS = {
    "rs": {
        "gazette": SFRJ + "; Službeni glasnik Republike Srpske 17/93, 3/96, 39/03, 74/04",
        "amendments": [{"act": "74/04", "file": "74-04.html",
                        "url": "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/zakon-o-dopunama-zakona-o-obligacionim-odnosima"}],
        "left_out": [[3, 9], [180, 180], [233, 233], [437, 438], [864, 864], [983, 983], [1099, 1103], [1105, 1105]],
        "titles": {}, "sources": [], "notes": notes.RS, "excerpt": notes.RS_EXCERPT,
    },
    "brcko": {
        "gazette": SFRJ, "amendments": [],
        "left_out": [[1, 15], [17, 22], [25, 25], [49, 49], [51, 51], [55, 55], [75, 75], [80, 80], [84, 84], [95, 95],
                     [97, 98], [103, 104], [118, 120], [140, 140], [142, 142], [144, 144], [155, 155], [170, 171],
                     [174, 174], [180, 180], [184, 184], [210, 210], [220, 220], [233, 233], [289, 289], [319, 319],
                     [371, 371], [374, 374], [395, 396], [399, 399], [452, 452], [454, 455], [540, 540], [542, 542],
                     [551, 552], [557, 557], [713, 713], [724, 724], [728, 728], [864, 864], [897, 897], [967, 967],
                     [983, 983], [1088, 1088], [1099, 1103], [1105, 1105]],
        # titles 31/93 reworded: the number alone is kept
        "titles": fbih.TITLE_LEFT_OUT | {"Deo treći - MERODAVNO PRAVO U SLUČAJU SUKOBA REPUBLIČKIH ZAKONA": "Deo treći",
                                         "VIII Opšti uslovi formularnih ugovora": "VIII"},
        "sources": [ORDER], "notes": notes.BRCKO, "excerpt": notes.BRCKO_EXCERPT,
    },
}
DELETED_RANGES = {118: 120, 119: 120}   # printed 'Čl. 118-120 (Brisano)': the words stand under the last number


def page_lines(raw: bytes) -> list[str]:
    """The Assembly's page; it prints the full stop after the closing quotation mark (ponudom''.), here put before it."""
    return [line.replace("''.", ".''") for line in labour_bylaws.text_lines({}, raw)]


def build(jurisdiction: str, offline: bool) -> None:
    law = ACTS[jurisdiction]
    act = {"slug": fbih.ACT["slug"], "jurisdiction": jurisdiction, "url": fbih.ACT["url"], "amendments": law["amendments"]}
    lines = [line.translate(fbih.GLYPHS) for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))]
    every = {int(a["article"][4:]): a for a in fbih.split(lines)}
    for number, last in DELETED_RANGES.items():
        every[number]["paragraphs"].extend(every[last]["paragraphs"])
    articles = [a for n, a in every.items() if not any(lo <= n <= hi for lo, hi in law["left_out"])]
    for a in articles:
        for title, number in law["titles"].items():
            for field in ("part", "section"):
                if title in a.get(field, ""):
                    a[field] = a[field].replace(title, number, 1)
    if every[24]["paragraphs"] != [fbih.USJ]:
        raise SystemExit("čl. 24 is not printed as expected")
    every[24]["paragraphs"] = []
    empty = [a["article"] for a in articles if not a["paragraphs"]]
    if empty != ["čl. 24"]:
        raise SystemExit(f"articles without text: {empty}")
    log = labour_bylaws.apply_amendments(act, articles, offline, page_lines) if law["amendments"] else []
    folder = labour_bylaws.folder(act)
    old = json.loads((folder / "meta.json").read_text(encoding="utf8")) if (folder / "meta.json").exists() else {}
    meta = {
        "title": fbih.ACT["title"], "jurisdiction": jurisdiction, "rank": "law", "gazette": law["gazette"],
        "source_urls": [act["url"]] + [a["url"] for a in law["amendments"]] + law["sources"],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles),
        "notes": law["notes"] + ([f"Edits (amend.py, scripts/corpus/amendments/{jurisdiction}-{act['slug']}.json; the inserted text "
                                  "was found in the amending act): " + "; ".join(log) + "."] if log else []),
        "excerpt": {"chapters": list(dict.fromkeys(a["part"] for a in articles)), "left_out": law["left_out"], "note": law["excerpt"]},
        "repealed": {"čl. 24": {"by": "Odluka Ustavnog suda Jugoslavije, Službeni list SFRJ 45/89", "footnote": fbih.USJ}},
    } | {k: old[k] for k in ("norms_partial", "validity") if k in old}
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/{jurisdiction}/{act['slug']}: {len(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for jurisdiction in [args.only] if args.only else ACTS:
        build(jurisdiction, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
