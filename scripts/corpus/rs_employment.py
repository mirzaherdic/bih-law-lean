#!/usr/bin/env python3
"""Ingests the RS Zakon o posredovanju u zapošljavanju i pravima za vrijeme nezaposlenosti and the rulebook 6/26 under it (MH-3038).

The law is the consolidated text (30/10 with 102/12, 94/19, 112/23) the RS Employment Institute posts, with 114/25 applied from the
gazette page (edits in amendments/). Every text 94/19 inserts and the results of 102/12 and 112/23 are looked up in the consolidated
text; every text 114/25 inserts is looked up in its transcription. The rulebook is a scan, transcribed in transcribed/.

  python3 scripts/corpus/rs_employment.py [--offline]     (--offline reads the originals in the acts' raw/ folders)
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path
from urllib.parse import quote
from urllib.request import Request, urlopen

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import legal_domains  # noqa: E402
from rs_education import lookalikes  # noqa: E402

HERE = Path(__file__).resolve().parent
RS = HERE.parents[1] / "corpus" / "rs"
LAW = "zakon-o-posredovanju-u-zaposljavanju-i-pravima-za-vrijeme-nezaposlenosti"
RULEBOOK = "pravilnik-o-nacinu-i-postupku-ostvarivanja-prava-nezaposlenih-lica-na-novcanu-naknadu-i-penzijsko-i-invalidsko-osiguranje"
LAW_TITLE = "Закон о посредовању у запошљавању и правима за вријеме незапослености"
RULEBOOK_TITLE = ("Правилник о начину и поступку остваривања права незапослених лица на новчану накнаду и пензијско и инвалидско "
                  "осигурање у трајању до три године")
SITE = "https://zzzrs.net/files/"
# act: (file on the Institute's site, SHA-256 of the file read)
FILES = {
    "30-10": ("Zakon o posredovanju u zaposljavanju i pravima za vreme nezap.pdf", "11f9117727d342005c77175a8ef7ef3107e335df29e5d23acb38ce3ce6196f74"),
    "102-12": ("Zakon o izmjenama i dopunama Zakona o posredovanju u zaposljavanju i pravima za vreme nezaposlenosti12.pdf",
               "04d408728f21584c6aa79486029de940cff6fc28ad6f50f0a381c3e9e0e4cc84"),
    "94-19": ("Zakon o izmjenama i dopunama Zakona o posredovanju i pravima za vreme nezaposlenosti19.pdf",
              "1667f5b763334aca098623df85c5dff477d5460d7dd426d1f1a9d91384d29d74"),
    "112-23": ("Zakon o izmjenama  i dopuni zakona o puzivnez2023.pdf", "c341cb69944bef81515da71a603fe32c55c292fcfcb93e7e1ede839ca21fe416"),
    "114-25": ("Izmjene Zakona2025.pdf", "4f9a2b86911086a316312eeed1ba30a41c3362a99c3f223b68a38accd9e605b3"),
    "6-26": ("Правилник о начину и поступку остваривања права на новчану накнаду и ПИО 2026.pdf",
             "401195e080a6aa411ca1ab49b5223a5f0e568bd95494bfc0bf3e00b9ac1009f5"),
}
# spaces inside words and line breaks inside sentences of the consolidated PDF: (as extracted, as read, times)
SPACES = [
    ("Срп ској", "Српској", 2), ("дозвољавај у", "дозвољавају", 1), ("било кој е", "било које", 1), ("осно ву по ла", "основу пола", 1),
    ("средстава кој е", "средстава које", 1), ("лици ма", "лицима", 1), ("радног од но са", "радног односа", 1),
    ("консултациј е", "консултације", 1), ("уређуј у се", "уређују се", 1), ("заснуј е", "заснује", 1), ("мјесе ца", "мјесеца", 1),
    ("представни штва", "представништва", 1), ("пребивали шта", "пребивалишта", 1), ("приј е", "прије", 1), ("одј едном", "одједном", 1),
    ("о кој има", "о којима", 2), ("тексту:\nАгенција)", "тексту: Агенција)", 1), ("из чл.\n40. и 41.", "из чл. 40. и 41.", 1),
    ("т. љ),\nм) и н)", "т. љ), м) и н)", 1), ("редовни студент, к) изјави", "редовни студент,\nк) изјави", 1),
]
# words the consolidated text must hold after 102/12 and 112/23 (read on the scans of their gazette pages)
RESULTS = {
    "102/12": ["обављају и правна лица као привредна друштва и физичка лица као предузетници (у даљем тексту: Агенција)",
               "Агенција се региструје код", "Агенције не могу од незапослених лица", "које им пружају, осим ако је ријеч о услугама посредовања ради промјене запослења",
               "(1) Завод и Агенције сарађују у интересу незапосленог лица и послодавца, ради обављања послова посредовања у запошљавању.",
               "(2) Начин и обим сарадње из става 1. овог члана регулишу се споразумом.",
               "(3) Сарадњу у смислу става 1. овог члана прати заједничка комисија, која има пет чланова и коју именује министар од представника Министарства, Завода, "
               "већинског репрезентативног синдиката, већинске репрезентативне организације послодаваца и Агенција.",
               "између оних које је понудио Завод или Агенција", "(1а) Агенције могу учествовати у реализацији програма из става 1. овог члана.",
               "учешћа Завода и Агенција у реализацији", "Завод и Агенције одређују незапослено лице из својих евиденција", "којег упути Завод и Агенције",
               "за прекршај републички орган", "лице у републичком органу"],
    "112/23": ["стећи услове за старосну пензију који се односе на минимум стажа осигурања", "у зависности од дужине проведеног времена у осигурању од незапослености",
               "е) од 30 година до навршених 35 година - 15 мјесеци", "ж) преко 35 година - 18 мјесец",
               "има до 15 година проведених у осигурању од незапослености", "има 15 и више година проведених у осигурању од незапослености",
               "не може бити нижи од 55% најниже плате"],
}
# texts inserted by 94/19 whose wording 112/23 changed later: the start of each paragraph
CHANGED_LATER = ["Поред права из члана 36. став 1.", "(1) Права из члана 36. став 1. овог закона остварују се за период", "е) од 30 година", "ж) преко 35 година",
                 "а) за незапослено лице које има до 15", "б) за незапослено лице које има 15", "(2) Износ новчане накнаде из става 1."]
LAW_NOTES = [
    "Not an official consolidated text: none was found. The text is the consolidated text of 30/10 (12 April 2010) with 102/12 (5 November 2012), 94/19 (11 November 2019) and 112/23 (22 December 2023, in force 1 January 2024) that the "
    "Employment Institute of Republika Srpska posts among its laws (zzzrs.net/propisi/zakoni), with 114/25 (29 December 2025, in force 1 January 2026) applied by hand-written edits (MH-3038).",
    "The gazette page of 30/10 was NOT read. The Institute's file does not say who consolidated it; its layout ('\"Сл. гласник РС\", бр. 30/2010 …', 'Члан 1' without a stop, 'Самостални члан Закона …') is not the gazette's, so it may come from a "
    "commercial edition. Only the law's own words were kept: that line and the reprint of 112/23 čl. 4 after čl. 72 are left out. A provision no amending act touched should be compared with the gazette before a finding on it is certified.",
    "Checked against the gazette pages of the amending acts, which the Institute posts too: every paragraph 94/19 inserts (text layer) is in the consolidated text word for word unless 112/23 changed it, and so are the results of 102/12 and "
    "112/23 (scans, read by eye). 114/25 is a scan, transcribed in scripts/corpus/transcribed/.",
    "The consolidated text drops hyphens of compounds: 'борачкоинвалидске' (čl. 13), 'међународнотехничке, просвјетнокултурне', 'дипломатскоконзуларна' (čl. 41), where 94/19 prints 'пензијско-инвалидског'. Kept as the source prints them. "
    "Spaces inside words and line breaks inside sentences of the PDF were removed (SPACES in the recipe), and Latin letters typed inside Cyrillic words are read as Cyrillic.",
    "How 114/25 was read. Čl. 2 and 11 add new items after 'законом' in čl. 3 tač. е) and after 'незапослености' in čl. 51 st. 1 tač. в): the last such word of the item, whose full stop becomes a comma. The full stop after the new last items and after "
    "the inserted paragraphs is written where the gazette leaves it outside the quotation. Čl. 9 deletes the 50-kilometre limit in čl. 43 st. 1 tač. ђ); čl. 54 st. 1 tač. м) still has it. Čl. 9, 37 and 47 were replaced whole.",
    "Kept as published: 'овог закона' in čl. 67а, 69а and 70а, added by 94/19, does not say which law it means; 'јединице локалне самоуправа' (čl. 29 st. 2); 'по овом закону'.",
    "Amendment check: the act lists of Službeni glasnik Republike Srpske 2010 to 2026 (gazette_toc.py, 29 December 2026) name only 102/12, 94/19, 112/23 and 114/25 (with a decision on its early entry into force). Not conclusive: 45, 48, 51, 130/10, "
    "50, 80, 108/12, 39, 105/14, 75, 99/16, 55, 110/18, 113/20, 3/21, 116/22, 74, 104/24. Constitutional Court decisions listed without the law's name would not show.",
]
RULEBOOK_NOTES = [
    "Bylaw of the Management Board of the Employment Institute of Republika Srpska under čl. 10 of the Zakon o posredovanju u zapošljavanju i pravima za vrijeme nezaposlenosti and čl. 19 tač. 12 of the Institute's Statute (49/16, 69/21), adopted on 19 January "
    "2026 (Broj: 01.4/0105-4-1/26), Službeni glasnik Republike Srpske 6/26 of 27 January 2026, pp. 49–52, in force on the eighth day after publication (čl. 13). It repeals the rulebook of the same title, 72/24 (čl. 12), not in corpus/.",
    "Text: the gazette pages as the Institute posts them (zzzrs.net/propisi/pravilnici), a scan without a text layer, transcribed by hand in scripts/corpus/transcribed/ (MH-3038). One gazette issue, no amendment.",
    "The three forms (Prilog 1 to 3) are the entries 'Obrazac 1' to 'Obrazac 3', one paragraph per printed line, '___' for a blank; the letterhead and the address block are written on one line each.",
    "Kept as published: the forms call the rulebook 'Правилник о условима и начину остваривања права …', not by its own title; čl. 11 st. 2 has an unnumbered closing paragraph; čl. 2 st. 3 cites 'тачка 4.' of a list printed '4)'.",
    "Amendments: the act lists of Službeni glasnik Republike Srpske to the end of December 2026 (gazette_toc.py, 29 December 2026) name none.",
]


def original(folder: Path, key: str, offline: bool) -> bytes:
    name, digest = FILES[key]
    path = folder / "raw" / f"SG_{key}.pdf"
    if offline:
        raw = path.read_bytes()
    else:
        with urlopen(Request(SITE + quote(name), headers={"User-Agent": "Mozilla/5.0 (X11; Linux x86_64)"}), timeout=60) as answer:
            raw = answer.read()
    if hashlib.sha256(raw).hexdigest() != digest:
        raise SystemExit(f"{key}: the file is not the one read in MH-3038: compare it before use")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def transcription(name: str) -> str:
    text = (HERE / "transcribed" / name).read_text(encoding="utf8")
    return "\n".join(line for line in text.splitlines() if not line.startswith("=== str."))


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–.\"“”„‘’']", "", lookalikes(text)[0]).lower()


def quoted(text: str) -> list[str]:
    """The lines of the passages an amending act prints in quotation marks."""
    return [line for passage in re.findall(r"“([^“”]*(?:“[^“”]*”[^“”]*)*)”", text) for line in passage.split("\n") if len(line) > 12]


def read_lookalikes(articles: list[dict]) -> None:
    """Latin letters inside Cyrillic words read as Cyrillic; article ids in Latin ("čl. 13a")."""
    for article in articles:
        article["article"] = article["article"].replace("а", "a")
        article["paragraphs"] = [lookalikes(p)[0] for p in article["paragraphs"]]


def write(folder: Path, meta: dict, articles: list[dict], domains: list[str]) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    old = folder / "meta.json"
    if old.exists():
        before = json.loads(old.read_text(encoding="utf8"))
        meta |= {k: before[k] for k in ("validity", "norms_partial") if k in before}
    meta["articles"] = fetch_act.count_articles(articles)
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    if not (folder / "domains.json").exists():
        legal_domains.write_domains(folder, domains, "MH-3038")
    print(f"{folder.name}: {meta['articles']} articles, {len(articles)} entries")


def law(offline: bool, now: str) -> None:
    folder = RS / LAW
    raw = {key: original(folder, key, offline) for key in ("30-10", "102-12", "94-19", "112-23", "114-25")}
    text = "\n".join(fetch_act.lines_of(raw["30-10"], "SG_30-10.pdf", "application/pdf"))
    for old, new, times in SPACES:
        if text.count(old) != times:
            raise SystemExit(f"{old!r}: {text.count(old)} times, not {times}")
        text = text.replace(old, new)
    text = text[text.index("I - ОСНОВНЕ ОДРЕДБЕ"):text.index("Самостални члан Закона")]
    articles = fetch_act.split_articles(text.strip().split("\n"))
    read_lookalikes(articles)
    two = next(a for a in articles if a["article"] == "čl. 69")   # two unnumbered paragraphs, each with its own list
    first, second = two["paragraphs"][0].split("\nДиректор Завода ће", 1)
    two["paragraphs"] = [first, "Директор Завода ће" + second]
    base = squeeze(text)
    for act, passages in RESULTS.items():
        for passage in passages:
            if squeeze(passage) not in base:
                raise SystemExit(f"{act}: not in the consolidated text: {passage}")
    amending = "\n".join(fetch_act.lines_of(raw["94-19"], "SG_94-19.pdf", "application/pdf"))
    start = amending.index("Члан 1.", amending.index("ПОСРЕДОВАЊУ У ЗАПОШЉАВАЊУ И ПРАВИМА ЗА\nВРИЈЕМЕ"))
    amending = amending[start:amending.index("02/1-021-1053/19")]
    # the running header of page 21 inside a sentence of čl. 3
    amending = re.sub(r"\s*11\.11\.2019\. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 94 21\s*", " ", amending)
    lines = quoted(amending)
    missing = [line for line in lines if squeeze(line) not in base]
    unexpected = [line for line in missing if not line.startswith(tuple(CHANGED_LATER))]
    print(f"94/19: {len(lines)} inserted lines, {len(missing)} changed by 112/23")
    if unexpected:
        raise SystemExit("94/19 texts not in the consolidated text:\n" + "\n".join(unexpected))
    edits = json.loads((HERE / "amendments" / f"rs-{LAW}.json").read_text(encoding="utf8"))
    source = squeeze(transcription("rs-zakon-o-izmjenama-i-dopunama-zakona-o-posredovanju-u-zaposljavanju-114-25.txt"))
    for edit in edits:
        for added in edit.get("paragraphs", []) or [edit.get("added") or edit.get("text") or edit.get("new")]:
            for line in filter(None, added.split("\n")):
                if squeeze(line) not in source:
                    raise SystemExit(f"{edit['by']}: not in the gazette page: {line}")
    amend.apply(articles, edits)
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit("\n".join(problems))
    meta = {
        "title": LAW_TITLE, "jurisdiction": "rs", "rank": "law",
        "gazette": "Službeni glasnik Republike Srpske 30/10, 102/12, 94/19, 112/23, 114/25",
        "source_urls": [SITE + quote(FILES[key][0]) for key in raw], "fetched_at": now, "consolidated": False, "articles": 0,
        "published": {"issue": "30/10", "date": "2010-04-12", "source": "act list of Službeni glasnik Republike Srpske 30/2010 on online.slglasnik.org (gazette_toc.py, MH-3038: '030/2010 [12. април 2010.]')"},
        "notes": LAW_NOTES,
    }
    write(folder, meta, articles, ["Pensions and social security", "Labour"])


def rulebook(offline: bool, now: str) -> None:
    folder = RS / RULEBOOK
    original(folder, "6-26", offline)
    text, *forms = re.split(r"^ПРИЛОГ \d Образац (?=\d$)", transcription("rs-pravilnik-novcana-naknada-i-pio-6-26.txt"), flags=re.M)
    articles = fetch_act.split_articles(text.strip().split("\n"))
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit("\n".join(problems))
    for form in forms:
        number, heading, *lines = form.strip().split("\n")
        articles.append({"article": f"Obrazac {number}", "heading": heading, "paragraphs": lines})
    meta = {
        "title": RULEBOOK_TITLE, "jurisdiction": "rs", "rank": "bylaw", "gazette": "Službeni glasnik Republike Srpske 6/26",
        "source_urls": [SITE + quote(FILES["6-26"][0])], "fetched_at": now, "consolidated": False, "articles": 0,
        "published": {"issue": "6/26", "date": "2026-01-27", "source": "act list of Službeni glasnik Republike Srpske 6/2026 on online.slglasnik.org (gazette_toc.py, MH-3038: '006/2026 [27. јануар 2026.]')"},
        "notes": RULEBOOK_NOTES,
    }
    write(folder, meta, articles, ["Pensions and social security", "Labour"])


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    law(args.offline, now)
    rulebook(args.offline, now)
    return 0


if __name__ == "__main__":
    sys.exit(main())
