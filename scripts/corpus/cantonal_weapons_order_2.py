#!/usr/bin/env python3
"""Ingests the laws on weapons and on public order of Srednjobosanski kanton, Kanton 10 and Hercegovačko-neretvanski
kanton (MH-1649); the first part of the group is cantonal_weapons_order.py (MH-1625).

  python3 scripts/corpus/cantonal_weapons_order_2.py [--offline] [--only KEY] [--dump FOLDER]

  * sw  Srednjobosanski: Zakon o nabavci, držanju i nošenju oružja i municije, 12/14, with 9/15 and 10/22
  * so  Srednjobosanski: Zakon o prekršajima protiv javnog reda i mira, 3/10
  * ho  Kanton 10: Zakon o javnom redu i miru, 6/23, with the correction 7/23
  * no  Hercegovačko-neretvanski: Zakon o javnom redu i miru, 9/09 (transcribed from the Ministry's scan)

PDFs with a text layer are read as usk_education reads its issues; the text of 6/23 and 7/23 is in transcribed/ and was
compared with the gazette pages. Amending acts are applied by amend.py from amendments/<jurisdiction>-<slug>.json and
every inserted text is checked to be in the amending act's text. --offline uses the files in each act's raw/ folder;
--dump writes the articles and amending texts as read. Notes: cantonal_weapons_order_2_notes.py; sources:
corpus/sources/<canton>.md and several.md, "weapons and public order laws (MH-1649)".
"""
import argparse
import collections
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import cantonal_weapons_order_2_notes as notes  # noqa: E402
import fetch_act  # noqa: E402
import hbz_spatial  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_health  # noqa: E402

pdf_text = usk.pdf_text
SBK, HBZ, HNK = "canton-srednjobosanski", "canton-10", "canton-hercegovacko-neretvanski"
GAZETTES = {SBK: "Službene novine Srednjobosanskog kantona", HBZ: "Narodne novine Hercegbosanske županije",
            HNK: "Službene novine Hercegovačko-neretvanskog kantona"}
SBK_SITE = "https://www.sbk-ksb.gov.ba/media/documents/sluzbene/"
WAYBACK = "https://web.archive.org/web/"

# (canton, issue): address, file name in raw/, SHA-256, and for a large issue the PDF pages read (0-based)
ISSUES = {
    (SBK, "12/14"): (SBK_SITE + "2014/bosanski_jezik_sluzbene_novine_12_2014.pdf", "sn-sbk-12-2014.pdf",
                     "d5ff554bccacd4a53fc598641bfe7a51cb35ba999bab7c996f9b8e33844c4e41", range(0, 24)),
    (SBK, "9/15"): (SBK_SITE + "2015/bosanski_jezik_sluzbene_novine_9_2015.pdf", "sn-sbk-09-2015.pdf",
                    "b47e7cd2ffff886644749a6db1bf17e8bff5c2461f38d55f5cf5d7e59d48407a", range(0, 3)),
    (SBK, "10/22"): (WAYBACK + "20250402232523id_/http://www.mupsbk-ksb.gov.ba/images/ZAKON/"
                     "Slu%C5%BEbene_novine_SBK_br._10-2022.pdf", "sn-sbk-10-2022.pdf",
                     "f3ced67a700246464cae732e17176e6e585c50b47ae54c736d107218a60c8dbc", None),
    (SBK, "3/10"): (WAYBACK + "20180909000734id_/http://mupsbk-ksb.gov.ba/images/zakoni/jrm.pdf", "jrm.pdf",
                    "2c47dfd86465bc7498ae78353babc1b6320f15e310cbf931ba8014bec4542d2f", None),
}

TRANSCRIBED = HERE / "transcribed"
# acts read from a committed text file instead of a PDF: (canton, issue): (file, address of the original)
TEXTS = {
    (HBZ, "6/23"): ("canton-10-zakon-o-javnom-redu-i-miru-6-23.txt",
                    WAYBACK + "20250403184654id_/https://www.mupk10.gov.ba/public/zakonski_propisi/Zakon%20o%20javnom%20redu"
                    "%20i%20miru%20HB%206_2023.pdf%20OVAJ.pdf"),
    (HBZ, "7/23"): ("canton-10-ispravak-zakona-o-javnom-redu-i-miru-7-23.txt",
                    WAYBACK + "20250403185344id_/https://www.mupk10.gov.ba/public/zakonski_propisi/narodne-novine-7.pdf"
                    "%20Ispravak%20tiskarske%20gre%C5%A1ke%20Zakon%20o%20ojavnom%20redu%20i%20miru%20HB%C5%BD.pdf"),
}
TEXTS[HNK, "9/09"] = ("canton-hercegovacko-neretvanski-zakon-o-javnom-redu-i-miru-9-09.txt",
                      "https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/org_cmnfsvlee00ec012soqo06q84/assets/"
                      "20260409_11_31-asset-639113311140395051.pdf")
BY_PARAGRAPH = {(HNK, "9/09")}   # transcribed from a scan by hand, a paragraph or item on each line

RUNNING = re.compile(r"^(NARODNE NOVINE|HERCEGBOSANSKE ŽUPANIJE|.*Str\. \d+ - Broj \d+.*|\d{1,2}\. \w+ 20\d\d\.( godine)?|"
                     r"Broj \d+ - Str\. \d+)$")
SIGNATURE = re.compile(r"^(Broj\s?:|Bosna i Hercegovina|Hercegbosanska županija Skupština)")
BREAKS = ("ć) ", "č) ", "dž) ", "đ) ", "lj) ", "nj) ", "š) ", "ž) ")
# a two-letter or accented item, or the item "d.d.)", that the layout prints on the line of the item before it
RUN_IN = re.compile(r"(?<=[.;,!”]) (?=(?:([a-z])\1|ć|č|dž|đ|lj|nj|š|ž|d\.d\.)\) ?[a-zčćžšđA-ZČĆŽŠĐ”“„])")
# a line that ends in the middle of a citation, before a line that begins like an item or a paragraph
DANGLING = re.compile(r"\b([Čč]lan(a|u|ak|ka|ku|kom|ci|aka|ova)?|sta(v|va|vu|vak|vka|vku|vci|vaka)|tač(ka|ke|ki)|"
                      r"toč(ka|ke|ki)|od|do|prije|broj:)$")

# the same in a list of paragraphs or items: "… (8), (9), / (11), (12) ovog", "točke b), c), d), / e) i f), stavak"
OPEN_LIST = ((re.compile(r"\(\d+\),$"), re.compile(r"\(\d+\)(,| i )")),
             (re.compile(r"\s[a-zčćž]\),?( i)?$"), re.compile(r"[a-z]\)(,| i | ov|$)")))

ACTS = {
    "sw": {"canton": SBK, "slug": "zakon-o-nabavci-drzanju-i-nosenju-oruzja-i-municije", "expected": 87,
           "title": "Zakon o nabavci, držanju i nošenju oružja i municije", "base": "12/14",
           "after": "426", "start": "Z A K O N", "amendments": [("9/15", "351"), ("10/22", "792")],
           "repealed": {"čl. 4": {"by": "10/22 čl. 2", "footnote": "Član 4. Zakona briše se."}}},
    "so": {"canton": SBK, "slug": "zakon-o-prekrsajima-protiv-javnog-reda-i-mira", "expected": 20,
           "title": "Zakon o prekršajima protiv javnog reda i mira Kantona Središnja Bosna", "base": "3/10",
           "start": "Z A K O N", "amendments": []},
    "ho": {"canton": HBZ, "slug": "zakon-o-javnom-redu-i-miru", "expected": 49, "title": "Zakon o javnom redu i miru",
           "base": "6/23", "start": "ZAKON", "published": ("2023-07-25", "Str. 471 - Broj 6 25. srpnja 2023."),
           "amendments": [("7/23", "ISPRAVAK")],
           "divisions": {"6/23": ("sankcioniran-jem", "alko-holizirano", "gestiku-lacijom,", "nogostu-pu,", "bman-juje"),
                         "7/23": ("pljuva-nje,", "napad-nutu", "konkludent-nim")}},
    "no": {"canton": HNK, "slug": "zakon-o-javnom-redu-i-miru", "expected": 19, "title": "Zakon o javnom redu i miru",
           "base": "9/09", "start": "ZAKON", "published": ("2009-12-31", "31. decembar 2009. … Broj 9 Strana 27"),
           "amendments": [], "alone": ("Ovlaštena službena lica mogu utvrditi",)},
}


def source(act: dict, number: str) -> str:
    key = (act["canton"], number)
    return TEXTS[key][1] if key in TEXTS else ISSUES[key][0]


def fetch(act: dict, number: str, offline: bool) -> bytes:
    """The issue's PDF, or of a large issue the pages that print the act."""
    url, name, sha, pages = ISSUES[act["canton"], number]
    raw = usk.fetch(url, ROOT / "corpus" / act["canton"] / act["slug"] / "raw" / name, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {sha}")
    if pages is None:
        return raw
    reader, writer = pdf_text.pypdf.PdfReader(io.BytesIO(raw)), pdf_text.pypdf.PdfWriter()
    for i in pages:
        writer.add_page(reader.pages[i])
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


STARTS = re.compile(r"^(Članak \d+[a-z]?\.$|\(\w|\d\)|[a-z]{1,2}\)|- |POGLAVLJE|[IVX]+ ?[A-Z]{3}|=== )")


def text_lines(name: str) -> tuple[list[str], list[tuple[str, str]], collections.Counter]:
    """Paragraph lines of a committed text file whose lines are the PDF's: a line that starts like none of STARTS
    continues the one before, unless it is one of UNNUMBERED."""
    raw = [line for line in (TRANSCRIBED / name).read_text(encoding="utf8").splitlines()
           if not line.startswith(("#", "==="))]
    words, hyphens, out, title = collections.Counter(), [], [], False
    for line in raw:
        tokens = line.split()
        for token in tokens[1:-1] if line.endswith("-") else tokens[1:]:
            token = token.strip(zdk_health.PUNCTUATION).lower()
            words[token] += 1
            for part in token.split("-"):
                words["#" + part] += 1
    for line in raw:
        open_title = bool(out) and out[-1].startswith("(") and ")" not in out[-1]
        heading = bool(out) and re.match(r"^[IVX]+ ?[A-Z]{3}", out[-1]) and line.isupper()
        after_heading = bool(out) and re.match(r"^Članak \d+", out[-1])
        after_title = title and not open_title
        if out and (open_title or heading or not (STARTS.match(line) or line.startswith(UNNUMBERED) or after_heading
                                                  or after_title or out[-1] == "ZAKON")):
            out[-1] = usk.join(out[-1], line, hyphens)
        else:
            out.append(line)
        title = len(out) > 1 and bool(re.match(r"^Članak \d+", out[-2])) and out[-1].endswith(")")
    return out, hyphens, words


UNNUMBERED = ("Prekršaj je počinjen na", "Sukladno principu")


def marker(line: str) -> str:
    """The number or letter at the start of a paragraph or item, written "(1) " or "a) ": the text layers have "(l)" for
    "(1)", "2)" for "(2)" (6/23 čl. 13), "(9 )" (12/14 čl. 27) and no space after many of them."""
    line = re.sub(r"^\(l\) ?", "(1) ", line)
    line = re.sub(r"^2\)(?=Za )", "(2) ", line)
    line = re.sub(r"^\((\d+) ?\) ?(?=\S)", r"(\1) ", line)
    return re.sub(r"^([a-z]{1,2})\)(?=\S)", r"\1) ", line)


def lines_of(act: dict, number: str, offline: bool):
    if (act["canton"], number) in BY_PARAGRAPH:
        text = (TRANSCRIBED / TEXTS[act["canton"], number][0]).read_text(encoding="utf8")
        return [line for line in text.splitlines() if not line.startswith(("#", "==="))], [], collections.Counter()
    if (act["canton"], number) in TEXTS:
        return text_lines(TEXTS[act["canton"], number][0])
    pages = [(top, bottom, [line for line in lines if not RUNNING.match(line.text.strip())])
             for top, bottom, lines in pdf_text.page_lines(fetch(act, number, offline), skip_white=True)]
    lines, hyphens = usk.joined_lines(pages, breaks=BREAKS)
    return lines, hyphens, zdk_health.inline_words(pages)


_CORPUS: list = []


def corpus_words() -> collections.Counter:
    """Every word of the corpus but these acts' (hbz_spatial.corpus_words): settles the words divided at line ends."""
    if not _CORPUS:
        saved, hbz_spatial.ACTS = hbz_spatial.ACTS, {a["slug"]: a for a in ACTS.values() if a["canton"] == HBZ}
        _CORPUS.append(hbz_spatial.corpus_words())
        hbz_spatial.ACTS = saved
    return _CORPUS[0]


def cut(lines: list[str], act: dict, item: str, start: str) -> list[str]:
    first = next(i for i, line in enumerate(lines) if line.startswith(item)) if item else 0
    first = next(i for i in range(first, len(lines)) if lines[i].startswith(start))
    end = next((i for i in range(first + 1, len(lines)) if SIGNATURE.match(lines[i])), len(lines))
    return lines[first:end]


QUOTED = re.compile(r"^([»„“]Član(?:ak)? \d+[a-z]?\.?”?) (?=\()")   # "»Član 7. (Kategorizacija oružja) …" run together
TITLED = re.compile(r"^(\([^()]*[a-zčćžšđ]\)) (?=[A-ZČĆŽŠĐ])")


def paragraphs_of(act: dict, number: str, item: str, start: str, offline: bool) -> tuple[list[str], dict]:
    """The act's (or the amending act's) paragraph lines, line-end hyphens settled."""
    lines, hyphens, words = lines_of(act, number, offline)
    lines, _, joined = usk.rejoin([marker(line) for line in cut(lines, act, item, start)], hyphens, (), BREAKS)
    out: list[str] = []
    for line in lines:
        if out and (DANGLING.search(out[-1]) and re.match(r"\(?[\da-z]{1,4}[.)]", line)
                    or any(a.search(out[-1]) and b.match(line) for a, b in OPEN_LIST)):
            joined.append(f"{out[-1][-25:]!r} / {line[:25]!r}")
            out[-1] += " " + line
        else:
            out += QUOTED.sub(r"\1\n", RUN_IN.sub("\n", line)).split("\n")
    split: list[str] = []
    for line in map(marker, out):   # "(Naslov) Tekst …" on one line: the title apart from its paragraph
        m = split and re.match(r"^[»„“]?(Član|Članak) \d+", split[-1]) and TITLED.match(line)
        split += [m.group(1), line[m.end():]] if m else [line]
    out = split
    out, divisions, compounds = zdk_health.dehyphenate(
        out, hyphens, words + corpus_words() if hyphens else words,
        {"title": f"{act['title']} {number}", "divisions": act.get("divisions", {}).get(number, ()),
         "compounds": act.get("compounds", {}).get(number, ())})
    return out, {"joined": joined, "divisions": divisions, "compounds": compounds}


def base_articles(act: dict, offline: bool) -> tuple[list[dict], dict]:
    lines, report = paragraphs_of(act, act["base"], act.get("after"), act["start"], offline)
    articles = usk.unmask(fetch_act.split_articles(usk.mask(lines), allow_irregular=True))
    for a in articles:
        a["paragraphs"] = [piece for p in a["paragraphs"] for piece in apart(p, act.get("alone", ()))]
    return articles, report


def apart(paragraph: str, alone: tuple[str, ...]) -> list[str]:
    """The paragraph cut before each line that starts like one of `alone`."""
    pieces = [""]
    for line in paragraph.split("\n"):
        if line.startswith(alone or ("\0",)):
            pieces.append(line)
        else:
            pieces[-1] += ("\n" if pieces[-1] else "") + line
    return [p for p in pieces if p]


def amending_text(act: dict, number: str, item: str, offline: bool) -> list[str]:
    lines = paragraphs_of(act, number, item, item, offline)[0]
    return [line.replace("»\u043e onesposobljavanju", "»o onesposobljavanju") for line in lines]   # 10/22 čl. 12: a Cyrillic о


def build(key: str, offline: bool, dump: str | None) -> None:
    act = ACTS[key]
    canton, slug, base = act["canton"], act["slug"], act["base"]
    articles, report = base_articles(act, offline)
    texts = {number: amending_text(act, number, item, offline) for number, item in act["amendments"]}
    if dump:
        Path(dump).mkdir(exist_ok=True)
        (Path(dump) / f"{key}.json").write_text(json.dumps({"articles": articles, "texts": texts, "report": report},
                                                           ensure_ascii=False, indent=1), encoding="utf8")
        return
    log = []
    if texts:
        edits = json.loads((HERE / "amendments" / f"{canton}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {n: " ".join(" ".join(t).split()) for n, t in texts.items()})
        log = amend.apply(articles, edits)
    n = fetch_act.count_articles(articles)
    if n != act["expected"]:
        raise SystemExit(f"{key}: {n} articles, expected {act['expected']}")
    issues = [base] + [number for number, _ in act["amendments"]]
    meta = {
        "title": act["title"], "jurisdiction": canton, "rank": "law",
        "gazette": act.get("gazette", f"{GAZETTES[canton]} " + ", ".join(issues)),
        "source_urls": [source(act, number) for number in issues],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": n,
    }
    if "published" in act:
        date, masthead = act["published"]
        meta["published"] = {"issue": base, "date": date, "source": f"the issue's masthead ('{masthead}')"}
    if "repealed" in act:
        meta["repealed"] = act["repealed"]
    extracted = ("Transcribed by hand from the scan (scripts/corpus/transcribed/); the recipe is scripts/corpus/"
                 "cantonal_weapons_order_2.py.") if (canton, base) in BY_PARAGRAPH else (f"Text as extracted (scripts/corpus/cantonal_weapons_order_2.py): running headers and page numbers "
                 f"dropped; the enacting clause above the title and the signature after the last article are left out.")
    if report["joined"]:
        extracted += (f" Lines rejoined where the layout broke a paragraph ({len(report['joined'])}): "
                      + "; ".join(report["joined"][:12]) + ("; …" if len(report["joined"]) > 12 else "") + ".")
    if report["divisions"]:
        extracted += f" {len(report['divisions'])} words divided at a line end were rejoined."
    if report["compounds"]:
        extracted += f" Line-end hyphens kept as part of the word: {', '.join(report['compounds'])}."
    meta["notes"] = notes.NOTES[key] + [extracted] + (["Edits applied: " + "; ".join(log) + "."] if log else [])
    folder = ROOT / "corpus" / canton / slug
    folder.mkdir(exist_ok=True)
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text(
        "".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{canton}/{slug}: {n} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in each act's raw/ folder")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", metavar="FOLDER", help="write what is read to FOLDER instead of building")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
