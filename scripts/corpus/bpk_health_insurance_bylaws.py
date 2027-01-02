#!/usr/bin/env python3
"""Ingests the bylaws on health insurance of Bosansko-podrinjski kanton Goražde (MH-3399).

  python3 scripts/corpus/bpk_health_insurance_bylaws.py [--offline] [--only SLUG]

One decision of the Government, on medical devices (Službene novine BPK Goražde 6/21, its list changed by 6/22 and 5/24),
and acts of the cantonal health insurance institute, which are in no issue of the gazette and are taken from the files the
institute posts on www.zzobpk.ba. Acts, files (SHA-256) and notes: bpk_health_insurance_bylaws_acts.py.

  * Files with a text layer are read by pdf_text.pdf_lines; the act as written is then compared, letter by letter, with a
    second reading of the same pages before any joining (page_lines).
  * Scans are read from their hand transcriptions (scripts/corpus/transcribed/): '# …' a division, 'Član N.' an article, an
    empty line between paragraphs.
  * The list of devices is a table: its transcription has one block per printed row, note or title; every word and sign is
    compared with the text layer.
  * Changes are applied by amend.py (scripts/corpus/amendments/canton-bosansko-podrinjski-<slug>.json); every inserted word
    must stand in the amending act.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import usk_education as usk  # noqa: E402
from bpk_health_insurance_bylaws_acts import ACTS, AMENDING, COMMON_NOTES, FILES, LIST_NOTES, LIST_TEXT  # noqa: E402
from fetch_act import ARTICLE  # noqa: E402
from pdf_text import page_lines, pdf_lines, pypdf  # noqa: E402

JURISDICTION = "canton-bosansko-podrinjski"
HEAD = re.compile(r"^Član\s?(\d+)\s?\.$")
NUMBERED = re.compile(r"^\((\d+)\) ?")
ITEM = re.compile(r"^(?:[-•] ?|[a-zčćđšž]\) ?|\d{1,2}[.)] )\S")
RUNNING = re.compile(r"^(?:Broj 6 – strana 13\d\d|17\. jun/lipanj 2021\.|Ulica 1\. Slavne višegradske brigade 1, 73000.*)$")
# A line that the one before it runs on into: it ends without a stop, or after 'tekstu:' or 'broj:'.
OPEN_END = re.compile(r"(?:[^\W_]|[“”\"]|\d/)$|(?:tekstu|broj|br\.):?$")


def fetch(name: str, folder: Path, offline: bool) -> bytes:
    url, digest = FILES[name]
    raw = usk.fetch(url, folder / "raw" / (name.replace("/", "-") + ".pdf"), offline)
    if hashlib.sha256(raw).hexdigest() != digest:
        raise SystemExit(f"{name}: SHA-256 differs from the file read in MH-3399: {hashlib.sha256(raw).hexdigest()}")
    return raw


def letters(text: str) -> str:
    return "".join(c for c in text if c.isalnum())


def layer_text(raw: bytes) -> str:
    """The page lines; a line that is only the number of its page is left out."""
    return "\n".join(line.text for n, page in enumerate(page_lines(raw), 1) for line in page[2] if line.text.strip() != str(n))


def joined(lines: list[str]) -> list[str]:
    out: list[str] = []
    for line in lines:
        if out and OPEN_END.search(out[-1]) and re.match(r"[a-zčćđšž\d(“]", line) and not ITEM.match(line) and not NUMBERED.match(line):
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def split(lines: list[str], parts: tuple[str, ...]) -> list[dict]:
    """Articles of the lines. '(N)' with the next number opens a paragraph and keeps the unnumbered lines after it; in an
    article without numbers every line that is no list item is a paragraph."""
    articles: list[dict] = []
    part, number = "", 0
    for line in lines:
        found = HEAD.match(line)
        if line in parts:
            part = line
        elif found:
            number = 0
            articles.append({"article": f"čl. {found[1]}", "part": part, "heading": "", "paragraphs": []})
        elif not articles:
            raise SystemExit(f"text before the first article: {line!r}")
        else:
            a = articles[-1]
            opens = NUMBERED.match(line)
            if not a["paragraphs"] and not opens and line.startswith("(") and line.endswith(")"):
                a["heading"] = re.sub(r"^\( | \)$", lambda m: m[0].strip(), line)
            elif opens and int(opens[1]) == number + 1:
                number += 1
                a["paragraphs"].append(line)
            elif not a["paragraphs"] or (not number and not ITEM.match(line)):
                a["paragraphs"].append(line)
            else:
                a["paragraphs"][-1] += "\n" + line
    return [{k: v for k, v in a.items() if v} for a in articles]


def from_layer(raw: bytes, act: dict) -> list[dict]:
    text = "\n".join(line for line in pdf_lines(raw, ARTICLE) if not RUNNING.match(line.strip()))
    start = re.search(act["start"], text, re.M)
    end = re.search(act["end"], text, re.M)
    text = text[start.start():end.start()].strip()
    for old, new in act.get("fixes", ()):
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} occurs {text.count(old)} times")
        text = text.replace(old, new)
    if act.get("bullets"):
        text = text.replace("\uf0b7", "-")
    articles = split(joined(text.split("\n")), act.get("parts", ()))
    # Nothing lost or added between the file's page lines and the act as written.
    shown = layer_text(raw)
    shown = "\n".join(line for line in shown.split("\n") if not RUNNING.match(line.strip()))
    wrote, part = "", ""
    for a in articles:
        if a.get("part", "") != part:
            part = a["part"]
            wrote += part
        wrote += "Član" + a["article"][4:] + a.get("heading", "") + "".join(a["paragraphs"])
    wanted, got = letters(shown), letters(wrote)
    for old, new in act.get("letters", ()):     # a misprinted sign written otherwise ('(l)' for '(1)'), noted in the act's notes
        wanted = wanted.replace(letters(old), letters(new), 1)
    if got not in wanted:
        k = next(k for k in range(1, len(got) + 1) if got[:k] not in wanted)
        raise SystemExit(f"differs from the page lines at {k} of {len(got)}: {got[max(0, k - 60):k + 20]!r}")
    print(f"  {len(got)} letters and digits agree with the page lines")
    return articles


def from_transcription(name: str) -> list[dict]:
    articles: list[dict] = []
    part = ""
    for block in (HERE / "transcribed" / f"{JURISDICTION}-{name}.txt").read_text(encoding="utf8").strip().split("\n\n"):
        found = HEAD.match(block)
        if block.startswith("# "):
            part = block[2:]
        elif found:
            articles.append({"article": f"čl. {found[1]}", **({"part": part} if part else {}), "paragraphs": []})
        else:
            articles[-1]["paragraphs"].append(block)
    return articles


def tokens(text: str) -> Counter:
    return Counter(re.findall(r"\w+|[^\w\s|]", text))


def device_list(raw: bytes) -> dict:
    """The list after the decision, as the entry 'Lista'; its words and signs are those of the text layer."""
    title = "JEDINSTVENA LISTA POMAGALA I ENDOPROTEZA"
    # split on empty lines only: a division's first cell is empty, so its block starts with a space
    blocks = (HERE / "transcribed" / f"{JURISDICTION}-{LIST_TEXT}.txt").read_text(encoding="utf8").rstrip("\n").split("\n\n")
    shown = "\n".join(pdf_lines(raw, ARTICLE))
    shown = shown[shown.index(title):]
    # the running lines, set upright beside the turned table, come out with gaps
    shown = re.sub(r"B\s*r\s*o\s*j\s*6\s*–\s*s\s*tr\s*a\s*n\s*a[\s\d]{4,9}\n|1\s*7\s*\. ju ?n / ?li ?p a ?n ?j 2 0 2 1 \.\n?", "\n", shown)
    if tokens(shown) != tokens("\n".join([title, *blocks])):
        raise SystemExit("the list differs from the text layer")
    print(f"  list: {sum(tokens(shown).values())} words and signs agree with the text layer")
    return {"article": "Lista", "heading": title, "paragraphs": blocks}


def build(slug: str, offline: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    print(slug)
    raw = fetch(act["file"], folder, offline)
    if "transcription" in act:
        if any(letters(page.extract_text()) for page in pypdf.PdfReader(io.BytesIO(raw)).pages):
            raise SystemExit("the scan has a text layer")
        articles = from_transcription(act["transcription"])
    else:
        articles = from_layer(raw, act)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["last"] + 1)]:
        raise SystemExit(f"articles {[a['article'] for a in articles]}")
    numbered = len(articles)
    if act.get("list"):
        articles.append(device_list(raw))
    edits = []
    if "amended_by" in act:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        for name in act["amended_by"]:
            amending = AMENDING[name]
            data = fetch(amending["file"], folder, offline)
            text = (" ".join(p for a in from_transcription(amending["transcription"]) for p in a["paragraphs"])
                    if "transcription" in amending else layer_text(data))
            for edit in edits:
                if edit["by"].startswith(name):
                    words = edit["new"] or edit["old"]      # the words put in, or the words deleted
                    if letters(words).lower() not in letters(text).lower():
                        raise SystemExit(f"{edit['by']}: {words!r} not in the amending act")
        if {e["by"].rsplit(" čl. ", 1)[0] for e in edits} != set(act["amended_by"]):
            raise SystemExit("an edit names an act that is not listed")
        amend.apply(articles, edits)
    names = [act["file"], *(AMENDING[n]["file"] for n in act.get("amended_by", ()))]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": act["gazette"],
        "source_urls": [FILES[n][0] for n in names] + act.get("other_urls", []),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": numbered,
        **({"published": act["published"]} if "published" in act else {}),
        "notes": act["notes"] + (LIST_NOTES if act.get("list") else []) + COMMON_NOTES["published" in act],
    }
    path = folder / "meta.json"
    if path.exists() and offline:
        meta["fetched_at"] = json.loads(path.read_text(encoding="utf8"))["fetched_at"]
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    print(f"  {numbered} articles, {len(edits)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files already in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for slug in [args.only] if args.only else ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
