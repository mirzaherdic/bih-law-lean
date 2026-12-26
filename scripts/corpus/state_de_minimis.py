#!/usr/bin/env python3
"""Ingests the state decision on de minimis aid, Odluka o pravilima dodjele pomoći male vrijednosti - (de minimis pomoć) (MH-2223).

  python3 scripts/corpus/state_de_minimis.py [--offline]        --offline: split the originals in raw/

Službeni glasnik BiH 70/26 from its act page on sluzbenilist.ba (Bosnian edition). Every line is looked for in the free PDF of the
issue. The three annexes are images in both; they are transcribed below. The build is procurement.py's (build_act). Python 3
standard library and the vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja=70&NivoIzdavanja_FK=1&GodinaIzdanja=2026"
# Printed forms: one paragraph per printed line, instruction or table row; footnotes with their marks (corpus/README.md, MH-1739).
ANNEXES = [
    ("Aneks I", "IZJAVA o primljenim de minimis pomoćima", [
        "Na osnovu člana 18. Odluke o pravilima dodjele pomoći male vrijednosti - de minimis pomoći (navesti objavu u službenom listu)",
        "Naziv privrednog subjekta | ___",
        "Adresa sjedišta | ___",
        "Identifikacijski (registarski) broj | ___",
        "Izjavljujem da privredni subjekt koga predstavljam i privredni subjekti s kojima smo povezani¹ na način propisan članom 5. Odluke o pravilima "
        "dodjele pomoći male vrijednosti - de minimis pomoći u periodu od tri godine² (staviti X na odgovarajuće mjesto):",
        "□ nije/nisu primio/li de minimis pomoć",
        "□ primio/li je/su de minimis pomoć",
        "Ako je odgovor pozitivan, obavezno ispuniti sljedeću tabelu:",
        "Davalac de minimis pomoći | Namjena ili projekti za koje su odobrene de minimis pomoći | Iznos korištene de minimis pomoći u KM i EUR³ u "
        "trogodišnjem periodu: Period od datuma podnošenja izjave u prethodne tri godine",
        "1.",
        "2.",
        "3.",
        "Pod krivičnom i materijalnom odgovornošću izjavljujem da su podaci koje sam upisao/la u ovoj izjavi potpuni i istiniti.",
        "Datum podnošenja izjave: ___ 20__. godine",
        "Potpis odgovorne osobe i pečat ___",
        "¹ „Jednim privrednim subjektom“ smatraju se svi privredni subjekti, odnosno grupa povezanih privrednih subjekata koji su barem u jednom od "
        "sljedećih odnosa jedan prema drugom:\n"
        "a) određeni privredni subjekt ima većinu glasačkih prava dioničara ili članova u drugom privrednom subjektu;\n"
        "b) određeni privredni subjekt ima pravo imenovati ili smijeniti većinu članova upravnog, upravljačkog ili nadzornog tijela drugog privrednog subjekta;\n"
        "c) određeni privredni subjekt ima pravo na ostvarivanje vladajućeg utjecaja nad drugim privrednim subjektom na osnovu ugovora sklopljenog s tim "
        "subjektom ili na osnovu odredbe njegovog osnivačkog akta ili statuta;\n"
        "d) određeni privredni subjekt, koje je dioničar ili član u drugom privrednom subjektu, samo kontrolira većinu glasačkih prava dioničara ili "
        "glasačkih prava članova u tom privrednom subjektu u dogovoru s drugim dioničarima ili članovima tog subjekta.",
        "² Trogodišnji period do datuma podnošenja izjave.",
        "³ Preračunato po srednjem kursu Centralne banke BiH koji vrijedi na dan kada privredni subjekt stekne zakonsko pravo na primanje de minimis pomoći.",
    ]),
    ("Aneks II", "OBAVJEŠTENJE o dodijeljenoj de minimis pomoći", [
        "Na osnovu člana 17. Odluke o pravilima dodjele pomoći male vrijednosti - de minimis pomoći (navesti objavu u službenim novinama)",
        "1. Podaci o davaocu de minimis pomoći:",
        "Naziv | ___",
        "Adresa | ___",
        "2. Podaci o primaocu de minimis pomoći:",
        "Naziv⁴ | ___",
        "Sjedište⁵ | ___",
        "Identifikacijski broj | ___",
        "3. Podaci o de minimis pomoći:",
        "Potvrđujemo da sredstva koja se dodjeljuju:\n"
        "- dana ___ [dan dodjele de minimis pomoći]⁶\n"
        "- na osnovu ___ [pravni osnov za dodjelu de minimis pomoći]\n"
        "- u obliku⁷ ___\n"
        "- u vrijednosti od ___ KM\n"
        "- u protuvrijednosti ___ EUR⁸\n"
        "- Namjena/cilj ___\n"
        "- Instrument dodjele ___\n"
        "- Datum dodjele ___",
        "predstavljaju de minimis pomoć⁹ u smislu Odluke o pravilima dodjele pomoći male vrijednosti - de minimis pomoći (navesti objavu u službenim novinama).",
        "Mjesto i datum izdavanja ___",
        "Odgovorna osoba davaoca de minimis pomoći Potpis ___",
        "⁴ Naziv privrednog subjekta (trgovačkog društva, udruženja, ustanove ili druge pravne osobe) kojemu je dodijeljena de minimis pomoć",
        "⁵ Adresa sjedišta privrednog subjekta na kojoj obavlja registriranu djelatnost.",
        "⁶ De minimis pomoć smatra se dodijeljenom u trenutku kada je privredni subjekt u skladu s odgovarajućim aktom davaoca pomoći (program "
        "pomoći/odluka o pojedinačnoj pomoći) stekao pravo na primanje pomoći, nezavisno o datumu isplate pomoći.",
        "⁷ Naprimjer: bespovratna sredstva, porezna izuzeće, kredit pod povoljnijim uslovima, garancija, itd.",
        "⁸ Preračunato po srednjem kursu Centralne banke BiH koji vrijedi na dan kada privredni subjekt stekne zakonsko pravo na primanje de minimis pomoći.",
        "⁹ De minimis pomoć u smislu Odluke o pravilima dodjele pomoći male vrijednosti - de minimis pomoći.",
    ]),
    ("Aneks III", "EVIDENCIJA o dodijeljenim de minimis pomoćima", [
        "Naziv davaoca: ___",
        "Identifikacijski broj: ___",
        "Naziv korisnika i Identifikacijski broj | Namjena/svrha/cilj de minimis pomoći | Pravni osnov za dodjelu de minimis pomoći¹⁰ | Broj i datum akta "
        "kojim se dodjeljuje de minimis pomoć | Iznos dodijeljene de minimis pomoći KM i EUR | Instrument dodjele de minimis pomoći | Trajanje de minimis "
        "pomoći | Sektor prema klasifikaciji djelatnosti BiH 2010",
        "1 | 2 | 3 | 4 | 5 | 6 | 7 | 8",
        "¹⁰ Osnovni propis ili drugi akt davaoca pomoći koji predstavlja polazni osnov za dodjelu de minimis pomoći (zakon, uredba, program, pravilnik, "
        "odluka i dr.), navesti službene novine ako je bilo objave.",
    ]),
]


def squeeze(text: str) -> str:
    return re.sub(r'[\s"„“”\-–—]', "", text).casefold()


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act page's lines, each looked for in the PDF of the issue."""
    path = procurement.folder(act) / "raw" / "70-26.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(ISSUE))
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    printed = squeeze("".join(labour_bylaws.text_lines(act, path.read_bytes())))
    first = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu člana 6a."))
    last = next(i for i, line in enumerate(lines) if line.startswith(act["end"]))
    missing = [line for line in lines[first:last] if squeeze(line) not in printed]
    if missing:
        raise SystemExit(f"not in the PDF of the issue: {missing}")
    return lines, []


ACT = {
    "jurisdiction": "state", "rank": "bylaw",
    "slug": "odluka-o-pravilima-dodjele-pomoci-male-vrijednosti-de-minimis-pomoc",
    "title": "Odluka o pravilima dodjele pomoći male vrijednosti - (de minimis pomoć)",
    "gazette": "Službeni glasnik BiH 70/26",
    "url": "https://www.sluzbenilist.ba/page/akt/BbWe491cx5k=",
    "also": [ISSUE],
    "published": {"issue": "70/26", "date": "2026-09-22",
                  "source": "act list of Službeni glasnik BiH 70/26 on sluzbenilist.ba (gazette_toc.py, MH-2223)"},
    "read": read, "start": "POGLAVLJE I - OPĆE ODREDBE", "end": "VM broj 158/26", "amendments": [],
    "notes": [
        "Decision of the Council of Ministers of BiH, VM broj 158/26 of 2. 7. 2026, adopted under čl. 6a st. 2 of the Zakon o sistemu državne pomoći u BiH (10/12, "
        "39/20) with the approval of the State Aid Council. Službeni glasnik BiH 70/26 (22. 9. 2026). čl. 22 puts it in force on the day of adoption, "
        "2. 7. 2026, before its publication.",
        "Text as published: the act page on sluzbenilist.ba (Bosnian edition); every line was found in the free PDF of the issue, quotation marks, dashes and spaces apart.",
        "Aneks I (declaration, čl. 18), Aneks II (notice, čl. 17) and Aneks III (register, čl. 19) are images on the act page; transcribed by hand, footnotes "
        "after the form with the numbers printed (1 to 10 through the three annexes), empty table rows left out, '___' for a blank.",
        "It repeals no act and has no transitional provision.",
        "Kept as printed: čl. 6 st. 1 'u Bosni i Hercegovini (u daljnjem tekstu Bosna i Hercegovina)'; čl. 5 tač. f 'tački e) alineja 1. do 4.' for its items 1) to 4); "
        "čl. 14 st. 2 'stavu (1) alineja 1)' and 'alineja 2)' for the items of st. 1 tač. b; Aneks I 'koje je dioničar', Aneks II 'porezna izuzeće'.",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 70/26 to 90/26 (22. 12. 2026) on 2026-12-26: none.",
    ],
}


def add_annexes() -> None:
    path = procurement.folder(ACT) / "articles.jsonl"
    with path.open("a", encoding="utf8") as f:
        for name, heading, paragraphs in ANNEXES:
            f.write(json.dumps({"article": name, "heading": heading, "paragraphs": paragraphs}, ensure_ascii=False) + "\n")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    add_annexes()
    return 0


if __name__ == "__main__":
    sys.exit(main())
