#!/usr/bin/env python3
"""Ingests the bylaws of Unsko-sanski kanton on pupils, workbooks, school financing, higher and adult education (MH-3210).

  python3 scripts/corpus/usk_education_bylaws.py [--offline] [--only SLUG] [--dump]

Source: whole issues of Službeni glasnik Unsko-sanskog kantona in the gazette archive, read with the functions of usk_education.py
(white glyphs left out, lines rejoined at column and page ends). The acts are described in usk_education_bylaws_acts.py, their notes
in usk_education_bylaws_notes.py. An act is cut from its first division title or article to its signature ("Broj: …"); printed forms
after the signature are left out, except the two annexes of 13/21, which are text. Every letter and digit of the cut lines is compared with the articles. "relines" change whitespace
only; "fixes" restore characters the text layer gives wrongly (each read on the page). Amending acts are applied by amend.py from
amendments/canton-unsko-sanski-<slug>.json. --dump prints the articles, the lines rejoined and the amending texts; --offline uses raw/.
"""
import argparse
import datetime as dt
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
from fetch_act import count_articles  # noqa: E402
from usk_education_bylaws_acts import ACTS, ISSUES  # noqa: E402
from usk_education_bylaws_notes import NOTES  # noqa: E402

ARTICLE = re.compile(r"^Član\.? ?(\d+)\.?$")
ORDINAL = "PRVI|DRUGI|TREĆI|ČETVRTI|PETI|ŠESTI|SEDMI"
AND = re.compile(r"^I [A-ZČĆŽŠĐ]{2}")  # "I" without a stop: the first division, or the conjunction within a title
# division titles by level: DIO, then POGLAVLJE or a Roman numeral, then ODJELJAK
LEVELS = (re.compile(rf"^(DIO ({ORDINAL}|[IVX]+)\b|({ORDINAL}) DIO\b)"), re.compile(r"^(POGLAVLJE|Poglavlje) |^[IVX]+(\. ?| - ?| – ?| )[A-ZČĆŽŠĐ]{2}"),
          re.compile(r"^-? ?ODJELJAK "))
NUMBERED = re.compile(r"^\(\d+\)")
ITEM = re.compile(r"^(([a-zčćđšž])\2?\)|\d+\)|\d+\.\s|[-–−•*])")
BAR = re.compile(r"^▐+$")


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    issue = ISSUES[number]
    raw = usk.fetch(usk.GAZETTE + "files/" + issue["file"], folder / "raw" / issue["file"].split("/")[-1], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != issue["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {issue['sha256']}")
    return raw


PAGES: dict[str, list] = {}


def issue_lines(number: str, raw: bytes, breaks: tuple = ()) -> tuple[list[str], list]:
    if number not in PAGES:
        PAGES[number] = pdf_text.page_lines(raw, skip_white=True)
    return usk.joined_lines(PAGES[number], ISSUES[number].get("translate"), True, breaks)


def substitute(text: str, pairs: tuple, what: str, title: str) -> str:
    for old, new in pairs:
        if not text.count(old) or (what != "reline" and text.count(old) != 1):
            raise SystemExit(f"{title}: {what} {old!r} found {text.count(old)} times")
        if what == "reline" and "".join(old.split()) != "".join(new.split()):
            raise SystemExit(f"{title}: reline {old!r} changes more than whitespace")
        text = text.replace(old, new)
    return text


def hanging_numbers(text: str) -> str:
    """6/09 prints the paragraph number beside the paragraph's second line, or below its only line; put it before the first."""
    lines: list[str] = []
    for line in text.split("\n"):
        m = re.match(r"^(\d)\.(?: (?![A-ZČĆŽŠĐ])(.*))?$", line)
        if m:
            lines[-1] = f"{m[1]}. {lines[-1]} {m[2] or ''}".strip()
        else:
            lines.append(line)
    if sorted("".join(text.split())) != sorted("".join("".join(lines).split())):
        raise SystemExit("hanging numbers: characters changed")
    return "\n".join(lines)


def act_lines(act: dict, raw: bytes) -> tuple[list[str], list[str]]:
    breaks = tuple(act.get("breaks", ()))
    lines, hyphens = issue_lines(act["issue"], raw, breaks)
    first = lines.index(act["item"])
    one = next(i for i in range(first, len(lines)) if (lines[i].startswith(act["start"]) if "start" in act else lines[i] == "Član 1."))
    start = one
    while start > first and any(level.match(lines[start - 1]) for level in LEVELS) and not (start < one and AND.match(lines[start - 1])):
        start -= 1
    end = next(i for i in range(one, len(lines)) if re.match(act.get("end", r"^Broj:? ?\d"), lines[i]))
    kept = [line for line in lines[start:end] if not BAR.match(line)]
    drop = list(act.get("drop", ()))
    for line in drop:
        kept.remove(line)
    kept, _, joined = usk.rejoin(kept, hyphens, tuple(act.get("continues", ())), breaks)
    text = substitute("\n".join(kept), act.get("fixes", ()), "fix", act["title"])
    for pattern, new in act.get("patterns", ()):
        text = re.sub(pattern, new, text, flags=re.M)
    text = substitute(text, act.get("joins", ()), "reline", act["title"])
    if act.get("hanging"):
        text = hanging_numbers(text)
    for word in act.get("divided", "").split():
        text = substitute(text, ((word, word.replace("-", "")),), "divided word", act["title"])
    return substitute(text, act.get("relines", ()), "reline", act["title"]).split("\n"), joined


def parse(lines: list[str], act: dict) -> list[dict]:
    articles, division, zone, current, heading = [], ["", "", ""], None, None, False
    for line in lines:
        m = ARTICLE.match(line)
        level = next((i for i, pattern in enumerate(LEVELS) if pattern.match(line)), None) if not line.startswith(act.get("no_division", "\0")) else None
        if zone is not None and AND.match(line):
            level = None
        if m:
            current = {"article": f"čl. {m[1]}", "part": " / ".join(filter(None, division)), "heading": "", "paragraphs": []}
            articles.append(current)
            zone, heading = None, True
        elif level is not None:
            division[level:] = [line] + [""] * (2 - level)
            zone = level
        elif zone is not None:
            division[zone] += " " + line
        elif current is None:
            raise SystemExit(f"{act['title']}: text before the first article: {line!r}")
        elif heading and line in act.get("titles", ()):
            current["heading"], heading = line, False
        elif heading and not NUMBERED.match(line) and (line.startswith("(") or current["heading"]) and current["heading"][-1:] != ")":
            current["heading"] = f"{current['heading']} {line}".strip()
        else:
            heading, paragraphs = False, current["paragraphs"]
            if not paragraphs or NUMBERED.match(line):
                paragraphs.append(line)
            elif re.match(r"^\d+\)", line) and re.match(r"^\d+\)", paragraphs[0]):
                paragraphs.append(line)
            elif act.get("hanging") and re.match(r"^\d\. ", line):
                paragraphs.append(line)
            elif act.get("by_position") and not ITEM.match(line) and not NUMBERED.match(paragraphs[0]):
                paragraphs.append(line)
            else:
                paragraphs[-1] += "\n" + line
    for a in articles:
        for key in ("part", "heading"):
            if not a[key]:
                del a[key]
    return articles


def chapters(lines: list[str]) -> list[dict]:
    """15/09 item 357 has no articles: the introduction, then chapters I to III, entered as čl. I to čl. III."""
    title = re.compile(r"^([IVX]+)\. ([A-ZČĆŽŠĐ ]{5,})$")
    entries = [{"article": "Uvod", "paragraphs": []}]
    for line in lines:
        m, paragraphs = title.match(line), entries[-1]["paragraphs"]
        if m:
            entries.append({"article": f"čl. {m[1]}", "heading": m[2], "paragraphs": []})
        elif paragraphs and (line.startswith("-") or re.match(r"^[IVX]+\. ", line) or NUMBERED.match(paragraphs[0]) and not NUMBERED.match(line)):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    return entries


def behaviour_annexes(lines: list[str]) -> list[dict]:
    """13/21: the list of behaviours on the record sheet and their descriptions; the blanks of the form are left out."""
    def between(first: str, last: str) -> list[str]:
        start = next(i for i, line in enumerate(lines) if line.startswith(first))
        return lines[start:next(i for i in range(start, len(lines)) if lines[i].startswith(last))]
    listed = ["\n".join(between("Neprihvatljivi oblici ponašanja", "Obrazac za evidentiranje"))]
    listed = re.sub(r"\n(?!\d+\. )", " ", listed[0])
    described: list[str] = []
    for line in between("Učenik/učenica je prkosan", "▐"):
        if line.startswith("Učenik/učenica "):
            described.append(line)
        else:
            described[-1] += (" " if line.startswith(("(", "nastavnika,")) else "\n") + line
    return [{"article": "Prilog 1", "part": "", "heading": "Evidencioni list: Rano prepoznavanje faktora rizika i zaštita djece od neprihvatljivog oblika ponašanja",
             "paragraphs": [listed]},
            {"article": "Prilog 2", "part": "", "heading": "Opis primjećenih ponšanja iz Evidencije", "paragraphs": described}]


def check_words(lines: list[str], articles: list[dict], title: str) -> None:
    """The articles hold every letter and digit of the lines, in order."""
    built, before = "", ["", "", ""]
    for a in articles:
        part = a.get("part", "").split(" / ") if a.get("part") else []
        for i, piece in enumerate(part):
            if before[:i + 1] != part[:i + 1]:
                built += piece
        before = part + [""] * (3 - len(part))
        built += "Član" + a["article"][4:] + a.get("heading", "") + "".join(a["paragraphs"])
    source, built = (re.sub(r"[\W_]+", "", text) for text in ("".join(lines), built))
    if source != built:
        k = next((i for i, (x, y) in enumerate(zip(source, built)) if x != y), min(len(source), len(built)))
        raise SystemExit(f"{title}: text differs at {source[max(0, k - 50):k + 50]!r} / {built[max(0, k - 50):k + 50]!r}")


def read_articles(lines: list[str], act: dict, raw: bytes) -> list[dict]:
    """The articles of the cut lines, compared with them, and the annexes kept."""
    if act.get("split"):
        articles = chapters(lines)
        source = "".join(lines)
        built = "".join(("" if a["article"] == "Uvod" else a["article"][4:] + a["heading"]) + "".join(a["paragraphs"]) for a in articles)
        if re.sub(r"[\W_]+", "", source) != re.sub(r"[\W_]+", "", built):
            raise SystemExit(f"{act['title']}: text differs")
        return articles
    articles = parse(lines, act)
    check_words(lines, articles, act["title"])
    if act.get("annexes"):
        whole, _ = issue_lines(act["issue"], raw)
        annexes = behaviour_annexes(whole[whole.index(act["item"]):])
        articles += [{key: value for key, value in a.items() if value} for a in annexes]
    return articles


def amending_text(number: str, item: str, raw: bytes) -> str:
    lines, _ = issue_lines(number, raw)
    first = lines.index(item)
    end = next(i for i in range(first, len(lines)) if re.match(r"^(Broj:? ?\d|Prilog:)", lines[i]))
    return " ".join(" ".join(line for line in lines[first:end] if not BAR.match(line)).split())


def build(slug: str, offline: bool, dump: bool) -> None:
    act, folder = ACTS[slug], ROOT / "corpus" / usk.JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    lines, joined = act_lines(act, raw)
    articles = read_articles(lines, act, raw)
    if [a["article"] for a in articles if a["article"].startswith("čl. ")] != [f"čl. {n}" for n in act.get("ids", range(1, act["expected"] + 1))]:
        raise SystemExit(f"{act['title']}: articles {[a['article'] for a in articles]}")
    texts = {n: amending_text(n, item, fetch(n, folder, offline)) for n, item in act.get("amendments", {}).items()}
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        print("\nJOINED", *joined, *texts.values(), sep="\n  ")
        return
    log = []
    if texts:
        edits = json.loads((HERE / "amendments" / f"{usk.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    numbers = [act["issue"], *texts]
    base = ISSUES[act["issue"]]
    meta = {
        "title": act["title"], "jurisdiction": usk.JURISDICTION, "rank": "bylaw",
        "gazette": f"{usk.GAZETTE_NAME} " + ", ".join(numbers),
        "published": {"issue": act["issue"], "date": base["date"], "source": f"the issue's masthead ('{base['masthead']}')"},
        "source_urls": [usk.GAZETTE + "files/" + ISSUES[n]["file"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [
            "Source: the whole issue in the gazette archive (" + "; ".join(
                f"{n}, id {ISSUES[n]['id']}, SHA-256 {ISSUES[n]['sha256'][:12]}…" for n in numbers) + "), its text layer as extracted; running "
            "headers, the enacting clause, the title and the signature are left out. Every letter and digit was compared with the cut "
            f"lines; {len(joined)} lines broken at a column or page end were rejoined. Recipe: scripts/corpus/usk_education_bylaws.py (MH-3210).",
            *([f"Edits applied ({len(log)}): " + "; ".join(log) + "."] if log else [])],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
