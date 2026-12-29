#!/usr/bin/env python3
"""Ingests the treaties on the recognition of qualifications that BiH ratified (MH-3007).

  python3 scripts/corpus/recognition_treaties.py [--offline] [--dump SLUG]

Six treaties from the free PDFs of whole issues of Službeni glasnik BiH – Međunarodni ugovori: the Lisbon Convention (16/03, printed once,
in Cyrillic), the Global Convention (2/25), the Western Balkans agreements on higher education qualifications (1/24) and on access to
higher education (6/25), and the two CEFTA agreements on professional qualifications (1/24, 6/24); of the last five the Bosnian edition.

The 2003 issue is set in the old YU fonts (`Times-C` draws Cyrillic on the same code points); the later issues have a text layer
that gives č, ž and đ as other letters (LETTERS). Lines are read by their place on the page: "Član N." opens an article, centred lines after it are its
title, a line in capitals over an article is the title of a chapter (`part`), and a marked or indented line opens a paragraph.
Text under a numbered paragraph without a number of its own stays in that paragraph, after a newline. FIXES must each be found exactly the
given number of times. Tables of the annexes are set in smaller type: TABLES holds their rows, and the build fails unless the words are
those of the page. Entries: "odluka" (the ratification decision), "preambula", the articles, and each annex whole ("Aneks I", its own
articles as paragraphs that open with "Član N. title"). Footnotes on Kosovo, closing formulas and signatures are left out; meta.json says so.
--offline uses the originals in raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from recognition_treaties_data import ACTS, DENTAL, FIXES, SPECIALITIES, TABLES  # noqa: E402

ROOT = HERE.parents[1]
YU = str.maketrans({c: t for c, t in yu_font.SIMPLE.items() if c not in "wqx"})
LETTERS = str.maketrans({"ĉ": "č", "Ĉ": "Č", "ţ": "ž", "Ţ": "Ž", "Ċ": "đ", "Ď": "đ"})
FURNITURE = re.compile(r"GLASNIK ?BiH|ГЛАСНИК ?БиХ")
HEAD = re.compile(r"^(?:Član|Члан) ?((?:[IVX]+(?:\. ?\d+)?)|\d+)\.?$")
INLINE_HEAD = re.compile(r"^Član (\d+)\. (\S.*)$")
NUMBERED = re.compile(r"^(\d{1,2}[a-z]? ?\.(?= ?[^\W\d])|\([IVX]+\) |\(\d+\) )")
POINT = re.compile(r"^(\([a-zčćšđž]\) ?|[a-zа-ш]\) ?|[-–] |[A-CАБ]\. |[a-d]\. |1\. Biohemija)")
SECTION = re.compile(r"^(ODJELJAK|POGLAVLJE|[IVX]+ POGLAVLJE|Одјељак|Одјелјак) ?")
ANNEX = re.compile(r"^ANEKS ([IVX]+)$")
MARK = re.compile(rf" ?\*? ?{pdf_text.MARK_OPEN}\d+{pdf_text.MARK_CLOSE} ?(?=,)")      # the number of the only footnote, after "Kosova"
FOOTNOTE = re.compile(rf"^{pdf_text.MARK_OPEN}?1{pdf_text.MARK_CLOSE}? ?\*?Ova oznaka")


class Line:
    def __init__(self, text: str, gap: float, right: float, small: bool):
        self.text, self.gap, self.small = text, gap, small
        self.centred = yu_font.is_centred(gap, right)


def read_lines(raw: bytes, act: dict) -> list[Line]:
    """The lines of the treaty and its decision, decoded, each with its place in its column; running heads and footnotes dropped."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    out: list[Line] = []
    first, last = act["pages"]
    for page in reader.pages[first - 1:last]:
        pieces = interpreter.page(page)
        for piece in pieces:
            if not act.get("yu"):
                piece.text = piece.text.translate(LETTERS)
            elif "Times-C" in piece.font:
                piece.text = yu_font.decode_cyrillic(piece.text)
            else:
                piece.text = piece.text.translate(YU)
        lines = [ln for ln in pdf_text.to_lines(pieces, 0.08 if act.get("yu") else pdf_text.SPACE_GAP) if not FURNITURE.search(ln.text)]
        columns = yu_font.columns(lines)
        note = False
        for ln in lines:
            text = MARK.sub("", re.sub(r"\s+", " ", ln.text).strip())
            small = ln.size < 8 and not act.get("yu")
            note = small and (note or bool(FOOTNOTE.match(text)))
            if text and not note:
                out.append(Line(text, *yu_font.gaps(ln, columns), small))
    start = next(i for i, ln in enumerate(out) if ln.text.startswith(act["start"]) and any(act["consent"] in x.text for x in out[i:i + 12]))
    stop = next(i for i in range(start + 1, len(out)) if out[i].text.startswith(act["stop"]))
    return out[start:stop]


def joined(lines: list[str]) -> str:
    text = lines[0]
    for line in lines[1:]:
        text = pdf_text.join(text, line)
    return text


def decision(lines: list[Line], act: dict) -> tuple[dict, list[Line]]:
    """The ratification decision, and the lines of the treaty that its čl. 2 quotes."""
    glasi = next(i for i, ln in enumerate(lines) if ln.text.endswith(("glasi:", "гласи:")))
    after = next(i for i in range(len(lines) - 1, 0, -1) if re.fullmatch(r"(Član|Члан) 3\.", lines[i].text))
    end = next(i for i in range(after, len(lines)) if re.match(r"(Broj|Број) 01-", lines[i].text))
    head = [ln.text for ln in lines[:glasi + 1]]
    one = next(i for i, t in enumerate(head) if re.fullmatch(r"(Član|Члан) ?1\.", t))
    two = next(i for i, t in enumerate(head) if re.fullmatch(r"(Član|Члан) 2\.", t))
    title = next(i for i, t in enumerate(head) if t in ("ODLUKU", "ОДЛУКУ"))
    word = head[two].split()[0]
    paragraphs = [joined(head[:title]), " ".join(head[title:one]), f"{word} 1.\n" + joined(head[one + 1:two]),
                  f"{word} 2.\n" + joined(head[two + 1:])]
    tail: list[list[str]] = []
    for ln in lines[after:end]:
        if HEAD.match(ln.text):
            tail.append([ln.text])
        else:
            tail[-1].append(ln.text)
    paragraphs += [t[0] + "\n" + joined(t[1:]) for t in tail]
    return {"article": "odluka", "heading": act["decision"], "paragraphs": paragraphs}, lines[glasi + 1:after]


def closed(before: str, line: str) -> bool:
    """Whether a paragraph can end with the line before: a recital ends with a comma, a line of a sentence too, but that goes on in small letters."""
    return bool(re.search(r'[.:;"“]$', before)) or (before.endswith(",") and (line[:1].isupper() or line.startswith("ovim su")))


def paragraphs(lines: list[Line], hung: bool = False, terms: str | None = None) -> list[str]:
    """Paragraphs of an article: a new one at each number, else at each indented line after a closed one; points stay in theirs.

    `hung`: the act sets its numbers and points at the margin (elsewhere a number at the margin goes on with the sentence);
    `terms`: in an article of definitions, where every indented line opens a line, the pattern of the lines that open a definition."""
    parts: list[list[str]] = []        # [kind, line, line …]
    for ln in lines:
        indented = ln.gap >= yu_font.INDENT_MIN
        kind = None
        if ln.small:
            kind = "row"
        elif (indented or hung) and POINT.match(ln.text):
            kind = "point"
        elif (indented or hung) and NUMBERED.match(ln.text):
            kind = "number"
        elif not parts or parts[-1][0] == "row" or (indented and closed(parts[-1][-1], ln.text)):
            kind = "text"
        if terms and indented and kind in (None, "text"):
            kind = "term" if not parts or re.match(terms, ln.text) else "text"
        if kind:
            parts.append([kind, ln.text])
        else:
            parts[-1].append(ln.text)
    out: list[str] = []
    numbered = False
    for kind, *text in parts:
        line = joined(text)
        if out and (kind in ("point", "row") or (kind == "text" and (numbered or terms))):
            out[-1] += "\n" + line
        else:
            out.append(line)
            numbered = kind == "number"
    return out


def articles(lines: list[Line], act: dict, annex: bool = False) -> list[dict]:
    """Every article of the lines: its number, title, chapter and paragraphs. Text before the first is the preamble."""
    out: list[dict] = [{"article": "preambula", "lines": []}]
    part, in_part = None, False
    for i, ln in enumerate(lines):
        head, inline = HEAD.match(ln.text), annex and INLINE_HEAD.match(ln.text)
        if head or inline:
            number = (head or inline)[1].replace(" ", "")
            out.append({"article": f"čl. {number}", "part": part, "title": [inline[2]] if inline else [], "lines": []})
            in_part = False
        elif not annex and (SECTION.match(ln.text) or (act.get("caps") and ln.text.isupper() and len(ln.text) > 9)) and not in_part and i > 3:
            part, in_part = ln.text, True
        elif in_part:
            part = pdf_text.join(part, ln.text)
        else:
            entry = out[-1]
            titled = "title" in entry and not entry["lines"] and not ln.small and not NUMBERED.match(ln.text) and not POINT.match(ln.text)
            if titled and inline_open(entry, ln, act, annex):
                entry["title"].append(ln.text)
            else:
                entry["lines"].append(ln)
    result = []
    for e in out:
        entry = {"article": e["article"]}
        if e.get("part"):
            entry["part"] = e["part"]
        if e.get("title"):
            entry["heading"] = joined(e["title"])
        entry["paragraphs"] = paragraphs(e["lines"], bool(act.get("yu")), act.get("terms", {}).get(e["article"])) if e["lines"] else []
        result.append(entry)
    return result


def inline_open(entry: dict, ln: Line, act: dict, annex: bool) -> bool:
    """Whether the line belongs to the article's title: the first line of a titled article, then centred or run-on lines."""
    if not act.get("titles") or (not annex and entry["article"] in act.get("untitled", ())):
        return False
    return not entry["title"] or (annex and ln.gap < yu_font.INDENT_MIN) or (ln.centred and not annex) or ln.text[:1].islower()


def table(entry: str, rows: list[Line], over: list[str], tables: dict, problems: list[str]) -> list[str]:
    """The rows of a table as TABLES has them, checked against the words on the page."""
    want = tables.pop(entry, None)
    found = Counter(w for ln in rows for w in re.findall(r"\w+", ln.text))
    found += Counter(w for title in over for w in re.findall(r"\w+", title))
    if want is None:
        problems.append(f"{entry}: table without rows in TABLES: {' / '.join(ln.text for ln in rows)}")
        return [ln.text for ln in rows]
    have = Counter(w for row in want for w in re.findall(r"\w+", row))
    if have != found:
        problems.append(f"{entry}: table differs from the page: only there {found - have}, only here {have - found}")
    return want


def specialities(rows: list[Line], problems: list[str]) -> list[str]:
    """Aneks I čl. 8 of the CEFTA agreement of 2022: two specialities side by side, each with its minimum years below its name."""
    cells: list[list[str]] = []        # per pair of specialities: the years on the left and on the right
    for ln in rows:
        if ln.text == "Naziv Naziv":
            cells.append(["", ""])
        elif m := re.findall(r"osposobljavanja: (\d+ godin[ae])", ln.text):
            if len(m) == 2:
                cells[-1] = m
            else:
                cells[-1][ln.gap > 60] = m[0]
    if len(cells) != len(SPECIALITIES):
        problems.append(f"{len(cells)} pairs of specialities, not {len(SPECIALITIES)}")
    out = [f"{name} | minimalni period osposobljavanja: {years}" for pair, both in zip(SPECIALITIES, cells) for name, years in zip(pair, both)]
    names = Counter(w for pair in SPECIALITIES for name in pair for w in re.findall(r"\w+", name))
    page = Counter(w for ln in rows for w in re.findall(r"\w+", re.sub(r"Minimalni period|osposobljavanja: \d+ godin[ae]|Naziv|^Strana ", " ", ln.text)))
    if names != page or not all(all(c) for c in cells):
        problems.append(f"specialities differ from the page: only there {page - names}, only here {names - page}")
    return out


def annexes(lines: list[Line], act: dict, slug: str, problems: list[str]) -> list[dict]:
    out: list[dict] = []
    groups: list[tuple[str, list[Line]]] = []
    for ln in lines:
        if (m := ANNEX.match(ln.text)) or (not groups and act.get("first_annex") == ln.text):
            groups.append((f"Aneks {m[1] if m else 'I'}", [] if m else [ln]))
        elif groups:
            groups[-1][1].append(ln)
    tables = dict(TABLES.get(slug, {}))
    for name, body in groups:
        first = next(i for i, ln in enumerate(body) if HEAD.match(ln.text) or INLINE_HEAD.match(ln.text))
        lead = [ln.text for ln in body[:first]]
        text = next((i for i, t in enumerate(lead) if t.startswith("Sve odredbe")), len(lead))
        entry = {"article": name, "heading": joined(lead[:text]), "paragraphs": [joined(lead[text:])] if text < len(lead) else []}
        for a in articles(body[first:], act, True)[1:]:
            entry["paragraphs"] += annex_article(a, body, name, tables, problems)
        out.append(entry)
    problems += [f"{key}: rows in TABLES not used" for key in tables]
    return out


def annex_article(a: dict, body: list[Line], name: str, tables: dict, problems: list[str]) -> list[str]:
    title = f"Član {a['article'][4:]}. {a.get('heading', '')}".strip()
    key = f"{name} {a['article']}"
    start = next(i for i, ln in enumerate(body) if (m := HEAD.match(ln.text) or INLINE_HEAD.match(ln.text)) and m[1] == a["article"][4:])
    stop = next((i for i in range(start + 1, len(body)) if HEAD.match(body[i].text) or INLINE_HEAD.match(body[i].text)), len(body))
    rows = [ln for ln in body[start:stop] if ln.small]
    text = list(a["paragraphs"])
    if rows:
        small = {ln.text for ln in rows}
        text = ["\n".join(x for x in p.split("\n") if x not in small) for p in text]
        text = [p for p in text if p]
        over = [p for p in text if p in tables.get(key, ())]      # titles over the tables of one article, in normal type
        done = specialities(rows, problems) if key == DENTAL else table(key, rows, over, tables, problems)
        text = [p for p in text if p not in over] + ["\n".join(done)]
    text[0] = title + "\n" + text[0]
    return text


def build(slug: str, offline: bool, dump: bool) -> list[str]:
    act, folder, problems = ACTS[slug], ROOT / "corpus" / "state" / slug, []
    original = folder / "raw" / act["file"]
    if not offline:
        original.parent.mkdir(parents=True, exist_ok=True)
        original.write_bytes(fetch_act.download(act["url"])[0])
    lines = read_lines(original.read_bytes(), act)
    if dump:
        for ln in lines:
            print(f"{ln.gap:6.1f} {'c' if ln.centred else ' '}{'s' if ln.small else ' '} {ln.text}")
        return []
    first, body = decision(lines, act)
    begin = next(i for i, ln in enumerate(body) if ln.text.startswith(act["preamble"]))
    end = next((i for i, ln in enumerate(body) if ln.text.startswith(act["closing"])), len(body))
    entries = [first] + articles(body[begin:end], act)
    entries += annexes(body[end:next((i for i, ln in enumerate(body) if ln.text.startswith("Ovim potvrđujem")), len(body))], act, slug, problems) if "annexes" in act else []
    text = "".join(json.dumps(e, ensure_ascii=False) + "\n" for e in entries)
    for old, new, times in FIXES[slug]:
        old, new = (json.dumps(x, ensure_ascii=False)[1:-1] for x in (old, new))
        if text.count(old) != times:
            problems.append(f"{slug}: {old!r} found {text.count(old)} times, not {times}")
        text = text.replace(old, new)
    entries = [json.loads(line) for line in text.splitlines()]
    count = sum(e["article"].startswith("čl. ") for e in entries)
    if count != act["articles"]:
        problems.append(f"{slug}: {count} articles, not {act['articles']}")
    problems += [f"{slug} {e['article']}: no text" for e in entries if not e["paragraphs"]]
    meta_file = folder / "meta.json"
    old_meta = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": "law", "gazette": act["gazette"], "source_urls": [act["url"]],
            "fetched_at": old_meta.get("fetched_at", now) if offline else now, "consolidated": False, "articles": count,
            "published": act["published"], "notes": act["notes"]}
    meta |= {k: v for k, v in old_meta.items() if k not in meta}      # what a later issue added by hand
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text(text, encoding="utf8")
    print(f"corpus/state/{slug}: {len(entries)} entries, {count} articles, {len(problems)} problems")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--dump", metavar="SLUG", help="print the lines of one treaty with their place, and write nothing")
    args = parser.parse_args()
    problems = [p for slug in ([args.dump] if args.dump else ACTS) for p in build(slug, args.offline or bool(args.dump), bool(args.dump))]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
