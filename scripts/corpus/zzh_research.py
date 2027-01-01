#!/usr/bin/env python3
"""Ingests the research law of Županija Zapadnohercegovačka and its two rulebooks (MH-3186).

  python3 scripts/corpus/zzh_research.py [--issues DIR]

Whole issues of Narodne novine Županije Zapadnohercegovačke from the Assembly's archive, entered as a guest (zzh_pay_base.archive),
checked by SHA-256 and kept in raw/; --issues takes them from a folder instead (zzh-YYYY-N.pdf).

- Zakon o znanstvenoistraživačkoj djelatnosti, 7/98 (item 62, pp. 327-332): a scan whose OCR text layer garbles č, ć, ž, š and đ, so the
  text is transcribed from the page images (scripts/corpus/transcribed/) and compared here with the OCR layer, letter for letter with the
  diacritics folded: a difference longer than a few letters (a word left out, added or changed) stops the recipe.
- Pravilnik on the register of scientific organisations, 22/15 (item 328, pp. 706-709): text layer (zzh_gazette.py); its form, p. 709, is
  an image cut in strips and is written out here.
- Pravilnik on the classification of scientific fields, 14/17 (item 363, pp. 535-540): text layer.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402
import zzh_education_other as other  # noqa: E402
import zzh_gazette  # noqa: E402
import zzh_pay_base  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

JURISDICTION, GAZETTE, ARCHIVE = zzh_pay_base.JURISDICTION, zzh_pay_base.GAZETTE, zzh_pay_base.ARCHIVE
TRANSCRIBED = "canton-zapadnohercegovacki-zakon-o-znanstvenoistrazivackoj-djelatnosti-7-98.txt"
LONGEST_SLIP = 4   # letters in a row that the OCR of 7/98 misreads
SIGNATURE = "Bosna i Hercegovina"


def fold(text: str) -> str:
    """Letters and digits only, without diacritics; the OCR's 'ð' (č) and '5' (š) read as c and s."""
    text = text.lower().replace("ð", "c").replace("5", "s").replace("đ", "d")
    return re.sub(r"[^a-z0-9]", "", "".join(c for c in unicodedata.normalize("NFD", text) if not unicodedata.combining(c)))


def law(raw: bytes) -> list[dict]:
    lines = other.transcription(TRANSCRIBED)
    rows = [pdf_text.unmark(r.full) for r in zzh_gazette.rows(raw) if 27 <= r.page <= 32]
    start = next(i for i, ln in enumerate(rows) if ln.startswith("I. OSNOVNE ODREDBE"))
    end = next(i for i, ln in enumerate(rows) if i > start and ln.startswith(SIGNATURE))
    ours, ocr = fold("".join(lines)), fold("".join(rows[start:end]))
    for op, a, b, c, d in difflib.SequenceMatcher(None, ours, ocr, autojunk=False).get_opcodes():
        if op != "equal" and max(b - a, d - c) > LONGEST_SLIP:
            raise SystemExit(f"7/98: transcription and OCR layer differ: {ours[max(0, a - 20):b + 20]!r} / {ocr[max(0, c - 20):d + 20]!r}")
    return other.scanned_articles(lines)


def cut(raw: bytes, title: str) -> tuple[list[zzh_gazette.Row], dict]:
    """The act's rows, from the first line of its title to the signature, and the column edges of the issue."""
    rows = zzh_gazette.rows(raw)
    start = next(i for i, r in enumerate(rows) if r.text == title)
    end = next(i for i, r in enumerate(rows) if i > start and r.text.startswith(SIGNATURE))
    return rows[start:end], zzh_gazette.column_edges(rows)


FORM = {"article": "Obrazac", "heading": "OBRAZAC REGISTRA ZNANSTVENIH ORGANIZACIJA", "paragraphs": ["Str. 1."] + [
    f"{n}. | {name} | ___" for n, name in enumerate((
        "Redni broj", "Naziv, sjedište i kontakt podatci", "Naziv i sjedište osnivača", "Privatna ili javna znanstvena organizacija",
        "Podatci o vrsti ustanove", "Podatci o čelniku (ime, prezime, titula, funkcija, datum stupanja na funkciju i trajanje mandata)",
        "Broj i datum rješenja o ispunjenju uvjeta za početak rada i odobrenju obavljanja djelatnosti",
        "Šifra djelatnosti prema klasifikacijskoj djelatnosti", "Naziv, broj i datum akta o osnivanju te datum početka rada",
        "Podatci o znanstvenim područjima i poljima u kojima se obavlja znanstvena djelatnost", "Statusne promjene",
        "Prestanak rada (naziv tijela koje je donijelo odluku, broj i datum akta o prestanku rada)", "Napomene"), 1)
] + ["___ Ovlaštena osoba"]}


def register(raw: bytes) -> list[dict]:
    rows, edges = cut(raw, "O POSTUPKU UTVRĐIVANJA UVJETA,")
    articles = zzh_gazette.build(rows, edges).articles
    for a in articles:   # build() keeps a run of '(1)', '(2)' paragraphs in one entry
        a["paragraphs"] = [p for entry in a["paragraphs"] for p in re.split(r"\n(?=\(\d+\) )", entry)]
    return articles + [FORM]


AREA = re.compile(r"\d\. (?=[A-ZČĆŽŠĐ]{2})")
NEW_LINE = re.compile(r"\d+\.\d+\.(\d+\.)? ?|(Polja|Grane):$")
# spaces the text layer puts inside or leaves out of words
SPACING = [("proj ektiranje", "projektiranje"), ("3.01.2.citologija", "3.01.2. citologija")]


def classification(raw: bytes) -> list[dict]:
    """Čl. 3 has one entry per area ('1. PODRUČJE PRIRODNIH ZNANOSTI'), after its opening words; fields and branches are its lines."""
    rows, _ = cut(raw, "O KLASIFIKACIJI ZNANSTVENIH")
    out: list[dict] = []
    for text in (pdf_text.unmark(r.full) for r in rows[2:]):
        article = re.fullmatch(r"Članak (\d)\.", text)
        if article:
            out.append({"article": f"čl. {article[1]}", "paragraphs": []})
            continue
        entries = out[-1]["paragraphs"]
        if not entries or (AREA.match(text) and out[-1]["article"] == "čl. 3"):
            entries.append(text)
        elif AREA.match(text) or NEW_LINE.match(text) or re.match(r"8\.\d\. ", entries[-1].split("\n")[-1]):
            entries[-1] += "\n" + text   # the last case: the fields listed under an interdisciplinary field (8.1. …)
        else:
            entries[-1] += " " + text
    for wrong, right in SPACING:
        hits = [(a, i) for a in out for i, p in enumerate(a["paragraphs"]) if wrong in p]
        if len(hits) != 1:
            raise SystemExit(f"14/17: {wrong!r} found {len(hits)} times")
        a, i = hits[0]
        a["paragraphs"][i] = a["paragraphs"][i].replace(wrong, right)
    return out


CHECKED = (
    "Amendment check (2027-01-01, MH-3186): the gazette's yearly indexes to 2019 (mpiuzzh.gov.ba/Kronoloska_kazala.aspx; that of 2016 is partly "
    "garbled) and the text of the issues 2017, 2018 and 2020 to 27/25 (guest archive of skupstina-zzh.ba), searched for the act's title words: no act "
    "amending, correcting or repealing it. ")
LATEST = "Issues of the last 365 days are for subscribers and were not read."
SOURCE = ("Source: the whole issue in the guest archive of the Assembly of Županija Zapadnohercegovačka (skupstina-zzh.ba, NarodneNovineApp; "
          "corpus/SOURCES.md), PDF pages {pages}. ")
ACTS = {
    "zakon-o-znanstvenoistrazivackoj-djelatnosti": {
        "title": "Zakon o znanstvenoistraživačkoj djelatnosti", "rank": "law", "issue": "7/98", "date": "1998-06-16", "read": law,
        "sha256": "715e7ca377e5b7634ee3a9bd2319c761ffb4db8b40b55df3086cb4752b72efde", "by_position": True,
        "notes": [
            "As published in 7/98 of 16. 6. 1998 (item 62, pp. 327–332; adopted 26. 5. 1998, Broj: 01-X-110/98; proclaimed by the Župan's decision of "
            "29. 5. 1998, Broj: Ž-343/98, printed above it under the same item and left out here). In force on the eighth day from publication (čl. 48).",
            SOURCE.format(pages="27 to 32") + "A scan: its OCR text layer garbles č, ć, ž, š, đ and some words, so the text is transcribed from "
            f"renderings of each column (scripts/corpus/transcribed/{TRANSCRIBED}) and compared with the OCR layer letter for letter, diacritics "
            "folded: no word is missing, added or different.",
            CHECKED + "29/20 and 26/22 (rulebooks on the ministry's posts) name the law in lists of laws to know, without a gazette number. " + LATEST,
            "The articles' paragraphs are not numbered: cited by position. 'Redak' in čl. 39 st. 2 to 5 is an indent of its st. 1.",
            "Printed as published: 'Zanstvenoistraživačku' (čl. 10), 'nanjmanje', 'kadra:' and 'savjetnika;' (čl. 24 st. 2), 'podrazumjeva' and "
            "'ocijenu' (čl. 24 st. 3), 'Uvjet za izbor su' (čl. 26 st. 2), 'odgovrajuće' (čl. 31 st. 1), 'pribavljano' (čl. 35 st. 1), "
            "'znanstenoistraživačkom' (čl. 37 st. 1), 'namijenjana' (čl. 39 st. 1), 'redaka 2.' (čl. 39 st. 4). Čl. 28 st. 1 speaks of a "
            "'znanstveni savjetnik', st. 2 of a 'znanstveni suradnik'. Words the page sets without a visible space are separated ('u pravilu,za' "
            "čl. 11, 'objavila obavlja' čl. 30, 'njega obavlja' čl. 42).",
            "Čl. 45 sets the fines in DEM.",
        ]},
    "pravilnik-o-postupku-utvrdjivanja-uvjeta-sadrzaju-i-nacinu-vodjenja-registra-znanstvenih-organizacija": {
        "title": "Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja registra znanstvenih organizacija", "rank": "bylaw",
        "issue": "22/15", "date": "2015-09-11", "read": register,
        "sha256": "12df06ad0b73785e957f1d30c817d2cd5a23448830749ab91fa900ec000162ff",
        "notes": [
            "As published in 22/15 of 11. 9. 2015 (item 328, pp. 706–709; Broj: 07-01-84-4/15, signed 9. 9. 2015). Made by the Minister of Education, "
            "Science, Culture and Sport under čl. 13 st. (3) of the Zakon o znanstvenoistraživačkoj djelatnosti (7/98) and čl. 52 st. (2) of the "
            "Zakon o organizaciji tijela uprave (9/06). In force on the eighth day from publication (čl. 21).",
            SOURCE.format(pages="2 to 5") + "Text layer, read with scripts/corpus/zzh_gazette.py. The form of the Register (čl. 9 st. (4)), p. 709, is an "
            "image: the entry 'Obrazac' is transcribed from it, one paragraph per row, '___' for a blank; the image is coarse (491 x 622 pixels), and "
            "its words were read with the help of čl. 8.",
            CHECKED + LATEST,
            "Printed as published: two chapters numbered V. (before čl. 18 and čl. 20); 'podatci' beside 'podaci'; 'izvori financiranja' (čl. 14 e)); the "
            "form's row 8 'prema klasifikacijskoj djelatnosti', where čl. 8 h) has 'prema klasifikaciji djelatnosti'.",
        ]},
    "pravilnik-o-klasifikaciji-znanstvenih-podrucja-polja-i-grana": {
        "title": "Pravilnik o klasifikaciji znanstvenih područja, polja i grana", "rank": "bylaw", "issue": "14/17", "date": "2017-08-30",
        "read": classification, "sha256": "d66f504ab78dad752ee43fe1dc7aca655b4c49b6d480c10daa767afe95f6ce4c",
        "notes": [
            "As published in 14/17 of 30. 8. 2017 (item 363, pp. 535–540; Broj: 07-01-542-2/17, signed 30. 8. 2017). Made by the Minister of Education, "
            "Science, Culture and Sport under čl. 155 g) of the Zakon o visokom obrazovanju (10/09) and čl. 63 st. (3) of the Zakon o organizaciji "
            "tijela uprave (9/06), not under the research law. In force on the eighth day from publication (čl. 4).",
            SOURCE.format(pages="39 to 44") + "Text layer. Čl. 3 is one list: it is kept as its opening words and one entry per area (1 to 8), the fields "
            "('Polja') and branches ('Grane') as lines; the article itself numbers no paragraph.",
            CHECKED + LATEST,
            "Printed as published: the fields' marks have one digit ('1.1.'), their branches' two ('1.01.1.') up to 4.3 and in 5.1 to 5.6, and one "
            "elsewhere ('4.4.1.'); fields 8.1 to 8.5 list no 'Grane'; 'tehnologinja' (4.5), 'interdiscipinarna' (6.6.7), "
            "'makroekonomija; mikroekonomija' under one mark (5.02.5); semicolons missing at some line ends.",
        ]},
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--issues", type=Path, help="folder with the issues already downloaded (zzh-YYYY-N.pdf)")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        folder = ROOT / "corpus" / JURISDICTION / slug
        name = f"zzh-{act['date'][:4]}-{act['issue'].split('/')[0]}.pdf"
        path = folder / "raw" / name
        if not path.exists():
            path.parent.mkdir(parents=True, exist_ok=True)
            number = act["issue"].split("/")[0]
            path.write_bytes((args.issues / name).read_bytes() if args.issues else zzh_pay_base.archive(act["date"][:4], number))
        raw = path.read_bytes()
        if hashlib.sha256(raw).hexdigest() != act["sha256"]:
            raise SystemExit(f"{path}: not the file read in MH-3186 (SHA-256)")
        articles = act["read"](raw)
        check_sequence([a for a in articles if a["article"] != "Obrazac"])
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": act["rank"], "gazette": f"{GAZETTE} {act['issue']}",
            "published": {"issue": act["issue"], "date": act["date"], "source": "the issue's masthead"},
            "source_urls": [ARCHIVE], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": count_articles(articles), "notes": act["notes"] + [f"SHA-256 of the issue: {act['sha256']}."],
        }
        if act.get("by_position"):
            meta["paragraphs_by_position"] = True
        target = folder / "meta.json"
        if target.exists():
            previous = json.loads(target.read_text(encoding="utf8"))
            meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        target.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
