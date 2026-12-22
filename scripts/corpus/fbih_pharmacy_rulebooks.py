#!/usr/bin/env python3
"""Ingests the two rulebooks of the Federal Minister of Health under the FBiH Zakon o apotekarskoj djelatnosti (MH-873).

  python3 scripts/corpus/fbih_pharmacy_rulebooks.py [--offline] [--only pharmacies|shops] [--dump]

  pharmacies  Pravilnik o bližim uvjetima u pogledu prostora, opreme i kadra, kriterijima za osnivanje i obavljanje
              apotekarske djelatnosti …, Službene novine FBiH 44/12, with 23/13, 27/14 and 36/19 applied by amend.py
              (scripts/corpus/amendments/fbih-<slug>.json).
  shops       Pravilnik o bližim uvjetima prostora, opreme i kadra za specijalizirane trgovine za promet medicinskim
              sredstvima na malo, 41/12, as published (no amending act).

Sources: gazette pages posted by the Federal Ministry of Health (44/12, 41/12) and the Ministry of Health of Kanton
Sarajevo (23/13, 27/14, 36/19), each with the Croatian, Serbian and Bosnian texts one after another; the
Bosnian text is taken from its title to the signature. Every run checks

- the articles against the Croatian and the Serbian text of the same pages: the same articles, the same number of
  paragraphs and list items in each and the same numbers in the same order, but for the differences in KNOWN, each read
  on the page (check_versions);
- the text the edit list inserts against the Bosnian text of the amending acts (check_edits).

Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402  (puts the vendored pypdf on the path)
import pypdf  # noqa: E402
from fbih_forests import fetch  # noqa: E402
from fetch_act import ROOT, check_sequence, count_articles  # noqa: E402

FMOH = "https://fmoh.gov.ba/uploads/files/"
KS = "https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
URLS = {
    "44-12.pdf": FMOH + "Pravilnik_o_uvjetima_za_apotekarsku_djelatnost_44_12.pdf",
    "41-12.pdf": FMOH + "Pravilnik_spec_trgovine_med_sredstvima_na_malo_41_12.pdf",
    "23-13.pdf": KS + "Izmjena%2520apotekarske%252023-2013.pdf",
    "27-14.pdf": KS + "internacionalna_apoteka.pdf",
    "36-19.pdf": KS + "microsoft_word_-_fbih_broj036_apoteke.pdf",
}
PHARMACIES = "pravilnik-o-blizim-uvjetima-u-pogledu-prostora-opreme-i-kadra-kriterijima-za-osnivanje-i-obavljanje-" \
             "apotekarske-djelatnosti"
SHOPS = "pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-specijalizirane-trgovine-za-promet-medicinskim-" \
        "sredstvima-na-malo"

# Lines as pdf_text gives them, set back to the page's (old, new); each must occur exactly once.
FIXES_PHARMACIES = [
    ("adekvatnu opremu i pribor Izuzetno, ogranak", "adekvatnu opremu i pribor\nIzuzetno, ogranak"),
    ("Bolničke apotekе ne mogu сe baviti", "Bolničke apoteke ne mogu se baviti"),
    ("Bolnička apotekа osigurava", "Bolnička apoteka osigurava"),
]
FIXES_AMENDMENTS = {
    "23-13.pdf": [("navode statusnevlasničke promjene", "navode statusne-vlasničke promjene"),
                  ("ogranka Петак, 22. 3. 2013. СЛУЖБЕНЕ НОВИНЕ ФЕДЕРАЦИЈЕ БиХ Број 23 - Страна 13\n", "ogranka ")],
    "27-14.pdf": [("što Број 27 - Страна 116 СЛУЖБЕНЕ НОВИНЕ ФЕДЕРАЦИЈЕ БиХ Сриједа, 9. 4. 2014.", "što")],
    "36-19.pdf": [],
}
HEADING = re.compile(r"(?:Član|Članak|Члан) (\d+)\.")
PART = re.compile(r"[IVX]+ ?[-–] ?\S.*")
ITEM = re.compile(r"[-–] ?\S")

# The Ministry's copy of 36/19 (PDFCreator) draws its text with one Type 3 font of vector glyphs, numbered 0-169 in the
# order in which they first appear, with no Unicode map: the character of each glyph, read from a rendering of all 170.
GLYPHS_36_19 = (
    'Srijeda, 29.501LU'
    'ŽBENOVIFDRACJHo36'
    '-tnFEDRALNO MISTV'
    'Z730svučl(4)7Zkp"'
    'žbc/fmzPKUBŽJG,CČ'
    'HČPgh:ćšđ8Mjekosl'
    'avndićTНаоснвучлт'
    'ЗкперјдиСжбФцБХфм'
    'зПРАВИЛНКОДУБЖМСГ'
    'ЕТЈЗЊЉЦЧХФЧУПгњљх'
)
ARGS = argparse.Namespace()


def raw_file(folder: Path, name: str) -> bytes:
    path = folder / "raw" / name
    if not ARGS.offline:
        raw, _, _ = fetch(URLS[name])
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    return path.read_bytes()


def with_unicode(raw: bytes, glyphs: str) -> bytes:
    """The PDF with a ToUnicode map for its only font, so that pdf_text reads it."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    writer = pypdf.PdfWriter()
    writer.append_pages_from_reader(reader)
    rows = "\n".join(f"<{i:02x}> <{ord(c):04x}>" for i, c in enumerate(glyphs))
    cmap = pypdf.generic.StreamObject()
    cmap._data = ("begincmap\n1 begincodespacerange\n<00> <ff>\nendcodespacerange\n"
                  f"{len(glyphs)} beginbfchar\n{rows}\nendbfchar\nendcmap").encode()
    reference = writer._add_object(cmap)
    for page in writer.pages:
        fonts = page["/Resources"]["/Font"]
        if len(fonts) != 1:
            raise SystemExit(f"{len(fonts)} fonts, expected one")
        font = next(iter(fonts.values())).get_object()
        if font["/Subtype"] != "/Type3" or font["/LastChar"] != len(glyphs) - 1:
            raise SystemExit("not the Type 3 font the glyph table was read from")
        font[pypdf.generic.NameObject("/ToUnicode")] = reference
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


def fix_once(text: str, fixes: list[tuple[str, str]]) -> str:
    for old, new in fixes:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} occurs {text.count(old)} times, not once")
        text = text.replace(old, new)
    return text


def versions(text: str, first: str, last: str) -> dict[str, list[str]]:
    """The lines of each language version: from the line `first` (a part title) to the ministry's number `last`."""
    lines = text.split("\n")
    out = {}
    start = None
    for i, line in enumerate(lines):
        if re.fullmatch(first, line):
            start = i
        elif start is not None and re.match(rf"(?:Broj|Број) {last}", line):
            block = lines[start:i]
            key = "sr" if any(x.startswith("Члан ") for x in block) else "hr" if "Članak 1." in block else "bs"
            if key in out:
                raise SystemExit(f"two {key} versions")
            out[key] = block
            start = None
    if set(out) != {"bs", "hr", "sr"}:
        raise SystemExit(f"versions found: {sorted(out)}")
    return out


def logical(lines: list[str]) -> list[str]:
    """Joins a line the gazette continues in its next line, column or page to the line before."""
    out: list[str] = []
    for line in lines:
        before = out[-1] if out else ""
        wrapped = before and not HEADING.fullmatch(line) and not HEADING.fullmatch(before) and not ITEM.match(line) and (
            line[0].islower() or line[0].isdigit()
            or re.search(r"(?:član\w*|člank\w*|члан\w*|čl\.|чл\.|br\.|бр\.) ?(?:\d+[a-z]?[.,]? ?(?:i |и )?)*$", before) is not None
            or before.endswith(("teritoriji", "територији", "područjem"))
            or PART.fullmatch(before) and before.isupper() and line.isupper() and not PART.fullmatch(line))
        if wrapped:
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = section = ""
    for i, line in enumerate(lines):
        if PART.fullmatch(line) and line.isupper():
            part, section = line, ""
        elif i + 1 < len(lines) and HEADING.fullmatch(lines[i + 1]) and line[-1] not in ".,;:\"" and not ITEM.match(line):
            section = line
        elif m := HEADING.fullmatch(line):
            entry = {"article": f"čl. {m[1]}", "part": part}
            if section:
                entry["section"] = section
            entry["paragraphs"] = []
            articles.append(entry)
        elif ITEM.match(line) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def shape(article: dict) -> tuple[list[int], list[str]]:
    text = "\n".join(article["paragraphs"]).replace("²", "2")
    return [p.count("\n") for p in article["paragraphs"]], re.findall(r"\d+", text)


def check_versions(blocks: dict[str, list[str]], known: dict[tuple[str, str], str]) -> list[dict]:
    read = {k: split(logical(v)) for k, v in blocks.items()}
    base = read["bs"]
    problems, seen = [], set()
    for key in ("hr", "sr"):
        other = read[key]
        if [a["article"] for a in other] != [a["article"] for a in base]:
            problems.append(f"{key}: other articles")
            continue
        for a, b in zip(base, other):
            if shape(a) != shape(b):
                if (key, a["article"]) in known:
                    seen.add((key, a["article"]))
                else:
                    problems.append(f"{key} {a['article']}: {shape(a)} / {shape(b)}")
    problems += [f"{k}: listed in KNOWN, but no difference" for k in known if k not in seen]
    if problems:
        raise SystemExit("\n".join(problems))
    return base


def squash(text: str) -> str:
    return re.sub(r"\s+", "", text)


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every inserted article is in the Bosnian text of its amending act, heading and all, white space apart."""
    for edit in edits:
        if edit["op"] != "insert_article":
            continue
        name = edit["by"].split()[0].replace("/", "-") + ".pdf"
        number = edit["article"]["article"].removeprefix("čl. ")
        want = squash(f"Član {number}." + "".join(edit["article"]["paragraphs"]))
        if want not in squash(texts[name]):
            raise SystemExit(f"{edit['by']}: the text of {edit['article']['article']} is not in {name} as given")


def write(folder: Path, title: str, gazette: str, names: list[str], articles: list[dict], notes: list[str], published: dict,
          also: list[str]) -> None:
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"irregular article sequence: {problems}")
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": title, "jurisdiction": "fbih", "rank": "bylaw", "gazette": gazette,
        "source_urls": [URLS[n] for n in names] + also,
        "fetched_at": old["fetched_at"] if ARGS.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "paragraphs_by_position": True, "notes": notes,
        "published": published,
    }
    for key in ("validity", "norms_partial"):
        if key in old:
            meta[key] = old[key]
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def bosnian(name: str, raw: bytes) -> str:
    """The Bosnian text of an amending act, from 'Član 1.' to its number."""
    if name == "36-19.pdf":
        raw = with_unicode(raw, "".join(GLYPHS_36_19))
    text = fix_once("\n".join(pdf_text.pdf_lines(raw)), FIXES_AMENDMENTS[name])
    start = text.index("\nČlan 1.\n")
    return text[start:text.index("\nBroj ", start)]


KNOWN_PHARMACIES: dict[tuple[str, str], str] = {
    ("sr", "čl. 28"): "'4-8 °C' printed '4-8 0C'; item 3 goes on on a new line ('Уколико се апотека …')",
    ("sr", "čl. 29"): "the same two differences",
    ("sr", "čl. 32"): "'4-8 °C' printed '4-8 0C'",
}
KNOWN_SHOPS: dict[tuple[str, str], str] = {}


def build_pharmacies() -> None:
    folder = ROOT / "corpus" / "fbih" / PHARMACIES
    names = ["44-12.pdf", "23-13.pdf", "27-14.pdf", "36-19.pdf"]
    raws = {n: raw_file(folder, n) for n in names}
    text = fix_once("\n".join(pdf_text.pdf_lines(raws["44-12.pdf"])), FIXES_PHARMACIES)
    articles = check_versions(versions(text, r"I ?[-–] ?(?:OPĆE|OPŠTE|ОПШТЕ|ОПЋЕ) .*", "01-37- ?3135/12"), KNOWN_PHARMACIES)
    edits = json.loads((HERE / "amendments" / f"fbih-{PHARMACIES}.json").read_text(encoding="utf8"))
    texts = {n: bosnian(n, raws[n]) for n in names[1:]}
    check_edits(edits, texts)
    log = amend.apply(articles, edits)
    print(f"{len(log)} edits applied")
    if ARGS.dump:
        dump(articles)
        return
    write(folder, "Pravilnik o bližim uvjetima u pogledu prostora, opreme i kadra, kriterijima za osnivanje i obavljanje "
          "apotekarske djelatnosti u svim organizacionim oblicima, kao i načinu i postupku njihove verifikacije",
          "Službene novine Federacije BiH 44/12, 23/13, 27/14, 36/19", names, articles, NOTES_PHARMACIES,
          {"issue": "44/12", "date": "2012-05-23", "source": SOURCE.format("44/12")}, [])
    write_amending(folder, texts)


def build_shops() -> None:
    folder = ROOT / "corpus" / "fbih" / SHOPS
    text = "\n".join(pdf_text.pdf_lines(raw_file(folder, "41-12.pdf")))
    articles = check_versions(versions(text, r"I ?[-–] ?(?:OPĆE|OPŠTE|ОПШТЕ|ОПЋЕ) .*", "01-37-2680/12"), KNOWN_SHOPS)
    if ARGS.dump:
        dump(articles)
        return
    write(folder, "Pravilnik o bližim uvjetima prostora, opreme i kadra za specijalizirane trgovine za promet medicinskim "
          "sredstvima na malo", "Službene novine Federacije BiH 41/12", ["41-12.pdf"], articles, NOTES_SHOPS,
          {"issue": "41/12", "date": "2012-05-16", "source": SOURCE.format("41/12")}, [])


def dump(articles: list[dict]) -> None:
    for a in articles:
        print(f"== {a['article']} | {a['part']} | {a.get('section', '')}")
        for i, p in enumerate(a["paragraphs"], 1):
            print(f"[{i}] {p}")


SOURCE = "act list of Službene novine FBiH {} on sluzbenilist.ba (gazette_toc.py, MH-873)"
LISTS = ("the act lists of Službene novine FBiH 2010–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match APOTEKAR "
         "--match LJEKARN --match 'MEDICINSKIM SREDSTVIMA' --match SPECIJALIZIRAN; read 2026-12-22, MH-873; issues whose page "
         "lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005)")
VERSIONS = ("The gazette prints the Croatian, Serbian (Cyrillic) and Bosnian texts one after another; the Bosnian one is "
            "taken. The script checks on every run that the three have the same articles, paragraphs, list items and "
            "numbers")
NOTES_PHARMACIES = [
    "Rulebook of the Federal Minister of Health under čl. 12 st. 4, čl. 16 st. 7 and čl. 17 st. 6 with čl. 70 st. 1 alineje "
    "3, 4 and 5 of the Zakon o apotekarskoj djelatnosti (40/10), Službene novine Federacije BiH 44/12 of 23. 5. 2012, in "
    "force on the eighth day after publication (čl. 54), 31. 5. 2012. Amended by 23/13 (22. 3. 2013, in force 30. 3. 2013), "
    "27/14 (9. 4. 2014, in force 17. 4. 2014) and 36/19 (29. 5. 2019, in force 6. 6. 2019).",
    "Text: gazette pages with a Unicode text layer (scripts/corpus/fbih_pharmacy_rulebooks.py): 44/12 from the Federal "
    "Ministry of Health, whose Bosnian text agrees letter for letter with the copy of the Ministry of Health of Kanton "
    "Sarajevo (mz.ks.gov.ba, node 7661); 23/13, 27/14 and 36/19 from the latter, whose copy of 36/19 has a "
    "vector font with no Unicode map: its 170 glyphs were read from a rendering (GLYPHS_36_19), and the text so read is "
    "letter for letter that of the copy on the employers' association's legal aid site (upfbihpravnapomoc.ba, not an "
    "official source, used only for this comparison). " + VERSIONS + ", "
    "but for the Serbian '4-8 0C' for '4-8 °C' and a line break in čl. 28 and 29.",
    "Amendments applied by amend.py (scripts/corpus/amendments/fbih-<slug>.json): 23/13 čl. 1 inserts čl. 47a and 47b; "
    "27/14 čl. 1 inserts the new chapter VIII with čl. 39a and 39b and renumbers the old chapters VIII and IX as IX and X, "
    "its čl. 2 inserts čl. 41a, its čl. 4 čl. 42a and 42b; 36/19 čl. 1 inserts čl. 47c. No provision of 44/12 was changed "
    "or deleted. The gazette prints no official consolidated text.",
    "Provisions of the amending rulebooks that are not part of the text (amending_acts.jsonl): 23/13 čl. 2 (requests filed "
    "before 30. 3. 2013 are decided under the earlier regulations); 27/14 čl. 3 (čl. 38, 45, 46, 47 and 48 apply accordingly "
    "to the work and verification of the international pharmacy) and čl. 5 (čl. 45, 46, 47 and 48 apply accordingly to the "
    "verification of a branch and a depot of a pharmacy).",
    "Later amendments: none found in " + LISTS + ".",
    "Corrected: Cyrillic letters that look like Latin ones in čl. 27 st. 2 and 4 ('apotekе', 'сe', 'apotekа'); in čl. 47a "
    "st. 1 the hyphen of 'statusne-vlasničke', printed at a line end. Kept as printed: 'načinu i postupku' (čl. 1), "
    "'organaka' for 'ogranaka' (čl. 47b st. 1), 'opće akt' (čl. 50), the unfinished exception on the second scale (čl. 29 st. 1 "
    "item 4), 'st. 1. 2. ovog člana' (čl. 47 st. 4), the missing opening quotation mark in čl. 53 item 1.",
    "References that seem to name another provision than the one meant, as printed: čl. 41 st. 3 and 4, čl. 42 st. 3 and "
    "čl. 43 st. 3 cite the items of 'stav 1.', whose list is in st. 2; čl. 46 st. 1 cites 'postupku utvrđenom članom 46.', the "
    "procedure is in čl. 45. The Croatian and Serbian texts print the same numbers.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'), except in čl. 47c (36/19), which numbers "
    "them '(1)' to '(3)'; list items follow after line breaks ('-', cited as 'alineja'; in čl. 41a also 'a)' to 'j)' "
    "under item 3). Unnumbered titles between articles are 'section'. The chapter on verification has a sub-title 'A)' and no 'B)'.",
]
NOTES_SHOPS = [
    "Rulebook of the Federal Minister of Health under čl. 24 st. 5 with čl. 70 st. 1 alineja 7 of the Zakon o apotekarskoj "
    "djelatnosti (40/10), Službene novine Federacije BiH 41/12 of 16. 5. 2012, in force on the eighth day after publication "
    "(čl. 23), 24. 5. 2012. From that day the Pravilnik o medicinskim pomagalima (58/06, 24/07) stopped applying in the part "
    "on retail trade in medical aids (čl. 22).",
    "Text: gazette pages with a Unicode text layer from the Federal Ministry of Health "
    "(scripts/corpus/fbih_pharmacy_rulebooks.py), as published. " + VERSIONS + ".",
    "Amendments: none found in " + LISTS + ".",
    "Kept as printed: 'medicinska sredstava nemaju', '- su distribuirana' and 'Agencij' (čl. 4), čl. 8 item 4 ('- higijensko "
    "održavanje i dezinfekciju …'), which continues the sentence of item 3 ('omogućuje efikasno čišćenje,') in all "
    "three language versions, 'implatabilnih' (čl. 10).",
    "The act repealing the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10) in part, 71/12, is later than this "
    "rulebook, which cites 4/10 (čl. 2 st. 2).",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items ('-', cited as 'alineja') "
    "follow after line breaks.",
]
AMENDING = {   # the amending rulebooks' own provisions, not part of the text
    "23-13.pdf": ("Pravilnik o dopunama Pravilnika o bližim uvjetima u pogledu prostora, opreme i kadra, …", "01-37-1599/13", "2", "3"),
    "27-14.pdf": ("Pravilnik o dopunama Pravilnika o bližim uvjetima u pogledu prostora, opreme i kadra, …", "01-37-2366/14", "3", "5", "6"),
    "36-19.pdf": ("Pravilnik o dopuni Pravilnika o bližim uvjetima u pogledu prostora, opreme i kadra, …", "06-37-2858-1/19", "2"),
}


def write_amending(folder: Path, texts: dict[str, str]) -> None:
    out = []
    for name, (title, number, *articles) in AMENDING.items():
        lines = texts[name].split("\n")
        for article in articles:
            i = lines.index(f"Član {article}.")
            j = next((k for k in range(i + 1, len(lines)) if HEADING.fullmatch(lines[k])), len(lines))
            out.append({"act": name[:-4].replace("-", "/"), "title": title, "number": number, "article": f"čl. {article}",
                        "paragraphs": [" ".join(lines[i + 1:j])], "source": URLS[name], "issue": "MH-873"})
    (folder / "amending_acts.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in out), encoding="utf8")

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading them")
    parser.add_argument("--only", choices=("pharmacies", "shops"))
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    parser.parse_args(namespace=ARGS)
    if ARGS.only != "shops":
        build_pharmacies()
    if ARGS.only != "pharmacies":
        build_shops()
    return 0


if __name__ == "__main__":
    sys.exit(main())
