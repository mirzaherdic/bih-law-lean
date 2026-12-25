#!/usr/bin/env python3
"""Ingests the conclusion of the Government of Županija Posavska on the base for the salaries of the budget users' employees (MH-1842).

  python3 scripts/corpus/zp_pay_base.py

Zaključak o visini osnovice za obračun plaća uposlenika korisnika Proračuna Županije Posavske, Narodne novine ŽP 10/23, with the
conclusions 11/24, 2/25 and 4/26, which each replace the amount, applied by amend.py (edit list in amendments/). Its provisions are the points
I to III, written as 'čl. I' to 'čl. III'. Source and lines as in zp_police_pay.py: whole issues from the Government's Proton Drive share,
checked by SHA-256, wrong code points of the issue's fonts corrected.
"""
import datetime as dt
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
import zp_police_pay as pay  # noqa: E402

SLUG = "zakljucak-o-visini-osnovice-za-obracun-placa-uposlenika-korisnika-proracuna-zupanije-posavske"
TITLE = "Zaključak o visini osnovice za obračun plaća uposlenika korisnika Proračuna Županije Posavske"
# folder and name in the share, first and last page of the act (from 1), SHA-256
ISSUES = {
    "10/23": ("2023", "Narodne novine ŽP br. 10_.pdf", (40, 41), "041f1a8e5438d198b6b484c42fa668eb5b764e3ae5b1f10865ca7fee64672c04"),
    "11/24": ("2024", "Narodne novine ŽP br. 11.pdf", (15, 16), "82cfc17af4ca4d4ff87c65abbeef37e41384f801b7cdc52949079750a9a49e33"),
    "2/25": ("2025", "Narodne novine ŽP br. 2.pdf", (27, 27), "efd8e84b21601a4508b5f03fb90a3d9bb1ee880dd988d036668552f7012c1c9f"),
    "4/26": ("2026", "Narodne novine ŽP br. 4.pdf", (32, 32), "8f92bf0119faf3e9f21d819b8399dea4e8b521cfd991d268429efebe0f9415f7"),
}
POINT = re.compile(r"^(I{1,3}) ?$")


def act_lines(folder: Path, number: str) -> list[str]:
    """The lines of the conclusion, from the line after its title to the signature block."""
    raw = pay.read_issue(folder, number, ISSUES[number])
    lines, _, _ = zp.paragraph_lines(zps.pages_of(raw, *ISSUES[number][2]), zp.WRONG)
    lines = [pay.RUNNING.sub(" ", line).strip() for line in lines]
    start = next(i for i, line in enumerate(lines) if "visini osnovice za obračun plaća uposlenika" in line and "ZAKLJUČAK" in lines[i - 1])
    while not POINT.match(lines[start]):
        start += 1
    text = lines[start:]
    end = next(i for i, line in enumerate(text) if "Bosna i Hercegovina" in line)
    return [*text[:end], *filter(None, [text[end].partition("Bosna i Hercegovina")[0].strip()])]


def main() -> int:
    folder = ROOT / "corpus" / zp.JURISDICTION / SLUG
    articles: list[dict] = []
    for line in act_lines(folder, "10/23"):
        if POINT.match(line):
            articles.append({"article": f"čl. {POINT.match(line)[1]}", "paragraphs": []})
        else:   # each point has one paragraph; that of point III runs over the page
            articles[-1]["paragraphs"] = [" ".join([*articles[-1]["paragraphs"], line])]
    if [(a["article"], len(a["paragraphs"])) for a in articles] != [("čl. I", 1), ("čl. II", 1), ("čl. III", 1)]:
        raise SystemExit(f"unexpected points: {articles}")
    edits = json.loads((HERE / "amendments" / f"{zp.JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    texts = {n: " ".join(act_lines(folder, n)) for n in list(ISSUES)[1:]}
    usk.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    meta = {
        "title": TITLE, "jurisdiction": zp.JURISDICTION, "rank": "bylaw",
        "gazette": "Narodne novine Županije Posavske " + ", ".join(ISSUES),
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles),
        "published": {"issue": "10/23", "date": "2023-07-27", "source": "the issue's masthead ('Godina 28 Broj 10 Orašje, 27. srpnja 2023. godine')"},
        "source_files": {n: {"folder": i[0], "name": i[1], "pages": list(i[2]), "sha256": i[3]} for n, i in ISSUES.items()},
        "notes": NOTES + ["Edits applied: " + "; ".join(log) + "."],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} points, {len(log)} edits")
    return 0


NOTES = [
    "**Not an official consolidated text.** The conclusion of 21. 7. 2023 (17th session, Broj 01-02-424/23), Narodne novine ŽP 10/23 (27. 7. 2023), in force on adoption, "
    "applied from 1. 7. 2023: 152,00 KM. The conclusions that change the amount in point I are applied by the edit list in "
    "scripts/corpus/amendments/: 11/24 (2. 8. 2024, Broj 01-02-540/24) 160,00 KM from 1. 7. 2024; 2/25 (3. 2. 2025, Broj 01-02-75/25) 170,00 KM from "
    "1. 1. 2025; 4/26 (5. 2. 2026, Broj 01-02-78/26) 185,00 KM from 1. 1. 2026. Each enters into force on adoption. The text shows the last amount only.",
    "The bases by period: 152,00 KM from 1. 7. 2023 to 30. 6. 2024; 160,00 KM from 1. 7. to 31. 12. 2024; 170,00 KM in 2025; 185,00 KM from 1. 1. 2026.",
    "The conclusion says 'uposlenika korisnika Proračuna'; it does not name police officers. The police pay decree of the canton (11/14 …) sets its own coefficients "
    "(15 to 5,5), higher than those of the other cantons, against which a base of this size fits.",
    "A 'zaključak' of the Government is recorded with rank 'bylaw', as the schema has no rank for it. Its points I to III are written as articles.",
    "Amendment check (2026-12-25, MH-1842): the text of every issue of 2023 to 15/26 in the Government's share was searched for 'osnovic': the three conclusions, "
    "no other. Not checked: issues after 15/26.",
]

if __name__ == "__main__":
    sys.exit(main())
