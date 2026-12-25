#!/usr/bin/env python3
"""Ingests the state rulebook on collecting data on cases of discrimination, Službeni glasnik BiH 51/23 (MH-1791).

  python3 scripts/corpus/state_discrimination_data.py [--offline]        --offline: use the originals in raw/

The articles come from the act page of sluzbenilist.ba, each line found in the free PDF of the issue (REPAIRS: where the PDF is
followed). Forms 1 and 2 are images on the act page, transcribed in scripts/corpus/transcribed/. The functions are those of
state_travel_document_rules.py. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402

SLUG = "pravilnik-o-nacinu-prikupljanja-podataka-o-predmetima-diskriminacije-u-bosni-i-hercegovini"
AKT = "tXBohz4nh78h77fNwWnJU="
FORMS = "state-pravilnik-o-nacinu-prikupljanja-podataka-o-predmetima-diskriminacije-51-23-obrasci.txt"
REPAIRS = [("broj:01-02-979/2013 Februar 2013.godine", "broj: 01-02-979/2013 februar 2013. godine")]   # čl. 16
NOTES = [
    "Bylaw of the Minister for Human Rights and Refugees of BiH under čl. 8 st. 6 of the Zakon o zabrani diskriminacije (59/09, 66/16; "
    "corpus/state/zakon-o-zabrani-diskriminacije), signed 30. 6. 2023, Broj 01-02-2-1212-1/23. čl. 17: it enters into force '60 dana od dana "
    "objavljivanja' (21. 7. 2023), so about 19. 9. 2023. čl. 16 repeals the rulebook of the same title of 2013 (27/13), which is not in corpus/.",
    "Text: the act page of sluzbenilist.ba (Bosnian edition; the page carries a hidden note 'Ovaj akt nije unešen na bosanskom jeziku'), every line "
    "found in the free PDF of the issue, dashes, quotation marks and spaces apart; in čl. 16 the PDF is followed ('februar 2013. godine').",
    "Forms 1 and 2 (čl. 2 tač. b and c, čl. 9) are images on the act page, transcribed by hand as the entries 'Obrazac 1' and 'Obrazac 2'.",
    "Kept as printed: 'prikupljenje podatke' (čl. 4 st. 1), 'u vezi sa utvrđivanje' (čl. 4 st. 4), 'prava i slobodu' (čl. 7 tač. 7), a comma at "
    "the end of čl. 7 tač. 4 and 7, tač. 9 without a colon; 'prilkom' (form 1), 'SKETORU', 'INCIJATIVA', 'POTUPKA' (form 2). Form 1 has the age "
    "groups '51 - 65' and '65 i stariji', where čl. 7 tač. 2 and form 2 have 51-64.",
    "čl. 6 cites the Zakon o zaštiti ličnih podataka 49/06, since replaced by 12/25 (corpus/state/zakon-o-zastiti-licnih-podataka).",
    "Amendments: the act lists of Službeni glasnik BiH 2023–2026 (gazette_toc.py --gazette bih --match DISKRIMINACIJ, read 2026-12-25 in MH-1788) "
    "show no act that amends or repeals it. Issues not conclusive: 2023: 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
]


def act_lines(folder: Path, offline: bool) -> list[str]:
    lines = rules.page_lines(rules.raw(folder, "akt-51-23.html", rules.AKT + AKT, offline))
    for old, new in REPAIRS:
        if sum(line.count(old) for line in lines) != 1:
            raise SystemExit(f"repair does not fit: {old!r}")
        lines = [line.replace(old, new) for line in lines]
    pdf = rules.printed(rules.raw(folder, "51-23.pdf", rules.issue_url("51/23"), offline)).replace("—", "")
    missing = [line for line in lines if rules.squeeze(line).replace("—", "") not in pdf]
    if missing:
        raise SystemExit(f"not in the issue's PDF: {missing}")
    return lines


def forms() -> list[dict]:
    """The printed forms as entries after the articles: one paragraph per line of the transcription (its head says how)."""
    out: list[dict] = []
    for line in (HERE / "transcribed" / FORMS).read_text(encoding="utf8").splitlines():
        if line.startswith("=== "):
            entry, _, heading = line[4:].partition(": ")
            out.append({"article": entry, "heading": heading, "paragraphs": []})
        elif not line.startswith(("#", "--- ")):
            out[-1]["paragraphs"].append(line)
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    offline = parser.parse_args().offline
    folder = fetch_act.ROOT / "corpus" / "state" / SLUG
    articles = rules.split(act_lines(folder, offline))
    if len(articles) != 17:
        raise SystemExit(f"{len(articles)} articles, expected 17")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": "Pravilnik o načinu prikupljanja podataka o predmetima diskriminacije u Bosni i Hercegovini",
        "jurisdiction": "state", "rank": "bylaw", "gazette": "Službeni glasnik BiH 51/23",
        "source_urls": [rules.AKT + AKT, rules.issue_url("51/23")],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": "51/23", "date": "2023-07-21",
                      "source": "the act list of the issue on sluzbenilist.ba ('broj 51/23 [21.7.2023.]')"},
        "notes": NOTES,
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles + forms():
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{SLUG}: {meta['articles']} articles, {len(forms())} forms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
