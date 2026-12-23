"""Prilog 1 to 3 of the FBiH rulebook on specialisations 75/20: the branches and the duration of each (MH-1177).

Used by fbih_specialisations.py. Sources: the gazette pages of the annexes the Federal Ministry of Health posts, with a text layer. Each annex opens
with a list of its branches and prints for each branch a table head (name, title earned, duration, conditions), then its teaching programme. entries()
reads the list, then the head of every branch in the list's order, and stops if one is missing: a row is the branch's heading and the parts of its
head, each with its printed label, joined by " | ". The programmes are left out. 53/26 and 84/26 add the subspecialisations of clinical radiology
to Prilog 2. Python 3 standard library and the vendored pypdf.
"""
import re

import pdf_text
from fetch_act import ARTICLE

FMOH = "https://fmoh.gov.ba/uploads/files/"
FILES = {
    "prilog-1-1.pdf": FMOH + "Prilog 1.1. - Specijalizacije za doktore medicine.pdf",
    "prilog-1-2.pdf": FMOH + "Prilog 1.2. - Specijalizacije za doktore stomatologije.pdf",
    "prilog-1-3.pdf": FMOH + "Prilog 1.3. - Specijalizacije za magistre farmacije.pdf",
    "prilog-1-4.pdf": FMOH + "Prilog 1.4. - Specijalizacije za ing. med. biohemije.pdf",
    "prilog-2.pdf": FMOH + "Prilog 2. - Subspecijalizacije za dr. medicine.pdf",
    "prilog-3.pdf": FMOH + "Prilog 3. - Specijalizacije za zdravstvene saradnike.pdf",
    "53-26.pdf": FMOH + "53-26.pdf",
    "84-26.pdf": FMOH + "84-26.pdf",
}
# How many branches each list names: a page read wrongly must not shorten it unseen.
COUNTS = {"PRILOG 1.1.": 46, "PRILOG 1.2.": 8, "PRILOG 1.3.": 10, "PRILOG 1.4.": 1, "PRILOG 2.": 68, "PRILOG 3.": 2}
FIXES = [
    ("Trajanje specijalizacije Program specijalizacije 60 mjeseci (5 godina) Oblast", "Trajanje specijalizacije 60 mjeseci (5 godina) Program specijalizacije"),
    ("medicinske biohemij e i", "medicinske biohemije i"), ("(5 godina )", "(5 godina)"),      # spaces of the text layer
]
GROUP = re.compile(r".*\bSUBSPECIJALIZACIJE\b.*")
END = re.compile(r" (?:Program (?:sub)?specijalizacije|PLAN (?:SUB)?SPECIJALIZACIJE|Oblast|Kompetencije koje)\b")
LABEL = re.compile(r" (?=Naziv koji se stiče |Trajanje (?:sub)?specijalizacije|Uvjeti? (?:za |Završena)|Vrsta(?: specijalizacije)?: )")
DURATION = re.compile(r"Trajanje (?:sub)?specijalizacije.*?\b(\d+) mjesec")
FAMILY = "PORODIČNA MEDICINA"
FAMILY_NOTE = "Ako je kandidat završio drugu specijalizaciju ili program dodatne edukacije iz porodične medicine, "
RADIOLOGY = "SUBSPECIJALIZACIJE KLINIČKE RADIOLOGIJE"
AFTER_GROUP = "DERMATOLOŠKE SUBSPECIJALIZACIJE"
RADIOLOGY_53 = ["DIJAGNOSTIČKA NEURORADIOLOGIJA", "DJEČJA RADIOLOGIJA", "GASTROINTESTINALNA I UROGENITALNA RADIOLOGIJA", "INTERVENCIJSKA NEURORADIOLOGIJA",
                "INTERVENCIJSKA RADIOLOGIJA", "MUSKULOSKELETNA RADIOLOGIJA"]
RADIOLOGY_84 = ["TORAKALNA I RADIOLOGIJA DOJKE"]


def lines_of(raw: bytes) -> list[str]:
    return [re.sub(r"\s+", " ", x).strip() for x in pdf_text.pdf_lines(raw, ARTICLE)]


def name_of(line: str) -> str:
    return re.sub(r"^(?:- |\d+\. )", "", line).upper()


def head(text: str) -> list[str]:
    """The parts of a branch's table head, each with its label, up to its programme."""
    for old, new in FIXES:
        text = text.replace(old, new)
    end = END.search(text)
    if not end:
        raise SystemExit(f"table head without an end: {text[:120]}")
    parts = [p.strip() for p in LABEL.split(text[:end.start()])]
    if not any(DURATION.match(p) for p in parts) or "|" in text[:end.start()]:
        raise SystemExit(f"table head without a duration: {parts}")
    return parts


def row(heading: str, parts: list[str]) -> str:
    return " | ".join([heading, *parts])


def annex(lines: list[str], label: str) -> tuple[str, list[str]]:
    """The title of the annex or part `label` and its rows, with the group titles of its list between them."""
    lines = lines[lines.index(label) + 1:]
    title = lines.pop(0)
    if lines[0] == "SADRŽAJ":
        lines.pop(0)
    names: list[str] = []
    if label != "PRILOG 1.4.":          # one branch, no list
        first = next(i for i, x in enumerate(lines) if i and name_of(x) == name_of(lines[0]))
        names, lines = [name_of(x) for x in lines[:first]], lines[first:]
    else:
        names = [name_of(lines[0])]
    rows, at = [], 0
    for n, name in enumerate(names):
        # the heading: the branch's name on a line of its own, right before its table head (or before the group's first branch)
        after = r"Naziv|Vrsta|Uvjet" if not GROUP.fullmatch(name) else re.escape(names[n + 1])
        at = next((i for i in range(at, len(lines) - 1) if name_of(lines[i]) == name and re.match(after, lines[i + 1])), None)
        if at is None:
            raise SystemExit(f"{label}: no table head for {name}")
        if GROUP.fullmatch(name):
            rows.append(lines[at])
        else:
            parts = head(" ".join(lines[at + 1:at + 30]))
            if name == FAMILY:          # a second table, for candidates with earlier training
                second = next(i for i in range(at, len(lines)) if lines[i].startswith(FAMILY_NOTE))
                parts += [lines[second], *head(lines[second + 1])]
            rows.append(row(lines[at], parts))
        at += 1
    count = sum(" | " in r for r in rows)
    # Every table head of the pages belongs to a branch of the list.
    heads = sum(bool(re.match(r"(?:Vrsta(?: specijalizacije)?: SUB|Naziv (?:sub)?specijalizacije\b|Uvjeti? za subspecijalizaciju\b)", x)) for x in until_next(lines))
    if count != COUNTS[label] or heads != count:
        raise SystemExit(f"{label}: {count} branches and {heads} table heads, expected {COUNTS[label]}")
    return title, rows


def until_next(lines: list[str]) -> list[str]:
    """The lines before the next annex, whose first page may close the file."""
    return lines[:next((i for i, x in enumerate(lines) if re.fullmatch(r"PRILOG [\d.]+", x)), len(lines))]


def radiology(lines: list[str], names: list[str]) -> list[str]:
    """The rows 53/26 or 84/26 adds, from its annex (printed once, in Croatian)."""
    text = " ".join(lines)
    rows = []
    for name in names:
        found = re.search(rf"SUBSPECIJALIZACIJA KLINIČKE RADIOLOGIJE {name} (Vrsta specijalizacije: .*?)(?=SUBSPECIJALIZACIJA KLINIČKE RADIOLOGIJE|$)", text)
        earned = found and re.search(r"3\. (Zvanje koje stječe kandidat [^:]*: Subspecijalist [^.]*\.)", found[1])
        if not earned:
            raise SystemExit(f"no table head or title for {name}")
        rows.append(row(name, [*head(found[1]), earned[1]]))
    if text.count("Vrsta specijalizacije: SUBSPECIJALIZACIJA") != len(names):
        raise SystemExit(f"more subspecialisations than {names}")
    return rows


def entries(raw: dict[str, bytes]) -> list[dict]:
    """The entries Prilog 1 to Prilog 3, 53/26 and 84/26 applied to Prilog 2."""
    first: list[str] = []
    for n in range(1, 5):
        title, rows = annex(lines_of(raw[f"prilog-1-{n}.pdf"]), f"PRILOG 1.{n}.")
        first += [f"PRILOG 1.{n}. {title}", *rows]
    title2, second = annex(lines_of(raw["prilog-2.pdf"]), "PRILOG 2.")
    title3, third = annex(lines_of(raw["prilog-3.pdf"]), "PRILOG 3.")
    groups = [i for i, r in enumerate(second) if GROUP.fullmatch(r) and " | " not in r]
    at = groups[groups.index(second.index(AFTER_GROUP)) + 1]
    second[at:at] = [RADIOLOGY, *radiology(lines_of(raw["53-26.pdf"]), RADIOLOGY_53), *radiology(lines_of(raw["84-26.pdf"]), RADIOLOGY_84)]
    return [{"article": "Prilog 1", "heading": "", "paragraphs": first},
            {"article": "Prilog 2", "heading": title2, "paragraphs": second},
            {"article": "Prilog 3", "heading": title3, "paragraphs": third}]
