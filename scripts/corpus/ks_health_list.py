"""The List of medical devices of the Sarajevo Canton decree 22/20, for ks_health.py (MH-3390).

Base: scripts/corpus/transcribed/canton-sarajevo-lista-medicinskih-sredstava-22-20.txt, typed from the page images. Each part
(Lista A to F) is one entry; a row is one paragraph, its cells joined by " | ", with as many cells as the table head above it.
Amendments: ks_health_list.json, in the order of the amending acts. Each edit names the part, the group (the start of its
title), the rows and the column (the end of its name in the table head):

  {"by", "list", "group", "rows": ["1", …], "column", "old", "new", "count"?}   replaces old in the cell; old "" : an empty cell;
                                                                     "+": adds new at the end of the cell
  {"by", "list", "group", "after": "6", "row": "7 | …"}              new row ("after": null: the group's first)
  {"by", "list", "group", "delete": "4a"}                            row removed
  {"by", "list", "group", "title": "9. …"}                           new title of the group
  {"by", "list", "group", "note": "start", "new": "…"}               sentences added to the group's note; "new": null removes it
  {"by", "list", "after_group": "2.", "lines": ["2a. …", "1 | …"]}   new group; a line starting with "@ " is its table head
  {"by", "list", "head", "old", "new"}                               a column renamed ("head": its name)
An edit that does not find what it names stops the run.
"""
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
TEXT = HERE / "transcribed" / "canton-sarajevo-lista-medicinskih-sredstava-22-20.txt"
EDITS = HERE / "ks_health_list.json"
SEP = " | "
PERIOD = "Rok korištenja medicinskog sredstva"
ROW = re.compile(r"\d+[a-z]?$")
letters = lambda text: re.sub(r"[\W_]+", "", text).lower()  # noqa: E731


def cells(text: str) -> list[str]:
    return [cell.strip() for cell in text.split("|")]


def head(text: str) -> str:
    """The periods of use stand under one title, which is put before the first age group."""
    out = cells(text)
    first = next(i for i, c in enumerate(out) if c.startswith("Količina")) + 1
    if not out[first].startswith(PERIOD):
        out[first] = f"{PERIOD}: {out[first]}"
    return SEP.join(out)


def is_title(text: str) -> bool:
    return " | " not in text and bool(re.match(r"\d+[a-z]?(\.\d+)?\.? ?[A-ZČĆŽŠĐ]", text))


def base() -> list[dict]:
    parts = []
    for line in TEXT.read_text(encoding="utf8").splitlines():
        if line.startswith("# "):
            name, title = line[2:].split(SEP)
            parts.append({"article": name, "heading": title, "paragraphs": []})
        elif not line.startswith(("#", "===")):
            parts[-1]["paragraphs"].append(head(line[2:]) if line.startswith("@ ") else
                                           SEP.join(cells(line)) if " | " in line else line)
    return parts


def find(part: dict, edit: dict) -> tuple[int, int]:
    """Paragraphs of the edit's group: the title's index and the index after its last row or note."""
    lines = part["paragraphs"]
    name = edit.get("group") or edit["after_group"]
    starts = [i for i, text in enumerate(lines) if is_title(text) and text.startswith(name)] if name != "*" else [-1]
    if len(starts) != 1:
        raise SystemExit(f"{edit['by']}: group {name!r} found {len(starts)} times in {part['article']}")
    end = next((i for i in range(starts[0] + 1, len(lines)) if is_title(lines[i])), len(lines))
    return starts[0], end


def row_index(part: dict, edit: dict, number: str) -> int:
    start, end = find(part, edit)
    found = [i for i in range(start + 1, end) if " | " in part["paragraphs"][i] and cells(part["paragraphs"][i])[0] == number]
    if len(found) != 1:
        raise SystemExit(f"{edit['by']} {part['article']} {edit['group']}: row {number} found {len(found)} times")
    return found[0]


def table_head(part: dict, i: int) -> list[str]:
    return next(cells(t) for t in reversed(part["paragraphs"][:i]) if t.startswith("R"))


def change(part: dict, edit: dict) -> None:
    lines = part["paragraphs"]
    if "head" in edit:
        i = next(i for i, t in enumerate(lines) if t.startswith("R") and t.endswith(edit["old"]))
        lines[i] = lines[i].removesuffix(edit["old"]) + edit["new"]
    elif "column" in edit:
        for number in edit["rows"]:
            i = row_index(part, edit, number)
            names, row = table_head(part, i), cells(lines[i])
            columns = [k for k, name in enumerate(names) if name.endswith(edit["column"])]
            if len(columns) != 1:
                raise SystemExit(f"{edit['by']}: column {edit['column']!r} found {len(columns)} times")
            k, old, new = columns[0], edit["old"], edit["new"]
            if old == "+":
                row[k] = f"{row[k]}{new}"
            elif old == "":
                if row[k]:
                    raise SystemExit(f"{edit['by']} {edit['group']} row {number} {edit['column']}: {row[k]!r} is not empty")
                row[k] = new
            else:
                if row[k].count(old) != 1:
                    raise SystemExit(f"{edit['by']} {edit['group']} row {number} {edit['column']}: {old!r} not once in {row[k]!r}")
                row[k] = row[k].replace(old, new)
            lines[i] = SEP.join(cells(SEP.join(row)))
    elif "row" in edit:
        at = row_index(part, edit, edit["after"]) + 1
        lines.insert(at, SEP.join(cells(edit["row"])))
    elif "delete" in edit:
        del lines[row_index(part, edit, edit["delete"])]
    elif "title" in edit:
        lines[find(part, edit)[0]] = edit["title"]
    elif "note" in edit:
        start, end = find(part, edit)
        found = [i for i in range(start + 1, end) if lines[i].startswith(edit["note"])]
        i = found[-1]
        if edit["new"] is None:
            del lines[i]
        else:
            lines[i] += " " + edit["new"]
    elif "lines" in edit:
        at = find(part, edit)[1]
        lines[at:at] = [head(t[2:]) if t.startswith("@ ") else SEP.join(cells(t)) if " | " in t else t for t in edit["lines"]]
    else:
        raise SystemExit(f"no operation in {edit}")


def check_rows(parts: list[dict]) -> None:
    for part in parts:
        width = 0
        for text in part["paragraphs"]:
            if text.startswith("R") and " | " in text:
                width = len(cells(text))
            elif " | " in text and (len(cells(text)) != width or not ROW.match(cells(text)[0])):
                raise SystemExit(f"{part['article']}: {len(cells(text))} cells, not {width}: {text[:80]}")


def inserted(edit: dict) -> list[str]:
    texts = [edit[key] for key in ("new", "row", "title") if edit.get(key)] + edit.get("lines", [])
    return [cell for text in texts for cell in cells(text.removeprefix("@ ")) if cell]


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every cell an edit inserts is in the text layer of the act it names, letter by letter. A table's text layer breaks the
    cells into lines whose order can differ, so a cell not found whole is looked up by its words."""
    for act, text in texts.items():
        whole = letters(text)
        for edit in edits:
            for cell in inserted(edit) if edit["by"].split()[0] == act else []:
                if letters(cell) not in whole and any(letters(w) not in whole for w in cell.split()):
                    raise SystemExit(f"{edit['by']} {edit['list']}: {cell!r} is not in the text of {act}")


def build(texts: dict[str, str]) -> tuple[list[dict], list[str]]:
    """The six parts with the edits applied, and one log line for each amending article."""
    parts, edits = base(), json.loads(EDITS.read_text(encoding="utf8"))
    check_rows(parts)
    check_inserted(edits, texts)
    count: dict[str, int] = {}
    for edit in edits:
        change(next(p for p in parts if p["article"] == f"Lista {edit['list']}"), edit)
        count[edit["by"]] = count.get(edit["by"], 0) + 1
    check_rows(parts)
    return parts, [f"{by}: {n} in the List" for by, n in count.items()]
