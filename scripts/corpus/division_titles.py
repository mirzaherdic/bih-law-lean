"""Takes the division and section titles of a long act out of its lines before they are split into articles (MH-92).

fetch_act.split_articles reads titles by their form, which fails in the codes of criminal procedure and the laws on the
execution of sanctions: a chapter title wrapped over three lines of capitals, "ДИО ДРУГИ / ТОК ПОСТУПКА / XVI ИСТРАГА" on lines
of their own, section titles without a number, a title under a last sentence with no full stop. Here the act's recipe
says what its titles look like and every title found is taken out of the lines; the splitter then sees articles only.

  levels    regular expressions of the division titles, outermost first ("part", joined by " / ")
  sections  regular expressions of the section titles, outermost first ("section", joined by " / ")
  plain     {title as printed: "section"}: titles without any mark, written out in the recipe

take() walks up from each article heading over title lines, lines in capitals that continue one, and (title_above) the
article's own title, which stays in the lines. attach() writes the titles in force on the split articles.
Python 3 standard library only.
"""
import re

from fetch_act import heading_of

MARKER_ONLY = re.compile(r"^(?:(?:GLAVA|Glava|ГЛАВА) [IVXLC]+[a-zа-ш]?|(?:DIO|ДИО) \w+)$")


def capitals(line: str) -> bool:
    letters = [c for c in line.replace("nj", "NJ").replace("lj", "LJ") if c.isalpha()]   # "IZVRŠENjE" in Word files
    return len(letters) > 2 and all(c.isupper() for c in letters)


def classify(line: str, levels: list[str], sections: list[str], plain: frozenset) -> tuple[str, int] | None:
    for kind, patterns in (("part", levels), ("section", sections)):
        for depth, pattern in enumerate(patterns):
            if re.match(pattern, line) and not (kind == "section" and line[-1] in ".;:,"):   # a list item
                return kind, depth
    return ("section", 0) if line in plain else None


def take(lines: list[str], levels: list[str], sections: list[str] = (), plain: frozenset = frozenset(),
         title_above: bool = False) -> tuple[list[str], dict[int, list[tuple[str, int, str]]]]:
    """The lines without titles, and by the order number of each article (0, 1, …) the titles printed above it."""
    drop: set[int] = set()
    found: dict[int, list[tuple[str, int, str]]] = {}
    number = -1
    for i, line in enumerate(lines):
        if not heading_of(line):
            continue
        number += 1
        block, j = [], i - 1
        while j >= 0 and not heading_of(lines[j]):
            kind = classify(lines[j], levels, sections, plain)
            if kind is None and not capitals(lines[j]) and not (
                    title_above and not re.search(r"[.;:,]$", lines[j]) and not re.match(r"\(?\w{1,3}\)", lines[j])):
                break
            block.insert(0, (j, kind))
            j -= 1
        titles: list[tuple[str, int, str]] = []
        for k, kind in block:
            if kind:
                titles.append((*kind, lines[k]))
            elif titles and capitals(lines[k]):   # a title in capitals wrapped over several lines
                level, depth, text = titles[-1]
                titles[-1] = (level, depth, text + (" - " if MARKER_ONLY.match(text) else " ") + lines[k])
            else:
                continue   # the article's own title, or a last paragraph without a full stop
            drop.add(k)
        if titles:
            found[number] = titles
    return [line for i, line in enumerate(lines) if i not in drop], found


def attach(articles: list[dict], found: dict[int, list[tuple[str, int, str]]]) -> None:
    """Sets 'part' and 'section' of each article (in place), in the field order of articles.jsonl."""
    part: list[str] = []
    section: list[str] = []
    for number, a in enumerate(articles):
        for kind, depth, text in found.get(number, []):
            if kind == "part":
                part, section = part[:depth] + [""] * (depth - len(part)) + [text], []
            else:
                section = section[:depth] + [""] * (depth - len(section)) + [text]
        fields = {"article": a["article"], "part": " / ".join(t for t in part if t),
                  "section": " / ".join(t for t in section if t), "heading": a.get("heading", "")}
        paragraphs = a["paragraphs"]
        a.clear()
        a.update({k: v for k, v in fields.items() if v}, paragraphs=paragraphs)
