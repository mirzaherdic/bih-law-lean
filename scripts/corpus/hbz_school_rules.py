#!/usr/bin/env python3
"""Ingests the school rulebooks of Kanton 10 (Hercegbosanska županija): assessment, pupils with difficulties, matura, supervision,
advancement, enrolment, gifted pupils, art schools, support and discrimination (MH-3195).

  python3 scripts/corpus/hbz_school_rules.py [--offline] [--only SLUG] [--dump] [--amending]

Sources: the gazette pages on the page of the canton's ministry of education, or the whole issue in the Government's gazette
archive. All but two have the gazette's own text layer, read line by line and column by column. A paragraph starts at a printed
number ("(1)"), at a line set in from the column's edge or, in the acts set flush ("flush"), at a line that opens with a capital
after a short line ending in a full stop, colon or semicolon; "open" and "joined" name the lines that rule misreads, "headings" the
headings not set in bold. Every letter and digit is compared with the pages. "repairs" are words whose glyphs the layer drops, read
on the page image. Hyphens at line ends as in hbz_employment.py.
The two acts of 5/05 are scans without a text layer: transcribed by hand against the page images (transcribed/canton-10-<slug>-5-05.txt:
"# " title, four spaces a paragraph, "[[156L]]" the printed page and column). Annexes: transcribed/canton-10-<slug>-annexes.txt, the
lines arranged by hand, every letter and digit compared with the pages.
Amending acts are applied by amend.py (amendments/canton-10-<slug>.json).
--dump prints the articles before the amendments, --amending the amending acts' texts; --offline uses raw/.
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
from hbz_school_rules_acts import ACTS, FILES, PAGE  # noqa: E402
from hbz_school_rules_notes import NOTES  # noqa: E402

JURISDICTION, GAZETTE_NAME = hbz.JURISDICTION, hbz.GAZETTE_NAME
ARTICLE = re.compile(r"^Čl?anak (\d+[a-z]?)\.?$")
PART = re.compile(r"^(?:POGLAVLJE )?(?:[IVX]+\.|\d\. [A-ZČĆŽŠĐ]{2})")
NUMBERED = re.compile(r"^\((?:\d+|l)\)")
ITEM = re.compile(r"^(?:(?:[a-zčćžšđ]|\d{1,2})\) ?(?=\S)|\d{1,2}\. ?(?=\S)|[-–•] ?(?=\S))")
RUNNING = re.compile(r"^(?:(?:NARODNE NOVINE|HERCEGBOSANSKE ŽUPANIJE|Str\. \d+ - Broj \d+|\d{1,2}\. [a-zčšž]+ \d{4}\.) ?)+$")
END = ("Bosna i Hercegovina", "BOSNA I HERCEGOVINA", "Federacija Bosne i Hercegovine")


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    source = FILES[number]
    raw = usk.fetch(source["url"], folder / "raw" / f"NN-HBZ-{number.replace('/', '-').replace(' ', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != source["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {source['sha256']}")
    return raw


def clean(text: str, repairs: tuple) -> str:
    text = re.sub(r"\s+", " ", text.replace("ﬁ", "fi").replace("ﬂ", "fl"))
    for wrong, right in repairs:
        text = text.replace(wrong, right)
    return hbz.squeeze(re.sub(r"^--(?=\S)", "- ", text))


def page_lines(raw: bytes, first: int, last: int | None) -> list:
    """The pages' lines without the running headers, which some issues set as low as the columns' first line."""
    reader, writer = hbz.PdfReader(io.BytesIO(raw)), hbz.PdfWriter()
    for page in reader.pages[first:last]:
        writer.add_page(page)
    out = io.BytesIO()
    writer.write(out)
    return [(top, bottom, [line for line in lines if line.text.strip() and not (line.y > 745 and RUNNING.match(hbz.squeeze(line.text)))])
            for top, bottom, lines in hbz.pdf_text.page_lines(out.getvalue(), skip_white=True)]


def act_lines(number: str, raw: bytes, spec: dict, title: str) -> tuple[list, list]:
    """The pages, and the act's lines as (text, bold, indent, short) from the line after its title to its signature block."""
    first, last = FILES[number].get("pages", (1, None))
    pages = page_lines(raw, first - 1, last)
    out = []
    for _, _, lines in pages:
        for right in (False, True):
            column = [line for line in lines if (line.x0 >= 300) == right]
            if column:
                edge, far = min(line.x0 for line in column), max(line.x1 for line in column)
                out += [(clean(line.text, spec.get("repairs", ())), "Bold" in line.font_start, line.x0 - edge, line.x1 < far - 12) for line in column]
    ending = [spec["title_end"]] if isinstance(spec["title_end"], str) else list(spec["title_end"])
    starts = [i + len(ending) - 1 for i in range(len(out)) if [line[0] for line in out[i:i + len(ending)]] == ending]
    if len(starts) != 1:
        raise SystemExit(f"{title}: title line {spec['title_end']!r} found {len(starts)} times")
    start = starts[0] + (0 if spec.get("keep_last") else 1)
    end = next((i for i in range(start, len(out)) if out[i][0] in (*END, spec.get("end"))), None)
    if end is None:
        raise SystemExit(f"{title}: no signature block")
    return pages, out[start:end]


def parse(lines: list, act: dict) -> tuple[list[dict], list]:
    articles, hyphens = [], []
    part, section, title, current, short = "", "", None, None, False
    headings, unused = act.get("headings", ()), {*act.get("open", ()), *act.get("joined", ())}

    def named(key: str, text: str) -> bool:
        found = next((e for e in act.get(key, ()) if current and e[0] == current["article"][4:] and text.startswith(e[1])), None)
        unused.discard(found)
        return bool(found)

    for text, bold, indent, is_short in lines:
        m = ARTICLE.match(text) if indent > 40 or bold or text in act.get("articles", ()) else None
        before, short = short, is_short
        if m:
            current = {"article": f"čl. {m.group(1)}", "part": part, "section": section, "heading": "", "paragraphs": []}
            articles.append(current)
            title = "heading"
        elif text in act.get("sections", ()):
            section, title, current = text, "section", None
        elif title == "section":
            section = hbz.join(section, text, hyphens)
        elif bold and PART.match(text) or text in act.get("parts", ()):
            part, section, title, current = text, "", "part", None
        elif bold and title == "part":
            part = hbz.join(part, text, hyphens)
        elif title == "heading" and not current["paragraphs"] and (text in headings or bold and not NUMBERED.match(text) and not act.get("plain")):
            current["heading"] = hbz.join(current["heading"], text, hyphens) if current["heading"] else text
        elif current is None:
            raise SystemExit(f"{act['title']}: line {text!r} outside an article")
        else:
            title, paragraphs = None, current["paragraphs"]
            joined, opened = named("joined", text), named("open", text)
            item = ITEM.match(text) and not joined and (act.get("flush") or act.get("flush_items") or indent > 3.5)
            plain = re.match(r"[A-ZČĆŽŠĐ„“\"]", text) and (act.get("flush") and before and re.search(r"[.:;]$", paragraphs[-1]) if paragraphs else True)
            listed = paragraphs and named("lines", text)
            if not paragraphs or opened or not joined and not listed and (NUMBERED.match(text) or not item and (
                    plain if act.get("flush") else 3.5 < indent < 20 and not re.match(r"[a-zčćžšđ(]", text))):
                paragraphs.append(text)
            elif item or listed:
                paragraphs[-1] += "\n" + text
            else:
                head, _, last = paragraphs[-1].rpartition("\n")
                paragraphs[-1] = (head + "\n" if head else "") + hbz.join(last, text, hyphens)
    if unused:
        raise SystemExit(f"{act['title']}: lines not found: {sorted(unused)}")
    for article in articles:
        for key in ("part", "section", "heading"):
            if not article[key]:
                del article[key]
    return articles, hyphens


def letters(text: str) -> str:
    return re.sub(r"[\W_]+", "", text)


def check_words(lines: list, articles: list[dict], title: str) -> None:
    """Every letter and digit of the act's lines is in the articles in the same order."""
    built, part, section = "", "", ""
    for a in articles:
        if a.get("part", "") != part:
            part, section = a.get("part", ""), ""
            built += part
        if a.get("section", "") != section:
            section = a.get("section", "")
            built += section
        built += a["article"][4:] + a.get("heading", "") + "".join(a["paragraphs"])
    same(title, letters("".join(ARTICLE.sub(r"\1", line[0]) for line in lines)), letters(built))


def same(title: str, source: str, built: str) -> None:
    if source != built:
        k = next((i for i, (x, y) in enumerate(zip(source, built)) if x != y), min(len(source), len(built)))
        raise SystemExit(f"{title}: text differs from the pages at {source[max(0, k - 40):k + 40]!r} / {built[max(0, k - 40):k + 40]!r}")


def annexes(slug: str, act: dict, pages: list) -> list[dict]:
    """The annexes as arranged in the transcription; letters and digits compared with the pages from "annexes" on."""
    out = []
    for line in (HERE / "transcribed" / f"{JURISDICTION}-{slug}-annexes.txt").read_text(encoding="utf8").splitlines():
        if line.startswith("# "):
            name, _, heading = line[2:].partition(" | ")
            out.append({"article": name, **({"heading": heading} if heading else {}), "paragraphs": []})
        elif line.startswith("    "):
            out[-1]["paragraphs"].append(line.strip())
        elif line.strip():
            out[-1]["paragraphs"][-1] += "\n" + line.strip()
    start, end, *below = act["annexes"]   # "below": lines the layer gives after the next act's
    lines = []
    for _, _, page in pages:
        for right in (False, True):
            lines += [clean(line.text, ()) for line in page if (line.x0 >= 300) == right]
    first = next(i for i, line in enumerate(lines) if line.startswith(start))
    last = next((i for i in range(first, len(lines)) if lines[i] == end), len(lines))
    built = "".join(letters(a["article"] + a.get("heading", "") + "".join(a["paragraphs"])) for a in out)
    source = letters("".join(lines[first:last] + [line for line in lines[last:] if line in below]))
    if sorted(source) != sorted(built):
        raise SystemExit(f"{act['title']}: annexes: {len(source)} letters on the pages, {len(built)} in the transcription")
    return out


def transcribed(act: dict) -> list[dict]:
    """The articles of a hand transcription; lines before the first division (the preamble and the title) are left out."""
    articles, part = [], ""
    for line in (HERE / "transcribed" / act["transcribed"]).read_text(encoding="utf8").splitlines():
        if line.startswith("[[") or not line.strip():
            continue
        if line.startswith("# "):
            m = ARTICLE.match(line[2:])
            if m:
                articles.append({"article": f"čl. {m.group(1)}", **({"part": part} if part else {}), "paragraphs": []})
            elif PART.match(line[2:]):
                part = line[2:]
            elif articles:
                raise SystemExit(f"{act['title']}: title {line!r}")
        elif articles and line.startswith("    "):
            articles[-1]["paragraphs"].append(line.strip())
        elif articles:
            articles[-1]["paragraphs"][-1] += "\n" + line.strip()
    return articles


def base_articles(slug: str, act: dict, folder: Path, offline: bool) -> tuple[list[dict], str]:
    raw = fetch(act["base"], folder, offline)
    if "transcribed" in act:
        return transcribed(act), f"Text of {act['base']} from the transcription scripts/corpus/transcribed/{act['transcribed']}."
    pages, lines = act_lines(act["base"], raw, act, act["title"])
    articles, hyphens = parse(lines, act)
    check_words(lines, articles, act["title"])
    articles, divisions, compounds = hbz.dehyphenated(articles, hyphens, zdk_health.inline_words(pages), act)
    for article in articles:   # a repair that a line end divided
        article["paragraphs"] = ["\n".join(clean(line, act.get("repairs", ())) for line in p.split("\n")) for p in article["paragraphs"]]
    read = (f"Text of {act['base'].split()[0]} as extracted, every letter and digit compared with the pages; {len(divisions)} words divided at "
            f"line ends joined, compounds kept: {', '.join(compounds) or 'none'}.")
    if "annexes" in act:
        articles += annexes(slug, act, pages)
        read += f" Annexes arranged in scripts/corpus/transcribed/{JURISDICTION}-{slug}-annexes.txt, compared with the pages."
    return articles, read


def amending_text(number: str, spec: dict, folder: Path, offline: bool) -> str:
    pages, lines = act_lines(number, fetch(number, folder, offline), spec, number)
    text, hyphens = "", []
    for line, *_ in lines:
        text = hbz.join(text, line, hyphens) if text else line
    words = hbz.hbz.combined_words(zdk_health.inline_words(pages), hyphens)
    return zdk_health.dehyphenate([text], hyphens, words, {"title": number, **spec})[0][0]


def build(slug: str, offline: bool, dump: bool, amending: bool) -> None:
    act, folder = ACTS[slug], ROOT / "corpus" / JURISDICTION / slug
    texts = {n: amending_text(n, spec, folder, offline) for n, spec in act.get("amendments", {}).items()}
    if amending:
        for number, text in texts.items():
            print(f"\n## {slug} {number}\n{text}")
        return
    articles, read = base_articles(slug, act, folder, offline)
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
    if [a["article"][4:] for a in articles if a["article"].startswith("čl. ")] != [str(n) for n in range(1, act["expected"] + 1)]:
        raise SystemExit(f"{act['title']}: articles {[a['article'] for a in articles]}")
    if dump:
        return
    log = []
    if texts:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {n.split()[0]: text for n, text in texts.items()})
        log = amend.apply(articles, edits)
    numbers = [act["base"], *texts]
    base = FILES[act["base"]]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(n.split()[0] for n in numbers),
        "published": {"issue": act["base"].split()[0], "date": base["date"], "source": f"{base['url'] if 'pages' in base else PAGE} ({base['dated_by']})"},
        "source_urls": [FILES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [
            f"Source: gazette pages on the ministry's page ({PAGE}) or the whole issue in the Government's gazette archive: "
            + "; ".join(f"{n.split()[0]} of {FILES[n]['date']} (SHA-256 {FILES[n]['sha256'][:12]}…)" for n in numbers) + ". "
            + read + " Recipe: scripts/corpus/hbz_school_rules.py.",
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
    parser.add_argument("--amending", action="store_true")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, args.dump, args.amending)
    return 0


if __name__ == "__main__":
    sys.exit(main())
