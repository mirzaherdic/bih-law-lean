#!/usr/bin/env python3
"""Ingests the police pay law of Srednjobosanski kanton (MH-977, gap found in MH-896).

  python3 scripts/corpus/sbk_police_pay.py [--offline] [--diffs]

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona, Službene novine 11/11, with 5/14, 6/19 and 8/26
applied (corpus/sources/canton-srednjobosanski.md, "SBK: police pay law (MH-977)"), Bosnian edition. The recipe

  1. checks the four files (SHA-256: the transcriptions were made from these copies): the Ministry of Internal Affairs' scan
     of 11/11 and the Assembly's PDFs of the issues 5/14, 6/19 and 8/26, which have a text layer;
  2. reads the hand transcription of 11/11 (scripts/corpus/transcribed/) and compares it word by word with the scan's OCR layer
     (sbk_interior_law.fold); each difference must be listed in scripts/corpus/sbk_readings/<slug>.json, looked up on the scan;
  3. checks that every line of the three amending laws' texts is in the text layer of the pages that print them;
  4. applies scripts/corpus/amendments/canton-srednjobosanski-<slug>.json, each inserted text checked against those texts.

--offline uses the files in the act's raw/ folder; --diffs prints the differences of step 2 as the readings file holds them.
Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import datetime as dt
import difflib
import hashlib
import io
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import USER_AGENT  # noqa: E402
from sbk_interior_law import fold, lines_of, pages  # noqa: E402
from sbk_police_pay_notes import NOTES  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SLUG = "zakon-o-placama-i-naknadama-policijskih-sluzbenika-srednjobosanskog-kantona"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
SITE = "https://www.sbk-ksb.gov.ba"
# issue -> (file in raw/, URL, SHA-256, 0-based pages of the PDF that print the Bosnian text)
SOURCES = {
    "11/11": ("11-11.pdf",
              "https://www.mupsbk-ksb.gov.ba/wp-content/uploads/2026/11/Zakon-o-placama-i-naknadama-policijskih-sluzbenika.pdf",
              "be034f9beac136c58be0a1695ed320334545e31268bec999386df4fbc537841b", range(2, 11)),
    "5/14": ("5-14.pdf", SITE + "/media/documents/sluzbene/2014/bosanski_jezik_sluzbene_novine_5_2014.pdf",
             "4a044173b43c74adfd9a5cb424c537cf6c3cf386831f856a4b619124cfe933fd", range(42, 45)),
    "6/19": ("6-19.pdf", SITE + "/media/documents/sluzbene/2019/Slubene%20novine%20SBK%20br.6.pdf",
             "6618580d491693d9f64366d51417ef4d64c6b9922e2da1c11752f5404f18da5b", range(166, 168)),
    "8/26": ("8-26.pdf", SITE + "/images/NOVINE/NOVINE%208-26.pdf",
             "98845d86212d2d9f3781ae4967a3aae5ac5e4b272989d57e36790f844f24ee57", range(121, 123)),
}
FIRST_PAGE = 1118   # the gazette page on the first page of the 11/11 range above
BASE = f"{JURISDICTION}-zakon-o-placama-i-naknadama-policijskih-sluzbenika-11-11.txt"
AMENDING = {issue: f"{JURISDICTION}-zakon-o-izmjenama-zakona-o-placama-i-naknadama-policijskih-sluzbenika-"
                   f"{issue.replace('/', '-')}.txt" for issue in ("5/14", "6/19", "8/26")}
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
READINGS = HERE / "sbk_readings" / f"{SLUG}.json"
REPEALED = {"čl. 21": {"by": "5/14 čl. 3", "footnote": "Član 21. Zakona briše se."}}

HEADING = re.compile(r"Član (\d+)\.")
ITEM = re.compile(r"[a-z]\) |.+ \| ")   # a lettered item or a row of the table of čl. 9
RUNNING = re.compile(r"Broj \d+( [–-] [Ss]tranica \d+.*)?|.*[–-] [Ss]tranica \d+.*")


def fetch(issue: str, offline: bool) -> bytes:
    name, url, digest, _ = SOURCES[issue]
    path = FOLDER / "raw" / name
    if not offline or not path.exists():
        request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=180) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    if hashlib.sha256(data).hexdigest() != digest:
        raise SystemExit(f"{issue}: the file changed (SHA-256); compare the transcriptions with the new copy")
    return data


def layer(issue: str, raw: bytes) -> list[list[str]]:
    """The text lines of the pages that print the law (only these: the issues have up to 364 pages)."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    return [[line.text for line in pdf_text.to_lines(interpreter.page(reader.pages[i]))] for i in SOURCES[issue][3]]


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = None
    for line in lines:
        heading = HEADING.fullmatch(line)
        if heading:
            articles.append({"article": f"čl. {heading.group(1)}", "part": part, "paragraphs": []})
        elif line.startswith("DIO "):
            part = line
        elif not articles:
            continue   # the act's title
        elif not articles[-1]["paragraphs"] and re.match(r"\(\D", line) and "heading" not in articles[-1]:
            last = articles[-1]
            articles[-1] = {"article": last["article"], "part": last["part"], "heading": line, "paragraphs": []}
        elif ITEM.match(line) or line.startswith("Platni razred | "):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def differences(raw: bytes) -> list[list]:
    """[gazette page, our words, the layer's words] where the words of 11/11 are not in the page's OCR layer. Words only the
    layer has (the Croatian column, stamps, running headers) are not listed."""
    text_pages = layer("11/11", raw)
    found: list[list] = []
    for number, body in pages(BASE).items():
        ours = [w for w in " ".join(body).replace("+CONT+ ", "").split() if w not in ("|", "–")]
        theirs = re.sub(r"(\w)- ", r"\1", " ".join(text_pages[number - FIRST_PAGE])).split()
        matcher = difflib.SequenceMatcher(None, [fold(w) for w in ours], [fold(w) for w in theirs], autojunk=False)
        for tag, i1, i2, j1, j2 in matcher.get_opcodes():
            if tag in ("replace", "delete") and "".join(map(fold, ours[i1:i2])) != "".join(map(fold, theirs[j1:j2])):
                found.append([f"str. {number}", " ".join(ours[i1:i2]), " ".join(theirs[j1:j2])[:60]])
    return found


def check_layer(raw: bytes, show: bool) -> int:
    found = differences(raw)
    if show:
        print("[\n" + ",\n".join("  " + json.dumps(d, ensure_ascii=False) for d in found) + "\n]")
        return len(found)
    listed = json.loads(READINGS.read_text(encoding="utf8"))["differences"]
    new = [d for d in found if d not in listed]
    gone = [d for d in listed if d not in found]
    if new or gone:
        raise SystemExit(f"11/11 against the OCR layer: not listed {new[:5]}, listed but gone {gone[:5]}")
    return len(found)


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-]", "", text)   # the layer breaks lines and divides words where the page does


def check_amending(offline: bool) -> None:
    for issue, name in AMENDING.items():
        printed = squeeze("".join(line for page in layer(issue, fetch(issue, offline)) for line in page
                                  if not RUNNING.fullmatch(line.strip())))
        at = 0
        for line in lines_of(name):   # each line, in this order
            at = printed.find(squeeze(line), at)
            if at < 0:
                raise SystemExit(f"{issue}: not in the issue's text layer, or not in this order: {line[:80]!r}")
            at += len(squeeze(line))


def check_inserted(edits: list[dict]) -> None:
    """Every line an edit writes is a line of the amending law it names; a phrase is part of one."""
    source = {issue: "\n".join(lines_of(name)) for issue, name in AMENDING.items()}
    for e in edits:
        written = [e.get("text")] + e.get("paragraphs", [])
        if e["op"] == "replace":
            old = e["old"].rstrip(".")
            if e["new"].startswith(old):
                written.append(e["new"][len(old):].lstrip(".\n "))   # the words added at the end
        for line in "\n".join(w for w in written if w).split("\n"):
            if line and line not in source[e["by"].split(" ")[0]]:
                raise SystemExit(f"{e['by']}: inserted text not in the amending law: {line[:80]!r}")


def write(articles: list[dict], log: list[str], listed: int) -> None:
    meta = {
        "title": "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26",
        "source_urls": [url for _, url, _, _ in SOURCES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": len(articles),
        "notes": NOTES + [f"Words of the 11/11 transcription the OCR layer shows otherwise, looked up and listed: {listed}.",
                          "Edits applied: " + "; ".join(log) + "."],
        "published": {"issue": "11/11", "date": "2011-10-24",
                      "source": "the masthead of the issue on the scan ('24. oktobra 2011.')"},
        "repealed": REPEALED,
    }
    old = FOLDER / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    FOLDER.mkdir(parents=True, exist_ok=True)
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles; {len(log)} edits; {listed} readings listed")


def build(offline: bool, show: bool) -> None:
    listed = check_layer(fetch("11/11", offline), show)
    if show:
        return
    articles = split(lines_of(BASE))
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, 37)]:
        raise SystemExit("11/11: the articles are not čl. 1 to 36")
    check_amending(offline)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    check_inserted(edits)
    write(articles, amend.apply(articles, edits), listed)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    parser.add_argument("--diffs", action="store_true", help="print the differences from the OCR layer")
    args = parser.parse_args()
    build(args.offline, args.diffs)
    return 0


if __name__ == "__main__":
    sys.exit(main())
