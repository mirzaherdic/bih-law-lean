#!/usr/bin/env python3
"""Ingests the social protection, employment mediation, child and maternity allowance acts of Kanton 10
(Hercegbosanska županija; MH-3053), and the bylaws under the social protection law (hbz_social_protection_bylaws_acts.py; MH-3304).

  python3 scripts/corpus/hbz_social_protection.py [--offline] [--only SLUG] [--dump] [--amending]

Sources: the gazette pages published on the page of the canton's ministry of labour, health, social protection and displaced
persons (extracts of whole issues, headers with number and date). All but one have the gazette's own text layer:
pdf_text.page_lines; a line set in from the column's edge starts a paragraph, a printed label ("(1)", "a)", "1.", "-") a
paragraph or a list item, every other line continues the one before; in the acts of 1/13, whose paragraphs are set flush
("flush"), a line that opens with a capital after a full stop or colon starts one. Every letter and digit is compared with
the pages. Hyphens at line ends as in hbz_employment.py.
The law of 5/98 is a scan whose layer is poor OCR: transcribed by hand against the page images
(scripts/corpus/transcribed/canton-10-zakon-o-socijalnoj-skrbi-5-98.txt; "# " title, four spaces a paragraph, "[[132L]]" the
printed page and column).
The bylaws of MH-3304 ("labels") are read by the printed labels alone (parse_labelled), as their columns are set in several ways; the
annexes they print as images are transcribed ("annexes": "# Prilog I | title", paragraphs separated by an empty line).
Amending acts are applied by amend.py (scripts/corpus/amendments/canton-10-<slug>.json).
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
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_health  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from hbz_social_protection_acts import ACTS, FILES, PAGE  # noqa: E402
from hbz_social_protection_bylaws_acts import ARCHIVE, BYLAW_FILES, BYLAW_NOTES, BYLAWS  # noqa: E402
from hbz_social_protection_notes import NOTES  # noqa: E402

ACTS, FILES, NOTES = {**ACTS, **BYLAWS}, {**FILES, **BYLAW_FILES}, {**NOTES, **BYLAW_NOTES}

JURISDICTION, GAZETTE_NAME = hbz.JURISDICTION, hbz.GAZETTE_NAME
ARTICLE = re.compile(r"^(?:Član(?:ak|ka)\.? (\d+[a-z]?)\.?|([IVX]+)\.)$")
PART = re.compile(r"^(?:[IVX]+(?:\.| ?-| (?=[A-ZČĆŽŠĐ]{3}))|1-) ?[A-ZČĆŽŠĐ]")
SECTION = re.compile(r"^\d+\. [A-ZČĆŽŠĐ]")
NUMBERED = re.compile(r"^\(\d+\)")
ITEM = re.compile(r"^(?:(?:[a-zčćžšđ]|\d{1,2})[.)] ?(?=\S)|[-–•] )")
squeeze = hbz.squeeze


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    source = FILES[number]
    raw = usk.fetch(source["url"], folder / "raw" / f"NN-HBZ-{number.replace('/', '-').replace(' ', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != source["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {source['sha256']}")
    return raw


def selected(raw: bytes, pages: tuple) -> bytes:
    """A PDF of the given pages (from 1) of a whole issue."""
    reader, writer, out = pdf_text.pypdf.PdfReader(io.BytesIO(raw)), pdf_text.pypdf.PdfWriter(), io.BytesIO()
    for n in pages:
        writer.add_page(reader.pages[n - 1])
    writer.write(out)
    return out.getvalue()


def act_lines(number: str, raw: bytes, spec: dict, title: str) -> tuple[list, list]:
    """The pages, and the act's lines as (text, bold, indent) from the line after its title to its signature block."""
    source = FILES[number]
    if "pages" in source:
        raw = selected(raw, source["pages"])
    pages = [(top, bottom, [line for line in lines if line.y < source.get("top", 765) and line.text.strip()])
             for top, bottom, lines in pdf_text.page_lines(raw, skip_white=True)]
    out = []
    for _, _, lines in pages:
        for right in (False, True):
            column = [line for line in lines if (line.x0 >= 300) == right]
            if column:
                edge = min(line.x0 for line in column)
                out += [(squeeze(line.text).replace("\ufb01", "fi"), "Bold" in line.font_start, line.x0 - edge) for line in column]
    starts = [i for i, (text, bold, _) in enumerate(out) if text == spec["title_end"] and bold]
    if len(starts) != 1:
        raise SystemExit(f"{title}: title line {spec['title_end']!r} found {len(starts)} times")
    start = starts[0] + 1
    end = next((i for i in range(start, len(out)) if out[i][0] in ("Bosna i Hercegovina", "Federacija Bosne i Hercegovine")), None)
    if end is None:
        raise SystemExit(f"{title}: no signature block")
    return pages, out[start:end]


def parse(lines: list, act: dict) -> tuple[list[dict], list]:
    articles, hyphens = [], []
    part, title, current, after = "", None, None, None
    for text, bold, indent in lines:
        m = ARTICLE.match(text) if bold and indent > 40 else None
        if m:
            current = {"article": f"čl. {m.group(1) or m.group(2)}", "part": part, "heading": "", "paragraphs": []}
            articles.append(current)
            title = "heading"
        elif bold and PART.match(text):
            part, title, current = text, "part", None
        elif bold and title == "part":
            part = hbz.join(part, text, hyphens)
        elif bold and title == "heading":
            current["heading"] = hbz.join(current["heading"], text, hyphens) if current["heading"] else text
        elif bold or current is None:
            raise SystemExit(f"{act['title']}: line {text!r} outside an article")
        else:
            title, paragraphs = None, current["paragraphs"]
            inset = 3.5 < indent < 17
            listed = any(text.startswith(b) for a, b in act.get("lines", ()) if a == current["article"][4:])
            opens = not paragraphs or (NUMBERED.match(text) and inset) or (
                not (ITEM.match(text) and inset) and not re.match(r"[a-zčćžšđ(]", text) and not listed and (
                    act.get("flush") and indent < 3.5 and re.match(r"[A-ZČĆŽŠĐ]", text) and re.search(r"[.:;]$", paragraphs[-1]) or not act.get("flush") and inset))
            if opens:
                paragraphs.append(text)
            elif listed or 3.5 < indent < 24 and ITEM.match(text):
                paragraphs[-1] += "\n" + text
            else:
                head, _, last = paragraphs[-1].rpartition("\n")
                joined = last + text if last.endswith("%-") else hbz.join(last, text, hyphens)   # "100%-" / "tnom"
                paragraphs[-1] = (head + "\n" if head else "") + joined
    for article in articles:
        for key in ("part", "heading"):
            if not article[key]:
                del article[key]
    return articles, hyphens


def parse_labelled(lines: list, act: dict) -> tuple[list[dict], list]:
    """parse() for acts whose printed labels alone show the structure: "(1)" opens a paragraph, a line that matches act["labels"] (or
    is listed in "lines") is an item, every other line continues the one before; "opens" lists unnumbered later paragraphs."""
    articles, hyphens = [], []
    part = section = ""
    title = current = None
    item, parts, sections = re.compile(act["labels"]), re.compile(act.get("part", "$^")), re.compile(act.get("section", "$^"))
    for text, bold, indent in lines:
        text = re.sub(r"^-- ?", "- ", text)
        m = ARTICLE.match(text) if bold and indent > 40 else None
        if m:
            current = {"article": f"čl. {m.group(1) or m.group(2)}", "part": part, "section": section, "heading": "", "paragraphs": []}
            articles.append(current)
            title = "heading"
        elif bold and sections.match(text):
            section, title = text, "section"
        elif bold and parts.match(text):
            part, section, title = text, "", "part"
        elif bold and title == "part":
            part = hbz.join(part, text, hyphens)
        elif bold and title == "section":
            section = hbz.join(section, text, hyphens)
        elif title == "heading" and (bold or text in act.get("plain_headings", ())):
            current["heading"] = hbz.join(current["heading"], text, hyphens) if current["heading"] else text
        elif title in ("part", "section") or current is None:
            raise SystemExit(f"{act['title']}: line {text!r} outside an article")
        else:
            title, paragraphs, number = None, current["paragraphs"], current["article"][4:]
            if not paragraphs or NUMBERED.match(text) or any(text.startswith(b) for a, b in act.get("opens", ()) if a == number):
                paragraphs.append(text)
            elif item.match(text) or any(text.startswith(b) for a, b in act.get("lines", ()) if a == number):
                paragraphs[-1] += "\n" + text
            else:
                head, _, last = paragraphs[-1].rpartition("\n")
                paragraphs[-1] = (head + "\n" if head else "") + hbz.join(last, text, hyphens)
    for article in articles:
        for key in ("part", "section", "heading"):
            if not article[key]:
                del article[key]
        for a, b in act.get("line_ends", ()):   # an address or "i/ili" broken at a line end without a hyphen
            article["paragraphs"] = [p.replace(a, b) for p in article["paragraphs"]]
    return articles, hyphens


def annexes(act: dict) -> list[dict]:
    """The transcribed annexes: "# name | title", then paragraphs separated by an empty line."""
    out = []
    for block in re.split(r"\n\s*\n", (HERE / "transcribed" / act["annexes"]).read_text(encoding="utf8").strip()):
        if block.startswith("# "):
            name, _, heading = block[2:].partition(" | ")
            out.append({"article": name, "heading": heading, "paragraphs": []})
        else:
            out[-1]["paragraphs"].append(block)
    return out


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
    source = "".join(ARTICLE.sub(lambda m: m.group(1) or m.group(2), text) if bold and indent > 40 else text for text, bold, indent in lines)
    if letters(source) != letters(built):
        raise SystemExit(f"{title}: text differs from the pages")


def transcribed(act: dict) -> list[dict]:
    """The articles of a transcription; a line before the first division (the preamble and the act's title) is left out."""
    articles, part, section = [], "", ""
    for line in (HERE / "transcribed" / act["transcribed"]).read_text(encoding="utf8").splitlines():
        if line.startswith("[[") or not line.strip():
            continue
        if line.startswith("# "):
            text = line[2:]
            m = re.match(r"^Čl?anak (\d+)\.$", text)
            if m:
                article = {"article": f"čl. {m.group(1)}", "part": part, "paragraphs": []}
                if section:
                    article["section"] = section
                articles.append(article)
            elif PART.match(text):
                part, section = text, ""
            elif SECTION.match(text):
                section = text
            elif part:
                raise SystemExit(f"{act['title']}: title {text!r}")
        elif line.startswith("    ") or not articles:
            if articles:
                articles[-1]["paragraphs"].append(line.strip())
        elif ITEM.match(line) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + line.strip()
        else:
            raise SystemExit(f"{act['title']}: line {line!r}")
    return articles


def base_articles(act: dict, folder: Path, offline: bool) -> tuple[list[dict], str]:
    raw = fetch(act["base"], folder, offline)
    if "transcribed" in act:
        return transcribed(act), f"Text of {act['base']} from the transcription scripts/corpus/transcribed/{act['transcribed']}."
    pages, lines = act_lines(act["base"], raw, act, act["title"])
    articles, hyphens = (parse_labelled if "labels" in act else parse)(lines, act)
    check_words(lines, articles, act["title"])
    articles, divisions, compounds = hbz.dehyphenated(articles, hyphens, zdk_health.inline_words(pages), act)
    if "annexes" in act:
        articles += annexes(act)
    return articles, (f"Text of {act['base']} as extracted, every letter and digit compared with the pages; {len(divisions)} words divided at "
                      f"line ends joined, compounds kept: {', '.join(compounds) or 'none'}.")


def amending_text(number: str, spec: dict, folder: Path, offline: bool) -> str:
    pages, lines = act_lines(number, fetch(number, folder, offline), spec, number)
    text, hyphens = "", []
    for line, _, _ in lines:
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
    articles, read = base_articles(act, folder, offline)
    if [a["article"][4:] for a in articles if a["article"].startswith("čl.")] != act["expected"]:
        raise SystemExit(f"{act['title']}: articles {[a['article'] for a in articles]}")
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        return
    log = []
    if texts:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {n.split()[0]: text for n, text in texts.items()})
        log = amend.apply(articles, edits)
    if act.get("repealed"):
        gone = {a["article"] for a in articles if not a["paragraphs"]}
        if gone != set(act["repealed"]):
            raise SystemExit(f"{act['title']}: articles without text {sorted(gone ^ set(act['repealed']))} not as 'repealed' says")
        for name, spec in act["repealed"].items():
            if spec["footnote"] not in texts[spec["by"].split()[0]]:
                raise SystemExit(f"{act['title']}: {name}: {spec['footnote']!r} not in the amending act")
    numbers = [act["base"], *texts]
    base = FILES[act["base"]]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": act.get("rank", "bylaw"),
        "gazette": f"{GAZETTE_NAME} " + ", ".join(n.split()[0] for n in numbers),
        "published": {"issue": act["base"].split()[0], "date": base["date"], "source": f"{ARCHIVE if base.get('archive') else PAGE} ({base['dated_by']})"},
        "source_urls": [FILES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"repealed": act["repealed"]} if act.get("repealed") else {}),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [
            (f"Source: the gazette's whole issue in the Government's archive ({ARCHIVE}): " if base.get("archive") else f"Source: gazette pages on the ministry's page ({PAGE}): ")
            + "; ".join(f"{n.split()[0]} of {FILES[n]['date']} (SHA-256 {FILES[n]['sha256'][:12]}…{', pp. ' + '-'.join(map(str, FILES[n]['pages'])) + ' of the whole issue, ' + ARCHIVE if FILES[n].get('archive') else ''})" for n in numbers) + ". "
            + read + " Recipe: scripts/corpus/hbz_social_protection.py.",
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
