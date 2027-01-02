#!/usr/bin/env python3
"""Ingests the ŽZH bylaws on social protection and on veterans' supplementary rights (MH-3309).

  python3 scripts/corpus/zzh_social_bylaws.py [--issues DIR] [--only SLUG]

Whole issues of Narodne novine Županije Zapadnohercegovačke from the Assembly's archive, open to guests when older than 365 days
(corpus/SOURCES.md), checked by SHA-256 and kept in raw/. `assemble` builds the articles from the rows of zzh_gazette.rows: a line set
in from its column's edge by a first-line indent starts a paragraph, a label an item, every other line goes on. The decision on the base
(8/08) has points in Roman numerals ('I.'), written as articles 'čl. I'; amend.py applies its seven amendments, and every text an edit
inserts is looked for in the pages of the act it names. The acts and their notes are in zzh_social_bylaws_notes.py.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import zzh_gazette  # noqa: E402
import zzh_social_protection as archive  # noqa: E402
import zzh_social_reader as reader  # noqa: E402
from zzh_social_bylaws_notes import ACTS, GAZETTE, ISSUES  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
ARTICLE = re.compile(r"^Članak (\d+)\s*\.?$")
POINT = re.compile(r"^([IVX]+)\.$")
LABEL = re.compile(r"^(?:[a-zčćđšž]\)|\d{1,2}\)|\d{1,2}(?:\.\d)?\.|-)\s*\S")
NUMBERED = re.compile(r"^\((\d{1,2})\)\s*(?=\S)")
PART = re.compile(r"^(?:[IVX]+\. |POGLAVLJE )")
LEVELS = (re.compile(r"^\d\. "), re.compile(r"^[a-c]\) "))
# words whose hyphen at a line end is their own, not a division
KEPT = re.compile(r"(?i)\b(siječanj|veljača|travanj|srpanj|listopad|urbanističko|braniteljsko|socio|spoznajno|matematičko|društveno|kognitivno|likovno)-$")
# titles over an article that the gazette prints light
LIGHT = re.compile(r"a\) Zajednički uvjeti prostora|(Posebni u|U)vjeti (prostora|opreme|prostora i opreme|stručnih( i drugih)? radnika)|Stručni radnici|"
                   r"Dnevni centar za psihički bolesne odrasle osobe|Uvjeti opreme doma za (starije i nemoćne|psihički bolesne odrasle) osobe|"
                   r"Posebni uvjeti (prostora|opreme) za smještaj (psihički bolesnih odraslih osoba|osoba oboljelih od Alzheimerove demencije i drugih demencija)")
CENTRE = re.compile(r"[a-c]\) (Centar za|Dnevni centar)")
FORM_TAILS = ("RATA", "VOJNIH INVALIDA", "Službe za zapošljavanje")
_rows: dict[str, list] = {}


def join(line: str, text: str) -> str:
    return line + text if KEPT.search(line) or line.endswith("/") else reader.join(line, text, [])


def rows(number: str, folder: Path, given: "Path | None") -> list:
    n, yy = number.split("/")
    path = folder / "raw" / f"zzh-20{yy}-{n}.pdf"
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes((given / path.name).read_bytes() if given else archive.archive("20" + yy, n))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != ISSUES[number][1]:
        raise SystemExit(f"{path}: not the file read in MH-3309 (SHA-256)")
    if number not in _rows:
        _rows[number] = zzh_gazette.rows(raw)
    return _rows[number]


def start(r) -> float:
    return r.label_x if r.label else r.x0


def ordered(all_rows: list, pages: range) -> tuple[list, set]:
    """The rows of these pages column by column, and the pages set in one column across."""
    chosen = [r for r in all_rows if r.page in pages]
    wide = {r.page for r in chosen if r.x0 < 130 and r.x1 > 340 and not r.bold}
    return sorted(chosen, key=lambda r: (r.page, r.page not in wide and r.x0 > 290, -round(r.y), r.x0)), wide


def cut(chosen: list, title: str) -> list:
    """From the title (its bold rows run together) to the signature."""
    for i, r in enumerate(chosen):
        run = "".join(x.text for x in chosen[i:i + 9] if x.bold)
        if r.bold and archive.squeeze(run).lower().startswith(archive.squeeze(title).lower()[:60]):
            j = next(k for k in range(i, len(chosen)) if chosen[k].text.startswith("Bosna i Hercegovina"))
            k = next(k for k in range(i, j) if ARTICLE.match(chosen[k].text) or PART.match(chosen[k].text) or POINT.match(chosen[k].text))
            return chosen[k:j]
    raise SystemExit(f"title not found: {title}")


def assemble(act_rows: list, wide: set, inline: tuple = ()) -> list[dict]:
    """`inline` names bold lines that are text of the article they stand in, not titles over the next one."""
    articles: list[dict] = []
    part, section, state = "", ["", "", ""], "start"
    titles: list[str] = []
    light = {}   # row -> the whole title it begins, or '' for its further lines
    for i, r in enumerate(act_rows):
        for n in (1, 2, 3) if ARTICLE.match(r.text) else ():
            before = act_rows[max(i - n, 0):i]
            whole = " ".join(" ".join(x.full.split()) for x in before)
            if not any(x.bold for x in before) and LIGHT.fullmatch(whole):
                light.update({i - n + k: "" if k else whole for k in range(n)})
    for i, r in enumerate(act_rows):
        text = light.get(i, " ".join(r.full.split()))
        if not text:
            continue
        m = ARTICLE.match(text) or POINT.match(text) if r.bold else None
        if m:
            for t in titles:
                level = next((n for n, p in enumerate(LEVELS) if p.match(t)), 2)
                if PART.match(t):
                    part, section = t, ["", "", ""]
                else:
                    section[level:] = [t] + [""] * (2 - level)
            titles = []
            a = {"article": f"čl. {m[1]}", "part": part, "section": " / ".join(x for x in section if x)}
            articles.append({k: v for k, v in a.items() if v} | {"lines": []})
            state = "heading"
            continue
        bare_title = i in light
        if (r.bold and not (inline and text.startswith(inline))) or bare_title:
            if state == "heading" and text.startswith("(") or state == "heading+":
                articles[-1]["heading"] = join(articles[-1]["heading"], text) if state == "heading+" else text
                state = "text" if text.endswith(")") else "heading+"
            elif state == "title" and not PART.match(text) and not any(p.match(text) for p in LEVELS) and not bare_title \
                    and continues(titles[-1], text):
                titles[-1] = titles[-1][:-1] + text if re.search(r"\w-$", titles[-1]) else f"{titles[-1]} {text}"
            else:
                titles.append(text)
                state = "title"
            continue
        if titles and state == "title":
            raise SystemExit(f"title over no article: {titles}")
        state = "text"
        lines = articles[-1]["lines"]
        if r.bold or inline and text.startswith(inline):   # a run-in title: a line of its own
            lines[-1] += "\n" + text if LABEL.match(text) else " " + text
            continue
        if not lines and "heading" not in articles[-1] and CENTRE.match(text):
            articles[-1]["heading"] = text
            continue
        edge = (311 if r.page % 2 else 297) if r.page not in wide and r.x0 > 290 else (70 if r.page % 2 else 56)
        offset = start(r) - edge
        label, number = LABEL.match(text), NUMBERED.match(text)
        if number:
            text = NUMBERED.sub(rf"({number[1]}) ", text)
        if not lines or number and offset > 9 or 9 < offset < 19 and not label:
            lines.append(text)
        elif label and (offset > 9 or re.match(r"[a-zčćđšž]\)", text)):
            lines[-1] += "\n" + text
        else:
            lines[-1] = join(lines[-1], text)
    for a in articles:
        a["paragraphs"] = a.pop("lines")
    return articles


def form(all_rows: list, name: str, heading: str, pages: tuple) -> dict:
    """A printed form: one paragraph per line, a line that goes on joined to the one before it; its own number is left out."""
    lines, previous = [], None
    for r in sorted((r for r in all_rows if r.page in pages), key=lambda r: (r.page, -round(r.y), r.x0)):
        text = re.sub(r"_{3,}", "___", " ".join(r.full.split()))
        text = re.sub(r"^(\d\.)(?=\w)", r"\1 ", re.sub(r"\s*Obrazac (br\.\s?)?\d\.?$", "", text))
        if not text:
            continue
        goes_on = previous is not None and (text.startswith(FORM_TAILS) or re.match(r"[a-zčćđšž]+[ ;,]", text) and re.search(r"[\w,]$", lines[-1])
                                                 and previous.x1 > 400)
        if goes_on:
            lines[-1] += " " + text
        else:
            lines.append(text)
        previous = r
    return {"article": name, "heading": heading, "paragraphs": lines}


def annex(all_rows: list, path: Path) -> list[dict]:
    """Annex tables copied by hand, a cell a part between " | "; every letter and figure of them is counted against the gazette's pages."""
    entries = []
    for block in re.split(r"(?m)^# ", path.read_text(encoding="utf8"))[1:]:
        head, *paragraphs = block.strip().split("\n\n")
        name, pages, heading = head.split(" @ ")
        entries.append({"article": name, "pages": range(int(pages.split("-")[0]), int(pages.split("-")[1]) + 1), "heading": heading, "paragraphs": paragraphs})
    first = next(i for i, r in enumerate(all_rows) if archive.squeeze(r.full).startswith(archive.squeeze(entries[0]["heading"])[:20]))
    printed = [r for r in all_rows[first:] if r.page <= entries[-1]["pages"][-1]]
    letters = [Counter(re.sub(r"[\s|\-]", "", "".join(t))) for t in
               ((r.full for r in printed), (e["heading"] + "".join(e["paragraphs"]) for e in entries))]
    if letters[0] != letters[1]:
        raise SystemExit(f"{path.name}: missing {letters[0] - letters[1]}, added {letters[1] - letters[0]}")
    return [{k: v for k, v in e.items() if k != "pages"} for e in entries]


def continues(title: str, text: str) -> bool:
    """A title set in more than one line: capitals go on in capitals, small letters in small letters."""
    title = LEVELS[1].sub("", LEVELS[0].sub("", title))
    return (title.isupper() and text.isupper()) or text[0].islower()


def check_edits(edits: list[dict], printed: dict[str, str]) -> None:
    for e in edits:
        for piece in (e.get("text"), *e.get("paragraphs", []), e.get("new")):
            if piece and piece != "(brisano)" and archive.squeeze(piece) not in printed[e["by"].split()[0]]:
                raise SystemExit(f"{e['by']}: not on the page: {piece}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--issues", type=Path, help="folder with the issues already downloaded (zzh-YYYY-N.pdf)")
    parser.add_argument("--only", help="build this act only")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        if args.only and slug != args.only:
            continue
        folder = ROOT / "corpus" / JURISDICTION / slug
        folder.mkdir(parents=True, exist_ok=True)
        base = act["issues"][0]
        chosen, wide = ordered(rows(base, folder, args.issues), act["pages"])
        articles = assemble(cut(chosen, act["cut"]), wide, act.get("inline", ()))
        names = [a["article"][4:] for a in articles]
        expected = ["I", "II", "III", "IV", "V", "VI", "VII"] if act.get("roman") else [str(n) for n in range(1, act["count"] + 1)]
        if names != expected:
            raise SystemExit(f"{slug}: articles {names}")
        articles += [form(rows(base, folder, args.issues), *f) for f in act.get("forms", ())]
        if "annex" in act:
            articles += annex(rows(base, folder, args.issues), HERE / "transcribed" / act["annex"])
        log = []
        if len(act["issues"]) > 1:
            edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
            check_edits(edits, {n: archive.squeeze("".join(r.full for r in rows(n, folder, args.issues))) for n in act["issues"]})
            log = amend.apply(articles, edits)
        meta = {
            "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{GAZETTE} " + ", ".join(act["issues"]),
            "source_urls": [archive.ARCHIVE], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": len(names),
            "published": {"issue": base, "date": ISSUES[base][0], "source": "the issue's masthead"},
            "source_files": {n: {"date": ISSUES[n][0], "sha256": ISSUES[n][1]} for n in act["issues"]},
            **({"paragraphs_by_position": True} if act.get("by_position") else {}),
            "notes": act["notes"] + ([f"Edits applied: {'; '.join(log)}."] if log else []),
        }
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
