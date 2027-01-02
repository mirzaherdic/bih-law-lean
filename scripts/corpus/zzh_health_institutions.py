#!/usr/bin/env python3
"""Ingests the ŽZH laws on the public health institute and the four health centres (MH-3395).

  python3 scripts/corpus/zzh_health_institutions.py [--issues DIR] [--log]

Narodne novine Županije Zapadnohercegovačke 35/23, items 767 to 771, and the two amending laws in 2/25 (items 51 and 52), whole issues
from the Assembly's guest archive, checked by SHA-256. The lines are assembled by zzh_education_bylaws.assemble; then every printed line
of an act is looked for in its articles, spaces apart. The amending laws are applied with amend.py.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import zzh_education_bylaws as bylaws  # noqa: E402
import zzh_gazette  # noqa: E402
from zzh_social_protection import ARCHIVE, archive, cached  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
BASE, CHANGE = "35/23", "2/25"
ISSUES = {BASE: ("2023-10-20", "f15b961204ba687c6949a5236e7aeb479b6409d1abbd6a44a8a074f0cb87bb29"),
          CHANGE: ("2025-01-23", "d98286e2199ecb9c28ba5510a4a471b51ceac004883e91a0db2b9841cb78d25d")}
TITLE = "Zakon o preuzimanju prava i obveza i usklađivanju organizacije i poslovanja "
SLUG = "zakon-o-preuzimanju-prava-i-obveza-i-uskladjivanju-organizacije-i-poslovanja-"
SPACED = "k o n t i n u i r a n o p r o v o d i m j e r e"
ENDS = "Čl. 27 ends the application of {} That act is not in the corpus."
DECISION = "the decision of the Ministry of Health of the Croatian Republic of Herceg-Bosna that founded the health centre (no. 11-01-{}/94)."
# slug end: title end, item, page of the file, printed pages, number of the act, number of the amending law, notes
ACTS = {
    "zavoda-za-javno-zdravstvo-zupanije-zapadnohercegovacke": (
        "Zavoda za javno zdravstvo Županije Zapadnohercegovačke", "767", 2, "1194–1198", "1318/23", ("51", "93/25", "122"), [
            "Čl. 7 st. (2) i): the first line is letter-spaced in the gazette ('" + SPACED + "'); written 'kontinuirano provodi mjere'.",
            "Čl. 17 st. (3) starts inside a line of st. (2) in the gazette; written as a paragraph of its own.",
            ENDS.format("the decree founding the institute (7/02, 6/09, 13/14).")]),
    "doma-zdravlja-ljubuski": (
        "Doma zdravlja Ljubuški", "768", 6, "1198–1202", "1319/23", None, [
            "Printed so: 'Dom zdravlja nastavlja iz članka 1. ovog Zakona nastavlja' (čl. 5 st. (1)). 'Ministar' and 'Ministarstvo' are never defined, as they are in the other four laws (čl. 7 st. (4), čl. 9 st. (2) a)).",
            ENDS.format(DECISION.format(1120))]),
    "doma-zdravlja-siroki-brijeg": (
        "Doma zdravlja Široki Brijeg", "769", 10, "1202–1206", "1320/23", None, [
            "Printed so: 'je, sukladno …, jeSkupština' (čl. 3), 'ZDRAVLJAI' (title of chapter III), 'odredbama Zakonu' (čl. 17 st. (3)), 'ovogZakona' (čl. 28).",
            ENDS.format(DECISION.format(1122))]),
    "doma-zdravlja-grude": (
        "Doma zdravlja Grude", "770", 14, "1206–1210", "1322/23", ("52", "94/25", "122–123"), [
            "Printed so: 'jeSkupština' (čl. 3), 'ZDRAVLJAI' (title of chapter III), a '(1)' before the only paragraph of čl. 20, 'Ovi Zakon' (čl. 30).",
            ENDS.format(DECISION.format(1119))]),
    "doma-zdravlja-posusje": (
        "Doma zdravlja Posušje", "771", 18, "1210–1214", "1321/23", None, [
            "Printed so: 'SJEDIŠETE' (title of chapter II), 'ZDRAVLJAI' (title of chapter III), a parenthesis that is not closed (čl. 9 st. (2) a)), 'ovogZakona' (čl. 28), 'Ovi Zakon' (čl. 30).",
            ENDS.format(DECISION.format("935"))]),
}


def squeeze(text: str) -> str:
    return re.sub(r"\s+", "", text)


def correct(articles: list[dict]) -> None:
    """The three places where the assembled lines are not the text (see the acts' notes)."""
    for a in articles:
        out = []
        for p in a["paragraphs"]:
            p = p.replace(SPACED, "kontinuirano provodi mjere")
            p = re.sub(r"(?m)^([a-z]\)) \1 ", r"\1 ", p)   # a label drawn twice, in the margin and in the line
            out += re.split(r"(?<=\.) (?=\(\d\) [A-ZČĆŠŽĐ])", p)
        a["paragraphs"] = out


def check_lines(rows: list, articles: list[dict], slug: str) -> None:
    text = squeeze("".join(a["article"].replace("čl.", "Članak") + "." + a.get("heading", "") + "".join(a["paragraphs"]) for a in articles)
                   + "".join(sorted({a["part"] for a in articles})))
    for r in rows:
        line = re.sub(r"^([a-z]\)) \1 ", r"\1 ", r.full.replace(SPACED, "kontinuirano provodi mjere"))
        if squeeze(line) not in text:
            raise SystemExit(f"{slug}: line not in the articles: {line}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--issues", type=Path, help="folder with the issues already downloaded (zzh-YYYY-N.pdf)")
    parser.add_argument("--log", action="store_true", help="print the joins and paragraph breaks")
    args = parser.parse_args()
    read: dict[str, list] = {}
    for end, (name, item, page, printed, number, change, notes) in ACTS.items():
        slug, log = SLUG + end, []
        folder = ROOT / "corpus" / JURISDICTION / slug
        folder.mkdir(parents=True, exist_ok=True)
        issues = [BASE, CHANGE] if change else [BASE]
        for n in issues:
            k, yy = n.split("/")
            raw = cached(folder, f"zzh-20{yy}-{k}.pdf", ISSUES[n][1], args.issues, lambda y=yy, i=k: archive("20" + y, i))
            if n not in read:
                read[n] = zzh_gazette.rows(raw)
                for r in read[n]:
                    if r.bold:
                        r.text = re.sub(r"^Članka (\d+\.)$", r"Članak \1", r.text)
        rows = bylaws.cut(read[BASE], item, page)
        articles = bylaws.assemble(rows, {}, log)
        correct(articles)
        check_lines(rows, articles, slug)
        for a in articles:
            labels = [int(m[1]) for m in (re.match(r"\((\d)\)", p) for p in a["paragraphs"]) if m]
            if labels and labels != list(range(1, len(a["paragraphs"]) + 1)):
                raise SystemExit(f"{slug} {a['article']}: paragraphs {labels}")
        if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, 31)]:
            raise SystemExit(f"{slug}: {[a['article'] for a in articles]}")
        meta_notes = [f"Source: {GAZETTE} {BASE} of 20. 10. 2023, item {item}, pp. {printed}; Assembly, 11th session, 20. 10. 2023, Broj: 01-02-1-XI-{number}. "
                      "Whole issue from the Assembly's guest archive, text layer. In force 28. 10. 2023 (čl. 30, the eighth day)."]
        if change:
            edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
            amending = squeeze("".join(r.full for r in read[CHANGE] if r.page in (66, 67)))
            for e in edits:
                if squeeze(e["text"]) not in amending:
                    raise SystemExit(f"{slug}: {e['by']}: text not in {CHANGE}")
            amend.apply(articles, edits)
            meta_notes.append(f"**Not an official consolidated text**: the Zakon o izmjeni, {CHANGE} of 23. 1. 2025, item {change[0]}, pp. {change[2]} (Broj: 01-02-1-XX-{change[1]}; in force "
                              "31. 1. 2025, its čl. 2), is applied. It changes only the seat in čl. 5 st. (3) and is quoted there without a closing full stop.")
        meta_notes += ["The heading of čl. 11 is printed 'Članka 11.'.", *notes,
                       "Amendment check (MH-3395): the contents of every issue from 35/23 to 27/25 were read; "
                       + ("no other amending law." if change else "no amending law.") + " Issues of the last 365 days need a subscription."]
        meta = {
            "title": TITLE + name, "jurisdiction": JURISDICTION, "rank": "law", "gazette": f"{GAZETTE} " + ", ".join(issues),
            "source_urls": [ARCHIVE], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": len(articles),
            "published": {"issue": BASE, "date": ISSUES[BASE][0], "source": "the issue's masthead"},
            "source_files": {n: {"date": ISSUES[n][0], "pages": printed if n == BASE else change[2], "sha256": ISSUES[n][1]} for n in issues},
            "notes": meta_notes,
        }
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
        if args.log:
            print("\n".join(f"    {line}" for line in log))
    return 0


if __name__ == "__main__":
    sys.exit(main())
