#!/usr/bin/env python3
"""Ingests the school standards of Srednjobosanski kanton (MH-3190): the textbook standard, the pedagogical standards of
preschools, primary and secondary schools, and the criteria on teachers left without work.

  python3 scripts/corpus/sbk_school_standards.py [--offline] [--only SLUG]

Two acts come from whole issues on the Government's site, read by sbk_education_acts.act_articles: the textbook standard
(6/24 with 4/26) and the criteria (11/20; the points table of čl. 12 is set into rows by hand, TABLE, and its words are
compared with the page's). Three come from the Ministry's files: the standards for secondary schools (15/02) and for
preschools (17/04 with 8/06) are scans of the gazette without a text layer, transcribed by hand; the rulebook for primary schools
(8/05) is a Word-made PDF whose words are compared with the reading kept beside the transcriptions. The readings are
scripts/corpus/transcribed/canton-srednjobosanski-<slug>-<issue>.txt; their marks are explained at the head of each.

Every file is checked by its SHA-256. Edits: scripts/corpus/amendments/. Notes: sbk_school_standards_notes.json.
--offline uses the files in each act's raw/ folder. Python 3 standard library.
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
import sbk_education_acts as acts  # noqa: E402
import sbk_spatial as spatial  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import count_articles  # noqa: E402

READ = "2027-01-01"
MINISTRY = "https://mozks-ksb.ba/wp-content/uploads/"
ITEM = re.compile(r"- |\d+[a-z]?\. |[a-z]\) ")
TEXTBOOKS = "pravilnik-o-udzbenickom-standardu"
CRITERIA = "kriteriji-i-procedure-zbrinjavanja-nastavnika"
PRIMARY = "pravilnik-o-pedagoskim-mjerilima-za-osnovne-skole"
SECONDARY = "pedagoski-standardi-za-srednje-skole"
PRESCHOOL = "pedagoski-standardi-za-predskolski-odgoj-i-obrazovanje"
CRITERIA_TITLE = ["I PROCEDURE ZBRINJAVANJA NASTAVNIKA", "KOJI OSTAJU BEZ DIJELA NASTAVNE NORME,",
                  "PROGLAŠENJE TEHNOLOŠKOGA VIŠKA", "U OSNOVNIM I SREDNJIM ŠKOLAMA", "U SREDNJOBOSANSKOM KANTONU"]

# The points table of the criteria, čl. 12 st. (5): column one is the criterion, column two the points (read on the page
# and on the Ministry's scan of the Croatian text, which rules the same table).
TABLE = """\
Stručna sprema nastavnika i stručnih saradnika | Ispunjeni uvjeti predviđeni Zakonom o osnovnoj školi ili Zakonom o srednjoj školi, NPP-om i pedagoškim standardima
Na osnovu radnog staža |
Nastavnici i stručni saradnici – rad u obrazovanju nakon stjecanja odgovarajuće stručne spreme, uključujući i vrijeme osposobljavanja za samostalni rad | 1 – po svakoj navršenoj godini
Rad van obrazovanja | 0,51 – po svakoj navršenoj godini
Učešće u odbrani Bosne i Hercegovine dulje od dvije godine | 2
Invalidnost (dokaz od nadležne zdravstvene ustanove) | Prema postotku invalidnosti, za svaki postotak invalidnosti po 0,1 bod
Na osnovu socijalnog stanja |
Radnik koji jedini ostvaruje prihode a živi u četveročlanoj i višečlanoj porodici | 4
Radnik koji jedini ostvaruje prihode a živi u tročlanoj porodici | 3
Radnik koji jedini ostvaruje prihode a živi u dvočlanoj porodici | 2
Samohrani roditelj | 3
Roditelj teže hendikepiranog djeteta | 3
Pojedini prethodno navedeni kriteriji se ne isključuju [porodica / uža porodica (supružnici i djeca, djeca na redovnom školovanju] |
Izvrsnost / ocjena rada i zalaganja - Ocjenjuje komisija iz člana 9. | 1 – 3"""

ACTS = {
    TEXTBOOKS: {
        "title": "Pravilnik o udžbeničkom standardu", "gazette": "6/24, 4/26", "issue": "6/24", "date": "2024-05-29",
        "files": {
            "6/24": {"url": spatial.SITE + "/media/documents/Binder%206.pdf", "file": "sn-sbk-06-2024.pdf",
                     "sha256": "4a2ee2bcb72a15dbe2f987d3296d648c3b83aa63bbc92aac2836013626928543"},
            "4/26": {"url": spatial.SITE + "/media/documents/NOVINEE%204-26.pdf", "file": "sn-sbk-04-2026.pdf", "pages": (390, 391),
                     "sha256": "b02b475aadd0ace4110dfbef6a3a2e2ecbaeae22702c12cef2f81dcd00d6eb23"}},
        "read": {"pages": (320, 325), "after": "768", "start": "PRAVILNIK", "expected": 20,
                 "compounds": ["odgojno-obrazovnih", "odgojno-obrazovnim"], "drop": ["O UDŽBENIČKOM STANDARDU"],
                 "continues": ("– učenik i/ili učenik – sadržaj te", "(satnica predmeta / ukupna satnica)"), "fixes": [
                     ("III. POSTUPAK I KRITERIJI ODABIRA ČLANOVA", ["III. POSTUPAK I KRITERIJI ODABIRA ČLANOVA STRUČNE KOMISIJE ZA "
                                                                    "PROCJENU (MIŠLJENJE) UDŽBENIKA"])]},
    },
    CRITERIA: {
        "title": "Kriteriji i procedure zbrinjavanja nastavnika koji ostaju bez dijela nastavne norme, proglašenje "
                 "tehnološkoga viška u osnovnim i srednjim školama u Srednjobosanskom kantonu",
        "gazette": "11/20", "issue": "11/20", "date": "2020-08-31",
        "files": {"11/20": {"url": spatial.SITE + "/media/documents/sluzbene/2020/Slubene%20novine%20SBK%20br.11%20%20-%202020.pdf",
                            "file": "sn-sbk-11-2020.pdf", "sha256": "3c2509384c1ba29f079e8c6e914582a462cedec00a367ca10d73f543abef5df5"}},
        "read": {"pages": (224, 229), "after": "679", "start": "K R I T E R I J E", "expected": 17},
    },
    PRIMARY: {
        "title": "Pravilnik o pedagoškim mjerilima za osnovne škole", "gazette": "8/05",
        "files": {"8/05": {"url": MINISTRY + "2019/11/Pravilnik-o-pedago%C5%A1kim-mjerilima-za-osnovne-%C5%A1kole.pdf",
                           "file": "pravilnik-08-05.pdf", "sha256": "dd6288d9f6bfe77351f7de0ce6ad040759292bb1b902400068f3cd91a8281c2e"}},
        "labels": ["preambula"] + [f"čl. {n}" for n in "I II III IV V VI VII VIII IX X XI XII XIII".split()],
    },
    SECONDARY: {
        "title": "Pedagoški standardi za srednje škole", "gazette": "15/02", "issue": "15/02", "date": "2002-11-22",
        "files": {"15/02": {"url": MINISTRY + "2019/11/Pravilnik-o-pedagoskim-mjerilima-za-srednje-skole.pdf",
                            "file": "pravilnik-15-02.pdf", "sha256": "134f72e8938a3cca12b7107b5496d9855b0b1bdffba81cd986d37b1165dcb6c4"}},
        "labels": ["preambula"] + [f"čl. {n}" for n in "I II III IV V VI VII VIII IX X XI".split()],
    },
    PRESCHOOL: {
        "title": "Pedagoški standardi za predškolski odgoj i obrazovanje", "gazette": "17/04, 8/06", "issue": "17/04",
        "date": "2004-12-30",
        "files": {"17/04": {"url": MINISTRY + "2024/06/Pravilnik.pdf", "file": "pravilnik-17-04-08-06.pdf",
                            "sha256": "1a69bc36ca0497f06b20af2e52f20ef5284065e2d3e3c456804b5a13ad5499ab"}},
        "labels": [f"čl. {n}" for n in range(1, 17)], "amending": ["8/06"],
        "excerpt": {"chapters": ["I. OPĆE ODREDBE", "II. ULOGA PEDAGOŠKIH STANDARDA I OBLICI ODGOJNO-OBRAZOVNOG RADA",
                                 "III. PROGRAMI ODGOJA I OBRAZOVANJA PREDŠKOLSKE DJECE", "IV. KRITERIJI PEDAGOŠKIH STANDARDA",
                                 "V. BROJ ODGOJITELJA, STRUČNIH SARADNIKA I SARADNIKA", "VI. RUKOVODEĆE OSOBLJE",
                                 "VII. POMOĆNO I TEHNIČKO OSOBLJE",
                                 "VIII. STRUKTURA I OPIS RADNIH ZADATAKA U OKVIRU 40-SATNE RADNE SEDMICE"],
                    "left_out": [],
                    "note": "Not a choice of chapters: the only copy found, the Ministry's scan, ends on p. 1288 inside čl. 16. The rest of "
                            "čl. 16 (after its fifth item) and every later article (p. 1289 and after, their number not known) are "
                            "missing. Never say what the act does not provide without saying this."},
    },
}


def fetch(act: dict, slug: str, number: str, offline: bool) -> bytes:
    source = act["files"][number]
    raw = usk.fetch(source["url"], ROOT / "corpus" / spatial.JURISDICTION / slug / "raw" / source["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != source["sha256"]:
        raise SystemExit(f"{slug} {number}: SHA-256 {digest}, expected {source['sha256']}")
    return raw


def readings(slug: str, number: str) -> list[str]:
    path = HERE / "transcribed" / f"{spatial.JURISDICTION}-{slug}-{number.replace('/', '-')}.txt"
    return [line for line in path.read_text(encoding="utf8").splitlines() if line and not line.startswith(("#", "==="))]


def split(lines: list[str]) -> list[dict]:
    """The entries of a reading: '% ' a part, '@ X | title' an entry, '* ' a subheading, which the text after it joins; '¶ '
    opens a paragraph, '+' continues one on a new line, and so do a list item and a table row."""
    entries: list[dict] = []
    part, attach = None, False
    for line in lines:
        if line.startswith("% "):
            part = line[2:]
        elif line.startswith("@ "):
            label, _, title = line[2:].partition("|")
            label = label.strip()
            entry = {"article": label if label.startswith(("čl.", "preambula")) else f"čl. {label}", "part": part}
            if title.strip():
                entry["heading"] = title.strip()
            entries.append({**entry, "paragraphs": []})
            attach = False
        else:
            paragraphs = entries[-1]["paragraphs"]
            subheading = line.startswith("* ")
            opens = line.startswith("¶ ")
            text = line[2:] if subheading or opens else line[1:] if line.startswith("+") else line
            text = text.removesuffix(" |").strip()
            joins = attach or not (subheading or opens) and (line.startswith("+") or " |" in line or ITEM.match(line))
            if joins and paragraphs:
                paragraphs[-1] += "\n" + text
            else:
                paragraphs.append(text)
            attach = subheading
    return entries


def words(text: str) -> collections.Counter:
    return collections.Counter(re.findall(r"\w+", text))


def check_primary(raw: bytes, lines: list[str]) -> None:
    """The reading has the words and numbers of the file, each as often. The layout mode of the extraction is used: the plain
    one drops three table cells (12 and 15 in chapter II, the 2 of row 1. 8. in chapter V)."""
    pages = usk.pdf_text.pypdf.PdfReader(io.BytesIO(raw)).pages
    text = "\n".join(p.extract_text(extraction_mode="layout") for p in pages)
    text = " ".join(text.split())
    text = text[text.index("Pedagoškim mjerilima utvrđuju se zajednička"):text.index("Broj: 01-38-80/05")]
    ours = words("\n".join(line.replace("@ preambula", "") for line in lines))
    extra, missing = ours - words(text), words(text) - ours
    # chapter VI is printed 'IV.'
    if extra != {"VI": 1} or missing != {"IV": 1}:
        raise SystemExit(f"8/05: words not in the file {dict(extra)}, words left out {dict(missing)}")


def criteria_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    """The criteria: every hyphen at a line end divides a word (none of the lists' pairs is a compound), and the table, which
    the extraction runs together, is replaced by TABLE after a comparison of the words."""
    lines, hyphens = usk.joined_lines(spatial.some_pages(raw, *act["pages"]), breaks=spatial.BREAKS)
    lines = spatial.cut(lines, act["after"], act["start"])
    for line in CRITERIA_TITLE:
        lines.remove(line)
    lines, _, joined = usk.rejoin(lines, hyphens, ("Ova odrednica",), breaks=spatial.BREAKS)
    for left, right in hyphens:
        lines = [line.replace(f"{left}-{right}", left + right) for line in lines]
    first = next(i for i, line in enumerate(lines) if line.startswith("Stručna sprema nastavnika"))
    end = next(i for i, line in enumerate(lines) if line.startswith("(6) Nastavnici koji su primljeni"))
    if words(" ".join(lines[first:end])) != words(TABLE):
        raise SystemExit("11/20: the words of the table in čl. 12 are not those of TABLE")
    lines[first:end] = ["@TABLE@"]
    articles = usk.unmask(acts.split_articles(usk.mask(lines, True)))
    table = "\n".join(row.removesuffix(" |") for row in TABLE.splitlines())
    for article in articles:
        merged: list[str] = []
        for paragraph in article["paragraphs"]:
            if paragraph == "@TABLE@":
                merged[-1] += "\n" + table
            else:
                merged.append(paragraph.replace("@TABLE@", table))
        article["paragraphs"] = merged
    problems = acts.check_sequence(articles)
    if problems:
        raise SystemExit(f"11/20: {problems[:5]}")
    return articles, {"joined": [], "kept": []}


def build(slug: str, act: dict, offline: bool) -> None:
    raw = {number: fetch(act, slug, number, offline) for number in act["files"]}
    base = next(iter(act["files"]))
    texts: dict[str, str] = {}
    if slug == CRITERIA:
        articles, _ = criteria_articles(raw[base], act["read"])
    elif "read" in act:
        drop_tail = ["STRUČNE KOMISIJE ZA PROCJENU (MIŠLJENJE)", "UDŽBENIKA"]
        articles, _ = acts.act_articles(raw[base], {**act["read"], "title": act["title"], "drop": act["read"]["drop"] + drop_tail})
        for number in list(act["files"])[1:]:
            lines, _ = usk.joined_lines(spatial.some_pages(raw[number], *act["files"][number]["pages"]))
            texts[number] = " ".join(" ".join(lines).split())
    else:
        lines = readings(slug, base)
        if slug == PRIMARY:
            check_primary(raw[base], lines)
        articles = split(lines)
        if [a["article"] for a in articles] != act["labels"]:
            raise SystemExit(f"{slug}: entries {[a['article'] for a in articles]}")
        # an amendment quotes the words and the page sets them beside the group of children: compared without the cell mark
        texts = {n: " ".join(readings(slug, n)) for n in act.get("amending", [])}
    expected = act["read"]["expected"] if "read" in act else len(act["labels"])
    if len(articles) != expected:
        raise SystemExit(f"{slug}: {len(articles)} entries, expected {expected}")
    path = HERE / "amendments" / f"{spatial.JURISDICTION}-{slug}.json"
    edits = json.loads(path.read_text(encoding="utf8")) if path.exists() else []
    usk.check_inserted([{**e, "new": e["new"].split(" | ")[-1]} if "new" in e else e for e in edits], texts)
    log = amend.apply(articles, edits)
    write(slug, act, articles, log)


def write(slug: str, act: dict, articles: list[dict], log: list[str]) -> None:
    folder = ROOT / "corpus" / spatial.JURISDICTION / slug
    notes = json.loads((HERE / "sbk_school_standards_notes.json").read_text(encoding="utf8"))[slug]
    meta = {
        "title": act["title"], "jurisdiction": spatial.JURISDICTION, "rank": "bylaw",
        "gazette": f"{spatial.GAZETTE_NAME} {act['gazette']}",
        "source_urls": [f["url"] for f in act["files"].values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes + ["Source files (SHA-256): " + "; ".join(f"{n} {f['url']} {f['sha256']}" for n, f in act["files"].items())
                          + f". Read {READ}; recipe scripts/corpus/sbk_school_standards.py."]
        + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    if "date" in act:
        meta["published"] = {"issue": act["issue"], "date": act["date"], "source": "the running header of the issue's pages"}
    if "labels" in act:
        meta["paragraphs_by_position"] = True
    if "excerpt" in act:
        meta["excerpt"] = act["excerpt"]
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("consolidation", "norms_partial", "validity") if k in previous})
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} entries, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    parser.add_argument("--only", choices=list(ACTS), help="one act")
    args = parser.parse_args()
    for slug in [args.only] if args.only else ACTS:
        build(slug, ACTS[slug], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
