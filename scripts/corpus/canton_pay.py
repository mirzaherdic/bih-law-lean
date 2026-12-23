#!/usr/bin/env python3
"""Ingests the pay laws of Bosansko-podrinjski kanton Goražde and Županija Posavska (MH-986) from the cantons' gazettes.

  python3 scripts/corpus/canton_pay.py [--offline] [--only bpk|zp] [--dump]

  * bpk: Zakon o plaćama i naknadama u organima vlasti Bosansko-podrinjskog kantona Goražde, 12/21 (item 960), with the
    amending laws 13/23 (item 1067) and 5/24 (item 536); whole issues from bpkg.gov.ba, read with bpk_education.py;
  * zp: Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske, 9/23, with the amending law 2/25; whole issues
    from the Government's Proton Drive share, read with zp_education.py.

The amending laws are applied by amend.py from amendments/<jurisdiction>-<slug>.json; every text an edit inserts is
checked against the amending law (squeezed). All the text layers are in the text's own script (Latin).

The layout step gives the lines; split() makes the articles: 'Član N.' / 'Članak N.' opens one, the bracketed line under it
is its title, '(1)' with a capital starts a paragraph, list items stay with their paragraph on lines of their own, and any other line
continues the line before. The division titles (TITLES) and the pay tables (TABLES, 'grade | post | coefficient', one
line per grade, the format of the Kanton 10 pay law, MH-885) are typed here and must equal the lines they replace
letter for letter once spaces, hyphens and '|' are taken out.
--dump prints the articles before the amendments and writes nothing.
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
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from canton_pay_notes import NOTES  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

HEAD = "Platni razred | Radno mjesto | Koeficijent"
ACTS = {
    "bpk": {
        "jurisdiction": edu.JURISDICTION, "gazette": edu.GAZETTE_NAME,
        "slug": "zakon-o-placama-i-naknadama-u-organima-vlasti-bosansko-podrinjskog-kantona-gorazde",
        "title": "Zakon o plaćama i naknadama u organima vlasti Bosansko-podrinjskog kantona Goražde",
        "key": "O PLAĆAMA I NAKNADAMA", "expected": 52,
        "issues": {
            "12/21": {"url": "https://www.bpkg.gov.ba/media/images/2011/07/novine-12-21_compressed.pdf",
                      "date": "2021-12-31", "masthead": "Godina XXIV–Broj 12, 31. decembar/prosinac 2021.", "pages": range(17),
                      "sha256": "c8d13ee4816700e9e19819a47ca8c037aa24068d52e2bfa505cea3d66a0885d6"},
            "13/23": {"url": "https://bpkg.gov.ba/media/images/2023/11/Broj-13.pdf",
                      "date": "2023-10-28", "masthead": "Godina XXVI–Broj 13, 28. oktobar/listopad 2023.", "pages": range(2),
                      "sha256": "a3b3479b51485f19c1c54c0707a0c22ae07d07e691b3c0c8f8c16eb00974b4d5"},
            "5/24": {"url": "https://bpkg.gov.ba/media/images/2024/05/novine-05-24.pdf",
                     "date": "2024-05-21", "masthead": "Godina XXVII–Broj 5, 21. maj/svibanj 2024.", "pages": range(2, 5),
                     "sha256": "19453b735bdc1e5d19153d13b202e489331254edf49eccfc0b8a82b68dcf8bf9"},
        },
        # each title: (field, text, lines it is printed on)
        "titles": [
            ("part", "POGLAVLJE I - OSNOVNE ODREDBE", 1),
            ("part", "POGLAVLJE II - PLAĆE I NAKNADE IZABRANIH ZVANIČNIKA, NOSILACA IZVRŠNIH FUNKCIJA I SAVJETNIKA U ORGANIMA "
                     "ZAKONODAVNE I IZVRŠNE VLASTI KANTONA, IMENOVANIH LICA I PRAVOBRANIOCA I ZAMJENIKA PRAVOBRANIOCA KANTONA", 8),
            ("section", "Odjeljak A. Plaća", 1),
            ("section", "Odjeljak B. Naknade", 1),
            ("part", "POGLAVLJE III - PLAĆE I NAKNADE DRŽAVNIH SLUŽBENIKA I NAMJEŠTENIKA", 3),
            ("section", "Odjeljak A. Osnovna plaća", 1),
            ("section", "Odjeljak B. Uvećanja osnovne plaće", 1),
            ("section", "Odjeljak C. Naknade", 1),
            ("section", "Odjeljak D. Plaće za pripravnike i naknade za lica na stručnom osposobljavanju bez zasnivanja radnog "
                        "odnosa", 1),
            ("section", "Odjeljak E. Obračun i isplata plaće", 1),
            ("part", "POGLAVLJE IV - NADZOR NAD PRIMJENOM OVOG ZAKONA", 2),
            ("part", "POGLAVLJE V - KAZNENE ODREDBE", 1),
            ("part", "POGLAVLJE VI - PRIJELAZNE I ZAVRŠNE ODREDBE", 2),
        ],
        "tables": {
            "čl. 9": [HEAD, "I | Predsjedavajući Skupštine Kantona | 7,50", "II | Zamjenici predsjedavajućeg Skupštine Kantona | 5,90",
                      "III | Predsjednici klubova parlamentarnih stranaka | 5,30", "IV | Poslanici | 4.60"],
            "čl. 10": [HEAD, "I | Premijer Kantona | 8,40", "II | Ministri u Vladi Kantona | 7,20",
                       "III | Kantonalni pravobranilac | 6,20", "IV | Zamjenik kantonalnog pravobranioca | 5,70",
                       "V | Savjetnik predsjedavajućeg Skupštine Kantona Savjetnici nosilaca izvršnih funkcija | 5,00"],
            "čl. 11": [HEAD, "I | Sekretar Skupštine Sekretar Vlade | 6,20",
                       "II | Rukovodilac samostalne uprave i samostalne upravne organizacije Rukovodilac stručne i druge "
                       "službe koju obrazuje Vlada | 5,70",
                       "III | Rukovodilac uprave i upravne organizacije koja se nalazi u sastavu organa državne službe | 5,20"],
            "čl. 20": [HEAD, "I | Sekretar organa državne službe | 6,20", "II | Pomoćnik rukovodioca organa državne službe | 5,70",
                       "III | Glavni inspektor Interni revizor | 5,20", "IV | Šef unutrašnje organizacione jedinice | 4,50",
                       "V | Inspektor | 4,30", "VI | Stručni savjetnik | 4,10", "VII | Viši stručni saradnik | 3,90",
                       "VIII | Stručni saradnik | 3,70"],
            "čl. 21": [HEAD, "I | Šef unutrašnje organizacijske jedinice (VŠS) | 3,20", "II | Viši samostalni referent (VŠS) | 3,10",
                       "III | Samostalni referent (VŠS) | 3,00", "IV | Šef unutrašnje organizacijske jedinice (SSS) | 2,80",
                       "V | Viši referent (SSS) i VKV radnik | 2,70", "VI | Referent (SSS) i KV radnik III i IV stepena | 2,60",
                       "VII | Pomoćni radnik i nekvalificirani radnik (NK radnik) | 1,85"],
        },
        "after_table": "Osnovna plaća ",
        # hyphens at line ends the issue's own words do not settle, read on the page
        "compounds": (), "divided": ("ele-mente", "samo-stalnog"),
        "spaces": {"Bosansko -podrinjskog": "Bosansko-podrinjskog", "01- 02-218/08": "01-02-218/08"},
    },
    "zp": {
        "jurisdiction": zp.JURISDICTION, "gazette": zp.GAZETTE_NAME,
        "slug": "zakon-o-placama-i-naknadama-u-tijelima-vlasti-zupanije-posavske",
        "title": "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
        "key": "o plaćama i naknadama u tijelima vlasti Županije", "expected": 50,
        "issues": {
            "9/23": {"file": "nn-zp-2023-09.pdf", "folder": "2023", "name": "Narodne novine ŽP br. 9_.pdf", "date": "2023-07-14",
                     "masthead": "14. 7. 2023. Broj 9", "pages": (2, 12),
                     "sha256": "7166f32a8a5860fe5545b357a88fa3f1a110f7c80f07d55ceecdc4bfa0f719fe"},
            "2/25": {"file": "nn-zp-2025-02.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 2.pdf", "date": "2025-02-21",
                     "masthead": "Godina 30 Broj 2 Orašje, 21. veljače 2025. godine", "pages": (1, 4),
                     "sha256": "efd8e84b21601a4508b5f03fb90a3d9bb1ee880dd988d036668552f7012c1c9f"},
        },
        "titles": [
            ("part", "I. TEMELJNE ODREDBE", 1),
            ("part", "II. TEMELJNA PLAĆA", 1),
            ("part", "III. PLAĆE I NAKNADE IZABRANIH DUŽNOSNIKA, NOSITELJA IZVRŠNIH FUNKCIJA, SAVJETNIKA, ŽUPANIJSKOG "
                     "PRAVOBRANITELJA, ZAMJENIKA ŽUPANIJSKOG PRAVOBRANITELJA. OPĆINSKIH PRAVOBRANITELJA I ZAMJENIKA OPĆINSKIH "
                     "PRAVOBRANITELJA", 7),
            ("section", "1. Plaća", 1),
            ("section", "2. Naknade", 1),
            ("part", "IV. PLAĆE I NAKNADE DRŽAVNIH SLUŽBENIKA I NAMJEŠTENIKA", 2),
            ("section", "1. Platni razredi i koeficijenti", 1),
            ("section", "2. Obračun i isplata plaće", 1),
            ("section", "3. Dodaci na plaću", 1),
            ("section", "4. Naknade", 1),
            ("part", "V. DONOŠENJE PROPISA I OPĆIH AKATA", 1),
            ("part", "VI. NADZOR NAD PRIMJENOM OVOG ZAKONA", 2),
            ("part", "VII. KAZNENE ODREDBE", 1),
            ("part", "VIII. PRIJELAZNE I ZAVRŠNE ODREDBE", 1),
        ],
        "tables": {
            "čl. 11": [HEAD, "I | Predsjednik Skupštine Predsjednik Vlade | 21,00",
                       "II | Dopredsjednik Skupštine Zamjenik predsjednika Vlade | 19,00", "III | Ministar | 18,00",
                       "IV | Županijski pravobranitelj | 14,50", "V | Općinski pravobranitelj | 14,00",
                       "VI | Savjetnik Zamjenik županijskog pravobranitelja | 12,50",
                       "VII | Zamjenik općinskog pravobranitelja | 12,00",
                       "VIII | Zastupnik koji ostvaruje pravo iz radnog odnosa u Skupštini | 10,50"],
            "čl. 21": [HEAD,
                       "I | Rukovoditelj samostalne uprave i samostalne upravne organizacije Rukovoditelj samostalne ustanove Tajnik "
                       "Vlade Županije Posavske Tajnik Ureda za zakonodavstvo Vlade Županije Posavske Tajnik Skupštine | 13,50",
                       "II | Tajnik ministarstva, Tajnik samostalne uprave i samostalne ustanove Tajnik suda Predstojnik Ureda "
                       "predsjednika Vlade Rukovoditelj Zajedničke službe Vlade Ravnatelj Ureda za razvoj, europske integracije i "
                       "borbu protiv korupcije ŽP Ravnatelj Ureda za obnovu, stambeno zbrinjavanje i raseljene osobe | 13,00",
                       "III | Rukovoditelj uprave koja se nalazi u sastavu ministarstva, Pomoćnik ministra, Rukovoditelj druge "
                       "samostalne stručne službe i drugih samostalnih tijela koja svojim propisom osniva Vlada, Predstojnik Službe "
                       "za odnose s javnošću Vlade ŽP Glavni županijski inspektor, Stručni savjetnik u sudu i tužiteljstvu | 12,50",
                       "IV | Pomoćnik rukovoditelja županijske uprave i županijske ustanove (samostalne i u sastavu ministarstva), "
                       "stručne i druge službe koju osniva Vlada, Stručni suradnik u sudu i tužiteljstvu Pomoćnik rukovoditelja "
                       "druge samostalne stručne službe i drugih samostalnih tijela koja svojim propisom osniva Vlada, | 12,00",
                       "V | Šef kabineta rukovoditelja županijskog tijela državne službe i rukovoditelj osnovne organizacijske "
                       "jedinice kojom ne rukovodi rukovodeći državni službenik | 11,50",
                       "VI | Šef unutarnje organizacijske jedinice | 11,00",
                       "VII | Županijski inspektor, Županijski interni revizor | 10,50", "VIII | Stručni savjetnik | 10,00",
                       "IX | Viši stručni suradnik | 9,50", "X | Stručni suradnik | 9,00"],
            "čl. 22": [HEAD, "I | Šef unutarnje organizacijske jedinice (VŠS) | 7,60", "II | Viši samostalni referent (VŠS) | 7,20",
                       "III | Samostalni referent (VŠS) | 6,90", "IV | Šef unutarnje organizacijske jedinice (SSS) | 6,50",
                       "V | Viši referent (SSS) i VKV radnik | 6,30", "VI | Referent (SSS) i KV radnik III i IV stepena | 5,90",
                       "VII | Pomoćni radnik i nekvalificirani radnik (NK radnik) | 5,10"],
        },
        "after_table": None, "spaces": {},
    },
}

ARTICLE = re.compile(r"^(?:Član|Članak) ?(\d+)\.$")
STARTS = re.compile(r"^(\(\d+\) [A-ZČĆŽŠĐ]|[a-z]\) |\d+\) |– )")
RUNNING = re.compile(r"^(Broj \d+ – strana \d+|\d{1,2}\. ?\S+/\S+ \d{4}\.( Broj \d+ – strana \d+)?|Godina [XVIL]+–Broj \d+|GORAŽDE"
                     r"|Akontacija za .*)$|^Broj \d+ – strana \d+ \d{1,2}\. ?\S+/\S+ \d{4}\.$")


def squeeze(text: str) -> str:
    return re.sub(r"[\s|\-–]", "", text)


def fetch(act: dict, number: str, offline: bool) -> bytes:
    issue = act["issues"][number]
    raw_folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"] / "raw"
    raw_folder.mkdir(parents=True, exist_ok=True)
    path = raw_folder / (issue.get("file") or issue["url"].rsplit("/", 1)[1])
    if "url" in issue:
        raw = usk.fetch(issue["url"], path, offline)
    else:
        if not path.exists():
            if offline:
                raise SystemExit(f"{path}: missing")
            import proton_drive
            share = proton_drive.Share(zp.SHARE)
            path.write_bytes(share.download(share.find([issue["folder"], issue["name"]])))
        raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{path}: not the file read in MH-986")
    return raw


def law_lines(name: str, number: str, offline: bool) -> tuple[list[str], dict]:
    """The lines of the law (base or amending) in its issue, from under its title to the signature block."""
    act, raw = ACTS[name], fetch(ACTS[name], number, offline)
    issue = act["issues"][number]
    if name == "zp":
        lines, hyphens, _ = zp.paragraph_lines(zps.pages_of(raw, *issue["pages"]), zp.WRONG)
        start = next(i for i, line in enumerate(lines) if line == "ZAKON" and "plaćama i" in lines[i + 1])
        end = lines.index("Bosna i Hercegovina", start)
        first = next(i for i in range(start, end) if lines[i] in ("I. TEMELJNE ODREDBE", "Članak 1."))
        if hyphens:
            raise SystemExit(f"{number}: hyphens at line ends: {hyphens}")
        return lines[first:end], {}
    edu.ISSUES[number] = (issue["url"], issue["date"], issue["masthead"], issue["sha256"])
    lines, hyphens, _ = edu.issue_lines(bpk.some_pages(raw, issue["pages"]), number)
    start = next(i for i, line in enumerate(lines) if line == "Z A K O N")
    end = next(i for i in range(start, len(lines)) if re.match(r"^Broj: ?01", lines[i]))
    first = next(i for i in range(start, end) if lines[i].startswith("POGLAVLJE") or ARTICLE.match(lines[i]))
    words, compounds = edu.vocabulary(lines, hyphens)
    body = [line for line in lines[first:end] if not RUNNING.match(line)]
    joined: list[str] = []
    for line in body:   # words divided at a column end, before the hyphens are decided
        if joined and re.search(r"[a-zčćžšđ]-$", joined[-1]) and line[:1].islower():
            joined[-1] = usk.join(joined[-1], line, hyphens)
        else:
            joined.append(line)
    body, kept, divided = edu.decide_hyphens(joined, hyphens, words, compounds,
                                             {"title": number, "compounds": act["compounds"] if number == "12/21" else (),
                                              "divided": act["divided"] if number == "12/21" else ()})
    return body, {"kept": kept, "divided": divided}


def split(act: dict, lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    pending = list(act["titles"])
    titles = {"part": "", "section": ""}
    i, state = 0, "body"
    while i < len(lines):
        line = lines[i]
        if pending and squeeze(" ".join(lines[i:i + pending[0][2]])) == squeeze(pending[0][1]):
            field, text, n = pending.pop(0)
            titles = {"part": text, "section": ""} if field == "part" else {**titles, "section": text}
            i += n
            continue
        heading = ARTICLE.match(line)
        if heading:
            articles.append({"article": f"čl. {heading[1]}", **{k: v for k, v in titles.items() if v}, "heading": "",
                             "paragraphs": []})
            state = "title"
            i += 1
            continue
        a = articles[-1]
        if state == "title":
            a["heading"] = (a["heading"] + " " + line).strip()
            if not a["heading"].startswith("("):
                raise SystemExit(f"{a['article']}: {line[:60]!r} is no title")
            if a["heading"].endswith(")"):
                state = "first"
            i += 1
            continue
        if re.match(r"^Platni razred( Radno mjesto.*)?$", line):
            rows, text = act["tables"][a["article"]], ""
            while len(text) < len(squeeze("".join(rows))):
                text += squeeze(lines[i])
                i += 1
            if text != squeeze("".join(rows)):
                raise SystemExit(f"{a['article']}: the table differs from the page:\n{text}\n{squeeze(''.join(rows))}")
            if a["paragraphs"]:
                a["paragraphs"][-1] += "\n" + "\n".join(rows)
            else:
                a["paragraphs"].append("\n".join(rows))
            state = "body"
            continue
        if state == "first" or re.match(r"^\(\d+\) [A-ZČĆŽŠĐ]", line) or (
                act["after_table"] and line.startswith(act["after_table"]) and " | " in a["paragraphs"][-1]):
            a["paragraphs"].append(line)
        elif STARTS.match(line):
            a["paragraphs"][-1] += "\n" + line
        else:
            a["paragraphs"][-1] += " " + line
        state = "body"
        i += 1
    if pending:
        raise SystemExit(f"title not found: {pending[0][1]!r}")
    for a in articles:
        a["paragraphs"] = [respace(p, act["spaces"]) for p in a["paragraphs"]]
    return articles


def respace(text: str, spaces: dict) -> str:
    for old, new in spaces.items():
        text = text.replace(old, new)
    return text


def amending_text(name: str, number: str, offline: bool) -> str:
    text = " ".join(law_lines(name, number, offline)[0])
    if number == "2/25":
        # the page end runs through grade II of the table: its last two posts stand after the coefficient, under the header
        text, n = re.subn(r"13,00 Broj 2 21\. 2\. 2025\. NARODNE NOVINE Županije Posavske Stranica \| 53 (- Ravnatelj .*?raseljene "
                          r"osobe)", r"\1 13,00", text)
        if n != 1:
            raise SystemExit("2/25: grade II of the table not found")
    return text


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    for edit in edits:
        for words in usk.inserted(edit):
            if squeeze(words) not in squeeze(texts[edit["by"].split()[0]]):
                raise SystemExit(f"edit {edit['by']} {edit['article']}: {words[:90]!r} not in the amending law")


def build(name: str, offline: bool, dump: bool) -> None:
    act = ACTS[name]
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    base, *amending = act["issues"]
    lines, report = law_lines(name, base, offline)
    articles = split(act, lines)
    if dump:
        print("\n".join(json.dumps(a, ensure_ascii=False, indent=1) for a in articles))
        print(json.dumps(report, ensure_ascii=False))
        return
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{name}: {count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    edits = json.loads((HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
    check_inserted(edits, {n: amending_text(name, n, offline) for n in amending})
    log = amend.apply(articles, edits)
    issues = act["issues"]
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": "law",
        "gazette": f"{act['gazette']} " + ", ".join(issues),
        "source_urls": [i["url"] for i in issues.values() if "url" in i] or [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": base, "date": issues[base]["date"],
                      "source": f"the issue's masthead ('{issues[base]['masthead']}')"},
        "source_files": {n: {k: i[k] for k in ("folder", "name", "sha256") if k in i} for n, i in issues.items()},
        "notes": NOTES[name] + ([
            f"Hyphens at line ends: the gazette divides words almost anywhere; {len(report['divided'])} divided words were joined, "
            "a hyphen kept as a compound's in: " + ", ".join(report["kept"]) + "."] if report else []) + [
            f"Edits applied ({len(log)}): " + "; ".join(log) + "."],
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files already in raw/")
    parser.add_argument("--only", choices=list(ACTS))
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendments, write nothing")
    args = parser.parse_args()
    for name in [args.only] if args.only else ACTS:
        build(name, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
