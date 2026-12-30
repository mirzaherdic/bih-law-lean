#!/usr/bin/env python3
"""Ingests five FBiH bylaws on health insurance (MH-3096), under the Zakon o zdravstvenom osiguranju (30/97).

  python3 scripts/corpus/fbih_insurance_bylaws.py [--offline] [--raw DIR] [--only KEY] [--dump]

  abroad        upućivanje na liječenje u inostranstvo, 93/13, with 102/15, 16/19 and 22/19
  stay          zdravstvena zaštita za vrijeme boravka u inostranstvu, 31/02 (101/24 not found)
  card          uputstvo o zdravstvenoj legitimaciji, 43/14, with the annex of 47/15
  amounts       maksimalni iznosi neposrednog učešća, 21/09, with its price table
  reproduction  obim prava na biomedicinski potpomognutu oplodnju, 73/24

The functions are those of fbih_public_health_bylaws.py (MH-3094) and fbih_health_services.py (MH-3095); the notes of each act
are in fbih_insurance_bylaws_notes.py. Every run compares the Bosnian text with the Croatian one where there is one, and the
edit list with the amending acts. The table of 21/09 and the annex of 47/15 are page images, typed into transcribed/.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fbih_public_health_bylaws as base  # noqa: E402
from fbih_health_services import clean  # noqa: E402
from fbih_insurance_bylaws_notes import NOTES  # noqa: E402
from fbih_pharmacy_rulebooks import fix_once  # noqa: E402
from fbih_public_health_bylaws import KS, UIP, apply, block, compare, split, write  # noqa: E402

KS_PAGE = "https://mz.ks.gov.ba/propisi/propisi-ministarstva"
UIP_PAGE = "https://uip-zzh.com/zakoni-detaljno?id=5"
ZZO_PAGE = "https://zzofbih.ba/ino-osiguranje/"
base.ISSUE = "MH-3096"
base.SOURCES = {
    "93-13.pdf": KS + "LIJECENJE%2520U%2520INO%252093-13.pdf",
    "93-13-hr.pdf": UIP + "5_20251121_1134_pravilnik-o-upucivanju-u-inozenstvo-93-13.pdf",
    "102-15.pdf": UIP + "5_20251121_1134_pravilnik-o-upucivanju-u-inozemstvo-102-15.pdf",
    "16-19.pdf": UIP + "5_20251121_1134_pravilnik-o-upucivanju-u-inozemstvo-16-19.pdf",
    "22-19.pdf": UIP + "5_20251121_1135_pravilnik-o-uvjetima-hitna-pomoc-22-19.pdf",
    "consolidated-hr.pdf": "https://zzofbih.ba/wp-content/uploads/2023/01/"
                           "PRAVILNIK-lijecenje-u-inostranstvu-Nesluzbeni_precisceni_tekst_2022.pdf",
    "31-02.pdf": KS + "Pravilnik%2520o%2520uvjetima%2520zdravstvene%2520zastite%2520za%2520vrijeme%2520boravka%2520u%2520"
                      "inozemstvu%2520Sl.%2520N.%2520FBiH%252031-02.pdf",
    "43-14.pdf": UIP + "5_20251124_1149_naputak-o-sadrzaju-i-obliku-zdravstvene-legitimacije-43-14.pdf",
    "47-15.pdf": UIP + "5_20251124_1149_naputak-o-sadrzaju-i-obliku-zdravstvene-legitimacije-47-15.pdf",
    "47-15-annex.pdf": KS + "uputstvo_legitimacija_sa_prilogom_broj-47.pdf",
    "21-09.pdf": KS + "Odluka%2520o%2520maksimalnom%2520ucescu%2520osiguranih%2520lica%2520SlnFBiH%252021-09.pdf",
    "21-09-hr.pdf": UIP + "5_20251121_1133_odluka-o-maksimalnim-iznosima-21-09.pdf",
    "73-24.pdf": "https://fmoh.gov.ba/uploads/file_manager/4fabe6b59e84cf22cf568ca20f1fdb7f0dca8388.pdf",
}
SLUGS = {
    "abroad": "pravilnik-o-uvjetima-i-postupku-upucivanja-osiguranih-lica-na-lijecenje-u-inostranstvo",
    "stay": "pravilnik-o-uvjetima-nacinu-i-postupku-ostvarivanja-zdravstvene-zastite-za-vrijeme-boravka-u-inostranstvu",
    "card": "uputstvo-o-sadrzaju-i-obliku-zdravstvene-legitimacije",
    "amounts": "odluka-o-maksimalnim-iznosima-neposrednog-ucesca-osiguranih-lica-u-troskovima-zdravstvene-zastite",
    "reproduction": "pravilnik-o-obimu-prava-na-biomedicinski-potpomognutu-oplodnju-iz-sredstava-budzeta-federacije",
}
base.PART = re.compile(r"(?:POGLAVLJE )?[IVX]+(?:\. ?[-–]?| ?[-–—]) ?\S.*")
GAZETTE = "Službene novine Federacije BiH "


def typed(name: str) -> str:
    return (HERE / "transcribed" / name).read_text(encoding="utf8").rstrip("\n")


def save(key: str, title: str, gazette: str, names: list[str], articles: list[dict], date: str, pages: list[str], **more) -> None:
    write(title, GAZETTE + gazette, names, articles, NOTES[key], date, pages, **more)


def upper(text: str) -> str:
    """'BiH' in the capitals of a division title, so that split() reads the title; put back by `lower`."""
    return re.sub(r"(?m)^(?=.*FEDERACIJI BiH)[^a-hj-zčćđšž]*$", lambda m: m[0].replace("BiH", "BIH"), text)


def lower(articles: list[dict]) -> list[dict]:
    for a in articles:
        if "part" in a:
            a["part"] = a["part"].replace("BIH", "BiH")
    return articles


def abroad() -> None:
    text = clean("93-13.pdf", [
        ("(u daljem tekstu;\nFederacija", "(u daljem tekstu; Federacija"),
        # hyphens lost at a line end; the Croatian version prints the first, the institute's consolidated text the second
        ("ambulantnopolikliničko", "ambulantno-polikliničko"), ("stručnomedicinske", "stručno-medicinske"),
        ("tkivadonora", "tkiva-donora")])
    articles = lower(split(block(upper(text), "I - OSNOVNE ODREDBE", "Broj 01-37-6509/13")))
    croatian = clean("93-13-hr.pdf", [("(u daljnjem tekstu;\nFederacija", "(u daljnjem tekstu; Federacija"),
                                      ("ima po dva\n(2) člana", "ima po dva (2) člana")])
    compare("93/13 Croatian", articles, split(block(upper(croatian), "I. TEMELJNE ODREDBE", "Broj 01-37-6509/13")), HR_93_13)
    acts = {"102/15": clean("102-15.pdf") + "\ngama, sajber i tribun nožem\npotpunog izlječenja.\n11) osteosarkom kod djece koji se može "
            "liječiti operativnim putem.", "16/19": clean("16-19.pdf") + "\noperativnim putem.\n12) ugradnja uređaja za dugotrajnu "
            "mehaničku cirkulatornu potporu.", "22/19": clean("22-19.pdf")}
    apply(articles, acts)
    # The Federal institute's own consolidated text (Croatian) must have the same list and the same čl. 8.
    other = clean("consolidated-hr.pdf")
    if not re.search(r"\b11\) ?osteosarkom .*\s12\) ?ugradnja uređaja za dugotrajnu mehaničku cirkulatornu potporu", other):
        raise SystemExit("93/13: the institute's consolidated text has another list in čl. 5")
    eighth = other[other.index("\nČlanak 8.\n") + 11:other.index("\nČlanak 9.\n")].split("\n")
    ours = next(a for a in articles if a["article"] == "čl. 8")["paragraphs"]
    if [base.numbers([p]) for p in ours] != [base.numbers([p]) for p in eighth]:
        raise SystemExit("93/13: the institute's consolidated text has another čl. 8")
    save("abroad", "Pravilnik o uvjetima i postupku upućivanja osiguranih lica na liječenje u inostranstvo", "93/13, 102/15, 16/19, 22/19",
         ["93-13.pdf", "93-13-hr.pdf", "102-15.pdf", "16-19.pdf", "22-19.pdf", "consolidated-hr.pdf"], articles, "2013-11-22",
         [KS_PAGE, UIP_PAGE, ZZO_PAGE])


HR_93_13: dict[str, str] = {}


def stay() -> None:
    bullets = ["u radnom odnosu kod", "sa prebivalištem na teritoriji Federacije, zaposlena", "na radu u diplomatsko",
               "na službenom putovanju", "koja borave u inostranstvu po"]
    text = clean("31-02.pdf", [("zdravstve- nog", "zdravstvenog"), ("domaćin- stvima", "domaćinstvima"), ("najbli- žem", "najbližem"),
                               ("inos- transtvu", "inostranstvu")])
    # The five list marks of čl. 2 are a character the text layer gives as a control code; the text cites them as alineje.
    for i, start in enumerate(bullets):
        text = fix_once(text, [((":" if not i else ";") + (" " if f"; {start}" in text or f": {start}" in text else "\n") + start,
                                (":" if not i else ";") + "\n- " + start)])
    articles = split(block(text, "Član 1.", "Broj 01-37-3366/02"), positional=True)
    save("stay", "Pravilnik o uvjetima, načinu i postupku ostvarivanja zdravstvene zaštite za vrijeme boravka u inostranstvu",
         "31/02 (101/24 not included)", ["31-02.pdf"], articles, "2002-07-12", [KS_PAGE], paragraphs_by_position=True)


def points(lines: list[str], label: re.Pattern) -> list[dict]:
    """An act divided into numbered points: one entry per point, its further lines paragraphs or list items."""
    out: list[dict] = []
    for line in lines:
        m = label.match(line)
        if m and (m[1].isalpha() or int(m[1]) == len(out) + 1):
            out.append({"article": f"čl. {m[1]}", "paragraphs": [rest] if (rest := line[m.end():].strip()) else []})
        elif out[-1]["paragraphs"] and base.ITEM.match(line):
            out[-1]["paragraphs"][-1] += "\n" + line
        else:
            out[-1]["paragraphs"].append(line)
    return out


def card() -> None:
    text = clean("43-14.pdf")
    label = re.compile(r"(\d+)\. ")
    versions = []
    for start, end in (("\nUPUTSTVO\n", "22. maja 2014"), ("\nNAPUTAK\n", "22. svibnja 2014")):
        body = text[text.index(start):text.index(end)]
        versions.append(points(body[body.index("\n1. Pravo") + 1:body.index("\nBroj 01-37-3421/14")].split("\n"), label))
    compare("43/14 Croatian", *versions)
    articles = versions[0]
    if 'Prilog "Elektronska zdravstvena legitimacija" mijenja se u cijelosti' not in clean("47-15.pdf"):
        raise SystemExit("47/15: another change")
    base.read("47-15-annex.pdf")
    annex = typed("fbih-zdravstvena-legitimacija-47-15-prilog.txt").split("\n==\n")
    articles.append({"article": "Prilog 1", "heading": "Elektronska zdravstvena iskaznica", "paragraphs": annex})
    save("card", "Uputstvo o sadržaju i obliku zdravstvene legitimacije", "43/14, 47/15", ["43-14.pdf", "47-15.pdf", "47-15-annex.pdf"],
         articles, "2014-05-30", [UIP_PAGE, KS_PAGE], paragraphs_by_position=True)


def amounts() -> None:
    label = re.compile(r"([IVX]+)\.$")
    text = clean("21-09.pdf", [("( Prilog)", "(Prilog)"), ("• Od plaćanja participacije oslobođena", "Od plaćanja participacije oslobođena")])
    articles = points(block(text, "I.", "Predsjedavajući Doma naroda"), label)
    croatian = clean("21-09-hr.pdf", [("teks tu:\nFederacija", "tekstu: Federacija")])
    compare("21/09 Croatian", articles, points(block(croatian, "I.", "Predsjedatelj Doma naroda"), label))
    rows = typed("fbih-participacija-21-09-prilog.txt").split("\n")
    numbers = [int(m[1]) for r in rows if (m := re.match(r"(\d+) \| ", r))]
    if numbers != [n for n in range(1, 160) if n not in (16, 109, 115, 122, 144, 146, 150)]:
        raise SystemExit("21/09: the row numbers of the table")
    articles.append({"article": "Prilog", "heading": "PREGLED UČEŠĆA OSIGURANIH LICA U TROŠKOVIMA PLAĆANJA PARTICIPACIJE", "paragraphs": [
        "Redni broj | NAZIV ZDRAVSTVENE USLUGE | Maksimalan iznos participacije u KM", *rows]})
    save("amounts", "Odluka o maksimalnim iznosima neposrednog učešća osiguranih lica u troškovima korištenja pojedinih vidova zdravstvene "
         "zaštite u osnovnom paketu zdravstvenih prava", "21/09", ["21-09.pdf", "21-09-hr.pdf"], articles, "2009-04-01", [KS_PAGE, UIP_PAGE],
         paragraphs_by_position=True)


def reproduction() -> None:
    text = clean("73-24.pdf", [("reosiguranjaFederacije Bosne", "reosiguranja Federacije Bosne")])
    text = re.sub(r"(postupke|postupak|usluga|provedbe)\n(?=BMPO[.:])", r"\1 ", text)
    text = re.sub(r"\n(?=[ai] [a-zčćđšž]+ )", " ", text)
    text = re.sub(r"(godina života)\n(?=\(muškarac\))", r"\1 ", text)
    croatian = text[text.index("\nPRAVILNIK\nO OPSEGU"):]
    bosnian = text[text.index("\nPRAVILNIK\nO OBIMU"):]
    first = "POGLAVLJE I. - OPĆA ODREDBA"
    articles = split(block(bosnian, first, "Broj 02-02-4009-1/24"), titled=True)
    compare("73/24 Croatian", articles, split(block(croatian, first, "Broj 02-02-4009-1/24"), titled=True))
    save("reproduction", "Pravilnik o obimu prava na biomedicinski potpomognutu oplodnju iz sredstava budžeta Federacije Bosne i Hercegovine, "
         "način formiranja cijene pojedinačnih postupaka biomedicinski potpomognute oplodnje, kriteriji i načini ugovaranja, kao i druga pitanja "
         "od značaja za provođenje biomedicinski potpomognute oplodnje", "73/24", ["73-24.pdf"], articles, "2024-09-18",
         ["https://fmoh.gov.ba/stranica/31/lijecenje-neplodnosti-biomedicinski-pomognutom-oplodnjom"])


ACTS = {f.__name__: f for f in (abroad, stay, card, amounts, reproduction)}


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
