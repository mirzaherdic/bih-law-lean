#!/usr/bin/env python3
"""Ingests the standards, the Statute and the other bylaws of the RS Agency for Higher Education, and the rulebook on the
List of professional, academic and scientific titles (MH-3164). The laws and the Agency's three rulebooks on
accreditation and recognition: rs_higher_education.py (MH-3003), whose helpers this recipe uses.

  python3 scripts/corpus/rs_higher_education_bylaws.py [--offline] [--only SLUG] [--list]

Acts and sources (records: corpus/sources/rs--higher-education-agency.md):
  - three decisions of the Agency's Management Board of 3 June 2026 adopting standards (73/26): gazette pages posted by the
    Agency. Each decision is čl. I–III; the standards it adopts are the entry "Prilog" (the initial standards, which have
    two parts numbered alike, "Prilog I" and "Prilog II"), one paragraph per numbered guideline (standards()).
  - the Agency's Statute, its rulebooks on thematic evaluation (1/26), the register, fees and internal quality assurance
    and its instruction on changing study programmes: the Agency's copies, amendments applied from
    scripts/corpus/amendments/.
  - the rulebook on the List of titles 117/14 with the List as replaced by 120/18: copies of the Ministry, read from the
    Wayback Machine, the List compared with the gazette pages of 120/18 (titles_annex()).

The articles are built by labour_bylaws.build; the SHA-256 of every file is checked. --offline re-splits the files in
corpus/rs/<slug>/raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import doc_text  # noqa: E402
import health_insurance_bylaws as hib  # noqa: E402  (note_mixed_script)
import labour_bylaws as lb  # noqa: E402
import rs_higher_education as he  # noqa: E402

ISSUE = "MH-3164"
READ = "read 2027-01-01, MH-3164"
TOC = ("table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py --gazette rs, "
       + READ + ")")
SEARCHED = ("the act lists of Službeni glasnik Republike Srpske 2014–2026 (gazette_toc.py --gazette rs, " + READ + "; every "
            "act listed under the Agency, and the patterns 'ZVANJA', 'STRUKOVNIH', 'VISOKOSKOLSK', 'AKREDITACIJ', "
            "'STUDIJSK', 'TEMATSK', 'STATUT.*AGENCIJ', 'INTERN.*KVALITETA'; issues listing no act and not conclusive from "
            "their PDF: 2014/39, 105, 2016/75, 99, 2018/55, 110, 2020/113, 2021/3, 2022/116, 2024/74, 104)")
PAGE = "the Agency's page of regulations (avors.org, 'Прописи', " + READ + ")"
COPY = ("Text: the Agency for Higher Education's own copy, linked on " + PAGE + ", with a Cyrillic text layer (pdf_text.py); "
        "it is not a gazette page.")
NOT_GAZETTE = ("Not published in Službeni glasnik Republike Srpske: " + SEARCHED + " do not list it. The Statute of 2024 čl. 57 "
               "st. 2 publishes the Agency's acts other than the standards and four named rulebooks on its website.")
AVORS = he.AVORS
LAW = "the Zakon o Agenciji za visoko obrazovanje Republike Srpske (42/24, corpus/rs/" + he.AGENCY_LAW + ")"
MNK = "https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mnk/"
WAYBACK = "https://web.archive.org/web/2024id_/"
LIST_NAME = ("%d0%9b%d0%b8%d1%81%d1%82%d0%b8%20%d1%81%d1%82%d1%80%d1%83%d0%ba%d0%be%d0%b2%d0%bd%d0%b8%d1%85%2c%20%d0%b0%d0%ba"
             "%d0%b0%d0%b4%d0%b5%d0%bc%d1%81%d0%ba%d0%b8%d1%85%20%d0%b8%20%d0%bd%d0%b0%d1%83%d1%87%d0%bd%d0%b8%d1%85%20"
             "%d0%b7%d0%b2%d0%b0%d1%9a%d0%b0_")
RULEBOOK_ON = "%d0%9f%d1%80%d0%b0%d0%b2%d0%b8%d0%bb%d0%bd%d0%b8%d0%ba%20%d0%be%20"

INITIAL = "odluka-o-usvajanju-standarda-za-pocetnu-akreditaciju-visokoskolskih-ustanova-i-studijskih-programa"
INSTITUTIONS = "odluka-o-usvajanju-standarda-za-akreditaciju-visokoskolskih-ustanova-republike-srpske"
PROGRAMMES = "odluka-o-usvajanju-standarda-za-akreditaciju-studijskih-programa-prvog-i-drugog-ciklusa-studija"
THEMATIC = "pravilnik-o-tematskom-vrednovanju"
STATUTE = "statut-agencije-za-visoko-obrazovanje-republike-srpske"
REGISTER = "pravilnik-o-vodjenju-registra-akreditovanih-visokoskolskih-ustanova-i-studijskih-programa"
FEES = "pravilnik-o-odredjivanju-visine-naknada-za-pruzanje-usluga-iz-nadleznosti-agencije-za-visoko-obrazovanje"
CHANGE = "uputstvo-za-izmjenu-studijskih-programa-radi-njihovog-uskladjivanja-sa-dostignucima-u-nauci-i-umjetnosti"
QUALITY = "pravilnik-o-unutrasnjem-osiguranju-kvaliteta-rada-agencije-za-visoko-obrazovanje-republike-srpske"
LIST = "pravilnik-o-listi-strukovnih-akademskih-i-naucnih-zvanja"

DECISION_WORDS = "Ова одлука ступа на снагу осмог дана од дана објављивања"


def published(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": TOC}


def enacting(raw: bytes) -> list[str]:
    """text_lines with the enacting sentence, which the text layer runs into the cover's last line, on a line of its own,
    and the round bullet of a symbol font (U+F0A7 and the like) as '•'."""
    lines = [part for line in lb.text_lines({}, raw) for part in re.split(r"(?<=\S) (?=На основу члана )", line)]
    return [re.sub("^[\uf000-\uf0ff]", "•", line) for line in lines]


# --- the standards -----------------------------------------------------------------------------------------------

POINT = re.compile(r"\d+(?:\.\d+)+\.\s")
TITLE = re.compile(r"(?:СТАНДАРД|Стандард|Захтјев) \d|Смј?j?ернице за примјену (?!.*[а-я]{3}\.$)|\d{1,2}\. [А-Я]|I{1,2} - СТАНДАРДИ")
ITEM = re.compile(r"(?:-|•|\d{1,2}\)|[а-я]\)|\d\. [а-я])")
ALIGNED = re.compile(r" (?=Овај стандард усклађен је са )")
# Compound words the page breaks at their own hyphen, which pdf_text.py takes for a syllable break; the same act, or its
# sister acts, print them with the hyphen inside a line.
HYPHENS = [("техничкотехнолошким", "техничко-технолошким"), ("образовнонаучног", "образовно-научног"),
           ("стручноапликативне", "стручно-апликативне"), ("теоријскоумјетничким", "теоријско-умјетничким"),
           ("наставнообразовну", "наставно-образовну"), ("spin-oﬀ", "spin-off")]


def standards(act: dict, lines: list[str]) -> tuple[list[dict], list[str]]:
    """The decision (preambula, čl. I–III) and the standards it adopts. Outside a numbered guideline each printed line is
    a paragraph; inside one, items and further sentences stay in the guideline's paragraph, one line each."""
    at = lines.index("Образложење") if "Образложење" in lines else next(
        i for i, line in enumerate(lines) if line.startswith("Образложење "))
    signature = next(i for i, line in enumerate(lines) if line.startswith("Број: 1-02-1-186"))
    head = " ".join(lines[:at])
    m = re.fullmatch(r"(На основу .* донио је) (ОДЛУКУ .*?) I (Усвајају се .*?\.) II (Саставни .*?\.) III (Ова .*)", head)
    if not m:
        raise SystemExit(f"{act['slug']}: decision not read: {head}")
    articles = [{"article": "preambula", "paragraphs": [m[1]]}]
    articles += [{"article": f"čl. {n}", "paragraphs": [m[i]]} for n, i in (("I", 3), ("II", 4), ("III", 5))]
    body = lines[signature:]
    body = body[next(i for i, line in enumerate(body) if line.startswith("СТАНДАРДИ ЗА ")):]
    notes: list[str] = []
    for old, new in HYPHENS:
        n = sum(line.count(old) for line in body)
        if n:
            body = [line.replace(old, new) for line in body]
            notes.append(f"'{old}' → '{new}' ({n})")
    for new in act.get("splits", []):   # text the layer runs together: the same words on lines of their own
        old = new.replace("\n", " ")
        hits = [i for i, line in enumerate(body) if old in line]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: split {old!r} matches {len(hits)} lines")
        body[hits[0]:hits[0] + 1] = body[hits[0]].replace(old, new).split("\n")
    body = [part for line in body for part in ALIGNED.split(line)]
    entry: dict = {}
    entries: list[dict] = []
    in_point = False
    for i, line in enumerate(body):
        part = re.match(r"(I{1,2}) - СТАНДАРДИ", line)
        if not entries or part:
            entry = {"article": f"Prilog {part[1]}" if part else "Prilog", "heading": line, "paragraphs": []}
            if part and entries and not entries[-1]["paragraphs"]:
                entries.pop()   # the act's own title above part I
            entries.append(entry)
            in_point, headed = False, True
            continue
        paragraphs = entry["paragraphs"]
        if headed and not paragraphs and line.isupper() and not re.match(r"СТАНДАРД \d|\d", line):
            entry["heading"] += " " + line   # the title runs over several lines
            continue
        previous = paragraphs[-1] if paragraphs else ""
        if POINT.match(line):
            paragraphs.append(line)
            in_point = True
        elif TITLE.match(line) and not ITEM.match(line):
            paragraphs.append(line)
            in_point = False
        elif re.search(r"[а-яђјљњћџ]-$", previous) and line[0].islower():   # a word broken at the foot of a column
            paragraphs[-1] = previous[:-1] + line
            notes.append(f"joined '{previous.split()[-1]}' + '{line.split()[0]}'")
        elif (previous and not ITEM.match(line) and previous.split("\n")[-1][-1] not in ".:;,"
              and (line[0].islower() or line[0] == "(" or line in act.get("continued", []))) or line in act.get("continued", []):
            paragraphs[-1] = previous + " " + line
            notes.append(f"joined '…{previous[-20:]}' + '{line[:20]}…'")
        elif in_point or (ITEM.match(line) and paragraphs):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    return articles + entries, notes


def standards_lines(act: dict, offline: bool) -> list[str]:
    """The decision and its standards: from the first line that opens with `start` to the next that opens with `end` (the
    decisions on institutions and on programmes, printed one after the other, open with the same words)."""
    lines = lb.text_lines(act, lb.source(act, offline))
    first = next(i for i, line in enumerate(lines) if line.startswith(act["start"]))
    last = next(i for i, line in enumerate(lines) if i > first and line.startswith(act["end"]))
    return [line for line in lines[first:last] if not lb.PAGE_HEADER.match(line)]


def build_standards(act: dict, offline: bool) -> None:
    lines = standards_lines(act, offline)
    articles, joined = standards(act, lines)
    base = lb.folder(act)
    notes = act["notes"] + ["Words the page breaks at a line or column end, set together: " + "; ".join(joined) + "."]
    meta = {"title": act["title"], "jurisdiction": "rs", "rank": "bylaw", "gazette": act["gazette"],
            "published": act["published"], "source_urls": [act["url"]],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False,
            "articles": 3, "notes": notes}
    write(base / "articles.jsonl", articles)
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: 3 articles, {sum(len(a['paragraphs']) for a in articles[4:])} paragraphs of standards")


def write(path: Path, rows: list[dict]) -> None:
    path.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")


# --- the List of titles ------------------------------------------------------------------------------------------

FIELD = re.compile(r"\d+\.\d+\.? Поље образовања: ")
AREA = re.compile(r"\d+\. Област образовања: ")
COLUMNS = ["Ниво и врста студија", "Укупан број остварених ECTS бодова", "којим се стиче звање из одговарајућег циклуса"]
# The Ministry's copy of 120/18 where the gazette pages print other words: (copy, gazette, times).
GAZETTE_WORDS = [("веб дизајнер", "веб-дизајнер", 1), ("веб дизајна", "веб-дизајна", 1),
                 ("економиста за рачунарство и ревизију – 180", "економиста за рачуноводство и ревизију – 180", 1),
                 ("пословни информатичар -240", "пословни информатичар – 240", 1)]


def titles_annex(raw: bytes) -> dict:
    """Прилог 1. in the version of 120/18: a paragraph for each area ('1. Област образовања: …') and each field
    ('1.1 Поље образовања: …'); under a field, a line for each kind of titles, each cycle with its ECTS credits (cells
    joined by ' | ') and each title."""
    lines = [re.sub(r"\s+", " ", line).strip() for p in doc_text.doc_paragraphs(raw) for line in str(p).split("\n")]
    lines = [line for line in lines if line]
    start = max(i for i, line in enumerate(lines) if line == "ПРИЛОГ 1.")
    text = "\n".join(lines[start + 1:])
    for old, new, times in GAZETTE_WORDS:
        if text.count(old) != times:
            raise SystemExit(f"{LIST}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    lines = text.split("\n")
    entry = {"article": "Prilog 1", "heading": lines[0], "paragraphs": []}
    cycle: list[str] = []
    for line in lines[1:]:
        if AREA.match(line):
            entry["paragraphs"].append(line)
        elif FIELD.match(line):
            entry["paragraphs"].append(line)
            cycle = []
        elif line in COLUMNS:
            if line == COLUMNS[0]:
                cycle = []
        elif re.fullmatch(r"(СТРУКОВНА|АКАДЕМСКА|НАУЧНА) ЗВАЊА", line):
            entry["paragraphs"][-1] += "\n" + line
        elif re.fullmatch(r"\d+ ECTS", line):
            if cycle:   # the cycle printed once over two rows of credits: repeated on the second
                last = " ".join(cycle)
            entry["paragraphs"][-1] += f"\n{last} | {line}"
            cycle = []
        elif line.startswith("- "):
            entry["paragraphs"][-1] += "\n" + line
        elif line.isupper() or line.startswith("("):
            cycle.append(line)
        elif entry["paragraphs"][-1].split("\n")[-1].startswith("- "):
            entry["paragraphs"][-1] += " " + line   # a title wrapped over two lines
        else:
            raise SystemExit(f"{LIST}: line not read: {line!r}")
    return entry


def add_list(act: dict, offline: bool) -> None:
    base = lb.folder(act)
    rows = []
    for a in act["replacements"]:
        path = base / "raw" / a["file"]
        if not offline:
            path.write_bytes(lb.fetch(a["url"]))
        he.check_hash(path, a["sha256"])
        raw = path.read_bytes()
        lines = (lb.text_lines(act, raw) if raw[:4] == b"%PDF" else
                 [re.sub(r"\s+", " ", str(p)).strip() for p in doc_text.doc_paragraphs(raw) if str(p).strip()])
        rows.append({"act": a["act"], "title": a["title"], "number": a["number"], "article": "čl. 2",
                     "paragraphs": [lines[lines.index("Члан 2.") + 1]], "source": a["url"] + ", " + a["layer"],
                     "issue": ISSUE})
    write(base / "amending_acts.jsonl", rows)
    with (base / "articles.jsonl").open("a", encoding="utf8") as f:
        f.write(json.dumps(titles_annex(raw), ensure_ascii=False) + "\n")
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["source_urls"] += [a["url"] for a in act["replacements"]]
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


# --- the acts ----------------------------------------------------------------------------------------------------

STANDARDS_NOTE = ("Entries: the decision's points I–III are čl. I–III (its statement of reasons, 'Образложење', and the "
                  "signature are left out); the standards, 'саставни дио ове одлуке', are ")
GUIDELINES = (", one paragraph for each numbered guideline, its items and further sentences on lines of their own, cited "
              "'Prilog tač. 5.1.6'; the titles, the statements of the standards and requirements and the lead-in lines are "
              "paragraphs without a number.")


def standards_act(slug: str, title: str, file: str, sha256: str, number: str, **extra) -> dict:
    notes = [f"Decision of the Management Board of the Agency for Higher Education, number {number}, 3 June 2026, under "
             f"{LAW} čl. 10 st. 1 tač. {extra.pop('point')}; published 6. 8. 2026, in force 14. 8. 2026 (point III).",
             f"Text: the pages of Službeni glasnik Republike Srpske 73/26 with the three decisions on standards, posted by "
             f"the Agency and linked on {PAGE}; text layer read by pdf_text.py.",
             STANDARDS_NOTE + extra.pop("entry") + GUIDELINES,
             "Neither the decision nor the standards repeal the earlier standards by name; the Agency's page moved those "
             "to its archive ('Архива прописа').",
             *extra.pop("kept", []),
             "Amendments: " + SEARCHED + " list none."]
    return {"slug": slug, "title": title, "gazette": "Službeni glasnik Republike Srpske 73/26",
            "url": AVORS + file, "sha256": sha256, "published": published("73/26", "2026-08-06"), "notes": notes,
            "standards": True,
            "validity": dict(he.dates("2026-08-14", "čl. III", DECISION_WORDS),
                             ends={"unrepealed": SEARCHED + " list no act repealing it"}), **extra}


ACTS = [
    standards_act(
        INITIAL, "Одлука о усвајању Стандарда за почетну акредитацију високошколских установа и студијских програма",
        "Standardi_PA_slgl%2073-26.pdf", "907487f20b5db2200eb5b75c3cf246146f9f063a9420596e3eb5e3f23a0c1e8b",
        "1-02-1-186/26", point="10",
        start="На основу члана 10. став 1. тачка 10. Закона о Агенцији", end="На основу члана 10. став 1. тачка 9.",
        entry="'Prilog I' (standards for initial accreditation) and 'Prilog II' (joint studies), named by the numbers of "
              "the act's two parts, since both number their points from 1.1",
        splits=["сталним брзим приступом интернету и\nд) пет стоних",
                "II - СТАНДАРДИ за акредитацију заједничког студија\nУ поступку почетне акредитације"],
        continued=["ПРОГРАМА"],
        kept=["Kept as published: part II point 1.3 prints the items 'начине сарадње …' and 'начине уписа …' in the line of "
              "the first item."]),
    standards_act(
        INSTITUTIONS, "Одлука о усвајању Стандарда за акредитацију високошколских установа Републике Српске",
        "Standardi_A_VSU_slgl%2073-26.pdf", "4f5c3b9b5acdbfdb1dedf044367236de43e8b8a2d5248375d2ddd1522131b0f3",
        "1-02-1-186-1/26", point="9",
        start="На основу члана 10. став 1. тачка 9. Закона о Агенцији", end="На основу члана 10. став 1. тачка 9.",
        entry="the entry 'Prilog'",
        splits=["Захтјев 1.1: Основни задаци и циљеви високошколске установе\nВисокошколска установа има",
                "Захтјев 1.2: Планирање и контрола\nВисокошколска",
                "Захтјев 1.3: Организација и управљање\nВисокошколска",
                "Захтјев 1.4: Унутрашњи механизми за обезбјеђење квалитета\nВисокошколска",
                "Захтјев 5.1: Компетенције и број наставника\nВисокошколска",
                "Захтјев 5.2: Научноистраживачки и умјетнички рад\nВисокошколска",
                "Захтјев 6.1: Ненаставно особље\nВисокошколска", "Захтјев 6.2: Простор и опрема\nВисокошколска",
                "Захтјев 6.3: Библиотека, уџбеници и информатичка подршка\nВисокошколска",
                "Захтјев 6.4: Извори финансирања\nИзвори финансирања"],
        continued=["(ESG).", "умјетничко-наставно, наставно или научно звање на некој од акредитованих високошколских установа "
                   "или научноистраживачких организација које имају компетентно изборно тијело у области за коју се избор "
                   "врши."]),
    standards_act(
        PROGRAMMES, "Одлука о усвајању Стандарда за акредитацију студијских програма првог и другог циклуса студија",
        "Standardi_A_SP_slgl%2073-26.pdf", "f328f7db55402fe797eddf46a87fbe3aa0ae2dc701f0c7671fa5182cd1d50cfe",
        "1-02-1-186-2/26", point="9",
        start="На основу члана 10. став 1. тачка 9. Закона о Агенцији", end="Комисија за хартије од вриједности",
        entry="the entry 'Prilog'",
        splits=["Захтјев 2.1: Структура студијског програма\nСтудијски програм садржи",
                "Захтјев 2.2: Сврха и циљеви студијског програма\nСтудијски програм има",
                "Захтјев 2.3: Наставни план и програм\nНаставни план и програм студијског",
                "Захтјев 2.4. Компетенције дипломираних студената\nСавладавањем",
                "Захтјев 4.1. Упис студената\nВисокошколска",
                "Захтјев 4.2: Оцјењивање и напредовање студената\nОцјењивање студената врши"],
        continued=["Босни и Херцеговини и стандардом 1.4. Стандарда и смјерница за обезбјеђење квалитета у Европском простору "
                   "високог образовања (ESG)."],
        kept=["Kept as published: standard 5 has guidelines 5.1.1 to 5.1.22 and no requirement 5.1 above them; most items of "
              "guideline 6.3 (from 'Високошколска установа обезбјеђује сву потребну техничку опрему') are printed with "
              "dashes after the list of areas, without a number of their own; guideline 5.1.18 asks for at least 50% of the "
              "teaching staff in full-time employment and calls the rest 'преосталих 20%'."]),
    {
        "slug": THEMATIC, "title": "Правилник о тематском вредновању",
        "gazette": "Službeni glasnik Republike Srpske 1/26", "url": AVORS + "Pravilnik_o_tematskom_vrednovanju_26.pdf",
        "sha256": "1884e32972cb036b998aa8b70dc281fd76c06203d6331b7293b261137d8f997a",
        "reader": enacting, "start": "На основу члана 50. став 1.", "end": "Број: 1-02-2-411/25",
        "first_part": "I ОПШТА ОДРЕДБА",
        "append_to_previous": ["АВОРС 01).", "ОБ АВОРС 09.", "01/1.5.398/21"],
        "published": published("1/26", "2026-01-12"),
        "validity": dict(he.dates("2026-01-20", "čl. 16", he.RULE_WORDS),
                         ends={"unrepealed": SEARCHED + " list no act repealing it"}),
        "notes": [
            f"Bylaw of the director of the Agency for Higher Education under {LAW} čl. 50 st. 1, 27 November 2025; in force "
            "20. 1. 2026. It repealed the rulebook of 8 October 2021 (čl. 15), which is not ingested.",
            COPY + " Its cover names 1/26; the act list of that issue (12. 1. 2026) has the rulebook.",
            "Kept as published: the typing slips 'Кооридинатор', 'врдновања', 'рецензаната'; čl. 2 st. 7 'из става 1, Т 2, "
            "3. и 4.'; čl. 13 st. 4 refers to the plan 'из става 2.', which st. 3 names. The forms (ТВ АВОРС 01, 02, ОБ "
            "АВОРС 09) are not in the file.",
            "Amendments: " + SEARCHED + " list no amendment."],
    },
    {
        "slug": STATUTE, "title": "Статут Агенције за високо образовање Републике Српске",
        "gazette": "Number 1-02-1-345-1/24 of 19 November 2024 (notice board and website of the Agency; not in a gazette)",
        "url": "https://avors.org/PROPISI/Statut_AVORS_11_2024.pdf",
        "sha256": "e039821d42a0a999715a4c41558e4091b069dbfeded366c7f8da9c294eb7a484",
        "reader": enacting, "start": "На основу члана 10. став 1. тачка 1)", "end": "Број: 1-02-1-345-1/24",
        "first_part": "I ОСНОВНЕ ОДРЕДБЕ",
        "notes": [
            f"Statute of the Agency adopted by its Management Board under {LAW} čl. 10 st. 1 tač. 1 on 19 November 2024. The "
            "Government's consent ('Одлука о давању сагласности на Статут Агенције за високо образовање Републике Српске') is "
            "listed in Službeni glasnik Republike Srpske 3/25 (17. 1. 2025); its text was not read.",
            "In force on the eighth day after posting on the Agency's notice board (čl. 61); the day of posting is not "
            "known. It repealed the Statute of 10 September 2020 (čl. 59), published in 103/20.",
            COPY, NOT_GAZETTE,
            "Kept as published: two divisions numbered VI (commissions; employment); 'извјештајо раду' (čl. 44).",
            "Amendments: the Agency's page links none. " + SEARCHED + " list a Government consent in 120/26 (16. 12. 2026) to "
            "the Management Board's decision 1-02-1-336-2/26 of 8 September 2026, whose subject the list does not give: an "
            "amendment of this Statute, which needs such consent (čl. 56 st. 3), cannot be excluded."],
    },
    {
        "slug": REGISTER, "title": "Правилник о вођењу Регистра акредитованих високошколских установа и студијских програма",
        "gazette": "Number 1-02-2-6/22 of 21 January 2022 (website of the Agency; not in a gazette)",
        "url": AVORS + "pravilnik_o_vodjenu_registra_akreditovanih_vsu.pdf",
        "sha256": "da1b6fe50c66ce5e2d7938d041d50fc9de150f4d9c0be87ce9f466bec192ca3c",
        "reader": enacting, "start": "На основу члана 19. тачка 8.", "end": "Број: 1-02-2-6/22",
        "append_to_previous": ["Агенција), уписују се"],
        "notes": [
            "Bylaw of the director of the Agency for Higher Education under the Zakon o obezbjeđenju kvaliteta u visokom "
            "obrazovanju Republike Srpske 67/20 (corpus/rs/" + he.QA + ") čl. 19 tač. 8, 21 January 2022; in force the day "
            "after its posting on the Agency's website (čl. 11), a day that is not known.",
            f"That law ended on 25. 5. 2024; {LAW} čl. 59 st. 4 keeps the bylaws made under it until new ones are adopted, "
            "where they are not contrary to 42/24. The Agency's page still lists this one among the regulations in force, and "
            "no later rulebook on the register was found.",
            COPY, NOT_GAZETTE,
            "Kept as published: 'се прописи' (čl. 1), 'која се се састоји' (čl. 3 st. 2). A different act is the Ministry's "
            "rulebook on entry in the Register of higher education institutions (71/21)."],
    },
    {
        "slug": FEES,
        "title": "Правилник о одређивању висине накнада за пружање услуга из надлежности Агенције за високо образовање "
                 "Републике Српске и врстама и начину расподјеле властитих прихода",
        "gazette": "Numbers 01/6.5.141-1/21 of 23 April 2021, 01/6.5.276-3/21 of 2 July 2021 and 1-02-1-92-4/23 of 6 April "
                   "2023 (website of the Agency; not in a gazette)",
        "url": AVORS + "Pravilnik_o_odredjivanju_visine_naknada_AVORS.pdf",
        "sha256": "b694ad2448d802869a5d3b91e94eb1229dfccbc280b290639743f7c45d61f799",
        "reader": enacting, "start": "На основу члана 39. Закона о обезбјеђењу квалитета", "end": "Предсједник Број: 01/6.5.141-1/21",
        "first_part": "I ОПШТЕ ОДРЕДБЕ", "title_above": True,
        "corrections": [("организацију научностручног скупа", "организацију научно-стручног скупа",
                         "the page breaks the word at its own hyphen; čl. 18 st. 1 prints 'научних и стручних скупова'")],
        "amendments": [
            {"act": "01/6.5.276-3/21", "file": "276-3-21.pdf", "article": "čl. 2", "number": "01/6.5.276-3/21",
             "title": "Правилник о допуни Правилника о одређивању висине накнада за пружање услуга из надлежности Агенције за "
                      "високо образовање Републике Српске и врстама и начину расподјеле властитих прихода",
             "sha256": "0c57657c807b6e41a394e5e72146a1d71f1307769846a37f81878f138e3d1307",
             "url": AVORS + "121Pravilnik_o_dopunama_Pravilnika_o_odredjivanju_visine_naknada_za_pruzanje_usluga_iz_"
                            "nadleznosti_Agencije_za_visoko_obrazovanje_Republike_Srpske.pdf"},
            {"act": "1-02-1-92-4/23", "file": "92-4-23.pdf", "article": "čl. 4", "number": "1-02-1-92-4/23",
             "title": "Правилник о измјенама и допунама Правилника о одређивању висине накнада за пружање услуга из "
                      "надлежности Агенције за високо образовање Републике Српске и врстама и начину расподјеле властитих "
                      "прихода",
             "sha256": "0c4690710f983166813b07754fdab51af31f504fb8e3641bbfb0a1923ef75699",
             "url": AVORS + "122Pravilnik_o_izmjenama_i_dopunama_Pravilnika_o_odredjivanju_visine_naknada_Agencije.pdf"}],
        "notes": [
            "Bylaw of the Management Board of the Agency for Higher Education under the Zakon o obezbjeđenju kvaliteta u "
            "visokom obrazovanju Republike Srpske 67/20 (corpus/rs/" + he.QA + ") čl. 39; in force on its adoption, 23 April "
            "2021 (čl. 29). Amended on 2 July 2021 (in force the same day) and on 6 April 2023 (in force the next day).",
            f"That law ended on 25. 5. 2024; {LAW} čl. 59 st. 4 keeps the bylaws made under it until new ones are adopted, "
            "where they are not contrary to 42/24. The Agency's page still lists the rulebook and both amendments among the "
            "regulations in force, and no later rulebook on fees was found. Its references to the Statute are to the Statute "
            "of 2020 (103/20).",
            COPY, NOT_GAZETTE,
            "The amendment of 6 April 2023 inserts a new čl. 24 under a new title of division VII, and the former čl. 24 "
            "(fee for a professional opinion) becomes čl. 24a. It adds the words ', уколико …' after '150 КМ' in čl. 24a "
            "st. 1; the full stop that followed the amount is dropped."],
    },
    {
        "slug": CHANGE,
        "title": "Упутство за измјену студијских програма ради њиховог усклађивања са достигнућима у науци и умјетности",
        "gazette": "Number 1-03-2.3-63-4/26 of 24 February 2026 (website of the Agency; not in a gazette)",
        "url": AVORS + "Uputstvo_za_izmjenu_SP.pdf",
        "sha256": "272dd0e0687773beef29f825ff571c56ae36cbcfcbe497e7fced9e80abda632a",
        "reader": enacting, "start": "На основу члана члан 28. става 3.", "end": "Број: 1-03-2.3-63-4/26",
        "notes": [
            f"Instruction of the Management Board of the Agency for Higher Education under {LAW} čl. 28 st. 3 tač. 8 and "
            "st. 4, 24 February 2026; in force the day after its posting on the Agency's website (čl. 6), a day that is not "
            "known.",
            COPY, NOT_GAZETTE,
            "Kept as published: 'На основу члана члан 28. става 3.', 'Овао упутство' (čl. 6)."],
    },
    {
        "slug": QUALITY, "title": "Правилник о унутрашњем осигурању квалитета рада Агенције за високо образовање Републике "
                                  "Српске",
        "gazette": "Adopted on 19 November 2024, no number printed; amendment number 1-02-2-33/26 of 3 February 2026 "
                   "(website of the Agency; not in a gazette)",
        "url": AVORS + "Pravilnik_o_internom_osiguranju_kvaliteta.pdf",
        "sha256": "0e5b9f0235227f2b63bdef17d57d020ae95a6c57568f883b844503c548d4947f",
        "reader": enacting, "start": "На основу члана 10. став 1. тачка 7.", "end": "Предсједник Управног одбора",
        "first_part": "I ОПШТЕ ОДРЕДБЕ", "flat_parts": "II ПОСЕБНИ ДИО / ",
        "append_to_previous": ["АВОРС 07.", "АВОРС 20)."],
        "amendments": [
            {"act": "1-02-2-33/26", "file": "33-26.pdf", "article": "čl. 8", "number": "1-02-2-33/26",
             "title": "Правилник о допунама Правилника о унутрашњем осигурању квалитета рада Агенције",
             "sha256": "6d4c20846f4f0f51735ddb1493fb8f9b54ff12b9e38680ce9220f8c84c573044",
             "url": AVORS + "Pravilnik_o_dopunama_Pravilnika_o_unutrasnjem_osiguranju_kvaliteta.pdf"}],
        "notes": [
            f"Bylaw of the Management Board of the Agency for Higher Education under {LAW} čl. 10 st. 1 tač. 7, adopted on "
            "19 November 2024; in force the day after its adoption (čl. 21). Other acts of the Agency call it 'Правилник о "
            "интерном осигурању квалитета'.",
            "Amended by the rulebook 1-02-2-33/26. Its preamble dates the session 24 February 2025, its foot the act 3 "
            "February 2026; it is in force the day after adoption (čl. 8), and which of the two days that is the text does "
            "not settle.",
            COPY, NOT_GAZETTE,
            "The Code of business ethics (Кодекс пословне етике, čl. 6) and the forms ОБ АВОРС 07 and 18 to 21, which the "
            "rulebook calls its parts, are not ingested. Items of čl. 3 st. 2 are lettered 'a.' to 'o.' in Latin letters."],
    },
    {
        "slug": LIST, "title": "Правилник о Листи струковних, академских и научних звања",
        "gazette": "Službeni glasnik Republike Srpske 117/14, 83/15, 120/18",
        "url": WAYBACK + MNK + "Documents/" + RULEBOOK_ON + LIST_NAME + "319245786.pdf",
        "sha256": "a1625926e2e400341ae7980d9c5161f165e8d94db7ca8f5b6d4a35cd438c3b2d",
        "start": "На основу члана 13. став 6.", "end": "Број: 07.05/020-2514/14",
        "published": published("117/14", "2014-12-29"),
        "replacements": [
            {"act": "83/15", "file": "83-15.pdf", "number": "07.05/020-2514-2/14", "layer": "text layer (pdf_text.py)",
             "title": "Правилник о измјени Правилника о Листи струковних, академских и научних звања",
             "sha256": "edc7ce18451abdfc0eeb09e74ecbba86d0717835c097ddae8445dd835b4007f0",
             "url": WAYBACK + MNK + "Documents/" + RULEBOOK_ON + "%d0%b8%d0%b7%d0%bc%d1%98%d0%b5%d0%bd%d0%b8%20%d0%9f%d1%80"
                    "%d0%b0%d0%b2%d0%b8%d0%bb%d0%bd%d0%b8%d0%ba%d0%b0%20%d0%be%20" + LIST_NAME + "314870743.pdf"},
            {"act": "120/18", "file": "120-18.doc", "number": "07.050/052-8551/18", "layer": "Word text (doc_text.py)",
             "title": "Правилник о измјени Правилника о Листи струковних, академских и научних звања",
             "sha256": "a6ff0c553a01037d1d6af86bda98593b9df5f5ee21982723c4aaa33b9130c130",
             "url": WAYBACK + MNK + "PAO/rvo/Documents/Pravilnik%20o%20izmjeni%20Pravilnika%20o%20Listi%20struk.%20akad."
                    "%20i%20nauc.%20zvanja%20(003).doc"}],
        "validity": dict(
            he.dates("2015-01-06", "čl. 4", he.RULE_WORDS), ends={"unrepealed": SEARCHED + " list no act repealing it"},
            provisions=[dict({"provisions": ["Prilog 1"], "by": "120/18", "published": published("120/18", "2018-12-27")},
                             **he.dates("2019-01-04", "čl. 2", he.RULE_WORDS),
                             note="120/18 čl. 1 replaces Prilog 1, which 83/15 had replaced from 17. 10. 2015")]),
        "notes": [
            "Bylaw of the RS Minister of Education and Culture under the Zakon o zvanjima koja se stiču završetkom visokog "
            "obrazovanja (33/14, 63/14, corpus/rs/" + he.TITLES + ") čl. 13 st. 6; in force 6. 1. 2015. The List (Prilog 1) was "
            "replaced by 83/15 (9. 10. 2015, in force 17. 10. 2015) and again by 120/18 (27. 12. 2018, in force 4. 1. 2019).",
            "Still in force: " + SEARCHED + " list these two amendments and no repeal, and the Ministry's page of higher "
            "education regulations (vladars.rs, mnk/PAO/rvo, snapshot of 2024 or later in the Wayback Machine) lists the "
            "rulebook with both.",
            "Text: the Ministry's copies of the signed rulebook and its two amendments (vladars.rs does not answer from the "
            "runner; read from the Wayback Machine). The articles are those of 117/14; both amendments replace only the List, "
            "so Prilog 1 here is the List of 120/18 and the earlier two Lists are not ingested.",
            "The List of 120/18 was compared word by word with the gazette pages of 120/18 in a file posted by the University "
            "of Bijeljina (ubn.rs.ba, Akreditacija/Zakonski_okvir/Visoko_obrazovanje/Zvanja/1.Pravilnik_o_Listi_…, read "
            "2027-01-01). Where they differ in a word the gazette's is used: 'рачуноводство и ревизију' (the copy: "
            "'рачунарство и ревизију'), 'веб-дизајнер', 'веб-дизајна', and one dash.",
            "Layout: in Prilog 1 a paragraph is an area ('1. Област образовања: …') or a field of education ('1.1 Поље "
            "образовања: …', cited 'Prilog 1 tač. 1.1'); under a field one line names the kind of titles, one the cycle and "
            "its ECTS credits (cells joined by ' | '; a cycle printed once beside two rows of credits is repeated), and one "
            "each title. The column headings, the same on every table ('Ниво и врста студија', 'Укупан број остварених ECTS "
            "бодова којим се стиче звање из одговарајућег циклуса'), are left out."],
    },
]


def finish(act: dict) -> None:
    """Names this recipe in the notes, adds the validity dates and the final articles of the amending acts."""
    base = lb.folder(act)
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["notes"] = [n.replace("scripts/corpus/labour_bylaws.py", "scripts/corpus/rs_higher_education_bylaws.py")
                     for n in meta["notes"]]
    if act.get("validity"):
        meta["validity"] = dict(act["validity"], issue=ISSUE)
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    rows = []
    for a in act.get("amendments", []):
        lines = lb.text_lines(act, (base / "raw" / a["file"]).read_bytes())
        final = lines.index(f"Члан {a['article'].split()[1]}.")
        rows.append({"act": a["act"], "title": a["title"], "number": a["number"], "article": a["article"],
                     "paragraphs": [lines[final + 1]], "source": a["url"] + ", text layer (pdf_text.py)", "issue": ISSUE})
    if rows:
        write(base / "amending_acts.jsonl", rows)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the files in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the cut-out lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        act["jurisdiction"] = "rs"
        if args.list:
            print("\n".join((standards_lines if act.get("standards") else lb.source_lines)(act, args.offline)))
            continue
        (build_standards if act.get("standards") else lb.build)(act, args.offline)
        raw = lb.folder(act) / "raw"
        he.check_hash(raw / "source.pdf", act["sha256"])
        for a in act.get("amendments", []):
            he.check_hash(raw / a["file"], a["sha256"])
        if act.get("replacements"):
            add_list(act, args.offline)
        he.lay_out(act)
        finish(act)
        hib.note_mixed_script(act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
