#!/usr/bin/env python3
"""Ingests the laws on non-contentious procedure (vanparnični postupak) of FBiH and Brčko District (Tier 1; MH-2324).

  python3 scripts/corpus/noncontentious.py [--only KEY] [--offline] [--titles] [--words]

  fbih    Zakon o vanparničnom postupku (2/98) with 39/04, 73/05 and 11/21 applied, and čl. 91–145 ended by the inheritance
          law 80/14: gazette pages posted by the Ministry of Economy of Kanton Sarajevo, 2/98 checked letter for letter
          against the Government of FBiH's register.
  brcko   Zakon o vanparničnom postupku Brčko distrikta BiH (5/01) with 36/17 applied, and čl. 88–141 ended by the
          inheritance law 36/17: the Assembly's register.

The gazette pages of 2/98 are set in a Latin YU font whose text layer lacks one letter, ž (read as a space), and in tight lines
has no spaces. restore() puts both back from the register's Croatian page, which has the same letters without diacritics, and
stops if any other letter differs. The build is procurement.py's (build_act), the titles of the Brčko law civil_procedure.py's (take_titles).
--words prints the words of the restored text that no other act in corpus/ has, for reading. Python 3 standard library only
(and the vendored pypdf).
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import civil_procedure  # noqa: E402
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
import yu_font  # noqa: E402
from fetch_act import ARTICLE  # noqa: E402
from noncontentious_notes import NOTES  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

HEADER = re.compile(r"SLU.?BENE NOVINE FEDERACIJE BiH")
PLAIN = str.maketrans({"č": "c", "ć": "c", "š": "s", "ž": "z", "đ": "dj", "Č": "c", "Ć": "c", "Š": "s", "Ž": "z", "Đ": "dj"})
HEADING = re.compile(r"(?:Članak|Clanak) (\d+)\.?$")


TITLES = [("chapter", re.compile(r"[IVX]+ - [A-ZČĆŽŠĐ]")), ("section", re.compile(r"\d\. [A-ZČĆŽŠĐ]")),
          ("letter", re.compile(r"[a-z] ?\) [A-ZČĆŽŠĐ]"))]
# A title is padded with spaces from the column's edge, so its place does not show that it is one.
ALONE = re.compile("|".join([ARTICLE.pattern] + [pattern.pattern for _, pattern in TITLES]), ARTICLE.flags)


def gazette_lines(raw: bytes) -> list[str]:
    """The paragraphs of the gazette pages, told apart by indentation, without the running headers."""
    pages = pdf_text.page_lines(raw)
    kept = []
    for bottom, top, lines in pages:
        for line in lines:
            line.text = yu_font.decode(line.text)
        kept.append((bottom, top, [line for line in lines if not HEADER.search(line.text)]))
    return [text for text, _ in yu_font.paragraphs(pdf_text.drop_running(kept, ARTICLE), ALONE)]


def letters(text: str) -> tuple[str, list[int]]:
    """The text in small ASCII letters without spaces and hyphens, and where in the text each character comes from."""
    out, origin = [], []
    for k, char in enumerate(text):
        if not char.isspace() and char != "-":
            for plain in char.translate(PLAIN).lower():
                out.append(plain)
                origin.append(k)
    return "".join(out), origin


def restore(name: str, page: str, register: str, slips: dict[str, str]) -> str:
    """The page's text with the letter ž and the spaces its text layer lacks taken from the register's."""
    a, from_page = letters(page)
    b, from_register = letters(register)
    out: list[str] = []
    done = 0   # how far the page's text is copied

    def spaced(k: int) -> bool:   # a space before the k-th letter in the register's text
        return k > 0 and bool(re.search(r"\s", register[from_register[k - 1] + 1:from_register[k]]))

    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if tag == "equal":
            for i, j in zip(range(i1, i2), range(j1, j2)):
                here = from_page[i]
                if here < done:   # the second letter of "đ"
                    continue
                gap = page[done:here]
                if out and out[-1] == "ž" and "\n" not in gap:
                    gap = gap.strip(" ")   # the space is the lost letter; a real one follows from the register
                if spaced(j) and not re.search(r"\s", gap) and out:
                    gap += " "
                out.append(gap + page[here])
                done = here + 1
        elif tag == "insert" and set(b[j1:j2]) == {"z"}:
            for j in range(j1, j2):
                gap = re.match(r"[ \n]*", page[done:]).group()
                out.append("\n" if "\n" in gap else " " if spaced(j) else "")
                done += len(gap)
                out.append("ž")
        elif a[i1:i2] in slips and slips[a[i1:i2]] == b[j1:j2]:   # letters in which the two differ: the page's are kept
            for i in range(i1, i2):
                out.append(page[done:from_page[i] + 1])
                done = max(done, from_page[i] + 1)
        else:
            raise SystemExit(f"{name}: the page has {a[max(0, i1 - 15):i2 + 10]!r}, the register {b[max(0, j1 - 15):j2 + 10]!r}")
    return "".join(out) + page[done:]


def join_items(lines: list[str]) -> list[str]:
    """List items are set with a hanging indent, so each of their lines looks like a paragraph: a line that starts with a small
    letter goes on with the line before it, a word divided at the end of that line is joined."""
    out: list[str] = []
    for line in lines:
        if out and re.match(r"[a-zčćžšđ]", line) and not re.match(r"[a-z]\) ", line) and not HEADING.match(out[-1]):
            out[-1] = out[-1][:-1] + line if out[-1].endswith("-") else out[-1] + " " + line
        else:
            out.append(line)
    return out


def split_titles(lines: list[str]) -> tuple[list[str], dict[str, dict]]:
    """Takes the titles above an article out of the lines. Returns the lines left and each article's titles."""
    out: list[str] = []
    titles: dict[str, dict] = {}
    now: dict[str, str] = {}
    for line in lines:
        found = HEADING.match(line)
        if found:
            above: list[tuple[str, str]] = []
            while out and (level := next((name for name, pattern in TITLES if pattern.match(out[-1])), "")) and not re.search(r"[.,;:]$", out[-1]):
                above.insert(0, (level, out.pop()))
            for level, title in above:
                names = [name for name, _ in TITLES]
                now = {name: value for name, value in now.items() if names.index(name) < names.index(level)}
                now[level] = title
            entry = {"part": now["chapter"]}
            if "section" in now:
                entry["section"] = " / ".join(now[name] for name in ("section", "letter") if name in now)
            titles["čl. " + found.group(1)] = entry
            line = f"Član {found.group(1)}."   # the heading the splitter knows
        out.append(line)
    return out, titles


def by_article(lines: list[str]) -> dict[str, list[str]]:
    out: dict[str, list[str]] = {"": []}
    for line in lines:
        found = HEADING.match(line)
        if found:
            now = found.group(1)
            if now in out:
                raise SystemExit(f"article {now} twice")
            out[now] = []
        else:
            out[list(out)[-1]].append(line)
    return out


def read_fbih(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = gazette_lines(labour_bylaws.source(act, offline))
    lines = lines[lines.index("I - OPĆE ODREDBE"):]
    lines = lines[:lines.index("Predsjedatelj")]
    raw = procurement.folder(act) / "raw" / "register.html"
    if not offline:
        raw.write_bytes(labour_bylaws.fetch(act["register"]))
    register = fbih_register.text_lines(raw.read_bytes())
    register = register[register.index("I - OPCE ODREDBE"):]
    register = register[:next(i for i, line in enumerate(register) if line.startswith("Predsjedatelj"))]
    page_of, register_of = by_article(lines), by_article(register)
    if list(page_of) != list(register_of):
        raise SystemExit("the page and the register have different articles")
    out: list[str] = []
    for number, paragraphs in page_of.items():
        if number:
            out.append(f"Članak {number}.")
        text = restore(f"čl. {number}", "\n".join(paragraphs), " ".join(register_of[number]), act["slips"].get(number, {}))
        out += [re.sub(r"\s+", " ", line).strip() for line in text.split("\n") if line.strip()]
    text = "\n".join(out)
    for old, new, count in act["spacing"]:   # spaces, line breaks and hyphens only
        if text.count(old) != count or re.sub(r"[\s-]", "", old) != re.sub(r"[\s-]", "", new):
            raise SystemExit(f"spacing {old!r}: {text.count(old)} times")
        text = text.replace(old, new)
    lines, act["titles"] = split_titles(join_items(text.split("\n")))
    act["start"] = "(tekst zakona)"
    act["restored"] = lines
    return [act["start"]] + lines, []


ECONOMY = "https://mp.ks.gov.ba/sites/mp.ks.gov.ba/files/2024-09/"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
ADOPTED_11_21 = ("https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/Zakon%20o%20dopunama%20Zakona%20o%20"
                 "vanparnicnom%20postupku%20bos_.pdf")
BRCKO = ("https://skupstinabd.ba/3-zakon/ba/Zakon%20o%20vanparnic--nom%20postupku%20Brc--ko%20Distrikta%20BiH/")
FBIH_END = ("Danom početka primjene ovog zakona prestaju važiti odredbe čl. od 91. do 145. Zakona o vanparničnom postupku "
            "(\"Službene novine Federacije BiH\", br. 2/98, 39/04 i 73/05).")
BRCKO_END = ("Danom početka primjene ovog zakona prestaju važiti odredbe članova od 88 do 141 Zakona o vanparničnom postupku "
             "(„Službeni glasnik Brčko distrikta BiH“, broj 5/01).")


def ended(first: int, last: int, by: str, words: str) -> dict:
    return {f"čl. {n}": {"by": by, "footnote": words, "kind": "act"} for n in range(first, last + 1)}


def amendment(issue: str, url: str) -> dict:
    return {"act": issue, "file": issue.replace("/", "-") + (".pdf" if url.endswith(".pdf") else ".html"), "url": url}


ACTS = {
    "fbih": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-vanparnicnom-postupku",
        "title": "Zakon o vanparničnom postupku",
        "gazette": "Službene novine Federacije BiH 2/98, 39/04, 73/05, 11/21",
        "url": ECONOMY + "zakon_o_vanparnicnom_postupku.pdf",
        "register": REGISTER + "1998/zakoni/2%20h%20zakon_o_vanparnicnom_postupku.htm",
        "published": {"issue": "2/98", "date": "1998-01-20", "source": "running header of the gazette pages of Službene novine FBiH 2/98 (MH-2324)"},
        "read": read_fbih,
        "layout": {"line_paragraphs": True},   # its paragraphs carry no number and are cited by position
        "slips": {"191": {"l": ""}, "230": {"s": "["}},   # the register prints 'svaki ist zapisnika', 'ZAVR[NE'
        "spacing": [(old, new, 1) for old, new in (   # the register breaks these words where the gazette has none
            ("proglaš enja", "proglašenja"), ("vanparnič nog", "vanparničnog"), ("pravomoć nog", "pravomoćnog"), ("zaključ no ", "zaključno "), ("us tanova", "ustanova"),
            ("zaključ enje", "zaključenje"), ("boraviš te", "boravište"), ("brač ne", "bračne"), ("zemljiš no-", "zemljišno-"), ("douž ivanja", "douživanja"), ("zajednič ki", "zajednički"), ("zemljiš nih", "zemljišnih"),
            ("područ ju", "području"), ("pravomoć no.", "pravomoćno."), ("f ) Rješenje", "f) Rješenje"))],
        "reader": "fbih_register",   # the Croatian pages of 39/04 and 73/05; 11/21 as adopted, compared with its gazette page
        "amendments": [amendment("39/04", REGISTER + "2004/zakoni/27hrv.htm"), amendment("73/05", REGISTER + "2005/zakoni/45hrv.htm"),
                       amendment("11/21", ADOPTED_11_21)],
        "also": [REGISTER + "1998/zakoni/2%20h%20zakon_o_vanparnicnom_postupku.htm",
                 REGISTER + "1998/zakoni/2%20b%20zakon_o_vanparnickom_postupku.htm",
                 REGISTER + "2004/zakoni/27bos.htm", REGISTER + "2005/zakoni/45bos.htm", ECONOMY + "39-04.pdf", ECONOMY + "73-05.pdf",
                 ECONOMY + "11-21.pdf"],
        "repealed": ended(91, 145, "Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine (80/14) čl. 276", FBIH_END),
    },
    "brcko": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-vanparnicnom-postupku-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 5/01, 36/17",
        "url": BRCKO + "01B05-01%20Zakon%20o%20vanparnic--nom%20postupku.pdf",
        "first": "I – OPĆE ODREDBE",
        "last": "Ovaj zakon stupa na snagu",
        "titles_at": "",
        "read": civil_procedure.read,
        "line_fixes": [("f ) Rješenje o nasljeđivanju", "f) Rješenje o nasljeđivanju")],
        "amendments": [amendment("36/17", BRCKO + "02B36-17%20Zakon%20o%20izmjeni%20Zakona%20o%20vanparnic--nom%20postupku%20"
                                 "Brc--ko%20distrika%20BiH.pdf")],
        "repealed": ended(88, 141, "Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine (36/17) čl. 279", BRCKO_END),
    },
}


def unknown_words(lines: list[str]) -> list[str]:
    known: set[str] = set()
    for path in procurement.ROOT.glob("corpus/*/*/articles.jsonl"):
        if path.parent.name != ACTS["fbih"]["slug"]:
            for row in path.read_text(encoding="utf8").splitlines():
                known.update(re.findall(r"\w+", " ".join(json.loads(row)["paragraphs"]).lower()))
    return [f"{word}: …{line[max(0, m.start() - 25):m.end() + 25]}…" for line in lines for m in re.finditer(r"\w+", line)
            if (word := m.group().lower()) not in known]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--titles", action="store_true", help="print the titles read, one article per line, and stop")
    parser.add_argument("--words", action="store_true", help="print the restored words no other act has, and stop")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        act = {**ACTS[key], "fix": civil_procedure.set_titles, "notes": NOTES[key]}
        if args.titles or args.words:
            act["read"](act, args.offline)
            print("\n".join(unknown_words(act["restored"]) if args.words else
                            (f"{article} | " + " | ".join(f"{k}: {v}" for k, v in titles.items()) for article, titles in act["titles"].items())))
            continue
        procurement.build_act(act, args.offline)
        if act.get("layout"):   # build_act does not write it
            path = procurement.folder(act) / "meta.json"
            meta = {**json.loads(path.read_text(encoding="utf8")), "paragraphs_by_position": True}
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
