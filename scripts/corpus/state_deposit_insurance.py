#!/usr/bin/env python3
"""Ingests the state acts on deposit insurance (MH-3129): the law 32/20, the Agency's statute 48/23, its decisions on the
amount of coverage 70/22 and 75/26, and its decisions on the premium rate and the membership fee for 2027 (75/26).

  python3 scripts/corpus/state_deposit_insurance.py [--offline] [--only SLUG]     --offline: split the pages in raw/

Each from its act page of Službeni glasnik BiH on sluzbenilist.ba; the build is procurement.py's (build_act). `validity`
holds the decisions' dates (corpus/README.md, "Validity dates"). Python 3 standard library.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

AKT = "https://www.sluzbenilist.ba/page/akt/"
PDF = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=1&GodinaIzdanja=20{}"
AOD = "https://aod.ba/wp-content/uploads/"
LAW = "Zakon o osiguranju depozita u bankama Bosne i Hercegovine"
CHECKED = "read 2027-01-01, MH-3129"
RECORD = "corpus/sources/state--banking.md"
COVERAGE = "odluka-o-iznosu-pokrica-osiguranih-prikladnih-depozita"


def text_note(issue: str, result: str = "no difference") -> str:
    return ("Text: the act page of Službeni glasnik BiH on sluzbenilist.ba, which says that the act 'was not entered in Bosnian' ('Ovaj akt nije unešen na "
            "bosanskom jeziku') though the text on it is the Bosnian one. Compared line by line, whitespace, hyphens and quotation marks removed, with the text "
            f"layer of the free issue PDF ({PDF.format(*issue.split('/'))}): {result}.")


def lists_note(found: str) -> str:
    return (f"Act lists of Službeni glasnik BiH 2002–2026 (gazette_toc.py --gazette bih, by the word DEPOZIT in the title and by the Agency as issuing body, "
            f"{CHECKED}; 2026 to its 90th issue): {found}. The issues whose page lists no act are named in {RECORD}.")


def published(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": f"act list of Službeni glasnik BiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-3129)"}


def decision_validity(article: str, words: str, date: str, ends: dict, note: str) -> dict:
    return {
        "in_force": {"unknown": "the decision names only the day from which it applies, not the day it enters into force",
                     "decided_by": "neither the decision, the law 32/20 nor the statute 48/23 (čl. 20 st. 2) names a day for the Agency's decisions"},
        "applies_from": {"date": date, "evidence": "text", "article": article, "words": words},
        "ends": ends, "note": note, "issue": "MH-3129"}


UNREPEALED = {"unrepealed": f"act lists of Službeni glasnik BiH to 2026 no. 90 ({CHECKED}): no later decision on the subject; 2026 nos. 1 and 5 list no act"}
PUBLISHED_75 = published("75/26", "2026-10-09")

ACTS = [
    {
        "slug": "zakon-o-osiguranju-depozita-u-bankama-bosne-i-hercegovine", "title": LAW, "gazette": "32/20", "akt": "e31HpNPfs1A=",
        "published": published("32/20", "2020-06-09"), "end": "Broj 01,02-02-1-1027/18", "also": [AOD + "2021/10/ZOD_bos.docx"],
        "notes": [
            "Law of the Parliamentary Assembly of BiH of 14. 2. 2020. In force on the eighth day after publication (čl. 41): 17. 6. 2020. It ended the law of the same title, "
            "20/02, 18/05, 100/08, 75/09 and 58/13 (čl. 40), without a transitional rule for the bylaws made under it; that law is not in corpus/.",
            text_note("32/20") + " The Agency's own copy (aod.ba, ZOD_bos.docx) has the same words.",
            lists_note("no act amending 32/20"),
            "References and words that do not fit, kept as printed: čl. 2 tač. m and čl. 7 st. 1 leave licences to the entity agencies, and the law does not mention banks in "
            "the Brčko District; čl. 18 st. 1 'U roku od 10 dana prije stupanja na snagu odluke'; čl. 29 tač. e 'Zakonom o bankama' without saying whose law; čl. 34 st. 5 and 7 "
            "cite income 'iz st. (1) i (3)', but st. 3 is on the use of funds; 'prekšaje' (čl. 37 st. 2); čl. 37 st. 3 gives the minimum fine without 'KM'.",
        ]},
    {
        "slug": "statut-agencije-za-osiguranje-depozita-bosne-i-hercegovine", "title": "Statut Agencije za osiguranje depozita Bosne i Hercegovine", "rank": "bylaw",
        "gazette": "48/23", "akt": "1nxrJcjwco0=", "published": published("48/23", "2023-07-11"), "end": "Broj 01-1-01-1-139/3-23",
        "notes": [
            f"Adopted by the Agency's Management Board on 6. 6. 2023 under čl. 25 and čl. 29 tač. c of the {LAW} (32/20). It replaced the statute 20/02, 79/09 and 75/13 (čl. 26); "
            "the act lists show the first statute in 22/03, not in 20/02, which is the issue of the earlier law.",
            "Dates: čl. 25 st. 1 puts it in force on the day of its adoption, 6. 6. 2023, before its publication on 11. 7. 2023. No `validity` is recorded, because "
            "scripts/corpus/validity.py takes an entry into force before publication as an error.",
            text_note("48/23", "the page lacks one comma of the enacting sentence; nothing else differs"),
            lists_note("no act amending the statute 48/23"),
            "Kept as printed: the number '(3)' at the end of čl. 13 st. 2 tač. e, which is repeated before st. 3; 'odgovoran je zakonitost rada' (čl. 17 st. 1). The sub-title "
            "'Upravni odbor' above čl. 11 is the `section` of čl. 11 to 16.",
        ]},
    {
        "slug": COVERAGE, "title": "Odluka o iznosu pokrića osiguranih prikladnih depozita", "rank": "bylaw", "gazette": "75/26",
        "akt": "ohz4nh78h77hriJyxHV2g=", "published": PUBLISHED_75, "end": "Broj 01-1-01-1-262-11/26",
        "also": [AOD + "2026/10/Odluka-o-visini-iznosa-osiguranog-depozita-2026.-BOS.pdf"],
        "validity": decision_validity("čl. 3", "Ova odluka primjenjivat će se počev od 01.11.2026. godine", "2026-11-01", UNREPEALED,
                                      "Coverage of 100.000 KM from 1. 11. 2026. Before that: 70.000 KM from 1. 11. 2022 (70/22), 50.000 KM under the decision 94/13."),
        "notes": [
            f"Decision of the Agency's Management Board of 23. 9. 2026 under čl. 5 st. 2 and čl. 29 tač. l of the {LAW} (32/20). It raises the coverage from 70.000 to 100.000 KM and "
            "applies from 1. 11. 2026, when the decision 70/22 ends (čl. 3). The act 70/22 is corpus/state/" + COVERAGE + "-70-22.",
            text_note("75/26"), "The Agency's own copy (aod.ba) differs only in style ('prestaje važiti' for 'prestaje da važi', full names of the gazette).",
            lists_note("no later decision on the coverage"),
        ]},
    {
        "slug": COVERAGE + "-70-22", "title": "Odluka o iznosu pokrića osiguranih prikladnih depozita (70/22)", "rank": "bylaw", "gazette": "70/22",
        "akt": "WdjubNFUmfI=", "published": published("70/22", "2022-10-21"), "end": "Broj 01-1-01-1-286/3-22", "also": [AOD + "2022/10/odluka-70.000-BOS.pdf"],
        "validity": decision_validity(
            "čl. 3", "Ova odluka primjenjivat će se počev od 1.11.2022. godine", "2022-11-01",
            {"date": "2026-11-01", "evidence": "text", "article": "čl. 3", "words": "Ova odluka primjenjivat će se počev od 01.11.2026. godine",
             "repealed_by": {"act": "state/" + COVERAGE, "article": "čl. 3", "words": "kada prestaje da važi dosadašnja odluka Upravnog odbora broj 01-1-01-1-286/3-22",
                             "published": PUBLISHED_75}},
            "Coverage of 70.000 KM for insured events from 1. 11. 2022 to 31. 10. 2026; 1. 11. 2026 is the first day it no longer applies."),
        "notes": [
            f"Decision of the Agency's Management Board of 6. 10. 2022 under čl. 5 st. 2 and čl. 29 tač. l of the {LAW} (32/20). It raised the coverage from 50.000 to 70.000 KM from "
            "1. 11. 2022 and ended the decision of 27. 11. 2013 (94/13). NO LONGER IN FORCE: the decision 75/26 ended it on 1. 11. 2026. Kept because the amount depends on the day "
            "of the insured event (law čl. 5). The gazette number in the title is ours.",
            text_note("70/22"), lists_note("only 75/26 changes the coverage after it"),
        ]},
    {
        "slug": "odluka-o-visini-stope-premije-za-2027-godinu", "title": "Odluka o visini stope premije za 2027. godinu", "rank": "bylaw", "gazette": "75/26",
        "akt": "J8luQIohz4nh78h77i8WU=", "published": PUBLISHED_75, "end": "Broj 01-1-01-1-262-7/26",
        "also": [AOD + "2026/10/Odluka-o-visini-stope-premije-osiguranja-za-2027.-BOS.pdf"],
        "validity": decision_validity("čl. 2", "Utvrđena stopa premije osiguranja će se primjenjivati počev od 01.01.2027. godine.", "2027-01-01", UNREPEALED,
                                      "The rate is set for 2027 only (čl. 1); the decision names no end."),
        "notes": [
            f"Decision of the Agency's Management Board of 23. 9. 2026 under čl. 12 st. 6 and 7 and čl. 29 tač. k of the {LAW} (32/20): the deposit insurance premium for 2027, 0,26 % a year. "
            "A new decision is made every year; those for 2023 to 2026 are listed in " + RECORD + ".",
            text_note("75/26"), lists_note("no later decision on the premium"),
        ]},
    {
        "slug": "odluka-o-visini-clanarine-za-2027-godinu", "title": "Odluka o visini članarine za 2027. godinu", "rank": "bylaw", "gazette": "75/26",
        "akt": "dUpohz4nh78h77qg0skCs=", "published": PUBLISHED_75, "end": "Broj 01-1-1-01-1-262-9/26",
        "also": [AOD + "2026/10/Odluka-o-visini-clanarine-za-2027.-BOS-1.pdf"],
        "validity": decision_validity("čl. 4", "Utvrđena visina članarine primjenjivat će se počev od 01.01.2027. godine.", "2027-01-01", UNREPEALED,
                                      "The fee is set for 2027 only (čl. 1); the decision names no end."),
        "notes": [
            f"Decision of the Agency's Management Board of 23. 9. 2026 under čl. 34 st. 1 and 2 of the {LAW} (32/20): the membership fee of the banks for 2027, 0,02 % a year of the eligible "
            "deposits. A new decision is made every year; those for 2023 to 2026 are listed in " + RECORD + ".",
            text_note("75/26", "the page repeats an 'i' in the enacting sentence ('Bosne i i Hercegovine'); nothing else differs"),
            lists_note("no later decision on the fee"),
            "Kept as printed: 'Premet odluke' (title of čl. 1), 'tromjesječju' and 'Tromjesječja' (čl. 2). The Agency's own copy has 'kvartalno', 'kvartala' there.",
        ]},
]


def statute_section(act: dict, articles: list[dict]) -> list[str]:
    """The sub-title 'Upravni odbor' stands between čl. 10 and čl. 11, where the splitter reads it as text of čl. 10."""
    by = {a["article"]: a for a in articles}
    ten = by["čl. 10"]["paragraphs"]
    last = ten[-1].split("\n")
    if last[-1] != "Upravni odbor":
        raise SystemExit("statute: no sub-title 'Upravni odbor' after čl. 10")
    ten[-1:] = ["\n".join(last[:-1])] if last[:-1] else []
    for n in range(11, 17):
        article = by[f"čl. {n}"]
        rest = {k: article.pop(k) for k in list(article) if k not in ("article", "part")}
        article["section"] = "Upravni odbor"
        article.update(rest)
    return []


def build(spec: dict, offline: bool) -> None:
    act = {"jurisdiction": "state", "start": "Član 1.", "amendments": [], **spec}
    act["gazette"] = "Službeni glasnik BiH " + spec["gazette"]
    act["url"] = AKT + spec["akt"]
    act["also"] = [PDF.format(*spec["gazette"].split("/")), *spec.get("also", [])]
    if spec["slug"].startswith("zakon"):
        act["start"] = "POGLAVLJE I."
    if spec["slug"].startswith("statut"):
        act["start"], act["fix"] = "I. OSNOVNE ODREDBE", statute_section
    procurement.build_act(act, offline)
    if spec.get("validity"):
        path = procurement.ROOT / "corpus" / "state" / spec["slug"] / "meta.json"
        meta = json.loads(path.read_text(encoding="utf8"))
        meta["validity"] = spec["validity"]
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the pages in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="one act")
    args = parser.parse_args()
    for spec in ACTS:
        if args.only in (None, spec["slug"]):
            build(spec, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
