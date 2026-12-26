#!/usr/bin/env python3
"""Ingests the laws on public assembly and on defamation of RS and Brčko District, and Brčko's law on the choice of entity
citizenship (Tier 1 batch `assembly-and-defamation`, MH-2332).

  python3 scripts/corpus/assembly_defamation.py [--offline]

  rs     Закон о заштити од клевете (37/01): the Serbian (Cyrillic) copy posted by the Parliamentary Assembly of BiH (PDF)
  rs     Zakon o javnom okupljanju (118/08): the National Assembly's adopted text (.doc in a ZIP)
  brcko  Zakon o zaštiti od klevete (14/03): the Assembly's PDF, printed with Win2PDF (win2pdf.py)
  brcko  Zakon o mirnom okupljanju (29/20), Zakon o izboru i promjeni entitetskog državljanstva (32/09): the Assembly's PDFs

None has an amending act, so nothing is consolidated. Each reader returns the act's lines, one per printed paragraph or list item,
with the repairs its source needs; every repair must be found exactly as often as stated, else the build stops. --offline reads
the originals in raw/. The norms are in assembly_defamation_norms.txt.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import doc_text  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import win2pdf  # noqa: E402
from tax import brcko_page, brcko_url  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
PRESS = "https://www.parlament.ba/data/dokumenti/press-kutak/zakon_o_zastiti_od_klevete_republike_srpske_"
NARS = "https://www.narodnaskupstinars.net/"
OHR = "https://www.ohr.int/ohr_archive/adoption-dates-and-official-gazettes-numbers/?print=pdf"
LOOKALIKE = str.maketrans("aeojpcxyABEKMHOPCTXJ", "аеојрсхуАВЕКМНОРСТХЈ")
REGISTER_ONLY = ("The Assembly's register (this act's folder, read 26 December 2026) holds this law only and no amending act; the act lists "
                 "of the Brčko gazette are not on a free official site, so that is the only check. The date of publication was not read.")


def swap(text: str, *pairs: tuple[str, str, int]) -> str:
    for old, new, times in pairs:
        if text.count(old) != times:
            raise SystemExit(f"{old!r}: found {text.count(old)} times, not {times}")
        text = text.replace(old, new)
    return text


def between(lines: list[str], start: str, end: str) -> list[str]:
    """The lines after the last line equal to `start`, up to the first later one that begins with `end`."""
    first = max(i for i, line in enumerate(lines) if line == start) + 1
    return lines[first:next(i for i in range(first, len(lines)) if lines[i].startswith(end))]


def cyrillic(word: str) -> str:
    return word.translate(LOOKALIKE) if re.search(r"[а-шђјљњћџ]", word.lower()) else word


def rs_defamation(raw: bytes) -> list[str]:
    lines = between(pdf_text.pdf_lines(raw), "ЗАКОН О ЗАШТИТИ ОД КЛЕВЕТЕ", "Број: 01-867/01")
    out: list[str] = []
    for line in lines:   # the PDF breaks paragraphs over lines
        new = (not out or re.match(r"(Члан )?\d+\. ?|[a-zа-шђ]\) ", line) or line.isupper() or out[-1].isupper()
               or re.fullmatch(r"Члан \d+\.", out[-1]) or (out[-1][-1] in ".;:" and line[0].isupper() and not re.search(r" \d\.$", out[-1])))
        if new:
            out.append(line)
        else:
            out[-1] += " " + line
    text = swap("\n".join(out), ("leх specialis", "lex specialis", 1), ("\na) ако се", "\nа) ако се", 1))
    text = "\n".join(" ".join(cyrillic(w) for w in line.split(" ")) for line in text.split("\n"))
    return swap(text, *((f"{a} {n}. {b}", f"{a}\n{n}. {b}", 1) for n, a, b in (
        (2, "обуставити.", "Кривичне"), (3, "извршити.", "Сви"), (4, "закону.", "Поступак")))).split("\n")


def rs_assembly(raw: bytes) -> list[str]:
    with zipfile.ZipFile(io.BytesIO(raw)) as archive:
        paragraphs = doc_text.doc_paragraphs(archive.read(archive.namelist()[0]))
    lines: list[str] = []
    for line in "\n".join(paragraphs).split("\n"):
        text = re.sub(r"\s+", " ", line).strip()
        if not text:
            continue
        if re.match(r"\s{4}", line) and lines and not re.match(r"\(\d+\)", text):   # a list item wrapped by hand
            lines[-1] += " " + text
        else:
            lines.append(text)
    return ["I OSNOVNE ODREDBE"] + between(lines, "I OSNOVNE ODREDBE", "Broj: 01-1879/08")


def brcko_defamation(raw: bytes) -> list[str]:
    lines = win2pdf.pdf_lines(raw, fetch_act.ARTICLE)
    start = [i for i, line in enumerate(lines) if line == "Cilj zakona"][-1]
    end = next(i for i in range(start, len(lines)) if win2pdf.UNKNOWN in lines[i])
    text = swap("\n".join(lines[start:end]), ("zakona\nželi se", "zakona želi se", 1), ("br.\n5/2000", "br. 5/2000", 1))
    return re.sub(r"(?m)^(\D+) (Član \d+)$", r"\1\n\2", text).split("\n")


def brcko_assembly(raw: bytes) -> list[str]:
    lines = between(pdf_text.pdf_lines(raw), "O MIRNOM OKUPLJANJU", "Broj: 01-02-964/20")
    return swap("\n".join(lines), ("tekstu:\nApelaciona", "tekstu: Apelaciona", 1)).split("\n")


def brcko_citizenship(raw: bytes) -> list[str]:
    lines = between(pdf_text.pdf_lines(raw), "DRŽAVLJANSTVA", "Broj: 01-02-134/09")
    text = swap("\n".join(lines), ("br.\n13/09", "br. 13/09", 1))
    return re.sub(r"(?<=\w)Ď|Ď(?=[a-zčćšž])", "đ", text).split("\n")


F_DEF, F_ASM, F_CIT = "Zakon o zas--titi od klevete", "Zakon o mirnom okupljanju", "Zakon Brc--ko distrikta BiH o izboru i promjeni entitetskog drz--avljanstva"
ACTS = [
    {
        "dir": "rs/zakon-o-zastiti-od-klevete", "title": "Закон о заштити од клевете", "read": rs_defamation, "titles": True,
        "gazette": "Službeni glasnik Republike Srpske 37/01", "url": PRESS + "sr.pdf",
        "also": [PRESS + "bs.pdf", PRESS + "hr.pdf", OHR],
        "published": {"issue": "37/01", "date": "2001-08-03", "source": "the High Representative's list 'Adoption dates and official gazettes "
                      "numbers' (ohr.int: SG RS, br. 37, petak 3. augusta 2001); the free issue list of online.slglasnik.org gives the same date (MH-2332)"},
        "notes": [
            "Law of the National Assembly of Republika Srpska, session of 24, 25 and 26 July 2001 (Број: 01-867/01), promulgated on 1 August 2001 "
            "(01-699/01), Službeni glasnik Republike Srpske 37/01 of 3 August 2001; in force on the eighth day after publication (čl. 15).",
            "Text: the Serbian (Cyrillic) copy posted by the Parliamentary Assembly of BiH in its press section, with the decree of promulgation above it (left out). "
            "It is a retyped copy, not a gazette page; it does not name the gazette number, which is taken from the High Representative's list. The National Assembly's list of "
            "laws begins in December 2003 and the gazette needs a login.",
            "Check: compared word by word with the Bosnian copy on the same site. They say the same, article by article, in ekavian and ijekavian forms; the Bosnian copy adds "
            "nothing of substance ('je ili u vlasništvu', '3 (tri) mjeseca' in čl. 12 st. 2). The mix of 'седница' and 'мјера' is in the source.",
            "Repairs: lines of one paragraph are joined; čl. 14 st. 2, 3 and 4, printed inside the lines of the paragraph before, start their own paragraph; Latin look-alike letters inside "
            "Cyrillic words ('гарантoвано', 'изношењa') and the 'a)' of čl. 6 are read as Cyrillic, and the Cyrillic 'х' of 'lex specialis' as Latin.",
            "Kept as printed: 'изражвања' (čl. 5 st. 3), 'ИЗУЗЕТЦИ' (čl. 6), 'докуменат' (čl. 10 st. 1) and 'чланом 10.(2) Европске конвенције' (čl. 7). The last sentence of čl. 6, on a line of its own after the list, is a second paragraph without a number.",
            "Amendments: the act lists of Službeni glasnik Republike Srpske 2001-2026 (gazette_toc.py --gazette rs --match KLEVET, 26 December 2026) name no act on defamation, and the National Assembly's list "
            "of laws has none. The list of 37/01 itself shows no laws, and 38 issues of 2001 show no act at all, so the lists of 2001 prove little; {unchecked}. "
            "Decisions of the Constitutional Court of Republika Srpska on this law were not searched. Čl. 14 speaks of čl. 174 to 182 of the criminal code of that time.",
        ],
    },
    {
        "dir": "rs/zakon-o-javnom-okupljanju", "title": "Zakon o javnom okupljanju", "read": rs_assembly,
        "gazette": "Službeni glasnik Republike Srpske 118/08",
        "url": NARS + "sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/Zakon_o_javnom_okupljanju_0.zip",
        "also": [NARS + "la/akti/usvojeni-zakoni/zakon-o-javnom-okupljanju"],
        "published": {"issue": "118/08", "date": "2008-12-16", "source": "the free act list of online.slglasnik.org (gazette_toc.py --gazette rs, MH-2332)"},
        "notes": [
            "Law of the National Assembly of Republika Srpska of 25 November 2008 (Broj: 01-1879/08), Službeni glasnik Republike Srpske 118/08; in force on the eighth day after publication (čl. 37). "
            "It ended the Zakon o okupljanju građana 21/96 (čl. 36).",
            "Text: the National Assembly's adopted text (.doc), in Latin; list items its author wrapped by hand are joined. No gazette page was found: the Government's site does not answer and the Internet Archive was offline on 26 December 2026. "
            "The adopted text can differ from the gazette.",
            "Kept as printed: **čl. 12 breaks off**: item đ) ends with 'i' and no item e) follows, so a further prohibited place may be missing (read the gazette before relying on the list). "
            "Lists run a, b, v, g, d, đ, e, ž, z, the Cyrillic order in Latin letters. 'odgovora za štetu' (čl. 28).",
            "Amendments: the National Assembly's list (filter 'okupljanj') has this law only, and the act lists of Službeni glasnik Republike Srpske 2009-2026 (gazette_toc.py --match OKUPLJ, 26 December 2026) show no act that amends or repeals it; {unchecked}.",
        ],
    },
    {
        "dir": "brcko/zakon-o-zastiti-od-klevete-brcko-distrikta-bosne-i-hercegovine", "title": "Zakon o zaštiti od klevete Brčko Distrikta Bosne i Hercegovine",
        "read": brcko_defamation, "titles": True, "gazette": "Službeni glasnik Brčko Distrikta BiH 14/03",
        "url": brcko_url(F_DEF, "000 14-03 Zakon o zas--titi od klevete.pdf"), "also": [brcko_page(F_DEF)],
        "notes": [
            "Law of the Assembly of Brčko District of 10 July 2003 (Broj: 0-02-022-213/03), Službeni glasnik Brčko Distrikta BiH 14/03; in force on the eighth day after publication (čl. 18).",
            "Text: the Assembly's PDF (Bosnian), printed with Win2PDF: č, ć, đ, š, ž and the quotation marks are outlines, read by scripts/corpus/win2pdf.py (its Times table was built from this file) and read through once. "
            "The numbers were compared with the Croatian edition: no difference. The table of contents and the enacting clause above čl. 1, and the stamp and signature, are left out.",
            "Repairs: article titles printed on the line of 'Član N' are put above it; two sentences broken over lines are joined (čl. 2, 16).",
            "Kept as printed: 'izenesenu' (čl. 6 st. 2), '(c)' for the third item of čl. 7 st. 1, which st. 2 cites as 'tački c', 'tjela' (čl. 4 b), and čl. 16, where the courts law lacks the opening of its bracket.",
            REGISTER_ONLY,
        ],
    },
    {
        "dir": "brcko/zakon-o-mirnom-okupljanju", "title": "Zakon o mirnom okupljanju", "read": brcko_assembly,
        "gazette": "Službeni glasnik Brčko distrikta BiH 29/20", "url": brcko_url(F_ASM, "01B29-20 Zakon o mirnom okupljanju.pdf"), "also": [brcko_page(F_ASM)],
        "notes": [
            "Law of the Assembly of Brčko District of 29 July 2020 (Broj: 01-02-964/20), Službeni glasnik Brčko distrikta BiH 29/20; in force on the eighth day after publication (čl. 34). It ended the Zakon o javnom okupljanju 28/12 (čl. 33).",
            "Text: the Assembly's PDF (Bosnian). The numbers were compared with the Croatian and Serbian editions: no difference in the law's text. Letterhead, enacting clause and signature are left out.",
            REGISTER_ONLY,
        ],
    },
    {
        "dir": "brcko/zakon-brcko-distrikta-bosne-i-hercegovine-o-izboru-i-promjeni-entitetskog-drzavljanstva",
        "title": "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva", "read": brcko_citizenship,
        "gazette": "Službeni glasnik Brčko distrikta BiH 32/09", "url": brcko_url(F_CIT, "000 32-09 " + F_CIT + ".pdf"), "also": [brcko_page(F_CIT)],
        "notes": [
            "Law of the Assembly of Brčko District of 28 October 2009 (Broj: 01-02-134/09), Službeni glasnik Brčko distrikta BiH 32/09; in force on the eighth day after publication, but not before the laws amending the citizenship laws of the "
            "Federation (High Representative's Decision 12/09) and of Republika Srpska (13/09) (čl. 11). It ended the law of the same subject 3/04, 40/04 (čl. 9).",
            "Text: the Assembly's PDF (Bosnian), whose font gives a lower-case 'đ' as 'Ď' (repaired). The numbers were compared with the Croatian and Serbian editions: no difference in the law's text.",
            "It predates the citizenship law of Republika Srpska in force (59/14) and the later amendments of the state and Federation laws.",
            REGISTER_ONLY,
        ],
    },
]
UNCHECKED = ("issues not conclusive since 2002: 2002: 1, 21, 29; 2003: 4, 25, 46, 72; 2004: 79; 2006: 48, 55, 80, 89, 96, 114; 2007: 21, 25, 33; 2008: 50, 58, 82, 109, 119; 2010: 45, 48, 51, 130; "
             "2012: 50, 80, 108; 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104")


def build(act: dict, offline: bool) -> None:
    folder = CORPUS / act["dir"]
    raw = folder / "raw" / re.sub(r"[^\w.-]+", "_", act["url"].rsplit("/", 1)[1].replace("%20", "_"))
    raw.parent.mkdir(parents=True, exist_ok=True)
    if not offline:
        raw.write_bytes(fetch_act.download(act["url"])[0])
    lines = act["read"](raw.read_bytes())
    heads: dict[str, str] = {}
    if act.get("titles"):   # the title stands on the line above 'Član N'
        kept: list[str] = []
        for line in lines:
            number = re.fullmatch(r"(?:Član|Члан) (\d+)\.?", line)
            if number:
                heads[f"čl. {number[1]}"] = kept.pop()
            kept.append(line)
        lines = kept
    articles = fetch_act.split_articles(lines, numbered_paragraphs=act["dir"].startswith("rs/zakon-o-zastiti"))
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['dir']}: {problems}")
    if act["dir"] == "rs/zakon-o-zastiti-od-klevete":   # the sentence after the list of čl. 6 is a paragraph of its own
        head, tail = articles[5]["paragraphs"][0].split("\nКада суд ")
        articles[5]["paragraphs"] = [head, "Када суд " + tail]
    for i, article in enumerate(articles):
        if heads:
            articles[i] = {"article": article["article"], "heading": heads[article["article"]], "paragraphs": article["paragraphs"]}
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": act["dir"].split("/")[0], "rank": "law", "gazette": act["gazette"],
            "source_urls": [act["url"]] + act["also"], "fetched_at": old.get("fetched_at", now) if offline else now,
            "consolidated": False, "articles": fetch_act.count_articles(articles)}
    if act.get("published"):
        meta["published"] = act["published"]
    meta["notes"] = [note.replace("{unchecked}", UNCHECKED) for note in act["notes"]]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    print(f"corpus/{act['dir']}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    for act in ACTS:
        build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
