#!/usr/bin/env python3
"""Ingests Brčko District's laws on elections, parties and deputies from the Assembly's register, skupstinabd.ba (MH-2869).

  python3 scripts/corpus/brcko_elections.py [--offline] [--only KEY]

  elections      Izborni zakon Brčko distrikta BiH 17/08 with 43/08 and 49/18 applied; articles numbered per chapter ('Član 1.1')
  organisations  Zakon o političkim organizacijama 12/02 with 19/07 and 2/08 applied
  financing      Zakon o finansiranju političkih stranaka iz budžeta Brčko distrikta BiH 29/04 with 14/07 and 19/07 applied
  immunity       Zakon o imunitetu 2/03
  deputies       Zakon o poslanicima Skupštine 6/18 (official consolidated text) with 8/19, 10/19 and 21/22 applied

Edit lists: scripts/corpus/amendments/brcko-<slug>.json. The build is procurement.py's (build_act), the reading of a page
brcko_criminal_special.py's (read). Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import contextlib
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import election_law  # noqa: E402
import pdf_text  # noqa: E402  (puts the vendored pypdf first on sys.path)
import procurement  # noqa: E402
import pypdf  # noqa: E402
import win2pdf  # noqa: E402
from brcko_criminal_special import GAZETTE, amendment, as_published, file_lines, read  # noqa: E402
from brcko_elections_notes import NOTES  # noqa: E402
from tax import brcko_page, brcko_url  # noqa: E402

# An article heading: never a running header, though its text with the digits masked recurs at the top of pages. The Win2PDF
# reader loses a letter drawn as the first path of a page: 'lan 6.'.
HEADING = re.compile(r"^[Čč]?lan \d+(\.\d+)?\.?$")
# 17/08: three subset fonts without an encoding hold only č, ć, đ, Č; read in context and against the gazette page (izbori.ba).
SUBSETS = {"F1": "čćČđ", "F4": "đčćČ", "F6": "č"}


class ElectionReader(pdf_text.PageReader):
    def font(self, resources, name):
        result = super().font(resources, name)
        if result and result[0] in SUBSETS:
            result[1].character_map.update({chr(i): letter for i, letter in enumerate(SUBSETS[result[0]], 1)})
        return result


def election_lines(raw: bytes) -> list[str]:
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = ElectionReader(reader)
    pages = [(float(page.mediabox.bottom), float(page.mediabox.top), pdf_text.to_lines(interpreter.page(page)))
             for page in reader.pages]
    with contextlib.redirect_stderr(io.StringIO()):
        lines = pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages, HEADING)), HEADING)
    out: list[str] = []
    for line in (re.sub(r"\s+", " ", line).strip() for line in lines if line.strip()):
        if out and line[0] in "čćđ":   # a line opening with a letter of another font was not joined to its sentence
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def win2pdf_lines(raw: bytes) -> list[str]:
    with contextlib.redirect_stderr(io.StringIO()):
        lines = win2pdf.pdf_lines(raw, HEADING)
    lines = [re.sub(r"^[Čč]?lan (?=\d+\.?$)", "Član ", line.strip()) for line in lines
             if not re.fullmatch(r"\d*", line.strip())]   # page numbers
    return [line.replace("gra" + win2pdf.UNKNOWN + "anske", "građanske") for line in lines]   # 2/03, the title of čl. 3


def read_checked(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines, notes = read(act, offline)
    if any(win2pdf.UNKNOWN in line for line in lines):
        raise SystemExit(f"{act['slug']}: a letter was not read")
    return lines, notes


def read_elections(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """Takes out the chapter titles ('Poglavlje 1' / 'Opće odredbe') and encodes 'Član 1.2' as 'Član 1002.' (election_law.py)."""
    lines, notes = read(act, offline)
    out, act["parts"], act["numbering_gaps"] = [], {}, []
    i, previous = 0, "čl. 0"
    while i < len(lines):
        if re.fullmatch(r"Poglavlje \d+", lines[i]):
            chapter = int(lines[i].split()[1])
            act["parts"][chapter] = f"{lines[i]} - {lines[i + 1]}"
            i += 2
            continue
        coded = election_law.encode([lines[i]])[0]
        if coded != lines[i]:
            number = "čl. " + coded.removeprefix("Član ").rstrip(".")
            act["numbering_gaps"].append(f"{number} follows {previous}")   # decode_elections checks the real numbers
            previous = number
        out.append(coded)
        i += 1
    return out, notes


def decode_elections(act: dict, articles: list[dict]) -> list[str]:
    election_law.decode(articles)
    if election_law.sequence(articles):
        raise SystemExit(f"{act['slug']}: gaps in the numbering")
    for i, article in enumerate(articles):
        chapter = int(re.match(r"čl\. (\d+)\.", article["article"]).group(1))
        articles[i] = {"article": article["article"], "part": act["parts"][chapter], "paragraphs": article["paragraphs"]}
    return []


def text_not_title(act: dict, articles: list[dict]) -> list[str]:
    """čl. 17 has no title: its one sentence, above the title of chapter V, was taken for one."""
    article = next(a for a in articles if a["article"] == "čl. 17")
    article["paragraphs"].append(article.pop("heading"))
    return []


def first_title(act: dict, articles: list[dict]) -> list[str]:
    """The title above čl. 1 was taken for the act's own."""
    for article in articles[:10]:
        if article.get("part"):
            raise SystemExit(f"{act['slug']}: {article['article']} has a title already")
        article["part"] = "OSNOVNE ODREDBE"
    articles[:10] = [{"article": a["article"], "part": a["part"], "paragraphs": a["paragraphs"]} for a in articles[:10]]
    return []


ELECTIONS = "Izborni zakon Brc--ko Distrikta"
ORGANISATIONS = "Zakon o politic--kim organizacijama"
FINANCING = "Zakon o finansiranju politic--kih stranaka"
IMMUNITY = "Zakon o imunitetu"
DEPUTIES = "Zakon o zastupnicima Skups--tine Brc--ko distrikta BiH"
IZBORI = "https://www.izbori.ba/Documents/documents/ZAKONI/"

ACTS = {
    "elections": {
        "slug": "izborni-zakon-brcko-distrikta-bosne-i-hercegovine",
        "title": "Izborni zakon Brčko distrikta Bosne i Hercegovine",
        "gazette": GAZETTE + "17/08, 43/08, 49/18",
        "published": {"issue": "17/08", "date": "2008-05-13",
                      "source": "gazette pages 561-565, 'Utorak, 13. maj 2008. god.' (" + IZBORI + "IZ_BRCKO_DISTRIKT-BOS.PDF)"},
        "url": brcko_url(ELECTIONS, "001 17-08 Izborni zakon Brcko distrikta BiH-Sl.glasnik BDBIH.pdf"),
        "lines": election_lines,
        "read": read_elections,
        "first": "Poglavlje 1",
        "last": "Stupanjem na snagu ovog zakona, stavlja se van snage",
        "line_fixes": [
            ("(u daljnjem tekstu:\nIzborni zakon BiH)", "(u daljnjem tekstu: Izborni zakon BiH)"),
            ("u skladu sa zakonom.\nUz prijavu", "u skladu sa zakonom. Uz prijavu"),
            ("uredno registrovana.\nPolitička", "uredno registrovana. Politička"),
            ("Hercegovine.\nCentralna", "Hercegovine. Centralna"),
            ("četrdeset osam\n(48) sati od učinjene", "četrdeset osam (48) sati od učinjene"),
            ("komisija BiH.\nPrigovor sadrži", "komisija BiH. Prigovor sadrži"),
            ("navedenim u prigovoru.\nStrane", "navedenim u prigovoru. Strane"),
            ("preostalih mandata.\nAko nezavisni", "preostalih mandata. Ako nezavisni"),
        ],
        "layout": {"allow_irregular": True},
        "fix": decode_elections,
        "amendments": [
            amendment(ELECTIONS, "43/08", "002 43-08 Zakon o izmjenama i dopunama Izbornog zakona Brcko distrikta BiH.pdf"),
            amendment(ELECTIONS, "49/18", "003 49-18 Zakon o izmjenama  i dopunama  Izbornog zakona BOS.pdf")],
        "also": [IZBORI + "IZ_BRCKO_DISTRIKT-BOS.PDF", IZBORI + "DOC010_IzBrC.pdf",
                 IZBORI + "BD/Izmjene_Izbornog_zakona_Brcko_distrikta-bos.pdf", brcko_page(ELECTIONS)],
    },
    "organisations": {
        "slug": "zakon-o-politickim-organizacijama",
        "title": "Zakon o političkim organizacijama",
        "gazette": GAZETTE + "12/02, 19/07, 2/08",
        "url": brcko_url(ORGANISATIONS, "000 12-02 Zakon o politic--kim organizacijama.pdf"),
        "lines": win2pdf_lines,
        "first": "OSNOVNE ODREDBE",
        "last": "Ovaj zakon stupa na snagu osmog dana",
        "layout": {"line_paragraphs": True},
        "fix": first_title,
        "line_fixes": [("slobodno osnivaju i\nu koje", "slobodno osnivaju i u koje")],
        "amendments": [
            amendment(ORGANISATIONS, "19/07", "000 19-07 Zakon o izmjenama i dopunama Zakona o politic--kim organizacijama.pdf"),
            amendment(ORGANISATIONS, "2/08", "000 02-08 Zakon o izmjeni zakona o politic--kim organizacijama.pdf")],
        "also": [brcko_page(ORGANISATIONS)],
    },
    "financing": {
        "slug": "zakon-o-finansiranju-politickih-stranaka-iz-budzeta-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o finansiranju političkih stranaka iz budžeta Brčko distrikta Bosne i Hercegovine",
        "gazette": GAZETTE + "29/04, 14/07, 19/07",
        "url": brcko_url(FINANCING, "000 29-04 Zakon o finansiranju politic--kih stranaka Brc--ko distriktu BiH.pdf"),
        "lines": win2pdf_lines,
        "first": "Član 1",
        "last": "2. Članovi 8 i 9 ovog zakona",
        "layout": {"numbered_paragraphs": True},
        "line_fixes": [("stranaka obezbjeđuju\nse u godini", "stranaka obezbjeđuju se u godini")],
        "amendments": [
            amendment(FINANCING, "14/07", "000 14-07 Zakon o izmjenama i dopunama Zakona o finansiranju politic--kih stranaka.pdf"),
            amendment(FINANCING, "19/07", "000 19-07 Zakona izmjenama i dopunama o fin. pol. stranaka B.pdf")],
        "also": [brcko_page(FINANCING)],
    },
    "immunity": {
        "slug": "zakon-o-imunitetu",
        "title": "Zakon o imunitetu",
        "gazette": GAZETTE + "2/03",
        "url": brcko_url(IMMUNITY, "000 02-03 Zakon o imunitetu.pdf"),
        "lines": win2pdf_lines,
        "first": "Član 1",
        "last": "Ovaj zakon stupa na snagu 8.",
        "layout": {"line_paragraphs": True},
        "line_fixes": [("drugačije predviđeno\novim", "drugačije predviđeno ovim"), ("pokretanje tog\nparničnog", "pokretanje tog parničnog")],
        "amendments": [],
        "also": [brcko_page(IMMUNITY)],
        **as_published("holds this one file"),
    },
    "deputies": {
        "slug": "zakon-o-poslanicima-skupstine-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o poslanicima Skupštine Brčko distrikta Bosne i Hercegovine",
        "gazette": GAZETTE + "6/18 (prečišćeni tekst: 29/04, 19/07, 2/08, 17/08, 1/09, 27/14, 52/17), 8/19, 10/19, 21/22",
        "url": brcko_url(DEPUTIES, "008 06-18 Zakon o poslanicima Skups--tine Brc--ko distrikta Bosne i Hercegovine, prec--is--c-eni tekst.pdf"),
        "first": "I. OPĆE ODREDBE",
        "last": "30. decembra 2008. godine, 12. jula 2014.",
        "letterhead": ("BOSNA I HERCEGOVINA", "факс: 049/215-516"),
        "layout": {"title_below": True, "allow_irregular": True},
        "numbering_gaps": ["čl. 17 has no text"],
        "fix": text_not_title,
        "line_fixes": [("21. maja 2008. godine,\n30. decembra", "21. maja 2008. godine, 30. decembra")],
        "amendments": [
            amendment(DEPUTIES, "8/19", "009 08-19 Zakon o izmjenama Zakona o poslanicima Skupstine BD BiH B.pdf"),
            amendment(DEPUTIES, "10/19", "010 10-19 Zakon o izmjenama Zakona o poslanicima Skupstine BD BiH B.pdf"),
            amendment(DEPUTIES, "21/22", "011  21-22 Zakon o izmjenama Zakona o zastupnicima u Skups--tini Brc--ko distrikta BiH  B.pdf")],
        "also": [brcko_page(DEPUTIES)],
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        procurement.build_act({"jurisdiction": "brcko", "read": read_checked, "reader": file_lines, "notes": NOTES[key], **ACTS[key]},
                              args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
