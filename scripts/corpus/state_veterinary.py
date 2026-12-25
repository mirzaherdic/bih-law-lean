#!/usr/bin/env python3
"""Ingests the state laws on animal welfare, veterinary matters, plant health and plant protection products (MH-1637).

  python3 scripts/corpus/state_veterinary.py [--offline] [--only KEY] [--repairs]

  welfare     Zakon o zaštiti i dobrobiti životinja 25/09 and
  veterinary  Zakon o veterinarstvu u Bosni i Hercegovini 34/02: the State Veterinary Office's retyped Bosnian texts
              (vet.gov.ba). Prilog 1 of 34/02, a table of diseases, is read by its columns (diseases()).
  plant       Zakon o zaštiti zdravlja bilja 23/03 and
  products    Zakon o fitofarmaceutskim sredstvima BiH 49/04: the gazette pages (Bosnian edition, Latin YU font,
              yu_font.decode) posted by the Plant Health Administration (uzzb.gov.ba), read from the Internet Archive because
              the Administration's site shows automated readers a browser check.

read() cuts the law out of the page, joins the words and lines the setting breaks, splits numbers printed on the line of
the item before, and takes the chapter and section titles out of the lines (split_articles leaves some of them in the
paragraph above); fix() puts them back as `part` and `section`. --repairs prints each repair, to be read against the PDF.
Notes: state_veterinary_notes.py. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
import yu_font  # noqa: E402
from fbih_environment import goes_on  # noqa: E402
from state_veterinary_notes import NOTES  # noqa: E402

REPAIRS: list[str] = []
# Words the gazette's tight setting breaks apart (49/04), and words the PDFs print without their spaces or hyphenated in
# the middle of a line; no such letters occur in the texts otherwise.
WORDS = [(r"\b([Oo])r gan", r"\1rgan"), (r"\bpe( - | )riod", "period"), (r"\b([Pp])ro gram", r"\1rogram"),
         (r"\bstu pa\b", "stupa"), (r"\boču vanje", "očuvanje"), (r"\bspre čavanje", "sprečavanje"),
         (r"\bmi - neral", "mineral"), (r"\bpoljo pri vred - ne\b", "poljoprivredne"), (r"\buprav lja - nje/ ", "upravljanje/"),
         (r"\brep ro duk cio - nim", "reprodukcionim"), (r"\bpo - ljo privred", "poljoprivred"),
         (r"\bupotreb lja - vati", "upotrebljavati"), (r"\bListaV\.([AB])kojasadrži", r"Lista V. \1 koja sadrži"),
         (r"; l2\) ", "; 12) "), (r"\b(Ministar|veteri|odred|međuna|odgovor|životi)- (stvo|narskih|bama|rodnim|nog|nja)\b", r"\1\2")]
CHAPTER = re.compile(r"[IVX]+ - [A-ZČĆŽŠĐ]")
LETTERED = re.compile(r"[A-E]\) [A-ZČĆŽŠĐ]")
NUMBERED = re.compile(r"\d\. [A-ZČĆŽŠĐ]")
NEW_PARAGRAPH = re.compile(r"\d{1,2}\. [A-ZČĆŽŠĐ]")   # also after "… iz stava 1. ovog člana."
ITEM = re.compile(r"(\d{1,2}|[a-zčćžšđ]{1,2})([.)]) ")


def is_title(act: dict, line: str, above: str = "") -> bool:
    """A chapter's or section's title, or the second line of the chapter title `above`."""
    if CHAPTER.match(line) or LETTERED.match(line) or line in act.get("titles", ()):
        return True
    return bool(CHAPTER.match(above)) and bool(re.search(r"[A-ZČĆŽŠĐ]{3}", line)) and line == line.upper() and not re.search(r"[.;,:]$", line)


def goes_on_here(previous: str, line: str) -> bool:
    """As goes_on, and a line in the middle of a sentence that starts with a capital ("na listi I." / "A i II. A.")."""
    if re.fullmatch(r"Član(ak)? \d+\.?", previous):   # "Član 3" of 34/02 has no full stop
        return False
    if NEW_PARAGRAPH.match(line) and not re.search(r"\b(st|čl|tač|br)\.$", previous):
        return False
    if re.match(r"(Član(ak)? \d|\(\w\) )", line) or ITEM.match(line):
        return goes_on(previous, line)
    if re.search(r"\b[IV]+\.$", previous) and re.match(r"[AB]\b", line):
        return True
    return goes_on(previous, line) or not re.search(r"[.:;,]$", previous)


def split_glued(line: str) -> list[str]:
    """An item number printed on the line of the item before it ("…, 13. do prijema odluke …"): the number must follow
    the line's own in the same style, after a mark that ends an item."""
    m = ITEM.match(line)
    if not m:
        return [line]
    label, mark = m.groups()
    following = str(int(label) + 1) if label.isdigit() else None
    if following and (n := re.search(rf"(?<=[.;,]) {following}{re.escape(mark)} (?=[^\W\d]{{2}})", line[m.end():])):
        head, tail = line[:m.end() + n.start()], line[m.end() + n.start() + 1:]
        if NEW_PARAGRAPH.match(tail) or not re.search(r"\b(st|stav|člana?|čl|tač|tačka|i|do)\.?$", head):
            REPAIRS.append(f"split: …{head[-40:]} ¦ {tail[:40]}…")
            return [head] + split_glued(tail)
    return [line]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    if act.get("yu"):
        lines = [yu_font.decode(line) for line in lines]
    first = next(i for i, line in enumerate(lines) if line.startswith(act["first"]))
    last = next(i for i in range(first, len(lines)) if re.match(r"PS ?BiH", lines[i]))
    out: list[str] = []
    after_heading = False   # the line above is an article's title, which ends without a mark
    for line in lines[first:last]:
        for old, new in act.get("lines", {}).items():
            line = line.replace(old, new)
        if line.startswith("(a) voće "):   # čl. 3 of 23/03: a list printed in one run
            line = re.sub(r" (?=\([b-g]\) )", "\n", line)
        for line in line.split("\n"):
            if out and (after_heading and line == "FFS" or not after_heading and not is_title(act, line, out[-1])
                        and not is_title(act, out[-1]) and goes_on_here(out[-1], line)):
                if not re.match(r"[a-zčćžšđ]", line):
                    REPAIRS.append(f"join: …{out[-1][-40:]} ¦ {line[:40]}…")
                out[-1] += " " + line
            else:
                after_heading = bool(out) and bool(re.fullmatch(r"Član(ak)? \d+\.?", out[-1]))
                out.append(line)
                continue
            after_heading = False
    text = []
    for line in out:
        for pattern, word in WORDS:
            line = re.sub(pattern, word, line)
        text += split_glued(line)
    act["divisions"] = divisions = {}
    lines, waiting = [], []
    chapter = numbered = lettered = None
    for line in text:
        if is_title(act, line, waiting[-1] if waiting else ""):
            waiting.append(line)
            continue
        if waiting and not re.match(r"Član(ak)? \d", line):
            raise SystemExit(f"{act['slug']}: title {waiting} above {line[:60]!r}")
        for title in waiting:
            if CHAPTER.match(title):
                chapter, numbered, lettered = title, None, None
            elif LETTERED.match(title):
                lettered = title
            elif NUMBERED.match(title):
                numbered, lettered = title, None
            else:   # a chapter title that goes on
                chapter += " " + title
        if waiting:
            divisions[re.search(r"\d+", line).group()] = (chapter, " / ".join(filter(None, [numbered, lettered])))
            waiting = []
        lines.append(line)
    return lines, []


def fix(act: dict, articles: list[dict]) -> list[str]:
    chapter = section = ""
    for a in articles:
        chapter, section = act["divisions"].get(a["article"][4:], (chapter, section))
        a.pop("section", None)
        keep = {k: a.pop(k) for k in ("heading", "paragraphs") if k in a}
        a["part"] = chapter
        if section:
            a["section"] = section
        for title in act.get("run_in", ()):   # an article's title printed on the line of its text
            if not keep.get("heading") and keep["paragraphs"][0].startswith(title + " "):
                keep = {"heading": title, "paragraphs": [keep["paragraphs"][0][len(title) + 1:]] + keep["paragraphs"][1:]}
        a.update(keep)
        if a["article"] in act.get("one_paragraph", ()):   # items "1. …" of one sentence, not paragraphs
            a["paragraphs"] = ["\n".join(a["paragraphs"])]
    if act["slug"] == "zakon-o-zastiti-zdravlja-bilja":   # paragraphs "1)", "2)" with items e), f) that hold lists "1. …"
        a = next(a for a in articles if a["article"] == "čl. 8")
        text = "\n".join(a["paragraphs"])
        cut = text.index("\n2) Detaljniji")
        a["paragraphs"] = [text[:cut], text[cut + 1:]]
    if act.get("annex"):
        articles.append({"article": "Prilog 1", "paragraphs": diseases(act)})
    return []


def welfare_fix(act: dict, articles: list[dict]) -> list[str]:
    """ and a title printed on the line of its text."""
    by_id = {a["article"]: a for a in articles}
    for ident, old, new in (("čl. 13", "br.\n4/02", "br. 4/02"), ("čl. 43", "na snagu\n2018. godine", "na snagu 2018. godine"),
                            ("čl. 42", "f), g),\nh) i i) ovog", "f), g), h) i i) ovog")):
        paragraphs = by_id[ident]["paragraphs"]
        if sum(old in text for text in paragraphs) != 1:
            raise SystemExit(f"{ident}: {old!r} not found once")
        by_id[ident]["paragraphs"] = [text.replace(old, new) for text in paragraphs]
    a = by_id["čl. 39"]
    title, text = re.fullmatch(r"(\(Pomoć policije [^)]*\)) (.*)", a.pop("paragraphs")[0], re.S).groups()
    a.update(heading=title, paragraphs=[text])
    return []


# The footnote of Prilog 1 on the gazette's page 1292 (vet-zak3402.pdf), which the retyped text leaves out (MH-1663).
ASTERISK = "* Zarazne bolesti od posebnog interesa (naročito opasne zarazne bolesti) za Bosnu i Hercegovinu"


def diseases(act: dict) -> list[str]:
    """Prilog 1 of 34/02: rows "code | Bosnian name | English name" and the lists' titles, one paragraph each."""
    raw = (labour_bylaws.folder(act) / "raw" / "source.pdf").read_bytes()
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, False)
    cells: list[tuple[float, str]] = []
    started = False
    for page in reader.pages:
        words: list[list] = []
        for p in sorted(interpreter.page(page), key=lambda p: (-round(p.y, 1), p.x0)):
            if words and abs(words[-1][-1].y - p.y) < 1 and p.x0 - words[-1][-1].x1 < 4:
                words[-1].append(p)
            else:
                words.append([p])
        for word in words:
            text = re.sub(r"\s+", " ", "".join(p.text for p in word)).strip()
            started = started or text.startswith("Lista A")
            if started and text and text != "*":   # the raised asterisk of A010 is a piece of its own
                cells.append((word[0].x0, text.replace("A010", "A010*")))
    rows: list[list[str]] = []
    for x, text in cells:
        if re.fullmatch(r"[ABC]\d{3}\*?|Oznaka", text):
            rows.append([text, "", ""])
        elif re.search(r" -\s", text) and x > 150:
            rows.append([text])
        elif text == "Naziv bolesti -":   # the header's third cell, set above its first
            continue
        elif text == "engleski":
            rows[-1][2] = "Naziv bolesti - engleski"
        else:
            column = 1 if x < 190 else 2
            old = rows[-1][column]
            rows[-1][column] = old + ("" if not old or old.endswith("tsetse-") else " ") + text
    if any(not all(row) for row in rows):
        raise SystemExit(f"Prilog 1: empty cells in {[row for row in rows if not all(row)]}")
    return [" | ".join(row) for row in rows] + [ASTERISK]


ARCHIVE = "https://web.archive.org/web/{}id_/http://uzzb.gov.ba:80/wp-content/uploads/2018/04/{}.pdf"
OFFICE = "https://www.vet.gov.ba/public/data/documents/"
MINISTRY = "https://fmpvs.gov.ba/wp-content/uploads/2017/"
NUMBERS = {"numbered_paragraphs": True, "title_below": True}


def law(key: str, slug: str, title: str, gazette: str, date: str, url: str, first: str, **more) -> dict:
    issue = gazette.split(",")[0]
    return {"jurisdiction": "state", "slug": slug, "title": title, "gazette": f"Službeni glasnik BiH {gazette}", "url": url,
            "first": first, "start": "Član 1.", "amendments": [], "notes": NOTES[key],
            "published": {"issue": issue, "date": date,
                          "source": f"act list of Službeni glasnik BiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-1637)"},
            **more}


ACTS = {
    "welfare": law("welfare", "zakon-o-zastiti-i-dobrobiti-zivotinja", "Zakon o zaštiti i dobrobiti životinja", "25/09, 9/18",
                   "2009-03-31", OFFICE + "348/zastita-dobrobit-%2025-Bos.pdf", "POGLAVLJE I. ", start="POGLAVLJE I. ", end="PSBiH", fix=welfare_fix,
                   amendments=[{"act": "9/18", "file": "9-18.html", "url": "https://www.sluzbenilist.ba/page/akt/u7hSWLcr8Cc="}],
                   also=[MINISTRY + "Veterinarstvo/Veterinarstvo-zakoni/vet-zakondobrobiti2509.pdf"]),
    "veterinary": law("veterinary", "zakon-o-veterinarstvu-u-bosni-i-hercegovini",
                      "Zakon o veterinarstvu u Bosni i Hercegovini", "34/02", "2002-11-22",
                      OFFICE + "346/Zakon%20o%20veterinarstu-bos.pdf", "I - OPĆE ODREDBE", layout=NUMBERS, read=read, fix=fix, annex=True,
                      lines={"i šema kontrole": "i shema kontrole"}, run_in=("Mjere na granici", "Stupanje na snagu"),
                      also=[MINISTRY + "Veterinarstvo/Veterinarstvo-zakoni/vet-zak3402.pdf"]),
    "plant": law("plant", "zakon-o-zastiti-zdravlja-bilja", "Zakon o zaštiti zdravlja bilja", "23/03", "2003-08-07",
                 ARCHIVE.format("20191113065228", "Zakon-o-za%C5%A1titi-zdravlja-bilja"), "I - OPĆE ODREDBE", yu=True,
                 layout=NUMBERS, read=read, fix=fix, one_paragraph=("čl. 3",),
                 lines={"4. Uvoz, izvoz i tranzit pošiljki A) Uvoz": "4. Uvoz, izvoz i tranzit pošiljki\nA) Uvoz"},
                 titles=("1. Organizacija i nadležnosti za provođenje mjera zaštite zdravlja bilja",
                         "1. Štetni organizmi, biljke, biljni proizvodi i regulirani objekti", "2. Zabrane i restrikcije",
                         "3. Registar proizvođača, prerađivača, uvoznika i distributera biljki, biljnih proizvoda i reguliranih "
                         "objekata.", "4. Uvoz, izvoz i tranzit pošiljki", "1. Vijeće ministara", "2. Uprava",
                         "3. Nadležni organi entiteta i Brčko Distrikta", "4. Inspekcijski nadzor"),
                 also=[MINISTRY + "Sumarstvo-lovstvo/sumarstvo-zakoni/3-Zakon-o-zastiti-zdravlja-bilja.pdf"]),
    "products": law("products", "zakon-o-fitofarmaceutskim-sredstvima-bosne-i-hercegovine",
                    "Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine", "49/04", "2004-11-02",
                    ARCHIVE.format("20191113051436", "Zakon-o-fitofarmaceutskim-sredstvima-BiH"), "I - OPĆE ODREDBE",
                    yu=True, layout=NUMBERS, read=read, fix=fix),
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--repairs", action="store_true", help="print the lines joined and split")
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            REPAIRS.clear()
            procurement.build_act(act, args.offline)
            if args.repairs:
                print("\n".join(REPAIRS))
    return 0


if __name__ == "__main__":
    sys.exit(main())
