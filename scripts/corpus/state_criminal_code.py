#!/usr/bin/env python3
"""Ingests the state Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 37/03) as amended to 47/23 (MH-2313).

  python3 scripts/corpus/state_criminal_code.py [--offline]

The text is the law as the Parliamentary Assembly adopted it (37/03, the High Representative's law 3/03 with its correction 32/03),
with every amending act applied by amend.py from scripts/corpus/amendments/state-<slug>.json; labour_bylaws checks every inserted
text against the amending act. All copies come from the Prosecutor's Office of BiH. The result is compared, line by line, with the
Parliamentary Assembly's unofficial consolidated text of May 2023 (to 31/23): that text was put together on the uncorrected 3/03, so
its words differ in many places, but every number (penalty, amount, period, reference) must agree except in the articles of NUMBERS,
read by hand in MH-2313. The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

PROSECUTOR = "https://tuzilastvobih.gov.ba/files/docs/"
PARLIAMENT = "https://www.parlament.ba/law/"
CONSOLIDATED = PARLIAMENT + "DownloadDocument?lawDocumentId=bd6316aa-7517-4c21-8324-1902ebaebe90&langTag=bs"
LABEL = re.compile(r"\(\d+\) |[a-zčćžšđ]\) |Član \d+\.$|[XVI]+ - GLAVA |(OPĆI|POSEBNI) DIO$")
CHAPTER = re.compile(r"[XVI]+ - GLAVA ")

# Typing slips of the Prosecutor's Office's copy of 37/03: (as typed, as 3/03 or the sense has it, how often).
SLIPS: list[tuple[str, str, int]] = [
    ("najnovija mjera kazne", "najmanja mjera kazne", 1),
    ("takođerr", "također", 1),
    ("ocijepi", "otcijepi", 1),
    ("Hercego- vine", "Hercegovine", 1),
    ("tužio- ca", "tužioca", 1),
    ("snabdije- vanje", "snabdijevanje", 1),
    ("resursomu", "resursom", 1),
    ("štete,Đ", "štete,", 1),
    ("zločinačku organizacije organizaciju", "zločinačku organizaciju", 1),
    ("rok isplaće", "rok isplate", 1),
    ("Roba is st.", "Roba iz st.", 1),
    ("svrha kažnavanja", "svrha kažnjavanja", 1),
    ("lažanog iskaza", "lažnog iskaza", 1),
    ("(3) Povrede zakona ili običaja rata", "(2) Povrede zakona ili običaja rata", 1),
    ("tač. a),\nb) i d)", "tač. a), b) i d)", 1),
    ("tač.\nb) do d)", "tač. b) do d)", 1),
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The copy's lines without the division titles (kept in act["divisions"]); broken lines joined, slips corrected."""
    text = "\n".join(labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)))
    text = text[text.index("OPĆI DIO"):text.index("\nPS BiH broj 77/03")]
    done = []
    for old, new, count in SLIPS:
        if text.count(old) != count:
            raise SystemExit(f"slip {old!r} found {text.count(old)} times, expected {count}")
        text = text.replace(old, new)
        done.append(f"{old.strip()!r} -> {new.strip()!r}")
    out: list[str] = []
    joins = 0
    divisions = act["divisions"] = {}
    half = chapter = ""
    for line in text.split("\n"):
        above = out[-1] if out else ""
        if line in ("OPĆI DIO", "POSEBNI DIO"):
            half = line
        elif CHAPTER.match(line):
            chapter = line
        elif chapter and line.isupper():
            chapter += " " + line
        elif out and not LABEL.match(line) and (line[0].islower() or line[0] in "(0123456789" or above[-1] == ",") \
                and not re.match(r"Član \d+\.$", above):
            out[-1] = above + " " + line
            joins += 1
        else:
            out.append(line)
            number = re.match(r"Član (\d+)\.$", line)
            if number and chapter:
                divisions[f"čl. {number[1]}"] = f"{half} / {chapter}"
                chapter = ""
    return out, [
        f"Typing slips of the copy corrected ({len(done)}): " + "; ".join(done) + ".",
        f"Lines the copy breaks inside a sentence joined ({joins}×), most of them the penalty clause ('kaznit će se …') it prints on a "
        "line of its own.",
    ]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Puts the division titles on the articles."""
    part = ""
    for i, a in enumerate(articles):
        part = act["divisions"].get(a["article"], part)
        rest = {k: v for k, v in a.items() if k not in ("article", "part")}
        articles[i] = {"article": a["article"], "part": part, **rest}
    return []


# Articles whose numbers differ from the consolidated text, and why (compare).
NUMBERS = {
    "čl. 1": "the consolidation's footnote on its sources", "čl. 42a": "heading of the next article", "čl. 46": "spelling of 360 and 1/60",
    "čl. 50": "tač. e) as in the uncorrected 3/03", "čl. 71": "footnote", "čl. 72": "footnote", "čl. 73": "footnotes",
    "čl. 77": "line of čl. 78 printed above its number", "čl. 78": "the same", "čl. 81": "line of čl. 82 printed above its number",
    "čl. 82": "the same", "čl. 105": "heading of the next article", "čl. 156": "47/23", "čl. 188": "repealed by 8/10",
    "čl. 192": "heading of the next article", "čl. 203a": "47/23", "čl. 217": "st. 3 as in the uncorrected 3/03",
    "čl. 225": "repealed by 53/06", "čl. 239": "47/23",
}
FIGURE = re.compile(r"\d+(?:\.\d+)*|\b(?:jedn|dv|tri|četiri|pet|šest|sedam|osam|deset|dvanaest|dvadeset|trideset|najmanje|najviše|novčan|"
                    r"dugotrajn)\w*")


def compare(offline: bool) -> list[str]:
    """Compares the numbers of every built article with the Parliamentary Assembly's consolidated text to 31/23."""
    base = procurement.folder(ACT)
    pdf = base / "raw" / "consolidated.pdf"
    if not offline or not pdf.exists():
        pdf.write_bytes(labour_bylaws.fetch(CONSOLIDATED))
    text = "\n".join(labour_bylaws.text_lines(ACT, pdf.read_bytes()))
    theirs: dict[str, str] = {}
    article = ""
    for line in text[text.index("OPĆI DIO"):].split("\n"):
        head = re.search(r"Član (\d+)\s*\.?\s*([a-z]{0,2})\s*[.)]*(?:\s*\(.*\))?\s*$", line)
        if line.startswith("***"):
            break
        if head and len(line) < 130:
            article = f"čl. {head[1]}{head[2]}"
        elif article:
            theirs[article] = theirs.get(article, "") + " " + line
    different = set()
    for row in (base / "articles.jsonl").read_text(encoding="utf8").splitlines():
        a = json.loads(row)
        ours, their = FIGURE.findall(" ".join(a["paragraphs"])), FIGURE.findall(theirs.get(a["article"], ""))
        if a["article"] not in theirs or difflib.SequenceMatcher(None, ours, their, False).ratio() < 1:
            different.add(a["article"])
    return sorted(different ^ set(NUMBERS))


def amending(act: str, file: str) -> dict:
    return {"act": act, "file": act.replace("/", "-") + ".pdf", "url": PROSECUTOR + file}


NOTES: list[str] = [
    "Text of 37/03 (the law as the Parliamentary Assembly adopted it, which carries the corrections 32/03 made to the High Representative's "
    "3/03), with every amending act applied from its published text (scripts/corpus/amendments/state-krivicni-zakon-bosne-i-hercegovine.json, "
    "one entry per change). In force to 47/23 (2. 7. 2023). All copies are those of the Prosecutor's Office of BiH; those of 47/14, 22/15, "
    "40/15, 46/21, 31/23 and 47/23 are gazette pages.",
    "No official consolidated text was found. The Parliamentary Assembly's unofficial one (May 2023, to 31/23) stands on the uncorrected "
    "3/03 and misses its corrections (čl. 50 tač. e), 145 st. 1, 217 st. 3 and others), so it is not the base. Every number of the result was "
    "compared with it: they agree in all articles but those NUMBERS in the recipe explains.",
    "32/07 is cited by every amending act since 8/10, but no copy of its text was found; the consolidated text describes it as the "
    "Assembly's adoption of the High Representative's 54/04, which is applied here.",
    "Changes a later act replaced as a whole are not entered: 61/04 čl. 1, 3 to 5 (čl. 1, 186, 188, 189), 53/06 čl. 1 and 55/06 čl. 1 (čl. 1), all overtaken by 8/10; "
    "8/10 čl. 38, 69, 70, 74, 87 and 96 and the first change of its čl. 89 (čl. 74, 186, 187, 190, 202, 219 and 209 st. 1, replaced by 22/15 "
    "and 40/15), 8/10 čl. 105 for the text of čl. 239 (replaced by 47/23; the heading stays).",
    "46/21, 31/23 and 47/23 are laws the High Representative enacted by decisions 26/21, 10/23 and 13/23, on a provisional basis until the "
    "Parliamentary Assembly adopts them.",
    "Two vocabularies stand side by side: 37/03 has 'učinilac', 'osoba', 'uvjetna osuda' and references 'stava 1.', the acts since 53/06 "
    "'počinilac', 'lice', 'uslovni otpust' and 'stava (1)'.",
    "Kept as published: čl. 50 st. 1 tač. d) and e) both start from a minimum of one year in this copy of 37/03 but allow three months and "
    "thirty days; 32/03 wrote 'do jedne godine' in tač. e). čl. 53 st. 3 to 5 cite the points of st. 2 as they stood before 8/10 inserted "
    "tač. c). 8/10 deleted čl. 71 st. 4 and čl. 72 st. 3 without renumbering the rest. čl. 193 st. 4 cites 'člana 1. ovog zakona' for st. 1. "
    "čl. 211 st. 2 '100.0000 KM' (8/10). čl. 164 st. 6 tač. a) 'novčanom kaznom ili kaznom zatvora najmanje tri godine' (53/06). čl. 219b "
    "st. 3 'propustida'. čl. 1 st. 12 cites st. (9) for the military person, who stands in st. 11 since 8/10.",
]

ACT = {
    "jurisdiction": "state",
    "slug": "krivicni-zakon-bosne-i-hercegovine",
    "title": "Krivični zakon Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, "
               "46/21, 31/23, 47/23",
    "url": PROSECUTOR + "Krivicni_zakon_37_03_-_bos.pdf",
    "consolidated": False,
    "published": {"issue": "37/03", "date": "2003-11-22",
                  "source": "act list of Službeni glasnik BiH 37/03 on sluzbenilist.ba (gazette_toc.py, MH-2313)"},
    "repealed": {
        "čl. 188": {"by": "8/10 čl. 71", "footnote": "Član 188. briše se."},
        "čl. 225": {"by": "53/06 čl. 5", "footnote": "Član 225. (Odavanje službene tajne) briše se."},
    },
    "read": read,
    "start": "Član 1.",
    "layout": {"title_above": True},
    "fix": fix,
    "amendments": [
        amending("54/04", "Krivicni_zakona_izmjene_i_dopune_54_04_-_bos.pdf"),
        amending("61/04", "Krivicni_zakon_izmjene_61_04_-_bos.pdf"),
        amending("30/05", "Krivicni_zakon_dopuna_30_05_-_bos.pdf"),
        amending("53/06", "KZ_BiH_izmjene_i_dopune_53_06_bos.pdf"),
        amending("55/06", "Krivicni_zakon_izmjene_i_dopune_55_06_-_bos.pdf"),
        amending("8/10", "Krivicni_zakon_BiH_izmjene_i_dopune_8_10_bos.pdf"),
        amending("47/14", "Krivicni_zakon_BiH_dopuna_47_14_bos.pdf"),
        amending("22/15", "Krivicni_zakon_BiH_izmjena_22_15_bos.pdf"),
        amending("40/15", "KZ_BiH_izmjene_i_dopune_40_15_bos.pdf"),
        amending("35/18", "Krivicni_zakon_izmjena_i_dopune_35_18.pdf"),
        amending("46/21", "KZ_BiH_dopuna_46_21_b.pdf"),
        amending("31/23", "KZ_dopuna_31_23_bos.pdf"),
        amending("47/23", "KZ_BiH_izmjene_i_dopune_vp_13_23_47_23_bos.pdf"),
    ],
    "also": [PROSECUTOR + "Krivicni_zakon_3_03_-_bos.pdf", PROSECUTOR + "Krivicni_zakon_ispravka_32_03_-_bos.pdf", CONSOLIDATED,
             PARLIAMENT + "LawDetails?lawId=1202"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    offline = parser.parse_args().offline
    procurement.build_act(ACT, offline)
    unexpected = compare(offline)
    if unexpected:
        print("numbers differ from the consolidated text otherwise than NUMBERS says:", ", ".join(unexpected))
    return 1 if unexpected else 0


if __name__ == "__main__":
    sys.exit(main())
