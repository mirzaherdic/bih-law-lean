#!/usr/bin/env python3
"""Ingests the secondary school law of Srednjobosanski kanton (roadmap phase 5; MH-766) from transcribed scans.

  python3 scripts/corpus/sbk_secondary_school.py [--offline] [--diffs]

Zakon o srednjoj školi (Croatian edition: Zakon o srednjem školstvu), Službene novine Srednjobosanskog kantona 11/01,
with the Zakon o izmjenama i dopunama 17/04 and the Zakon o izmjeni 15/12 (MH-1737) applied
(corpus/sources/canton-srednjobosanski--education.md, "SBK: secondary school law (MH-766)"). 15/12 is read from the whole
issue (sbk_issue_15_12.py), which has a text layer. The Ministry of Education posts 11/01 and 17/04 as scans of the gazette pages with no text layer, both editions side by side. The
recipe (the way MH-765 read the primary school law) checks the two files' SHA-256, reads the hand
transcriptions of the Bosnian columns, compares 17/04 letter by letter with the High Representative's Decision of 7. 7. 2004
on ohr.int (published in 11/04, which 17/04 confirms), every difference listed in
scripts/corpus/sbk_readings/zakon-o-srednjoj-skoli-17-04.json, and applies the edit list
scripts/corpus/amendments/canton-srednjobosanski-zakon-o-srednjoj-skoli.json, each inserted text checked against the 17/04
transcription or the issue 15/12.

--offline uses the files in the act's raw/ folder; --diffs prints the differences between 17/04 and the Decision.
Python 3 standard library.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import html
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import sbk_issue_15_12 as issue  # noqa: E402
from fetch_act import USER_AGENT  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
GAZETTE = "Službene novine Srednjobosanskog kantona"
UPLOADS = "https://mozks-ksb.ba/wp-content/uploads/2019/11/"
SLUG = "zakon-o-srednjoj-skoli"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
OHR = "ohr-odluka-srednja-skola-2004.html"
FILES = {
    "zakon-o-srednjoj-skoli-11-01.pdf": {
        "url": UPLOADS + "Zakon-o-srednjoj-skoli.pdf",
        "sha256": "9afd87da9b269d64fdb382f8c468e4637cd78c9d846f61143d2532b3caed37b2"},
    "zakon-o-izmjenama-i-dopunama-17-04.pdf": {
        "url": UPLOADS + "Zakon-o-izmjenama-i-dopunama-zakona-o-srednjem-skolstvu.pdf",
        "sha256": "07609d5dec915a39e13e92b98745e104ea9515e5c804675953e29ab475fd6951"},
    OHR: {   # a web page: no fixed hash, its text is compared
        "url": "https://www.ohr.int/odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-o-srednjoj-skoli/",
        "sha256": None},
}
BASE = HERE / "transcribed" / f"{JURISDICTION}-{SLUG}-11-01.txt"
AMENDING = HERE / "transcribed" / f"{JURISDICTION}-zakon-o-izmjenama-i-dopunama-zakona-o-srednjoj-skoli-17-04.txt"
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
READINGS = HERE / "sbk_readings" / f"{SLUG}-17-04.json"
HEADING = re.compile(r"Član (\d+)\.?")
PART = re.compile(r"[IVX]+\. [A-ZČĆĐŠŽ]")
PAGE = re.compile(r"=== str\. (\d+)")
SECTION = re.compile(r"\d\. (Zajedničke|Posebne) odredbe")
ITEM = re.compile(r"(- |\d+\. |[a-z]\. )")

NOTES = [
    "The Zakon o izmjeni Zakona o srednjoj školi 15/12 (7. 12. 2012, item 469, pp. 1361-1362; Assembly, XVIII session, 30. 10. 2012, Broj: "
    "01-02-529/12 of 2. 11. 2012; Ukaz of the same day, item 468, Broj: 01-02-527/12; in force on the eighth day after publication, its "
    "čl. 2: 15. 12. 2012) is applied since MH-1737. The issue was found in MH-1731; before that čl. 64 stood here in its wording of 2001. Its čl. 1 "
    "st. (1) replaces čl. 64 (assessment of pupils) and nothing else. Read in the Bosnian column of the issue, beside the Croatian one: the same content.",
    "15/12 čl. 1 st. (2) is NOT in čl. 64: 'Bliži propis o napredovanju, vrednovanju i ocjenjivanju učenika donosi Ministarstvo obrazovanja, "
    "nauke, kulture i sporta najkasnije u roku od 60 dana od dana stupanja na snagu ovoga zakona.' It stands after the closing quotation mark of the new "
    "čl. 64, in both editions; it carries the number '(2)', which continues the amending law's own '(1)' (čl. 64 numbers no paragraph and has five); "
    "and its 60 days run from the entry into force of 'ovoga zakona', the amending law (to 13. 2. 2013). So it is read as a provision of 15/12 alone, still in force "
    "as the Ministry's power. The Ministry reads it otherwise: its Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi is adopted 'Na temelju "
    "stavka 2. članka 64.' Never say that the canton's law gives nobody the power to regulate the assessment of pupils: name 15/12 čl. 1 st. (2).",
    "The number of the 2012 issue: a few of the canton's acts cite '5/12' (4/17, 8/18, 5/26) or '15/02' (10/17, 11/17); both are slips for 15/12.",
    "No consolidated text: the base is the law as published in 11/01 (24. 8. 2001, item 150, pp. 483–504; adopted "
    "23. 8. 2001, Broj: 01-38-456/01; promulgated by the Ukaz of 24. 8. 2001, item 149), with the Zakon o izmjenama i "
    "dopunama Zakona o srednjoj školi 17/04 (30. 12. 2004, item 346, pp. 1219–1224; Assembly, XVI session, 9. 9. 2004, Broj: "
    "01-02-635/04; Ukaz of 10. 12. 2004, item 345) applied by scripts/corpus/amend.py from "
    "scripts/corpus/amendments/canton-srednjobosanski-zakon-o-srednjoj-skoli.json. 17/04 entered into force on the day after its "
    "publication (31. 12. 2004) and confirms (čl. 21) the amending law the High Representative enacted by the Decision of "
    "7. 7. 2004, published in 11/04 and in force, as 17/04 says, since 4. 8. 2004; 17/04 has the same 21 articles in slightly "
    "different words, so the Decision is not applied separately.",
    "Adult education: the Zakon o obrazovanju odraslih osoba (5/17, item 185, corpus zakon-o-obrazovanju-odraslih-osoba, MH-767) provides in čl. 48 "
    "that on its entry into force (22. 4. 2017) the provisions of the primary and the secondary school law 'koje se odnose na "
    "obrazovanje odraslih osoba' cease to apply (read in MH-765). It names no article, and this law never says 'odrasli'; the "
    "text is left as it stands. The provision most likely meant is čl. 22 item 2 (persons in further training); whether "
    "the rules on part-time pupils (vanredni učenici, čl. 45–47, 52, 57, 74) are meant is open.",
    "Source and reading: the Ministry's files (mozks-ksb.ba, 'Dokumenti → Srednje obrazovanje') are scans of the gazette pages, "
    "one JPEG a page, no text layer, both editions side by side; all 22 and 6 pages are there. The Bosnian column is transcribed "
    "by hand from renderings (scripts/corpus/transcribed/…). The 17/04 transcription is compared letter by letter with the "
    "Bosnian text of the High Representative's Decision on ohr.int; each difference was looked up on the scan and is "
    "listed in scripts/corpus/sbk_readings/. The 11/01 transcription was compared word by word with an unofficial retyped "
    "Bosnian text (the same law office's), as a check of the reading only; each difference was looked up on the scan.",
    "Lines of 11/01 the scan prints faint near the foot of a page, read with the Croatian column beside them: čl. 11 st. 1 "
    "('javne ustanove, osnivač usvaja elaborat o društveno-'), čl. 20 st. 8 ('završavanje započetog obrazovanja'), čl. 33 st. 2 "
    "(last two lines), čl. 46 st. 2 ('zanimanje i trajanje obrazovanja te odnos općeobrazovnih i'), čl. 75 st. 1 ('završenom IV razredu "
    "…', 'izdati posebna diploma u znak'), čl. 87 st. 3 (second line), čl. 114 st. 3 ('upravnih odbora i direktora prema'); čl. 47 "
    "st. 4 ('srednjoj školi', partly blank). Do not rest a finding on these words alone.",
    "čl. 111: 17/04 čl. 20 adds 'nova alineja 4.' printed with a dash, in a list numbered '1.' to '6.', and renumbers "
    "nothing: the item stands between items 3 and 4 with its dash, and the printed numbers stay.",
    "Printed so and kept: 'svaku vrste škole' (čl. 12), 'Spisak … objavljuju se' (čl. 14 st. 4), 'zajednica srednjih škola' "
    "(čl. 17 st. 3), 'zanimanje' where the sense is occupations (čl. 46 st. 2), 'propisom kojeg' (čl. 47 st. 4), 'dopunske popravne' with no "
    "comma (čl. 111 item 6), 'koje osiguraju' (čl. 114 st. 1), 'završnog ispita koje se obavlja' (čl. 108), 'osnivaču i "
    "(Pedagoškom zavodu) i Ministarstvu' (čl. 103). A hyphen repeated at the start of the next line, and "
    "'poč' / 'eti' (čl. 15) and 'upuć' / 'uje' (čl. 68), divided with no hyphen, are joined; '40- satnoj' (čl. 108) is '40-satnoj'.",
    "The law numbers no paragraph and cites them by position ('stav 1 ovoga člana'): each entry of 'paragraphs' is one "
    "printed paragraph with its list items (dashes, '1.', 'a.').",
    "Amendment check (2026-12-22, MH-766, with MH-193's of 2026-12-20): the gazette site posts issues from 2013; the registers of "
    "2016 and 2020–2025 and the issues of 2013–2019 and 2026 to 13/26 hold no act amending the law. A draft Zakon o "
    "strukovnom obrazovanju i obuci (Ministry, public debate, text of 7. 11. 2025) is not adopted in the issues read.",
]


def fetch(name: str, offline: bool) -> bytes:
    path = FOLDER / "raw" / name
    if not offline or not path.exists():
        request = urllib.request.Request(FILES[name]["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=180) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    expected = FILES[name]["sha256"]
    if expected and hashlib.sha256(data).hexdigest() != expected:
        raise SystemExit(f"{name}: the file changed (SHA-256); compare the transcription with the new copy")
    return data


def transcription(path: Path) -> list[str]:
    """The transcription's text lines; comments and page markers left out, '+CONT+ ' lines joined to the line before."""
    out: list[str] = []
    for line in path.read_text(encoding="utf8").splitlines():
        if not line.strip() or line.startswith("#") or PAGE.fullmatch(line):
            continue
        if line.startswith("+CONT+ "):
            out[-1] += " " + line[len("+CONT+ "):]
        else:
            out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    """The articles; the law numbers no paragraph: each line that is no list item starts one."""
    articles: list[dict] = []
    part = section = None
    for line in lines:
        heading = HEADING.fullmatch(line)
        if heading:
            article = {"article": f"čl. {heading.group(1)}", "part": part}
            if section:
                article["section"] = section
            articles.append({**article, "paragraphs": []})
        elif PART.match(line) and line == line.upper():
            part, section = line, None
        elif SECTION.fullmatch(line):
            section = line
        elif not articles:
            continue   # the act's title
        elif ITEM.match(line):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def squeeze(text: str) -> tuple[str, list[int]]:
    """Letters and digits only, lower case, with each one's position in the text."""
    kept = [(c.lower(), i) for i, c in enumerate(text) if c.isalnum()]
    return "".join(c for c, _ in kept), [i for _, i in kept]


def differences(ours: str, theirs: str) -> list[list[str]]:
    """[words of 17/04, letters of the Decision] for each place where the two texts differ, widened to whole words
    of 17/04 (the page prints many of the Decision's words with no space between them)."""
    a, at = squeeze(ours)
    b, _ = squeeze(theirs)
    spans: list[list[int]] = []   # changed stretches; two with no word boundary of 17/04 between them are one
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if tag == "equal":
            continue
        if spans and i1 < len(at) and spans[-1][1] and ours[at[spans[-1][1] - 1]:at[i1] + 1].isalnum():
            spans[-1][1], spans[-1][3] = i2, j2
        else:
            spans.append([i1, i2, j1, j2])
    out: list[list[str]] = []
    for i1, i2, j1, j2 in spans:
        s = at[min(i1, len(at) - 1)]
        e = at[i2 - 1] + 1 if i2 > i1 else s
        while s > 0 and ours[s - 1].isalnum():
            s -= 1
        while e < len(ours) and ours[e].isalnum():
            e += 1
        lead = sum(1 for k in range(max(0, i1 - 60), i1) if at[k] >= s)
        tail = sum(1 for k in range(i2, min(i2 + 60, len(at))) if at[k] < e)
        out.append([ours[s:e], b[j1 - lead:j2 + tail]])
    return out


def ohr_text(data: bytes) -> str:
    page = re.sub(r"<(script|style).*?</\1>", "", data.decode("utf8"), flags=re.S)
    text = html.unescape(re.sub(r"<[^>]+>", " ", page))
    start = text.index("U Zakonu o srednjoj školi")
    return text[start:text.index("Ovaj zakon se objavljuje", start)]


def check_amending(lines: list[str], page: bytes, show: bool) -> int:
    body = [ln for ln in lines if not HEADING.fullmatch(ln)]
    ours = " ".join(body[body.index("ZAKONA O SREDNJOJ ŠKOLI") + 1:])
    ours = ours[:ours.index("Ovaj zakon stupa na snagu")]   # čl. 21, entry into force, is each act's own
    theirs = re.sub(r"Član\s+\d+\.\s*(?=[A-ZČĆĐŠŽ])(?!mijenja)", " ", ohr_text(page))
    found = differences(ours, theirs)
    if show:
        print(json.dumps(found, ensure_ascii=False, indent=0))
        return len(found)
    listed = json.loads(READINGS.read_text(encoding="utf8"))["differences"]
    new, gone = [d for d in found if d not in listed], [d for d in listed if d not in found]
    if new or gone:
        raise SystemExit(f"17/04 against the Decision: not listed {new[:5]}, listed but gone {gone[:5]}")
    return len(found)


def check_inserted(edits: list[dict], lines: list[str], name: str) -> None:
    source = {ln.strip('"') for ln in lines}
    for e in edits:
        pieces = [e.get("text")] + list(e.get("paragraphs", [])) + list(e.get("article", {}).get("paragraphs", [])
                                                                        if isinstance(e.get("article"), dict) else [])
        for piece in pieces:
            for chunk in (piece or "").split("\n"):
                if chunk and chunk not in source:
                    raise SystemExit(f"{e['by']}: inserted text not in {name}: {chunk[:80]!r}")


def write(articles: list[dict], log: list[str], compared: int) -> None:
    meta = {
        "title": "Zakon o srednjoj školi",
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE} 11/01, 17/04, 15/12",
        "source_urls": [f["url"] for f in FILES.values()] + [issue.URL, issue.ORIGINAL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": len(articles),
        "notes": NOTES + [f"Differences between 17/04 and the High Representative's Decision looked up and listed: {compared}.",
                          "Edits applied: " + "; ".join(log) + "."],
        "published": {"issue": "11/01", "date": "2001-08-24",
                      "source": "the running header of the issue's pages ('24. kolovoza/augusta 2001. godine … Broj 11 - "
                                "Stranica 483')"},
        "paragraphs_by_position": True,
    }
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles; {len(log)} edits; {compared} differences listed")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    parser.add_argument("--diffs", action="store_true", help="print every difference between 17/04 and the Decision")
    args = parser.parse_args()
    pages = {name: fetch(name, args.offline) for name in FILES}
    amending = transcription(AMENDING)
    compared = check_amending(amending, pages[OHR], args.diffs)
    if args.diffs:
        return 0
    articles = split(transcription(BASE))
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, 128)]:
        raise SystemExit("11/01: the article headings are not čl. 1 to 127")
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    check_inserted([e for e in edits if e["by"].startswith("17/04 ")], amending, "the 17/04 transcription")
    second = issue.paragraphs(issue.read(issue.fetch(FOLDER, args.offline))[:2], 1, 2, "O SREDNJOJ ŠKOLI", "Broj: 01-02-529/12")
    check_inserted([e for e in edits if not e["by"].startswith("17/04 ")], second, "15/12 (item 469)")
    write(articles, amend.apply(articles, edits), compared)
    return 0


if __name__ == "__main__":
    sys.exit(main())
