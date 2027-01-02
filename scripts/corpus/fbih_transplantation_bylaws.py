#!/usr/bin/env python3
"""Ingests six FBiH rulebooks under the Zakon o transplantaciji organa i tkiva u svrhu liječenja (75/09) (MH-3343).

  python3 scripts/corpus/fbih_transplantation_bylaws.py [--offline] [--raw DIR] [--only KEY] [--dump]

  premises     uvjeti prostora, opreme i kadra … transplantacijsku djelatnost, 21/14, with 22/16
  brain_death  utvrđivanje moždane smrti, 59/13 (42/19 not found)
  tissue       eksplantacija, transplantacija tkiva i banke tkiva, 69/12, with Prilog 1
  banks        rad i nadzor nad bankama tkiva, 90/12
  exchange     saradnja u cilju razmjene organa i tkiva, 101/13, with Prilog 1
  cells        matične ćelije periferne krvi, 69/12, with 37/18 (88/26 not found)

Gazette pages posted by the Ministry of Health of Kanton Sarajevo. The functions are those of fbih_public_health_bylaws.py
(MH-3094) and fbih_health_services.py (MH-3095); the notes are in fbih_transplantation_bylaws_notes.py. Every run compares the
Bosnian text with the Croatian one as far as the file has it. 22/16 and 37/18 (letters drawn as outlines) and the two annexes
(page images) are typed into transcribed/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fbih_public_health_bylaws as base  # noqa: E402
from fbih_health_services import clean  # noqa: E402
from fbih_public_health_bylaws import KS, apply, block, compare, split, squash, write  # noqa: E402
from fbih_transplantation_bylaws_notes import NOTES  # noqa: E402

base.ISSUE = "MH-3343"
base.PART = re.compile(r"[IVX]+(?:\.| ?[-–—]) ?\S.*")
base.SOURCES = {
    "21-14.pdf": KS + "transpl.pdf",
    "22-16.pdf": KS + "broj022.pdf_obim_za_tranplantaciju.pdf",
    "59-13.pdf": KS + "35%2520broj%252059%2520od%252013%2520mozdana%2520smrt.pdf",
    "69-12-tissue.pdf": KS + "17%2520broj%252069%2520od%252012%2520-%2520banka%2520tkiva.pdf",
    "90-12.pdf": KS + "broj%252090%2520od%252012%2520banka%2520tkiva.pdf",
    "101-13.pdf": KS + "101.pdf",
    "69-12-cells.pdf": KS + "18%2520broj%252069%2520od%252012.pdf",
    "37-18.pdf": KS + "microsoft_word_-_broj037.pdf",
}
SLUGS = {
    "premises": "pravilnik-o-uvjetima-prostora-opreme-i-kadra-za-transplantacijsku-djelatnost",
    "brain_death": "pravilnik-o-nacinu-postupku-i-medicinskim-kriterijima-za-utvrdjivanje-mozdane-smrti",
    "tissue": "pravilnik-o-blizim-uvjetima-za-eksplantaciju-i-transplantaciju-tkiva-i-banke-tkiva",
    "banks": "pravilnik-o-radu-i-nadzoru-nad-zdravstvenim-ustanovama-s-bankama-tkiva",
    "exchange": "pravilnik-o-nacinu-ostvarivanja-saradnje-u-cilju-razmjene-organa-i-tkiva-radi-presadjivanja",
    "cells": "pravilnik-o-postupku-prikupljanja-pohranjivanja-i-upotrebe-maticnih-celija-periferne-krvi",
}
NODE = "https://mz.ks.gov.ba/node/"
AMENDING = "fbih-transplantacija-22-16-37-18.txt"


def typed(name: str) -> str:
    return (HERE / "transcribed" / name).read_text(encoding="utf8").rstrip("\n")


def under(first: str, *titles: str) -> dict[str, str]:
    """Section titles printed below `first`."""
    return {first: first, **{t: f"{first} / {t}" for t in titles}}


def same(*titles: str) -> dict[str, str]:
    return {t: t for t in titles}


def versions(text: str, start: str, number: str) -> list[str]:
    """The Bosnian text from its first division title on, and the Croatian one behind it, each with the title `start`."""
    first = text.index(f"\n{start}\n")
    second = text.index(f"\n{start}\n", first + 1)
    if text.count(f"\n{start}\n") != 2 or f"\nBroj {number}" not in text[first:second]:
        raise SystemExit(f"{start}: not two versions")
    return [text[first:second], text[second:]]


def titles_of(lines: list[str], *more: str) -> dict[str, str]:
    """Section titles of the Croatian version: lines above an article heading, or above another title, that are no text."""
    out = {t: t for t in more}
    for a, b in zip(lines, lines[1:]):
        if base.ARTICLE.fullmatch(b) and a[-1] not in ".;,:\"" and not a.isupper():
            out[a] = a
    return out


def prefix(name: str, ours: list[dict], other: list[dict], last: int, known: dict[str, str] | None = None) -> None:
    """Compares the articles the Croatian version has whole: čl. 1 to `last`."""
    if [a["article"] for a in other[:last]] != [a["article"] for a in ours[:last]] or len(other) < last:
        raise SystemExit(f"{name}: articles {len(other)}")
    compare(name, ours, other[:last], known)


def save(key: str, title: str, gazette: str, names: list[str], articles: list[dict], date: str, node: int, **more) -> None:
    write(title, "Službene novine Federacije BiH " + gazette, names, articles, NOTES[key], date, [NODE + str(node)], **more)


def amendment(articles: list[dict], act: str, name: str, title: str, number: str) -> None:
    """Applies a typed amendment and keeps its final article in amending_acts.jsonl."""
    base.read(name)
    text = typed(AMENDING)
    text = text[text.index(f"== {act}\n"):]
    text = text[:text.find("\n== ", 1)] if "\n== " in text else text
    for e in json.loads((HERE / "amendments" / f"fbih-{base.ARGS.slug}.json").read_text(encoding="utf8")):
        for p in e.get("paragraphs", []):
            if squash(p) not in squash(text):
                raise SystemExit(f"{e['by']}: not in the amending act: {p[:80]}")
    apply(articles, {act: text + "\nu roku od 48 mjeseca" if act == "22/16" else text})
    if base.ARGS.dump:
        return
    folder = base.ROOT / "corpus" / "fbih" / base.ARGS.slug
    folder.mkdir(parents=True, exist_ok=True)
    final = {"act": act, "title": title, "number": number, "article": "čl. 2", "paragraphs": [text[text.index("\nČlan 2.\n") + 9:].strip()],
             "source": base.SOURCES[name], "issue": base.ISSUE}
    (folder / "amending_acts.jsonl").write_text(json.dumps(final, ensure_ascii=False) + "\n", encoding="utf8")


def annex(articles: list[dict], name: str, heading: str) -> None:
    articles.append({"article": "Prilog 1", "heading": heading, "paragraphs": typed(name).split("\n")})


# --- 21/14, 22/16 -----------------------------------------------------------------------------------------------------------

PROGRAMMES = under("B) POSEBNI UVJETI", "1. Transplantacijski program za bubrege", "2. Transplantacijski program za gušteraču",
                   "3. Transplantacijski program jetre", "4. Transplantacijski program jetre kod djece",
                   "5. Transplantacijski program za srce", "6. Transplantacijski program za pluća",
                   "7. Transplantacijski program za tanko crijevo i multiorganske transplantacije")


def lists(text: str, first: str) -> str:
    """The two inner leads of čl. 14, 16, 18, 21, 24 and 26 begin a line of their own on the page."""
    for lead in (first, "te osiguranu stalnu dostupnost:"):
        text, n = re.subn(rf",\s{lead}", f",\n{lead}", text)
        if n != 6:
            raise SystemExit(f"{lead!r}: {n}, not 6")
    return text


def premises() -> None:
    inner = ("u pogledu prostora", "glede prostora", "te osiguranu", "Tokom svake od", "Tijekom svake od")
    bosnian, croatian = versions(clean("21-14.pdf"), "I - OPĆE ODREDBE", "01-37-1755/14")
    sections = same("1. Uvjeti u pogledu prostora i opreme", "2. Uvjeti u pogledu kadra", "A) OPĆI UVJETI") | PROGRAMMES
    articles = split(block(lists(bosnian, "u pogledu prostora mora imati:"), "I - OPĆE ODREDBE", "Broj 01-37-1755/14"), inner=inner, sections=sections)
    lines = block(lists(croatian, "glede prostora mora imati:"), "I - OPĆE ODREDBE", "Broj 01-37-1755/14")
    compare("21/14 Croatian", articles, split(lines, inner=inner, sections=titles_of(lines, "A) OPĆI UVJETI", "B) POSEBNI UVJETI")), HR_21_14)
    amendment(articles, "22/16", "22-16.pdf", "Pravilnik o izmjeni Pravilnika o uvjetima prostora, opreme i kadra, kao i postupku "
              "verifikacije zdravstvenih ustanova i laboratorija koje obavljaju transplantacijsku djelatnost", "01-37-1564/16")
    save("premises", "Pravilnik o uvjetima prostora, opreme i kadra, kao i postupku verifikacije zdravstvenih ustanova i laboratorija koje "
         "obavljaju transplantacijsku djelatnost", "21/14, 22/16", ["21-14.pdf", "22-16.pdf"], articles, "2014-03-19", 7550)


HR_21_14 = {"čl. 25": "st. 3 tač. 1: the Croatian text runs on where the Bosnian one begins a new line ('Tokom svake od navedenih godina')"}


# --- 59/13 ------------------------------------------------------------------------------------------------------------------

def brain_death() -> None:
    bosnian, croatian = versions(clean("59-13.pdf"), "I - OPĆE ODREDBE", "01-37-4084/13")
    bosnian = base.fix_once(bosnian, [("35 0 C", "35 °C"), ("36,50 C", "36,5 °C")])
    croatian = base.fix_once(croatian, [("350C", "35 °C")])
    inner = ("Odsustvo dekortikacijskog", "Test se kontrolira", "Potencijal se registrira")
    sections = same("1. Uvjeti za utvrđivanje moždane smrti", "2. Klinički pregled", "2. Potvrdni testovi")
    articles = split(block(bosnian, "I - OPĆE ODREDBE", "Broj 01-37-4084/13"), inner=inner, sections=sections)
    lines = croatian[1:].split("\n")
    prefix("59/13 Croatian (the file ends in čl. 10)", articles, split(lines, sections=titles_of(lines)), 9)
    save("brain_death", "Pravilnik o načinu, postupku i medicinskim kriterijima za utvrđivanje moždane smrti osobe čiji se organi i tkiva "
         "mogu uzimati radi presađivanja u svrhu liječenja", "59/13 (42/19 not included)", ["59-13.pdf"], articles, "2013-07-31", 7602)


# --- 69/12 (tissue) ---------------------------------------------------------------------------------------------------------

STEM = "1. Presađivanje krvotvornih matičnih ćelija"
TISSUE = same("Uvjeti prostora", "Uvjeti opreme", "Uvjeti kadra", "2. Presađivanje mišićno-koštanog tkiva", "3. Presađivanje kože",
              "4. Presađivanje srčanih zalistaka", "5. Presađivanje dijelova krvnih žila", "6. Presađivanje skupina ćelija",
              "7. Presađivanje očnog tkiva") | under(STEM, "a) Autologno presađivanje",
                                                     "b) Alogeno presađivanje KMS od srodnih darivatelja",
                                                     "c) Alogeno presađivanje od nesrodnih darivatelja")


def tissue() -> None:
    articles = split(block(clean("69-12-tissue.pdf"), "I. OPĆE ODREDBE", "Broj 01-37-4770/12"), positional=True, sections=TISSUE)
    annex(articles, "fbih-banka-tkiva-69-12-prilog-1.txt", "IZVJEŠTAJ O USKLAĐENOSTI ZA BANKU TKIVA")
    save("tissue", "Pravilnik o bližim uvjetima prostora, opreme i kadra, kao i postupku verifikacije za zdravstvene ustanove za obavljanje "
         "eksplantacije, transplantacije tkiva i zdravstvene ustanove koje obavljaju funkciju banke tkiva", "69/12", ["69-12-tissue.pdf"],
         articles, "2012-08-17", 7613, paragraphs_by_position=True)


# --- 90/12 ------------------------------------------------------------------------------------------------------------------

BANKS = same("Osiguranje kvaliteta u banci tkiva", "Čuvanje i skladištenje", "Karantena", "Zbrinjavanje otpada", "Obrada tkiva", "Ugovori",
             "Transport tkiva", "Povrat tkiva", "Neželjene pojave kod primatelja i neprikladnost", "Administrativno vođenje banke tkiva",
             "Prostorije i oprema", "Banka matičnih ćelija i krvi iz pupkovine i druge ustanove koje obrađuju krvotvorne matične ćelije",
             "Sigurnost okoline banke tkiva", "Nabavka i razmjena tkiva", "Troškovi rada banke tkiva")


def banks() -> None:
    bosnian, croatian = versions(clean("90-12.pdf", [("pohranji-vanja", "pohranjivanja"), ("pogre-šno", "pogrešno")]),
                                 "I – OPĆE ODREDBE", "01-37-6318/12")
    articles = split(block(bosnian, "I – OPĆE ODREDBE", "Broj 01-37-6318/12"), inner=("Svaka osoba s infekcijom",), sections=BANKS)
    lines = croatian[1:].split("\n")
    prefix("90/12 Croatian (the file ends in čl. 6)", articles, split(lines, sections=titles_of(lines)), 5)
    save("banks", "Pravilnik o radu i nadzoru nad zdravstvenim ustanovama ili dijelovima zdravstvenih ustanova s bankama tkiva", "90/12",
         ["90-12.pdf"], articles, "2012-10-24", 7590)


# --- 101/13 -----------------------------------------------------------------------------------------------------------------

def exchange() -> None:
    text = clean("101-13.pdf", [("Xzračenja", "X-zračenja")])
    articles = split(block(text, "I - OPĆE ODREDBE", "Broj 01-37-7190/13"))
    annex(articles, "fbih-razmjena-organa-101-13-prilog-1.txt", "POTVRDA O PRENOSU ORGANA/TKIVA IZ/U REPUBLIKU BOSNU I HERCEGOVINU/FEDERACIJU "
          "BOSNE I HERCEGOVINE U SVRHU PRESAĐIVANJA")
    save("exchange", "Pravilnik o načinu ostvarivanja saradnje sa srodnim stranim, međunarodnim i međuentitetskim organizacijama u cilju "
         "razmjene organa i tkiva radi presađivanja", "101/13", ["101-13.pdf"], articles, "2013-12-20", 7557)


# --- 69/12 (stem cells), 37/18 ----------------------------------------------------------------------------------------------

def cells() -> None:
    bosnian, croatian = versions(clean("69-12-cells.pdf"), "I. OPĆE ODREDBE", "01-37-4771/12")
    bosnian = base.fix_once(bosnian, [("- 80oC do -196oC", "-80 °C do -196 °C")])
    croatian = base.fix_once(croatian, [('liječenja\n("Službene', 'liječenja ("Službene')])
    articles = split(block(bosnian, "I. OPĆE ODREDBE", "Broj 01-37-4771/12"), positional=True,
                     sections=same("Presađivanje alogenih nesrodnih matičnih ćelija"))
    prefix("69/12 stem cells, Croatian (the file ends there)", articles, split(croatian[1:].split("\n"), positional=True), 9)
    amendment(articles, "37/18", "37-18.pdf", "Pravilnik o izmjeni Pravilnika o postupku prikupljanja, pohranjivanja i upotrebe matičnih "
              "ćelija periferne krvi", "01-37-2829/18")
    save("cells", "Pravilnik o postupku prikupljanja, pohranjivanja i upotrebe matičnih ćelija periferne krvi",
         "69/12, 37/18 (88/26 not included)", ["69-12-cells.pdf", "37-18.pdf"], articles, "2012-08-17", 7615, paragraphs_by_position=True)


ACTS = {f.__name__: f for f in (premises, brain_death, tissue, banks, exchange, cells)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in --raw instead of downloading them")
    parser.add_argument("--raw", type=Path, help="folder of the PDFs (default: raw/ in the act's folder)")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    parser.parse_args(namespace=base.ARGS)
    for key, build in ACTS.items():
        if base.ARGS.only in (None, key):
            base.ARGS.slug = SLUGS[key]
            build()
    return 0


if __name__ == "__main__":
    sys.exit(main())
