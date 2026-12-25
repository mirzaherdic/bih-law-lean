#!/usr/bin/env python3
"""Ingests the FBiH laws on the environment, nature, air, water, hunting, veterinary matters and advocates (MH-1624, MH-1636).

  python3 scripts/corpus/fbih_environment.py [--offline] [--only KEY]

Two kinds of source. The Parliament of FBiH's PDFs of the laws as adopted (environment 15/21, air 72/24, advocates),
whose text layer splits as it is. Gazette pages posted by the Federal Ministry of Agriculture, Water Management and
Forestry (water 70/06, hunting 4/06 with 8/10 and 81/14, veterinary matters 46/00): the Bosnian text is cut out of the
three language versions the pages print, decoded from the Latin YU font where it is set in one, the words the tight
setting breaks ("or gan", "pe riod") are joined, and the water law's article titles, printed in bold on the first line
of the article, are put on lines of their own (WATER_TITLES). Notes: fbih_environment_notes.py. The build is
procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import yu_font  # noqa: E402
from fbih_environment_notes import FISHING_TITLES, NATURE_TITLES, NOTES, WATER_TITLES  # noqa: E402
from fbih_forests import fetch as ministry_fetch  # noqa: E402

MINISTRY = "https://fmpvs.gov.ba/wp-content/uploads/"
REGISTER = "https://web.archive.org/web/{}id_/https://www.fbihvlada.gov.ba/bosanski/zakoni/{}"
PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/"
_fetch = labour_bylaws.fetch


def fetch(url: str) -> bytes:
    """The Ministry's server sends no intermediate certificate (fbih_forests.fetch)."""
    return ministry_fetch(url)[0] if url.startswith(MINISTRY) else _fetch(url)


_text_lines = labour_bylaws.text_lines


def text_lines(act: dict, raw: bytes) -> list[str]:
    """As labour_bylaws.text_lines, with the pages set in the Latin YU font decoded ("~lan 1.")."""
    lines = _text_lines(act, raw)
    return [yu_font.decode(line) for line in lines] if any("lan 1." in line and line[0] in "~^" for line in lines) else lines


labour_bylaws.fetch, labour_bylaws.text_lines = fetch, text_lines
# Words the gazette's setting breaks apart; no such pair of words occurs in the texts otherwise.
BROKEN = [(r"\b([Oo])r( - | )gan", r"\1rgan"), (r"\bpe( - | )riod", "period"), (r"\b([Pp])ro gram", r"\1rogram"),
          (r"\b([Ss])ta tus", r"\1tatus"), (r"\b([Dd])a tum", r"\1atum"), (r"\bderi vat", "derivat"), (r"\bstu pa\b", "stupa"),
          (r"\bten - der", "tender"), (r"\bra da\b", "rada"), (r"\bnor ma", "norma"), (r"\bra - dio\b", "radio"),
          (r"\bsprje- čavanje", "sprječavanje"), (r"hidromor- foloških", "hidromorfoloških"), (r"\bop er a tor\b", "operator"),
          (r"\bmed i( - | )cin(e|a)\b", r"medicin\2"), (r"\b([Mm])on ?i ?tor ?ing\b", r"\1onitoring"), (r"\bmin i mum\b", "minimum"),
          (r"\bpre ven tive\b", "preventive"), (r"\bme tab o lite\b", "metabolite"), (r"\bhor mone\b", "hormone"),
          (r"\bpes ti cide\b", "pesticide"), (r"\bnorma tive\b", "normative"), (r"\bmas ti tis-testa\b", "mastitis-testa"),
          (r"\bfarmakološ- kim\b", "farmakološkim"), (r"\bRa bies\b", "Rabies"), (r"\bNenj cas tle\b", "Nenjcastle"),
          (r"\(Of fice In - ter na tional des epi zo oties\)", "(Office International des epizooties)")]
# A line that ends here goes on in the next one ...
OPEN_END = re.compile(r"(\b(st|čl|tač|br|stav|stava|član|člana|članu|članom|tačka|od|do)\.?|tekstu:|kW -)$")
# ... and so does one followed by the rest of a reference ("čl. 51., 52.," / "53. i 54. ovoga zakona"), not by a list item.
REFERENCE = re.compile(r"\d+(?!\d)[a-z]?\.?,? ?(stav|st\.|tač|alinej|ovog|do\b|i\b|\d)")


def goes_on(line: str, following: str) -> bool:
    if re.match(r"(Član|[a-zđ]\)|[-–] |\()", following):
        return False
    if re.match(r"\d", following):
        return bool(OPEN_END.search(line) or REFERENCE.match(following) and re.search(r"(,|\bi)$", line))
    return bool(re.match(r"[a-zčćžšđ]", following)) or line.endswith("tekstu:") or following == "ISV."


def gazette_text(raw: bytes, start: str, end: str) -> list[str]:
    """The lines of one law out of the gazette pages: from the last line `start` before the first 'Član 1.' to `end`."""
    lines = labour_bylaws.text_lines({}, raw)
    first = max(i for i, line in enumerate(lines) if line == start)
    last = next(i for i in range(first, len(lines)) if lines[i].startswith(end))
    out: list[str] = []
    item = 0
    for line in lines[first:last]:
        for pattern, word in BROKEN:
            line = re.sub(pattern, word, line)
        if item and re.match(rf"{item + 1} [^\W\d]", line):   # "3 u slučaju …" after item "2.": its full stop is missing
            line = f"{item + 1}. " + line.split(" ", 1)[1]
        if m := re.match(r"(\d{1,2})\. ", line):
            item = int(m.group(1))
        elif line.startswith("Član "):
            item = 0
        # a sentence that goes on in the next column or page
        if out and goes_on(out[-1], line):
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def water(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    out: list[str] = []
    titles = dict(WATER_TITLES)
    number = 0
    for line in gazette_text(labour_bylaws.source(act, offline), "I. OSNOVNE ODREDBE", "Predsjedavajući"):
        if m := re.fullmatch(r"Član (\d+)\.", line):
            number = int(m.group(1))
        elif number in titles and out[-1] == f"Član {number}.":
            title = titles.pop(number)
            if not line.startswith(title):
                raise SystemExit(f"čl. {number}: {line[:80]!r} does not start with {title!r}")
            out.append(title)
            line = line[len(title):].strip()
        if line:
            out.append(line)
    if titles:
        raise SystemExit(f"titles not found: {titles}")
    return out, []


LOOKALIKES = str.maketrans("аеојсрхАЕОЈСРХКТНВМ", "aeojcphAEOJCPHKTHBM")   # Cyrillic letters typed inside Latin words


def adopted(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The Parliament's PDF, with the lines its layout breaks in mid-sentence joined."""
    out: list[str] = []
    for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)):
        line = re.sub(r"^(\(\d+\))(?=\S)", r"\1 ", line).translate(LOOKALIKES)
        if out and not re.match(r"[ivx]+\. ", line) and goes_on(out[-1], line):
            out[-1] += " " + line
        else:
            out.append(line)
    return out, []


def environment(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """'POGLAVLJE I' starts several lines (POGLAVLJE II, III …): the first chapter's two lines are made one."""
    lines = adopted(act, offline)[0]
    i = lines.index("POGLAVLJE I")
    return [f"{lines[i]} - {lines[i + 1]}"] + lines[i + 2:], []


def register_page(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """A page of the Government's old register (windows-1250), read from the Internet Archive's copy."""
    lines = fbih_register.text_lines(labour_bylaws.source(act, offline))
    return [re.sub(r"^(-)(?=\s?[^\s-])\s?", r"\1 ", re.sub(r"^Članak (\d+\.)$", r"Član \1", line)) for line in lines], []


def fishing(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The page lost the numbers of most list items: a line that starts with a small letter is one (marked "- " here;
    fishing_fix takes the mark off again, so that the items stand as printed)."""
    return ["- " + line if re.match(r"[a-zčćžšđ]", line) else line
            for line in register_page(act, offline)[0]], []


def fishing_fix(act: dict, articles: list[dict]) -> list[str]:
    """Takes the marks off and moves the group titles, printed as lines above an article, to `section` (and `part`)."""
    part = section = None
    for i, a in enumerate(articles):
        if section and a.get("part") == part:
            a["section"] = section
        for text in [t for t in a["paragraphs"] if t in FISHING_TITLES]:
            a["paragraphs"].remove(text)
            part = articles[i + 1]["part"]
            if text.startswith("VII "):
                for later in articles[i + 1:]:
                    if later["part"] == part:
                        later["part"] = text
                part = text
            else:
                section = text
        a["paragraphs"] = [text.replace("\n- ", "\n") for text in a["paragraphs"]]
    return []


# A line that ends without punctuation and goes on with a capital, a figure or a parenthesis on the next one.
NATURE_JOIN = {"obavjestiti": "Evropsku komisiju.", "Vlada Federacije": "BiH može odobriti", "Bosna i": "Hercegovina članica,",
               "stručno mišljenje": "Federalnog zavoda", "ugrožena,": "Federalni ministar zabranjuje", "zaštite prirode": "(ex-situ",
               "skladu sa ovim": "Zakonom.", "propisane ovim": "Zakonom,", "suprotne ovom": "Zakonu i", "ugovora koji je": "Bosna i",
               "st. 3. al. 1.,": "2., 3., 4.,", "zaštitnih mjera": "(čl. 115.", "ovlaštenika prava": "(čl. 75.",
               "dozvole ministarstva": "(čl. 76."}


def nature(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The register's page, whose lines break in mid-sentence: joined before a small letter and at NATURE_JOIN."""
    out: list[str] = []
    found = set()
    for line in register_page(act, offline)[0]:
        ends = [end for end, start in NATURE_JOIN.items() if out and out[-1].endswith(end) and line.startswith(start)]
        found.update(ends)
        if out and (ends or re.match(r"[a-zčćžšđ](?!\) )", line)
                    or re.match(r"\(u daljem|st\.1\.|Federalna strategija\)", line)):
            out[-1] += " " + line
        else:
            out.append(line)
    if found != set(NATURE_JOIN):
        raise SystemExit(f"joins not found: {set(NATURE_JOIN) - found}")
    return out, []


def nature_fix(act: dict, articles: list[dict]) -> list[str]:
    """Group titles printed above an article go to `section`; a category's name to `heading`; a definition's second line
    ("Regije su: …") and the categories "(1) …" of čl. 134 stay in their paragraph."""
    part = section = None
    for i, a in enumerate(articles):
        if section and a.get("part") == part:
            a["section"] = section
        titles = []
        while a["paragraphs"] and a["paragraphs"][-1] in NATURE_TITLES:
            titles.insert(0, a["paragraphs"].pop())
        if titles:
            part, section = articles[i + 1].get("part"), " / ".join(titles)
            if re.match(r"[IVX]+\. [A-ZČĆŽŠĐ]{2}", a["paragraphs"][-1]):   # the chapter's title above the group's
                chapter = a["paragraphs"].pop()
                for later in articles[i + 1:]:
                    if later["part"] == part:
                        later["part"] = chapter
                part = chapter
        if re.match(r"Kategorija [IV]+[ab]?: ", a["paragraphs"][0]) and "\n" not in a["paragraphs"][0]:
            a["heading"] = a["paragraphs"].pop(0)
    by_id = {a["article"]: a["paragraphs"] for a in articles}
    p = by_id["čl. 8"]
    k = next(i for i, text in enumerate(p) if text.startswith("Regije su:"))
    p[k - 1:k + 1] = ["\n".join(p[k - 1:k + 1])]
    p = by_id["čl. 134"]
    k = next(i for i, text in enumerate(p) if text.startswith("Zaštićene prirodne vrijednosti mogu se"))
    p[:k] = ["\n".join(p[:k])]
    return []


def noise_fix(act: dict, articles: list[dict]) -> list[str]:
    a = next(a for a in articles if a["article"] == "čl. 23")   # the last item goes on in a line of its own
    if not (a["paragraphs"][-2].endswith("sa podacima:") and a["paragraphs"][-1].startswith("LeqdB(A)")):
        raise SystemExit("čl. 23: not the list expected")
    a["paragraphs"][-2:] = [" ".join(a["paragraphs"][-2:])]
    return []


def gazette_reader(start: str, end: str):
    return lambda act, offline: (gazette_text(labour_bylaws.source(act, offline), start, end), [])


def headings(act: dict, articles: list[dict]) -> list[str]:
    """The article titles, which the act prints without parentheses under 'Član N.', moved to `heading`."""
    for a in articles:
        first = a["paragraphs"][0]
        if act["slug"] == "zakon-o-vodama" and a["article"] == "čl. 170":   # rules on a charge printed as lines between the items
            n = next(i for i, text in enumerate(a["paragraphs"]) if text.startswith("(2) "))
            a["paragraphs"][n - 3:n] = ["\n".join(a["paragraphs"][n - 3:n])]
        if len(a["paragraphs"]) > 1 and len(first) < 110 and re.match(r"[A-ZČĆŽŠĐ]", first) and not re.search(r"[.:;,]$", first):
            a["heading"] = a["paragraphs"].pop(0)
    return []


def waste_headings(act: dict, articles: list[dict]) -> list[str]:
    a = next(a for a in articles if a["article"] == "čl. 8")   # its title is printed with a full stop
    a["heading"] = a["paragraphs"].pop(0)
    a = next(a for a in articles if a["article"] == "čl. 5")   # the principles are a list after "su:", printed without marks
    a["paragraphs"] = ["\n".join(a["paragraphs"])]
    return headings(act, [a for a in articles if a["article"] != "čl. 8"])


ITEM = re.compile(r"^(\d{1,2}[a-z]?\.\s?|[a-zA-Z]\)\s|[-–] )")
LINES = {"line_paragraphs": True, "list_item": ITEM}
ACT_LIST = "act list of Službene novine FBiH {} on sluzbenilist.ba (gazette_toc.py, MH-1624)"


def law(key: str, slug: str, title: str, gazette: str, url: str, date: str, start: str, **more) -> dict:
    issue = gazette.split(",")[0]
    return {"jurisdiction": "fbih", "slug": slug, "title": title, "gazette": "Službene novine Federacije BiH " + gazette,
            "url": url, "start": start, "amendments": [], "notes": NOTES[key],
            "published": {"issue": issue, "date": date, "source": ACT_LIST.format(issue)}, **more}


WASTE_2017 = ("https://parlamentfbih.gov.ba/dom_naroda/v2/userfiles/file/Usvojeni%20materijali_2017/"
              "ZAKON%20o%20izmj%20i%20dopun%20Zak%20o%20Uprav%20Otpad__bos.pdf")
WASTE_2024 = PARLIAMENT + "Materijali%20u%20proceduri_2024/Zakon_upravljanju_%20otpadom_bos(1).pdf"
FISHING_2025 = PARLIAMENT + "Usvojeni%20materijali_2025/B%20-%20Zakon_slatkovodno_ribarstvo.pdf"
NATURE_2025 = PARLIAMENT + ("Usvojeni%20materijali_2025/Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20za%C5%A1titi%20"
                            "prirode.pdf")
ADOPTED = "Zakon%20o%20zastiti%20okolisa%20%20bosanski%20jezik.pdf"
HUNTING = MINISTRY + "2017/Lovstvo/Lovstvo-zakoni/"
ACTS = {
    "environment": law("environment", "zakon-o-zastiti-okolisa", "Zakon o zaštiti okoliša", "15/21",
                       PARLIAMENT + "Usvojeni%20materijali_2020/" + ADOPTED, "2021-02-24", "POGLAVLJE I - ", end="PREDSJEDAVAJU", read=environment),
    "air": law("air", "zakon-o-zastiti-zraka", "Zakon o zaštiti zraka", "72/24",
               PARLIAMENT + "Materijali%20u%20proceduri_2024/Prijedlog_Zakona_zastiti_zraka(1).pdf", "2024-09-13",
               "POGLAVLJE I –", end="PREDSJEDAVAJU", read=adopted),
    "advocates": law("advocates", "zakon-o-advokaturi-federacije-bosne-i-hercegovine",
                     "Zakon o advokaturi Federacije Bosne i Hercegovine", "1/25",
                     PARLIAMENT + "Usvojeni%20materijali_2025/B%20-%20Pr%20Zakona%20o%20advokaturi.pdf", "2025-01-10",
                     "GLAVA I. -", end="PREDSJEDAVAJU", read=adopted),
    "water": law("water", "zakon-o-vodama", "Zakon o vodama", "70/06", MINISTRY + "2020/11/zakon-o-vodama-fbih_sn.pdf",
                 "2006-11-20", "I. OSNOVNE ODREDBE", read=water, fix=headings, layout=LINES,
                 also=[MINISTRY + "2017/Vodoprivreda/Vode-zakoni/zakon-vode-7006.pdf"]),
    "hunting": law("hunting", "zakon-o-lovstvu", "Zakon o lovstvu", "4/06, 8/10, 81/14", HUNTING + "zakon-lov-406.pdf",
                   "2006-02-01", "I. OSNOVNE ODREDBE", read=gazette_reader("I. OSNOVNE ODREDBE", "Predsjedavajući"),
                   layout=LINES, amendments=[{"act": "8/10", "file": "8-10.pdf", "url": HUNTING + "zakon-lov-1008.pdf"},
                                             {"act": "81/14", "file": "81-14.pdf", "url": HUNTING + "zakon-lov-8114.pdf"}],
                   also=[HUNTING + "Zakon-lovstvo-preciscena-verzija.pdf"]),
    "veterinary": law("veterinary", "zakon-o-veterinarstvu", "Zakon o veterinarstvu", "46/00",
                      MINISTRY + "2017/Veterinarstvo/Veterinarstvo-zakoni/vet-zakonFBiH4600.pdf", "2000-11-02",
                      "I - OSNOVNE ODREDBE", read=gazette_reader("I - OSNOVNE ODREDBE", "Predsjedavajući"), layout=LINES),
    "waste": law("waste", "zakon-o-upravljanju-otpadom", "Zakon o upravljanju otpadom", "33/03, 72/09, 92/17, 72/24",
                 REGISTER.format("20251124185920", "2003/zakoni/38bos.htm"), "2003-07-19", "I OPĆE ODREDBE",
                 end="Predsjedavajući", read=register_page, reader="fbih_register", fix=waste_headings, layout=LINES,
                 keep=("prevencija -", "mjere opreznosti -", "odgovornost proizvođača", "princip zagađivač", "blizina ",
                       "regionalnost -"),
                 amendments=[{"act": "72/09", "file": "72-09.html",
                              "url": REGISTER.format("20260410115823", "2009/zakoni/43bos.htm")},
                             {"act": "92/17", "file": "92-17.pdf", "url": WASTE_2017},
                             {"act": "72/24", "file": "72-24.pdf", "url": WASTE_2024}]),
    "noise": law("noise", "zakon-o-zastiti-od-buke", "Zakon o zaštiti od buke", "110/12",
                 REGISTER.format("20251124185846", "2012/zakoni/35bos.html").replace("//www.", "//"), "2012-12-21",
                 "POGLAVLJE I. OPĆE ODREDBE", end="Predsjedavajući", read=register_page, reader="fbih_register", fix=noise_fix,
                 layout=LINES),
    "fishing": law("fishing", "zakon-o-slatkovodnom-ribarstvu", "Zakon o slatkovodnom ribarstvu", "64/04, 27/10, 10/25",
                   REGISTER.format("20251124185935", "2004/zakoni/44bos.htm"), "2004-11-20", "I OSNOVNE ODREDBE",
                   end="PREDSJEDAVAJUĆI", read=fishing, reader="fbih_register", fix=fishing_fix, layout=LINES,
                   amendments=[{"act": "10/25", "file": "10-25.pdf", "url": FISHING_2025}]),
    "nature": law("nature", "zakon-o-zastiti-prirode", "Zakon o zaštiti prirode", "66/13, 10/25",
                  REGISTER.format("20260415131601", "2013/zakoni/27bos.html").replace("//www.", "//"), "2013-08-28",
                  "I. OSNOVNE ODREDBE", end="Predsjedavajući", read=nature, reader="fbih_register", fix=nature_fix,
                  layout={"line_paragraphs": True, "list_item": re.compile(r"^(\([a-z]\) |[-–] )")},
                  amendments=[{"act": "10/25", "file": "10-25.pdf", "url": NATURE_2025}]),
    "monuments": law("monuments", "zakon-o-provedbi-odluka-komisije-za-zastitu-nacionalnih-spomenika",
                     "Zakon o provedbi odluka Komisije za zaštitu nacionalnih spomenika uspostavljene prema Aneksu 8. "
                     "Općeg okvirnog sporazuma za mir u Bosni i Hercegovini", "2/02, 8/02, 27/02, 6/04, 51/07",
                     REGISTER.format("20251124190006", "2002/zakoni/zakon%20o%20nacionalnim%20spomenicima_bos.htm"),
                     "2002-01-21", "I - OPĆE ODREDBE", end="Predsjedavajući", read=register_page, reader="fbih_register",
                     fix=headings, layout=LINES, repealed={"čl. 6": {"by": "51/07 čl. 2", "footnote": "Član 6. briše se."}},
                     amendments=[{"act": "27/02", "file": "27-02.html",
                                  "url": REGISTER.format("20251124190004", "2002/zakoni/23_bos.htm")},
                                 {"act": "6/04", "file": "6-04.html",
                                  "url": REGISTER.format("20251124185935", "2004/zakoni/2%20bos.htm")},
                                 {"act": "51/07", "file": "51-07.html",
                                  "url": REGISTER.format("20260412030416", "2007/zakoni/9bos.htm")}]),
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
