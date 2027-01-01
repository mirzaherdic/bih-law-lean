#!/usr/bin/env python3
"""Ingests the rulebooks of Kanton 10 (Hercegbosanska županija) on adult education, accreditation, diplomas, the fee for the
recognition of foreign certificates and the professional exams of teachers (MH-3196).

  python3 scripts/corpus/hbz_education_bylaws.py [--offline] [--only SLUG] [--dump]

Sources: the gazette pages on the page of the canton's ministry of education, with the gazette's own text layer; the amending act
4/21, a scan there, is read from the whole issue in the Government's gazette archive. A paragraph starts at a printed number
("(1)"), at a line set in from the column's edge or, in the acts set flush ("flush"), at a line that opens with a capital after a
short line ending in a stop. "open" and "joined" name the lines this rule misreads (each read on the page), "lines" the list
items printed without a label, "split" the items printed on the line of the item before. Every letter and digit is compared with the pages. The issues of 2022 draw the ligature 'fi' with a
glyph the layer gives as 'i': "LIGATURES" restores it, read on the page renderings. Line-end hyphens as in hbz_employment.py.
--dump prints the articles and, in the flush acts, every line that might start a paragraph; --offline uses raw/.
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
import hbz_employment as hbz  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_health  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from hbz_education_bylaws_acts import ACTS, FILES, PAGE  # noqa: E402
from hbz_education_bylaws_notes import NOTES  # noqa: E402

ARTICLE = re.compile(r"^Članak (\d+)\.(?: (\(.*\)))?$")
PART = re.compile(r"^[IVX]+\. [A-ZČĆŽŠĐ]{2}")
NUMBERED = re.compile(r"^\(?\d+\)")
ITEM = re.compile(r"^(?:\([a-z]\) |(?:[a-zčćžšđ]|\d{1,2})\) ?(?=\S)|\d{1,2}\. |\d\.\d |[-–−•] ?(?=\S))")
RUNNING = re.compile(r"^(?:(?:NARODNE NOVINE|HERCEGBOSANSKE ŽUPANIJE|Str\. \d+ - Broj \d+|\d{1,2}\. [a-zčšž]+ \d{4}\.) ?)+$")
END = ("Bosna i Hercegovina", "Federacija Bosne i Hercegovine")
LIGATURES = tuple((re.compile(wrong), right) for wrong, right in (
    (r"kvaliikac", "kvalifikac"), (r"klasiikac", "klasifikac"), (r"\bdeinir", "definir"), (r"\bizičk", "fizičk"),
    (r"\binanc", "financ"), (r"\bproil", "profil"), (r"graičk", "grafičk")))


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    source = FILES[number]
    raw = usk.fetch(source["url"], folder / "raw" / f"NN-HBZ-{number.replace('/', '-').replace(' ', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != source["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {source['sha256']}")
    return raw


def clean(text: str, spec: dict) -> str:
    text = hbz.squeeze(text.replace("ﬁ", "fi").replace("ﬂ", "fl"))
    for wrong, right in LIGATURES if spec.get("ligatures") else ():
        text = wrong.sub(right, text)
    return text


def page_lines(raw: bytes, first: int, last: int | None) -> list:
    """The pages' lines without the running headers."""
    reader, writer = hbz.PdfReader(io.BytesIO(raw)), hbz.PdfWriter()
    for page in reader.pages[first:last]:
        writer.add_page(page)
    out = io.BytesIO()
    writer.write(out)
    return [(top, bottom, [line for line in lines if line.text.strip() and not (line.y > 775 and RUNNING.match(hbz.squeeze(line.text)))])
            for top, bottom, lines in hbz.pdf_text.page_lines(out.getvalue(), skip_white=True)]


def act_lines(number: str, raw: bytes, spec: dict) -> tuple[list, list]:
    """The pages, and the act's lines as (text, bold, indent, short), from the line after its title to its signature block."""
    first, last = FILES[number].get("pages", (1, None))
    pages, out = page_lines(raw, first - 1, last), []
    for _, _, lines in pages:
        for right in (False, True):
            column = [line for line in lines if (line.x0 >= 297) == right]
            if column:
                edge, far = min(line.x0 for line in column), max(line.x1 for line in column)
                out += [(clean(line.text, spec), "Bold" in line.font_start, line.x0 - edge, line.x1 < far - 14) for line in column]
    starts = [i for i, line in enumerate(out) if line[0] == spec["title_end"] and line[1]]
    if len(starts) != 1:
        raise SystemExit(f"{number}: title line {spec['title_end']!r} found {len(starts)} times")
    end = next(i for i in range(starts[0], len(out)) if out[i][0] in END)
    return pages, out[starts[0] + 1:end]


def parse(lines: list, act: dict) -> tuple[list[dict], list, list[str]]:
    articles, hyphens, doubtful = [], [], []
    part, title, current, short = "", None, None, False
    unused = {(key, *entry) for key in ("open", "joined", "lines") for entry in act.get(key, ())}

    def named(key: str, text: str) -> bool:
        found = next((e for e in act.get(key, ()) if e[0] == current["article"][4:] and text.startswith(e[1])), None)
        unused.discard((key, *(found or ())))
        return bool(found)

    for text, bold, indent, is_short in lines:
        m = ARTICLE.match(text) if bold else None
        before, short = short, is_short
        if m:
            current = {"article": f"čl. {m[1]}", "part": part, "heading": m[2] or "", "paragraphs": []}
            articles.append(current)
            title = None if m[2] else "heading"
        elif bold and PART.match(text):
            part, title = text, "part"
        elif bold and title == "part":
            part = hbz.join(part, text, hyphens)
        elif current is None:
            raise SystemExit(f"{act['title']}: line {text!r} outside an article")
        elif title == "heading" and not current["paragraphs"] and (
                text.startswith("(") and not NUMBERED.match(text) or current["heading"] and not current["heading"].endswith(")")):
            current["heading"] = hbz.join(current["heading"], text, hyphens) if current["heading"] else text
        else:
            title, paragraphs = None, current["paragraphs"]
            joined, opened, listed = named("joined", text), named("open", text), named("lines", text)
            number = NUMBERED.match(text) and not (ITEM.match(text) and text[0] != "(")
            item = not joined and (listed or ITEM.match(text))
            capital = re.match(r"[A-ZČĆŽŠĐ]", text)
            if act.get("flush"):
                start = before and capital and paragraphs and re.search(r"[.:;]$", paragraphs[-1])
                if capital and paragraphs and re.search(r"[.:;]$", paragraphs[-1]) and not opened and not joined:
                    doubtful.append(f"{current['article']} {'¶' if start else '·'} {paragraphs[-1][-45:]!r} | {text!r}")
            else:
                start = 10 < indent < 20 and not re.match(r"[a-zčćžšđ]", text)
            if not paragraphs or opened or not joined and (number or start and not item):
                paragraphs.append(text)
            elif item:
                paragraphs[-1] += "\n" + text
            else:
                head, _, last = paragraphs[-1].rpartition("\n")
                merged = last + text if last.endswith("/") else hbz.join(last, text, hyphens)
                paragraphs[-1] = (head + "\n" if head else "") + merged
    for number, item in act.get("split", ()):
        article = next(a for a in articles if a["article"] == f"čl. {number}")
        if sum(p.count(" " + item) for p in article["paragraphs"]) != 1:
            raise SystemExit(f"{act['title']}: čl. {number}: item {item!r} not found once")
        article["paragraphs"] = [p.replace(" " + item, "\n" + item) for p in article["paragraphs"]]
    if unused:
        raise SystemExit(f"{act['title']}: lines not found: {sorted(unused)}")
    for article in articles:
        for key in ("part", "heading"):
            if not article[key]:
                del article[key]
    return articles, hyphens, doubtful


def check_words(lines: list, articles: list[dict], title: str) -> None:
    """Every letter and digit of the act's lines is in the articles in the same order."""
    built, part = "", ""
    for a in articles:
        if a.get("part", "") != part:
            part = a["part"]
            built += part
        built += "Članak" + a["article"][4:] + a.get("heading", "") + "".join(a["paragraphs"])
    source, built = (re.sub(r"[\W_]+", "", text) for text in ("".join(line[0] for line in lines), built))
    if source != built:
        k = next((i for i, (x, y) in enumerate(zip(source, built)) if x != y), min(len(source), len(built)))
        raise SystemExit(f"{title}: text differs from the pages at {source[max(0, k - 40):k + 40]!r} / {built[max(0, k - 40):k + 40]!r}")


def amending_text(number: str, spec: dict, folder: Path, offline: bool) -> str:
    pages, lines = act_lines(number, fetch(number, folder, offline), spec)
    text, hyphens = "", []
    for line, *_ in lines:
        text = hbz.join(text, line, hyphens) if text else line
    words = hbz.hbz.combined_words(zdk_health.inline_words(pages), hyphens)
    return zdk_health.dehyphenate([text], hyphens, words, {"title": number, **spec})[0][0]


def build(slug: str, offline: bool, dump: bool) -> None:
    act, folder = ACTS[slug], ROOT / "corpus" / hbz.JURISDICTION / slug
    pages, lines = act_lines(act["base"], fetch(act["base"], folder, offline), act)
    articles, hyphens, doubtful = parse(lines, act)
    check_words(lines, articles, act["title"])
    articles, divisions, compounds = hbz.dehyphenated(articles, hyphens, zdk_health.inline_words(pages), act)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["expected"] + 1)]:
        raise SystemExit(f"{act['title']}: articles {[a['article'] for a in articles]}")
    log, texts = [], {n: amending_text(n, spec, folder, offline) for n, spec in act.get("amendments", {}).items()}
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        print("\n".join(["\nLines to read:", *doubtful, "Divisions: " + ", ".join(divisions), "Compounds: " + ", ".join(compounds), *texts.values()]))
        return
    if texts:
        edits = json.loads((HERE / "amendments" / f"{hbz.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    numbers = [act["base"], *texts]
    issues, base = [n.split()[0] for n in numbers], FILES[act["base"]]
    meta = {
        "title": act["title"], "jurisdiction": hbz.JURISDICTION, "rank": "bylaw",
        "gazette": f"{hbz.GAZETTE_NAME} " + ", ".join(issues),
        "published": {"issue": issues[0], "date": base["date"], "source": f"{PAGE} ({base['dated_by']})"},
        "source_urls": [FILES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [
            f"Source: gazette pages on the ministry's page ({PAGE})" + ("; 4/21 from the Government's gazette archive" if texts else "") + ": "
            + "; ".join(f"{n.split()[0]} of {FILES[n]['date']} (SHA-256 {FILES[n]['sha256'][:12]}…)" for n in numbers)
            + f". Text as extracted, every letter and digit compared with the pages; {len(divisions)} words divided at line ends joined, "
            f"compounds kept: {', '.join(compounds) or 'none'}. Recipe: scripts/corpus/hbz_education_bylaws.py.",
            *([f"Edits applied ({len(log)}): " + "; ".join(log) + "."] if log else [])],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
