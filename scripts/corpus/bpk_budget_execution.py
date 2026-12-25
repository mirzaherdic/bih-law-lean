#!/usr/bin/env python3
"""Ingests the acts that set the yearly pay base of Bosansko-podrinjski kanton Goražde for 2024 to 2026 (MH-1853).

  python3 scripts/corpus/bpk_budget_execution.py [--offline] [--dump KEY]

Three laws on the execution of the budget (16/23, 1/25, 13/25 with the correction in 1/26, applied by amend.py) and the Assembly's
decision on temporary financing for the first quarter of 2025 (12/24). Whole issues from bpkg.gov.ba with a text layer, read with
bpk_education.py. The acts number no paragraph and cite them by position, so each printed paragraph is one entry ('paragraphs_by_position').
--dump prints the articles of one act and the line breaks joined, and writes nothing.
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
import bpk_civil_service as bpk  # noqa: E402
import bpk_education as edu  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

ISSUES = {
    "16/23": {"url": "https://bpkg.gov.ba/media/images/2024/01/Broj-16.pdf", "date": "2023-12-29",
              "masthead": "Godina XXVI–Broj 16, 29. decembar/prosinac 2023.",
              "sha256": "25c2b694d10434e00e4f3e3a7a0be16e7757992a9c89421efc1d5515c43e17f3"},
    "12/24": {"url": "https://bpkg.gov.ba/media/images/2025/01/Broj-12-2.pdf", "date": "2024-12-27",
              "masthead": "Godina XXVII–Broj 12, 27. decembar/prosinac 2024.",
              "sha256": "a0ca3f88bd0cb6b0469e9922f527ce66d1d74984f9f975cdbd7f3e124e00e861"},
    "1/25": {"url": "https://bpkg.gov.ba/media/images/2025/02/novine-1-25.pdf", "date": "2025-02-03",
             "masthead": "Godina XXVIII–Broj 1, 3. februar/veljača 2025.",
             "sha256": "48d3aaf3463c97b31785a9b1ecb8f4ecff9cf16278fec8d1355900abc0497909"},
    "13/25": {"url": "https://bpkg.gov.ba/media/images/2026/01/novine-13-25.pdf", "date": "2025-12-29",
              "masthead": "Godina XXVIII–Broj 13, 29. decembar/prosinac 2025.",
              "sha256": "a02116da9cbf7032258a489089c9fc64e8ce6fa844e4f41761f0c552cf1b5d18"},
    "1/26": {"url": "https://bpkg.gov.ba/media/images/2011/07/novine-1-26-6.pdf", "date": "2026-01-23",
             "masthead": "Godina XXIX–Broj 1, 23. januar/siječanj 2026.",
             "sha256": "1cdb87346465ad46e8b98bae0c7c881699af37ea51fa967b47e652c24b208632"},
}
ARTICLE = re.compile(r"^(?:Članak|Član|Члан) (\d+)\.$")
PART = re.compile(r"^[IVX]+\s?[-–]\s?[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ ,]+$")
RUNNING = re.compile(r"^(Broj|Број) \d+ [–-] (strana|стран\w+) \d+|^\d{1,2}\. \w+/\w+ \d{4}\.( (Broj|Број) \d+ [–-] (strana|стран\w+) \d+)?$"
                     r"|^(Godina|Година) [XVI]+\s?[–-]\s?(Broj|Број) \d+$|^GORAŽDE$|^Akontacija ")
LABEL = re.compile(r"^(\d{1,2}\.|[a-zа-шђјљњћџčćžšđ]\)|[-–•])\s?\S")
REFERENCE = re.compile(r"(razdjelu|раздјелу)( \d+\.)?$|\b(člank\w+|član\w*|члан\w*|stavk\w+|став\w*)( \d+\.)?$")
DATE = re.compile(r"^\d{1,2}\. (\d{1,2}\.|siječ|velja|ožuj|trav|svib|lip|srp|kolov|ruj|listop|stud|pros|јан|феб|мар|апр|ма[јр]|јун|јул|авг|сеп|окт|нов|дец)")


def fetch(slug: str, number: str, offline: bool) -> bytes:
    issue = ISSUES[number]
    raw = usk.fetch(issue["url"], ROOT / "corpus" / edu.JURISDICTION / slug / "raw" / issue["url"].rsplit("/", 1)[1], offline)
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{number}: not the file read in MH-1853")
    return raw


def continues(before: str, line: str) -> bool:
    """A line that goes on with the paragraph before it: that one ends in no stop, or the line opens in lower case or with a year."""
    if ARTICLE.match(before) or PART.match(before):
        return False
    if before.count("(") > len(re.findall(r"\)", re.sub(r"(?m)^\w\)", "", before))) or REFERENCE.search(before) or DATE.match(line):
        return True
    if re.match(r"^(\d{4}\. |\d+/\d+)", line) or (line[:1].islower() and not LABEL.match(line)):
        return True
    if LABEL.match(line) or re.search(r"\d%$|(razdjela|раздјела) \d+$", before):
        return False
    return not re.search(r"[.:;,]$", before)


def body_of(act: dict, number: str, raw: bytes) -> tuple[list[str], dict]:
    """The act's lines from its first article (or division) to its signature, one line for each paragraph or list item."""
    issue = ISSUES[number]
    edu.ISSUES[number] = (issue["url"], issue["date"], issue["masthead"], issue["sha256"])
    lines, hyphens, looked = edu.issue_lines(bpk.some_pages(raw, act["pages"]), number)
    title = next(i for i, x in enumerate(lines) if x.replace(" ", "") == act["opens"] and act["key"] in " ".join(lines[i + 1:i + 6]))
    start = next(i for i in range(title, len(lines)) if ARTICLE.match(lines[i]) or PART.match(lines[i]))
    end = next(i for i in range(start, len(lines)) if re.match(r"^(Broj|Број): ?01-", lines[i]))
    words, compounds = edu.vocabulary(lines, hyphens)
    out, joined = [], []
    for line in (x for x in lines[start:end] if not RUNNING.match(x)):
        if out and not ARTICLE.match(line) and not PART.match(line) and not ARTICLE.match(out[-1]) and continues(out[-1], line):
            joined.append(f"{out[-1][-30:]!r} / {line[:30]!r}")
            out[-1] = usk.join(out[-1], line, hyphens)
        else:
            out.append(line)
    out, kept, divided = edu.decide_hyphens(out, hyphens, words, compounds, {"title": number, "compounds": act.get("compounds", ()),
                                                                          "divided": act.get("divided", ())})
    for wrong, right in act.get("spaces", {}).items():
        if sum(x.count(wrong) for x in out) != 1:
            raise SystemExit(f"{number}: {wrong!r} not found once")
        out = [x.replace(wrong, right) for x in out]
    return out, {"joined": joined, "kept": kept, "divided": divided, "looked": looked}


TABLE = """Opis | Proračun za period 1. 1. - 31. 3. 2025. godine
I Prihodi, primici i financiranje | 12.652.327
II Rashodi i izdaci | 12.652.327
A. Prihodi, primici i financiranje
Ekonomski kod | Opis | Proračun za period 1. 1. - 31. 3. 2025. godine
710000 | Prihodi od poreza | 10.715.372
720000 | Neporezni prihodi | 1.936.909
730000 | Tekući transferi (transferi i donacije) | 0
770000 | Prihodi po temelju zaostalih obveza | 46
Ukupno: | 12.652.327
B. Rashodi i izdaci
Ekonomski kod | Opis | Proračun za period 1. 1. - 31. 3. 2025. godine
611000 | Bruto plaće i naknade plaće i Naknade troškova zaposlenih | 7.866.380
612000 | Doprinosi poslodavca i Ostali doprinosi | 829.593
613000 | Izdaci za materijal, sitan inventar i usluge | 833.513
614000 | Tekući transferi i drugi tekući rashodi | 2.882.476
616000 | Izdaci za kamate i ostale naknade | 343
821000 | Izdaci za nabavku stanih sredstava | 240.022
823000 | Izdaci za otplatu dugova | 0
Ukupno: | 12.652.327"""


def set_table(articles: list[dict]) -> None:
    """The budget table of the decision's čl. 3, typed from the page: it must equal the text layer once spaces and '|' are out."""
    a = articles[2]
    squeeze = re.compile(r"[\s|]+")
    if squeeze.sub("", "".join(a["paragraphs"][1:])) != squeeze.sub("", TABLE):
        raise SystemExit("12/24 čl. 3: the table differs from the page")
    a["paragraphs"] = [a["paragraphs"][0] + "\n" + TABLE]


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = ""
    for line in lines:
        head = ARTICLE.match(line)
        if head:
            articles.append({"article": f"čl. {head[1]}", **({"part": part} if part else {}), "paragraphs": []})
        elif PART.match(line):
            part = line
        elif line.isupper() and len(line) > 4 and not re.search(r"\d", line):
            part += " " + line      # a division title goes on in a second line
        elif LABEL.match(line) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def articles_of(key: str, offline: bool) -> tuple[list[dict], dict]:
    act = ACTS[key]
    lines, report = body_of(act, act["issue"], fetch(act["slug"], act["issue"], offline))
    articles = split(lines)
    if key == "2025q1":
        set_table(articles)
    if check_sequence(articles) or count_articles(articles) != act["count"]:
        raise SystemExit(f"{key}: {count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    return articles, report


ACTS: dict[str, dict] = {
    "2024": {"slug": "zakon-o-izvrsenju-proracuna-bosansko-podrinjskog-kantona-gorazde-za-2024-godinu", "issue": "16/23",
             "opens": "ZAKON", "key": "O IZVRŠENJU PRORAČUNA", "pages": range(30, 50), "count": 82,
             "divided": ("regulira-na", "slj-edećih", "uravnote-žiti"), "compounds": ("Financijsko-informatičkoj", "roditelj-hranitelj")},
    "2025q1": {"slug": "odluka-o-privremenom-financiranju-bosansko-podrinjskog-kantona-gorazde-za-period-od-1-1-do-31-3-2025-godine",
               "issue": "12/24", "opens": "ODLUKU", "key": "O PRIVREMENOM FINANCIRANJU", "pages": range(0, 3), "count": 5, "divided": ("dan-om",), "spaces": {"Bosansko -podrinjskog": "Bosansko-podrinjskog"}},
    "2025": {"slug": "zakon-o-izvrsenju-budzeta-bosansko-podrinjskog-kantona-gorazde-za-2025-godinu", "issue": "1/25",
             "opens": "ЗАКОН", "key": "О ИЗВРШЕЊУ БУЏЕТА", "pages": range(77, 98), "count": 83,
             "divided": ("сраз-мјерно", "струк-тура"),
             "spaces": {"мар-та": "марта", "Босанско -подрињског": "Босанско-подрињског"}},
    "2026": {"slug": "zakon-o-izvrsenju-budzeta-bosansko-podrinjskog-kantona-gorazde-za-2026-godinu", "issue": "13/25",
             "opens": "ЗАКОН", "key": "О ИЗВРШЕЊУ БУЏЕТА", "pages": range(40, 61), "count": 83,
             "divided": ("елементар-не", "кан-дидати", "про-вести"), "spaces": {"до-значаваће": "дозначаваће"}},
}


J_NAME = "Bosansko-podrinjskog kantona Goražde"
TITLES = {
    "2024": f"Zakon o izvršenju Proračuna {J_NAME} za 2024. godinu",
    "2025q1": f"Odluka o privremenom financiranju {J_NAME} za period od 1. 1. do 31. 3. 2025. godine",
    "2025": f"Zakon o izvršenju Budžeta {J_NAME} za 2025. godinu",
    "2026": f"Zakon o izvršenju Budžeta {J_NAME} za 2026. godinu",
}
GAZETTE = {"2024": "16/23", "2025q1": "12/24", "2025": "1/25", "2026": "13/25, 1/26"}
SALARY = (
    "Čl. 35 sets the base ({}) only for the persons of its first paragraph, paid under the canton's Zakon o plaćama i naknadama u organima vlasti. The police are "
    "named in its last paragraph, whose salaries follow the acts that regulate them; the police pay decree (6/22, čl. 6 st. 2) and the police "
    "collective agreement (2/26, čl. 31) take their base and point from this law.")
PRINTED = {
    "2024": [
        "Published in 16/23 (29. 12. 2023, item 1308, promulgated by the Ukaz of item 1307, Broj: 02-02-221/23; Broj: 01-02-868/23 of 28. 12. 2023); in force on the day of "
        "publication (čl. 82), for the fiscal year 2024 (čl. 4). Printed in Croatian only.",
        SALARY.format("371 KM, point 1,0, from 1. 1. to 31. 12. 2024")],
    "2025q1": [
        "Published in 12/24 (27. 12. 2024, item 1344; Broj: 01-11-727/24 of 26. 12. 2024); in force on the day of publication, applied from 1. 1. 2025 (čl. 5). "
        "Printed in Croatian only. The enacting clause names the canton's Zakon o Vladi (8/15), čl. 23, and the FBiH law on budgets, čl. 35.",
        "Čl. 4 sets the base (400,00 KM, point 1,00) for every salary paid from the canton's budget and names the police officers. It gives no last day of application. The law for 2025 (1/25), in force "
        "since 3. 2. 2025, sets 400 KM from 1. 1. 2025 for the persons under the law on salaries in the bodies of authority.",
        "The table of čl. 3 is lines of its paragraph, the cells joined by ' | '; 'Ukupno' is printed with its letters spaced."],
    "2025": [
        "Published in 1/25 (3. 2. 2025; Broj: 01-02-82/25 of 29. 1. 2025); in force on the day of publication (čl. 83), for the fiscal year 2025. Printed in Serbian (Cyrillic) only.",
        SALARY.format("400 KM, point 1,0, from 1. 1. to 31. 12. 2025")],
    "2026": [
        "Published in 13/25 (29. 12. 2025; Broj: 01-02-829/25 of 26. 12. 2025); in force on the day of publication (čl. 83), for the fiscal year 2026. Printed in Serbian (Cyrillic) only.",
        "The correction in 1/26 (23. 1. 2026, pp. 205-206, 'Ispravka štamparske greške', Broj: 01-02-36-1/26 of 22. 1. 2026, made by the person authorised to act as secretary of the Assembly at the request of the "
        "Ministry of Finance of 21. 1. 2026) is applied. It is printed in Latin letters, and its words stay so in čl. 22, 35, 56 and 80. In čl. 35 it does more than correct a misprint: it gives four paragraphs in the place of "
        "the second, with a point of 1.03 for coefficients from 2,60 to 2,90 and 1.0 for those over 2,90, where 13/25 set '450 КМ' and the point '1,0' for all. The decision of the Assembly was not seen.",
        SALARY.format("450 KM, with the points above, from 1. 1. to 31. 12. 2026")],
}
CHECK = ("Amendment check (2026-12-25, MH-1853): the text of every issue from 1/23 to 15/26 in the Government's archive, in Latin and in Cyrillic letters, was searched for laws "
         "on the execution of the budget and for the numbers later acts cite this act with: {}. Not searchable: scanned pages. Not checked: issues after 15/26.")
CHECKS = {"2024": "'16/23' only", "2025q1": "no later act amends it", "2025": "'1/25' only", "2026": "'13/25' and '13/25 i 1/26'"}
PARTIAL = ("Ingested for the base of police salaries (MH-1853): only the article on the subject of the law, the article on salaries and the last articles (conflict with other acts and "
           "entry into force) are extracted. The whole text was not read for norms.")
EDITS = HERE / "amendments" / f"{edu.JURISDICTION}-{ACTS['2026']['slug']}.json"


def correct(articles: list[dict], offline: bool) -> list[str]:
    """Applies the correction of 1/26 to the law for 2026; each edit's 'words' must stand in the correction."""
    number = "1/26"
    issue = ISSUES[number]
    edu.ISSUES[number] = (issue["url"], issue["date"], issue["masthead"], issue["sha256"])
    lines, hyphens, _ = edu.issue_lines(bpk.some_pages(fetch(ACTS["2026"]["slug"], number, offline), range(204, 206)), number)
    lines = [x for x in lines if not RUNNING.match(x)]
    start = next(i for i, x in enumerate(lines) if x.startswith("U Zakonu o izvršenju Budžeta"))
    end = next(i for i in range(start, len(lines)) if lines[i].startswith("Ovu ispravku"))
    text = re.sub(r"\s+", "", " ".join(lines[start:end])).replace("-", "")
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    for edit in edits:
        if re.sub(r"\s+", "", edit["words"]).replace("-", "") not in text:
            raise SystemExit(f"{edit['by']}: {edit['words']!r} not in the correction")
    return amend.apply(articles, [{k: v for k, v in e.items() if k != "words"} for e in edits])


def write(key: str, offline: bool) -> None:
    act = ACTS[key]
    articles, report = articles_of(key, offline)
    log = correct(articles, offline) if key == "2026" else []
    numbers = GAZETTE[key].split(", ")
    folder = ROOT / "corpus" / edu.JURISDICTION / act["slug"]
    meta = {
        "title": TITLES[key], "jurisdiction": edu.JURISDICTION, "rank": "bylaw" if key == "2025q1" else "law",
        "gazette": f"{edu.GAZETTE_NAME} {GAZETTE[key]}", "source_urls": [ISSUES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "paragraphs_by_position": True,
        "published": {"issue": act["issue"], "date": ISSUES[act["issue"]]["date"],
                      "source": f"the issue's masthead ('{ISSUES[act['issue']]['masthead']}')"},
        "source_files": {n: {"sha256": ISSUES[n]["sha256"]} for n in numbers},
        "notes": PRINTED[key] + [
            "Source: the whole issues the Government posts on bpkg.gov.ba, text layer. The title, the enacting clause and the signature are left out.",
            CHECK.format(CHECKS[key]),
            f"Lines the layout step left apart, joined ({len(report['joined'])}). Words divided at line ends and joined ({len(report['divided'])}). Hyphens kept: "
            + (", ".join(report["kept"]) or "none") + ". Latin letters read as the Cyrillic ones they look like: " + str(report["looked"]) + ".",
            *(["Edits applied: " + "; ".join(log) + "."] if log else [])],
        **({} if key == "2025q1" else {"norms_partial": PARTIAL}),
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")


def dump(key: str, offline: bool) -> None:
    articles, report = articles_of(key, offline)
    for a in articles:
        print("==", a["article"], a.get("part", ""))
        print("\n¶ ".join([""] + a["paragraphs"]).strip())
    print("JOINED", *report["joined"], sep="\n")
    print("KEPT", report["kept"], "LOOKED", report["looked"])


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files already in raw/")
    parser.add_argument("--dump", choices=ACTS, help="print one act, write nothing")
    args = parser.parse_args()
    if args.dump:
        dump(args.dump, args.offline)
        return 0
    for key in ACTS:
        write(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
