#!/usr/bin/env python3
"""Ingests the RS laws on pharmacy, health documentation and health chambers (MH-3097), all in the gazette's Cyrillic.

  python3 scripts/corpus/rs_health_laws.py [--offline] [--only SLUG]        --offline: use the originals in raw/

- Pharmacy, 119/08 with 1/12, 33/14 and 90/23: one PDF of the Pharmaceutical Chamber holds the gazette pages of all four. 119/08 is in the
  Cyrillic YU font, 1/12 has a space at every hyphenation point, 33/14 is in shifted code points (shifted_cyrillic.py), 90/23 is plain text.
  amend.py applies the edits of amendments/rs-zakon-o-apotekarskoj-djelatnosti.json; every text they put in must stand in the amending act.
  After 33/14 the text is compared word by word with the consolidation the High Judicial and Prosecutorial Council posts (it stops there).
- Health documentation 57/22: gazette pages (plain text), compared with the Council's Latin copy.
- Health chambers 35/03: gazette pages in the Cyrillic YU font, compared with a retyped Latin copy of the Chamber of Dental Medicine.
A difference that is not in known_differences (rs_health_laws.json) stops the run. Python 3 standard library and the vendored pypdf.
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
import shifted_cyrillic  # noqa: E402
import yu_font  # noqa: E402
from rs_zoup import latin  # noqa: E402

PHARMACY = "zakon-o-apotekarskoj-djelatnosti"
RECORDS = "zakon-o-zdravstvenoj-dokumentaciji-i-evidencijama-u-oblasti-zdravstva"
CHAMBERS = "zakon-o-zdravstvenim-komorama"
LISTS = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-3097)"
CHECKED = ("Issues of 2003 to 2026 that list no act and are not conclusive: 2003/004, 025, 046, 072, 2004/079, 2006/048, 055, 080, 089, 096, 114, 2007/021, "
           "025, 033, 2008/050, 058, 082, 109, 119, 2010/045, 048, 051, 130, 2012/050, 080, 108, 2014/039, 105, 2016/075, 099, 2018/055, 110, 2020/113, "
           "2021/003, 2022/116, 2024/074, 104.")
SPECS = json.loads((HERE / "rs_health_laws.json").read_text(encoding="utf8"))
HEADER = re.compile(r"\s*(?:(?:Страна \d+ - Број \d+ )?СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ .*|(?:Четвртак|Субота), \d+\. \w+ \d{4}\. СЛУЖБЕНИ ГЛАСНИК "
                    r"РЕПУБЛИКЕ СРПСКЕ Број \d+ - Страна \d+)$")
RUNNING = re.compile(r"(\d+ )?(\d+\.\d+\.\d{4}\. )?(SLU@BENI GLASNIK|СЛУЖБЕНИ ГЛАСНИК) .*Bro?j? .*|.*СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број.*")


def original(folder: Path, name: str, url: str, offline: bool) -> bytes:
    path = folder / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch_act.download(url)[0])
    return path.read_bytes()


def between(lines: list[str], first: str, last: str) -> list[str]:
    """The lines after the first line `first` up to the first later line that starts with `last`, cut after its closing words."""
    start = lines.index(first) + 1
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(last))
    return lines[start:end] + [re.sub(r"(”\.) Број: .*", r"\1", lines[end])]


def joined(slug: str, lines: list[str], starts: list[str]) -> list[str]:
    """Puts back on its line the text a column or page break cut off; each of `starts` opens exactly one such line."""
    for start in starts:
        at = [i for i, line in enumerate(lines) if line.startswith(start)]
        if len(at) != 1:
            raise SystemExit(f"{slug}: {len(at)} lines start with {start!r}")
        lines = lines[:at[0] - 1] + [f"{lines[at[0] - 1]} {lines[at[0]]}"] + lines[at[0] + 1:]
    return lines


def cyrillic_letters(line: str) -> str:
    """A Latin a or o the page sets in Cyrillic text ('ЗДРАВСТВЕНA', 'сарадникa', 'o посјетама'), in Cyrillic."""
    line = re.sub(r"(?<=[Ѐ-ӿ])[Aa]|[Aa](?=[Ѐ-ӿ])", lambda m: {"A": "А", "a": "а"}[m[0]], line)
    return re.sub(r"(?<=[Ѐ-ӿ] )o(?= [Ѐ-ӿ])", "о", line)


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-“”„]", "", text)


def yu_lines(raw: bytes) -> list[str]:
    lines = [HEADER.sub("", text) for text, _ in yu_font.cyrillic_paragraphs(raw)]
    return [line for line in lines if line]


def words(articles: list[dict]) -> dict[str, list[str]]:
    return {a["article"]: re.findall(r"[^\W_]+", latin(" ".join([a.get("heading", ""), *a["paragraphs"]])).casefold()) for a in articles}


def compare(slug: str, ours: list[dict], theirs: list[dict]) -> list[str]:
    """Word differences between our text and the second copy: 'čl. N: ours | theirs'. One not in known_differences stops the run."""
    a, b = words(ours), words(theirs)
    if list(a) != list(b):
        raise SystemExit(f"{slug}: articles differ from the second copy: {sorted(set(a) ^ set(b))}")
    found = []
    for name in a:
        for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a[name], b[name], autojunk=False).get_opcodes():
            if tag != "equal" and "".join(a[name][i1:i2]) != "".join(b[name][j1:j2]):
                found.append(f"{name}: {' '.join(a[name][i1:i2]) or '-'} | {' '.join(b[name][j1:j2]) or '-'}")
    known = SPECS[slug]["known_differences"]
    if found != known:
        raise SystemExit(f"{slug}: differences from the second copy:\n  " + "\n  ".join(json.dumps(f, ensure_ascii=False) for f in found))
    return found


def amending_texts(raw: bytes) -> dict[str, str]:
    """The three amending laws on the Chamber's PDF, squeezed."""
    lines = pdf_text.pdf_lines(raw, fetch_act.ARTICLE, syllable_spaces=True)
    lines = [line for line in lines if not RUNNING.match(line)]
    out = {}
    for issue, opening in (("1/12", "број 119/08) у члану 1."), ("33/14", "бр. 119/08 и 1/12)"), ("90/23", "бр. 119/08, 1/12 и 33/14)")):
        decoded = [shifted_cyrillic.decode(line) if issue == "33/14" else line for line in lines]
        start = next(i for i, line in enumerate(decoded) if opening in line)
        end = next(i for i in range(start, len(decoded)) if decoded[i].startswith("Број:"))
        out[issue] = squeeze(" ".join(decoded[start:end]))
    return out


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit puts in must stand in the amending act; 'inserts' names it where 'new' also repeats old text or only renumbers."""
    for edit in edits:
        new = [edit[k] for k in ("text", "new") if edit.get(k)] + edit.get("paragraphs", [])
        if edit["op"] == "insert_article":
            new += edit["article"]["paragraphs"]
        for line in "\n".join(edit.get("inserts", new)).split("\n"):
            if line != "(брисано)" and squeeze(line) not in texts[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: not in the amending act: {line!r}")


def build(slug: str, offline: bool) -> None:
    spec = SPECS[slug]
    folder = fetch_act.ROOT / "corpus" / "rs" / slug
    (url, name), (second_url, second_name) = spec["files"]
    raw, second = original(folder, name, url, offline), original(folder, second_name, second_url, offline)
    second_lines = fetch_act.normalise("\n".join(pdf_text.pdf_lines(second, fetch_act.ARTICLE)))
    log: list[str] = []
    if slug == RECORDS:
        lines = fetch_act.normalise("\n".join(pdf_text.pdf_lines(raw, fetch_act.ARTICLE)))
        lines = between(lines, "ЕВИДЕНЦИЈАМА У ОБЛАСТИ ЗДРАВСТВА", "Овај закон ступа на снагу осмог дана")
        for old, new in spec["line_ends"]:
            if sum(line.count(old) for line in lines) != 1:
                raise SystemExit(f"{slug}: {old!r} is not on the page once")
            lines = [line.replace(old, new) for line in lines]
        lines = [cyrillic_letters(line) for line in joined(slug, lines, spec["continuations"])]
        articles = fetch_act.split_articles(lines, title_above=True)
        latin_half = second_lines[:next(i for i, line in enumerate(second_lines) if line.startswith("Broj: 02/1-021-579/22"))]   # the copy repeats the law in Cyrillic
        compare(slug, articles, fetch_act.split_articles(latin_half, title_above=True))
    elif slug == CHAMBERS:
        lines = between(yu_lines(raw), "О ЗДРАВСТВЕНИМ КОМОРАМА", "Овај закон ступа на снагу осмог дана")
        # the masthead of the issue, set at the foot of the first column, stands inside čl. 8 st. 1
        i = next(i for i, line in enumerate(lines) if " ЈП Службени гласник" in line)
        j = next(j for j, line in enumerate(lines) if line.startswith("стране Коморе, а неопходним"))
        lines[i:j + 1] = [lines[i].split(" ЈП Службени гласник")[0] + " " + lines[j]]
        articles = fetch_act.split_articles(lines, line_paragraphs=True)
        copy = [re.sub(r"^•", "-", line) for line in second_lines]
        compare(slug, articles, fetch_act.split_articles(copy, line_paragraphs=True))
    else:
        lines = between(yu_lines(raw), "О АПОТЕКАРСКОЈ ДЈЕЛАТНОСТИ", "Овај закон ступа на снагу осмог дана")
        articles = fetch_act.split_articles(lines)
        edits = json.loads((HERE / "amendments" / f"rs-{slug}.json").read_text(encoding="utf8"))
        check_edits(edits, amending_texts(raw))
        last = [e for e in edits if e["by"].startswith("90/23")]
        log = amend.apply(articles, [e for e in edits if e not in last])
        compare(slug, articles, fetch_act.split_articles(second_lines, allow_irregular=True))
        log += amend.apply(articles, last)
    if fetch_act.count_articles(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {fetch_act.count_articles(articles)} articles")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    issue, date = spec["published"]
    meta = {
        "title": spec["title"], "jurisdiction": "rs", "rank": "law", "gazette": spec["gazette"], "source_urls": [url, second_url, *spec["more_urls"]],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not log, "articles": spec["articles"],
        "published": {"issue": issue, "date": date, "source": spec.get("published_source", LISTS.format(issue))},
        "notes": spec["notes"] + [CHECKED] + ([f"Amendments applied (scripts/corpus/amendments/rs-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    if not log:
        meta["consolidation"] = {"status": "as_published", "by": "National Assembly of Republika Srpska", "by_bs": "Narodna skupština Republike Srpske",
                                 "evidence": "one gazette issue, no amendment"}
    if slug == CHAMBERS:
        meta["paragraphs_by_position"] = True
    for key in ("norms_partial", "repealed"):
        if key in old:
            meta[key] = old[key]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    domains = {"domains": spec["domains"], "reviewed_in": "MH-3097"}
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
