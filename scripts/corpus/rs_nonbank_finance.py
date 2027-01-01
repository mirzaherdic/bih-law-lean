#!/usr/bin/env python3
"""Ingests the RS laws on microcredit organisations, leasing, factoring, savings and credit organisations and the Investment-Development Bank (MH-3151).

  python3 scripts/corpus/rs_nonbank_finance.py [--offline] [--only SLUG]        --offline: use the originals in raw/

Base texts and amending laws are the National Assembly's adopted texts (ZIP with Word or RTF, one as a web page), each compared word for word with a
second copy (rs_nonbank_finance.json): the Assembly's file in the other script or the Banking Agency's PDF. The amending laws of 116/11 stand only in the
Agency's PDFs, after the base law. Any word that differs stops the run. The edits of amendments/rs-<slug>.json are applied by amend.py, and every text they put in
must stand in its amending law (the correction 26/21 is transcribed in the JSON from its gazette page, whose letters are outlines). The microcredit law is in Latin letters, as its base text; its Cyrillic amendments are transliterated letter by letter.
Ask the Assembly's server for one file at a time: it refuses connections for some minutes after several at once.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import difflib
import html
import io
import json
import re
import sys
import time
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
from rs_education import lookalikes  # noqa: E402
from rs_health_laws import original  # noqa: E402
from rs_medical_laws import check_edits, lines_of, squeeze, tidy  # noqa: E402
from rs_zoup import latin  # noqa: E402
from rtf_text import rtf_paragraphs  # noqa: E402

fetch_act.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
SPECS = json.loads((HERE / "rs_nonbank_finance.json").read_text(encoding="utf8"))
LISTS = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-3151)"
# a line that goes on with the sentence of the line before it: a small letter that is no list label
RUNS_ON = re.compile(r"(?!\w{1,2}\))[a-zčćđšžа-шђјљњћџ]")


def read(folder: Path, url: str, name: str, offline: bool) -> list[str]:
    if not offline and "narodnaskupstinars" in url:
        time.sleep(4)
    raw = original(folder, name, url, offline)
    if name.endswith(".html"):   # the law's text stands in the page itself
        text = re.sub(r"</p>|<br ?/?>", "\n", raw.decode("utf8"))
        return fetch_act.normalise(html.unescape(re.sub(r"<[^>]+>", " ", text)))
    if name.endswith(".zip"):
        with zipfile.ZipFile(io.BytesIO(raw)) as archive:
            inner = archive.namelist()
            if inner[0].endswith(".rtf"):
                return fetch_act.normalise("\n".join(rtf_paragraphs(archive.read(inner[0]))))
    return lines_of(raw, name)


def body(lines: list[str]) -> list[str]:
    """From the first article to the line before the number of the act."""
    first = next((i for i, line in enumerate(lines) if re.fullmatch(r"(Члан|Član) 1\.", line)), 0)
    last = next((i for i in range(first, len(lines)) if re.match(r"(Број|Broj): ?\d", lines[i])), len(lines))
    return lines[first:last]


def words(lines: list[str]) -> list[str]:
    return re.findall(r"[^\W_]+", latin(lookalikes(" ".join(body(lines)))[0]).casefold())


def compare(name: str, ours: list[str], theirs: list[str]) -> None:
    a, b = words(ours), words(theirs)
    found = [f"{' '.join(a[max(0, i1 - 2):i1])} [{' '.join(a[i1:i2])} | {' '.join(b[j1:j2])}]"
             for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes()
             if tag != "equal" and "".join(a[i1:i2]) != "".join(b[j1:j2])]
    if found:
        raise SystemExit(f"{name}: differences from the second copy:\n  " + "\n  ".join(found))


def law(folder: Path, name: str, part: dict, offline: bool) -> list[str]:
    """The lines of one law, compared with its second copy where one is named."""
    texts = [[line.replace("\u200c", "") for line in read(folder, url, file, offline)] for url, file in part["files"]]
    if "second_law" in part:   # the amending law printed after the base law in the Agency's PDF
        starts = [i for i, line in enumerate(texts[0]) if re.fullmatch(r"(Члан|Član) 1\.", line)]
        return texts[0][starts[1]:]
    if len(texts) > 1:
        compare(name, *texts)
    return body(texts[0]) if part.get("body_only") else texts[0]


def run_on(lines: list[str]) -> tuple[list[str], int]:
    out: list[str] = []
    for line in lines:
        if out and RUNS_ON.match(line) and not fetch_act.heading_of(out[-1]):
            out[-1] += " " + line
        else:
            out.append(line)
    return out, len(lines) - len(out)


def numbered(lines: list[str], openings: list[str]) -> list[str]:
    """Writes 'Члан N.' above each article of a Word file whose article headings are list numbers: above '(1)' and each of `openings`."""
    out, number, left = [], 0, list(openings)
    for line in lines:
        opening = next((text for text in left if line.startswith(text)), None)
        if opening or re.match(r"\(1\)", line):
            number += 1
            out.append(f"Члан {number}.")
            if opening:
                left.remove(opening)
        out.append(line)
    if left:
        raise SystemExit(f"no line opens with {left}")
    return out


def build(slug: str, offline: bool) -> None:
    spec = SPECS[slug]
    folder = fetch_act.ROOT / "corpus" / "rs" / slug
    issue, date = spec["published"]
    laws = {name: law(folder, name, part, offline) for name, part in spec["laws"].items()}
    lines, joins = run_on(laws.pop(issue))
    if joins != spec.get("joined_lines", 0):
        raise SystemExit(f"{slug}: {joins} lines joined")
    if "article_openings" in spec:
        lines = numbered(lines, spec["article_openings"])
    if not spec.get("latin"):
        lines = tidy(slug, lines, spec)
    articles = fetch_act.split_articles(lines, title_above=spec.get("title_above", False))
    for article in articles:   # 'I ОСНОВНЕ ОДРЕДБЕ' right under the act's title is not read as a division
        if article.get("part") or not spec.get("first_part"):
            break
        article["part"] = spec["first_part"]
    log: list[str] = []
    edits_file = HERE / "amendments" / f"rs-{slug}.json"
    if edits_file.exists():
        edits = json.loads(edits_file.read_text(encoding="utf8"))
        texts = {name: " ".join(text) for name, text in laws.items()} | {name: part["text"] for name, part in spec.get("transcribed", {}).items()}
        check_edits(edits, {name: squeeze(text) for name, text in texts.items()})
        log = amend.apply(articles, edits)
    if fetch_act.count_articles(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {fetch_act.count_articles(articles)} articles")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "rs", "rank": "law", "gazette": spec["gazette"],
        "source_urls": list(dict.fromkeys([url for part in spec["laws"].values() for url, _ in part["files"]]
                                          + [part["url"] for part in spec.get("transcribed", {}).values()])),
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not log, "articles": spec["articles"],
        "published": {"issue": issue, "date": date, "source": LISTS.format(issue)},
        "notes": spec["notes"] + ([f"Amendments applied (scripts/corpus/amendments/rs-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    if not log:
        meta["consolidation"] = {"status": "as_published", "by": "National Assembly of Republika Srpska", "by_bs": "Narodna skupština Republike Srpske",
                                 "evidence": "no other law or correction of this one"}
    for key in ("norms_partial", "repealed"):
        if key in old:
            meta[key] = old[key]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    domains = {"domains": spec["domains"], "reviewed_in": "MH-3151"}
    (folder / "domains.json").write_text(json.dumps(domains, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/rs/{slug}: {len(articles)} entries, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(SPECS), action="append", help="build this act only")
    args = parser.parse_args()
    for slug in args.only or SPECS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
