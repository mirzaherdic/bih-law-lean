#!/usr/bin/env python3
"""Ingests the FBiH laws on blood, on transplantation and on assisted reproduction, and a rulebook on transfusion (MH-3092).

  python3 scripts/corpus/fbih_blood_transplantation.py [--offline] [--dump] [--only blood|rulebook|transplantation|reproduction]

- Zakon o krvi i krvnim sastojcima, Službene novine FBiH 9/10
- Pravilnik o bližim uslovima prostora, medicinsko-tehničke opreme i stručnog kadra … transfuzijski centar i odsjek, 29/11
- Zakon o transplantaciji organa i tkiva u svrhu liječenja, 75/09, with 95/17 and 53/24 applied
- Zakon o liječenju neplodnosti biomedicinski potpomognutom oplodnjom, 59/18, with 44/22 applied

The laws are PDFs of the Federal Ministry of Health, the rulebook gazette pages of the Ministry of Health of Kanton Sarajevo. Every run
compares: 9/10 and 75/09 word for word with the Kanton Sarajevo copy (differences in KNOWN), 59/18 with its Croatian and Serbian
texts (articles, paragraphs, items, numbers), and every text an edit brings in with the Bosnian text of the amending law.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from fbih_blood_transplantation_notes import NOTES  # noqa: E402
from fbih_pharmacy_rulebooks import dump, fix_once, squash  # noqa: E402
from fetch_act import ARTICLE, ROOT, check_sequence, count_articles, download  # noqa: E402

FMOH = "https://fmoh.gov.ba/uploads/files/"
KS = "https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
URLS = {
    "9-10": FMOH + "zakon_o_krvi_i_krvnim_sastojcima_09-10.pdf",
    "9-10-ks": KS + "Zakon%2520o%2520krvi%2520ikrvnim%2520sastojcima%2520SlnFBiH%25209-10.pdf",
    "29-11": KS + "22%2520broj%252029%2520od%252011%2520-%2520prostor%2520za%2520transfuz.pdf",
    "75-09": FMOH + "Zakon_o_transplantaciji_organa_i_tkiva_u_svrhu_lijecenja_-_75-09.pdf",
    "75-09-ks": KS + "7%2520-%2520Broj%252075%2520od%252009.pdf",
    "95-17": FMOH + "Zakon%20o%20izmjenama%20i%20dopunama%20-TRANSPLANTACIJA-95_17.pdf",
    "53-24": FMOH + "Zakon-53_24.pdf",
    "59-18": FMOH + "Zakon_o_BMPO_59_18.pdf",
    "44-22": FMOH + "Zakon%20o%20izmjenama%20BMPO.pdf",
}
LETTERS = str.maketrans("ĎţŢ\\\uf0b7", "đžŽĐ•")   # the Ministry's fonts; '\' only in 'PRESA\IVANJA'
KS_LETTERS = str.maketrans("ñÑ\uf0b7", "đĐ•")
HEADING = re.compile(r"(?:Član|Članak|Члан) (\d+)\.")
PART = re.compile(r"[IVX]+(?:\.| -) ?\S.*")
ITEM = re.compile(r"[-–•] ?\S|\d{1,2}[.)] ?[^\W\d]|\w\) ?\S")
NUMBERED = re.compile(r"\(\d+\) ?\S")
TITLE = re.compile(r"\((?!\d+\))([^()]+(?:\([^()]*\)[^()]*)*)\)(?: (?=\S)|$)")
SOURCE = "act list of Službene novine FBiH {} on sluzbenilist.ba (gazette_toc.py, MH-3092)"

BLOOD_SECTIONS = {t: "" for t in (
    "1. Zavod za transfuzijsku medicinu Federacije Bosne i Hercegovine", "2. Ovlaštene zdravstvene ustanove",
    "1. Prikupljanje krvi i krvnih sastojaka", "2. Davalac krvi ili krvnog sastojka", "3. Testiranje krvi i krvnih sastojaka",
    "4. Označavanje krvi i krvnih sastojaka", "5. Čuvanje, prevoz i distribucija krvi i krvnih sastojaka",
    "6. Kontrola krvi i krvnih sastojaka", "7. Upotreba krvi i krvnih sastojaka", "8. Bolnički transfuzijski odbor",
    "9. Neupotrijebljena krv i krvni sastojak",
    "10. Praćenje krvi i krvnih sastojaka i prijavljivanje ozbiljnih štetnih događaja i ozbiljnih štetnih reakcija")}
BLOOD_SECTIONS |= {t: "2. Ovlaštene zdravstvene ustanove / " for t in ("a) Transfuzijski centar", "b) Odsjek za transfuziju")}
GENERAL, SPECIAL = "Opći uslovi", "Posebni uslovi"
RULEBOOK_SECTIONS = {GENERAL: "", SPECIAL: "", "1. Posebni uslovi kadra za transfuzijske centre": ""}
RULEBOOK_SECTIONS |= {t: SPECIAL + " / " for t in (
    "a) Prostor za prikupljanje krvi", "b) Prostor za prijem prikupljenih doza i uzoraka krvi", "c) Prostor za testiranje prikupljene krvi",
    "d) Prostor za preradu krvi", "e) Prostor za čuvanje, distribuciju i izdavanje krvi i krvnih sastojaka",
    "f) Prostor za predtransfuzijsko testiranje", "g) Prostor za elektroničku obradu podataka",
    "h) Prostor za čuvanje krvnih sastojaka u karanteni", "i) Prostor za provođenje terapijskih postupaka", "j) Savjetovalište",
    "k) Administrativni i zajednički prostori", "a) Medicinsko-tehnička oprema za prikupljanje krvi",
    "b) Medicinsko-tehnička oprema za testiranje prikupljene krvi",
    "c) Medicinsko-tehnička oprema za preradu krvi i krvnih sastojaka, čuvanje, distribuciju i izdavanje krvi i krvnih sastojaka",
    "d) Oprema za osiguranje i kontrolu kvalitete")}
TRANSPLANT_SECTIONS = {t: "" for t in (
    "Zdravstvene ustanove za eksplantaciju organa i tkiva",
    "Zdravstvene ustanove, odnosno laboratorije za imunogenetsku obradu i testove za određivanje podudarnosti tkiva primaoca i darovaoca",
    "Zdravstvene ustanove za transplantaciju organa i tkiva", "Banka tkiva",
    "Uslovi za zdravstvene ustanove koje vrše transplantacijsku djelatnost i postupak njihove verifikacije",
    "Centar za transplantacijsku medicinu", "Koordinator za uzimanje i presađivanje organa i tkiva", "Komisija za transplantacijsku medicinu")}
# Lines as pdf_text gives them, set back to the page's text; each must occur exactly once.
FIXES = {
    "blood": [("transfuzijuinfektivno", "transfuziju-infektivno")],
    "rulebook": [("daljNJem", "daljnjem"), ("sanitarnohigijenskih", "sanitarno-higijenskih"),
                 ("ovla- štene", "ovlaštene"), ("serolo- škom", "serološkom")],
    "transplantation": [("(u daljnjem tekstu:\nCentar)", "(u daljnjem tekstu: Centar)")],
    "reproduction": [("iz oblasti\nreproduktivnog", "iz oblasti reproduktivnog"), ("ustanovi,\nuz slobodan", "ustanovi, uz slobodan"),
                     ("st. od\n(1) do (3)", "st. od (1) do (3)")],
}
KNOWN = {   # the Kanton Sarajevo copy against the Ministry's: words that differ, (Ministry, copy)
    "blood": [("solidarnosti.", "solidar' nosti."), ("antitijela", "antitjela"), ("antitijela", "antitjela"), ("sadržavati", "sadžavati"),
              ("PRELAZNE", "PRIJELAZNE")],
    "transplantation": [("skladu", "skpadu"), ("uskladiti", "uskpaditi")],
}
ARGS = argparse.Namespace(offline=False, dump=False, only=None)


def raw_file(folder: Path, name: str) -> bytes:
    path = folder / "raw" / f"{name}.pdf"
    if not ARGS.offline:
        raw = download(URLS[name])[0]
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    return path.read_bytes()


def text_of(raw: bytes, space_gap: float = pdf_text.SPACE_GAP) -> str:
    pages = pdf_text.drop_running(pdf_text.page_lines(raw, space_gap), ARTICLE)
    return "\n".join(pdf_text.paragraphs(pdf_text.drop_footnotes(pages), ARTICLE))


def block(text: str, first: str, last: str) -> str:
    """From the line `first`, which must be there once, to the next line that starts with `last`."""
    if text.count(f"\n{first}\n") != 1:
        raise SystemExit(f"{first!r} is there {text.count(chr(10) + first + chr(10))} times, not once")
    start = text.index(f"\n{first}\n") + 1
    return text[start:text.index(f"\n{last}", start)]


def logical(lines: list[str]) -> list[str]:
    """Joins a line that goes on in the next line, column or page of the gazette."""
    out: list[str] = []
    for line in lines:
        before = out[-1] if out else ""
        fresh = HEADING.fullmatch(line) or HEADING.fullmatch(before) or PART.fullmatch(line) and line.isupper()
        if before and not fresh and (before.isupper() and line.isupper() or not before.isupper() and (
                re.search(r"(?:(?:tekstu|тексту|tijelu):| br\.|\b(?:stav|člana))$", before)
                or before[-1] not in ".;:,)\"" and not ITEM.match(line) and not NUMBERED.match(line))):
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def split(lines: list[str], sections: dict[str, str]) -> list[dict]:
    """The articles. Titles between articles are those in `sections` (title: what stands before it), each once in its place."""
    articles: list[dict] = []
    part = section = ""
    used = []
    for i, line in enumerate(lines):
        follows = i + 1 < len(lines) and (HEADING.fullmatch(lines[i + 1]) or lines[i + 1] in sections)
        if PART.fullmatch(line) and line.isupper():
            part, section = line, ""
        elif line in sections and follows:
            section = sections[line] + line
            used.append(line)
        elif m := HEADING.fullmatch(line):
            articles.append({"article": f"čl. {m[1]}", "part": part, **({"section": section} if section else {}), "paragraphs": []})
        else:
            a = articles[-1]
            if not a["paragraphs"] and "heading" not in a and (t := TITLE.match(line)):
                a["heading"] = f"({t[1]})"
                line = line[t.end():]
                if not line:
                    continue
            if ITEM.match(line) and a["paragraphs"]:
                a["paragraphs"][-1] += "\n" + line
            else:
                a["paragraphs"].append(line)
    if missing := set(sections) - set(used):
        raise SystemExit(f"section titles not found: {missing}")
    keys = ("article", "part", "section", "heading", "paragraphs")
    return [{k: a[k] for k in keys if k in a} for a in articles]


def compare(name: str, text: str, other: str) -> None:
    """Word for word, bullets apart: the two copies differ only as KNOWN says."""
    a, b = (re.sub(r"(?m)^[•-] ?", "", t).replace("“", '"').split() for t in (text, other))
    found = [(" ".join(a[i:j]), " ".join(b[k:n])) for op, i, j, k, n in
             difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes() if op != "equal"]
    if found != KNOWN[name]:
        raise SystemExit(f"{name}: the two copies differ: {found}")


def shape(article: dict) -> tuple[list[int], list[str]]:
    text = "\n".join(article["paragraphs"])
    return [p.count("\n") for p in article["paragraphs"]], re.findall(r"\d+", text)


def edits_of(slug: str, texts: dict[str, str]) -> list[dict]:
    """The act's edit list; every text it brings in must be in the amending law it names, white space apart."""
    edits = json.loads((HERE / "amendments" / f"fbih-{slug}.json").read_text(encoding="utf8"))
    for e in edits:
        want = e.get("paragraphs") or e.get("article", {}) if e["op"] != "insert_article" else e["article"]["paragraphs"]
        if e["op"] in ("replace_paragraph", "insert_paragraph", "set_title"):
            want = [e["text"]]
        elif e["op"] == "replace":
            want = e.get("inserts", [])
        for w in want if e.get("paragraphs") != ["(brisano)"] else ["se briše"]:
            if squash(w) not in squash(texts[e["by"].split()[0]]):
                raise SystemExit(f"{e['by']}: not in the amending law as given: {w[:90]}")
    return edits


def amending(folder: Path, texts: dict[str, str], wanted: list[tuple[str, str, str, list[str]]]) -> None:
    """Provisions of the amending laws that are not part of the consolidated text."""
    out = []
    for act, title, number, articles in wanted:
        read = {a["article"]: a for a in split(logical(texts[act].split("\n")), {})}
        for article in articles:
            a = read[article]
            out.append({"act": act, "title": title, "number": number, "article": article,
                        "paragraphs": ([a["heading"]] if "heading" in a else []) + a["paragraphs"],
                        "source": URLS[act.replace("/", "-")], "issue": "MH-3092"})
    (folder / "amending_acts.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in out), encoding="utf8")


def write(slug: str, title: str, rank: str, gazette: str, names: list[str], articles: list[dict], published: tuple[str, str],
          expected: int, by_position: bool = True) -> None:
    if ARGS.dump:
        for a in articles:
            if "heading" in a:
                a["part"] += " | " + a["heading"]
        dump(articles)
        return
    problems = check_sequence(articles)
    if problems or count_articles(articles) != expected:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, {problems}")
    folder = ROOT / "corpus" / "fbih" / slug
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    issue, date = published
    meta = {
        "title": title, "jurisdiction": "fbih", "rank": rank, "gazette": f"Službene novine Federacije BiH {gazette}",
        "source_urls": [URLS[n] for n in names],
        "fetched_at": old["fetched_at"] if ARGS.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": expected, **({"paragraphs_by_position": True} if by_position else {}), "notes": NOTES[slug],
        "published": {"issue": issue, "date": date, "source": SOURCE.format(issue)},
    }
    meta |= {k: old[k] for k in ("validity", "norms_partial") if k in old}
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"fbih/{slug}: {expected} articles")


def build_blood() -> None:
    slug = "zakon-o-krvi-i-krvnim-sastojcima"
    folder = ROOT / "corpus" / "fbih" / slug
    ends = ("I. OSNOVNE ODREDBE", "Predsjedavajući Doma")
    text = fix_once(block(text_of(raw_file(folder, "9-10")).translate(LETTERS), *ends), FIXES["blood"])
    compare("blood", text, block(text_of(raw_file(folder, "9-10-ks")).translate(KS_LETTERS), *ends))
    write(slug, "Zakon o krvi i krvnim sastojcima", "law", "9/10", ["9-10", "9-10-ks"],
          split(logical(text.split("\n")), BLOOD_SECTIONS), ("9/10", "2010-02-26"), 66)


def build_rulebook() -> None:
    slug = ("pravilnik-o-blizim-uslovima-prostora-medicinsko-tehnicke-opreme-i-strucnog-kadra-koje-moraju-ispunjavati-"
            "transfuzijski-centar-i-odsjek-za-transfuziju")
    text = yu_font.decode(text_of(raw_file(ROOT / "corpus" / "fbih" / slug, "29-11"), 0.12))
    text = text[:text.index("\nNa temelju članka 11. Zakona o krvi")]   # then the Croatian text, of which the copy has three articles
    text = fix_once(block(text, "I. OPĆE ODREDBE", "Broj 01-37-3255/11"), FIXES["rulebook"])
    write(slug, "Pravilnik o bližim uslovima prostora, medicinsko-tehničke opreme i stručnog kadra koje moraju ispunjavati transfuzijski "
          "centar i odsjek za transfuziju", "bylaw", "29/11", ["29-11"], split(logical(text.split("\n")), RULEBOOK_SECTIONS),
          ("29/11", "2011-05-25"), 36)


def build_transplantation() -> None:
    slug = "zakon-o-transplantaciji-organa-i-tkiva-u-svrhu-lijecenja"
    folder = ROOT / "corpus" / "fbih" / slug
    ends = ("I. OSNOVNE ODREDBE", "Predsjedavajući Doma")
    text = block(text_of(raw_file(folder, "75-09")).translate(LETTERS), *ends)
    compare("transplantation", text, block(yu_font.decode(text_of(raw_file(folder, "75-09-ks"))).translate(KS_LETTERS), *ends))
    articles = split(logical(fix_once(text, FIXES["transplantation"]).split("\n")), TRANSPLANT_SECTIONS)
    texts = {}
    for act, title in (("95/17", "O IZMJENAMA I DOPUNAMA ZAKONA O\nTRANSPLANTACIJI ORGANA I TKIVA U SVRHU\nLIJEČENJA"),
                       ("53/24", "O DOPUNAMA ZAKONA O TRANSPLANTACIJI\nORGANA I TKIVA U SVRHU LIJEČENJA\nČlan 1.")):
        whole = text_of(raw_file(folder, act.replace("/", "-")))
        texts[act] = whole[whole.index("Član 1.", whole.index(title)):]
        texts[act] = texts[act][:texts[act].index("\nPredsjedavajući")]
    print(f"{len(amend.apply(articles, edits_of(slug, texts)))} edits applied")
    write(slug, "Zakon o transplantaciji organa i tkiva u svrhu liječenja", "law", "75/09, 95/17, 53/24",
          ["75-09", "75-09-ks", "95-17", "53-24"], articles, ("75/09", "2009-12-02"), 63)
    if not ARGS.dump:
        amending(folder, texts, [
            ("95/17", "Zakon o izmjenama i dopunama Zakona o transplantaciji organa i tkiva u svrhu liječenja", "01-02-568-01/17", ["čl. 19"]),
            ("53/24", "Zakon o dopunama Zakona o transplantaciji organa i tkiva u svrhu liječenja", "01-02-1-322-01/24", ["čl. 3"])])


def build_reproduction() -> None:
    slug = "zakon-o-lijecenju-neplodnosti-biomedicinski-potpomognutom-oplodnjom"
    folder = ROOT / "corpus" / "fbih" / slug
    whole = text_of(raw_file(folder, "59-18"))
    bosnian = fix_once(block(whole, "I. OSNOVNE ODREDBE", "Predsjedavajući Predstavničkog"), FIXES["reproduction"])
    articles = split(logical(bosnian.split("\n")), REPRODUCTION_SECTIONS)
    for first, last in (("I. TEMELJNE ODREDBE", "Predsjedatelj"), ("I - ОСНОВНЕ ОДРЕДБЕ", "Предсј")):
        other = {a["article"]: a for a in split(logical(re.sub(r"(?m)^\d\. [^\W\d_a-zа-яčćžšđј].*\n", "", block(whole, first, last)).split("\n")), {})}
        # section titles ("1. …") are left out of the other two texts
        found = {a["article"] for a in articles if a["article"] not in other or shape(a)[1] != shape(other[a["article"]])[1]}
        if len(other) != len(articles) or found != LANGUAGES[first]:
            raise SystemExit(f"{first}: {len(other)} articles; other numbers in {sorted(found)}")
    whole = text_of(raw_file(folder, "44-22"))
    start = whole.index("O IZMJENAMA I DOPUNI ZAKONA O LIJEČENJU\nNEPLODNOSTI BIOMEDICINSKI POTPOMOGNUTOM")
    text = whole[whole.index("Član 1.", start):whole.index("\nPredsjedavajući", start)]
    print(f"{len(amend.apply(articles, edits_of(slug, {'44/22': text})))} edits applied")
    write(slug, "Zakon o liječenju neplodnosti biomedicinski potpomognutom oplodnjom", "law", "59/18, 44/22", ["59-18", "44-22"],
          articles, ("59/18", "2018-07-27"), 74, by_position=False)
    if not ARGS.dump:
        amending(folder, {"44/22": text}, [("44/22", "Zakon o izmjenama i dopuni Zakona o liječenju neplodnosti biomedicinski "
                                            "potpomognutom oplodnjom", "01-02-1-264-01/22", ["čl. 4", "čl. 5"])])


REPRODUCTION_SECTIONS = {t: "" for t in (
    "1. Zdravstvene ustanove ovlaštene za obavljanje postupaka biomedicinski potpomognute oplodnje",
    "2. Komisija za primjenu postupaka biomedicinski potpomognute oplodnje",
    "1. Pohranjivanje, način i rokovi čuvanja spolnih ćelija, spolnog tkiva i embriona bračnih i vanbračnih partnera",
    "2. Pohranjivanje spolnih ćelija, spolnog tkiva i embriona usljed specifičnih zdravstvenih okolnosti, odnosno opasnosti od neplodnosti",
    "3. Prijenos pohranjenih spolnih ćelija, spolnih tkiva ili embriona", "1. Krivična djela", "2. Prekršaji")}
# Articles whose numbers differ in the Croatian and Serbian texts: "tri do deset godina" where the Bosnian has "tri do 10 godina".
LANGUAGES: dict[str, set[str]] = {"I. TEMELJNE ODREDBE": {"čl. 63", "čl. 64", "čl. 65"}, "I - ОСНОВНЕ ОДРЕДБЕ": {"čl. 63", "čl. 64", "čl. 65"}}
BUILD = {"blood": build_blood, "rulebook": build_rulebook, "transplantation": build_transplantation, "reproduction": build_reproduction}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading them")
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    parser.add_argument("--only", choices=BUILD)
    parser.parse_args(namespace=ARGS)
    for name, build in BUILD.items():
        if ARGS.only in (None, name):
            build()
    return 0


if __name__ == "__main__":
    sys.exit(main())
