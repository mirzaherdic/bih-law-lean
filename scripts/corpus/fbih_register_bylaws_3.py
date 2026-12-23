#!/usr/bin/env python3
"""Ingests the remaining FBiH bylaws on registers (MH-1055): the registrars' exam and training, technical protection, the forms
of registers and extracts, the forms reporting births and deaths, and the decision on prices.

  python3 scripts/corpus/fbih_register_bylaws_3.py [exam|training|protection|forms|reports|prices …] [--offline]

Under the Zakon o matičnim knjigama (37/12). Sources: the Federal Ministry of the Interior's PDFs of the gazette pages and Word copies of
them (fmup.gov.ba/files), one amendment on the site of the Kanton Sarajevo ministry of the interior, the decision on the
Government's site; each act and its amendments are listed in fbih_register_bylaws_3_notes.py. The Bosnian text is taken, but the
25/13 amendment of the forms was found in Croatian only. Paragraphs are unnumbered and cited by position. Amendments are applied by
amend.py from scripts/corpus/amendments/fbih-<slug>.json; each text an edit puts in is looked up in the amending act. The forms
printed after the acts are left out. --offline reads the files in raw/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import html
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
from fbih_register_bylaws import squeeze  # noqa: E402
from fbih_register_bylaws_2 import check_edits, folder, lines_of, raw_file  # noqa: E402
from fbih_register_bylaws_3_notes import ACTS  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

# Cyrillic letters the Word copies type inside Latin words ('PRАVILNIK', 'formata А4').
LOOKALIKES = str.maketrans("АВЕЈКМНОРСТХаеорсхјѕі", "ABEJKMHOPCTXaeopcxjsi")
ITEM = re.compile(r"(?:\d+[.)]|[a-z]\)|-) ")
ROMAN = ["I", "II", "III", "IV", "V", "VI"]


def lines_from(raw: bytes, name: str) -> list[str]:
    if not name.endswith(".html"):
        return [line.translate(LOOKALIKES) if re.search("[a-zčćžšđ]{3}|[A-Z]{3}", line) else line for line in lines_of(raw, name)]
    text = re.sub(r"(?s)<(script|style).*?</\1>", "", raw.decode("utf8"))
    text = html.unescape(re.sub(r"<[^>]+>", "\n", text))
    return [line for line in (re.sub(r"\s+", " ", part).strip() for part in text.split("\n")) if line]


def section(lines: list[str], f: dict) -> str:
    """The act's text in one language: from the last line with `start` whose title follows, to the line that begins with `end`."""
    begins = [i for i, line in enumerate(lines) if line.startswith(f["start"]) and f["title"] in squeeze(" ".join(lines[i:i + 9]))]
    if len(begins) != 1:
        raise SystemExit(f"{f['issue']}: {len(begins)} texts, expected 1")
    text = "\n".join(lines[begins[0]:])
    if f["end"] not in text:
        raise SystemExit(f"{f['issue']}: end not found")
    return text[:text.index(f["end"])].strip()


def fixed(text: str, fixes: list) -> str:
    for old, new in fixes:
        if text.count(old) != 1:
            raise SystemExit(f"fix {old!r}: {text.count(old)} places, expected 1")
        text = text.replace(old, new)
    return text


def marked(text: str, titles: list) -> str:
    """Puts each title on a line of its own, '@part …' or '@section …', in the order given."""
    at = 0
    for field, title in titles:
        found = re.compile(r"\s+".join(map(re.escape, title.split()))).search(text, at)
        if not found:
            raise SystemExit(f"title not found: {title}")
        line = f"\n@{field} {title}\n"
        text = text[:found.start()].rstrip() + line + text[found.end():].lstrip()
        at = found.start() + len(line) - 1
    return text


def continues(before: str, line: str) -> bool:
    """The line goes on with the paragraph: the source breaks lines at the column's or the page's edge."""
    if ITEM.match(line) and re.search(r"[:;.,)]$", before) and not re.search(r"\b(?:čl|st|br|tač|člana?|stav)\.?$", before):
        return bool(re.match(r"\d+\. (?:godine|stav|tačka|ovog)", line))
    return not re.search(r"[.:;,\"”]$", before) or bool(re.match(r"[a-zčćžšđ]", line)) and not ITEM.match(line)


def items_apart(text: str) -> str:
    """Breaks 'a: 1) b; 2) c' before each item, counting up; a cited 'tačka 2)' is not an item."""
    out, number = [], 1
    for line in text.split("\n"):
        first = re.match(r"(\d+)\) ", line)
        if first:
            number = int(first[1]) + 1
        while True:
            hit = next((m for m in re.finditer(rf"(?<=[:;,.)i]) ({number}|1)\) ", line)
                        if not re.search(r"(?:tač\w*\.?|tač\. [\d), ]*(?:i|do)|st\. [\d., ]*i)$", line[:m.start()])), None)
            if not hit:
                break
            out.append(line[:hit.start()])
            line, number = line[hit.start() + 1:], int(hit[1]) + 1
        out.append(line)
    return "\n".join(out)


def split(text: str, act: dict) -> list[dict]:
    head, body = re.split(r"(?=\n@part |\nČlan 1\.)", text, maxsplit=1)
    preamble, title = re.split(r"\s(?=PRAVILNIK\b)", head, maxsplit=1)
    if squeeze(title).lower() != squeeze(act["title"]).lower():
        raise SystemExit(f"title not as expected: {title}")
    count = act["articles"]
    for n in range(1, count + 1):     # 'Član N.' on a line of its own, also where the copy runs it on
        body, hits = re.subn(rf"(?<!\S)Član {n}\.(?=\s)", f"\n@article {n}\n", body)
        if hits != 1:
            raise SystemExit(f"Član {n}.: {hits} places")
    articles = [{"article": "preambula", "paragraphs": [re.sub(r"\s+", " ", preamble).strip()]}]
    titles = {"part": "", "section": ""}
    for line in (re.sub(r"\s+", " ", part).strip() for part in body.split("\n")):
        if not line:
            continue
        found = re.match(r"@(\w+) (.*)", line)
        if found and found[1] == "article":
            articles.append({"article": f"čl. {found[2]}"} | {k: v for k, v in titles.items() if v} | {"paragraphs": []})
        elif found and found[1] == "annex":
            name, heading = found[2].split(" | ")
            articles.append({"article": name, "heading": heading, "paragraphs": []})
        elif found:
            titles = {"part": found[2], "section": ""} if found[1] == "part" else titles | {"section": found[2]}
        else:
            paragraphs = articles[-1]["paragraphs"]
            if paragraphs and continues(paragraphs[-1], line):
                paragraphs[-1] += " " + line
            elif paragraphs and ITEM.match(line):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
    for a in articles[1:]:
        if a["article"].startswith("čl."):
            a["paragraphs"] = [items_apart(p) for p in a["paragraphs"]]
        else:                          # the exam programme: one paragraph per subject, '1. Matične knjige a) Gradivo: …'
            text = "\n".join(a["paragraphs"]).replace(" a) Gradivo:", "\na) Gradivo:")
            a["paragraphs"] = re.split(r"\n(?=\d\. [^\n]+\na\) )", text)
    return articles


def decision(text: str, act: dict) -> list[dict]:
    """A Government decision in points 'I.' to 'VI.', stored as 'čl. I' …"""
    head, *points = re.split(r"\n[IV]+\.\n", text)
    preamble, title = head.split("\nODLUKU\n")
    if squeeze("ODLUKU " + title).lower() != squeeze(act["title"]).lower() or re.findall(r"\n([IV]+)\.\n", text) != ROMAN:
        raise SystemExit("decision not as expected")
    out = [{"article": "preambula", "paragraphs": [preamble]}]
    for number, point in zip(ROMAN, points):
        paragraphs: list[str] = []
        for line in point.strip().split("\n"):
            if paragraphs and ITEM.match(line):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
        out.append({"article": f"čl. {number}", "paragraphs": paragraphs})
    return out


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    slug, base = act["slug"], act["files"][0]
    texts = {f["issue"]: section(lines_from(raw_file(slug, f["name"], f["url"], offline), f["name"]), f)
             for f in act["files"]}
    text = fixed(texts[base["issue"]], act["fixes"])
    articles = decision(text, act) if key == "prices" else split(marked(text, act["titles"]), act)
    problems = [] if key == "prices" else check_sequence(articles)
    if problems or count_articles(articles) != act["articles"]:
        raise SystemExit(f"irregular sequence: {problems} ({count_articles(articles)})")
    edits_file = HERE / "amendments" / f"fbih-{slug}.json"
    log = []
    if len(act["files"]) > 1:
        edits = json.loads(edits_file.read_text(encoding="utf8"))
        check_edits(edits, {issue: squeeze(t) for issue, t in texts.items()})
        log = amend.apply(articles, edits)
    meta = {
        "title": act["name"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": act["gazette"], "published": act["published"],
        "source_urls": [urllib.parse.quote(f["url"], safe=":/%") for f in act["files"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "paragraphs_by_position": True,
        "notes": act["notes"] + ([f"Amendments applied (edits in scripts/corpus/amendments/fbih-{slug}.json): " + "; ".join(log) + "."]
                                 if log else []),
    }
    with (folder(slug) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder(slug) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{slug}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="ACT", choices=[*ACTS, []], help="exam, training, … (default: all)")
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
