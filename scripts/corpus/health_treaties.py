#!/usr/bin/env python3
"""Ingests the health treaties that BiH ratified (MH-3088).

  python3 scripts/corpus/health_treaties.py [--offline] [--only SLUG]

The Convention on Human Rights and Biomedicine with its protocol on biomedical research (Službeni glasnik BiH – Međunarodni ugovori 11/07),
its protocol against cloning (2/15), the MEDICRIME Convention (12/20), the WHO Framework Convention on Tobacco Control (4/09) and its
protocol on illicit trade (10/26), all from the free PDFs of whole issues, Bosnian edition; and the Protocol on Water and Health, whose issue
(7/10) is not free, from a Bosnian text on the site of the Aarhus Centre in Sarajevo. MH-3320 added the International Health Regulations (2005)
from 8/09, whose annexes the gazette prints as images: they are read from a transcription (`annexes`, a file of transcribed/).

Lines are read by their place on the page and by font: "Član N." opens an article, a title over an article is its `part`, a number opens
a paragraph, points go on lines of their own in it. `lead` is the distance between two lines of one paragraph where a wider one shows a new
paragraph; without it an indented line does. FIXES must each be found exactly the given number of times; each text in BREAKS opens a paragraph the layout does not show.
`as_printed` names articles whose paragraph numbers the gazette itself prints out of order; `smallest` drops the footnotes (their text is in FIXES). Entries: "odluka" (the
ratification decision), "preambula", the articles, "Dodatak" (the appendix of the research protocol).
--offline uses the originals in raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from health_treaties_data import ACTS, BREAKS, FIXES  # noqa: E402
from recognition_treaties import FURNITURE, LETTERS, YU, closed, joined  # noqa: E402

ROOT = HERE.parents[1]
INDENT = 12
HEAD = re.compile(r"^Član (\d+)\.(?: ?- ?(\S.*))?$")
MONTHS = "januar|februar|mart|april|maj|jun|jul|august|septemb|oktob|novemb|decemb"
TITLED = re.compile(r"^Član (\d+)\. ?([^\W\d].*)$")          # in bold only: the title right after the number
NUMBER = re.compile(rf"^\d{{1,2}}\. ?(?!{MONTHS})(?=[^\W\d]|\(|\"|„|“)")
POINT = re.compile(r"^(\([a-zčćšđž]{1,5}\)|[a-zčćšđž]\)|[ivx]+\)|[a-zčćšđž]\. |[ivx]+\. ?|[-–•] )")
ROMAN = re.compile(r"^[ivx]+ ")           # MEDICRIME: "i dijagnoze", "ii …", set deeper than the letters


class Line:
    def __init__(self, text: str, gap: float, y: float, bold: bool):
        self.text, self.gap, self.y, self.bold = text, gap, y, bold


def read_lines(raw: bytes, act: dict) -> list[Line]:
    """The decoded lines from `start` (or, with `also`, a later line of the decision) to `stop`, running heads and page numbers dropped."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    out: list[Line] = []
    first, last = act["pages"]
    for page in reader.pages[first - 1:last]:
        pieces = interpreter.page(page)
        for piece in pieces:
            piece.text = piece.text.translate(YU if act.get("yu") else LETTERS)
        lines = [ln for ln in pdf_text.to_lines(pieces, 0.08 if act.get("yu") else pdf_text.SPACE_GAP)
                 if not FURNITURE.search(ln.text) and not re.fullmatch(r"\d+", ln.text.strip())
                 and ln.size >= act.get("smallest", 0)]
        columns = yu_font.columns(lines)
        for ln in lines:
            text = re.sub(r"\s+", " ", ln.text).strip()
            if text:
                out.append(Line(text, yu_font.gaps(ln, columns)[0], ln.y, "Bold" in ln.font_start))
    start = next(i for i, ln in enumerate(out) if ln.text.startswith(act["start"]) and any(act.get("consent", "") in x.text for x in out[i:i + 6]))
    stop = next((i for i in range(start + 1, len(out)) if re.match(act["stop"], out[i].text)), len(out))
    return out[start:stop]


def decision(lines: list[Line], act: dict) -> tuple[dict, list[Line]]:
    """The ratification decision, and the lines of the treaty that its čl. 2 quotes."""
    says = next(i for i, ln in enumerate(lines) if ln.text.endswith(("glasi:", "glase:")))
    after = max(i for i, ln in enumerate(lines) if ln.text == "Član 3.")
    tail = [i for i in range(after, len(lines)) if HEAD.match(lines[i].text)] + [len(lines)]
    head = [ln.text for ln in lines[:says + 1]]
    one, two = head.index("Član 1."), head.index("Član 2.")
    title = head.index("ODLUKU")
    paragraphs = [joined(head[:title]), " ".join(head[title:one]), "Član 1.\n" + joined(head[one + 1:two]), "Član 2.\n" + joined(head[two + 1:]),
                  *(lines[i].text + "\n" + joined([ln.text for ln in lines[i + 1:j]]) for i, j in zip(tail, tail[1:]))]
    return {"article": "odluka", "heading": act["decision"], "paragraphs": paragraphs}, lines[says + 1:after]


def paragraphs(lines: list[Line], act: dict) -> list[str]:
    parts: list[list[str]] = []        # [kind, line, line …]
    lead, before = act.get("lead"), None
    for ln in lines:
        kind = None
        step = before.y - ln.y if before else 0
        fresh = not parts or (step > lead + 0.55 if lead and step > 0 else
                              closed(parts[-1][-1], ln.text) and (ln.gap >= INDENT or act.get("flush", False)))
        fresh = fresh or (act.get("hung") and parts[-1][0] == "text" and before.gap < 3 and ln.gap >= INDENT and closed(parts[-1][-1], ln.text))
        margin = ln.gap < 3 if act.get("hung") else True
        if NUMBER.match(ln.text) and margin and (fresh or act.get("hung")) and (ln.gap < 3 or not act.get("hung")):
            kind = "number"
        elif (POINT.match(ln.text) or (act.get("romans") and ln.gap > 35 and ROMAN.match(ln.text))) and (fresh or act.get("hung") or ln.gap >= INDENT) \
                and closed_item(parts[-1][-1] if parts else ""):
            kind = "point"
        elif fresh:
            kind = "text"
        if kind:
            parts.append([kind, ln.text])
        else:
            parts[-1].append(ln.text)
        before = ln
    out: list[str] = []
    numbered = False
    for kind, *text in parts:
        line = joined(text)
        if out and (kind == "point" or (kind == "text" and (numbered or line[:1].islower()))):
            out[-1] += "\n" + line
        else:
            out.append(line)
            numbered = kind == "number"
    return out


def closed_item(before: str) -> bool:
    """Whether a list item may follow the line before (else a letter at a line's start belongs to the sentence: "stav 1. tačka\\na. …")."""
    return not before or bool(re.search(r"([:;,.–)]|\b(i|ili|te|i/ili))$", before))


def articles(lines: list[Line], act: dict) -> list[dict]:
    out: list[dict] = [{"article": "preambula", "lines": []}]
    part: list[str] = []
    above: list[str] = []      # the part a chapter ("Poglavlje I.") stands in
    for ln in lines:
        entry = out[-1]
        if head := HEAD.match(ln.text) or ((ln.bold or act.get("titled")) and TITLED.match(ln.text)):
            out.append({"article": f"čl. {head[1]}", "part": " / ".join(joined(x) for x in (above, part) if x) or None, "title": [head[2]] if head[2] else [], "lines": [], "open": True})
        elif re.match(act["part"], ln.text) and (ln.bold or act.get("plain_parts")):
            if "chapter" in act:
                above = (above or part) if re.match(act["chapter"], ln.text) else []
            part, entry["open"] = [ln.text], "part"
        elif entry.get("open") == "part" and (ln.bold or (act.get("plain_parts") and ln.text.isupper())):
            part.append(ln.text)
        elif entry.get("open") is True and (ln.bold or (act.get("plain_titles") and not entry["title"]) or
                                             (act.get("indent") and entry["title"] and ln.gap > 3 and abs(ln.gap - act["indent"]) > 1)):
            entry["title"].append(ln.text)
        else:
            entry["open"] = False
            entry["lines"].append(ln)
    result = []
    for e in out:
        entry = {"article": e["article"]}
        if e.get("part"):
            entry["part"] = e["part"]
        if e.get("title"):
            entry["heading"] = joined(e["title"])
        result.append(entry | {"paragraphs": paragraphs(e["lines"], act) if e["lines"] else []})
    return result


def appendix(lines: list[Line], act: dict) -> dict:
    """The appendix, a list under titles: its title is the heading, a title in it stands on a line of its own over its items."""
    head = next(i for i, ln in enumerate(lines) if not ln.bold)
    entry = {"article": "Dodatak", "heading": joined([ln.text for ln in lines[:head]]), "paragraphs": []}
    block: list[Line] = []
    for ln in [*lines[head:], None]:
        if ln is None or ln.bold:
            if block:
                text = paragraphs(block, act)
                if entry["paragraphs"] and entry["paragraphs"][-1] in act["groups"]:
                    text[0] = entry["paragraphs"].pop() + "\n" + text[0]
                entry["paragraphs"] += text
                block = []
            if ln:
                entry["paragraphs"].append(ln.text)
        else:
            block.append(ln)
    return entry


def annexes(name: str) -> list[dict]:
    """The annexes from a transcription: "## name | title" opens one, an empty line a paragraph, a new line a line in it."""
    out: list[dict] = []
    fresh = True
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        if line.startswith("## "):
            article, _, title = line[3:].partition(" | ")
            out.append({"article": article} | ({"heading": title} if title else {}) | {"paragraphs": []})
            fresh = True
        elif not line:
            fresh = True
        elif out and not line.startswith("=== str."):
            if fresh:
                out[-1]["paragraphs"].append(line)
            else:
                out[-1]["paragraphs"][-1] += "\n" + line
            fresh = False
    return out


def build(slug: str, offline: bool) -> list[str]:
    act, folder, problems = ACTS[slug], ROOT / "corpus" / "state" / slug, []
    original = folder / "raw" / act["file"]
    if not offline:
        original.parent.mkdir(parents=True, exist_ok=True)
        original.write_bytes(fetch_act.download(act["url"])[0])
    lines = read_lines(original.read_bytes(), act)
    entries = []
    if "decision" in act:
        first, lines = decision(lines, act)
        entries.append(first)
    begin = next(i for i, ln in enumerate(lines) if ln.text.startswith(act["preamble"]) and i >= act.get("skip", 0))
    end = next(i for i, ln in enumerate(lines) if i > begin and ln.text.startswith(act["closing"])) if "closing" in act else len(lines)
    for ln in lines[begin:end]:
        ln.text = act.get("lines", {}).get(ln.text, ln.text)      # a line read as another one: an article printed with the number of the next
    entries += [e for e in articles(lines[begin:end], act) if e["paragraphs"] or e["article"] != "preambula" or not act.get("no_preamble")]
    if "appendix" in act:
        entries.append(appendix(lines[next(i for i, ln in enumerate(lines) if ln.text.startswith(act["appendix"])):], act))
    if "annexes" in act:
        entries += annexes(act["annexes"])
    text = "".join(json.dumps(e, ensure_ascii=False) + "\n" for e in entries)
    for old, new, times in FIXES[slug]:
        old, new = (json.dumps(x, ensure_ascii=False)[1:-1] for x in (old, new))
        if text.count(old) != times:
            problems.append(f"{slug}: {old!r} found {text.count(old)} times, not {times}")
        text = text.replace(old, new)
    entries = [json.loads(line) for line in text.splitlines()]
    for start in BREAKS.get(slug, ()):
        hits = [(e, i) for e in entries for i, p in enumerate(e["paragraphs"]) if re.search(r"\s" + re.escape(start), p)]
        if len(hits) != 1:
            problems.append(f"{slug}: {start!r} opens {len(hits)} paragraphs, not 1")
            continue
        entry, at = hits[0]
        entry["paragraphs"][at:at + 1] = [x.rstrip() for x in re.split(r"\s(?=" + re.escape(start) + ")", entry["paragraphs"][at], maxsplit=1)]
    text = "".join(json.dumps(e, ensure_ascii=False) + "\n" for e in entries)
    numbers = [int(e["article"][4:]) for e in entries if e["article"].startswith("čl. ")]
    if numbers != list(range(1, act["articles"] + 1)):
        problems.append(f"{slug}: articles {numbers}, not 1 to {act['articles']}")
    problems += [f"{slug} {e['article']}: no text" for e in entries if not e["paragraphs"]]
    problems += [f"{slug} {e['article']}: no title" for e in entries if e["article"].startswith("čl. ") and not e.get("heading") and not act.get("untitled")]
    for e in entries:
        order = [int(m[1]) for p in e["paragraphs"] if (m := re.match(r"(\d+)\.", p))]
        if order and order != act.get("as_printed", {}).get(e["article"], list(range(1, len(order) + 1))):
            problems.append(f"{slug} {e['article']}: paragraphs {order}")
    meta_file = folder / "meta.json"
    old_meta = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": "law", "gazette": act["gazette"], "source_urls": [act["url"]],
            "fetched_at": old_meta.get("fetched_at", now) if offline else now, "consolidated": False, "articles": len(numbers),
            "published": act["published"], "notes": act["notes"]}
    meta |= {k: v for k, v in old_meta.items() if k not in meta}      # what a later issue added by hand
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text(text, encoding="utf8")
    print(f"corpus/state/{slug}: {len(entries)} entries, {len(numbers)} articles, {len(problems)} problems")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", metavar="SLUG", choices=ACTS, help="one treaty")
    args = parser.parse_args()
    problems = [p for slug in ([args.only] if args.only else ACTS) for p in build(slug, args.offline)]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
