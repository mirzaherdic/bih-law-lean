#!/usr/bin/env python3
"""Ingests Županija Zapadnohercegovačka's pedagogical standards of schools and preschools (MH-3187).

  python3 scripts/corpus/zzh_school_standards.py [ACT …] [--offline] [--dump]     ACT: primary, secondary, preschool

Three by-laws of Narodne novine Županije Zapadnohercegovačke, as published, read from the issues' own files with a text
layer (the gazette's archive at skupstina-zzh.ba, guest login, zzh_pay_base.archive); sources, superseded versions and
amendment checks in corpus/sources/canton-zapadnohercegovacki--education.md, section "(MH-3187)". --offline reads
<folder>/raw/. The rows of zzh_gazette.rows are put in reading order (column by column, top down), then:

  * bold 'Članak N.' starts an article; bold lines opening with a Roman numeral (and the bold lines after them) are the
    chapter; italic lines (in the primary standard also three in plain type, 'sections'), and in the secondary standard the centred rows 'a) …', right before an article its section;
    bold lines right under the number the article's title; a bold line later in the body a paragraph of its own;
  * '(N)' at the first-line indent starts a paragraph, also without the indent where it goes on the numbering after a
    finished sentence; elsewhere at the edge it is a citation wrapped to a new line (listed under "cited");
  * 'a)', '1.', '-' and '1.2.' start an item, but a dash at the edge inside an unfinished sentence is a dash;
  * a line with the first-line indent starts an unnumbered paragraph (a new line, inside a numbered one), unless it is
    aligned with the hanging text of the item before it (preschool);
  * line-end hyphens: kept (all are of compounds, their first parts in HYPHENS); an unlisted one stops the run;
  * dotted leaders become ' | '; the annexes' tables give one paragraph per row, 'standard | coefficient'.
"""
import argparse
import dataclasses
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import zzh_gazette  # noqa: E402
import zzh_pay_base  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from zzh_school_standards_acts import ACTS, HYPHENS  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
CHAPTER = re.compile(r"^[IVX]+\.\s")
NUMBER = re.compile(r"^\((\d+)\)$")
NUMERIC_ITEM = re.compile(r"^(\d\.\d(?:\.\d)?\.?)\s*([^\d\s].*)$")
LEADER = re.compile(r"\s*\.{4,}\s*(?=\d)")


def column(r) -> int:
    return 0 if (r.label_x or r.x0) < 295 else 1   # the right column starts at 297 pt, a table's 'i' at 292


def ordered(rows: list) -> list:
    """Reading order: page, column, top down; the subscript of 'Ki' on its line."""
    out = [dataclasses.replace(r, y=r.y + 3.3) if r.text == "i" else r for r in rows]
    out.sort(key=lambda r: (r.page, column(r), -round(r.y), r.x0))
    merged: list = []
    for r in out:   # '--' + leader + '1' drawn over the line 'do 50 djece - kuharica' (preschool, article 11)
        m = re.match(r"^-- (\.+\d)$", r.text)
        if m:
            merged.append(r)
        elif merged and merged[-1].text.startswith("-- .") and abs(merged[-1].y - r.y) < 1:
            merged[-1] = dataclasses.replace(r, label="-", label_x=merged[-1].x0, text=f"{r.text} {merged[-1].text[3:]}")
        else:
            merged.append(r)
    return merged


def join(line: str, text: str, log: dict, where: str) -> str:
    m = re.search(r"([^\W\d_]+-)$", line)
    if m:
        word = m.group(1) + re.match(r"\w*", text).group(0)
        if m.group(1).lower() not in HYPHENS:
            log["unlisted"].append(f"{where}: {line[-40:]!r} + {text[:25]!r}")
        log["hyphens"].append(f"{where} {word}")
        return line + text
    if re.search(r"\w/$", line):
        return line + text
    return line + " " + text


def assemble(rows: list, act: dict) -> tuple[list[dict], dict]:
    edges = zzh_gazette.column_edges(rows)
    articles: list[dict] = []
    log = {k: [] for k in ("unlisted", "hyphens", "cited", "dashes", "numbers", "breaks")}
    part = section = ""
    state, previous, hang, number = "title", None, None, 0
    for i, r in enumerate(rows):
        text = " ".join(r.text.split())
        for old, new in act.get("fixes", {}).items():
            text = text.replace(old, new)
        left, _ = edges[(r.page, column(r))]
        label = r.label
        m = zzh_gazette.ARTICLE.match(text)
        if m and not r.bold:   # primary, article 37: its number is printed in plain type
            m = m if int(m.group(1)) == len(articles) + 1 and text.endswith(".") else None
        if m:
            entry = {"article": f"čl. {m.group(1)}{m.group(2)}", "part": part}
            if section:
                entry["section"] = section
            articles.append({**entry, "paragraphs": []})
            state, previous, hang, number = "heading", None, None, 0
            continue
        if r.bold and CHAPTER.match(text):
            part, section, state = text, "", "part"
            continue
        if r.bold and state == "part":
            part = join(part, text, log, "part")
            continue
        where = articles[-1]["article"] if articles else "start"
        following = next((x for x in rows[i:] if not x.italic), None)
        title = text in act.get("sections", ()) or (r.italic and following.bold) or (
            len(articles) in act.get("lettered", ()) and re.match(r"^[a-i]\)$", r.label)
            and i + 1 < len(rows) and zzh_gazette.ARTICLE.match(rows[i + 1].text))
        if title:
            full = f"{label} {text}" if label else text
            if r.italic or not r.label:
                section = join(section, full, log, where) if state == "section" else full
            else:
                section = section.split(" / ")[0] + " / " + full
            state = "section"
            continue
        a = articles[-1]
        paragraphs = a["paragraphs"]
        if r.bold and state == "heading":
            a["heading"] = join(a["heading"], text, log, where) if "heading" in a else text
            continue
        state = "body"
        if r.bold:
            full = f"{label} {text}" if label else text
            if previous is not None and previous.bold and r.x0 < left + 5:
                paragraphs[-1] = join(paragraphs[-1], full, log, where)
            else:
                paragraphs.append(full)
            previous, hang = r, None
            continue
        ended = previous is None or bool(re.search(r"[.:;,»]$", previous.text))
        after_bold = previous is not None and previous.bold
        m = NUMBER.match(label)
        if m:
            n = int(m.group(1))
            indented = 10 < r.label_x - left < 18
            if indented or (n == number + 1 and ended):
                if not indented or n != number + 1:
                    log["numbers"].append(f"{where}: {label} {text[:40]}")
                number, hang = n, None
                paragraphs.append(f"{label} {text}")
                previous = r
                continue
            log["cited"].append(f"{where}: {previous.text[-20:]} {label} {text[:30]}")
            text, label = f"{label} {text}", ""
        if label == "-" and r.label_x < left + 5 and not ended:
            log["dashes"].append(f"{where}: {previous.text[-25:]} – {text[:25]}")
            text, label = f"– {text}", ""
        if not label and (m := NUMERIC_ITEM.match(text)):
            label, text = m.group(1), m.group(2)
        text = LEADER.sub(" | ", text)
        if label:
            line = f"{label} {text}"
            if paragraphs and not after_bold:
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
            hang = r.x0 if r.x0 > left + 5 else None
        elif not paragraphs or after_bold:
            paragraphs.append(text)
            hang = None
        else:
            aligned = hang is not None and abs(r.x0 - hang) < 3
            new = text.startswith(act.get("breaks", ("\0",)))
            if new or (10 < r.x0 - left < 18 and not aligned):
                log["breaks"].append(f"{where}: {previous.text[-30:]} ‖ {text[:40]}")
                if number:
                    paragraphs[-1] += "\n" + text
                else:
                    paragraphs.append(text)
                hang = None
            else:
                head, sep, tail = paragraphs[-1].rpartition("\n")
                tail = LEADER.sub(" | ", join(tail, text, log, where))
                paragraphs[-1] = head + sep + tail
        previous = r
    return articles, log


def annex(rows: list, log: dict) -> dict:
    """'PRILOG': its title, the meaning of the coefficients, the table, the closing paragraph."""
    lines: list = []
    for r in rows:   # 'K' + 'i' + '= 0 = …' drawn apart
        if lines and lines[-1].page == r.page and column(lines[-1]) == column(r) and abs(lines[-1].y - r.y) < 1:
            before = lines[-1]
            value = re.fullmatch(r"\d\*?|Ki|K", r.text) and r.x0 - before.x1 > 2 or " | " in before.text
            glue = " | " if value and " | " not in before.text else ""
            if not glue and r.text != "i" and not before.text.endswith(("K", "|")):
                glue = " "
            lines[-1] = dataclasses.replace(before, text=before.text + glue + r.text, x1=r.x1)
        else:
            lines.append(r)
    entry = {"article": "Prilog", "heading": lines[1].text, "paragraphs": []}
    if lines[0].text != "PRILOG":
        raise SystemExit(f"annex opens with {lines[0].text!r}")
    paragraphs, table = entry["paragraphs"], False
    for r in lines[2:]:
        text = " ".join(r.text.split())
        if text.startswith("KOEFICIJENTI IZVODLJIVOSTI"):
            table = True
        if re.match(r"^\(?\d\)$", r.label):
            table = False
            paragraphs.append(f"{r.label} {text}")
            continue
        if table:
            m = re.match(r"^(.*?) (?:\| )?(\d\*?|Ki)$", text)
            if m:
                paragraphs.append(f"{m.group(1)} | {m.group(2)}")
                continue
            text = f"– {text}" if r.label == "-" else text
            head, value = paragraphs[-1].rsplit(" | ", 1)
            if head.endswith("-"):
                log["divided"].append(head.split()[-1] + text.split()[0])
                head = head[:-1] + text
            else:
                head += " " + text
            paragraphs[-1] = f"{head} | {value}"
        elif re.match(r"^Ki = \d\*? (=|odnosno)", text) and not paragraphs[-1].endswith("odnosno Ki"):
            paragraphs[-1] += "\n" + text
        elif text.startswith("Standardi utvrđeni"):
            paragraphs.append(text)
        else:
            paragraphs[-1] += " " + text
    return entry


def fetch(act: dict, offline: bool) -> bytes:
    path = ROOT / "corpus" / JURISDICTION / act["slug"] / "raw" / act["file"]
    data = path.read_bytes() if offline and path.exists() else zzh_pay_base.archive(*act["archive"])
    digest = hashlib.sha256(data).hexdigest()
    if digest != act["sha256"]:
        raise SystemExit(f"{act['file']}: SHA-256 {digest}, not {act['sha256']}: the archive's file changed")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return data


def build(name: str, offline: bool, dump: bool) -> None:
    act = ACTS[name]
    page, col = act["start"]
    rows = [r for r in ordered(zzh_gazette.rows(fetch(act, offline))) if (r.page, column(r)) >= (page, col)]
    first = next(i for i, r in enumerate(rows) if r.bold and r.text == act["title_end"]) + 1
    end = next(i for i in range(first, len(rows)) if rows[i].text.startswith("Bosna i Hercegovina"))
    if not any(act["signature"] in r.text for r in rows[end:end + 12]):
        raise SystemExit(f"{name}: signature not as expected")
    articles, log = assemble(rows[first:end], act)
    log["divided"] = []
    if act.get("annex_end"):
        start = next(i for i in range(end, len(rows)) if rows[i].text == "PRILOG")
        stop = next(i for i in range(start, len(rows)) if act["annex_end"] in rows[i].text) + 1
        articles.append(annex(rows[start:stop], log))
    problems = check_sequence(articles)
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a.get('part')}] [{a.get('section')}] {a.get('heading')}"]
                            + ["¶ " + p for p in a["paragraphs"]]))
        print(json.dumps(log, ensure_ascii=False, indent=1))
    if problems or log["unlisted"] or count_articles(articles) != act["articles"]:
        raise SystemExit(f"{name}: {count_articles(articles)} articles; {problems}; unlisted {log['unlisted']}")
    if dump:
        return
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": f"{GAZETTE} {act['issue']}",
        "source_urls": act["urls"],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "source_files": {act["issue"]: {"date": act["date"], "sha256": act["sha256"]}},
        "notes": [n.strip() for n in act["notes"]],
        "published": {"issue": act["issue"], "date": act["date"],
                      "source": f"the masthead of the issue ('{act['masthead']}')"},
    }
    old = folder / "meta.json"
    if old.exists():
        before = json.loads(old.read_text(encoding="utf8"))
        meta.update({k: before[k] for k in ("norms_partial", "validity") if k in before})
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: v for k, v in a.items() if v}, ensure_ascii=False) + "\n")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("acts", nargs="*", choices=[[], *ACTS], metavar="ACT")
    ap.add_argument("--offline", action="store_true")
    ap.add_argument("--dump", action="store_true")
    args = ap.parse_args()
    for name in args.acts or ACTS:
        build(name, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
