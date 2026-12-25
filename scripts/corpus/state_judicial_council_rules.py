#!/usr/bin/env python3
"""Ingests the rules of procedure of the High Judicial and Prosecutorial Council of BiH, Poslovnik Visokog sudskog i tužilačkog
vijeća Bosne i Hercegovine (čl. 32i to 32z: MH-1790; the rest: MH-1794).

  python3 scripts/corpus/state_judicial_council_rules.py [--offline]        --offline: split the originals in raw/

Two bases. Čl. 1 to 32z: 35/21, which wrote Poglavlje I anew, with 68/21, 9/24 and 27/24 applied by amend.py. Čl. 33 to 121: the
consolidated text the Council posts on its own site (raw/precisceni-tekst.doc), since 26 gazette issues changed them, mostly word by word;
FIXES puts right what that file does to the text. All acts are act pages of sluzbenilist.ba (PAGES), and both parts are checked:
  - Poglavlje I line by line against the Council's text: a line that differs must be listed in CONSOLIDATED_DIFFERS;
  - each line of čl. 33 to 121 must stand in one of the act pages, or be listed in COMPOSED: lines an amending act changed by words or
    renumbered, read against its instructions in MH-1794.
The lists are in state_judicial_council_rules.json. Python 3 standard library.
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
from doc_text import doc_paragraphs  # noqa: E402
from fetch_act import normalise, split_articles  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
COUNCIL = "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/171229"
PAGES = {   # file name (gazette issue): act page
    "55-13": "ASWhGykavck=",
    "96-13": "Qe15523TSohz4nh78h770=",
    "46-14": "ohz4nh78h77S13t02fnMQ=",
    "61-14": "0P2uW094tEA=",
    "78-14": "3bHsFZCPevE=",
    "27-15": "YLzGnJqSKohz4nh78h77I=",
    "46-15": "uccQ8gF1Yohz4nh78h77I=",
    "93-16": "WNUuYGa8xqY=",
    "48-17": "alaeoM8NC9g=",
    "48-17b": "enkfNFgztz5k76kjn45hohz4nh78h77vEI=",
    "88-17": "hfJH2ohz4nh78h77nlneg=",
    "41-18": "F4GWZBNidLA=",
    "64-18": "Fj8CfljA6Ks=",
    "12-21": "AP0EqkIkQJM=",
    "26-21": "aae9VqRElTs=",
    "35-21": "XO21E1tq96Y=",
    "68-21": "Ot5uMVggztz5k76kjn45hKSw=",
    "1-22": "x3DUCxofWoc=",
    "26-23": "hM8xRxT4TeQ=",
    "83-23": "AMCtNUzGZcg=",
    "9-24": "d9DUvBBtkGY=",
    "27-24": "T1oquRXW7ps=",
    "72-24": "KnuWYohz4nh78h77gpj9A=",
    "79-25": "w74OHrU5jNg=",
    "27-26": "giWQT60oFaY=",
    "63-26": "bq6hPHfyxBw=",
    "66-26": "uSkEcVgztz5k76kjn45hg6lI=",
}
LISTS = json.loads(Path(__file__).with_suffix(".json").read_text(encoding="utf8"))
CONSOLIDATED_DIFFERS = {tuple(x) for x in LISTS["consolidated_differs"]}   # (article, start of the line)
COMPOSED = {tuple(x) for x in LISTS["composed"]}
FIRST_ARTICLES = [f"čl. {n}" for n in range(1, 33)] + [f"čl. 32{x}" for x in "abcdefghijklmnoprstuvz"]   # no čl. 32q, 32w, 32x, 32y
# Deleted articles the Council's text still lists by title, with the act that deleted each.
DELETED = {"čl. 4a": "35/21", "čl. 4b": "35/21", "čl. 4c": "35/21", "čl. 6a": "35/21", "čl. 6b": "35/21", "čl. 7a": "35/21",
           "čl. 16a": "35/21", "čl. 16b": "35/21", "čl. 23a": "35/21", "čl. 42": "46/14", "čl. 43": "26/23", "čl. 52": "63/26",
           "čl. 55": "26/23", "čl. 105": "27/24", "čl. 114": "27/24"}
FIXES = [   # (article, Council's text, text put in); each must occur exactly once
    ("čl. 49", "dodatnog sudije a prijavljuju", "dodatnog sudije, a prijavljuju"),
    ("čl. 56", "Prosječna ocjena rada za posljednje tri godine\nEkvivalentan broj bodova\n1,0 – 2,9\n1 - 69\n3,0 – 3,4\n70 - 77\n"
     "3,5 – 3,9\n78 – 85\n4,0 – 4,4\n86 – 93\n4,5 – 5,0\n94 - 100",
     "Prosječna ocjena rada za posljednje tri godine | Ekvivalentan broj bodova\n1,0–2,9 | 1–69\n3,0–3,4 | 70–77\n3,5–3,9 | 78–85\n"
     "4,0–4,4 | 86–93\n4,5–5,0 | 94–100"),
    ("čl. 56", "FORMULA\nBODOVI = DgrB + (OCJENA – DgrO) X\nGgrB - DgrB\nGgrO - DgrO",
     "FORMULA\nBODOVI = DgrB + (OCJENA – DgrO) X (GgrB – DgrB) / (GgrO – DgrO)"),
    ("čl. 56", "(1) Na razgovor", "(4) Na razgovor"), ("čl. 56", "(2) Izuzetno", "(5) Izuzetno"),
    ("čl. 59a", "kantonalnom i\nokružnom", "kantonalnom i okružnom"),
    ("čl. 61", "(3) i (4)..", "(3) i (4)."),
    ("čl. 61b", "federalnog tužioca. nadležno", "federalnog tužioca nadležno"),
    ("čl. 61b", "federalnog tužioca. prijavi", "federalnog tužioca prijavi"),
    ("čl. 72", "(8)Ocjenjivanje", "(8) Ocjenjivanje"),
    ("čl. 83", "25. stav (2), ovog", "25. stav (2) ovog"), ("čl. 83", "ili člana Vijeća ukoliko", "ili člana Vijeća, ukoliko"),
    ("čl. 113b", "zastoj vrši.”", "zastoj vrši."),   # the gazette's quotation mark around the inserted text
    ("čl. 120", "(„Službeni glasnik BiH“, broj 55/13)\f", ""),
    ("čl. 120", "koja prestaju važiti 01.12.2013. godine", "koja prestaju važiti do 01.05.2014. godine"),   # 96/13 čl. 1
    ("čl. 121", "„Službenom glasniku BiH.", "„Službenom glasniku BiH“."),
    ("čl. 121", "do 1.maja 2014. godine", "do 01.05.2014. godine"),
]

NOTES = [
    "Rules of procedure of the High Judicial and Prosecutorial Council under čl. 16 of the law on the Council. MH-1790 ingested čl. 32i to 32z, "
    "MH-1794 the rest.",
    "Text of čl. 1 to 32z (Poglavlje I): 35/21, which wrote the chapter anew, with 68/21, 9/24 and 27/24 applied from their act pages. "
    "sluzbenilist.ba says of the act pages that the act 'nije unešen na bosanskom jeziku'; the Latin text it shows is the one taken (its "
    "wording is Bosnian).",
    "Text of čl. 33 to 121: the consolidated text the Council posts on its site ('Prečišćeni tekst', September 2026, 55/13 to 66/26, the last "
    "of source_urls, an old Word file; without the final articles of the amending acts it prints after čl. 121). Each line was looked for in "
    "the act pages of all 26 issues; lines an act changed by words or renumbered ('composed' in scripts/corpus/state_judicial_council_rules.json) "
    "were read against that act's instructions (MH-1794).",
    "The Council's text differs from the gazette in Poglavlje I in many single words ('sa' for 's', 'pol' for 'spol', 'internet stranica' for "
    "'web-stranica'; 'consolidated_differs' in the same file); the gazette's words are kept. One difference changes the meaning: čl. 10 st. 2 c., "
    "added by 27/24 čl. 4, says 's mjesta predsjednika Vijeća na mjesto člana Vijeća'; the Council's text prints 'potpredsjednika'.",
    "Put right in the Council's text of čl. 33 to 121 (FIXES in the recipe): paragraph numbers (4) and (5) of čl. 56, which its Word lists print as "
    "(1) and (2); a doubled or stray full stop in čl. 61 st. 2 and 61b st. 1 and 2, which come from the instructions of 83/23; line breaks, commas "
    "and quotation marks. The table of čl. 56 st. 2 is written in rows; the formula of st. 3, an image in the gazette, is read from the Council's text, "
    "where it is a fraction: (GgrB – DgrB) over (GgrO – DgrO).",
    "96/13 čl. 1 replaced '01.12.2013. godine' by 'do 01.05.2014. godine' in čl. 120 st. 1 and čl. 121 st. 2. The Council's text did not change čl. 120. "
    "Applied in both as the gazette says, so that čl. 121 st. 2 now reads that Poglavlje II and III 'primjenjivat će se do 01.05.2014. godine', where "
    "'od' stood before; later acts amend both chapters as law in force, up to 63/26.",
    "Čl. 4 (9/24) is not applied: by 9/24 čl. 2 st. 1 'Član 4. Poslovnika neće se primjenjivati do donošenja novog zakona o Visokom sudskom i "
    "tužilačkom vijeću Bosne i Hercegovine'; until then the existing distribution of nationality and sex by electoral bases stays (st. 2).",
    "Transitional provisions of the amending acts, not in articles.jsonl: competitions announced before an act entered into force follow the earlier rules "
    "(41/18 čl. 24, 12/21 čl. 12, 26/23 čl. 35, 63/26 čl. 22 st. 1); in later ones the results of interviews held under earlier rules are annulled, an exception from "
    "čl. 49 st. 2 and 3 (26/23 čl. 35, 79/25 čl. 2, 63/26 čl. 22 st. 2; for legal associates 27/24 čl. 67). 63/26 was published on 28. 8. 2026 and entered "
    "into force eight days later (čl. 23).",
    "Deleted articles are kept as '(brisano)' with their last title: čl. 4a, 4b, 4c, 6a, 6b, 7a, 16a, 16b, 23a (35/21), 42 (46/14), 43 and 55 (26/23), 105 and "
    "114 (27/24), 52 (63/26). 27/24 čl. 3 deletes a čl. 9a, which 35/21 had not kept.",
    "68/21 čl. 4 and 5 (čl. 32r, 32s) are not in the edit list: 27/24 čl. 15 and 16 replaced both articles as a whole. 27/24 čl. 14 "
    "deleted the čl. 32o of 35/21 (the definition of a conflict of interest, now čl. 10a of the law) and čl. 13 put another čl. 32o in "
    "Odjeljak J. There is no čl. 32q.",
    "Čl. 32o to 32z took the place of the Pravilnik o sukobu interesa članova Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine "
    "(Službeni glasnik BiH 61/14), which 35/21 čl. 53 ended when 35/21 entered into force, eight days after its publication on 11. 6. 2021 (čl. 54).",
    "Kept as printed: 'iz stava (1) tačka d) ovog člana' (čl. 32j st. 5; the duties are listed in st. 2); 'razlozima za izuzeće' (čl. 32l "
    "st. 2, where the other paragraphs say 'razrješenje'); 'Odluke iz st. (4) i (5)' (čl. 32o st. 7; the decision changing a suspension is "
    "in st. 6); čl. 61 st. 2, whose condition breaks off after 83/23 čl. 22 ('ukoliko između kandidata koji mogu biti predloženi za "
    "imenovanja u skladu sa članom 59b. st. (2), (3) i (4).').",
    "Amending acts looked for in the act lists of Službeni glasnik BiH 2013 to 2026 (gazette_toc.py --gazette bih, body VISOKO, "
    "2026-12-25). Issues whose list was not conclusive: 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, "
    "65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, "
    "34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5. The Council's "
    "consolidated text lists the same acts as found here.",
]

ACT = {
    "jurisdiction": "state",
    "slug": "poslovnik-visokog-sudskog-i-tuzilackog-vijeca-bosne-i-hercegovine",
    "title": "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    "rank": "bylaw",
    "gazette": "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, "
               "26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    "url": GAZETTE + "XO21E1tq96Y=",
    "published": {"issue": "55/13", "date": "2013-07-15",
                  "source": "act list of Službeni glasnik BiH 55/13 on sluzbenilist.ba (gazette_toc.py, MH-1790)"},
    "start": "Član 1.",
    "layout": {"allow_irregular": True},   # numbering_gaps: articles 32a to 32z and the letters no article has
    "numbering_gaps": ["čl. 32r does not follow čl. 32p", "čl. 32z does not follow čl. 32v"],
    "amendments": [
        {"act": "68/21", "file": "68-21.html", "url": GAZETTE + "Ot5uMVggztz5k76kjn45hKSw="},
        {"act": "9/24", "file": "9-24.html", "url": GAZETTE + PAGES["9-24"]},
        {"act": "27/24", "file": "27-24.html", "url": GAZETTE + "T1oquRXW7ps="}],
    "also": [GAZETTE + x for k, x in PAGES.items() if k not in ("35-21", "68-21", "9-24", "27-24")] + [COUNCIL],
    "notes": NOTES,
}
CHAPTER = "POGLAVLJE I – ORGANIZACIJA I NAČIN RADA VIJEĆA"   # 35/21 names it by number; its title as the Council's text prints it


def raw(name: str) -> Path:
    return labour_bylaws.folder(ACT) / "raw" / name


def read_35_21(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The articles 35/21 writes, without its own article numbers and instructions ('Član 2.' / 'Član 2. mijenja se i glasi:')."""
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    lines = lines[lines.index("Član 1."):]
    lines = lines[:lines.index("Član 51.")]
    instruction = re.compile(r"(glasi|glase):$|^Iza člana 32\. dodaju se |Poslovnika se briš[eu]\.$|briše se naslov")
    kept: list[str] = []
    for i, line in enumerate(lines):
        if instruction.search(line) or (re.fullmatch(r"Član \d+\.", line) and instruction.search(lines[i + 1])):
            continue
        if line.startswith('"Član ') or line.startswith('"Odjeljak'):
            line = line[1:]
        kept.append(re.sub(r'(?<=[.;K])"\.?$', "", line) if line.count('"') % 2 else line)
    return [x.rstrip(".") if x.startswith("Odjeljak") else x for x in kept], []


def norm(line: str) -> str:
    return re.sub(r"\s+", " ", re.sub("[‒–—]", "-", line.translate(str.maketrans("„“”", '"""')))).strip()


def squeeze(line: str) -> str:
    return re.sub(r"\W+", "", line).lower()


def council(offline: bool) -> list[dict]:
    """The articles of the Council's consolidated text."""
    if not offline:
        raw("precisceni-tekst.doc").write_bytes(labour_bylaws.fetch(COUNCIL))
    lines = normalise("\n".join(doc_paragraphs(raw("precisceni-tekst.doc").read_bytes())))
    lines = lines[max(i for i, x in enumerate(lines[:20]) if x.startswith("VISOKOG SUDSKOG")) + 1:]
    lines = lines[:next(i for i, x in enumerate(lines) if x.startswith("____"))]
    out: list[str] = []
    for line in lines:
        if re.match(r"\(1\) (Sastanak podvijeća|U postupku popunjavanja pozicija)", line):   # čl. 40a, 59c: all paragraphs on one line
            out += re.split(r" (?=\(\d\) [A-ZČĆŠŽĐ])", line)
        elif line == "da odgovori na navode tužbe)":   # the title of čl. 87, on two lines
            out[-1] += " " + line
        elif line == "Odjeljak G. Predlaganje kandidata i imenovanje." and not out[-1].endswith("."):
            out[-1] += "."   # čl. 59c st. 6, printed without its full stop
            out.append(line.rstrip("."))   # with its full stop the title would be read as text
        else:
            out.append(line)
    return split_articles(out, allow_irregular=True)


def deleted(article: dict) -> None:
    title = article.get("heading") or article["paragraphs"][0].split(" – ")[0]
    article["heading"], article["paragraphs"] = title, ["(brisano)"]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Adds the chapter title, the deleted articles and čl. 33 to 121."""
    theirs = council(act["offline"])
    for a in theirs:
        if a["article"] in DELETED:
            if "brisan" not in " ".join(a["paragraphs"]).lower():
                raise SystemExit(f"{a['article']}: not deleted in the Council's text")
            deleted(a)
    own = {a["article"]: a for a in articles}
    if set(own) != set(FIRST_ARTICLES):
        raise SystemExit(f"35/21: other articles than expected: {sorted(set(own) ^ set(FIRST_ARTICLES))}")
    for a in articles:
        if a.get("part"):
            a["part"] = f"{CHAPTER} / {a['part']}"
    merged, rest = [], False
    for a in theirs:
        rest = rest or a["article"] == "čl. 33"
        if rest or a["article"] in DELETED:
            merged.append(a)
        elif a["article"] in own:
            merged.append(own[a["article"]])
        elif a["article"] != "čl. 11a":   # 27/24 inserts it (edit list)
            raise SystemExit(f"{a['article']}: not in 35/21")
    if not set(own) <= {a["article"] for a in merged}:
        raise SystemExit("an article of 35/21 is missing in the Council's text")
    for ident, old, new in FIXES:
        a = next(x for x in merged if x["article"] == ident)
        text = "\f".join(a["paragraphs"])
        if text.count(old) != 1:
            raise SystemExit(f"{ident}: {old!r} found {text.count(old)} times")
        a["paragraphs"] = text.replace(old, new).split("\f")
    articles[:] = merged
    return []


def compare(articles: list[dict], offline: bool) -> None:
    """Checks both parts (see the module's text); lists what the lists do not hold and stops."""
    theirs = {a["article"]: a for a in council(offline=True)}
    differs, composed = set(), set()
    pages = set()
    for name, page in PAGES.items():
        path = raw(f"{name}.html")
        if not offline and not path.exists():
            path.write_bytes(labour_bylaws.fetch(GAZETTE + page))
        pages |= {squeeze(x) for x in labour_bylaws.text_lines(ACT, path.read_bytes())}
    second = False
    for a in articles:
        second = second or a["article"] == "čl. 33"
        if a["article"] in DELETED:
            continue
        lines = [norm(x) for p in a["paragraphs"] for x in p.split("\n")]
        if second:
            composed |= {(a["article"], x[:20]) for x in lines + [norm(a["heading"])] if squeeze(x) not in pages}
            continue
        other = [norm(x) for p in theirs[a["article"]]["paragraphs"] for x in p.split("\n")]
        if norm(a["heading"]) != norm(theirs[a["article"]]["heading"]):
            print("TITLE", a["article"], a["heading"], "| Council:", theirs[a["article"]]["heading"])
            differs.add((a["article"], norm(a["heading"])[:20]))
        for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, lines, other, autojunk=False).get_opcodes():
            if op != "equal":
                differs |= {(a["article"], x[:20]) for x in lines[i1:i2] or ["-"]}
    wrong = []
    for name, found, listed in (("consolidated_differs", differs, CONSOLIDATED_DIFFERS), ("composed", composed, COMPOSED)):
        if found != listed:
            wrong.append(f"{name} is wrong; found but not listed: {json.dumps(sorted(found - listed), ensure_ascii=False)}\n"
                         f"listed but not found: {sorted(listed - found)}")
    if wrong:
        raise SystemExit("\n".join(wrong))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    ACT["offline"] = parser.parse_args().offline
    procurement.build_act(ACT, ACT["offline"])
    articles = [json.loads(x) for x in (labour_bylaws.folder(ACT) / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    compare(articles, ACT["offline"])
    return 0


ACT.update(read=read_35_21, fix=fix)

if __name__ == "__main__":
    sys.exit(main())
