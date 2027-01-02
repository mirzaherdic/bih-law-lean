#!/usr/bin/env python3
"""Ingests the rulebooks of Zeničko-dobojski kanton on pupils (discipline, enrolment, matura, assessment, inclusion,
documentation, excursions, practical work) and on the recognition of foreign certificates (MH-3205).

  python3 scripts/corpus/zdk_pupil_bylaws.py [--offline] [--only SLUG] [--dump]

Source: the Bosnian edition of the whole issues of Službene novine ZDK on zdk.ba. Only the PDF pages an act stands on are
read (ACTS "pages"). The reading is zdk_education.py's (lines joined, hyphens at line ends decided, articles split, every
word of the cut text compared with the articles); here the act is cut from its first article or division title to its
signature, since ministries print titles and signatures in many forms. An act's settings are in zdk_pupil_bylaws_acts.py:
"edits" are layout repairs (article, text as joined, text as on the page), each found exactly once and each changing only
line breaks, spaces, hyphens, cell separators " | " or the order of a table's cells (check_edit).
Further settings: "first" and "end" (where the act begins and ends, if not at the usual lines), "drop" (lines that are not
its text), "gaps" (an article number the gazette leaves out), "moves" (a text box the text layer gives in the wrong place),
"titles" (an article's title read as its first paragraph, for a full stop after the bracket), "item_lines" and "table"
(lists and a table whose rows are run together), "amendments" (issues whose edits in amendments/ are applied; there
"divided" lists the words broken at a line end and "translate" asks for the old fonts' letters), "printed" (the gazette's
page numbers) and "expected" (the count of articles).
The forms printed after the signatures are left out. --dump prints the articles; --offline uses the issues in raw/.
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
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402
import zdk_health  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from pypdf import PdfReader, PdfWriter  # noqa: E402
from zdk_pupil_bylaws_acts import ACTS, CHECK, ISSUES, NOTES  # noqa: E402

# an article number the gazette leaves out: the sequence is checked as if it stood there ("gaps": (number, after which))
_check_sequence = zdk.check_sequence


def sequence_check(act: dict):
    def check(articles: list[dict]) -> list[str]:
        filled = []
        for a in articles:
            filled.append(a)
            filled += [{"article": gap, "paragraphs": ["(gap)"]} for gap, after in act.get("gaps", ()) if a["article"] == after]
        return _check_sequence(filled)
    return check


# split_articles has its own sequence check, which knows no gap; the one above runs after it on every act
zdk.split_articles = lambda lines, **options: fetch_act.split_articles(lines, allow_irregular=True, **options)
RECIPE = Path(__file__).name   # zdk_other_education_bylaws.py reads its acts with this module
FIRST = re.compile(r"^(Član 1\.|DIO |POGLAVLJE |I(?:\.| |-)+[A-ZČĆŽŠĐ]{3})")


def issue_url(number: str) -> str:
    return zdk.SITE + str(ISSUES[number]["id"])


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    issue = ISSUES[number]
    raw = usk.fetch(issue_url(number), folder / "raw" / issue["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != issue["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {issue['sha256']}")
    return raw


def pages_of(raw: bytes, pages: tuple[int, int]) -> bytes:
    reader, writer = PdfReader(io.BytesIO(raw)), PdfWriter()
    for page in reader.pages[pages[0] - 1:pages[1]]:
        writer.add_page(page)
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


def cut(lines: list[str], act: dict) -> list[str]:
    """From the first article (or the division title above it) after the act's item number to the signature."""
    start = next(i for i, line in enumerate(lines) if line == act["item"])
    start = next(i for i in range(start, len(lines)) if re.match(act.get("first", FIRST), lines[i]))
    end = next(i for i in range(start, len(lines)) if re.match(act.get("end", r"^Broj:"), lines[i]))
    drop = list(act.get("drop", ()))
    out = []
    for line in lines[start:end]:
        if line in drop:
            drop.remove(line)
        else:
            out.append(re.sub(r"^Član(\d+\.)$", r"Član \1", line))   # 'Član5.' (10/18)
    if drop:
        raise SystemExit(f"{act['title']}: lines to drop not found: {drop}")
    act["starts"] = (out[0],)   # where zdk_education.check_words begins: nothing stands above the first title
    return out


zdk.cut = cut


def bare(text: str) -> str:
    return re.sub(r"[\W_]+", "", text)


def check_edit(title: str, edit: tuple[str, str, str]) -> None:
    """A layout repair keeps every letter and digit; a table may only reorder them."""
    _, old, new = edit
    if sorted(bare(old)) != sorted(bare(new)):
        raise SystemExit(f"{title}: the repair {old[:60]!r} changes the text")


def repair(articles: list[dict], act: dict) -> None:
    for edit in act.get("edits", ()):
        check_edit(act["title"], edit)
        name, old, new = edit
        paragraphs = next(a for a in articles if a["article"] == name)["paragraphs"]
        joined = "\f".join(paragraphs)
        if joined.count(old) != 1:
            raise SystemExit(f"{act['title']}: {name}: {old[:70]!r} found {joined.count(old)} times")
        paragraphs[:] = joined.replace(old, new).split("\f")


def lay_out(articles: list[dict], act: dict) -> None:
    """The repairs a page needs as a whole, none of which changes a letter: "moves" (a text box the layout step read after
    another article: article, its start, the article it stands in), "item_lines" (a list printed one item a line without marks:
    article, its start) and "table" (article, its start, the rows with ' | ' between cells)."""
    of = {a["article"]: a["paragraphs"] for a in articles}

    def find(name: str, start: str) -> int:
        found = [k for k, p in enumerate(of[name]) if f"\n{start}" in p]
        if len(found) != 1 or of[name][found[0]].count(f"\n{start}") != 1:
            raise SystemExit(f"{act['title']}: {name}: no single line {start!r}")
        return found[0]
    for name, title in act.get("titles", ()):
        if of[name][0] != title:
            raise SystemExit(f"{act['title']}: {name}: {title!r} is not its first line")
        next(a for a in articles if a["article"] == name)["heading"] = of[name].pop(0)
    for name, start, to in act.get("moves", ()):
        k = find(name, start)
        of[name][k], moved = of[name][k].split(f"\n{start}")
        of[to][-1] += f"\n{start}{moved}"
    for name, start in act.get("item_lines", ()):
        k = find(name, start)
        head, items = of[name][k].split(f"\n{start}")
        of[name][k] = f"{head}\n" + re.sub(r", (?=[A-ZČĆŽŠĐ])", ",\n", start + items)
    if "table" in act:
        name, start, rows = act["table"]
        k = find(name, start)
        head, text = of[name][k].split(f"\n{start}")
        if bare(start + text) != bare("".join(rows)):
            raise SystemExit(f"{act['title']}: {name}: the rows do not hold the table's text")
        of[name][k] = "\n".join([head, *rows])


def build(slug: str, offline: bool, dump: bool) -> None:
    act, folder = ACTS[slug], ROOT / "corpus" / zdk.JURISDICTION / slug
    old_issue = int(act["issue"].split("/")[1]) < 20
    act = {"translate": zdk_health.TRANSLATE if old_issue else None, **act}
    zdk.check_sequence = sequence_check(act)
    articles, report = zdk.act_articles(pages_of(fetch(act["issue"], folder, offline), act["pages"]), act)
    repair(articles, act)
    lay_out(articles, act)
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        print("\nJoined:", *report["joined"], sep="\n  ")
        print("\nHyphens:", *(f"{k}: {', '.join(v)}" for k, v in report["hyphens"].items()), sep="\n  ")
        return
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts = {}
    for number, spec in act.get("amendments", {}).items():
        raw = pages_of(fetch(number, folder, offline), spec["pages"])
        translate = zdk_health.TRANSLATE if int(number.split("/")[1]) < 20 or spec.get("translate") else None
        lines, hyphens = usk.joined_lines(zdk.page_lines(raw, None, translate))
        texts[number] = " ".join(" ".join(usk.rejoin(cut(lines, spec), hyphens)[0]).split())
        for word in spec.get("divided", ()):   # a word of the amending act broken at a line end, after a hyphen or a slash
            if word not in texts[number]:
                raise SystemExit(f"{slug}: {number}: {word!r} is not in the amending act")
            texts[number] = texts[number].replace(word, re.sub(r"-|(?<=/) ", "", word))
    log = []
    if texts:
        edits = json.loads((HERE / "amendments" / f"{zdk.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    issue, numbers = ISSUES[act["issue"]], [act["issue"], *texts]
    hyphens = report["hyphens"]
    kept = sorted(set(hyphens["compound (printed inside a line)"] + hyphens["compound (listed)"]))
    divided = len(set(hyphens["divided (joined word inside a line)"] + hyphens["divided (listed)"]))
    meta = {
        "title": act["title"], "jurisdiction": zdk.JURISDICTION, "rank": "bylaw",
        "gazette": f"{zdk.GAZETTE_NAME} " + ", ".join(numbers),
        "published": {"issue": act["issue"], "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_urls": [issue_url(n) for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": [
            f"{zdk.GAZETTE_NAME} {act['issue']} ({issue['date']}), item {act['item'].rstrip('.')}, p. {act['printed']}."
            + (f" {', '.join(texts)} applied by scripts/corpus/amend.py from scripts/corpus/amendments/{zdk.JURISDICTION}-{slug}.json, "
               "every inserted text found word for word in the amending act." if texts else ""),
            *NOTES[slug][1], CHECK.format(found=NOTES[slug][0]),
            "Source: the whole issues, Bosnian edition, on zdk.ba: " + "; ".join(
                f"{n} (SHA-256 {ISSUES[n]['sha256'][:12]}…)" for n in numbers) + ". Text layer as extracted, every word compared with "
            f"the pages; enacting clause and signature left out; {divided} words divided at line ends joined, compounds kept: "
            f"{', '.join(kept) or 'none'}. Recipe: scripts/corpus/{RECIPE}.",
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
