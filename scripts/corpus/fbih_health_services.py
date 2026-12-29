#!/usr/bin/env python3
"""Ingests twelve FBiH bylaws on health services and health workers (MH-3095), under the Zakon o zdravstvenoj zaštiti (46/10).

  python3 scripts/corpus/fbih_health_services.py [--offline] [--raw DIR] [--only KEY] [--dump]

  emergency     hitna medicinska pomoć, 98/13, with 82/14, 51/17 and 22/19
  extra         dopunski rad zdravstvenih djelatnika (Minister), 60/12, with 45/26 (Croatian text)
  extra_doctors dopunski rad ljekara (Chamber), 15/26
  internship    pripravnički staž i stručni ispit, 99/21, with 12/22
  foreign       priznavanje pripravničkog staža i stručnog ispita iz inostranstva, 70/12
  criteria      zajednički kriteriji za licenciranje ljekara (Chamber), 15/26
  licence       postupak izdavanja licence (Minister), 82/13
  directors     uvjeti za ravnatelja zdravstvene ustanove, 77/17, with 61/21 (Croatian text)
  home          ustanova za zdravstvenu njegu u kući, 60/12
  alternative   metode i postupci alternativne medicine, 79/13
  technologies  nove zdravstvene tehnologije, 84/14
  university    naziv univerzitetska bolnica, 85/12 (100/22 not found)

The functions are those of fbih_public_health_bylaws.py (MH-3094); the notes of each act are in fbih_health_services_notes.py.
Every run compares the text taken with the Croatian or Bosnian version where a file has it (the same paragraphs, items and
numbers in each article), and the edit lists in amendments/ with the text of the amending acts. The Bosnian text of 51/17
and 22/19 is drawn as outlines: transcribed/fbih-hitna-medicinska-pomoc-51-17-22-19.txt was typed from their rendering
(render_outlines.py --text) and is compared, line by line in its numbers, with the Croatian text layer.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fbih_public_health_bylaws as base  # noqa: E402
from fbih_health_services_notes import NOTES  # noqa: E402
from fbih_pharmacy_rulebooks import fix_once  # noqa: E402
from fbih_public_health_bylaws import KS, UIP, apply, block, compare, split, text_of, write  # noqa: E402

KOM = "https://fmcbih.ba/wp/wp-content/uploads/2026/03/"
KS_PAGE = "https://mz.ks.gov.ba/propisi/propisi-ministarstva"
UIP_PAGE = "https://uip-zzh.com/zakoni-detaljno?id=5"
KOM_PAGE = "https://fmcbih.ba/"
base.ISSUE = "MH-3095"
base.SOURCES = {
    "98-13.pdf": KS + "HITNA%252098-13.pdf",
    "98-13-hr.pdf": UIP + "5_20251121_1118_pravilnik-o-uvjetima-hitna-pomoc-98-13.pdf",
    "82-14.pdf": KS + "izmjena_pravilnik_hitna_pomoc.pdf",
    "51-17.pdf": KS + "za_hitnu_broj051.pdf.pdf",
    "51-17-hr.pdf": UIP + "5_20251121_1120_pravilnik-o-uvjetima-hitna-pomoc-51-17.pdf",
    "22-19.pdf": KS + "microsoft_word_-_broj022_hitna.pdf",
    "22-19-hr.pdf": UIP + "5_20251121_1120_pravilnik-o-uvjetima-hitna-pomoc-22-19.pdf",
    "60-12-extra.pdf": UIP + "5_20251117_1020_pravilnik-o-nacinu-postupku-uvjetima-dopunskog-rada-60-12.pdf",
    "60-12-extra-bs.pdf": KS + "11%2520broj%252060%2520od%252012.pdf",
    "45-26.pdf": "https://ljktk.ba/v2/wp-content/uploads/2026/06/SluzbeneNovineFBiH45_26_81276b8_260619_085259.pdf",
    "15-26-extra.pdf": KOM + "PRAVILNIK-O-NACINU-POSTUPKU-I-UVJETIMA-KAO-I-DRUGIM-PITANJIMA-OD-ZNACAJA-ZA-ORGANIZIRANJE-I-"
                             "OBAVLJANJE-DOPUNSKOG-RADA-LJEKARA-U-ZDRAVSTVENOJ-USTANOVI-ILI-PRIVATNOJ-PRAKSI-1.pdf",
    "15-26-licensing.pdf": KOM + "PRAVILNIK-O-UTVRDJIVANJU-ZAJEDNICKIH-KRITERIJA-ZA-LICENCIRANJE-CLANOVA-LJEKARSKE_LIJECNICKE-"
                                 "KOMORE-FBIH-I-CLANOVA-KANTONALNIH_ZUPANIJSKIH-LJEKARSKIH_LIJECNICKIH-KOMORA-1.pdf",
    "99-21.pdf": UIP + "5_20251104_1446_pravilnik-o-pripravnickom-stazu-i-strucnom-ispitu-zdravstvenih-djelatnika-99-21.pdf",
    "12-22.pdf": base.FMOH + "Pravilnik%20o%20izmjeni%20Pravilnika%20o%20pripravnickom%20stazu%20i%20strucnom%20ispitu%20"
                             "zdravstvenih%20radnika%2012_22.pdf",
    "70-12.pdf": KS + "21%2520broj%252070%2520od%252012%2520-%2520pripravnicki%2520u%2520ino.pdf",
    "82-13.pdf": KS + "58%2520broj%252082%2520od%252013%2520licenca.pdf",
    "82-13-hr.pdf": UIP + "5_20251119_1329_pravilnik-o-postupku-izdavanja-licence-82-13.pdf",
    "77-17.pdf": UIP + "5_20251117_1009_pravilnik-o-uvjetima-glede-vrste-zavrsenog-fakulteta-77-17.pdf",
    "61-21.pdf": UIP + "5_20251117_1009_pravilnik-o-uvjetima-glede-vrste-zavrsenog-fakulteta-61-21.pdf",
    "60-12-home.pdf": KS + "13%2520broj%252060%2520od%252012.pdf",
    "79-13.pdf": KS + "58%2520broj%252079%2520od%252013%2520alternativna.pdf",
    "79-13-hr.pdf": UIP + "5_20251119_1325_pravilnik-o-blizim-uvjetima-aletrnativna-medicina-79-13.pdf",
    "84-14.pdf": KS + "pravilnik_nove_tehnologije.pdf",
    "84-14-hr.pdf": UIP + "5_20251121_1128_pravilnik-o-uvodjenju-novih-tehnologija-84-14.pdf",
    "85-12.pdf": KS + "broj%252085%2520od%252012%2520univerzitetske%2520bolnice.pdf",
}
SLUGS = {
    "emergency": "pravilnik-o-uvjetima-organizaciji-i-nacinu-rada-hitne-medicinske-pomoci",
    "extra": "pravilnik-o-organiziranju-i-obavljanju-dopunskog-rada-zdravstvenih-djelatnika",
    "extra_doctors": "pravilnik-o-organiziranju-i-obavljanju-dopunskog-rada-ljekara",
    "internship": "pravilnik-o-pripravnickom-stazu-i-strucnom-ispitu-zdravstvenih-radnika",
    "foreign": "pravilnik-o-priznavanju-pripravnickog-staza-i-strucnog-ispita-obavljenog-u-inostranstvu",
    "criteria": "pravilnik-o-zajednickim-kriterijima-za-licenciranje-clanova-ljekarskih-komora",
    "licence": "pravilnik-o-postupku-izdavanja-licence-kao-i-sadrzaju-i-izgledu-licence",
    "directors": "pravilnik-o-uvjetima-glede-vrste-zavrsenog-fakulteta-za-ravnatelja-zdravstvene-ustanove",
    "home": "pravilnik-o-blizim-uvjetima-za-ustanovu-za-zdravstvenu-njegu-u-kuci",
    "alternative": "pravilnik-o-obavljanju-metoda-i-postupaka-alternativne-medicine",
    "technologies": "pravilnik-o-nacinu-uvodjenja-novih-zdravstvenih-tehnologija",
    "university": "pravilnik-o-uvjetima-za-dodjelu-naziva-univerzitetska-bolnica",
}
# A line that goes on with a number, a lower-case word or a cited annex is the rest of the line before it.
WRAPS = [
    (re.compile(r"(?i)(\b(?:član(?:k?[au]|k?om|ak)?|stav(?:k?[au]|k?om|ak)?|(?:alinej|tačk|točk)(?:[aeiu]|om)|prilog(?:[au]|om)?|čl\.|st\.|"
                r"tač\.|br\.))\n(?=\(?\d)"), r"\1 "),
    (re.compile(r"(tekstu:)\n"), r"\1 "),
    (re.compile(r"\n(?=[a-zčćđšž]{2,}[ ,.])"), " "),
    (re.compile(r"(koji čine|utvrđenim u)\n(?=Prilog)"), r"\1 "),
]
# Hyphens the printer lost at a line end, put back as the same acts print the words elsewhere.
HYPHENS = [(re.compile(a), b) for a, b in (
    (r"(?i)(medicinsko)(tehničk|laboratorijsk)", r"\1-\2"), (r"(farmaceutsko)(bio[hk]emi)", r"\1-\2"),
    (r"(?i)(sestr[ae])(tehničar)", r"\1-\2"), (r"sestaratehničara", "sestara-tehničara"), (r"(prijavno)(dojavn)", r"\1-\2"),
    (r"(medicine)(specijalist)", r"\1-\2"), (r"čistonečisto", "čisto-nečisto"), (r"(naučno)(nastavn|istraživačk)", r"\1-\2"),
    (r"(obrazovno)(kulturn)", r"\1-\2"), (r"(specijalističko)(konzultativn)", r"\1-\2"), (r"dokumenti-ranog", "dokumentiranog"),
    (r"od-nosno", "odnosno"), (r"10- godišnjim", "10-godišnjim"))]


def clean(name: str, fixes: list[tuple[str, str]] = ()) -> str:
    text = re.sub(r"\n(?: *\n)+", "\n", base.RUNNING.sub("", text_of(name)))
    for pattern, new in WRAPS + HYPHENS:
        text = pattern.sub(new, text)
    return fix_once(text, list(fixes))


def sections(*lines: str) -> dict[str, str]:
    return {line: line for line in lines}


def save(key: str, title: str, gazette: str, names: list[str], articles: list[dict], date: str, pages: list[str], **more) -> None:
    write(title, gazette, names, articles, NOTES[key], date, pages, **more)


# --- 98/13, 82/14, 51/17, 22/19 ---------------------------------------------------------------------------------------------

EMERGENCY = {
    **sections(
        "1. Ustanova ili služba za hitnu medicinsku pomoć", "2. Djelokrug rada ustanove ili službe za hitnu medicinsku pomoć",
        "3. Mreža hitne medicinske pomoći", "4. Organizacija hitne medicinske pomoći u posebnim uvjetima",
        "5. Provođenje hitne medicinske pomoći", "6. Prijavno-dojavna jedinica", "7. Radnici hitne medicinske pomoći i njihovi zadaci",
        "8. Vođenje dokumentacije", "1. Uvjeti prostora", "2. Medicinsko-tehnička oprema", "3. Sredstva prevoza u hitnoj medicinskoj pomoći",
        "4. Kadar", "5. Edukacija"),
    "Dodatna edukacija": "5. Edukacija – Dodatna edukacija",
    "Kontinuirana edukacija": "5. Edukacija – Kontinuirana edukacija",
    "Troškovi edukacija": "5. Edukacija – Troškovi edukacija",
}


def headings_of(text: str) -> dict[str, str]:
    """Any line of the other version that stands above an article heading and is no text."""
    lines = text.split("\n")
    return {a: a for a, b in zip(lines, lines[1:]) if base.ARTICLE.fullmatch(b) and a[-1] not in ".;,\"" and not a.isupper()}


def emergency() -> None:
    articles = split(block(clean("98-13.pdf"), "I. OPĆE ODREDBE", "Broj 01-37-6768/13"), sections=EMERGENCY)
    croatian = block(clean("98-13-hr.pdf"), "I. OPĆE ODREDBE", "Broj 01-37-6768/13")
    compare("98/13 Croatian", articles, split(croatian, sections=headings_of("\n".join(croatian))))
    typed = (HERE / "transcribed" / "fbih-hitna-medicinska-pomoc-51-17-22-19.txt").read_text(encoding="utf8")
    amending = {"82/14": clean("82-14.pdf"), "51/17": typed[len("== 51/17\n"):typed.index("== 22/19\n")],
                "22/19": typed[typed.index("== 22/19\n") + len("== 22/19\n"):]}
    for issue, name, number in (("51/17", "51-17-hr.pdf", "01-37-3244/17"), ("22/19", "22-19-hr.pdf", "01-37-1889-1/19")):
        croatian = clean(name)
        croatian = croatian[croatian.index("\nU Pravilniku o uvjetima, organizaciji") + 1:croatian.index(f"\nBroj {number}")]
        if [base.numbers([x]) for x in amending[issue].rstrip("\n").split("\n")] != [base.numbers([x]) for x in croatian.split("\n")]:
            raise SystemExit(f"{issue}: the transcription and the Croatian text differ in lines or numbers")
    apply(articles, amending)
    save("emergency", "Pravilnik o uvjetima, organizaciji i načinu rada hitne medicinske pomoći",
         "Službene novine Federacije BiH 98/13, 82/14, 51/17, 22/19",
         ["98-13.pdf", "98-13-hr.pdf", "82-14.pdf", "51-17.pdf", "51-17-hr.pdf", "22-19.pdf", "22-19-hr.pdf"], articles, "2013-12-11", [KS_PAGE, UIP_PAGE])


# --- 60/12, 45/26 -----------------------------------------------------------------------------------------------------------

def extra() -> None:
    articles = split(block(clean("60-12-extra.pdf"), "I – TEMELJNE ODREDBE", "Broj 01-37-4342/12"), positional=True)
    bosnian = split(block(clean("60-12-extra-bs.pdf", [("7.\nZakona, i to", "7. Zakona, i to")]), "I – OSNOVNE ODREDBE", "Broj 01-37-4342/12"),
                    positional=True)
    compare("60/12 Bosnian", articles, bosnian)
    # 45/26 čl. 3 st. 2 names the comma after 'poslodavca', which comes before the new alineja 12, in words only.
    apply(articles, {"45/26": fix_once(clean("45-26.pdf"), [('"- partnerski ugovor', 'poslodavca,\n- partnerski ugovor')])})
    save("extra", "Pravilnik o načinu, postupku i uvjetima, kao i drugim pitanjima od značaja za organiziranje i obavljanje dopunskog rada "
         "zdravstvenih djelatnika u zdravstvenoj ustanovi ili privatnoj praksi", "Službene novine Federacije BiH 60/12, 45/26",
         ["60-12-extra.pdf", "60-12-extra-bs.pdf", "45-26.pdf"], articles, "2012-07-13", [UIP_PAGE, KS_PAGE], paragraphs_by_position=True)


# --- 15/26 (two acts of the Chamber) ----------------------------------------------------------------------------------------

def chamber(name: str, fixes: list[tuple[str, str]] = ()) -> str:
    """The Chamber's own copy prints 'Član 3a', 'Član 15 a' with no full stop."""
    text = re.sub(r"(?m)^Član (\d+) ?([a-z]?)$", r"Član \1\2.", text_of(name))
    for pattern, new in [*WRAPS, *HYPHENS, (re.compile(r"(?<=[a-zčćđšž])/ (?=[a-zčćđšžLŽ])"), "/")]:      # 'kantonalnih/ županijskih'
        text = pattern.sub(new, text)
    return fix_once(text, list(fixes))


def extra_doctors() -> None:
    text = chamber("15-26-extra.pdf", [
        ("KANTONALNE/ŽUPANIJSKE\nLJEKARSKE", "KANTONALNE/ŽUPANIJSKE LJEKARSKE"), ("alineje 2. i 3.ovog", "alineje 2. i 3. ovog")])
    lines = text[text.index("Član 1.\n"):].rstrip("\n").split("\n")
    articles = split(lines, positional=True, sections=sections(
        "POSTUPAK IZDAVANJA POZITIVNOG MIŠLJENJA NADLEŽNE KANTONALNE/ŽUPANIJSKE LJEKARSKE/LIJEČNIČKE KOMORE",
        "POSTUPAK I UVJETI ZA ODOBRAVANJE OBAVLJANJA DOPUNSKOG RADA", "OBAVEZE PO OSNOVU DOPUNSKOG RADA", "PRIJELAZNE I ZAVRŠNE ODREDBE"))
    save("extra_doctors", "Pravilnik o načinu, postupku i uvjetima, kao i drugim pitanjima od značaja za organiziranje i obavljanje dopunskog "
         "rada ljekara u zdravstvenoj ustanovi ili privatnoj praksi", "Službene novine Federacije BiH 15/26",
         ["15-26-extra.pdf"], articles, "2026-02-25", [KOM_PAGE], paragraphs_by_position=True)


def criteria() -> None:
    text = chamber("15-26-licensing.pdf", [("na period do\n65. godine", "na period do 65. godine"),
                                           ("za posao\n- obavljanje djelatnosti", "za posao - obavljanje djelatnosti")])
    articles = split(text[text.index("I. OPĆE ODREDBE"):].rstrip("\n").split("\n"), positional=True,
                     inner=("2) 01 - 10", "6) 1 - ", "7) 0001", "4) 001", "6) 01 - 10"), sections=sections(
        "ZNAČENJE POJMOVA", "1. Za ljekare/liječnike - državljane BiH", "2. Za ljekare/liječnike - strane državljane", "3. Za penzionisane ljekare",
        "4. Postupanje nadležne ljekarske komore po podnijetom zahtjevu za izdavanje licence"))
    save("criteria", "Pravilnik o utvrđivanju zajedničkih kriterija za licenciranje članova Ljekarske/Liječničke komore FBiH i članova "
         "kantonalnih/županijskih ljekarskih/liječničkih komora", "Službene novine Federacije BiH 15/26",
         ["15-26-licensing.pdf"], articles, "2026-02-25", [KOM_PAGE], paragraphs_by_position=True)


# --- 99/21, 12/22 -----------------------------------------------------------------------------------------------------------

def internship() -> None:
    articles = split(block(clean("99-21.pdf"), "I. - OSNOVNE ODREDBE", "Broj 05-02-5373/21"), titled=True)
    apply(articles, {"12/22": clean("12-22.pdf")})
    save("internship", "Pravilnik o pripravničkom stažu i stručnom ispitu zdravstvenih radnika", "Službene novine Federacije BiH 99/21, 12/22",
         ["99-21.pdf", "12-22.pdf"], articles, "2021-12-08", [UIP_PAGE, "https://fmoh.gov.ba/stranica/16/pripravnicki-staz-i-strucni-ispiti"])


# --- 70/12, 82/13 -----------------------------------------------------------------------------------------------------------

def foreign() -> None:
    articles = split(block(clean("70-12.pdf"), "Član 1.", "Broj 01-37-4843/12"), positional=True, inner=("Ukoliko fakultet,",))
    save("foreign", "Pravilnik o uvjetima i načinu priznavanja pripravničkog staža i stručnog ispita zdravstvenih radnika koji je obavljen i "
         "položen u inostranstvu", "Službene novine Federacije BiH 70/12", ["70-12.pdf"], articles, "2012-08-22", [KS_PAGE],
         paragraphs_by_position=True)


LICENCE = sections("1. Za zdravstvene radnike državljane BiH", "2. Za zdravstvene radnike-strane državljane",
                   "3. Za penzionisane zdravstvene radnike", "4. Postupanje komore po podnijetom zahtjevu za izdavanje licence")


def licence() -> None:
    articles = split(block(clean("82-13.pdf", [("a orиginal i", "a original i")]), "I - OPĆE ODREDBE", "Broj 01-37-5563/13"), sections=LICENCE)
    croatian = block(clean("82-13-hr.pdf"), "I - OPĆE ODREDBE", "Broj 01-37-5563/13")
    compare("82/13 Croatian", articles, split(croatian, sections=headings_of("\n".join(croatian))))
    save("licence", "Pravilnik o postupku izdavanja licence, kao i sadržaju i izgledu licence", "Službene novine Federacije BiH 82/13",
         ["82-13.pdf", "82-13-hr.pdf"], articles, "2013-10-23", [KS_PAGE, UIP_PAGE])


# --- 77/17, 61/21 -----------------------------------------------------------------------------------------------------------

def directors() -> None:
    text = clean("77-17.pdf")
    start = text.rindex("\nČlanak 1.\n(Predmet reguliranja)")
    articles = split(text[start + 1:text.index("\nBroj 06-37-5323/17", start)].split("\n"), titled=True)
    # 61/21 čl. 1: 'iza riječi "socijalne medicine" dodaje se riječ "infektologije,"'; the comma before it is the one of the text.
    apply(articles, {"61/21": clean("61-21.pdf") + "\nsocijalne medicine, infektologije, organizacije"})
    save("directors", "Pravilnik o uvjetima glede vrste završenog fakulteta zdravstvenog usmjerenja koje moraju ispuniti osobe koje konkuriraju "
         "za ravnatelja zdravstvene ustanove", "Službene novine Federacije BiH 77/17, 61/21", ["77-17.pdf", "61-21.pdf"], articles,
         "2017-10-11", [UIP_PAGE])


# --- 60/12, 79/13, 84/14, 85/12 ---------------------------------------------------------------------------------------------

def home() -> None:
    articles = split(block(clean("60-12-home.pdf"), "I. OSNOVNE ODREDBE", "Broj 01-37-4361/12"), positional=True,
                     sections=sections("Uvjeti prostora", "Uvjeti opreme", "Uvjeti kadra"))
    save("home", "Pravilnik o bližim uvjetima koje mora ispunjavati ustanova za zdravstvenu njegu u kući, kao i način njenog organiziranja",
         "Službene novine Federacije BiH 60/12", ["60-12-home.pdf"], articles, "2012-07-13", [KS_PAGE], paragraphs_by_position=True)


ALTERNATIVE = {
    **sections("1. Bliži uvjeti prostora", "2. Bliži uvjeti opreme", "3. Bliži uvjeti kadra",
               "1. Izdavanje saglasnosti za obavljanje metoda i postupaka alternativne medicine zdravstvenoj ustanovi i privatnoj praksi",
               "2. Izdavanje dozvole zdravstvenom radniku za obavljanje metoda i postupaka alternativne medicine")}


def alternative() -> None:
    articles = split(block(clean("79-13.pdf"), "I - OPĆE ODREDBE", "Broj 01-37-5341/13"), sections=ALTERNATIVE)
    croatian = block(clean("79-13-hr.pdf"), "I - OPĆE ODREDBE", "Broj 01-37-5341/13")
    compare("79/13 Croatian", articles, split(croatian, sections=headings_of("\n".join(croatian))))
    save("alternative", "Pravilnik o bližim uvjetima, načinu, postupku obavljanja metoda i postupaka alternativne medicine u zdravstvenoj "
         "ustanovi, odnosno privatnoj praksi", "Službene novine Federacije BiH 79/13", ["79-13.pdf", "79-13-hr.pdf"], articles, "2013-10-11",
         [KS_PAGE, UIP_PAGE])


def technologies() -> None:
    text = clean("84-14.pdf")
    articles = split(block(text, "I. OPĆE ODREDBE", "Broj 01-37-6574/14"), sections=sections("Izbor Komisije", "Zadatak Komisije", "Način rada Komisije"))
    croatian = clean("84-14-hr.pdf")
    body = block(croatian[croatian.index("\nTemeljem članka 130."):], "I. OPĆE ODREDBE", "Broj 01-37-6574/14")
    compare("84/14 Croatian", articles, split(body, sections=headings_of("\n".join(body))))
    annex = text[text.index("\nPrilog 1.\n") + 1:].split("\n")[1:8]
    if annex[0] != "Potrebna dokumentacija:" or not annex[6].startswith("6. "):
        raise SystemExit("84/14: Prilog 1")
    articles.append({"article": "Prilog 1", "paragraphs": ["\n".join(annex)]})
    save("technologies", "Pravilnik o načinu uvođenja novih zdravstvenih tehnologija u zdravstvenim ustanovama i privatnoj praksi, kao i postupak "
         "odobravanja korištenja zdravstvenih tehnologija", "Službene novine Federacije BiH 84/14", ["84-14.pdf", "84-14-hr.pdf"], articles,
         "2014-10-15", [KS_PAGE, UIP_PAGE])


def university() -> None:
    articles = split(block(clean("85-12.pdf"), "I - OPĆE ODREDBE", "Broj 01-37-6010/12"), positional=True)
    save("university", "Pravilnik o uvjetima koje moraju ispunjavati bolnice za dodjelu naziva univerzitetska bolnica", "Službene novine Federacije BiH 85/12 (100/22 not "
         "included)", ["85-12.pdf"], articles, "2012-10-05", [KS_PAGE], paragraphs_by_position=True)


ACTS = {f.__name__: f for f in (emergency, extra, extra_doctors, internship, foreign, criteria, licence, directors, home, alternative,
                                technologies, university)}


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
