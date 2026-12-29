#!/usr/bin/env python3
"""Ingests the FBiH laws on witness protection, pardon, amnesty and the register of sexual offenders against children (MH-2824).

  python3 scripts/corpus/fbih_clemency_witnesses.py [witnesses|pardon|register|rulebook|amnesty|draft|weapons …] [--offline]

The laws are read from the Government of FBiH's registers of laws (fbih_register.py), Bosnian pages: its copies of the texts as
published, not gazette pages. The page of 48/99 prints no letter with a diacritic: AMNESTY_48_99 is its text with the
diacritics restored, checked letter by letter against the page. The rulebook 73/24 is read from the gazette pages on the site of
the Ministry of Internal Affairs of Kanton Sarajevo; its three forms are pictures there and are transcribed in FORMS. The build is
procurement.py's (build_act); the notes of each act are in fbih_clemency_witnesses_notes.py. Standard library only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
from fetch_act import ARTICLE  # noqa: E402
from fbih_clemency_witnesses_notes import NOTES  # noqa: E402

BASE = fbih_register.BASE
SOURCE = "act list of Službene novine FBiH {} on sluzbenilist.ba (gazette_toc.py, MH-2824)"
NEW_REGISTER = ("https://fbihvlada.gov.ba/bs/3-zakon-o-posebnom-registru-lica-pravomocno-osudenih-za-krivicna-djela-protiv-spolne-slobode-"
                "i-morala-prema-djeci-i-maloljetnicima-u-federaciji-bosne-i-hercegovini")
RULEBOOK = ("https://mup.ks.gov.ba/sites/default/files/2024-10/Pravilnik%20o%20na%C4%8Dinu%20vo%C4%91enja%20posebnog%20Registra%20osoba%20"
            "pravomo%C4%87no%20osu%C4%91enih%20za%20kaznena%20djela%20protiv%20spolne%20slobode%20i%20morala%20prema%20djeci%20i%20"
            "maloljetnicima%20u%20Federaciji%20Bosne%20i%20Hercegovine%20%282%29.pdf")

AMNESTY_48_99 = """ZAKON O AMNESTIJI
Član 1.
Ovim zakonom daje se oslobođenje od krivičnog gonjenja ili potpuno oslobođenje od izrečene kazne ili neizvršenog dijela kazne (u daljem tekstu: amnestija) svim osobama koje su u periodu od 1. januara 1991. godine do 22. decembra 1995. godine učinile bilo koje od kaznenih djela predviđenih u odgovarajućim krivičnim zakonima koji su se primjenjivali na teritoriji Federacije Bosne i Hercegovine (u daljem tekstu: Federacija), osim krivičnih djela protiv čovječnosti i međunarodnog prava iz glave XVI preuzetog Krivičnog zakona SFRJ, krivičnih djela definisanih u Statutu Međunarodnog suda za bivšu Jugoslaviju, te krivičnih djela: ubistvo iz člana 36., silovanje iz člana 88., zatim djela protiv dostojanstva osobe i morala iz čl. 90., 91. i 92., te teški slučajevi razbojničke krađe ili razbojništva iz člana 151., kao i člana 186. stav 2., a u vezi sa članom 182. Krivičnog zakona Republike Bosne i Hercegovine, ako je tim zakonom ili drugim odgovarajućim zakonom koji se primjenjivao na teritoriji Federacije predviđeno kažnjavanje ovih osoba za to krivično djelo.
Član 2.
Ako protiv osoba iz člana 1. ovog zakona nije pokrenut krivični postupak, postupak se neće ni pokrenuti, a ako je postupak u toku - obustavit će se.
Ako je osobi iz člana 1. ovog zakona pravosnažno izrečena kazna zatvora, oslobodit će se od izvršenja te kazne u cjelini ili u dijelu koji nije izvršen.
Član 3.
Rješenje o primjeni amnestije donosi sud pred kojim je krivični postupak u toku, odnosno koji je sudio u prvom stepenu, po službenoj dužnosti ili na prijedlog okrivljene, ili osuđene osobe ili osobe koja u korist okrivljene osobe može izjaviti žalbu.
Rješenje iz stava 1. ovog člana sud je dužan donijeti u roku od tri dana od dana stupanja na snagu ovog zakona, odnosno u roku od tri dana od prijema prijedloga.
Član 4.
Protiv rješenja o primjeni amnestije žalbu mogu izjaviti tužitelj,okrivljeni i njegov branitelj, osuđeni i osoba koja u korist okrivljenog može izjaviti žalbu u slučaju da je ona podnijela prijedlog za davanje amnestije.
Žalba protiv rješenja o primjeni amnestije ne zadržava izvršenje rješenja.
Član 5.
Ako se osoba na koju se odnosi rješenje o primjeni amnestije, nalazi u pritvoru ili na izdržavanju kazne zatvora, sud će odrediti da se odmah pusti na slobodu.
Član 6.
Na dostavljanje pismena, računanje rokova i postupak po žalbi odgovarajuće se primjenjuju odredbe Zakona o krivičnom postupku ("Službene novine Federacije BiH", broj 43/98).
Član 7.
Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u "Službenim novinama Federacije BiH".""".split("\n")

BLANK = "___"
HEAD = ["Bosna i Hercegovina", "Federacija Bosne i Hercegovine",
        "Federalno ministarstvo unutrašnjih poslova – Federalno ministarstvo unutarnjih poslova", "Broj: ___", "Datum: ___",
        "Na zahtjev: ___, (naziv, ime i prezime)", "iz ___ (ulica, općina, grad)",
        "Na osnovu člana 8. Zakona o posebnom Registru lica pravomoćno osuđenih za krivična djela protiv spolne slobode i morala prema "
        "djeci i maloljetnicima u Federaciji Bosne i Hercegovine („Službene novine Federacije BiH“, broj 13/24) i člana 10. Pravilnika o "
        "načinu vođenja posebnog Registra lica pravomoćno osuđenih za krivična djela protiv spolne slobode i morala prema djeci i "
        "maloljetnicima u Federaciji Bosne i Hercegovine izdaje se", "U V J E R E NJ E", "Da je ___, rođ. ___ godine,",
        "U mjestu ___, općina ___, država ___,", "Od oca ___ i majke ___, (djevojačko prezime)", "nastanjen-a u ___, ul. ___,"]
TAIL = ["Ovo uvjerenje se izdaje podnosiocu zahtjeva radi ___ i u druge svrhe se ne može koristiti.",
        "Taksa, u skladu sa Zakonom o administrativnim taksama, u iznosu od ___ KM naplaćena je i poništena.", "Ovlašteno lice", "M.P."]
IN_REGISTER = "općina ___, prema podacima iz Registra lica pravomoćno osuđenih za krivična djela protiv spolne slobode i morala prema djeci i "
FORMS = [
    {"article": "Obrazac broj 1", "heading": "IZVOD PODATAKA", "paragraphs": [
        "Obrazac br. 1", "___ (naziv organa koji dostavlja podatke)", "Broj:", "Datum:", "___ (naziv organa kojem se podaci dostavljaju)",
        "Na osnovu člana 4. stav (1) Pravilnika o načinu vođenja posebnog Registra lica pravomoćno osuđenih za krivična djela protiv spolne "
        "slobode i morala prema djeci i maloljetnicima u Federaciji Bosne i Hercegovine, dostavlja se", "IZVOD PODATAKA",
        "iz pravomoćne presude za lice:", "Ime i prezime: ___", "Prethodno ime i prezime (ako ga je bilo): ___",
        "Za udate, djevojačko prezime: ___", "Nadimak i lažno ime (ako ga ima): ___", "Spol: ___", "Datum rođenja: ___ godine",
        "Ime i prezime roditelja i djevojačko prezime majke: ___", "Mjesto, grad/općina i država rođenja: ___",
        "Jedinstveni matični broj: ___", "Državljanstvo: ___",
        "Prebivalište, odnosno boravište sa adresom stanovanja u vrijeme izvršenja presude: ___",
        "Naziv suda i grada/općine na čijoj se teritoriji sud nalazi: ___",
        "Za strani sud: Naziv države, broj i datum odluke prvostepenog suda koja je postala pravomoćna, odnosno odluke višeg suda ako je tom "
        "odlukom preinačena odluka prvostepenog suda: ___", "Zakonski naziv krivičnog djela: ___ (naziv, član, stav, tačka KZ FBiH)",
        "Podaci o pravnim posljedicama osude: ___",
        "Podaci značajni za fizičko prepoznavanje osuđenog, uz njegovu fotografiju u vrijeme stupanja na izdržavanje kazne zatvora i u vrijeme "
        "izlaska iz kazneno – popravne ustanove: ___", "Fotografija osuđenog sačinjena prilikom obaveznog javljanja nadležnom organu:",
        "DNK profil osuđenog:", "Datum stupanja na izdržavanje kazne zatvora: ___ godine,",
        "Datum otpuštanja sa izdržavanja kazne zatvora: ___ godine,",
        "Podaci o provođenju posebnih mjera propisanih Zakonom o posebnom Registru lica pravomoćno osuđenih za krivična djela protiv spolne "
        "slobode i morala u Federaciji Bosne i Hercegovine (“Službene novine Federacije BiH”, broj 13/24) ___", "Ovlašteno lice", "M.P."]},
    {"article": "Obrazac broj 2", "heading": "UVJERENJE", "paragraphs": [
        "Obrazac br. 2", *HEAD, IN_REGISTER + "maloljetinicima u Federaciji Bosne i Hercegovine", "N E O S U Đ I V A N — A", *TAIL]},
    {"article": "Obrazac broj 3", "heading": "UVJERENJE", "paragraphs": [
        "Obrazac br. 3", *HEAD, IN_REGISTER + "maloljetnicima u Federaciji Bosne i Hercegovine", "O S U Đ E N — A",
        "1. ___ (vrsta kazne) | ___ (visina kazne),", "2. ___ | ___,", "3. ___ | ___", *TAIL]},
]


def bare(text: str) -> str:
    return re.sub(r"\s+", "", text).translate(str.maketrans("čćžšđČĆŽŠĐ", "cczsdCCZSD"))


def amnesty_lines(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    page = fbih_register.text_lines(labour_bylaws.source(act, offline))
    if bare("".join(page)) != bare("".join(AMNESTY_48_99)):
        raise SystemExit("48/99: the text with diacritics is not the page's, letter for letter")
    return AMNESTY_48_99, []


def rulebook_lines(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = pdf_text.pdf_lines(labour_bylaws.source(act, offline), protect=ARTICLE)
    first = [i for i, line in enumerate(lines) if line.startswith("Na osnovu člana 4. stav (9) i člana 19. Zakona o posebnom Registru lica")]
    if len(first) != 1:
        raise SystemExit(f"73/24: the Bosnian text begins at {first}")
    lines = lines[first[0]:]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith("Broj 02-02-2-738/24-1"))]
    act["preamble"] = lines[0]
    out, joined = [], []
    for line in lines[lines.index("Član 1."):]:
        title = re.match(r"(\((?!\d)[^()]+\)) (?=[A-ZČĆŽŠĐ])", line)
        if out and out[-1].startswith("Član ") and title:   # the article's title and its text run together
            out += [title[1], line[title.end():]]
        elif out and line.startswith(("Registar) vodi", "Elektronsku bazu")):
            joined.append(line[:17])
            out[-1] += " " + line
        else:
            out.append(line)
    if len(joined) != 2:
        raise SystemExit(f"73/24: lines joined: {joined}")
    out, _ = fbih_register.unwrap(out, numbers=False)
    return out, []


def add_forms(act: dict, articles: list[dict]) -> list[str]:
    articles.insert(0, {"article": "preambula", "paragraphs": [act["preamble"]]})
    articles.extend(FORMS)
    return []


def register_page(name: str) -> dict:
    return {"url": BASE + name, "reader": "fbih_register", "start": "Član 1.", "amendments": []}


POSITION = {"layout": {"line_paragraphs": True}, "by_position": True}
ACTS = {
    "witnesses": {
        **register_page("2003/zakoni/48bos.htm"), "layout": {"line_paragraphs": True, "title_below": True}, "by_position": True,
        "start": "I - OPĆE ODREDBE", "end_line": "Predsjedavajući", "also": [BASE + "2003/zakoni/48hrv.htm"],
        "slug": "zakon-o-zastiti-svjedoka-pod-prijetnjom-i-ugrozenih-svjedoka", "title": "Zakon o zaštiti svjedoka pod prijetnjom i ugroženih svjedoka",
        "gazette": "Službene novine Federacije BiH 36/03", "issue": "36/03", "date": "2003-07-29"},
    "pardon": {
        **register_page("2009/zakoni/12bos.htm"), **POSITION, "start": "I - OSNOVNE ODREDBE", "end_line": "PREDSJEDAVAJUĆI",
        "also": [BASE + "2009/zakoni/12hrv.htm", BASE + "2015/zakoni/21h.html"], "slug": "zakon-o-pomilovanju", "title": "Zakon o pomilovanju",
        "gazette": "Službene novine Federacije BiH 22/09, 91/15", "issue": "22/09", "date": "2009-04-06",
        "amendments": [{"act": "91/15", "file": "91-15.html", "url": BASE + "2015/zakoni/21.html"}]},
    "register": {
        "url": NEW_REGISTER, "reader": "fbih_register", "start": "I. ", "end_line": "Predsjedavajući", "amendments": [], "layout": {},
        "slug": "zakon-o-posebnom-registru-lica-pravomocno-osudjenih-za-krivicna-djela-protiv-spolne-slobode-i-morala-prema-djeci-i-maloljetnicima-"
                "u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o posebnom Registru lica pravomoćno osuđenih za krivična djela protiv spolne slobode i morala prema djeci i maloljetnicima "
                 "u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 13/24", "issue": "13/24", "date": "2024-02-16"},
    "rulebook": {
        "url": RULEBOOK, "read": rulebook_lines, "fix": add_forms, "start": "Član 1.", "amendments": [], "layout": {}, "rank": "bylaw",
        "slug": "pravilnik-o-nacinu-vodjenja-posebnog-registra-lica-pravomocno-osudjenih-za-krivicna-djela-protiv-spolne-slobode-i-morala-prema-"
                "djeci-i-maloljetnicima-u-federaciji-bosne-i-hercegovine",
        "title": "Pravilnik o načinu vođenja posebnog Registra lica pravomoćno osuđenih za krivična djela protiv spolne slobode i morala prema djeci "
                 "i maloljetnicima u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 73/24", "issue": "73/24", "date": "2024-09-18"},
    "amnesty": {
        **register_page("1999/zakoni/zakoni%20x/zak%20o%20amnestiji%20bos.htm"), **POSITION, "read": amnesty_lines,
        "also": [BASE + "1999/zakoni/zakoni%20x/zak%20o%20amnestiji.htm"], "slug": "zakon-o-amnestiji", "title": "Zakon o amnestiji",
        "gazette": "Službene novine Federacije BiH 48/99", "issue": "48/99", "date": "1999-12-03"},
    "draft": {
        **register_page("2006/zakoni/31bos.htm"), **POSITION, "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
        "slug": "zakon-o-amnestiji-za-izbjegavanje-obaveze-sluzenja-vojnog-roka",
        "title": "Zakon o amnestiji za izbjegavanje obaveze služenja vojnog roka",
        "gazette": "Službene novine Federacije BiH 42/06", "issue": "42/06", "date": "2006-08-02"},
    "weapons": {
        **register_page("2014/zakoni/3.html"), "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d+\. ")}, "by_position": True,
        "start": "I. OPĆE ODREDBE", "end_line": "Predsjedavajući",
        "slug": "zakon-o-amnestiji-za-nedopusteno-drzanje-minsko-eksplozivnih-sredstava-i-oruzja-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o amnestiji za nedopušteno držanje minsko-eksplozivnih sredstava i oružja u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 5/14", "issue": "5/14", "date": "2014-01-22"},
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="act", help=", ".join(ACTS) + " (default: all)")
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        act = {"jurisdiction": "fbih", "notes": NOTES[key], **ACTS[key]}
        act["published"] = {"issue": act["issue"], "date": act["date"], "source": SOURCE.format(act["issue"])}
        procurement.build_act(act, args.offline)
        if act.get("by_position"):
            path = procurement.folder(act) / "meta.json"
            meta = json.loads(path.read_text(encoding="utf8"))
            meta["paragraphs_by_position"] = True
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
