#!/usr/bin/env python3
"""Ingests three acts of Tuzlanski kanton (MH-2923) from Službene novine Tuzlanskog kantona, each as published.

  python3 scripts/corpus/tk_officials_property.py [--offline]

  * Zakon o prijavljivanju, porijeklu i kontroli imovine izabranih dužnosnika, nosilaca izvršnih funkcija i savjetnika,
    22/21 (item 1131), with the form printed after its signature (čl. 20 st. (2): part of the law), the entry "Obrazac";
  * Uredba o sadržaju i načinu vođenja registra podataka o nositeljima javnih funkcija i imovini, 7/22 (item 346);
  * Uredba o osiguranju i provođenju odgovarajuće tehničke i fizičke zaštite u osnovnim i srednjim školama, 15/23 (item 843).

No amending act was found to 14/26, so there is no edit list. The issues are read as tk_education.py reads them (MH-166).
The form's boxes are drawn, so its lines are listed here (FORM) and compared word for word with the text layer.
--offline uses the issues already in the acts' raw/ folders.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_civil_service  # noqa: E402
import tk_education as tk  # noqa: E402
from fetch_act import count_articles  # noqa: E402

usk = tk.usk
SEARCHED = "2026-12-29"
FORM_TITLE = "OBRAZAC PRIJAVE IMOVINE I POKLONA"
FORM_END = "__________________"
FORM = [
    "Svrha podnošenja | Datum podnošenja",
    "1. PODACI O NOSIOCU FUNKCIJE", "Ime", "Prezime", "JMB", "Naziv javne funkcije",
    "2. PODACI O BLISKOM SRODNIKU", "Ime", "Prezime", "JMB", "Srodstvo",
    "3. PODACI O INSTITUCIJI/ORGANU", "Naziv organa", "Adresa", "Datum imenovanja/razrješenja",
    "4. PODACI O NEPOKRETNOJ IMOVINI", "Vrsta", "Površina", "Općina, grad i država gdje se nalazi", "Porijeklo",
    "Pretpostavljena vrijednost (KM)", "Nabavna vrijednost (KM)", "Vlasništvo", "Suvlasništvo (%)",
    "Vrsta sredstava kojima je imovina kupljena", "Izvor sredstava kojima je imovina kupljena",
    "5. PODACI O POKRETNOJ IMOVINI", "Vrsta", "Godina proizvodnje", "Godina kupnje", "Pretpostavljena vrijednost (KM)",
    "Nabavna vrijednost (KM)", "Vlasništvo",
    "6. PODACI O PRIHODIMA OD FINANSIJSKOG KAPITALA I AUTORSKIH PRAVA",
    "Vrijednosni papiri i drugo | Pravno lice | Država | Iznos",
    "Dionice", "Štednja", "Vlasnički udio u pravnom licu", "Depozit", "Dividenda", "Obveznice", "Autorsko pravo", "Patent",
    "Drugi oblici intelektualnog vlasništva",
    "7. PODACI O FINANSIJSKIM OBAVEZAMA", "Vrsta obaveze", "Naziv povjerioca", "Iznos obaveze",
    "Sjedište povjerioca (država)",
    "8. ČLANSTVO U UPRAVNIM I NADZORNIM ODBORIMA", "Institucija/organ", "Naziv funkcije",
    "Naknada | DA | Iznos (KM) | NE",
    "9. POKLONI", "Vrsta poklona", "Pretpostavljena vrijednost (KM)", "Poklonodavac", "Datum primanja poklona",
    "10. PROTOKOLARNI POKLONI", "Vrsta poklona", "Pretpostavljena vrijednost (KM)", "Poklonodavac",
    "Datum primanja poklona",
    "11. GODIŠNJI PRIHODI", "Ukupan prihod", "Izvor prihoda",
    "Pod punom moralnom, krivičnom i građanskom odgovornošću potvrđujem istinitost podataka u prijavi, potvrđujem da ni "
    "jedan dio imovine nije izostavljen iz prijave, te sam saglasan/saglasna da Ured pribavlja i obrađuje lične podatke u "
    "svrhu provjere tačnosti, odnosno istinitosti navoda sadržanih u prijavi. Takođe sam saglasan/saglasna sa zahtjevom "
    "Ureda za dostavu podataka svim nadležnim institucijama kao i pravnim i fizičkim licima koji raspolažu podacima "
    "relevantnim za provjere utvrđene odredbama ovog zakona",
    "Potpis podnosioca ___",
]

EVIDENCE = "One gazette issue, no amendment"
CHECK = (
    f"Amendment check ({SEARCHED}, MH-2923): the Assembly's chronological registers 2021 to 2025 list the act and none that "
    "amends, corrects, interprets or annuls it; the text of every issue from 22/21 to 14/26 was searched for its title "
    "in the Bosnian and Croatian wording, in Latin and Cyrillic, with line breaks ignored. 15/26 to 20/26 return 404 and the "
    "site's list ends at 14/26 (14. 10. 2026): later issues were not read. ")

ACTS = {
    "zakon-o-prijavljivanju-porijeklu-i-kontroli-imovine-izabranih-duznosnika-nosilaca-izvrsnih-funkcija-i-savjetnika-u-tuzlanskom-kantonu": {
        "title": "Zakon o prijavljivanju, porijeklu i kontroli imovine izabranih dužnosnika, nosilaca izvršnih funkcija i "
                 "savjetnika u Tuzlanskom kantonu",
        "rank": "law", "issue": "22/21", "item": "1131", "page": 2765, "expected": 30, "date": "2021-12-28",
        "file": "2021/SluzbenenovineTKbroj22-2021.pdf",
        "sha256": "360c06d858608742f1e76afb77d488c29b185c7ed5d65f2308a151432d096c23",
        "masthead": "GODINA 28 • TUZLA, UTORAK, 28. DECEMBAR 2021. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 22",
        "title_lines": ["Z A K O N", "O PRIJAVLJIVANJU, PORIJEKLU I KONTROLI", "IMOVINE IZABRANIH DUŽNOSNIKA, NOSILACA",
                        "IZVRŠNIH FUNKCIJA I SAVJETNIKA U", "TUZLANSKOM KANTONU"],
        "end": "B o s n a",
        "rejoin": [("shodno članovima", "10. i 20. ovog zakona")],
        "form": True,
        "by": "Assembly of Tuzlanski kanton", "by_bs": "Skupština Tuzlanskog kantona",
        "notes": [
            EVIDENCE + ": Službene novine Tuzlanskog kantona 22/21 (28. 12. 2021, Bosnian edition), item 1131, p. 2765, adopted by "
            "the Assembly on 22. 12. 2021 (Broj: 01-02-372-15/21) on the ground of čl. 24 st. 1 tač. c) of the cantonal Constitution. "
            "The issue's contents page prints the title in the Croatian wording ('nositelja izvršnih funkcija').",
            "Entry into force: the eighth day from publication (čl. 30), so 5. 1. 2022, the day of publication not counted. Officials in "
            "office on that day declare their property within 60 days (čl. 29).",
            "The form after the signature (pp. 2771–2773) is part of the law (čl. 20 st. (2)): the entry 'Obrazac', one paragraph "
            "per printed heading, field or row, the cells of a row joined by ' | '; the boxes to fill in are drawn and are left out.",
            "Kept as printed: čl. 9 st. (5) tač. b) cites 'stava (6) tačka a) ovog člana' for the property counted at the "
            "start, which is st. (5) tač. a); čl. 4 tač. e) and g) cite 'stava (1)' of an article whose only paragraph has no "
            "number; čl. 10 st. (1) tač. i) 'tržišna vrijednosti'; čl. 20 st. (1) tač. b) 'za koje podnose', tač. h) 'podake'; čl. 25 "
            "'zasposlenika' (title); čl. 27 'infomacije'; čl. 24 st. (1) tač. g) has no comma after the amount.",
        ],
        "check": "The Government's work programmes of 2025 (5/25) and 2026 (2/26) plan a law amending this one; none was published.",
    },
    "uredba-o-sadrzaju-i-nacinu-vodjenja-registra-podataka-o-nositeljima-javnih-funkcija-i-imovini-u-tuzlanskom-kantonu": {
        "title": "Uredba o sadržaju i načinu vođenja registra podataka o nositeljima javnih funkcija i imovini u Tuzlanskom kantonu",
        # the layout step gives no line of its own to the item number 346: the act is found by its enacting clause
        "rank": "bylaw", "issue": "7/22", "item": "Na temelju članaka 5. i 29. Zakona o Vladi Tuzlanskog kantona",
        "item_prefix": True, "number": "346", "page": 626, "expected": 25, "date": "2022-04-21",
        "file": "2022/Sluzbene%20novine%20TK%20BR.%207-2022.pdf",
        "sha256": "94073b0e7c4c4cda0e34281845146baf7565145b15b666bcaafdad91c9b9fdf1",
        "masthead": "GODINA 29 • TUZLA, ČETVRTAK, 21. TRAVNJA 2022. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 7",
        "titles": ["U R E D B U"],
        "title_lines": ["U R E D B U", "o sadržaju i načinu vođenja registra podataka o nositeljima javnih funkcija i imovini u "
                        "Tuzlanskom kantonu"],
        "end": "BOSNA I HERCEGOVINA",
        "by": "Government of Tuzlanski kanton", "by_bs": "Vlada Tuzlanskog kantona",
        "notes": [
            EVIDENCE + ": Službene novine Tuzlanskog kantona 7/22 (21. 4. 2022, Croatian edition), item 346, p. 626, adopted by the "
            "Government on 29. 3. 2022 (Broj: 02/1-02-6932/22) on the ground of čl. 8 st. (5) of the law on declaring and checking "
            "officials' property (22/21).",
            "Entry into force: the day after publication (čl. 25), 22. 4. 2022.",
            "Kept as the text layer gives them: '(l)', with the letter l, for '(1)' at the first paragraph of čl. 3, 9, 13, 15, 16, 18 "
            "and 24, and in the citation of čl. 8 st. (2) ('iz stavka (l) ovog članka'); čl. 3 st. (1) 'tesktu'; čl. 7 'slijedeće', tač. h) and k) "
            "without a comma at the end, tač. l) 'podake', tač. m) 'Hercegovinii inozemstvu'; čl. 12 'reguliRana'; čl. 14 st. (2) "
            "'predhodno', st. (3) '31 siječnja'; čl. 20 st. (3) 'izmedu'. Čl. 10 has a paragraph without a number after st. (1).",
        ],
        "check": "",
    },
    "uredba-o-osiguranju-i-provodjenju-odgovarajuce-tehnicke-i-fizicke-zastite-u-osnovnim-i-srednjim-skolama-tuzlanskog-kantona": {
        "title": "Uredba o osiguranju i provođenju odgovarajuće tehničke i fizičke zaštite u osnovnim i srednjim školama Tuzlanskog "
                 "kantona",
        "rank": "bylaw", "issue": "15/23", "item": "843", "page": 2137, "expected": 11, "date": "2023-09-22",
        "file": "2023/Slu%C5%BEbenenovineTKBR.15-20223.pdf",
        "sha256": "401ce2b4e88f5fdf7bebeb85819b1899296bb34cc4ee2f29563caadeab070869",
        "masthead": "GODINA 30 • TUZLA, PETAK, 22. SEPTEMBRA 2023. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 15",
        "titles": ["U R E D B U"],
        "title_lines": ["U R E D B U", "o osiguranju i provođenju odgovarajuće tehničke i fizičke zaštite u osnovnim i srednjim "
                        "školama Tuzlanskog kantona"],
        "end": "BOSNA I HERCEGOVINA",
        "drop": ["SLUZBENE NOVINE", "TUZLANSKOG KANTONA", "TUZLANSKOG KANTONA"],   # the drawn masthead of the first page
        "by": "Government of Tuzlanski kanton", "by_bs": "Vlada Tuzlanskog kantona",
        "notes": [
            EVIDENCE + ": Službene novine Tuzlanskog kantona 15/23 (22. 9. 2023, Bosnian edition), item 843, p. 2137, adopted by the "
            "Government on 22. 8. 2023 (Broj: 02/1-34-17125-3/23) on the ground of čl. 31a st. (2) of the law on primary and čl. 34a "
            "st. (2) of the law on secondary education. The title is the one above the act and in the register of 2023; the issue's "
            "contents page prints another ('o obezbjeđenju i provođenju odgovarajuće tehničke zaštite').",
            "Entry into force: 'danom donošenja' (čl. 11), so 22. 8. 2023, a month before its publication on 22. 9. 2023.",
            "Kept as printed: čl. 1 'odgovorajućeg'; čl. 6 st. (4) 'procjeniti ugroženosti i elaborata', st. (5) 'Servisiranje i održavanja', "
            "st. (6) 'nedležnom'; čl. 7 st. (1) 'U cilju postizanje'; čl. 9 tač. b) 'status nastavnika i zaposlenika' beside tač. a) "
            "'status učenika i zaposlenika', 'prostora koje', tač. d) 'procijeni'. Čl. 10 names the Federation's law on security agencies "
            "and its decree on technical protection without a gazette number, the decree as 'koji se odnose na korištenje alarmnih "
            "sistema'.",
        ],
        "check": "",
    },
}


def form_entry(lines: list[str]) -> dict:
    """The form of the law as an entry, its lines compared with the text layer."""
    start = lines.index(FORM_TITLE)
    end = lines.index(FORM_END, start)

    def words(parts):
        return " ".join(parts).replace(" | ", " ").replace(" ___", "").split()
    # the layout step reads some boxes of a row before the box above them, so the words are compared as a multiset and
    # each field also as a run of words within the text
    if sorted(words(lines[start + 1:end])) != sorted(words(FORM)):
        raise SystemExit("the form's words are not those of FORM")
    text = " ".join(" ".join(lines[start:end]).split())
    for field in (cell for row in FORM for cell in row.replace(" ___", "").split(" | ")):
        if field not in text:
            raise SystemExit(f"form field {field!r} not in the text layer")
    return {"article": "Obrazac", "heading": FORM_TITLE, "paragraphs": FORM}


def build(slug: str, act: dict, offline: bool) -> None:
    folder = tk.ROOT / "corpus" / tk.JURISDICTION / slug
    issue, url = act["issue"], tk.SITE + act["file"]
    raw = usk.fetch(url, folder / "raw" / tk.raw_name(issue), offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != act["sha256"]:
        raise SystemExit(f"{slug}: {issue} has SHA-256 {digest}, expected {act['sha256']}")
    if not tk_civil_service.masthead_printed(raw, act["masthead"]):
        raise SystemExit(f"{slug}: masthead not as expected")
    lines, _ = tk.issue_lines(raw, issue)
    articles, report = tk.act_articles(raw, act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    item = next(i for i, line in enumerate(lines) if line == act["item"] or line.startswith(act["item"] + " "))
    title = lines.index(act["title_lines"][0], item)
    if lines[title:title + len(act["title_lines"])] != act["title_lines"]:
        raise SystemExit(f"{slug}: title lines {lines[title:title + 6]!r}")
    # every word between the title and the signature is in the articles, in the same order
    first = title + len(act["title_lines"])
    last = next(i for i in range(first, len(lines)) if lines[i].startswith(act["end"]))
    printed = lines[first:last]
    for line in act.get("drop", ()):
        printed.remove(line)
    built, part = [], None
    for a in articles:
        if a.get("part") != part:
            part = a.get("part")
            built.append(part)
        word = "Članak" if "Članak 1." in printed else "Član"
        built += [f"{word} {a['article'][4:]}.", a["heading"], *a["paragraphs"]]
    if " ".join(printed).split() != " ".join(built).split():
        raise SystemExit(f"{slug}: the articles are not the issue's text word for word")
    if act.get("form"):
        articles.append(form_entry(lines))
    print(f"{slug}: {count_articles(articles)} articles; joined {report['joined']}; kept {report['kept']}")
    dropped = (" The masthead drawn on the issue's first page, which the text layer puts between čl. 5 and 6, is left out."
               if act.get("drop") else "")
    meta = {
        "title": act["title"],
        "jurisdiction": tk.JURISDICTION,
        "rank": act["rank"],
        "gazette": f"{tk.GAZETTE_NAME} {issue}",
        "source_urls": [url],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "published": {"issue": issue, "date": act["date"],
                      "source": f"{url} (masthead: '{act['masthead']}'), item {act.get('number', act['item'])}"},
        "consolidated": True,
        "consolidation": {
            "status": "as_published",
            "by": f"{act['by']} (Službene novine Tuzlanskog kantona)",
            "by_bs": f"{act['by_bs']} (Službene novine Tuzlanskog kantona)",
            "evidence": EVIDENCE,
        },
        "articles": count_articles(articles),
        "notes": act["notes"] + [
            f"Source: the whole issue on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'), downloaded on {SEARCHED} "
            f"(SHA-256 {digest}).",
            "Text as extracted (scripts/corpus/tk_officials_property.py, the layout functions of tk_education.py): the issue's text "
            "layer, equal to it word for word from the title to the signature; running headers, page numbers, the enacting clause "
            "and the signature are left out." + dropped,
            f"Lines rejoined where the layout step broke a sentence ({len(report['joined'])}): " + "; ".join(report["joined"]) + ".",
            (CHECK + act["check"]).strip(),
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        build(slug, act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
