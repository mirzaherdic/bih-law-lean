#!/usr/bin/env python3
"""Ingests the FBiH Zakon o budžetima u Federaciji Bosne i Hercegovine (102/13 … 6/26; MH-1068, gap found in MH-1038).

  python3 scripts/corpus/fbih_budgets.py [--offline] [--compare]

Text: the Government of FBiH's registers of laws (fbih_register.py): 102/13 and the amending laws 13/14, 8/15, 91/15, 102/15,
104/16, 5/18, 11/19, 25a/22 (listed under 25/22 in the act list of sluzbenilist.ba), 7/25 and 6/26, applied by amend.py from
scripts/corpus/amendments/fbih-zakon-o-budzetima-u-federaciji-bosne-i-hercegovine.json. The register's link to 99/19 is dead
and it does not list the correction 9/14: their wording is read from the Federal Ministry of Finance's unofficial
consolidation to 6/26 (99/19 also in the OHR's English translation).

--compare prints every word difference between the built text and that consolidation. The build is procurement.py's
(build_act). Python 3 standard library and the vendored pypdf (pdf_text).
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from fbih_budgets_notes import NOTES  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
NEW_REGISTER = "https://fbihvlada.gov.ba/bs/"
MINISTRY = "https://fmf.gov.ba/Content/Open/102739"
OHR = "https://www.ohr.int/ohr-dept/legal/laws-of-bih/pdf/New2021/FBH_99-19.pdf"
SLUG = "zakon-o-budzetima-u-federaciji-bosne-i-hercegovine"
# Lines the page breaks before a number or a capital letter, joined to the line before: (its end, the next line's start).
BREAKS = [("iz člana 20. stav", "3. tačka 5. ovog zakona"), ("programa javnih investicija Bosne i", "Hercegovine."),
          ("garancijama u Federaciji Bosne i", "Hercegovine.")]
# čl. 29: letters the register prints as '?' (Cyrillic look-alikes in the original), as the Ministry's consolidation reads.
LOST = [
    ("u t?ku z? či?u su r??liz?ci?u osigurani izv?ri fin?nsir?nj?,",
     "u toku za čiju su realizaciju osigurani izvori finansiranja,"),
    ("pri?rit?tn? projekte i programe z? koje je", "prioritetne projekte i programe za koje je"),
    ("izv??sn? d? ć? biti osigurana sr?dstv? za njihovo fin?nsir?nj? i",
     "izvjesno da će biti osigurana sredstva za njihovo finansiranje i"),
    ("pri?rit?tn? projekte i programe z? k??? nisu osigurani izv?ri fin?nsir?nj? u m?m?ntu izr?d?",
     "prioritetne projekte i programe za koje nisu osigurani izvori finansiranja u momentu izrade"),
]
# Words a spelling checker turned into English on the register's page; the Ministry's consolidation prints the Bosnian word.
WORDS = [("trogodišnji document", "trogodišnji dokument"), ("minister finansija)", "ministar finansija)"),
         ("kantonalni ministry finansija", "kantonalni ministri finansija")]
ITEM = re.compile(r"^(\d{1,2}\. |\d\) [A-Z]|[a-z]\) |- )")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = [re.sub(r"\s+", " ", x).strip() for x in fbih_register.text_lines(labour_bylaws.source(act, offline))]
    lines = [x for x in lines if x]
    for before, after in BREAKS:
        k = [i for i in range(1, len(lines)) if lines[i - 1].endswith(before) and lines[i].startswith(after)]
        if len(k) != 1:
            raise SystemExit(f"broken line {before!r} / {after!r} found {len(k)} times")
        lines[k[0] - 1:k[0] + 1] = [lines[k[0] - 1] + " " + lines[k[0]]]
    text = "\n".join(lines)
    for old, new in LOST + WORDS:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n"), []


def fix(act: dict, articles: list[dict]) -> list[str]:
    """One entry per paragraph as the page prints it, the list items under the paragraph they belong to."""
    for entry in articles:
        paragraphs: list[str] = []
        for line in "\n".join(entry["paragraphs"]).split("\n"):
            if ITEM.match(line) and paragraphs:
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
        entry["paragraphs"] = paragraphs
    return []


def amendment(issue: str, url: str, transcription: str = "") -> dict:
    out = {"act": issue, "file": issue.replace("/", "-") + (".pdf" if url == MINISTRY else ".html"), "url": url}
    if transcription:
        out["transcription"] = transcription
    return out


ACT = {
    "jurisdiction": "fbih",
    "slug": SLUG,
    "title": "Zakon o budžetima u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, "
               "7/25, 6/26",
    "url": REGISTER + "2013/zakoni/42bos.html",
    "reader": "fbih_register",
    "read": read,
    "fix": fix,
    "start": "I. OPĆE ODREDBE",
    "end_line": "Predsjedavajući",
    "layout": {"line_paragraphs": True},
    "amendments": [
        # the words the Ministry's consolidation marks (italic) in čl. 29-31
        amendment("9/14", MINISTRY, "Program javnih investicija Federacije Bosne i Hercegovine (u daljnjem tekstu: Program javnih "
                                    "investicija FBiH) Programa Prijedloga programa"),
        amendment("13/14", REGISTER + "2014/zakoni/5.html"),
        amendment("8/15", REGISTER + "2015/zakoni/1.html"),
        amendment("91/15", REGISTER + "2015/zakoni/19.html"),
        amendment("102/15", REGISTER + "2015/zakoni/29.html"),
        amendment("104/16", REGISTER + "2016/zakoni/28.html"),
        amendment("5/18", REGISTER + "2018/zakoni/3.html"),
        amendment("11/19", REGISTER + "2019/Zakoni/3.htm"),
        # čl. 102 item 3 and čl. 105g as the Ministry's consolidation prints them
        amendment("99/19", MINISTRY, "15. aprila Izuzetno i isključivo u svrhu osiguranja finansiranja Grada Mostara u 2020. godini, Budžet "
                                     "Grada Mostara kao i Odluku o izvršavanju Budžeta za 2020. godinu, donijet će i biti odgovoran za njegovu "
                                     "provedbu gradonačelnik Grada Mostara, uz saglasnost načelnika za finansije Grada Mostara."),
        amendment("25a/22", NEW_REGISTER + "17-zakon-o-izmjenama-i-dopunama-zakona-o-budzetima-u-federaciji-bosne-i-hercegovine"),
        amendment("7/25", NEW_REGISTER + "4-zakon-o-izmjenama-i-dopuni-zakona-o-budzetima-u-federaciji-bosne-i-hercegovine"),
        amendment("6/26", NEW_REGISTER + "3-zakon-o-izmjenama-i-dopunama-zakona-o-budzetima-u-federaciji-bosne-i-hercegovine"),
    ],
    "also": [REGISTER + "2013/zakoni/42hrv.html", OHR],
    "notes": NOTES,
    "published": {"issue": "102/13", "date": "2013-12-25",
                  "source": "act list of Službene novine FBiH 102/13 on sluzbenilist.ba (gazette_toc.py, MH-1068)"},
}


def compare() -> None:
    base = procurement.folder(ACT)
    ours = [json.loads(x) for x in (base / "articles.jsonl").open(encoding="utf8")]
    theirs: dict[str, list[str]] = {}
    key = None
    for line in pdf_lines((base / "raw" / "99-19.pdf").read_bytes()):
        line = line.strip()
        m = re.match(r"(?:Član )?(\d+) ?([a-z]?)\.?$", line)
        if m and (line.startswith("Član") or m.group(2)):
            key = f"čl. {m.group(1)}{m.group(2)}"
            if key in theirs:
                break   # the final articles of the amending laws, printed after čl. 107
            theirs[key] = []
        elif key:
            theirs[key].append(line)
    def words(lines: list[str]) -> list[str]:
        look = str.maketrans("аеојрсху", "aeojpcxy")
        return " ".join(lines).translate(look).lower().split()
    for n, a in enumerate(ours):
        titles = [ours[n + 1].get(f, "") for f in ("part", "section")
                  if n + 1 < len(ours) and ours[n + 1].get(f) != a.get(f)]
        x, y = words(a["paragraphs"] + titles), words(theirs.pop(a["article"], []))
        for op, i, j, p, q in difflib.SequenceMatcher(None, x, y, autojunk=False).get_opcodes():
            if op != "equal":
                print(f"{a['article']}: {' '.join(x[max(0, i - 3):i])} [{' '.join(x[i:j])} | {' '.join(y[p:q])}]")
    if theirs:
        print("only in the consolidation:", sorted(theirs))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="compare the built text with the Ministry's consolidation")
    args = parser.parse_args()
    if args.compare:
        compare()
        return 0
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
