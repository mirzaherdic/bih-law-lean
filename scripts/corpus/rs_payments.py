#!/usr/bin/env python3
"""Ingests the RS laws on payment services, electronic money, internal payments and interbank fees (MH-3143), in Cyrillic.

  python3 scripts/corpus/rs_payments.py [--offline] [--only SLUG]        --offline: use the originals in raw/

Every law and amending law is the National Assembly's adopted text (Cyrillic Word file). It is compared word for word with a second copy:
the gazette pages the Ministry of Finance posted (52/12, 58/19, both laws of 38/22, 63/24) or, where no gazette page was found (1/24, 67/26), the
Assembly's own Latin file. `gazette_wording` (rs_payments.json) gives the adopted text the gazette's words where they differ; a difference
that is neither there nor in `known_differences` stops the run. The edits of amendments/rs-<slug>.json are applied by amend.py, and every text they
put in must stand in its amending act. The correction 92/12 is read from its gazette page.
Ask the Assembly's server for one file at a time: it refuses connections for some minutes after several at once.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
from rs_education import lookalikes  # noqa: E402
from rs_health_laws import original  # noqa: E402
from rs_medical_laws import check_edits, lines_of, squeeze, tidy  # noqa: E402
from rs_zoup import latin  # noqa: E402

fetch_act.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
SPECS = json.loads((HERE / "rs_payments.json").read_text(encoding="utf8"))
LISTS = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-3143)"
CHECKED = ("Act lists of Službeni glasnik Republike Srpske 2012 to 2026 (to issue 126/26): no other law amends this one. Issues that list no act and are not "
           "conclusive: 2012/050, 080, 108, 2014/039, 105, 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104.")
# the running heads and the gazette's masthead the PDF reader leaves inside a sentence
FURNITURE = re.compile(r"\d+\.\d+\.\d{4}\. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број \d+ \d+|ЈУ Службени гласник .*?ЈЕЗИК СРПСКОГ НАРОДА", re.I)


def body(lines: list[str]) -> list[str]:
    """From 'Члан 1.' to the line before the number of the act."""
    first = next(i for i, line in enumerate(lines) if re.fullmatch(r"(Члан|Član) 1\.", line))
    last = next((i for i in range(first, len(lines)) if re.match(r"(Број|Broj): ?\d", lines[i])), len(lines))
    return lines[first:last]


def words(lines: list[str]) -> list[str]:
    return re.findall(r"[^\W_]+", latin(lookalikes(FURNITURE.sub(" ", " ".join(lines)))[0]).casefold())


def compare(name: str, ours: list[str], theirs: list[str], known: list[str]) -> None:
    """Word differences from the second copy, each with two words before it; one that is not in `known` stops the run."""
    a, b = words(body(ours)), words(body(theirs))
    found = [f"{' '.join(a[max(0, i1 - 2):i1])} [{' '.join(a[i1:i2])} | {' '.join(b[j1:j2])}]"
             for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes()
             if tag != "equal" and "".join(a[i1:i2]) != "".join(b[j1:j2])]
    if found != known:
        raise SystemExit(f"{name}: differences from the second copy:\n  " + "\n  ".join(json.dumps(f, ensure_ascii=False) for f in found))


def adopted(folder: Path, name: str, part: dict, offline: bool) -> list[str]:
    """The lines of one adopted law with the gazette's wording, compared with its second copy."""
    texts = []
    for url, file in part["files"]:
        if not offline and "narodnaskupstinars" in url:
            time.sleep(4)
        texts.append([line.replace("\u200c", "") for line in lines_of(original(folder, file, url, offline), file)])
    ours, theirs = texts
    for old, new in part.get("gazette_wording", []):
        if sum(line.count(old) for line in ours) != 1:
            raise SystemExit(f"{name}: {old!r} is not in the text once")
        ours = [line.replace(old, new) for line in ours]
    compare(name, ours, theirs, part.get("known_differences", []))
    return ours


def build(slug: str, offline: bool) -> None:
    spec = SPECS[slug]
    folder = fetch_act.ROOT / "corpus" / "rs" / slug
    issue, date = spec["published"]
    laws = {name: adopted(folder, name, part, offline) for name, part in spec["laws"].items()}
    lines = tidy(slug, laws.pop(issue), spec)
    lines = [re.sub(r"(?<=[Ѐ-ӿ] )je(?= [Ѐ-ӿ])", "је", line) for line in lines]
    articles = fetch_act.split_articles(lines, title_above=spec.get("title_above", False))
    for article in articles:   # 'I ОСНОВНЕ ОДРЕДБЕ' right under the act's title is not read as a division
        if article.get("part") or not spec.get("first_part"):
            break
        article["part"] = spec["first_part"]
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit(f"{slug}: {problems}")
    log: list[str] = []
    urls = [url for part in spec["laws"].values() for url, _ in part["files"]]
    edits_file = HERE / "amendments" / f"rs-{slug}.json"
    if edits_file.exists():
        edits = json.loads(edits_file.read_text(encoding="utf8"))
        texts = {name: squeeze(" ".join(law)) for name, law in laws.items()}
        for name, (url, file) in spec.get("corrections", {}).items():
            page = lines_of(original(folder, file, url, offline), file)
            start = page.index(spec["correction_title"])
            texts[name] = squeeze(" ".join(page[start:start + 3]))
            urls.append(url)
        check_edits(edits, texts)
        log = amend.apply(articles, edits)
    if fetch_act.count_articles(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {fetch_act.count_articles(articles)} articles")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "rs", "rank": "law", "gazette": spec["gazette"],
        "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not log, "articles": spec["articles"],
        "published": {"issue": issue, "date": date, "source": LISTS.format(issue)},
        "notes": spec["notes"] + [CHECKED] + ([f"Amendments applied (scripts/corpus/amendments/rs-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    if not log:
        meta["consolidation"] = {"status": "as_published", "by": "National Assembly of Republika Srpska", "by_bs": "Narodna skupština Republike Srpske",
                                 "evidence": "no other law amends this one"}
    if "validity" in spec:
        meta["validity"] = spec["validity"]
    for key in ("norms_partial", "repealed"):
        if key in old:
            meta[key] = old[key]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    domains = {"domains": spec["domains"], "reviewed_in": "MH-3143"}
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
