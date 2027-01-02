#!/usr/bin/env python3
"""Ingests the 17 rulebooks of the Securities Commission of FBiH on voluntary pension funds, all in 97/17 (MH-3245).

  python3 scripts/corpus/fbih_pension_fund_rulebooks.py [147 … 163] [--offline]

The acts are named by the number of their PDF, komvp.gov.ba/dokument/<number>: the Commission's own text of each rulebook, with
a text layer, not the gazette page. Forms printed after the signature are left out and named in the notes. Sources and
checksums: corpus/sources/fbih--pensions.md. The build is procurement.py's (build_act). --offline reads raw/. Python 3 standard library and
the vendored pypdf.
"""
import argparse
import hashlib
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
URL = "https://www.komvp.gov.ba/dokument/"
LAW = "the Zakon o dobrovoljnim penzijskim fondovima (104/16, corpus/fbih/zakon-o-dobrovoljnim-penzijskim-fondovima)"
OPENINGS = {"Uvodne odredbe", "Uvodna odredba", "Opće odredbe", "I - OPŠTE ODREDBE", "Član 1."}   # the first line after the act's title

# number of the PDF: slug, title, the Commission's number, articles, SHA-256; joins: lines a page break splits off the line above;
# corrections: headings printed in a form the splitter does not know; split: paragraphs printed '2)'; titled: titles that end in a full stop; notes: on this act only
ACTS = {
    147: ("pravilnik-o-uslovima-za-clanstvo-u-upravi-i-nadzornom-odboru-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondovima",
          "Pravilnik o uslovima za članstvo u upravi i nadzornom odboru društva za upravljanje dobrovoljnim penzijskim fondovima",
          2483, 10, "67c9f1eff119652ac01ba7990055a6ce7d4ba581f867f64bcafabe885da26efc", {"split": {"čl. 7": r"2\) Strane"}, "notes": [
        "Numbering kept as printed: the first paragraph of čl. 5 has no number and is cited as st. 1 ('iz stava (1) tačka a) do d)', čl. 5 st. 2); čl. 7 st. 2 is printed '2)'.",
        "Left out: the annex, a questionnaire for candidates ('Obrazac: UPITNIK ZA KANDIDATA …'), the form of čl. 7 st. 1 k."]}),
    148: ("pravilnik-o-bankama-depozitarima-dobrovoljnih-penzijskih-fondova",
          "Pravilnik o bankama depozitarima dobrovoljnih penzijskih fondova",
          2743, 35, "3931b26a1ea6d116a5bb3116c64f5931216edfa12b37afbd62d49d9690f4c8d5", {"joins": ("545. sjednici",), "titled": (
        "Obavještavanje o utvrđenim nepravilnostima i/ili nezakonitostima u poslovanju fonda i posebni izvještaji o vrednovanju imovine fonda.",
        "Postupanje društva za upravljanje i banke depozitara kada je banci depozitaru ukinuto ili poništeno rješenje kojim je izdata dozvola, odnosno odobrenje na izbor banke depozitara."),
        "notes": [
        "Left out: the annex, a form for the depositary's report on valuation and departures from the investment structure (čl. 25 st. 3).",
        "Printed as they are: 'U cjenovniku iz stava (2) ovog člana' inside st. 2 itself (čl. 3), and the points of čl. 5 st. 3, where c) states the condition that b) announces."]}),
    149: ("pravilnik-o-dozvoljenim-ulaganjima-i-dodatnim-ogranicenjima-ulaganja-dobrovoljnog-penzijskog-fonda",
          "Pravilnik o dozvoljenim ulaganjima i dodatnim ograničenjima ulaganja dobrovoljnog penzijskog fonda",
          2481, 22, "84f033b6d63b433e71a0ac50d72907d71e576c8dfd17b60ff119656c2f8c6638", {"joins": ("(2), (3) i (4) ovog člana,", "Zakona,"), "notes": [
        "Printed as they are: 'iz člana (3) tačka v) Zakona' (čl. 6 st. 1), 'iz stava 57. stav(1) Zakona' (čl. 21 st. 2)."]}),
    150: ("pravilnik-o-izdavanju-dozvole-za-rad-i-sticanju-kvalificiranog-udjela-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondovima",
          "Pravilnik o izdavanju dozvole za rad i sticanju kvalificiranog udjela društva za upravljanje dobrovoljnim penzijskim fondovima",
          2486, 8, "fc2216d45da765fb856e7c4e5a6e95bbc9fdb2d2a3072483a820425014e65cbb", {"notes": ["Numbering kept as printed: čl. 5 has st. (1) and (3) and no (2); its st. 3 cites 'stava 2. tačka c) ovog člana', which does not exist."]}),
    151: ("pravilnik-o-izdavanju-dozvole-za-upravljanje-i-davanju-saglasnosti-na-prospekt-dobrovoljnog-penzijskog-fonda",
          "Pravilnik o izdavanju dozvole za upravljanje i davanju saglasnosti na prospekt dobrovoljnog penzijskog fonda",
          2485, 9, "5c2d68b09a4e0409682d93264793021157cd8ef6d0298df9e931f70343da7b17", {"joins": ("Zakona o Komisiji", "Zakona, svaka objava"), "notes": []}),
    152: ("pravilnik-o-sadrzaju-rokovima-i-obliku-izvjestaja-dobrovoljnih-penzijskih-fondova-i-drustava-za-upravljanje-dobrovoljnim-penzijskim-fondovima",
          "Pravilnik o sadržaju, rokovima i obliku izvještaja dobrovoljnih penzijskih fondova i društava za upravljanje dobrovoljnim penzijskim fondovima",
          2487, 12, "9f420f4f1ab9cb4ae2da4876acbebeb36c3b4255212216332839dc7073e6a40d", {"corrections": {"Član l.": "Član 1."}, "notes": [
        "The heading of čl. 1 is typed with the letter l ('Član l.'); it is read as 1.",
        "Left out: the annexes, which are tables and forms: the chart of accounts for funds (Kontni okvir), the four basic financial statements (Prilog 1 to 4) and the special reports (Prilog A to K of čl. 9)."]}),
    153: ("pravilnik-o-nacinu-vrsenja-nadzora-nad-drustvom-za-upravljanje-dobrovoljnim-penzijskim-fondom",
          "Pravilnik o načinu vršenja nadzora nad društvom za upravljanje dobrovoljnim penzijskim fondom",
          2475, 18, "1d1dffe2a7a981ea5a6f642484dda97f90f0db07eacf88e8512be42938bcfe01", {"joins": ("1. ovog člana, obustavit",), "notes": [
        "Čl. 2 cites the Zakon o upravnom postupku as 2/98 and 48/99 and the rulebook on supervision of the securities market 23/05, which is not in the corpus."]}),
    154: ("pravilnik-o-obracunu-neto-vrijednosti-imovine-dobrovoljnog-penzijskog-fonda",
          "Pravilnik o obračunu neto vrijednosti imovine dobrovoljnog penzijskog fonda",
          2479, 22, "8efb10a35cfaf63f24c6d32d348790d5c7990da22597c259172cc2832dabc823", {"joins": ("(5) i (10) ovog",), "notes": [
        "Left out: the annexes Prilog 1 to 3, forms of the depositary's daily report (čl. 21 st. 3).",
        "Printed as it is: 'u skladu sa odredbama iz čl. (9) i (11) ovog pravilnika' (čl. 13 st. 11)."]}),
    155: ("pravilnik-o-obracunu-naknade-drustvu-za-upravljanje-i-o-obracunu-prinosa-dobrovoljnog-penzijskog-fonda",
          "Pravilnik o obračunu naknade društvu za upravljanje i o obračunu prinosa dobrovoljnog penzijskog fonda",
          2482, 9, "77d5f9af379f57de238b96378c28cf531f9b1c10442ea02acd27037934076731", {"notes": ["The formula of čl. 8 st. 2 is one line of text in the source; its indices ('t', 't-1') are printed there as subscripts."]}),
    156: ("pravilnik-o-postupku-naknade-stete-clanovima-dobrovoljnog-penzijskog-fonda-i-ili-dobrovoljnom-penzijskom-fondu",
          "Pravilnik o postupku naknade štete članovima dobrovoljnog penzijskog fonda i/ili dobrovoljnom penzijskom fondu",
          2480, 18, "a4c5b5f3e0209b1f415ff4588c8ae495359d7b5a9a07603da14bee876da79ddf", {"notes": ["Čl. 15 st. 2 has a second, unnumbered paragraph; it is kept in st. 2."]}),
    157: ("pravilnik-o-prestanku-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondom-i-prenosu-prava-upravljanja",
          "Pravilnik o prestanku društva za upravljanje dobrovoljnim penzijskim fondom i prenosu prava upravljanja",
          2474, 17, "f69e601060762a85599dced4f5eb65ac7d644cf04cd5d77d3ff428966441ea22", {"joins": ("545. sjednici", "- u daljem tekstu: Zakon), drugi"), "split": {"čl. 3": r"2\) Društvo"}, "notes": [
        "Čl. 3 prints its paragraphs as '1)' and '2)' and cites them as 'stava 1. ovog člana'."]}),
    158: ("pravilnik-o-promociji-dobrovoljnih-penzijskih-fondova",
          "Pravilnik o promociji dobrovoljnih penzijskih fondova",
          2488, 10, "a6e0fee191331d2992c6b7b5416d4428ec45a358810b404ed255b2367df9fec4", {"notes": ["The preamble names the law 'Zakona o dobrovoljnim mirovinskim fondovima', the Croatian form of its title."]}),
    159: ("pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-dobrovoljnih-penzijskih-fondova",
          "Pravilnik o sadržaju i načinu vođenja registra dobrovoljnih penzijskih fondova",
          2484, 7, "a851667790c834c10ab61761677a7492154d8e2460525b606271a890e525a7f3", {"notes": [
        "Numbering kept as printed: čl. 3 has two paragraphs (2); the second is on what is published. Čl. 6 st. 1 has two further unnumbered paragraphs.",
        "Left out: the annex, the form DPF for the data of čl. 3 (čl. 4 st. 2)."]}),
    160: ("pravilnik-o-statusnim-promjenama-dobrovoljnih-penzijskih-fondova",
          "Pravilnik o statusnim promjenama dobrovoljnih penzijskih fondova",
          2476, 14, "a0207d864bdd1a885a962e14cde958475680788fa73eb22c5d60d466b3eec234", {"corrections": {"Član11.": "Član 11."}, "notes": [
        "Printed as they are: two articles with the title '(obavijest o pripajanju)', čl. 11 and 12 (čl. 11 stands under 'Obavijest o preoblikovanju, pripajanju i podjeli' and speaks of a closed fund), and 'o namjeravanom pripajanju' in čl. 13 st. 2, which is on division."]}),
    161: ("pravilnik-o-ugovoru-o-clanstvu-prospektu-i-zastiti-korisnika-usluga-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondovima",
          "Pravilnik o ugovoru o članstvu, prospektu i zaštiti korisnika usluga društva za upravljanje dobrovoljnim penzijskim fondovima",
          2742, 35, "5c2a8daefa0c846a585fa30b2b5c34de726b391adc83ffc489d2bef547e7d367", {"joins": ("545. sjednici",), "corrections": {"Član 4": "Član 4."}, "notes": [
        "Left out: the annex, the form of the membership contract (čl. 4 st. 2), whose 13 articles are mostly blanks to fill in."]}),
    162: ("pravilnik-o-uslovima-i-poslovanju-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondom",
          "Pravilnik o uslovima i poslovanju društva za upravljanje dobrovoljnim penzijskim fondom",
          2477, 50, "aa3efd5fce85be27eb78d36681d4826e6be4e7d4fc755990a1d7084a9b5320d7", {"joins": ("104/16) i člana 12.", "Fond), na način da", "(5) ovog člana.", "d) i e) ovog člana."), "corrections": {"Član13.": "Član 13."}, "notes": [
        "Numbering kept as printed: čl. 25 has two paragraphs (2) and čl. 47 two paragraphs (3).",
        "Left out: the annex, the form of the report on own funds (čl. 7 st. 1, which calls it 'prilog 2.'; only one annex is printed)."]}),
    163: ("pravilnik-o-registru-clanova-dobrovoljnog-penzijskog-fonda",
          "Pravilnik o registru članova dobrovoljnog penzijskog fonda",
          2478, 8, "18f06ec6123c1e57ee03634e24aedd241a2a35b2a42cdeba651d38baf39abb4b", {"notes": ["The title is printed 'DOBROVOLJNOG PENZIJSOG FONDA'; 'penzijskog' is written here."]}),
}

TEXT = re.compile(r"^(\(?\w{1,2}\)|-|Član |[IV]+ - )|[.,;:)]$")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The lines of the articles; the preamble is put aside for fix()."""
    raw = labour_bylaws.source(act, offline)
    if hashlib.sha256(raw).hexdigest() != act["sha256"]:
        raise SystemExit(f"{act['slug']}: the PDF has changed")
    lines = labour_bylaws.text_lines(act, raw)
    first = next(i for i, x in enumerate(lines) if x.startswith("Na osnovu"))
    last = next(i for i, x in enumerate(lines) if x.startswith("Broj: 01- 02- "))
    out: list[str] = []
    joined = 0
    for line in lines[first:last]:
        if line.startswith(act["joins"]):
            out[-1] += " " + line
            joined += 1
        else:
            out.append(act["corrections"].get(line, line))
    if joined != len(act["joins"]) or not all(x in lines for x in act["corrections"]):
        raise SystemExit(f"{act['slug']}: {joined} lines joined, or a correction not found")
    title = next(i for i, x in enumerate(out) if re.match(r"PRAVILNIK|Pravilnik ", x))
    act["preamble"] = " ".join(out[:title])
    out = out[next(i for i, x in enumerate(out) if x in OPENINGS):]
    lines, act["titles"] = [], {}
    for line in out:   # the line right above "Član N.", unless it is text: a title over that article
        if re.fullmatch(r"Član \d+\.", line) and lines and (lines[-1] in act["titled"] or not TEXT.search(lines[-1])):
            act["titles"][f"čl. {line[5:-1]}"] = lines.pop()
        lines.append(line)
    act["start"], act["end"] = lines[0], None   # already cut
    return lines, []


def fix(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:   # paragraphs printed "1)", "2)", which are read as list items
        if label := act["split"].get(a["article"]):
            a["paragraphs"] = [p for x in a["paragraphs"] for p in re.split(rf"\n(?={label})", x)]
    grouped = sum(1 for a in articles if a.get("heading")) > 1   # "(predmet pravilnika)" under each number: the titles above are of sections
    section = ""
    for i, a in enumerate(articles):
        title = act["titles"].get(a["article"], "")
        section = title or section
        new = {"section": section} if grouped and section else {"heading": title} if title else {}
        articles[i] = {"article": a["article"], **{k: a[k] for k in ("part",) if k in a}, **new, **{k: v for k, v in a.items() if k not in ("article", "part")}}
    articles.insert(0, {"article": "preambula", "paragraphs": [act["preamble"]]})
    return []


def notes(act: dict) -> list[str]:
    return [
        f"Rulebook of the Securities Commission of the Federation of BiH under {LAW}, no. 01-02-{act['number']}/17 of 23. 11. 2017, Službene novine Federacije BiH 97/17 "
        f"(15. 12. 2017); in force on the eighth day after publication (čl. {act['count']}), by our count 23. 12. 2017. (MH-3245)",
        "Text: the Commission's own Bosnian text (komvp.gov.ba, PDF with a text layer), under its letterhead and number, not the gazette page, which was not found on a free site. Compare the gazette "
        "before a finding rests on a single word or number.",
        "No amendment found on 2. 1. 2027: none in the Commission's own list of rulebooks, and no title in the free act lists of the gazette from 97/17 to 101/26 names it. "
        "Not conclusive there: 90/18, 59/19, 61/19, 4/22 and 5/22, whose pages list no act.",
        *act["notes"],
    ]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", type=int, metavar="NUMBER", help="default: all")
    parser.add_argument("--offline", action="store_true", help="read raw/ instead of downloading")
    args = parser.parse_args()
    for number in args.acts or ACTS:
        slug, title, no, count, sha256, more = ACTS[number]
        act = {"joins": (), "corrections": {}, "split": {}, "titled": (), "notes": [], **more, "slug": slug, "title": title, "number": no, "count": count, "sha256": sha256,
               "jurisdiction": "fbih", "rank": "bylaw", "gazette": "Službene novine Federacije BiH 97/17", "url": f"{URL}{number}", "amendments": [],
               "published": {"issue": "97/17", "date": "2017-12-15", "source": "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-3245)"},
               "read": read, "fix": fix}
        act["notes"] = notes(act)
        procurement.folder(act).mkdir(parents=True, exist_ok=True)
        procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
