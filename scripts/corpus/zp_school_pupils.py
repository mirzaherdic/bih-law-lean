#!/usr/bin/env python3
"""Ingests the rulebooks of Županija Posavska on pupils, school documentation and adult education (MH-3199).

  python3 scripts/corpus/zp_school_pupils.py [--only SLUG] [--dump [NUMBER]]

The acts, their issues and the pages read are in zp_school_pupils_acts.py, the notes of meta.json in
zp_school_pupils_notes.py, the edit lists in scripts/corpus/amendments/canton-posavski-<slug>.json. Source: whole issues of
Narodne novine Županije Posavske in the Government's Proton Drive share. 4/98 and 5/99 are Word 97 files, the others PDFs
with a text layer; the lines are read as in zp_school_staff.py (MH-3198). The blank forms after the acts are not read.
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
import usk_education as usk  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
import zp_school_staff as staff  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from zp_school_pupils_acts import ACTS, FIXES, ISSUES  # noqa: E402
from zp_school_pupils_notes import NOTES  # noqa: E402

ARTICLE = re.compile(r"^Članak ?([\dl]+)\.? ?$")          # 5/99 prints 'Članak l5.', 8/25 'Članak16.'
DIVISION = re.compile(r"^(?:[IVX]+\.? ?[-–]? ?[A-ZČĆŽŠĐ]{3}|DIO [A-ZČĆŽŠĐ]+|Poglavlje [IVX]+\.|Odjeljak [A-Z]\.)")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ,\-–/.()]{4,}$")
SUBDIVISION = re.compile(r"^Odjeljak ")
PARAGRAPH = re.compile(r"^\(\d+\) ")
ITEM = re.compile(r"^(?:-|[a-zčćžšđ]{1,2}\) |\d+\.\)? |\d+\) )")
SIGNATURE = re.compile(r"^(?:Bosna i Hercegovin[ae]$|Bosna i Hercegovina |Bosna i Hercegovine Federacija)")


class Breaks:
    """The lines that open a line of their own besides those zp_school_staff.pdf_lines knows."""

    def __contains__(self, text: str) -> bool:
        return bool(ARTICLE.match(text) or DIVISION.match(text))


def read_issue(slug: str, number: str) -> bytes:
    issue = ISSUES[number]
    path = ROOT / "corpus" / zp.JURISDICTION / slug / "raw" / issue["file"]
    if not path.exists():
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(issue["folder"].split("/") + [issue["name"]])))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{path}: not the file read in MH-3199")
    return raw


def act_lines(slug: str, number: str) -> tuple[list[str], list[str]]:
    """The lines of the act (base or amending) in its issue, from under its title to the signature block."""
    raw, source, hyphens = read_issue(slug, number), ACTS[slug]["issues"][number], []
    if ISSUES[number]["file"].endswith(".doc"):
        lines = [re.sub(r"^\* ", "- ", line) for line in staff.doc_lines(raw)]
        for i in [i for i, line in enumerate(lines) if line == "."][::-1]:     # 5/99: a full stop on a line of its own
            lines[i - 1:i + 1] = [lines[i - 1].rstrip(".") + "."]
    else:
        lines, hyphens = staff.pdf_lines(zps.pages_of(raw, *source["pages"]), Breaks())
    # 16/19 centres the ministry's name under the last article without a break the indent shows
    lines = [part for line in lines for part in re.sub(r"(?<=Županije Posavske) (?=Bosna i Hercegovine Federacija)", "\n", line).split("\n")]
    title = source["title"]
    starts = [i + 1 for i in range(len(lines)) if " ".join(lines[max(0, i - 6):i + 1]).endswith(title)
              and (lines[i] in title or re.search(r"(?:PRAVILNIK|Pravilnik) " + re.escape(title) + "$", lines[i]))]
    if len(starts) != 1:
        raise SystemExit(f"{slug} {number}: the act's title found {len(starts)} times")
    start = starts[0]
    end = next((i for i in range(start, len(lines)) if SIGNATURE.match(lines[i])), None)
    if end is None:
        raise SystemExit(f"{slug} {number}: no signature block")
    body = lines[start:end]
    if number == "5/99":   # the file types 'đ' as '/' and 'Đ' as '\'; the acts print no slash between letters
        body = [re.sub(r"(?<=[^\W\d_])/(?=[^\W\d_])", "đ", line).replace("\\", "Đ") for line in body]
    body = fixed((slug, number), body)
    if "annex" in source:    # text printed after the signature, from the line `first` to the line before `last`
        first, last = (next(i for i in range(end, len(lines)) if lines[i].startswith(s)) for s in source["annex"])
        body += ["Prilog", *fixed((slug, number, "annex"), lines[first:last])]
    text = "\n".join(body)
    return body, sorted({h for h in hyphens if h in text})


def fixed(key, lines: list[str]) -> list[str]:
    """("join", a): the (first) line starting with a continues the line above. ("split", a, b): 'a b' is two lines.
    ("open", a, b, …): a new line starts before each of a, b, …, in the order of the text."""
    for kind, a, *rest in FIXES.get(key, []):
        if kind == "join":
            found = [i for i, line in enumerate(lines) if line.startswith(a)]
            if not found or not found[0]:
                raise SystemExit(f"{key}: {a!r} found {len(found)} times")
            i = found[0]
            lines[i - 1:i + 1] = [zp.join(lines[i - 1], lines[i], [])]
        elif kind == "open":
            text, at = "\n".join(lines), 0
            for start in (a, *rest):
                if (at := text.find(" " + start, at)) < 0:
                    raise SystemExit(f"{key}: {start!r} not found in order")
                text = text[:at] + "\n" + text[at + 1:]
            lines = text.split("\n")
        else:
            found = [i for i, line in enumerate(lines) if f"{a} {rest[0]}" in line]
            if len(found) != 1:
                raise SystemExit(f"{key}: {a} {rest[0]!r} found {len(found)} times")
            k = lines[found[0]].index(f"{a} {rest[0]}") + len(a)
            lines[found[0]:found[0] + 1] = [lines[found[0]][:k], lines[found[0]][k + 1:]]
    return lines


def split_act(slug: str, lines: list[str]) -> list[dict]:
    act = ACTS[slug]
    articles: list[dict] = []
    part, section, open_title = "", "", False
    for n, line in enumerate(lines):
        if m := ARTICLE.match(line):
            articles.append({"article": f"čl. {m[1].replace('l', '1')}", **({"part": part} if part else {}),
                             **({"section": section} if section else {}), "paragraphs": []})
            open_title = False
            continue
        if line == "Prilog":
            articles.append({"article": "Prilog 1", "paragraphs": []})
            continue
        if articles and articles[-1]["article"] == "Prilog 1" and "heading" not in articles[-1]:
            articles[-1] = {"article": "Prilog 1", "heading": line, "paragraphs": []}
            continue
        if SUBDIVISION.match(line):
            section, open_title = line, False
            continue
        if open_title and CAPS.match(line) and not DIVISION.match(line):
            part += " " + line
            continue
        if DIVISION.match(line) or (CAPS.match(line) and not PARAGRAPH.match(line)):
            part, section, open_title = line, "", True
            continue
        if open_title:
            raise SystemExit(f"{slug}: {line[:80]!r}: text under a division title")
        article = articles[-1]
        paragraphs = article["paragraphs"]
        if not paragraphs and "heading" not in article and re.match(r"^\(.*\)$", line) and not PARAGRAPH.match(line):
            del article["paragraphs"]
            article["heading"] = line
            article["paragraphs"] = paragraphs
        elif paragraphs and ITEM.match(line) and article["article"] != "Prilog 1":
            paragraphs[-1] += "\n" + line
        elif PARAGRAPH.match(line) or not paragraphs or not PARAGRAPH.match(paragraphs[0]):
            paragraphs.append(line)
        elif line in act.get("unnumbered", []):
            paragraphs.append(line)
        else:
            raise SystemExit(f"{slug} {article['article']}: a line of no known shape: {line[:90]!r}")
    return articles


def sequence(articles: list[dict], skipped: list[int]) -> list[str]:
    numbers = [int(a["article"].split()[1]) for a in articles if a["article"].startswith("čl.")]
    expected = [n for n in range(1, numbers[-1] + 1) if n not in skipped]
    return [] if numbers == expected else [f"articles {numbers}"]


def build(slug: str, dump: str | None) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / zp.JURISDICTION / slug
    first, *amending = act["issues"]
    if dump and dump not in ("base", "final"):
        if dump in act["issues"]:
            print("\n".join(act_lines(slug, dump)[0]))
        return
    lines, hyphens = act_lines(slug, first)
    articles = split_act(slug, lines)
    if problems := sequence(articles, act.get("skipped", [])) + [a["article"] for a in articles if not a["paragraphs"]]:
        raise SystemExit(f"{slug}: {problems}")
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles")
    edits_file = HERE / "amendments" / f"{zp.JURISDICTION}-{slug}.json"
    log: list[str] = []
    if edits_file.exists() and dump != "base":
        edits = json.loads(edits_file.read_text(encoding="utf8"))
        usk.check_inserted(edits, {n: " ".join(" ".join(act_lines(slug, n)[0]).split()) for n in amending})
        log = amend.apply(articles, edits)
    if dump:
        for a in articles:
            print("##", a["article"], "|", a.get("part", ""), "|", a.get("section", ""), "|", a.get("heading", ""))
            for n, p in enumerate(a["paragraphs"], 1):
                print(f"[{n}] {p}")
        return
    issue = ISSUES[first]
    meta = {
        "title": act["title"],
        "jurisdiction": zp.JURISDICTION,
        "rank": "bylaw",
        "gazette": f"{zp.GAZETTE_NAME} " + ", ".join(act["issues"]),
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "published": {"issue": first, "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_files": {n: {k: ISSUES[n][k] for k in ("folder", "name", "sha256")} for n in act["issues"]},
        "notes": NOTES[slug] + ([f"Hyphens at line ends were kept (compounds): {', '.join(hyphens)}."] if hyphens else [])
        + ([f"Edits applied: {len(log)}."] if log else []),
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", nargs="?", const="final",
                        help="print the act ('base': before the amendments), or the amending act in issue NUMBER; write nothing")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only in (None, slug):
            build(slug, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
