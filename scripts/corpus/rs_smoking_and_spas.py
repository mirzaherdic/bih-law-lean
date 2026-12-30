#!/usr/bin/env python3
"""Ingests the RS laws on smoking in public places, tobacco advertising, tobacco and minors, and spas (MH-3099).

  python3 scripts/corpus/rs_smoking_and_spas.py [--offline] [--only SLUG] [--differences]        --offline: use the originals in raw/

- The three tobacco laws 46/04, in Cyrillic: the gazette pages of 46/04, 74/04 and 96/05 (Cyrillic YU font, yu_font.py), with the edits
  of amendments/rs-<slug>.json. The laws in 92/09 are read from the Ministry of Health's copies. Every text an edit puts in must stand in
  its amending law. The base text is compared word for word with the Ministry's copy of 46/04; a difference not in KNOWN stops the run
  (--differences prints them instead).
- The minors law was amended by 92/09 too, but that text was not found: its folder holds the text as amended to 96/05 and says so.
- Spas 20/18, in Latin: the text the National Assembly adopted, from FAOLEX. No second copy was found.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from rs_education import lookalikes  # noqa: E402
from rs_health_laws import original, words  # noqa: E402

SPECS = json.loads((HERE / "rs_smoking_and_spas.json").read_text(encoding="utf8"))
FILES = SPECS.pop("files")
LISTS = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-3099)"


def gazette_law(raw: bytes, title: list[str]) -> list[str]:
    """The lines of one law of a whole gazette issue: after its title (printed on the lines `title`, under 'ЗАКОН') to its signature."""
    lines = [text for text, _ in yu_font.cyrillic_paragraphs(raw)]
    at = [i for i in range(len(lines)) if lines[i:i + len(title) + 1] == ["ЗАКОН", *title]]
    if len(at) != 1:
        raise SystemExit(f"{title}: printed {len(at)} times")
    start = at[0] + len(title) + 1
    end = next(i for i in range(start, len(lines)) if " Број: 01-" in lines[i])
    return lines[start:end] + [lines[end].split(" Број: 01-")[0]]


def copy_lines(raw: bytes) -> list[str]:
    """The lines of a Word-made PDF, look-alike Latin letters inside Cyrillic text read as Cyrillic, to the signature."""
    lines = fetch_act.normalise("\n".join(pdf_text.pdf_lines(raw, fetch_act.ARTICLE)))
    lines = [re.sub(r"^(?:\uf0b7|\uf02d|•)\s*", "- ", lookalikes(line)[0]) for line in lines]
    end = next((i for i, line in enumerate(lines) if re.match(r"(?:Број|Broj): ?0", line)), len(lines))
    return lines[:end]


def fixed(lines: list[str], fixes: list[list[str]]) -> list[str]:
    """Layout repairs: each `old` stands once in the text ('\\n' between lines) and is set as `new`; only spacing and line-end hyphens change."""
    text = "\n".join(lines)
    for old, new in fixes:
        if text.count(old) != 1 or squeeze(old) != squeeze(new):
            raise SystemExit(f"{old!r}: {text.count(old)} times, or its words change")
        text = text.replace(old, new)
    return text.split("\n")


def squeeze(text: str) -> str:
    return re.sub(r"[\s,\-–“”„'\"]", "", lookalikes(text)[0]).casefold().replace("j", "ј")   # a Latin j printed as an item's label


def differences(ours: list[dict], theirs: list[dict]) -> list[str]:
    a, b = words(ours), words(theirs)
    if list(a) != list(b):
        raise SystemExit(f"articles differ from the second copy: {sorted(set(a) ^ set(b))}")
    found = []
    for name in a:
        for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a[name], b[name], autojunk=False).get_opcodes():
            if tag != "equal" and "".join(a[name][i1:i2]) != "".join(b[name][j1:j2]):
                found.append(f"{name}: {' '.join(a[name][i1:i2]) or '-'} | {' '.join(b[name][j1:j2]) or '-'}")
    return found


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit puts in must stand in its amending law, piece by piece: a replacement also repeats words that stay, so of
    `new` only what `old` does not have is looked for ("inserts" gives the pieces where the law quotes them apart)."""
    for edit in edits:
        new = [edit["text"]] if "text" in edit else edit.get("paragraphs", edit.get("article", {}).get("paragraphs", [])
                                                             if edit["op"] == "insert_article" else [])
        if edit["op"] == "replace":
            new = []
            for line in edit["new"].split("\n"):
                pieces = line.split()
                matcher = difflib.SequenceMatcher(None, edit["old"].split(), pieces, autojunk=False)
                new += [" ".join(pieces[j1:j2]) for tag, _, _, j1, j2 in matcher.get_opcodes() if tag != "equal"]
        for line in "\n".join(edit.get("inserts", new)).split("\n"):
            if squeeze(line).rstrip(".,") not in texts[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: not in the amending law: {line!r}")


def build(slug: str, offline: bool, show: bool) -> None:
    spec = SPECS[slug]
    folder = fetch_act.ROOT / "corpus" / "rs" / slug
    raws = {name: original(folder, name, FILES[name], offline) for name in spec["files"]}
    log: list[str] = []
    if "title_lines" in spec:
        articles = fetch_act.split_articles(fixed(gazette_law(raws["glasnik-46-04.pdf"], spec["title_lines"]["46/04"]), spec.get("layout", [])), line_paragraphs=True)
        found = differences(articles, fetch_act.split_articles(copy_lines(raws[spec["second"]]), line_paragraphs=True))
        if show:
            print(slug, *(json.dumps(f, ensure_ascii=False) for f in found), sep="\n  ")
        elif found != spec["known_differences"]:
            raise SystemExit(f"{slug}: differences from the Ministry's copy changed; see --differences")
        texts = {}
        for issue, name in spec["amending"].items():
            lines = gazette_law(raws[name], spec["title_lines"][issue]) if issue in spec["title_lines"] else copy_lines(raws[name])
            texts[issue] = squeeze(" ".join(lines))
        edits = json.loads((HERE / "amendments" / f"rs-{slug}.json").read_text(encoding="utf8"))
        check_edits(edits, texts)
        log = amend.apply(articles, edits)
    else:
        articles = fetch_act.split_articles(fixed(copy_lines(raws[spec["files"][0]]), spec.get("layout", [])))
    if fetch_act.count_articles(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {fetch_act.count_articles(articles)} articles")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    issue, date = spec["published"]
    meta = {
        "title": spec["title"], "jurisdiction": "rs", "rank": "law", "gazette": spec["gazette"],
        "source_urls": [FILES[name] for name in spec["files"]],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not log, "articles": spec["articles"],
        "published": {"issue": issue, "date": date, "source": LISTS.format(issue)},
        "notes": spec["notes"] + ([f"Amendments applied (scripts/corpus/amendments/rs-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    if not log:
        meta["consolidation"] = {"status": "as_published", "by": "National Assembly of Republika Srpska", "by_bs": "Narodna skupština Republike Srpske",
                                 "evidence": "one gazette issue, no amendment"}
    if "title_lines" in spec:   # the tobacco laws number no paragraph and cite them by position ("члана 2. став 4.")
        meta["paragraphs_by_position"] = True
    for key in ("norms_partial", "repealed"):
        if key in old:
            meta[key] = old[key]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    domains = {"domains": spec["domains"], "reviewed_in": "MH-3099"}
    (folder / "domains.json").write_text(json.dumps(domains, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/rs/{slug}: {len(articles)} entries, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(SPECS), action="append", help="build this act only")
    parser.add_argument("--differences", action="store_true", help="print the word differences from the second copies")
    args = parser.parse_args()
    for slug in args.only or SPECS:
        build(slug, args.offline, args.differences)
    return 0


if __name__ == "__main__":
    sys.exit(main())
