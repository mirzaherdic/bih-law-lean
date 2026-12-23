#!/usr/bin/env python3
"""Ingests the FBiH bylaws under the Zakon o dugu, zaduživanju i garancijama u Federaciji BiH, 45/25 (MH-1091).

  python3 scripts/corpus/fbih_debt_bylaws.py [consents|records|reports|review|external|guarantees|claims|fund …] [--offline]

- consents 74/25; records 92/25; reports and review 97/25; external, guarantees and claims 98/25; fund 3/26.
Sources: the files the Federal Ministry of Finance posts (fmf.gov.ba/Content/Read/zakoni). Gazette pages with a text layer, but: the pages of
records and reports draw their letters as outlines and are read from transcriptions (scripts/corpus/transcribed/, made from
render_outlines.py), and external is the Ministry's Word text with Word's own paragraph and item numbers written in.
Tables are written one line per row, cells joined by ' | '; each is checked to hold the same characters as the text layer. The forms are
left out. --offline reads the files in raw/. Python 3 standard library and the vendored pypdf (pdf_text).
"""
import argparse
import datetime as dt
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402
from fbih_debt_bylaws_notes import NOTES  # noqa: E402
from fbih_increased_risk import section, titled  # noqa: E402
from fbih_register_bylaws import squeeze  # noqa: E402
from fbih_register_bylaws_2 import folder, raw_file  # noqa: E402
from fbih_register_bylaws_3 import fixed  # noqa: E402
from fetch_act import check_sequence, count_articles, docx_lines  # noqa: E402

FMF = "https://fmf.gov.ba/Content/Open/"
TRANSCRIBED = HERE / "transcribed"
RUNNING = re.compile(r"Broj \d+ - Strana? .*SLUŽBENE NOVINE FEDERACIJE BiH.*")


def table(old: str, *rows: str) -> tuple[str, str]:
    """A table as the text layer runs it together, and its rows; both must hold the same characters."""
    new = "".join(f"\n@line {row}" for row in rows)
    if Counter(re.sub(r"\s", "", old)) != Counter(re.sub(r"\s|\||@line", "", new)):
        raise SystemExit(f"table {old[:40]!r}: characters differ")
    return "\n" + old, new


def matrix(head: str, values: str, *labels: str) -> tuple[str, str]:
    """A premium matrix: its heads, then for each label four rates."""
    rates, rows = values, []
    for label in labels:
        rates = rates.removeprefix(label).strip()
        cells = rates.split()[:4]
        rows.append(" | ".join([label, *cells]))
        rates = rates.split(maxsplit=4)[4] if len(rates.split()) > 4 else ""
    terms = "Ročnost < 5 god. | Ročnost 5 do 10 god. | Ročnost 10 do15 god. | Ročnost 15 do 25 god."
    old = f"{head}\nStopa premije rizika " + terms.replace(" | ", "\n") + "\n" + values
    return table(old, f"{head} | Stopa premije rizika", f"| {terms}", *rows)


LIMITS = "Broj zadovoljenih limita"
ANNEX_FIXES = [
    ("rejtinga I. Predmet", "rejtinga\nI. Predmet"),
    table("Indikator\nLimit zadovoljavajuće finansijske pozicije Kanton Grad i općina\n1. Ukupni dug u odnosu na godišnji budžet < 40% < 80%\n2.\n"
          "Godišnji servis duga prema redovnim prihodima\n< 5% < 10%\n3.\nOperativni višak u odnosu na redovne prihode\n> 15% > 10%\n"
          "4. Redovni prihodi u odnosu na godišnji budžet > 80% > 70%\n5. Plaće i naknade u odnosu na ukupne rashode < 50% < 30%",
          "Indikator | Limit zadovoljavajuće finansijske pozicije", "| Kanton | Grad i općina",
          "1. | Ukupni dug u odnosu na godišnji budžet | < 40% | < 80%", "2. | Godišnji servis duga prema redovnim prihodima | < 5% | < 10%",
          "3. | Operativni višak u odnosu na redovne prihode | > 15% | > 10%", "4. | Redovni prihodi u odnosu na godišnji budžet | > 80% | > 70%",
          "5. | Plaće i naknade u odnosu na ukupne rashode | < 50% | < 30%"),
    matrix(LIMITS, "≥4 0,50% 0,60% 0,75% 0,90% 3 0,75% 0,90% 1,10% 1,30% 2 1,00% 1,20% 1,40% 1,60% ≤1 1,25% 1,50% 1,75% 2,00%", "≥4", "3", "2", "≤1"),
    ("Kreditna sposobnost nefinansijski privrednih", "@par Kreditna sposobnost nefinansijski privrednih"),
    table("Z= 1,2 × X₁ + 1,4 × X₂ + 3,3 × X₃ + 0,6 × X₄ + 1,0 × X₅ gdje je X₁ = Obrtni kapital ÷ Ukupna aktiva X₂ = Zadržana dobit ÷ Ukupna aktiva "
          "X₃ = Operativni prihod ÷ Ukupna aktiva X₄ = Tržišna vrijednost kapitala ÷ Ukupne obaveze X₅ = Prihodi od prodaje ÷ Ukupna aktiva "
          "Ako subjekt", "Z= 1,2 × X₁ + 1,4 × X₂ + 3,3 × X₃ + 0,6 × X₄ + 1,0 × X₅ gdje je", "X₁ = Obrtni kapital ÷ Ukupna aktiva",
          "X₂ = Zadržana dobit ÷ Ukupna aktiva", "X₃ = Operativni prihod ÷ Ukupna aktiva", "X₄ = Tržišna vrijednost kapitala ÷ Ukupne obaveze",
          "X₅ = Prihodi od prodaje ÷ Ukupna aktiva", "Ako subjekt"),
    ("\nPokazatelji iz stava (1)", "\n@par Pokazatelji iz stava (1)"),
    table("Kreditna sposobnost se klasifikuje prema Z-score vrijednosti: Z-score\nKreditna sposobnost\nOpis\nPremija rizika\nZ ≥ 3 Visoka\n"
          "Stabilna finansijska pozicija; vrlo nizak rizik od nelikvidnosti ili stečaja\nBazna stopa - 20%\n2,7 ≤ Z < 3 Prihvatljiva\n"
          "Zadovoljavajuća pozicija, uz rizik pogoršanja\nBazna stopa\n2,4 ≤ Z < 2,7 Granična\nFiskalno oslabljena pozicija; potrebna dodatna analiza\n"
          "Bazna stopa +10%\n1,8 ≤ Z < 2,7 Loša\nPovećan rizik nelikvidnosti i smanjena sposobnost servisiranja obaveza\nBazna stopa +20%\n"
          "Z < 1,8 Vrlo loša\nPovećan rizik nelikvidnosti i smanjena sposobnost servisiranja obaveza\nBazna stopa +30%",
          "Kreditna sposobnost se klasifikuje prema Z-score vrijednosti: Z-score | Kreditna sposobnost | Opis | Premija rizika",
          "Z ≥ 3 | Visoka | Stabilna finansijska pozicija; vrlo nizak rizik od nelikvidnosti ili stečaja | Bazna stopa - 20%",
          "2,7 ≤ Z < 3 | Prihvatljiva | Zadovoljavajuća pozicija, uz rizik pogoršanja | Bazna stopa",
          "2,4 ≤ Z < 2,7 | Granična | Fiskalno oslabljena pozicija; potrebna dodatna analiza | Bazna stopa +10%",
          "1,8 ≤ Z < 2,7 | Loša | Povećan rizik nelikvidnosti i smanjena sposobnost servisiranja obaveza | Bazna stopa +20%",
          "Z < 1,8 | Vrlo loša | Povećan rizik nelikvidnosti i smanjena sposobnost servisiranja obaveza | Bazna stopa +30%"),
    ("\n@line Kreditna sposobnost se klasifikuje", "\n@par Kreditna sposobnost se klasifikuje"),
    matrix(LIMITS, "Visoka 0,75% 0,90% 1,10% 1,30% Prihvatljiva 1,00% 1,20% 1,40% 1,60% Loša 1,50% 1,75% 2,00% 2,25% Vrlo loša 2,00% 2,25% 2,50% 2,75%",
           "Visoka", "Prihvatljiva", "Loša", "Vrlo loša"),
    table("Pokazatelj Limit zadovoljavajuće pozicije Kapitalna adekvatnost (CAR) ≥ 12% Pokrivenost loših kredita rezervacijama ≥ 80% Koeficijent "
          "likvidnost ≥ 1,0 Neto rezultat iz poslovanja ≥ 0 KM Udio NPL u ukupnim kreditima ≤ 5%",
          "Pokazatelj | Limit zadovoljavajuće pozicije", "Kapitalna adekvatnost (CAR) | ≥ 12%", "Pokrivenost loših kredita rezervacijama | ≥ 80%",
          "Koeficijent likvidnost | ≥ 1,0", "Neto rezultat iz poslovanja | ≥ 0 KM", "Udio NPL u ukupnim kreditima | ≤ 5%"),
    matrix(LIMITS, "≥4 0,50% 0,65% 0,85% 1,05% 3 0,75% 0,95% 1,15% 1,35% 2 1,00% 1,50% 1,75% 2,00% ≤1 1,25% 2,00% 2,25% 2,50%", "≥4", "3", "2", "≤1"),
]

# file: the number under FMF; start: the opening words of the preamble; end: the first words after the articles
ACTS = {
    "consents": {
        "slug": "pravilnik-o-postupku-davanja-prethodne-saglasnosti-za-zaduzivanje-i-izdavanje-garancija",
        "name": "Pravilnik o postupku davanja prethodne saglasnosti za zaduživanje i izdavanje garancija",
        "issue": "74/25", "date": "2025-09-26", "articles": 7, "file": "102665",
        "start": "Na osnovu člana 15. stav (5)", "end": "\nBroj 08-02-2-8039/25", "numbers": r"\d+\) ", "fixes": [],
    },
    "records": {
        "slug": "pravilnik-o-evidencijama-i-izvjestavanju-o-dugu-i-garancijama",
        "name": "Pravilnik o evidencijama i izvještavanju o dugu i garancijama",
        "issue": "92/25", "date": "2025-12-03", "articles": 12, "file": "102717", "transcribed": True,
        "start": "Na osnovu čl. 64., 65., 66., 70.", "end": "\nBroj 08-02-4-2337/25", "fixes": [],
    },
    "reports": {
        "slug": "pravilnik-o-izvjestavanju-i-objavljivanju-informacija-o-dugu-i-garancijama",
        "name": "Pravilnik o izvještavanju i objavljivanju informacija o dugu i garancijama",
        "issue": "97/25", "date": "2025-12-19", "articles": 9, "file": "102734", "transcribed": True,
        "start": "Na osnovu člana 72.", "end": "\nBroj 08-02-4-2337/25", "fixes": [],
    },
    "review": {
        "slug": "pravilnik-o-godisnjem-pregledu-garancija",
        "name": "Pravilnik o godišnjem pregledu jamstava",
        "issue": "97/25", "date": "2025-12-19", "articles": 11, "file": "102753",
        "start": "Na temelju članka 56. stavak (3)", "end": "\nBroj 08-02-4-2337/25",
        "fixes": [table(
            "Kategorija Opis\nVjerojatnost aktiviranja\nNizak\nDužnik uredno servisira obveze, ima stabilan prihod i pozitivan financijski rezultat; "
            "izdavatelj jamstva nije imao prethodnih plaćanja po tom jamstvu\n<10%\nUmjeren\nPostoje indikatori fiskalnog pritiska, povremena kašnjenja u "
            "servisiranju duga ili slab bonitet; dužnik je imao manja kašnjenja, izdavatelj jamstva nije plaćao obveze po tom jamstvu\n10-50%\nVisok\n"
            "Postoji kašnjenje u servisiranju duga; dužnik je nelikvidan; izdavatelj jamstva je jednom ili više puta platio obvezu po garanciji; postoje "
            "ozbiljni indikatori fiskalne nestabilnosti\n>50%\nIzvjestan\nPokrenut ili okončan postupak stečaja dužnika; dužnik je pravno nesposoban da "
            "izvršava obveze; jamstvo se smatra izvjesno aktiviranim\n100%",
            "Kategorija | Opis | Vjerojatnost aktiviranja",
            "Nizak | Dužnik uredno servisira obveze, ima stabilan prihod i pozitivan financijski rezultat; izdavatelj jamstva nije imao prethodnih "
            "plaćanja po tom jamstvu | <10%",
            "Umjeren | Postoje indikatori fiskalnog pritiska, povremena kašnjenja u servisiranju duga ili slab bonitet; dužnik je imao manja kašnjenja, "
            "izdavatelj jamstva nije plaćao obveze po tom jamstvu | 10-50%",
            "Visok | Postoji kašnjenje u servisiranju duga; dužnik je nelikvidan; izdavatelj jamstva je jednom ili više puta platio obvezu po garanciji; "
            "postoje ozbiljni indikatori fiskalne nestabilnosti | >50%",
            "Izvjestan | Pokrenut ili okončan postupak stečaja dužnika; dužnik je pravno nesposoban da izvršava obveze; jamstvo se smatra izvjesno "
            "aktiviranim | 100%")],
    },
    "external": {
        "slug": "pravilnik-o-sadrzaju-zahtjeva-i-postupku-stvaranja-vanjskog-duga",
        "name": "Pravilnik o sadržaju zahtjeva i postupku stvaranja vanjskog duga",
        "issue": "98/25", "date": "2025-12-24", "articles": 14, "file": "102736", "word": True,
        "start": "Na osnovu člana 25. stav (12)", "end": "\nBroj: 08-02-4-2337/25",
        "fixes": [("P R A V I L N I K", "PRAVILNIK")],
    },
    "guarantees": {
        "slug": "pravilnik-o-postupku-izdavanja-garancija",
        "name": "Pravilnik o postupku izdavanja garancija",
        "issue": "98/25", "date": "2025-12-24", "articles": 15, "file": "102882",
        "start": "Na osnovu člana 44. Zakona", "end": "\nBroj 08-02-4-2337/25",
        "fixes": [("\nPeriod važenja garancije ne može", "\n@line Period važenja garancije ne može")],
        "annex": {"entry": "Prilog 2", "start": "Prilog 2\nMetodologija\n", "end": "\n2106\n",
                  "heading": "Metodologija obračuna premije rizika za tražioce garancije bez kreditnog rejtinga", "fixes": ANNEX_FIXES},
    },
    "claims": {
        "slug": "pravilnik-o-postupku-naplate-potrazivanja-po-osnovu-izdatih-garancija",
        "name": "Pravilnik o postupku naplate potraživanja po osnovu izdatih garancija",
        "issue": "98/25", "date": "2025-12-24", "articles": 11, "file": "102754",
        "start": "Na osnovu člana 59. stav (5)", "end": "\nBroj 08-02-4-2337/25",
        "fixes": [table(
            "Faza Rok Radnja Dokument Faza I 10 dana Pisana opomena o dospjelom dugu\nOpomena 1\nFaza II 30 dana Druga pisana opomena uz najavu "
            "aktiviranju mjera naplate potraživanja\nOpomena 2\nFaza III 60 dana Donošenje odluke o obustavi transfera i poduzimanju mjera naplate "
            "potraživanja\nOdluka o obustavi transfera i mjerama naplate Faza IV nakon neuspjeha prethodnih mjera, a najkasnije 12 mjeseci od dana "
            "dospijeća obaveze\nDonošenje odluke o pokretanju sudskog postupka i predaja dokumentacije nadležnom pravobranilaštvu\nOdluka o pokretanju "
            "sudskog postupka",
            "Faza | Rok | Radnja | Dokument", "Faza I | 10 dana | Pisana opomena o dospjelom dugu | Opomena 1",
            "Faza II | 30 dana | Druga pisana opomena uz najavu aktiviranju mjera naplate potraživanja | Opomena 2",
            "Faza III | 60 dana | Donošenje odluke o obustavi transfera i poduzimanju mjera naplate potraživanja | Odluka o obustavi transfera i mjerama naplate",
            "Faza IV | nakon neuspjeha prethodnih mjera, a najkasnije 12 mjeseci od dana dospijeća obaveze | Donošenje odluke o pokretanju sudskog "
            "postupka i predaja dokumentacije nadležnom pravobranilaštvu | Odluka o pokretanju sudskog postupka")],
    },
    "fund": {
        "slug": "odluka-o-uspostavljanju-i-upravljanju-garancijskim-fondom",
        "name": "Odluka o uspostavljanju i upravljanju Garancijskim fondom",
        "issue": "3/26", "date": "2026-01-16", "articles": 11, "file": "102755",
        "start": "Na osnovu člana 51. stav (1)", "end": "\nV. broj 19/2026", "title": "ODLUKU", "points": True, "fixes": [],
    },
}
ITEM = re.compile(r"(?:[a-z]\)|\d+\)|-) ")


def lines_of(act: dict, raw: bytes) -> list[str]:
    if act.get("transcribed"):
        path = TRANSCRIBED / f"fbih-{act['slug']}-{act['issue'].replace('/', '-')}.txt"
        lines = [x for x in path.read_text(encoding="utf8").splitlines() if not x.startswith(("#", "=== str. "))]
    elif act.get("word"):
        lines = docx_lines(raw, word_numbering=True)
    else:
        lines = pdf_text.pdf_lines(raw)
    lines = [re.sub(r"\s+", " ", x).strip() for x in lines]
    return [x for x in lines if x and not RUNNING.fullmatch(x)]


def paragraphs_of(lines: list[str], numbers: str) -> list[str]:
    """One entry per paragraph; list items and rows ('@line') on lines of their own; other lines continue the one before."""
    out: list[str] = []
    for line in lines:
        if line.startswith("@par ") or re.match(numbers, line) or not out:
            out.append(line.removeprefix("@par "))
        elif line.startswith("@line "):
            out[-1] += "\n" + line[6:]
        else:
            out[-1] += ("\n" if ITEM.match(line) else " ") + line
    return out


def split(text: str, act: dict) -> list[dict]:
    word = act.get("title", "PRAVILNIK")
    preamble, rest = text.split(f"\n{word}\n", 1)
    head = re.compile(r"([IVX]+)\." if act.get("points") else r"(?:Član|Članak) (\d+)\.")
    title, blocks = [], []
    for line in rest.split("\n"):
        if found := head.fullmatch(line):
            blocks.append((found[1], []))
        else:
            (blocks[-1][1] if blocks else title).append(line)
    if squeeze(" ".join(title)).lower() != squeeze(act["name"].split(" ", 1)[1]).lower():
        raise SystemExit(f"title not as expected: {title}")
    articles = [{"article": "preambula", "paragraphs": [preamble.replace("\n", " ")]}]
    for number, lines in blocks:
        heading = ""
        if act.get("points"):
            heading, first = titled(lines[0])
            lines = ([first] if first else []) + lines[1:]
        articles.append({"article": f"čl. {number}", "heading": heading, "paragraphs": paragraphs_of(lines, act.get("numbers", r"\(\d+\) "))})
    return articles


def annex(page: str, spec: dict) -> dict:
    text = page[page.index("\n" + spec["start"]) + 1:]
    text = fixed(text[:text.index(spec["end"])], spec["fixes"]).removeprefix("Prilog 2\n")
    first = text.index("\nI. ")
    if squeeze(text[:first]) != squeeze(spec["heading"]):
        raise SystemExit(f"annex title: {text[:first]}")
    # a division's title and its article number ("II. Kantoni, gradovi i općine Član 2.") open a paragraph of their own
    lines = [f"@par {x}" if re.match(r"[IVX]+\. ", x) else x for x in text[first + 1:].split("\n")]
    return {"article": spec["entry"], "heading": spec["heading"], "paragraphs": paragraphs_of(lines, r"\(\d+\) ")}


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    slug, url = act["slug"], FMF + act["file"]
    raw = raw_file(slug, act["issue"].replace("/", "-") + (".docx" if act.get("word") else ".pdf"), url, offline)
    page = "\n".join(lines_of(act, raw))
    if act.get("word"):   # the cover page repeats the title
        page = page[page.index("\n" + act["start"]) + 1:]
    articles = split(fixed(section(page, act["start"], act["end"]), act["fixes"]), act)
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["articles"]:
        raise SystemExit(f"{key}: irregular sequence: {problems} ({count_articles(articles)})")
    if "annex" in act:
        articles.append(annex(page, act["annex"]))
    if "@" in "".join(p for a in articles for p in a["paragraphs"]):
        raise SystemExit(f"{key}: a mark was left in the text")
    meta = {
        "title": act["name"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": f"Službene novine Federacije BiH {act['issue']}",
        "published": {"issue": act["issue"], "date": act["date"], "source": "the act list of Službene novine FBiH (sluzbenilist.ba)"},
        "source_urls": [url], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES[key],
    }
    with (folder(slug) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder(slug) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{slug}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="ACT", choices=[*ACTS, []], help=f"{', '.join(ACTS)} (default: all)")
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
