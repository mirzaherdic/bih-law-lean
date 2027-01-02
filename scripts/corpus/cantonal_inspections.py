#!/usr/bin/env python3
"""Ingests the general inspection laws of five cantons (MH-3211).

  python3 scripts/corpus/cantonal_inspections.py [--offline] [--only KEY] [--dump]

  * usk  Unsko-sanski: Zakon o inspekcijama Unsko-sanskog kantona, 3/21
  * zp   Posavski: Zakon o inspekcijama Županije Posavske, 9/13
  * tk   Tuzlanski: Zakon o inspekcijama Tuzlanskog kantona, 12/20, with 1/22 (corrected in 5/22) and 11/22
  * zdk  Zeničko-dobojski: Zakon o inspekcijama Zeničko-dobojskog kantona, 6/11, with 15/21, 18/24 and 10/25
  * bpk  Bosansko-podrinjski: Zakon o inspekcijama u Bosansko-podrinjskom kantonu Goražde, 13/15, with 5/22 and 5/23

Only the PDF pages that print an act are read, with the line readers of each canton's earlier recipes. The act is cut from
its title to its signature, its lines rejoined (ACTS "joins": breaks the rules leave, each read on the page), and split into
articles; every letter and digit of the cut text is then found again in the articles, in order (check_text). Zenica and
Goražde divide words at line ends almost anywhere: a hyphen at a line end is dropped unless the act prints the compound
inside a line or "compounds" names it. The amending acts are applied by amend.py from amendments/<jurisdiction>-<slug>.json
and every inserted text is checked to be in the amending act. --dump prints the base text and the amending texts and writes
nothing; --offline uses the files in raw/. Issues, settings and notes: cantonal_inspections_acts.py.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import bpk_education as bpk  # noqa: E402
import cantonal_weapons_order as cwo  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from cantonal_inspections_acts import ACTS, ISSUES, NOTES  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

usk = cwo.usk
GAZETTES = cwo.GAZETTES | {zp.JURISDICTION: zp.GAZETTE_NAME}
WORD = r"[^\W\d_]+"


def fetch(key: str, number: str, offline: bool) -> bytes:
    act, issue = ACTS[key], ISSUES[key, number]
    path = ROOT / "corpus" / act["canton"] / act["slug"] / "raw" / issue["file"]
    if "drive" in issue and not path.exists():
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(list(issue["drive"]))))
    raw = path.read_bytes() if "drive" in issue else usk.fetch(issue["url"], path, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != issue["sha256"]:
        raise SystemExit(f"{key} {number}: SHA-256 {digest}, expected {issue['sha256']}")
    return zps.pages_of(raw, *issue["pages"])


def page_lines(key: str, number: str, raw: bytes) -> tuple[list[str], list[tuple[str, str]]]:
    canton = ACTS[key]["canton"]
    if canton == zp.JURISDICTION:
        lines, _, _ = zp.paragraph_lines(raw, zp.WRONG)
        return lines, []
    usk.broken = cwo.BROKEN[canton]
    if canton == bpk.JURISDICTION:
        # issue_lines looks for the date line of the masthead here
        bpk.ISSUES.setdefault(number, ("", "", "Broj " + number + ", " + ISSUES[key, number]["day"], ""))
        lines, hyphens, _ = bpk.issue_lines(raw, number)
        lines = [line for line in lines if not bpk.MASTHEAD.match(line)]
    else:
        lines, hyphens = cwo.lines_of({"canton": canton}, number, raw)
    return lines, hyphens


def cut(lines: list[str], spec: dict) -> list[str]:
    """From the line under the act's title to the line before its signature."""
    title = list(spec["title_lines"])
    starts = [i for i in range(len(lines)) if lines[i:i + len(title)] == title]
    if len(starts) != 1:
        raise SystemExit(f"title {title} found {len(starts)} times")
    start = starts[0] + len(title)
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(spec["end"]))
    return lines[start:end]


def join_lines(lines: list[str], joins) -> list[str]:
    """Joins the breaks listed: (end of a line, start of the next)."""
    done = []
    for a_end, b_start in joins:
        found = [k for k in range(len(lines) - 1) if lines[k].endswith(a_end) and lines[k + 1].startswith(b_start)]
        if len(found) != 1:
            raise SystemExit(f"line break {a_end!r} / {b_start!r} found {len(found)} times")
        k = found[0]
        done.append(f"{lines[k][-25:]!r} / {lines[k + 1][:25]!r}")
        lines[k:k + 2] = [lines[k] + " " + lines[k + 1]]
    return done


def split_lines(lines: list[str], splits) -> None:
    """Breaks a line the layout ran together: (end of the first part, start of the second)."""
    for before, after in splits:
        found = [k for k, line in enumerate(lines) if f"{before} {after}" in line]
        if len(found) != 1 or lines[found[0]].count(f"{before} {after}") != 1:
            raise SystemExit(f"{before!r} {after!r} found in {len(found)} lines")
        k = found[0]
        a, b = lines[k].split(f"{before} {after}")
        lines[k:k + 1] = [a + before, after + b]


def drop_hyphens(text: str, hyphens: list[tuple[str, str]], act: dict) -> tuple[str, list[str], list[str]]:
    """Takes out the hyphens that divide words at line ends; returns the text, the compounds kept and the words divided."""
    breaks: dict[tuple[str, str], int] = {}
    for a, b in hyphens:
        head, tail = re.search(WORD + "$", a), re.match(WORD, b)
        if head and tail and f"{a}-{b}" in text:
            pair = (head[0], tail[0])
            breaks[pair] = breaks.get(pair, 0) + 1
    kept, divided = set(), set()
    compounds = set(act.get("compounds", ()))
    for (a, b), n in sorted(breaks.items()):
        word = f"{a}-{b}"
        whole = r"(?<![^\W\d_])" + re.escape(word) + r"(?![^\W\d_])"
        if word in compounds or not act.get("divides") or (len(re.findall(whole, text)) > n
                                                          and word not in act.get("divided", ())):
            kept.add(word)
        else:
            text = re.sub(whole, a + b, text)
            divided.add(word)
    if compounds - kept:
        raise SystemExit(f"compounds not found at a line end: {sorted(compounds - kept)}")
    return text, sorted(kept), sorted(divided)


POSITION_ARTICLE = re.compile(r"^Članak (\d+)\.?$")
POSITION_PART = re.compile(r"^[IVX]+\.?(\s?[–-]\s?|\s)[A-ZČĆŽŠĐ]{2}")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ,.–-]+$")
ITEM = re.compile(r"^(\d+\)|\d+\. |[a-zčćžšđ]{1,2}\)|[–-]) ?")


def split_by_position(lines: list[str], act: dict) -> list[dict]:
    """The Posavina law: 'Članak N', its title on the next line without brackets, unnumbered paragraphs."""
    articles: list[dict] = []
    titles = {"part": "", "section": ""}
    open_title = ""
    fresh = False
    for line in lines:
        heading = POSITION_ARTICLE.match(line)
        if heading:
            articles.append({"article": f"čl. {heading[1]}", **{k: v for k, v in titles.items() if v}, "paragraphs": []})
            fresh, open_title = True, ""
        elif line in act.get("sections", ()):
            titles["section"], open_title = line, ""
        elif POSITION_PART.match(line) and CAPS.match(line):
            titles, open_title = {"part": line, "section": ""}, "part"
        elif open_title:
            if not CAPS.match(line):
                raise SystemExit(f"a line under a title is not in capitals: {line[:80]!r}")
            titles[open_title] += " " + line
        elif fresh and articles[-1]["article"] not in act.get("untitled", ()):
            if re.search(r"[.:;,]$", line) or len(line) > 140 or ITEM.match(line):
                raise SystemExit(f"{articles[-1]['article']}: {line[:80]!r} is no title")
            a = articles[-1]
            a["heading"] = line
            a["paragraphs"] = a.pop("paragraphs")
            fresh = False
        else:
            a, fresh = articles[-1], False
            if a["paragraphs"] and ITEM.match(line):
                a["paragraphs"][-1] += "\n" + line
            else:
                a["paragraphs"].append(line)
    return articles


def squeeze(text: str) -> str:
    return re.sub(r"[\W_]+", "", text)


def check_text(lines: list[str], articles: list[dict], act: dict) -> None:
    """Every letter and digit under the first article heading stands in the articles and their titles."""
    first = next(i for i, line in enumerate(lines) if re.match(r"^(Član|Članak|Члан) 1\.?$", line))
    printed = squeeze("".join(line for line in lines[first:]))
    place = 0
    seen = {}
    for i, a in enumerate(articles):
        number = a["article"][4:]
        pieces = [(a.get(field) or "") for field in ("part", "section") if i and a.get(field) != seen.get(field)]
        seen = {"part": a.get("part"), "section": a.get("section")}
        text = squeeze("".join(pieces))
        # a title may repeat the division above it (part / sub-part): only its new words are printed again
        expected = [squeeze(word) + squeeze(number) for word in ("Član", "Članak", "Члан")]
        at = min((k for k in (printed.find(w, place) for w in expected) if k >= 0), default=-1)
        if at < 0:
            raise SystemExit(f"{a['article']}: heading not found")
        between = printed[place:at]
        if i and between and not text.endswith(between):
            raise SystemExit(f"{a['article']}: text before its heading is not in its titles: {between[:200]!r} / {text[:200]!r}")
        at += len(next(w for w in expected if printed.startswith(w, at)))
        body = squeeze((a.get("heading") or "") + "".join(a["paragraphs"]))
        if not printed.startswith(body, at):
            k = next(k for k in range(len(body)) if printed[at:at + k + 1] != body[:k + 1])
            raise SystemExit(f"{a['article']}: differs from the page at {body[max(0, k - 30):k + 40]!r} / {printed[at + k:at + k + 40]!r}")
        place = at + len(body)
    if printed[place:]:
        raise SystemExit(f"text after the last article: {printed[place:][:200]!r}")


def base_articles(key: str, offline: bool) -> tuple[list[dict], dict]:
    act = ACTS[key]
    lines, hyphens = page_lines(key, act["issue"], fetch(key, act["issue"], offline))
    lines = cut(lines, act)
    for line in act.get("drop", ()):
        lines.remove(line)
    joined: list[str] = []
    if act["canton"] != zp.JURISDICTION:
        lines, _, joined = usk.rejoin(lines, hyphens)
        lines = cwo.rejoin_citations(lines)
    split_lines(lines, act.get("splits", ()))
    joined += join_lines(lines, act.get("joins", ()))
    text, kept, divided = drop_hyphens("\n".join(lines), hyphens, act)
    for printed, read in act.get("fixes", ()):   # spaces, hyphens and line breaks only
        if text.count(printed) != 1 or squeeze(printed) != squeeze(read):
            raise SystemExit(f"{key}: {printed!r} found {text.count(printed)} times, or its letters change")
        text = text.replace(printed, read)
    lines = text.split("\n")
    if act.get("by_position"):
        articles = split_by_position(lines, act)
    else:
        articles = usk.unmask(split_articles(usk.mask(lines), allow_irregular=True))
        cwo.tk.latin_ids(articles)
    for change in act.get("titles", ()):   # (first article, last article, field, title): a division the splitter misreads
        first, last, field, title = change
        numbers = [a["article"] for a in articles]
        for a in articles[numbers.index(first):numbers.index(last) + 1]:
            rest = a.pop("paragraphs")
            heading = a.pop("heading", None)
            a.pop(field, None)
            if title:
                a[field] = title
            if heading:
                a["heading"] = heading
            a["paragraphs"] = rest
    for first, last, old, new in act.get("retitled", ()):   # (first article, last article, words of the part, their reading)
        numbers = [a["article"] for a in articles]
        for a in articles[numbers.index(first):numbers.index(last) + 1]:
            if old and a["part"].count(old) != 1:
                raise SystemExit(f"{a['article']}: {old!r} is not once in {a['part']!r}")
            a["part"] = a["part"].replace(old, new) if old else new + a["part"]
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{key}: {count_articles(articles)} articles; {problems[:5]}")
    check_text(lines, articles, act)
    return articles, {"joined": joined, "kept": kept, "divided": divided}


def amending_text(key: str, number: str, offline: bool) -> str:
    """The amending act from its title to its signature, whitespace collapsed, divided words joined."""
    spec = ACTS[key]["amendments"][number]
    lines, hyphens = page_lines(key, number, fetch(key, number, offline))
    lines, _, _ = usk.rejoin(cut(lines, spec), hyphens)
    text = " ".join(" ".join(lines).split())
    for stray in spec.get("drop", ()):
        if text.count(stray) != 1:
            raise SystemExit(f"{number}: {stray!r} found {text.count(stray)} times")
        text = text.replace(stray, "")
    return drop_hyphens(text, hyphens, {"divides": ACTS[key].get("divides"), "compounds": spec.get("compounds", ())})[0]


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    articles, report = base_articles(key, offline)
    texts = {number: amending_text(key, number, offline) for number in act.get("amendments", {})}
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        print("\n@@", json.dumps(report, ensure_ascii=False, indent=1))
        for number, text in texts.items():
            print(f"\n=== {number}\n{text}")
        return
    log = []
    if texts:
        edits = json.loads((HERE / "amendments" / f"{act['canton']}-{act['slug']}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    numbers = [act["issue"], *act.get("published_in", act.get("amendments", ()))]
    issue = ISSUES[key, act["issue"]]
    folder = ROOT / "corpus" / act["canton"] / act["slug"]
    meta = {
        "title": act["title"], "jurisdiction": act["canton"], "rank": "law",
        "gazette": f"{GAZETTES[act['canton']]} " + ", ".join(numbers),
        "published": {"issue": act["issue"], "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_urls": [ISSUES[key, n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
    }
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    meta["notes"] = NOTES[key] + [
        "Text layer as extracted (scripts/corpus/cantonal_inspections.py), every letter and digit of the articles compared with "
        "the pages; running headers, enacting clause and signature left out. Files: " + "; ".join(
            f"{n}, PDF pp. {ISSUES[key, n]['pages'][0]}–{ISSUES[key, n]['pages'][1]}, SHA-256 {ISSUES[key, n]['sha256'][:12]}…"
            for n in numbers) + "."
        + (f" Lines rejoined at column and page ends: {len(report['joined'])}." if report["joined"] else "")
        + (f" Words divided at line ends joined: {len(report['divided'])}." if report["divided"] else "")
        + (f" Hyphens at line ends kept: {', '.join(report['kept'])}." if report["kept"] else ""),
    ] + ([f"Edits applied ({len(log)}): " + "; ".join(log) + "."] if log else [])
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
