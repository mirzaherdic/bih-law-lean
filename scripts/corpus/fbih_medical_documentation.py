#!/usr/bin/env python3
"""Ingests the FBiH rulebook on the form and content of the basic medical documentation, 61/18 with 72/22 (MH-2180).

  python3 scripts/corpus/fbih_medical_documentation.py [--offline] [--dump]

Source: gazette pages posted by the Institute of Public Health of FBiH. 61/18 has a text layer with the Bosnian, Croatian and
Serbian articles; the Bosnian one is taken and compared with the other two on every run. Prilog 1 is Bosnian only: its text pages are
read line by line (the indents tell a new line from a wrapped one), and what is taken from its page images was transcribed by hand
(transcribed/…-prilog.txt). 72/22 was read on the page, as its text layer lacks č, ć, š, ž, đ and the Cyrillic: the edits are
compared with what the layer has. Standard library.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fbih_pharmacy_rulebooks import dump  # noqa: E402
from fetch_act import ARTICLE, ROOT, count_articles, download  # noqa: E402

BASE = "https://www.zzjzfbih.ba/wp-content/uploads/"
URLS = {"61-18.pdf": BASE + "2018/10/FMZ-Pravilnici-medicinska-dokumentacija-sl-N-61-18-ilovepdf-compressed.pdf",
        "72-22.pdf": BASE + "2022/11/1-Pravilnik-o-dopuni-Prav.-o-obliku-i-sadrzaju-osnovne-med.dok_Sl.n.FBiH-br.-72-22.pdf"}
TITLE = "Pravilnik o obliku i sadržaju osnovne medicinske dokumentacije"
SLUG = "pravilnik-o-obliku-i-sadrzaju-osnovne-medicinske-dokumentacije"
IMAGES = HERE / "transcribed" / f"fbih-{SLUG}-61-18-72-22-prilog.txt"
EDITS = HERE / "amendments" / f"fbih-{SLUG}.json"
VERSIONS = {"bs": ("I. OPŠTE ODREDBE", "Član", "\nBroj 01-37-3575-1/18"), "hr": ("I. OPĆE ODREDBE", "Članak", "\nBroj 01-37-3575-1/18"),
            "sr": ("I. ОПШТЕ ОДРЕДБЕ", "Члан", "\nБрој 01-37-3575-1/18")}
ITEM = re.compile(r"(?:(?:[a-z]|\d{1,2})\)|-) \S")
TEXT_PAGES = (15, 16, 17, 19, 20, 21, 27, 28, 29, 64)   # gazette pages of Prilog 1 with a text layer
FIRST_PAGE = 11
COLUMNS = (59.5, 305.0)   # left edges of the two columns
# Titles of the documents, as printed in bold at the left edge.
TITLES = ("Zdravstveni karton pacijenata u porodičnoj medicini", "Zdravstveni karton medicine rada", "Zdravstveni karton predškolskog djeteta",
          "Zdravstveni karton školskog djeteta", "Zdravstveni karton studenata", "Zdravstveni karton žene", "Stomatološki karton", "Protokol bolesnika",
          "Matična knjiga lica smještenih u bolničkoj zdravstvenoj ustanovi", "Historija bolesti", "Temperaturno-terapijsko-dijetetska lista", "Lista anestezije",
          "Otpusno pismo", "Lista kliničkog puta pacijenta", "Karton zdravstvene njege", "Karton akušerske njege",
          "Knjiga evidencije o potrošnji opojnih droga u zdravstvenim ustanovama", "Knjiga evidencije o sterilizaciji")
# Transcribed documents and the document each follows in the gazette.
AFTER = {"KARTON KORISNIKA CENTRA ZA MENTALNO ZDRAVLJE": "Stomatološki karton", "DOKUMENTI ZA VOĐENJE EVIDENCIJA U POLIVALENTNOJ PATRONAŽI": "Karton zdravstvene njege"}
SPLIT = {"- datum posjete prve ponovne": "- datum posjete\nprve\nponovne",   # lines of their own that are indented as wrapped ones
         "Plan zdravstvene njege Potrebe porodilje (problemi)": "Plan zdravstvene njege\nPotrebe porodilje (problemi)"}
NOTES = [
    "Rulebook of the Federal Minister of Health under čl. 42 st. 2 of the Zakon o evidencijama u oblasti zdravstva (37/12; "
    "corpus/fbih/zakon-o-evidencijama-u-oblasti-zdravstva), Službene novine Federacije BiH 61/18 of 3. 8. 2018 (act 1173), in force on the eighth day "
    "after publication (čl. 10), 11. 8. 2018, applied from 1. 1. 2019. Amended by 72/22 of 9. 9. 2022 (act 1603; made by the minister, signed 'Po ovlašćenju "
    "Vlade Federacije BiH' by the Prime Minister), in force 17. 9. 2022, applied from 1. 1. 2023 (72/22 čl. 2).",
    "Text: gazette pages posted by the Institute of Public Health of the Federation of BiH (scripts/corpus/fbih_medical_documentation.py). The Bosnian text "
    "of the articles of 61/18 is taken; the script checks on every run that the Croatian and the Serbian text have the same articles, paragraphs, list items and "
    "numbers. The enacting clause and the signature are left out.",
    "72/22, gap in the source: both posted copies (zzjzfbih.ba, zzjzks.ba) start on gazette p. 49, so p. 48 with the Bosnian title and the Bosnian text of items "
    "1) to 3) of čl. 4 st. 1 tač. j) was not read. These three items are taken from the contents page of the amendment's own annex (p. 50, in Bosnian, in "
    "capitals) and written in small letters like items 4) to 14); the whole Croatian text on p. 49 has the same three items, with 'kronične' for 'hronične'. The rest of the Bosnian text "
    "was read on the page, as the text layer lacks the letters with diacritics.",
    "Amendments: 72/22 only, in the act lists of Službene novine FBiH 2018–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih "
    "--match 'MEDICINSK\\w* DOKUMENTACIJ'; read 2026-12-26, MH-2180; issues whose page lists no act and whose PDF was not conclusive are not covered: "
    "2018/090, 2019/059, 061, 2022/004, 005). Applied by amend.py (scripts/corpus/amendments/fbih-<slug>.json). 72/22 čl. 1 adds the items 1) to 14) in tač. j) and "
    "leaves its comma ('j) karton zdravstvene njege,'). The gazette prints no consolidated text.",
    "'Prilog 1' (61/18 pp. 15 to 64; 72/22 pp. 50 to 68) has one paragraph per document, its title first and each printed line on a line of its own. Text pages: 15 to 17, "
    "19 to 21, 27 to 29, 64. Transcribed from page images: the card of a user of a mental health centre (pp. 22 to 26), the list of the visiting nurses' forms (p. 30) and "
    "the two lists of the nursing forms added by 72/22 (pp. 50 and 57). Drawn lines are written ___. The first bullet on p. 29 ('lični podaci i podaci o osiguranju') is "
    "a sign the font lacks, written '-'.",
    "Forms printed as images, not ingested. 61/18: p. 18, attachment to the card of a preschool child ('PRILOG KARTONA: Praćenje ranog rasta i razvoja djece uzrasta 0-6 "
    "godina-rana detekcija prema razvojnim bihevioralnim skalama', under it 'Doktor medicine u službi za zdravstvenu zaštitu djece (0-6 godina: Radi validacije procjene/popunjene "
    "skale i skoriranje, rezultate upisuje u prilog kartona i ulaže u karton djeteta'); PAT 1 pp. 31 to 34, PAT 2 pp. 35 and 36, PAT 3 pp. 37 and 38, PAT 4 pp. 39 and 40, PAT 5 "
    "pp. 41 and 42, PAT 6 pp. 43 and 44, PAT 7 pp. 45 and 46, PAT 8 pp. 47 and 48, PAT 9 pp. 49 and 50, PAT 10 pp. 51 and 52, PAT 11 pp. 53 and 54, PAT 12 p. 55; plan of visiting "
    "care p. 56, protocol of planned visits p. 57, statement refusing a visit p. 58, report and analysis of an incident pp. 59 and 60, recommendation to a centre for social work p. 61, "
    "health status of the local community p. 62, list of participants p. 63.",
    "72/22, not ingested: PRIM 1 p. 51, PRIM 2 p. 52, PRIM 3 p. 53, a doctor's order for an intervention ('Nalog liječnika za intervenciju medicinske sestre/tehničara u primarnoj "
    "zdravstvenoj zaštiti', p. 54, without a mark and not named in čl. 4), PRIM 4 p. 55, PRIM 5 p. 56, S/T 1 to S/T 6 pp. 58 to 63, S/T 7 pp. 64 and 65, S/T 8 p. 66, S/T 9 p. 67, S/T 10 p. 68.",
    "Kept as printed: 'slijedeća' (čl. 4), 'iz tačke b) stav (1) ovog člana' (čl. 4 st. 2 to 5), 'u skladu sa propisima o zdravstvenoj zaštiti i Zakonu o arhivskoj građi' (čl. 8); in Prilog 1 "
    "'ustanovma', 'esposobnost', 'poliježu', 'Krvna gupa', 'Podaci i zdravstenoj ustanovi', 'flourozu', 'Endodonski', 'zajecnici' and the repeated lines on the menopause in the card for women.",
]


def split(text: str, word: str) -> list[dict]:
    heading = re.compile(rf"{word} (\d+)\.")
    articles: list[dict] = []
    part = ""
    for line in text.split("\n"):
        if re.match(r"[IVX]+\. ", line) and line.isupper():
            part = line
        elif m := heading.fullmatch(line):
            articles.append({"article": f"čl. {m[1]}", "part": part, "heading": "", "paragraphs": []})
        else:
            a = articles[-1]
            if not a["heading"]:   # '(Predmet)', the text of the article sometimes on the same line
                a["heading"], line = re.fullmatch(r"(\([^)]*\)) ?(.*)", line).groups()
                if not line:
                    continue
            if a["paragraphs"] and ITEM.match(line) and ("\n" in a["paragraphs"][-1] or a["paragraphs"][-1].endswith(":")):   # not 'iz točke' / 'b) stavak (1)'
                a["paragraphs"][-1] += "\n" + line
            elif a["paragraphs"] and not line.startswith(f"({len(a['paragraphs']) + 1}) "):   # a line the layout step broke off ('br.' / '49/06 …')
                a["paragraphs"][-1] += " " + line
            else:
                a["paragraphs"].append(line)
    return articles


def shape(article: dict) -> tuple[list[int], list[str]]:
    return [p.count("\n") for p in article["paragraphs"]], re.findall(r"\d+", "\n".join(article["paragraphs"]))


def read(text: str) -> list[dict]:
    start, found = 0, {}
    for key, (first, word, last) in VERSIONS.items():
        begin = text.index(f"\n{first}\n", start) + 1
        end = text.index(last, begin)
        found[key], start = split(text[begin:end], word), end
    if [a["article"] for a in found["bs"]] != [f"čl. {n}" for n in range(1, 11)]:
        raise SystemExit("irregular article sequence")
    for key in ("hr", "sr"):
        for a, b in zip(found["bs"], found[key], strict=True):
            if a["article"] != b["article"] or shape(a) != shape(b):
                raise SystemExit(f"{key} {a['article']}: {shape(a)} / {shape(b)}")
    return found["bs"]


def annex_lines(raw: bytes) -> list[str]:
    """The printed lines of the text pages of Prilog 1, wrapped lines joined."""
    pages = pdf_text.page_lines(raw)
    out: list[str] = []
    inside = False
    for number in TEXT_PAGES:
        for line in pages[number - FIRST_PAGE][2]:
            text = line.text.strip()
            if "SLUŽBENE NOVINE FEDERACIJE BiH" in text:
                continue
            if text == "Sadržaj osnovne medicinske dokumentacije":
                inside = True
                continue
            if text == "1174":
                inside = False
            if not inside:
                continue
            offset = line.x0 - max(c for c in COLUMNS if line.x0 > c - 3)
            if text.startswith("lični podaci i podaci o osiguranju"):   # its bullet is a sign the font lacks
                out.append("- " + text)
            elif offset < 3 and not any(t.startswith(text) for t in TITLES) and not text.startswith("Ovaj karton") or 35 < offset < 45:
                out[-1] = pdf_text.join(out[-1], text)
            else:
                out.append(text)
    return [SPLIT.get(x, x).replace(pdf_text.SOFT_HYPHEN, "") for x in out]


def transcribed() -> dict[str, str]:
    out: dict[str, list[str]] = {}
    for line in IMAGES.read_text(encoding="utf8").splitlines():
        if line.startswith("== "):
            name = line[3:]
            out[name] = [name]
        elif line and not line.startswith(("#", "===")):
            out[name].append(line)
    return {k: "\n".join(v) for k, v in out.items()}


def annex(raw: bytes) -> dict:
    documents: list[list[str]] = []
    for line in annex_lines(raw):
        if len(documents) < len(TITLES) and line == TITLES[len(documents)]:
            documents.append([line])
        else:
            documents[-1].append(line)
    if len(documents) != len(TITLES):
        raise SystemExit(f"Prilog 1: {TITLES[len(documents)]} not found")
    images, out = transcribed(), []
    for title, document in zip(TITLES, documents, strict=True):
        out.append("\n".join(document))
        out += [images.pop(name) for name, after in AFTER.items() if after == title]
    return {"article": "Prilog 1", "heading": "Sadržaj osnovne medicinske dokumentacije", "paragraphs": out + list(images.values())}


def check_edits(text: str, edits: list[dict]) -> None:
    """The text layer of 72/22 drops the letters with diacritics: compare the rest. Items 1) to 3) are in the Croatian text only."""
    def plain(s: str) -> str:
        return re.sub(r"[^0-9A-Za-z()]", "", re.sub(r"[čćžšđČĆŽŠĐ]", "", s))
    layer = plain(text)
    for e in edits:
        added = e["new"].split("\n")[1:]
        croatian = plain("\n".join(added[:3]).replace("hronične", "kronične"))
        if len(added) != 16 or plain("\n".join(added[3:])) not in layer or croatian not in layer:
            raise SystemExit(f"{e['by']}: not in the text layer")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading them")
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "fbih" / SLUG
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    raw = {}
    for name, url in URLS.items():
        path = folder / "raw" / name
        if not args.offline:
            path.write_bytes(download(url)[0])
        raw[name] = path.read_bytes()
    text = {name: "\n".join(pdf_text.pdf_lines(data, ARTICLE)) for name, data in raw.items()}
    articles, edits = read(text["61-18.pdf"]), json.loads(EDITS.read_text(encoding="utf8"))
    check_edits(text["72-22.pdf"], edits)
    amend.apply(articles, edits)
    articles.append(annex(raw["61-18.pdf"]))
    if args.dump:
        dump([{"part": "", **a} for a in articles])
        return 0
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "bylaw", "gazette": "Službene novine Federacije BiH 61/18, 72/22",
        "source_urls": list(URLS.values()),
        "fetched_at": old["fetched_at"] if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
        "published": {"issue": "61/18", "date": "2018-08-03", "source": "act list of Službene novine FBiH 61/18 on sluzbenilist.ba (gazette_toc.py, MH-2180)"},
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
