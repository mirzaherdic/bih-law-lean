#!/usr/bin/env python3
"""Ingests the FBiH Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (67/05, with the Constitutional Court of
FBiH's judgment U-64/17, 94/18; MH-1195, gap found in MH-894).

  python3 scripts/corpus/fbih_building_land.py [--offline] [--compare | --before-judgment FILE.pdf]

Text: the Government of FBiH's old register of laws (fbih_register.py), the Parliament's law of 2005. The judgment is applied
by an edit list (scripts/corpus/amendments/): it removes the fee for the use of town building land from čl. 63 st. 1-3
and empties čl. 73-75.

--compare prints every word difference between the register's page and the canton's copy of 67/05 (before the judgment), and
between the built text and the Municipality of Centar Sarajevo's consolidated text (after it).
--before-judgment writes the excerpt "… (67/05)": čl. 63, 73, 74 and 75 as they read before the judgment, from the canton's copy of
67/05 (CANTON, downloaded to FILE.pdf; MH-1495), after checking that the judgment's edits turn it into the text of the act. The build is procurement.py's
(build_act). Python 3 standard library and the vendored pypdf (pdf_text).
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/34bos.htm"
CROATIAN = "https://fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/34hrv.htm"
CANTON = "https://pb.ks.gov.ba/sites/pb.ks.gov.ba/files/2025-03/zakon-o-gradevinskom-zemljistu-fbih-67-05.pdf"
CENTAR = "https://centar.ba/upload/modules/documents/2024/8916f360fea85d52a3bfdb66fbd76b61.pdf"
JUDGMENT = "94/18 (Ustavni sud FBiH U-64/17)"
OPERATIVE = (
    'Utvrđuje se da odredbe člana 63. stav 1. u dijelu koji glasi: "i naknada za korištenje gradskog građevinskog zemljišta", '
    'člana 63. stav 2. u dijelu koji glasi: "i naknade za korištenje gradskog građevinskog zemljišta", člana 63. stav 3. u '
    'dijelu koji glasi: "i naknade za korištenje gradskog građevinskog zemljišta (rente)", čl. 73., 74. i 75. Zakona o '
    'građevinskom zemljištu Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", broj 67/05) nisu u skladu sa '
    'Ustavom Federacije Bosne i Hercegovine.')
SLIPS = [("¸ - lice za koje", "- lice za koje"), ("do 7. 500,00 KM", "do 7.500,00 KM")]   # the register's typing slips

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 67/05 (30. 11. 2005). It is the whole law "
    "again, first imposed by the High Representative's Decision 147/03 of 16. 5. 2003 (25/03, 12. 6. 2003; correction of the "
    "translation 16/04, 27. 3. 2004), and keeps that text's day of entry into force: čl. 97 says 16. 5. 2003. The Decision's text "
    "on ohr.int differs from 67/05 in words (regulacioni plan for prostorni plan throughout; čl. 96 st. 1); 67/05 is the text here.",
    "Judgment of the Constitutional Court of FBiH U-64/17 of 23. 10. 2018 (94/18) applied: the fee for the use of town building land "
    "(naknada za korištenje gradskog građevinskog zemljišta, renta) is taken out of čl. 63 st. 1, 2 and 3, and čl. 73, 74 and 75 are "
    "emptied (meta.json 'repealed'). The judgment's gazette page and the Court's own site (ustavnisudfbih.ba, connection timeout) were "
    "not read: its operative part was read in a full copy on a legal forum (bih-pravo.org), and the result agrees word for word "
    "with the consolidated text of the Municipality of Centar Sarajevo, which prints čl. 73-75 as '(prestalo da važi)'. The act list of "
    "94/18 (23. 11. 2018) on sluzbenilist.ba names one judgment of that court, as 'PRESUDU' without the law's name.",
    "Left by the judgment, kept as they stand: čl. 1 (naknade za korištenje ovog zemljišta), čl. 83 (the council may introduce the "
    "fees of čl. 63 for the use of other building land, by a ruling under čl. 73 st. 4, now without text) and čl. 92. The rent "
    "(renta) of čl. 64 st. 1 item 2 and čl. 65-68 is part of the fee for allotted land and was not challenged.",
    "Text: the Bosnian page of the Government of FBiH's old register of laws. Compared (--compare, MH-1195) word by word with the copy "
    "of 67/05 the Kanton Sarajevo attorney's office posts (pb.ks.gov.ba): the only different word is 'daljem'/'daljnjem' (6 places). Two typing "
    "slips of the register's page are corrected after that copy: a stray mark before the second item of čl. 20 st. 2 and "
    "'7. 500,00 KM' (čl. 85).",
    "Kept as published: 'grđevinskih' (čl. 34), 'gređevinskom' (čl. 96), 'ekproprijaciji' (čl. 64), 'privremenenu' (čl. 85), the mixed "
    "'korišćenje'/'korištenje'; čl. 12 calls its numbered items 'alineja'; čl. 76 st. 1 cites 'član 3. tačka 2.' for other "
    "building land, which čl. 2 st. 2 defines; čl. 59 cites čl. 48 for joint-building contracts, which čl. 47 governs; čl. 68 st. 1 cites "
    "'stava 1. prethodnog člana' for the price that čl. 66 fixes.",
    "The act lists of Službene novine FBiH 2003-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-23, MH-1195) list no "
    "amending law and no new law on building land; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 were not "
    "conclusive. Bills of 2019 and 2021 were not adopted (corpus/sources/fbih.md).",
    "The act numbers no paragraph and cites them by position ('stav 2. ovog člana'): each entry of 'paragraphs' is one paragraph.",
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = [re.sub(r"\s+", " ", x).strip() for x in fbih_register.text_lines(labour_bylaws.source(act, offline))]
    text = "\n".join(filter(None, lines))
    for old, new in SLIPS:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    lines, joins = fbih_register.unwrap(text.split("\n"), numbers=False, keep=("i.)", "ii.)", "iii.)"))
    return lines, [f"Lines the register's page breaks inside a sentence joined ({len(joins)}×): " + "; ".join(joins) + "."]


def fix(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:   # "b) …" follows "a) …" on the same level; the splitter puts it under it
        if a.get("section"):
            a["section"] = a["section"].split(" / ")[-1]
    return []


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-gradjevinskom-zemljistu-federacije-bosne-i-hercegovine",
    "title": "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)",
    "url": REGISTER,
    "read": read,
    "fix": fix,
    "start": "I - OPŠTE ODREDBE",
    "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
    "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d\. |i{1,3}\.\) |- ")},
    "amendments": [],
    "court_edits": True,
    "repealed": {f"čl. {n}": {"by": JUDGMENT, "footnote": OPERATIVE} for n in (73, 74, 75)},
    "also": [CROATIAN, CANTON, CENTAR],
    "notes": NOTES,
    "published": {"issue": "67/05", "date": "2005-11-30",
                  "source": "act list of Službene novine FBiH 67/05 on sluzbenilist.ba (gazette_toc.py, MH-1195)"},
}


def squeeze(text: str) -> list[str]:
    text = re.sub(r"(?<=\w)- ?\n?(?=\w)", "", text)
    text = re.sub(r"\b(Član|Čl\.) ([\d -]+)\.?\**", r"\1 \2 ", text)
    return re.findall(r"\w+", text)


def differences(ours: list[str], theirs: list[str], name: str) -> None:
    for op, i, j, p, q in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        if op != "equal" and "".join(ours[i:j]) != "".join(theirs[p:q]):
            print(f"{name}: {' '.join(ours[max(0, i - 4):i])} [{' '.join(ours[i:j])[:200]} | {' '.join(theirs[p:q])[:200]}]")
    print(f"{name}: {len(ours)} words compared with {len(theirs)}")


def compare() -> None:
    def pdf(url: str) -> list[str]:
        lines = pdf_lines(labour_bylaws.fetch(url), labour_bylaws.PROTECT)
        first = next(i for i, x in enumerate(lines) if re.match(r"Član 1\.?$", x))
        last = next((i for i, x in enumerate(lines) if x.startswith("Predsjedavajući")), len(lines))
        return squeeze("\n".join(lines[first:last]))
    page = read(ACT, True)[0]
    differences(squeeze("\n".join(page[page.index("Član 1."):page.index(ACT["end_line"])])), pdf(CANTON), "67/05, canton")
    ours: list[str] = []
    seen: set[str] = set()
    for a in (json.loads(x) for x in (procurement.folder(ACT) / "articles.jsonl").open(encoding="utf8")):
        for key, title in ((a["part"], a["part"]), (a["part"] + a.get("section", ""), a.get("section", ""))):
            if key not in seen:
                ours.append(title)
                seen.add(key)
        ours += [a["article"].replace("čl.", "Član"), a.get("heading", ""), *a["paragraphs"]]
    differences(squeeze("\n".join(ours)), pdf(CENTAR), "after U-64/17, Centar")


EXCERPT_NOTES = [
    "EXCERPT, EARLIER WORDING KEPT FOR FACTS BEFORE A JUDGMENT: only čl. 63, 73, 74 and 75 are ingested, as published in 67/05 (30. 11. 2005) and "
    "applied until the Constitutional Court of FBiH's judgment U-64/17 of 23. 10. 2018 (94/18, 23. 11. 2018), which found the words on the fee for "
    "the use of town building land in čl. 63 st. 1-3 and the whole of čl. 73-75 contrary to the FBiH Constitution. The law with the judgment "
    "applied is fbih/zakon-o-gradjevinskom-zemljistu-federacije-bosne-i-hercegovine; every other article reads the same before and after it. Never "
    "cite this text for facts after the judgment. The gazette number in the title was added by the project to tell the two texts apart.",
    "Text: the copy of 67/05 that the Kanton Sarajevo attorney's office posts (pb.ks.gov.ba), not a gazette page. MH-1195 compared the "
    "whole copy word by word with the Government of FBiH's old register of laws (the only different word: 'daljem'/'daljnjem', in none of these four "
    "articles); the register's page answered an automated request with a browser check on 2026-12-25 and was not read again. Check of the build "
    "(MH-1495): the judgment's edits (scripts/corpus/amendments/) applied to this čl. 63 give the čl. 63 of the act, and čl. 73-75 begin "
    "with the words the edits expect.",
    "The day the four provisions ceased to apply is not established here: the judgment's text in amending_acts.jsonl of the act gives none.",
    "As published: čl. 74 sets the fee 'u iznosu od 0,01%' and does not say of what; the mixed 'korišćenje'/'korištenje'.",
    "The act numbers no paragraph and cites them by position ('stava 1. ovog člana'): each entry of 'paragraphs' is one paragraph.",
]


def before_judgment(pdf: Path) -> None:
    """Writes the excerpt with the wording of 67/05 that the judgment removed (MH-1495)."""
    lines = [re.sub(r"\s+", " ", x).strip() for x in pdf_lines(pdf.read_bytes(), labour_bylaws.PROTECT)]
    act = {a["article"]: a for a in map(json.loads, (procurement.folder(ACT) / "articles.jsonl").open(encoding="utf8"))}
    edits = json.loads((Path(__file__).parent / "amendments" / f"fbih-{ACT['slug']}.json").read_text(encoding="utf8"))
    articles = []
    for n in (63, 73, 74, 75):
        start = lines.index(f"Član {n}.") + 1
        end = next(i for i in range(start, len(lines)) if re.match(r"Član \d+\.$|[a-z]\) |[IVX]+ - ", lines[i]))
        articles.append({**act[f"čl. {n}"], "paragraphs": lines[start:end]})
    after = list(articles[0]["paragraphs"])
    for e in edits:
        if e["op"] == "replace":
            i = e["paragraph"] - 1
            if after[i].count(e["old"]) != 1:
                raise SystemExit(f"čl. 63 st. {i + 1}: the judgment's words are not there once")
            after[i] = after[i].replace(e["old"], e["new"])
        elif not all(a["paragraphs"][0].startswith(x) for a, x in zip(articles[1:], e["expect"], strict=True)):
            raise SystemExit("čl. 73-75 do not begin as the edits expect")
    if after != act["čl. 63"]["paragraphs"]:
        raise SystemExit("čl. 63 with the judgment applied is not the act's text")
    meta = {
        "title": ACT["title"] + " (67/05)", "jurisdiction": "fbih", "rank": "law", "gazette": "Službene novine Federacije BiH 67/05",
        "source_urls": [CANTON, REGISTER], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles), "notes": EXCERPT_NOTES, "published": ACT["published"],
        "excerpt": {"chapters": ["IX - NAKNADA"], "left_out": [[1, 62], [64, 72], [76, 97]],
                    "note": "Only the four articles the judgment U-64/17 (94/18) changed or emptied, as they read before it; the others are in the act itself."},
        "paragraphs_by_position": True,
    }
    base = procurement.folder(ACT).with_name(ACT["slug"] + "-67-05")
    base.mkdir(exist_ok=True)
    (base / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.name}: {len(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="compare with the two PDF copies (raw/ must exist)")
    parser.add_argument("--before-judgment", type=Path, metavar="FILE.pdf", help="write čl. 63, 73-75 as in 67/05 (excerpt)")
    args = parser.parse_args()
    if args.before_judgment:
        before_judgment(args.before_judgment)
        return 0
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
