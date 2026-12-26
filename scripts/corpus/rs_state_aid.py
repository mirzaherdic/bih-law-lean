#!/usr/bin/env python3
"""Ingests the RS decrees under the state law on the system of state aid (MH-2207).

  python3 scripts/corpus/rs_state_aid.py [--offline]

Five decrees of the Government of Republika Srpska: three of Službeni glasnik RS 111/20, one of 105/13, one of 54/14. The State
Aid Council (szdp.gov.ba, read in the Wayback Machine) posted the gazette pages with a text layer: the first four in the
Cyrillic edition ('Језик српског народа'), 54/14 in the Bosnian one ('Jezik bošnjačkog naroda'; the archive holds no working
copy of the Cyrillic). FIXES lists every correction of the extraction. --offline uses the originals in raw/.
Python 3 standard library plus the vendored pypdf wheel.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from rs_state_aid_notes import ACTS  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
ARTICLE = re.compile(r"^(?:Члан|Član) (\d+)\.$")
CHAPTER = re.compile(r"^ГЛАВА [IVX]+$")
SECTION = re.compile(r"^\d+(?:\.\d+)*\. [А-ЯЂ-Џ]")
ITEM = re.compile(r"^(?:\d+\)|\d+\.|[a-zа-шђјљњћџčćžšđ]\)|-) ")
LOOKALIKE = str.maketrans("aceopxyjABCEHJKMOPTX", "асеорхујАВСЕНЈКМОРТХ")   # Latin letters typed inside Cyrillic words, read by shape
MIXED = re.compile(r"[A-Za-z]*[Ѐ-ӿ][A-Za-zЀ-ӿ]*|(?<=[Ѐ-ӿ)] )[ao](?= [Ѐ-ӿ])")
SHAPES = str.maketrans("асеорхујАВСЕНЈКМОРТХ", "aceopxyjABCEHJKMOPTX")
OPEN_TERM = re.compile(r"\((?:у даљем тексту|u daljem tekstu):$")
MASTHEAD = ("СЛУЖБЕНИ ГЛАСНИК", "SLUŽBENI GLASNIK")
RUNNING = re.compile(r"^(?:\d+ (?:СЛУЖБЕНИ ГЛАСНИК|SLUŽBENI GLASNIK) .*|\d+\.\d+\.\d{4}\. (?:СЛУЖБЕНИ ГЛАСНИК|SLUŽBENI GLASNIK) .*)$")


def one_script(word: re.Match) -> str:
    """A word typed in both scripts: Cyrillic, unless a Latin letter has no Cyrillic look-alike ('ex аnte')."""
    cyrillic = word[0].translate(LOOKALIKE)
    return word[0].translate(SHAPES) if re.search("[A-Za-z]", cyrillic) else cyrillic


def rejoin(lines: list[str]) -> list[str]:
    """Joins the lines a column or page break divides: one that opens no item or paragraph goes on with the line before."""
    out: list[str] = []
    for line in lines:
        fresh = re.match(r"\(\d+\) ", line) or ITEM.match(line)
        if out and not fresh and (out[-1][-1] not in ".;:" or OPEN_TERM.search(out[-1])):
            out[-1] = out[-1][:-1] + line if re.search(r"[а-шђјљњћџ]-$", out[-1]) else out[-1] + " " + line
        else:
            out.append(line)
    return out


def lines_of(raw: bytes, act: dict) -> list[str]:
    """The act's lines, from its number in the gazette to the next act: masthead and running heads out, FIXES applied."""
    lines, masthead = [], False
    for line in pdf_text.pdf_lines(raw, fetch_act.ARTICLE):
        line = line.replace("\ufb01 ", "fi").replace("\ufb01", "fi")
        line = re.sub(r"\bех (?=ante|post)", "ex ", MIXED.sub(one_script, line))
        if line in MASTHEAD:
            masthead = True
        elif RUNNING.match(line):
            masthead = False
        elif not masthead:
            lines.append(line)
    start = lines.index(act["number"]) + 1
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(act["next"]))
    text = "\n".join(lines[start:end])
    for old, new in act["fixes"]:
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: found {text.count(old)} times: {old!r}")
        text = text.replace(old, new)
    return text.split("\n")


def titles(lines: list[str], heads: bool) -> tuple[int, list[str]]:
    """How many lines at the end of an article's body belong to the next one, and which."""
    if not heads:
        return len(lines), []
    at = len(lines) - 1
    while at > 0 and (SECTION.match(lines[at - 1]) and lines[at - 1][-1] not in ".;," or CHAPTER.match(lines[at - 1])
                      or lines[at - 1].isupper()):
        at -= 1
    return at, lines[at:]


def split(lines: list[str], act: dict) -> list[dict]:
    first = lines.index(act["title_lines"][0])
    if lines[first:first + len(act["title_lines"])] != act["title_lines"]:
        raise SystemExit(f"{act['slug']}: title {lines[first:first + 4]}")
    entries = [{"article": "preambula", "paragraphs": [" ".join(lines[:first])]}]
    sign = next(i for i, line in enumerate(lines) if re.match(r"(?:Број|Broj): 04/1", line))
    annex, lines = lines[sign + 2:], lines[first + len(act["title_lines"]):sign]
    heads = [i for i, line in enumerate(lines) if ARTICLE.match(line)]
    pending, part, sections = lines[:heads[0]], "", {}
    for k, at in enumerate(heads):
        body = lines[at + 1:heads[k + 1] if k + 1 < len(heads) else len(lines)]
        entry = {"article": "čl. " + ARTICLE.match(lines[at])[1]}
        heading = pending.pop() if pending else ""
        while pending:
            line = pending.pop(0)
            if CHAPTER.match(line):
                part, sections = line, {}
                while pending and pending[0].isupper():
                    part += (" - " if CHAPTER.match(part) else " ") + pending.pop(0)
            else:
                depth = line.split(" ")[0].count(".")
                sections = {d: s for d, s in sections.items() if d < depth} | {depth: line}
        if k + 1 < len(heads):
            keep, pending = titles(body, act["headings"])
            body = body[:keep]
        if part:
            entry["part"] = part
        if sections:
            entry["section"] = " / ".join(sections[d] for d in sorted(sections))
        if heading:
            entry["heading"] = heading
        paragraphs: list[str] = []
        for line in rejoin(body):
            if not paragraphs or re.match(r"\(\d+\) ", line):
                paragraphs.append(line)
            else:
                paragraphs[-1] += "\n" + line
        entry["paragraphs"] = paragraphs
        numbers = [m[1] for p in paragraphs if (m := re.match(r"\((\d+)\) ", p))]
        if numbers and numbers != [str(n) for n in range(1, len(paragraphs) + 1)]:
            print(f"{act['slug']} {entry['article']}: paragraphs {numbers} of {len(paragraphs)}", file=sys.stderr)
        entries.append(entry)
    for line in annex:
        if re.match(r"(?:ПРИЛОГ|Прилог) \d+\.?$", line):
            entries.append({"article": "Prilog " + re.search(r"\d+", line)[0], "paragraphs": []})
        else:
            entries[-1]["paragraphs"].append(line)
    for entry in entries:
        if entry["article"].startswith("Prilog"):
            entry["heading"] = " ".join(entry["paragraphs"].pop(0) for _ in range(act["annex_title"].get(entry["article"], 1)))
            entry["paragraphs"] = entry.pop("paragraphs")
    return entries


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    for act in ACTS:
        folder = ROOT / "corpus" / "rs" / act["slug"]
        original = folder / "raw" / act["raw"]
        original.parent.mkdir(parents=True, exist_ok=True)
        if not args.offline:
            original.write_bytes(fetch_act.download(act["urls"][0])[0])
        entries = split(lines_of(original.read_bytes(), act), act)
        numbered = [e["article"] for e in entries if e["article"].startswith("čl.")]
        if numbered != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
            raise SystemExit(f"unexpected articles {numbered}")
        meta_file = folder / "meta.json"
        old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
        now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        meta = {"title": act["title"], "jurisdiction": "rs", "rank": "bylaw",
                "gazette": f"Službeni glasnik Republike Srpske {act['issue']}", "source_urls": act["urls"],
                "fetched_at": old.get("fetched_at", now) if args.offline else now, "consolidated": False,
                "articles": len(numbered),
                "published": {"issue": act["issue"], "date": act["date"],
                              "source": f"act list of Službeni glasnik Republike Srpske {act['issue']} (gazette_toc.py --gazette rs, MH-2207)"},
                "notes": act["notes"]}
        meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
            for entry in entries:
                out.write(json.dumps(entry, ensure_ascii=False) + "\n")
        print(f"corpus/rs/{act['slug']}: {len(numbered)} articles, {len(entries) - len(numbered) - 1} annexes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
