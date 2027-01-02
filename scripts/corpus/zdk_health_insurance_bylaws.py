#!/usr/bin/env python3
"""Ingests the Zenica-Doboj bylaws on health insurance, the register of pharmacies and the examination of the dead (MH-3398).

  python3 scripts/corpus/zdk_health_insurance_bylaws.py [--offline] [--only SLUG] [--dump]

Sources: the Bosnian edition of the whole issues of Službene novine ZDK on zdk.ba and, for the sick-pay rulebook, which is not in
the gazette, the scans on the institute's site; every file is checked by SHA-256. Each act's text stands in
scripts/corpus/transcribed/ ('## ' part, '@ ' article, '! ' heading, a line a paragraph, '+ ' an item of the paragraph before it).
Where the file has a text layer, every letter of the transcription is found on the act's pages, in order and without a gap; the two
scans (4/05 and the sick-pay rulebook) were transcribed from images. Later changes are applied by amend.py
(scripts/corpus/amendments/) and their words are found in the changing act. Acts and notes: zdk_health_insurance_bylaws_acts.py.
--offline uses the files in raw/; --dump prints the articles and writes nothing.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
import urllib.parse
import urllib.request
from collections import Counter
from functools import lru_cache
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from pypdf import PdfReader, PdfWriter  # noqa: E402
from zdk_health_insurance_bylaws_acts import ACTS, CHECK, ISSUES, SITE_FILES  # noqa: E402

JURISDICTION = "canton-zenicko-dobojski"
GAZETTE = "Službene novine Zeničko-dobojskog kantona"
LISTING = "https://zdk.ba/preuzimanja/sluzbene-novine"
URL = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId={}"
SITE = "https://www.zzozedo.ba/"
COLUMN = 285   # the right text column begins right of this, in all the issues read
RUNNING = re.compile(r"SLUŽBENE NOVINE ZENI")
GLYPHS = str.maketrans("ĉĈţŢĊĎÐ", "čČžŽđđđ")   # wrong code points in the text layers of 2017-2019


def download(url: str, path: Path, sha256: str, offline: bool) -> bytes:
    if not path.exists():
        if offline:
            raise SystemExit(f"{path}: not there")
        path.parent.mkdir(parents=True, exist_ok=True)
        request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(request, timeout=200) as answer:
            path.write_bytes(answer.read())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != sha256:
        raise SystemExit(f"{path}: not the file read")
    return raw


def issue_file(number: str, offline: bool) -> bytes:
    """The issue, kept in the raw/ folder of the first act that needs it."""
    spec = ISSUES[number]
    first = next(s for s, a in ACTS.items() if number in a["pages"])
    return download(URL.format(spec["id"]), ROOT / "corpus" / JURISDICTION / first / "raw" / f"{spec['name']}.pdf", spec["sha256"], offline)


def letters(text: str) -> str:
    return re.sub(r"[\W_]+", "", text.translate(GLYPHS))


@lru_cache(maxsize=None)
def page_letters(number: str, first: int, last: int, offline: bool) -> str:
    """The letters of the pages in reading order, left column before right, without the running header."""
    reader, writer = PdfReader(io.BytesIO(issue_file(number, offline))), PdfWriter()
    for page in reader.pages[first - 1:last]:
        writer.add_page(page)
    out = io.BytesIO()
    writer.write(out)
    found = []
    for _, _, lines in pdf_text.page_lines(out.getvalue()):
        kept = [line for line in lines if not RUNNING.search(line.text.translate(GLYPHS))]
        kept.sort(key=lambda line: (line.x0 > COLUMN, -line.y, line.x0))
        found += [line.text for line in kept]
    return letters("".join(found))


def transcription(name: str) -> list[dict]:
    articles: list[dict] = []
    part = ""
    for line in (HERE / "transcribed" / f"{JURISDICTION}-{name}.txt").read_text(encoding="utf8").splitlines():
        if line.startswith("##"):
            part = line[2:].strip()
        elif line.startswith("# ") or not line:
            continue
        elif line.startswith("@ "):
            articles.append({"article": line[2:]} | ({"part": part} if part else {}) | {"paragraphs": []})
        elif line.startswith("! "):
            paragraphs = articles[-1].pop("paragraphs")
            articles[-1] |= {"heading": line[2:], "paragraphs": paragraphs}
        elif line.startswith("+ "):
            articles[-1]["paragraphs"][-1] += "\n" + line[2:]
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def printed(articles: list[dict]) -> str:
    """The articles' letters as the gazette prints them: each part title once, before its first article."""
    text, part = "", ""
    for a in articles:
        if a.get("part", part) != part:
            part = a["part"]
            text += part
        number = a["article"].removeprefix("čl. ")
        text += ("" if re.fullmatch(r"[IVX]+", number) else "Član") + number + a.get("heading", "") + "".join(a["paragraphs"])
    return letters(text)


def check_pages(slug: str, act: dict, articles: list[dict], offline: bool) -> None:
    number = act["issue"]
    page = page_letters(number, *act["pages"][number], offline)
    numbered = [a for a in articles if a["article"].startswith("čl. ")]
    ours = printed(numbered)
    if ours not in page:
        low, high = 0, len(ours)
        while low < high:
            middle = (low + high + 1) // 2
            low, high = (middle, high) if ours[:middle] in page else (low, middle - 1)
        raise SystemExit(f"{slug}: not on the pages of {number} after …{ours[max(0, low - 40):low]}|{ours[low:low + 40]}")
    for a in articles[len(numbered):]:
        check_annex(slug, a, page, True)


def check_annex(slug: str, annex: dict, page: str, inside: bool) -> None:
    """An annex's letters are those of the page, whatever the order of the cells; `inside`: the page holds other text too."""
    ours = Counter(letters(annex["article"] + annex.get("heading", "") + "".join(annex["paragraphs"])).lower())
    held = Counter(page.lower())
    if ours - held or not inside and held - ours:
        raise SystemExit(f"{slug}: {annex['article']}: only in the transcription {ours - held}, only on the page {held - ours}")


def check_edits(slug: str, act: dict, edits: list[dict], offline: bool) -> None:
    """The words of each edit are in the changing act: on its page, or in the transcription of the institute's scan."""
    for edit in edits:
        number = edit["by"].split()[0]
        if edit["op"] == "insert_article" and not edit["article"]["article"].startswith("čl. "):
            page = page_letters(number, *act["forms"][edit["article"]["article"]], offline)
            check_annex(slug, edit["article"], page.replace("opdina", "općina"), False)   # a wrong glyph of the form
            continue
        if number in ISSUES:
            text = page_letters(number, *act["pages"][number], offline)
        else:
            text = letters("".join("".join(a["paragraphs"]) for a in transcription(f"{slug}-{act['changes']}") if a["article"] == number))
        for words in usk.inserted(edit):
            if letters(words) not in text:
                raise SystemExit(f"{slug}: edit {edit['by']} {edit['article']}: {words!r} not in {number}")


def build(slug: str, args) -> None:
    act = ACTS[slug]
    for number in act["pages"]:
        issue_file(number, args.offline)
    for number in act.get("site", ()):
        name, sha256 = SITE_FILES[number]
        path = ROOT / "corpus" / JURISDICTION / slug / "raw" / f"{number.replace('/', '-')}.pdf"
        download(SITE + urllib.parse.quote(name), path, sha256, args.offline)
    articles = transcription(slug)
    if not act.get("scan"):
        check_pages(slug, act, articles, args.offline)
    path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    edits = json.loads(path.read_text(encoding="utf8")) if path.exists() else []
    check_edits(slug, act, edits, args.offline)
    log = amend.apply(articles, edits)
    if count_articles(articles) != act["count"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles")
    if args.dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('heading', '')}", *("¶ " + p for p in a["paragraphs"]), sep="\n")
        return
    sources = [f"{n}: zdk.ba fileId={ISSUES[n]['id']}, SHA-256 {ISSUES[n]['sha256']}" for n in act["pages"]]
    sources += [f"{n}: zzozedo.ba, SHA-256 {SITE_FILES[n][1]}" for n in act.get("site", ())]
    meta = {"title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
            "gazette": act.get("gazette") or f"{GAZETTE} {', '.join(act['pages'])}"}
    if "issue" in act:
        issue = ISSUES[act["issue"]]
        meta["published"] = {"issue": act["issue"], "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"}
    meta |= {
        "source_urls": [SITE + urllib.parse.quote(SITE_FILES[n][0]) for n in act.get("site", ())] + [URL.format(ISSUES[n]["id"]) for n in act["pages"]]
        + ([LISTING] if act["pages"] else []),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": [*act["notes"], *([f"Edits applied: {'; '.join(log)}."] if log else []), CHECK,
                  "Sources: " + "; ".join(sources) + ". " + (
                      "Scans without a text layer, transcribed from the images. " if act.get("scan") else
                      "Text layer; every letter kept was found on the act's pages, in order. ")
                  + "Title, enacting clause and signature left out. Recipe: scripts/corpus/zdk_health_insurance_bylaws.py."],
    }
    folder = ROOT / "corpus" / JURISDICTION / slug
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta |= {k: previous[k] for k in ("norms_partial", "validity") if k in previous}
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{JURISDICTION}/{slug}: {count_articles(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true", help="print the articles, write nothing")
    args = parser.parse_args()
    for slug in [args.only] if args.only else ACTS:
        build(slug, args)
    return 0


if __name__ == "__main__":
    sys.exit(main())
