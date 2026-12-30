#!/usr/bin/env python3
"""Ingests the RS bylaws on health institutions, health workers and health records (MH-3100) and on mental health (MH-3101), in Cyrillic.

  python3 scripts/corpus/rs_health_bylaws.py [--offline] [--only SLUG] [--check]
      --offline: use the originals in raw/; --check: print the lines that may be broken by a column or page, and write nothing

- Conditions for starting work 53/17: the Ministry's text, with the edits of amendments/rs-<slug>.json (97/18, 99/19, 79/21 and the correction
  85/21). Every text an edit puts in must stand in its amending act. Two second copies are compared: the Ministry's other file of 53/17, word for
  word (it has no list labels in its text layer), and the dental chamber's consolidated text to 99/19, after the edits of 97/18 and 99/19.
- Standards 27/26 and certification 72/26: images of gazette pages, transcribed by eye (transcribed/).
- The others: gazette pages with a text layer. Table annexes are read cell by cell (rs_medical_devices_list.page_rows).
Forms (applications, orders, reports, register pages) are not ingested; each meta.json says which. Specifications: rs_health_bylaws.json.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import difflib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import rs_medical_devices_list as table  # noqa: E402
import rs_rehabilitation_annexes as annexes  # noqa: E402
from rs_education import lookalikes  # noqa: E402
from rs_health_laws import original, words  # noqa: E402

SPECS = json.loads((HERE / "rs_health_bylaws.json").read_text(encoding="utf8"))
FILES = SPECS.pop("files")
CHECKED = SPECS.pop("checked")
CONDITIONS = "pravilnik-o-uslovima-za-pocetak-rada-zdravstvene-ustanove"
LISTS = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, {})"
RUNNING = re.compile(r"\s*(?:\d{1,3} |\d{1,2}\.\d{1,2}\.\d{4}\. )?СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број \d+(?: \d{1,2}\.\d{1,2}\.\d{4}\.)?(?: \d{1,3})?$")
LABEL = re.compile(r"^\d{1,2}[).]$")
STARTS = re.compile(r"^(?:\(\d+\)|\d{1,2}[).]|-|–|Члан \d+[а-я]?\.|[“„(А-ЯЂЈЉЊЋЏA-Z])")


def cyrillic(line: str) -> str:
    return lookalikes(line)[0]


def pdf_lines(raw: bytes) -> list[str]:
    """The paragraphs of a PDF. A list label that the page draws after its line (same baseline, further left) is put before it."""
    pages = []
    for bottom, top, lines in pdf_text.page_lines(raw):
        out = []
        for line in lines:
            if out and LABEL.match(line.text) and abs(out[-1].y - line.y) < 0.5 and line.x1 <= out[-1].x0 + 1:
                out[-1].text, out[-1].x0 = f"{line.text} {out[-1].text}", line.x0
            else:
                out.append(line)
        pages.append((bottom, top, out))
    lines = pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages, fetch_act.ARTICLE)), fetch_act.ARTICLE)
    return [cyrillic(line) for line in fetch_act.normalise("\n".join(lines))]


def transcribed(name: str) -> list[str]:
    """A transcription; a page break inside a paragraph is closed (the text after it starts with a lower-case letter)."""
    out, broken = [], False
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        if line.startswith("#") or line.startswith("==="):
            broken = line.startswith("===")
        elif broken and out and line[0].islower():
            out[-1] += " " + line
            broken = False
        else:
            out.append(line)
            broken = False
    return out


def joined(slug: str, lines: list[str], starts: list[str]) -> list[str]:
    """Puts back on its line the text a page cut off; each of `starts` opens exactly one such line. A word cut by a hyphen is closed."""
    for start in starts:
        at = [i for i, line in enumerate(lines) if line.startswith(start)]
        if len(at) != 1:
            raise SystemExit(f"{slug}: {len(at)} lines start with {start!r}")
        before, rest = lines[at[0] - 1], lines[at[0]]
        whole = before[:-1] + rest if re.search(r"\w-$", before) and rest[0].islower() else f"{before} {rest}"
        lines = lines[:at[0] - 1] + [whole] + lines[at[0] + 1:]
    return lines


def act_lines(slug: str, lines: list[str], spec: dict) -> list[str]:
    """The act's own lines, from its title to the signature, page furniture taken out and broken lines joined."""
    if "title_line" in spec:
        start = next(i for i, line in enumerate(lines) if line.startswith(spec["title_line"]))
        start = next(i for i in range(start, len(lines)) if lines[i] == spec.get("start", "Члан 1."))
        end = next(i for i in range(start, len(lines)) if lines[i].startswith("Број: "))
        lines = lines[start:end]
    for first, until in spec.get("cut", []):   # a masthead or an annex the page prints inside the act: from `first` to before `until`
        i = next(i for i, line in enumerate(lines) if line.startswith(first))
        j = next(j for j in range(i, len(lines)) if lines[j].startswith(until))
        lines = lines[:i] + lines[j:]
    kept, broken = [], False   # the page header stands on a line of its own or at the end of the paragraph the page breaks
    for line in lines:
        text = RUNNING.sub("", line)
        if text and broken:
            kept[-1] += " " + text
        elif text:
            kept.append(text)
        broken = text != line and bool(text)
    lines = kept
    lines = joined(slug, lines, spec.get("continuations", []))
    for old, new in spec.get("line_breaks", []):   # a space that only a line break after "/" gave; the text is otherwise unchanged
        if sum(line.count(old) for line in lines) != 1:
            raise SystemExit(f"{slug}: {old!r} is not in the text once")
        lines = [line.replace(old, new) for line in lines]
    for old, new in spec.get("corrected", []):   # a typing or reading error of the source; the second copy has the right words
        if sum(line.count(old) for line in lines) != 1:
            raise SystemExit(f"{slug}: {old!r} is not in the text once")
        lines = [line.replace(old, new) for line in lines]
    return lines


def copy_lines(raw: bytes) -> list[str]:
    """A second copy, without what follows the act (signature, reasons, form)."""
    lines = [re.sub(r"^((?:Član|Члан) \d+)$", r"\1.", line) for line in pdf_lines(raw)]
    last = max(i for i, line in enumerate(lines) if fetch_act.ARTICLE.match(line))
    end = next((i for i in range(last, len(lines)) if re.match(r"Број|Broj|ПРИЛОГ|PRILOG", lines[i])), len(lines))
    return lines[:end]


def split(lines: list[str]) -> list[dict]:
    """The articles; the numbered section titles ('2.5. Дом здравља'), which look like list items, are set as sections."""
    titles, kept, upper, title = {}, [], "", None
    for line in lines:
        if line.startswith("ГЛАВА "):
            upper, title = "", None
        if line == "2. Посебни услови":
            upper = line
        elif re.match(r"2\.\d{1,2}\. [А-Я]", line) and upper:
            title = f"{upper} - {line}"
        else:
            if title and line.startswith("Члан ") and fetch_act.ARTICLE.match(line):
                titles[len([k for k in kept if fetch_act.ARTICLE.match(k)])] = title
            kept.append(line)
    articles = fetch_act.split_articles(kept)
    numbered = [a for a in articles if a["article"].startswith("čl. ")]
    if titles and len(numbered) != len([k for k in kept if fetch_act.ARTICLE.match(k)]):
        raise SystemExit("section titles do not line up with the articles")
    for i, title in titles.items():
        numbered[i]["section"] = title
    return articles


def suspicious(lines: list[str]) -> list[str]:
    """Lines that may go on from the one before: a lower-case start, or a line before that does not end a sentence or an item."""
    return [f"{a[-70:]!r} / {b[:70]!r}" for a, b in zip(lines, lines[1:])
            if not STARTS.match(b) or (not re.search(r"[.:;,”“]$| и$| или$| и/или$|^Члан |^ГЛАВА|^[^а-ш]+$", a) and not b.startswith("Члан "))]


def squeeze(text: str) -> str:
    return re.sub(r"[\s,\-–“”„'\"‘’]", "", cyrillic(text)).casefold()


def differences(ours: list[dict], theirs: list[dict], labels: bool = True) -> list[str]:
    """Word differences 'čl. N: ours | theirs'; labels=False leaves out numbers printed as a list label."""
    def bare(articles):
        return articles if labels else [{**a, "paragraphs": [re.sub(r"(?m)^\d{1,2}[).] ", "", p) for p in a["paragraphs"]]} for a in articles]
    a, b = words(bare(ours)), words(bare(theirs))
    if list(a) != list(b):
        raise SystemExit(f"articles differ from the second copy: {sorted(set(a) ^ set(b))}")
    found = []
    for name in a:
        for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a[name], b[name], autojunk=False).get_opcodes():
            if tag != "equal" and "".join(a[name][i1:i2]) != "".join(b[name][j1:j2]):
                found.append(f"{name}: {' '.join(a[name][i1:i2]) or '-'} | {' '.join(b[name][j1:j2]) or '-'}")
    return found


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit puts in must stand in its amending act. Of a replacement only the words `old` does not have are looked for."""
    for edit in edits:
        new = [edit["text"]] if "text" in edit else list(edit.get("paragraphs", []))
        if edit["op"] == "insert_article":
            new = edit["article"]["paragraphs"]
        if edit["op"] == "replace" and not edit.get("renumbers"):
            new = [edit["inserts"]] if "inserts" in edit else [edit["new"]]
        for line in "\n".join(new).split("\n"):
            if squeeze(line).rstrip(".;") not in texts[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: not in the amending act: {line!r}")


def cell(pieces) -> str:
    text = annexes.cell_text(pieces)
    return cyrillic(re.sub(r"(?<=[А-ЯЂЈЉЊЋЏ])- (?=[А-ЯЂЈЉЊЋЏ])", "", text))


def table_entries(raw: bytes, spec: dict) -> list[dict]:
    """Table annexes: a row's cells joined by ' | '; a row a page break cuts is one row; a header repeated on a new page is left out."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    rows, inside = [], False
    for page in reader.pages:
        for number, row in enumerate(table.page_rows(reader, page, interpreter, cell=cell)):
            if inside is None or (not inside and row[0] != spec["first_cell"]):
                continue
            inside = True
            if spec.get("last_row") and rows and rows[-1][0].startswith(spec["last_row"]) and len(row) != len(rows[-1]):
                inside = None   # the table has ended
                break
            if number < 1 and rows and row in rows and row[0] in spec["headers"] and not spec.get("header_opens"):
                continue
            if rows and not row[0] and len(row) == len(rows[-1]):
                rows[-1] = [" ".join(part for part in pair if part) for pair in zip(rows[-1], row)]
                continue
            rows.append(row)
    entries = [{"article": name, "heading": heading, "paragraphs": []} for name, heading in spec["entries"]]
    current = -1
    for row in rows:
        if current < 0 or (spec.get("header_opens") and row[0] in spec["headers"]):
            current += 1
        entries[current]["paragraphs"].append(" | ".join(row))
    for name, note in spec.get("notes_under", {}).items():
        next(e for e in entries if e["article"] == name)["paragraphs"].append(note)
    if [len(e["paragraphs"]) for e in entries] != spec["rows"]:
        raise SystemExit(f"annex rows: {[len(e['paragraphs']) for e in entries]}")
    return entries


def build(slug: str, offline: bool, check: bool) -> None:
    spec = SPECS[slug]
    folder = fetch_act.ROOT / "corpus" / "rs" / slug
    raws = {name: original(folder, name, FILES[name], offline) for name in spec["files"]}
    lines = transcribed(spec["transcribed"]) if "transcribed" in spec else pdf_lines(raws[spec["files"][0]])
    lines = act_lines(slug, lines, spec)
    if check:
        print(slug, *suspicious(lines), sep="\n  ")
        return
    articles = split(lines)
    log: list[str] = []
    if slug == CONDITIONS:
        second = split(copy_lines(raws[spec["second"]]))
        report(slug, differences(articles, second, labels=False), spec["known_differences"])
        texts = {issue: squeeze(" ".join(pdf_lines(raws[name]))) for issue, name in spec["amending"].items()}
        edits = json.loads((HERE / "amendments" / f"rs-{slug}.json").read_text(encoding="utf8"))
        check_edits(edits, texts)
        early = [e for e in edits if e["by"].split()[0] in ("97/18", "99/19")]
        log = amend.apply(articles, early)
        third = split(copy_lines(raws[spec["third"]]))
        report(slug, differences(articles, third), spec["known_differences_third"])
        log += amend.apply(articles, edits[len(early):])
    elif spec.get("second"):
        second = split(copy_lines(raws[spec["second"]]))
        report(slug, differences(articles, second), spec["known_differences"])
    if fetch_act.count_articles(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {fetch_act.count_articles(articles)} articles")
    if "tables" in spec:
        articles += table_entries(raws[spec["tables"]["file"]], spec["tables"])
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    issue, date = spec["published"]
    meta = {
        "title": spec["title"], "jurisdiction": "rs", "rank": "bylaw", "gazette": spec["gazette"],
        "source_urls": [FILES[name] for name in spec["files"]],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not (log or spec.get("amended")), "articles": spec["articles"],
        "published": {"issue": issue, "date": date, "source": LISTS.format(issue, spec.get("issue", "MH-3100"))},
        "notes": ([] if log or spec.get("amended") else [f"{issue}: one gazette issue, no amendment."]) + spec["notes"] + ([f"Corrected (typing or reading errors of the Ministry's file; the second copy has the right words): {'; '.join(f'{old} → {new}' for old, new in spec['corrected'])}."] if "corrected" in spec else []) + [spec.get("checked", CHECKED)] + ([f"Amendments applied (scripts/corpus/amendments/rs-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    if meta["consolidated"]:
        by, by_bs = spec["issued_by"]
        meta["consolidation"] = {"status": "as_published", "by": by, "by_bs": by_bs, "evidence": "one gazette issue, no amendment"}
    for key in ("norms_partial", "repealed"):
        if key in old:
            meta[key] = old[key]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    domains = {"domains": spec["domains"], "reviewed_in": spec.get("issue", "MH-3100")}
    (folder / "domains.json").write_text(json.dumps(domains, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/rs/{slug}: {len(articles)} entries, {len(log)} edits")


def report(slug: str, found: list[str], known: list[str]) -> None:
    if found != known:
        raise SystemExit(f"{slug}: differences from the second copy:\n" + ",\n".join("   " + json.dumps(f, ensure_ascii=False) for f in found))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(SPECS), action="append", help="build this act only")
    parser.add_argument("--check", action="store_true", help="print lines that may be broken, write nothing")
    args = parser.parse_args()
    for slug in args.only or SPECS:
        build(slug, args.offline, args.check)
    return 0


if __name__ == "__main__":
    sys.exit(main())
