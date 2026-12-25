#!/usr/bin/env python3
"""Ingests the primary school law of Srednjobosanski kanton (roadmap phase 5; MH-765) from transcribed scans.

  python3 scripts/corpus/sbk_primary_school.py [--offline] [--diffs]

Zakon o osnovnoj školi (Croatian edition: Zakon o osnovnom školstvu), Službene novine Srednjobosanskog kantona 11/01,
with the Zakon o izmjenama i dopunama 17/04 applied (corpus/sources/canton-srednjobosanski.md, "SBK: primary school law
(MH-765)"). The Ministry of Education posts both as scans of the gazette pages with no text layer, the Croatian and the
Bosnian edition side by side. The recipe

  1. checks the two files (SHA-256: the transcriptions were made from these copies);
  2. reads the hand transcriptions of the Bosnian columns (scripts/corpus/transcribed/canton-srednjobosanski-…txt): one
     line per printed paragraph or list item, '=== str. N' starts a page, '+CONT+ ' continues a paragraph;
  3. checks the 17/04 transcription against a text layer of nearly the same act: the High Representative's Decision
     290/04 (published in 11/04), whose Bosnian text ohr.int posts and which 17/04 confirms with changes. Letters and
     digits are aligned; every difference must be listed in scripts/corpus/sbk_readings/zakon-o-osnovnoj-skoli-17-04.json
     (each looked up on the scan: 17/04 prints it so), and every listed one must still occur;
  4. applies the edit list scripts/corpus/amendments/canton-srednjobosanski-zakon-o-osnovnoj-skoli.json, each inserted
     text checked against the 17/04 transcription;
  5. leaves out what the scan lacks: the gazette's pages 466 (the rest of čl. 6 and čl. 7-12) and 482 (čl. 92-99); meta.json
     'excerpt' lists the articles ('left_out'), and čl. 10a, printed whole in 17/04, is kept.

--offline uses the files in the act's raw/ folder; --diffs prints the differences of step 3 that are not listed.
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
from fetch_act import USER_AGENT  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SLUG = "zakon-o-osnovnoj-skoli"
GAZETTE = "Službene novine Srednjobosanskog kantona"
UPLOADS = "https://mozks-ksb.ba/wp-content/uploads/2019/11/"
FILES = {
    "zakon-o-osnovnom-skolstvu-11-01.pdf": {
        "url": UPLOADS + "Zakon-o-osnovnom-skolstvu.pdf",
        "sha256": "49dbadd31be3493ddcb8f1fbad386c450473e7e5c90a476ae7c48ec0ae7c451e"},
    "zakon-o-izmjenama-i-dopunama-17-04.pdf": {
        "url": UPLOADS + "Zakon-o-izmjenama-i-dopunama-zakona-o-osnovnom-skolstvu.pdf",
        "sha256": "46bc41438b35a56dc511911783bae167939dc09d5a81e4485969b7da602ffc40"},
    "ohr-odluka-290-04.html": {   # a web page: no fixed hash, step 3 compares its text
        "url": "https://www.ohr.int/odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-o-osnovnoj-skoli/",
        "sha256": None},
}
BASE = HERE / "transcribed" / f"{JURISDICTION}-{SLUG}-11-01.txt"
AMENDING = HERE / "transcribed" / f"{JURISDICTION}-zakon-o-izmjenama-i-dopunama-zakona-o-osnovnoj-skoli-17-04.txt"
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
READINGS = HERE / "sbk_readings" / f"{SLUG}-17-04.json"

HEADING = re.compile(r"Član (\d+)\.?")
PART = re.compile(r"[IVX]+\. [A-ZČĆĐŠŽ]")
ITEM = re.compile(r"(- |\d+\. |[a-z]\. )")
PAGE = re.compile(r"=== str\. (\d+)")
MISSING = "[page missing in the scan"
LEFT_OUT = [[6, 12], [92, 99]]
PRINTED = list(range(1, 7)) + list(range(13, 92)) + [100]   # the article headings the scan's pages print


def fetch(name: str, offline: bool) -> bytes:
    path = ROOT / "corpus" / JURISDICTION / SLUG / "raw" / name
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
        if not line.strip() or line.startswith("#") or PAGE.fullmatch(line) or line.startswith(MISSING):
            continue
        if line.startswith("+CONT+ "):
            out[-1] += " " + line[len("+CONT+ "):]
        else:
            out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    """The articles; the law numbers no paragraph: each line that is no list item starts one."""
    articles: list[dict] = []
    part = None
    for line in lines:
        heading = HEADING.fullmatch(line)
        if line.startswith("Broj: "):
            break
        if heading:
            articles.append({"article": f"čl. {heading.group(1)}", "part": part, "paragraphs": []})
        elif PART.match(line) and line == line.upper():
            part = line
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


def ohr_text(data: bytes) -> str:
    page = re.sub(r"<(script|style).*?</\1>", "", data.decode("utf8"), flags=re.S)
    text = html.unescape(re.sub(r"<[^>]+>", " ", page))
    start = text.index("U Zakonu o osnovnoj školi")
    return text[start:text.index("Ovaj zakon se objavljuje", start)]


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


def check_amending(lines: list[str], page: bytes, show: bool) -> int:
    body = [ln for ln in lines if not HEADING.fullmatch(ln)]
    ours = " ".join(body[body.index("ZAKONA O OSNOVNOJ ŠKOLI") + 1:])
    ours = ours[:ours.index("Ovaj zakon stupa na snagu")]   # čl. 18, entry into force, is each act's own
    theirs = re.sub(r"Član\s+\d+\.\s*(?=[A-ZČĆĐŠŽ])(?!mijenja)", " ", ohr_text(page))
    found = differences(ours, theirs)
    listed = json.loads(READINGS.read_text(encoding="utf8"))["differences"] if READINGS.exists() else []
    new = [d for d in found if d not in listed]
    gone = [d for d in listed if d not in found]
    if show:
        print(json.dumps(found, ensure_ascii=False, indent=0))
        return len(found)
    if new or gone:
        raise SystemExit(f"17/04 against the Decision 290/04: not listed {new[:5]}, listed but gone {gone[:5]}")
    return len(found)


def check_inserted(edits: list[dict], lines: list[str]) -> None:
    source = {ln.strip('"') for ln in lines}
    for e in edits:
        pieces = [e.get("text")] + list(e.get("paragraphs", [])) + list(e.get("article", {}).get("paragraphs", [])
                                                                        if isinstance(e.get("article"), dict) else [])
        for piece in pieces:
            for chunk in (piece or "").split("\n"):
                if chunk and chunk not in source:
                    raise SystemExit(f"{e['by']}: inserted text not in the 17/04 transcription: {chunk[:80]!r}")


NOTES = [
    "INCOMPLETE TEXT. The only copy found on a free official site, the Ministry of Education's scan of 11/01, has 17 of "
    "the law's 19 gazette pages: pages 466 and 482 are missing. Not in articles.jsonl (meta.json 'excerpt' 'left_out'): "
    "čl. 6 (its text runs on to page 466), čl. 7–12 (page 466) and čl. 92–99 (page 482). čl. 10a, which 17/04 čl. 6 "
    "inserted, is printed whole there and is kept. A missing article here is a gap of the source, never an omission of "
    "the law: do not record a defect ('no rule on …') or a broken reference from it. The title of the division čl. 100 "
    "stands in (after X. KAZNENE ODREDBE) is on page 482 too, so čl. 100 has no 'part'.",
    "What is known of čl. 6: 17/04 čl. 5 replaced st. 1 ('Osnovnu školu može osnovati domaće ili strano pravno ili "
    "fizičko lice, u svim oblicima vlasništva, u skladu s ovim zakonom.') and added st. 5 ('Privatna škola može se "
    "osnovati u skladu s načelima i standardima utvrđenim ovim zakonom te ostalim uvjetima i kriterijima utvrđenim "
    "propisima iz oblasti obrazovanja.'), the former st. 5 and 6 becoming 6 and 7; page 465 prints st. 2 and 3 whole "
    "(the Assembly founds the public schools on the Government's proposal; a school is founded in line with the "
    "long-term programme the Assembly adopts) and the start of st. 4 ('Osnovnu školu mogu osnovati i dva ili više "
    "osnivača. Ako osnovnu školu osnivaju …'). They are in the transcription; the article is left out because an "
    "article with paragraphs missing would be read as complete.",
    "No consolidated text: the base is the law as published in 11/01 (24. 8. 2001, item 148, pp. 465–483; adopted "
    "23. 8. 2001, Broj: 01-38-455/01), with the Zakon o izmjenama i dopunama Zakona o osnovnoj školi 17/04 (30. 12. 2004, "
    "item 344, pp. 1213–1218; Assembly, XVI session, 9. 9. 2004, Broj: 01-02-633/04; promulgated by the Ukaz "
    "of 10. 12. 2004, item 343) applied by scripts/corpus/amend.py from "
    "scripts/corpus/amendments/canton-srednjobosanski-zakon-o-osnovnoj-skoli.json. 17/04 entered into force on the day "
    "after its publication (31. 12. 2004) and confirms (čl. 18) the amending law the High Representative enacted by the "
    "Decision 290/04 of 7. 7. 2004, published in 11/04 and in force, as 17/04 says, since 4. 8. 2004; 17/04 has the "
    "same 18 articles in slightly different words, so the Decision is not applied separately. Commercial lists "
    "that cite '11/01, 11/04, 17/04' count the Decision; the canton's own acts cite '11/01, 17/04'.",
    "Adult education: the Zakon o obrazovanju odraslih osoba (5/17 of 14. 4. 2017, item 185, not in the corpus, MH-767) "
    "provides in čl. 48 that on its entry into force (the eighth day after publication, 22. 4. 2017) 'prestaju se "
    "primjenjivati odredbe Zakona o osnovnom školstvu (… broj 11/01; … broj 17/04) … koje se odnose na obrazovanje "
    "odraslih osoba'. It names no article. The text here is left as it stands; the provisions on adults "
    "(čl. 1 and 17 st. 1 in part, čl. 33 st. 6, čl. 36 st. 2, čl. 41, čl. 42, čl. 90 st. 1 item 9 in part) no longer "
    "apply, and their norms say so in a condition.",
    "Source and reading: the Ministry's files (mozks-ksb.ba, 'Dokumenti → Osnovno obrazovanje') are scans of the gazette "
    "pages, one JPEG a page, no text layer, both editions side by side. The Bosnian column is transcribed by hand "
    "from renderings (scripts/corpus/transcribed/canton-srednjobosanski-zakon-o-osnovnoj-skoli-11-01.txt and "
    "…-zakon-o-izmjenama-i-dopunama-zakona-o-osnovnoj-skoli-17-04.txt). The 17/04 transcription is compared letter by "
    "letter with the Bosnian text of the Decision 290/04 on ohr.int; each difference was looked up on the scan and "
    "is listed in scripts/corpus/sbk_readings/. The 11/01 transcription has no second text to compare with: a second "
    "reader compared it with every page and found no difference.",
    "Lines of 11/01 the scan prints faint or cuts at the foot of a page, read with the Croatian column beside them: "
    "čl. 29 ('prirodi i drugi oblici odgojno-obrazovnog rada predviđeni'), čl. 41 st. 3 ('škole odnosno druge ustanove, "
    "daje Ministarstvo': only the tops of the letters are left), čl. 53 st. 3 ('knjižice, lista profesionalne orijentacije "
    "i načinu vođenja'), čl. 64 st. 2 ('Rezultat ocjenjivanja rada nastavnika, stručnih' and 'zvanja i napredovanje pod "
    "odgovarajućim uvjetima': tops only, 'napredovanje' may be 'napredovanja'), čl. 74 st. 1 (first line). Do not rest a "
    "finding on these words alone.",
    "Printed so and kept: 11/01 'neposredno odgojno-obrazovni rad' (čl. 67 st. 1), 'odraslu djecu' (čl. 90 st. 1 item 5; the "
    "sense is children who have reached school age), 'Za prekršaje iz prethodnoga stava ovoga zakona' (čl. 90 st. 2), "
    "'može stjecati prihod i:' (čl. 88), list items with no punctuation at the end; čl. 45 st. 3 gives an average of 2,50 to "
    "both 'dobar' and 'dovoljan'. 17/04 'prijekida' (čl. 3 st. 2), 'upravaljanje' (čl. 4a st. 2), 'Herecgovine' (čl. 5 st. 1), "
    "'Herzegovini' (čl. 15a st. 1), 'izjave, koji bi' (čl. 31a st. 1). Words divided at a line end are joined, also the "
    "three printed without a hyphen ('odred' / 'eno', čl. 57; 'godiš' / 'nji', čl. 62; 'utvrđ' / 'enih', čl. 77).",
    "The law numbers no paragraph and cites them by position ('stav 3', 'stava 2 ovoga člana'): each entry of "
    "'paragraphs' is one printed paragraph with its list items (dashes, '1.', 'a.').",
    "Amendment check (2026-12-22, MH-765, with MH-193's of 2026-12-20): the gazette site posts issues from 2013; the "
    "registers of 2016 and 2020–2025 and the issues of 2013–2019 and 2026 to 13/26 hold no act amending the law, and acts "
    "to 5/26 and 6/26 cite it as '11/01, 17/04'. The issues of 2002–2012 are not posted; later citations show no act of "
    "those years but 17/04.",
    "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-4/11 of 27. 3. 2012 (38/12; Službene novine SBK "
    "8/12) decided on Travnik's right to local self-government 'u vezi povrede odredaba člana 87. stav 3.', the "
    "paragraph on pupils' transport costs. That names a breach of the paragraph, not a breach by it; the text is "
    "unchanged. The judgment itself was not read; it is known from the Court's own list of judgments not carried "
    "out (letter S-16-1/20 of 25. 2. 2020, parlamentfbih.gov.ba, 'odg_aner_5_sjednica.pdf').",
]


def write(articles: list[dict], log: list[str], compared: int) -> None:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    meta = {
        "title": "Zakon o osnovnoj školi",
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE} 11/01, 17/04",
        "source_urls": [f["url"] for f in FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": len(articles),
        "notes": NOTES + [f"Differences between 17/04 and the Decision 290/04 looked up and listed: {compared}.",
                          "Edits applied: " + "; ".join(log) + "."],
        "published": {"issue": "11/01", "date": "2001-08-24",
                      "source": "the running header of the issue's pages ('24. kolovoza/augusta 2001. godine … Broj 11 - "
                                "Stranica 465')"},
        "paragraphs_by_position": True,
        "excerpt": {
            "chapters": sorted({a["part"] for a in articles if a.get("part")},
                               key=[a.get("part") for a in articles].index),
            "left_out": LEFT_OUT,
            "note": "Not a choice of chapters: the scan of 11/01 lacks the gazette's pages 466 and 482. čl. 6 (cut at the "
                    "end of page 465), čl. 7–12 and čl. 92–99 are not ingested; čl. 10a (from 17/04) is."},
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles; {len(log)} edits; {compared} differences listed")


def build(offline: bool, show: bool) -> None:
    pages = {name: fetch(name, offline) for name in FILES}
    amending = transcription(AMENDING)
    compared = check_amending(amending, pages["ohr-odluka-290-04.html"], show)
    if show:
        return
    articles = split(transcription(BASE))
    if [a["article"] for a in articles] != [f"čl. {n}" for n in PRINTED]:
        raise SystemExit("11/01: the article headings are not those the scan prints")
    articles = [a for a in articles if a["article"] != "čl. 6"]   # cut at the page end
    articles[-1].pop("part")   # čl. 100: its division title is on the missing page 482
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    check_inserted(edits, amending)
    # čl. 10a stands after the missing čl. 10: insert it after čl. 5, in the division page 465 prints above čl. 6
    log = amend.apply(articles, edits)
    for a in articles:
        if a["article"] == "čl. 10a":
            a["part"] = "II. OSNIVANJE I RAD OSNOVNE ŠKOLE"
    write(articles, log, compared)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    parser.add_argument("--diffs", action="store_true", help="print every difference between 17/04 and the Decision")
    args = parser.parse_args()
    build(args.offline, args.diffs)
    return 0


if __name__ == "__main__":
    sys.exit(main())
