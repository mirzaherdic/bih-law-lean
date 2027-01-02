#!/usr/bin/env python3
"""Ingests by-laws of Hercegovačko-neretvanski kanton under its law on the supplementary rights of veterans (MH-3292, MH-3293).

  python3 scripts/corpus/hnk_veterans_bylaws.py [--offline] [--compare]

The Government's regulation on priority in recruitment (1/24, with 5/25 and 6/26 applied by amend.py), the instruction applying it
(8/26) and the rulebooks on housing (12/25), self-employment (12/25), relief of school fees (14/25) and rehabilitation (10/24).
The Ministry for veterans posts PDFs of the Bosnian gazette pages. 1/24 and 12/25 are scans, transcribed by hand; the text layers of the
others run words together (10/24), lose letters (14/25) or break tables and a turned form (8/26), so their text is set by hand too and
compared letter by letter with the layer on every run. All under transcribed/: "# ", "## ", "### " divisions, "@ " an annex, a line in
parentheses after an article's number its title, "(1) " or four spaces a new paragraph, any other line a line of the paragraph above.

The rulebooks on aid, geriatric centres, retraining, orthopaedic aids, health insurance, funerals and gravestones (MH-3293) are described in
hnk_veterans_bylaws_aid_notes.py; an amending act that is a scan is transcribed too, and "amended_by" names the transcription.

--compare prints the word differences of the regulation from the Ministry's unofficial consolidated text of 26. 5. 2026.
"""
import argparse
import collections
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
import hnk_veterans_bylaws_aid_notes as aid  # noqa: E402
from hnk_veterans_bylaws_notes import ACTS, ASSETS, FILES  # noqa: E402

ACTS, FILES = ACTS | aid.ACTS, FILES | aid.FILES
usk.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
JURISDICTION = "canton-hercegovacko-neretvanski"
HEADER = re.compile(r"\d+\. ?\w+, 20\d\d\.|Broj \d+ ?-? ?Strana +\d+|(?<!„)SLUŽBENE NOVINE|Hercegovačko-neretvanskog kantona(?=\s*$)")
# what the text layer of 14/25 gives for č, ć, š and ž: 'č' and a space also for c and ć, 's' and 'z' and a space
FOLD = str.maketrans("čćšžČĆŠŽ", "ccszCCSZ")


def fetch(slug: str, name: str, offline: bool) -> bytes:
    path, sha = FILES[name]
    raw = usk.fetch(ASSETS + path, ROOT / "corpus" / JURISDICTION / slug / "raw" / name, offline)
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{name}: not the file read in MH-3292 or MH-3293")
    return raw


def parse(path: Path) -> list[dict]:
    entries: list[dict] = []
    part: dict[int, str] = {}
    fresh = False
    for line in path.read_text(encoding="utf8").splitlines():
        if line.startswith(("% ", "=== ")) or not line.strip():
            continue
        division = re.match(r"(#+) (.*)", line)
        number = re.fullmatch(r"Član (\d+)\.", line)
        if division:
            level = len(division.group(1))
            part = {k: v for k, v in part.items() if k < level} | {level: division.group(2)}
        elif number or line.startswith("@ "):
            entry = {"article": f"čl. {number.group(1)}" if number else line[2:], "part": " / ".join(part.values()) if number else "",
                     "heading": "", "paragraphs": []}
            entries.append(entry)
            fresh = True
        elif fresh and (line.startswith("(") and line.endswith(")") or not entries[-1]["article"].startswith("čl.")):
            entries[-1]["heading"], fresh = line, False
        elif not entries[-1]["paragraphs"] or re.match(r"\(\d+\) |    ", line):
            entries[-1]["paragraphs"].append(line.strip())
            fresh = False
        else:
            entries[-1]["paragraphs"][-1] += "\n" + line
    return entries


def letters(text: str) -> str:
    return re.sub(r"[\W_]+", "", text.translate(FOLD))


def layer(raw: bytes) -> str:
    """The text layer page by page in the order it is drawn (a turned page too), without the running headers."""
    reader = pdf_text.pypdf.PdfReader(pdf_text.io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, False)
    out = []
    for page in reader.pages:
        pieces = interpreter.page(page)
        lines: list[list] = []
        for p in pieces:
            if lines and abs(lines[-1][-1].y - p.y) < 1:
                lines[-1].append(p)
            else:
                lines.append([p])
        out += [HEADER.sub("", "".join(p.text for p in line)) if max(line, key=lambda p: p.y).y > 760 else "".join(p.text for p in line) for line in lines]
    return letters("".join(out))


def check_layer(name: str, path: Path, text: str, start: str, end: str, last: str | None) -> None:
    """Every letter and digit between `start` and `end` of the layer is in the transcription (up to article `last`), and no other; in a file
    with tables (cells in another order) each cell is in the layer and the letters are counted."""
    body = path.read_text(encoding="utf8")
    if last:
        body = body[:body.index(last)]
    lines = [re.sub(r"^(#+|@) ", "", x) for x in body.splitlines() if x.strip() and not x.startswith(("% ", "=== "))]
    ours = letters("".join(lines))
    i = text.index(letters(start))
    theirs = text[i:text.index(letters(end), i)] if end else text[i:]
    for block in ACT_BLOCKS.get(name, ()):
        block = letters(block)
        if theirs.count(block) != 1:
            raise SystemExit(f"{name}: {block!r} not once in the layer")
        theirs = theirs.replace(block, "")
    # the forms of 8/26 and 8/18 are named as the corpus names annexes
    theirs = theirs.replace("Prilogbroj1", "Prilog1").replace("OBRAZACBROJ", "Obrazacbroj")
    if ours == theirs:
        return
    cells = [letters(c) for line in lines for c in re.split(r" \| |___", line)]
    missing = [c for c in cells if c not in theirs]
    counts = collections.Counter(ours), collections.Counter(theirs)
    if name not in TABLES or missing or counts[0] != counts[1]:
        for op, a, b, c, d in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
            if op != "equal" and name not in TABLES:
                print(f"{ours[max(0, a - 15):a]} [{ours[a:b]} | {theirs[c:d]}]")
        raise SystemExit(f"{name}: differs from the text layer: {missing} {counts[0] - counts[1]} {counts[1] - counts[0]}")


TABLES = {"8-26.pdf", "health-8-18.pdf"}
# printed inside the act's text by the layer: the heading of the next column (14/25), the signature block between the articles and the form
ACT_BLOCKS = {
    "14-25.pdf": ["MINISTARSTVO ZA PITANJA BORACA 675"],
    "8-26.pdf": ["Bosna i Hercegovina Federacija Bosne i Hercegovine HERCEGOVAČKO-NERETVANSKI KANTON Ministarstvo za pitanja branitelja/boraca HNŽ/K "
                 "Broj: 01-02-1804/26 Mostar, 20.04.2026. MINISTAR Đuro Prkačin, dipl.oec. s.r."],
    "health-8-18.pdf": ["Bosna i Hercegovina Federacija Bosne i Hercegovine Hercegovačko-neretvanski kanton Ministarstvo za pitanja branitelja/boraca "
                        "Broj: 12-01-02-3490/18-4 Mostar; 10.10.2018. godine MINISTAR Oliver Soldo dipl.oec,.s.r."],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in raw/")
    parser.add_argument("--compare", action="store_true")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        path = HERE / "transcribed" / f"{JURISDICTION}-{act['transcribed']}.txt"
        raws = {name: fetch(slug, name, args.offline) for name in act["files"]}
        if "layer" in act:
            check_layer(act["files"][0], path, layer(raws[act["files"][0]]), *act["layer"])
        articles = parse(path)
        log = []
        if "amended_by" in act:
            edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
            texts = {number: letters((HERE / "transcribed" / f"{JURISDICTION}-{name}").read_text(encoding="utf8")) if name.endswith(".txt")
                     else layer(raws[name]) for number, name in act["amended_by"].items()}
            for edit in edits:
                for words in usk.inserted(edit):
                    if any(letters(c) not in texts[edit["by"].split()[0]] for c in re.split(r" \| |\n", words)):
                        raise SystemExit(f"{edit['by']}: {words!r} not in the amending act")
            log = amend.apply(articles, edits)
        problems = check_sequence(articles)
        if problems or count_articles(articles) != act["articles"]:
            raise SystemExit(f"{slug}: {count_articles(articles)} articles; {problems[:5]}")
        folder = ROOT / "corpus" / JURISDICTION / slug
        with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
            for a in articles:
                out.write(json.dumps({k: a[k] for k in ("article", "part", "heading", "paragraphs") if a.get(k)}, ensure_ascii=False) + "\n")
        sources = [n for n in act["files"] if n != act.get("compared")]
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": act["rank"],
            "gazette": f"Službene novine Hercegovačko-neretvanskog kantona {act['gazette']}",
            "published": {"issue": act["gazette"].split(",")[0], "date": act["published"], "source": "the running header of the issue's pages"},
            "source_urls": [ASSETS + FILES[n][0] for n in sources],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": not log, "articles": count_articles(articles),
            "notes": act["notes"] + ["Files read (SHA-256): " + "; ".join(f"{FILES[n][0].rsplit('/', 1)[1]} {FILES[n][1]}" for n in act["files"]) + "."]
            + ([f"Edits applied ({len(log)}): " + "; ".join(log) + "."] if log else []),
        }
        if not log:
            issue = f"Službene novine Hercegovačko-neretvanskog kantona {act['gazette']}"
            meta["consolidation"] = {"status": "as_published", "by": issue, "by_bs": issue, "evidence": act["notes"][0].split(", pp.")[0]}
        target = folder / "meta.json"
        if target.exists():
            old = json.loads(target.read_text(encoding="utf8"))
            meta |= {k: old[k] for k in ("norms_partial", "validity") if k in old}
        target.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")
        if args.compare and "compared" in act:
            ours = letters("".join("Član" + a["article"][4:] + a["heading"] + "".join(a["paragraphs"]) if a["article"].startswith("čl.")
                                   else a["article"] + a["heading"] + "".join(a["paragraphs"]) for a in articles))
            theirs = layer(raws[act["compared"]])
            theirs = theirs[theirs.index("Clan1Predmet"):theirs.index("BosnaiHerc")]
            for op, a, b, c, d in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
                if op != "equal":
                    print(f"  {ours[max(0, a - 25):a]} [{ours[a:b]} | {theirs[c:d]}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
