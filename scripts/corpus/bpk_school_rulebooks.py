#!/usr/bin/env python3
"""Ingests the law of Bosansko-podrinjski kanton Goražde on the recognition of foreign higher education qualifications and the
canton's rulebooks on school staff, pupils and school records (MH-3207).

  python3 scripts/corpus/bpk_school_rulebooks.py [--offline] [--only SLUG] [--dump] [--show KEY]

Source: the whole issues of Službene novine Bosansko-podrinjskog kantona Goražde on bpkg.gov.ba, with their text layer. The pages
are read in two columns. A paragraph starts at a printed number ("(1)"), or at a line set in from the column's edge where the
text before it ended; "open" and "joined" name the lines this rule misreads (each read on the page). The gazette divides words
at line ends almost anywhere ('odg-' / 'ovarajuće'): bpk_education.decide_hyphens keeps a hyphen where the pages print the
compound inside a line or "compounds" names it. Latin look-alike letters in Cyrillic text are read as Cyrillic. Every letter and
digit of the articles is compared with the pages. Forms after the signature are not ingested (notes of each act).

Amending acts are applied by amend.py (scripts/corpus/amendments/canton-bosansko-podrinjski-<slug>.json); every text an edit
inserts is checked against the amending act. --dump prints the articles and the breaks to read; --show one amending act.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import bpk_education as bpk  # noqa: E402
import pdf_text  # noqa: E402  (loads the vendored pypdf)
import usk_education as usk  # noqa: E402
from bpk_school_rulebooks_acts import ACTS, AMENDING, ISSUES  # noqa: E402
from bpk_school_rulebooks_notes import NOTES  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from pypdf import PdfReader, PdfWriter  # noqa: E402

ARTICLE = re.compile(r"^(?:Član|Članak|Члан) ?(\d+) ?\.?$")
RUNNING = re.compile(r"^(?:(?:Broj|Број|Брoj|Brој) \d+ ?[–-] ?(?:strana|страна) \d+|\d{1,2}\. ?[^\W\d]+ ?/ ?[^\W\d]+ \d{4}\.\d?| )+$")
NUMBERED = re.compile(r"^\(\d+[a-zа-ш]?\) ?")
ITEM = re.compile(r"^(?:\(?([^\W\d_])\1?\)(?!,| i | ovog | овог ) ?|lj\) |љ\) |[IVX]+\) |\d{1,2}[.)] ?(?=[^\W\d])|\d\.\d\.? |[-–−•●▪✓*] ?(?=\S))")
CITED = re.compile(r"(?:\b(?:član|члан)\w*|\b(?:do|до|PZ|ПЗ)|\b\d+)$", re.I)        # a number or dash after it is no item's mark
FIRST, SECOND = re.compile(r"^(?:[^\W\d]+ )?(?:DIO|ДИО)\b"), re.compile(r"^(?:POGLAVLJE|ПОГЛАВЉЕ)\b")
DIVISION = re.compile(r"^(?:(?:[^\W\d]+ )?(?:DIO|ДИО)|POGLAVLJE|ПОГЛАВЉЕ|Odjeljak|ODJELJAK|Одјељак|ОДЈЕЉАК|[IVX]+ ?[.–-])(?= |$)")
# First halves of compounds the gazette also breaks after their hyphen; any other undecided hyphen divides a word.
HALVES = re.compile(r"(?:odgojno|obrazovno|pedagoško|psihološko|didaktičko|metodičko|bosansko|stručno|savjetodavno|instruktivno|kulturno|"
                    r"prirodno|društveno|nastavno|materijalno|informaciono|одгојно|педагошко|психолошко|дидактичко|методичко|"
                    r"босанско|стручно|културно|природно|друштвено|наставно|образовно|васпитно)-[^\W\d]{5,}", re.I)
SIGNATURE = re.compile(r"^(?:Broj|Број|Брoj) ?: ?\S*\d")


class Row:
    """A printed line: text, bold, indent from the column's edge, whether it ends before the column's right edge."""

    def __init__(self, line, edge: int, text: str):
        self.text, self.bold = text, "Bold" in line.font_start
        self.indent, self.short, self.table = line.x0 - edge, line.x1 < edge + 180, False


class Table:
    """A table row over both columns, its cells joined by ' | ', read on the page (spec "tables", letters checked)."""

    def __init__(self, text: str):
        self.text, self.bold, self.indent, self.short, self.table = text, False, 0.0, True, True


def fetch(issue: str, folder: Path, offline: bool) -> bytes:
    url, _, _, expected = ISSUES[issue]
    raw = usk.fetch(url, folder / "raw" / f"SN-BPK-{issue.replace('/', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != expected:
        raise SystemExit(f"{issue}: SHA-256 {digest}, expected {expected}")
    return raw


def rows(raw: bytes, first: int, last: int, tables: dict) -> list[Row]:
    reader, writer = PdfReader(io.BytesIO(raw)), PdfWriter()
    for page in reader.pages[first - 1:last]:
        writer.add_page(page)
    out = io.BytesIO()
    writer.write(out)
    result = []
    for number, (_, _, lines) in enumerate(pdf_text.page_lines(out.getvalue(), skip_white=True), first):
        low, high, place, cells = tables.get(number, (0, 0, "", ()))
        drawn = "".join(line.text for line in lines if low <= line.y <= high)
        if sorted(re.sub(r"\W", "", drawn)) != sorted(re.sub(r"\W", "", "".join(cells))):
            raise SystemExit(f"page {number}: the table's cells are not its letters: {drawn!r}")
        lines = [line for line in lines if not low <= line.y <= high]
        cells = [Table(cell) for cell in cells]
        result += cells if place == "start" else []
        for right in (False, True):
            column = sorted((line for line in lines if (line.x0 >= 306) == right and line.text.strip()), key=lambda k: -k.y)
            edge = 324 if right else 90
            if right and any(318 <= line.x0 <= 321 for line in column):      # 5/21 sets its right column 4 points further left
                edge = 320
            for line in column:
                text = " ".join(pdf_text.unmark(line.text).replace(pdf_text.SOFT_HYPHEN, "-").replace("\uf0b7", "•").split())
                if line.y > 700 and RUNNING.match(text):
                    continue
                result.append(Row(line, edge, bpk.look_alikes(text)[0]))
                if result[-1].bold and result[-1].indent > 60 and re.fullmatch(r"\d+\.", text):      # 'Član' left out
                    result[-1].text = "Član " + text
        result += cells if place == "end" else []
    return result


def act_rows(raw: bytes, spec: dict, title: str) -> tuple[list[Row], list[str]]:
    """The act's rows from the line after its title to its signature, and all lines of its pages (for the vocabulary)."""
    found = rows(raw, *spec["pages"], spec.get("tables", {}))
    starts = [i for i, row in enumerate(found) if row.text == spec["title_end"] and row.bold]
    if not starts:
        raise SystemExit(f"{title}: title line {spec['title_end']!r} not found")
    start = starts[spec.get("which", 0)]
    end = next(i for i in range(start, len(found)) if SIGNATURE.match(found[i].text))
    return [row for row in found[start + 1:end] if not re.fullmatch(r"\.{5,}", row.text)], [row.text for row in found]


def join(a: str, b: str, hyphens: list) -> str:
    if b.startswith("/") or a.endswith("/"):
        return a + b
    if re.search(r"[^\W\d_]-$", a) and re.match(r"[^\W\d_]", b):
        return usk.join(a, b, hyphens)
    return f"{a} {b}"


def parse(body: list[Row], act: dict) -> tuple[list[dict], list, list[str]]:
    articles, hyphens, doubtful = [], [], []
    parts, state, before = [], "", None
    unused = {(key, *e) for key in ("open", "joined", "lines") for e in act.get(key, ())}

    def named(key: str, text: str) -> bool:
        hit = next((e for e in act.get(key, ()) if articles and e[0] == articles[-1]["article"][4:] and text.startswith(e[1])), None)
        unused.discard((key, *(hit or ())))
        return bool(hit)

    for row in body:
        text, previous, before = row.text, before, row
        number = next((n for n, start in act.get("unprinted", {}).items() if text.startswith(start)), None)
        if number:                                       # an article whose number the gazette left out
            articles.append({"article": f"čl. {number}", "part": " / ".join(parts), "heading": "", "paragraphs": []})
            state = "text"
        found = ARTICLE.match(text)
        if found and (row.bold or row.indent > 60):
            articles.append({"article": f"čl. {found[1]}", "part": " / ".join(parts), "heading": "", "paragraphs": []})
            state = "heading"
            continue
        if state == "heading" and row.bold and not NUMBERED.match(text) and not ITEM.match(text):
            a = articles[-1]
            a["heading"] = join(a["heading"], text, hyphens) if a["heading"] else text
            continue
        if state == "part" or row.bold and (DIVISION.match(text) and not text.endswith(";") or text in act.get("titles", ())):
            if state != "part" or DIVISION.match(text) and not re.search(r"[-–]$", previous.text):
                keep = 0 if FIRST.match(text) else sum(bool(FIRST.match(p)) for p in parts)
                keep += 0 if FIRST.match(text) or SECOND.match(text) else sum(bool(SECOND.match(p)) for p in parts)
                parts = [*parts[:keep], text]
            else:
                parts[-1] = join(parts[-1], text, hyphens)
            state = "part"
            continue
        if not articles:
            raise SystemExit(f"{act['title']}: line {text!r} outside an article")
        state = "text"
        paragraphs = articles[-1]["paragraphs"]
        if row.table:
            paragraphs[-1] += "\n" + text
            continue
        joined, opened, line = named("joined", text), named("open", text), named("lines", text)
        item = not joined and not opened and not line and ITEM.match(text)
        if item and paragraphs and not text[0].isalpha() and text[0] != "(" and CITED.search(paragraphs[-1]):
            item = None
        number = not joined and not line and NUMBERED.match(text)
        if number:                                       # "(1)" opens a paragraph when it is the next number, not in a citation
            last = next((int(m[1]) for m in (re.match(r"\((\d+)", p) for p in reversed(paragraphs)) if m), 0)
            if int(re.match(r"\((\d+)", text)[1]) != last + 1 and not opened:
                doubtful.append(f"{articles[-1]['article']} number {text!r} after ({last})")
                number = None
        # a line of its own: the text before it ended, on a short line or above a line set in like a first line
        capital = text[0].isupper() and not item and not number and not joined
        ended = bool(paragraphs) and re.search(r"[.:;]”?$", paragraphs[-1]) is not None
        listed = bool(paragraphs) and "\n" in paragraphs[-1]
        own = opened or line or bool(capital and ended and row.indent > 5 and (previous.short or row.indent > 30 and not listed))
        if paragraphs and not item and not number and not joined and (own or (ended or listed and previous.short) and not text[0].islower()):
            doubtful.append(f"{articles[-1]['article']} {'¶' if own else '·'} [{row.indent:.0f}] {paragraphs[-1][-45:]!r} | {text!r}")
        if number and paragraphs and not ended and not opened:
            doubtful.append(f"{articles[-1]['article']} number after open text {paragraphs[-1][-45:]!r} | {text!r}")
        inside = bool(paragraphs) and not opened and (line or NUMBERED.match(paragraphs[-1]))   # a line of the paragraph
        if not paragraphs or number or own and not inside:
            paragraphs.append(text)
        elif own:
            paragraphs[-1] += "\n" + text
        elif item:
            paragraphs[-1] += "\n" + text
        else:
            head, _, last = paragraphs[-1].rpartition("\n")
            paragraphs[-1] = (head + "\n" if head else "") + join(last, text, hyphens)
    if unused:
        raise SystemExit(f"{act['title']}: lines not found: {sorted(unused)}")
    return [{k: v for k, v in a.items() if v or k == "paragraphs"} for a in articles], hyphens, doubtful


def decide(lines: list[str], hyphens: list, words: dict, compounds: dict, act: dict) -> tuple[list[str], list[str], list[str]]:
    """bpk_education.decide_hyphens; what it leaves open (both halves are words of their own) is settled by HALVES."""
    try:
        return bpk.decide_hyphens(lines, hyphens, words, compounds, act)
    except SystemExit as problem:
        if "not decided" not in str(problem):
            raise
        names = str(problem).rsplit("): ", 1)[1].split(", ")
    kept = [n for n in names if HALVES.fullmatch(n)]
    act = {**act, "compounds": [*act.get("compounds", ()), *kept],
           "divided": [*act.get("divided", ()), *(n for n in names if n not in kept)]}
    return bpk.decide_hyphens(lines, hyphens, words, compounds, act)


def settle(articles: list[dict], hyphens: list, printed: list[str], act: dict) -> tuple[list[str], list[str]]:
    """Decides every hyphen at a line end, in place; returns the compounds kept and the divided words."""
    fields, places = [], []
    for a in articles:
        for key in ("part", "heading"):
            if key in a:
                places.append((a, key))
                fields.append(a[key])
        for k, paragraph in enumerate(a["paragraphs"]):
            places.append((a["paragraphs"], k))
            fields.append(paragraph)
    marked = [f.replace("\n", "\x00") for f in fields]
    words, compounds = bpk.vocabulary(printed, [])
    for word in act.get("witness", ()):
        words[word] = words.get(word, 0) + 1
    marked, kept, divided = decide(marked, hyphens, words, compounds, act)
    for (target, key), text in zip(places, marked):
        target[key] = text.replace("\x00", "\n")
    for number, old, new in act.get("spaces", ()):          # a word broken at a line end without a hyphen
        a = next(x for x in articles if x["article"] == f"čl. {number}")
        text = "\x01".join([a.get("heading", ""), *a["paragraphs"]])
        if text.count(old) != 1 or re.sub(r"\s", "", old) != re.sub(r"\s", "", new):
            raise SystemExit(f"{act['title']}: čl. {number}: {old!r} found {text.count(old)} times")
        heading, *a["paragraphs"] = text.replace(old, new).split("\x01")
        if heading:
            a["heading"] = heading
    return kept, divided


def check_letters(body: list[Row], articles: list[dict], title: str, unprinted: dict) -> None:
    """Every letter and digit of the act's lines is in the articles, in the same order."""
    built, part = "", []
    for a in articles:
        new = a.get("part", "").split(" / ") if a.get("part") else []
        keep = next((i for i, (x, y) in enumerate(zip(new, part)) if x != y), min(len(new), len(part)))
        built += "".join(new[keep:])
        part = new
        built += ("" if a["article"][4:] in unprinted else "#" + a["article"][4:]) + a.get("heading", "") + "".join(a["paragraphs"])
    source = "".join(ARTICLE.sub(r"#\1", row.text) for row in body)
    source, built = (re.sub(r"[^\w#]|_", "", text) for text in (source, built))
    if source != built:
        k = next((i for i, (x, y) in enumerate(zip(source, built)) if x != y), min(len(source), len(built)))
        raise SystemExit(f"{title}: text differs from the pages at {source[max(0, k - 50):k + 50]!r} / {built[max(0, k - 50):k + 50]!r}")


def amending_text(key: str, folder: Path, offline: bool) -> str:
    spec = {"title": key, **AMENDING[key]}
    body, printed = act_rows(fetch(key.split()[0], folder, offline), spec, key)
    lines, hyphens = [], []
    for row in body:
        if lines and not re.search(r"[:;.”“\"]$", lines[-1]) or lines and row.text[0].islower() and not ITEM.match(row.text):
            lines[-1] = join(lines[-1], row.text, hyphens)
        else:
            lines.append(row.text)
    words, compounds = bpk.vocabulary(printed, [])
    lines, _, _ = decide(lines, hyphens, words, compounds, spec)
    return " ".join(lines)


def build(slug: str, offline: bool, dump: bool) -> None:
    act, folder = ACTS[slug], ROOT / "corpus" / bpk.JURISDICTION / slug
    body, printed = act_rows(fetch(act["issue"], folder, offline), act, act["title"])
    articles, hyphens, doubtful = parse(body, act)
    check_letters(body, articles, act["title"], act.get("unprinted", {}))
    kept, divided = settle(articles, hyphens, printed, act)
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        print("\nBreaks to read:", *doubtful, "Compounds: " + ", ".join(kept), "Divided: " + ", ".join(divided), sep="\n")
        return
    numbers = [a["article"] for a in articles]
    if numbers != act.get("numbers", [f"čl. {n}" for n in range(1, act["expected"] + 1)]):
        raise SystemExit(f"{act['title']}: articles {numbers}")
    log, texts = [], {}
    for key in act.get("amendments", ()):
        texts[key.split()[0]] = amending_text(key, folder, offline)
    if texts:
        edits = json.loads((HERE / "amendments" / f"{bpk.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    issues = [act["issue"], *texts, *act.get("forms_only", ())]
    url, date, masthead, _ = ISSUES[act["issue"]]
    meta = {
        "title": act["title"], "jurisdiction": bpk.JURISDICTION, "rank": act.get("rank", "bylaw"),
        "gazette": f"{bpk.GAZETTE_NAME} " + ", ".join(issues),
        "published": {"issue": act["issue"], "date": date, "source": f"the issue's first page ({masthead})"},
        "source_urls": [ISSUES[n][0] for n in issues],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [
            f"Source: the whole issues on the Government's page ({bpk.LISTING}): "
            + "; ".join(f"{n} of {ISSUES[n][1]} (SHA-256 {ISSUES[n][3][:12]}…)" for n in issues)
            + f"; the act stands on PDF pages {act['pages'][0]}-{act['pages'][1]} of {act['issue']}. Recipe: "
            f"scripts/corpus/bpk_school_rulebooks.py; every letter and digit compared with the text layer. {len(divided)} words "
            f"divided at line ends joined; hyphens kept at a line end: {', '.join(kept) or 'none'}.",
            *([f"Edits applied ({len(log)}): " + "; ".join(log) + "."] if log else [])],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true")
    parser.add_argument("--show", choices=sorted(AMENDING))
    args = parser.parse_args()
    if args.show:
        slug = next(s for s, act in ACTS.items() if args.show in act.get("amendments", ()))
        print(amending_text(args.show, ROOT / "corpus" / bpk.JURISDICTION / slug, args.offline))
        return 0
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
