#!/usr/bin/env python3
"""Ingests the budget law of Županija Zapadnohercegovačka (MH-1038).

  python3 scripts/corpus/zzh_budgets.py [--offline] [--dump]

Zakon o proračunima u Županiji Zapadnohercegovačkoj: 30/20 with 41/23, 12/25 and 8/26 (no consolidated text). All four
are gazette pages with a text layer; sources, SHA-256 and amendment check in corpus/sources/canton-zapadnohercegovacki.md,
"ŽZH: budget law (MH-1038)".

zzh_gazette.rows gives the printed lines. Bold 'Članak N.' starts an article and the bold lines under it are its title;
'POGLAVLJE …' starts a division and 'ODJELJAK …' a section. '(N)' starts a paragraph when it carries the next number, any
other label an item; an unlabelled line continues the line before. The issue's contents list, printed in the left column
of the first page, is dropped. The amending laws are applied by amend.py (scripts/corpus/amendments/); every word an edit
inserts is looked for in the amending laws.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import zzh_gazette  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402
from zzh_budgets_notes import NOTES  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
SLUG = "zakon-o-proracunima-u-zupaniji-zapadnohercegovackoj"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
BASE_URL = "https://uip-zzh.com/Datoteke/Legislativa/6_20260629_"
FILES = {   # issue: (URL, SHA-256)
    "30/20": (BASE_URL + "1421_zakon-o-proracunima-30-20.pdf",
              "27b10b76c9a77e35d6d8efe4f7117e1940cce00702b4046e662401f20072e480"),
    "41/23": (BASE_URL + "1421_zakon-o-proracunima-41-23.pdf",
              "31c2ebfb2ee1dfc614299dc2688c8a48b8bcb683c5940082e5dafed14f5e8a54"),
    "12/25": (BASE_URL + "1421_zakon-o-proracunima-12-25.pdf",
              "f25fadcd4ada074f17b1f7e77591d43c589b42690baa85d57d8af13fc463fc5e"),
    "8/26": (BASE_URL + "1422_zakon-o-proracunima-8-26.pdf",
             "fc4c900205db43e0a0e09dafa3fea90ac7a42c1c31df35fee11286b187c7277a"),
}
ITEM = re.compile(r"^([a-zčćđšž]{1,3}\))\s*(\S.*)$")
LOOKALIKES = str.maketrans("аеорсухјі", "aeopcyxji")
NUMBER = re.compile(r"^\((\d+)\)$")


def fetch(issue: str, offline: bool) -> bytes:
    url, sha = FILES[issue]
    path = FOLDER / "raw" / f"nn-zzh-{issue.replace('/', '-')}.pdf"
    if not (offline and path.exists()):
        req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    if (digest := hashlib.sha256(data).hexdigest()) != sha:
        raise SystemExit(f"{path.name}: SHA-256 {digest}, not {sha}: the file changed")
    return data


def act_rows(rows: list) -> list:
    start = next(i for i, r in enumerate(rows) if r.text == "U ŽUPANIJI ZAPADNOHERCEGOVAČKOJ") + 1
    end = next(i for i in range(start, len(rows)) if rows[i].text.startswith("Bosna i Hercegovina"))
    contents = [i for i in range(start, end) if rows[i].page == 1 and rows[i].x0 < 290 and i > start
                and any(r.x0 > 290 for r in rows[start:i])]
    return [r for i, r in enumerate(rows[start:end], start) if i not in contents]


def join(line: str, text: str, log: dict) -> str:
    if re.search(r"\w-$", line):
        log["hyphens"].append(line[-25:] + "|" + text[:15])     # all read: 'DOP-om'
        return line + text
    return line + " " + text


def assemble(rows: list) -> tuple[list[dict], dict]:
    articles: list[dict] = []
    log: dict[str, list] = {"hyphens": [], "cited": [], "short": []}
    titles = {"part": "", "section": ""}
    state, pending, previous = "title", "", None
    edges = zzh_gazette.column_edges(rows)
    for r in rows:
        text, label = " ".join(r.text.split()), r.label
        if r.bold:
            if m := zzh_gazette.ARTICLE.match(text):
                articles.append({"article": f"čl. {m.group(1)}", "part": titles["part"]}
                                | ({"section": titles["section"]} if titles["section"] else {}) | {"paragraphs": []})
                state = "heading"
            elif text.startswith("POGLAVLJE"):
                titles.update(part=text, section="")
                state, pending = "title", "part"
            elif text.startswith("ODJELJAK"):
                titles["section"] = text
                state, pending = "title", "section"
            elif state == "heading":
                a = articles[-1]
                a["heading"] = join(a["heading"], text, log) if "heading" in a else text
            elif state == "title":
                titles[pending] = join(titles[pending], text, log)
            else:
                raise SystemExit(f"p. {r.page}: bold line in the text: {text!r}")
            previous = None
            continue
        state = "body"
        paragraphs = articles[-1]["paragraphs"]
        if not label and (m := ITEM.match(text)):
            label, text = m.groups()
        elif not label and (m := re.match(r"^(\(\d+\))(\S.*)$", text)):     # '(4)Odredbe', čl. 65
            label, text = m.groups()
        if m := NUMBER.match(label):
            last = NUMBER.match(paragraphs[-1].split(" ")[0]) if paragraphs else None
            if int(m.group(1)) != (int(last.group(1)) if last else 0) + 1:
                log["cited"].append(f"{articles[-1]['article']}: {label} {text[:40]}")
                text, label = f"{label} {text}", ""
        if NUMBER.match(label) or not paragraphs:
            paragraphs.append(f"{label} {text}".strip())
        elif label:
            paragraphs[-1] += f"\n{label} {text}"
        else:
            right = edges[(r.page, 0 if r.x0 < 290 else 1)][1]
            if previous is not None and re.search(r"[.:;,]$", previous.text) and previous.x1 < right - 15:
                log["short"].append(f"{articles[-1]['article']} p.{r.page} x={r.x0:.0f}: {text[:60]}")
            paragraphs[-1] = join(paragraphs[-1], text, log)
        previous = r
    return articles, log


def latin(articles: list[dict]) -> None:
    """Čl. 29 st. (2) of 30/20 mixes Cyrillic letters of the same shape into its Latin words: read as Latin."""
    for a in articles:
        fixed = [p.translate(LOOKALIKES) for p in a["paragraphs"]]
        if fixed != a["paragraphs"] and a["article"] != "čl. 29" or re.search("[\u0400-\u04ff]", "".join(fixed)):
            raise SystemExit(f"{a['article']}: Cyrillic letters in the text")
        a["paragraphs"] = fixed


def words(text: str) -> set[str]:
    return set(re.findall(r"\w+", text))


def check_edits(edits: list[dict], laws: dict[str, str]) -> None:
    """Every word an edit inserts is in the amending law it names or in the words it replaces."""
    for e in edits:
        article = e.get("article") if isinstance(e.get("article"), dict) else {}
        new = [e.get("new", ""), e.get("text", "") or "", *e.get("paragraphs", []), article.get("heading", ""),
               *article.get("paragraphs", [])]
        if missing := words("\n".join(new)) - words(laws[e["by"].split(" ")[0]]) \
                - words(e.get("old", "") or "") - {"ODJELJAK"}:     # the label of the section 41/23 čl. 19 renames
            raise SystemExit(f"{e['by']}: words not in the amending law: {missing}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles of 30/20 and the assembly's decisions")
    args = parser.parse_args()
    articles, log = assemble(act_rows(zzh_gazette.rows(fetch("30/20", args.offline))))
    latin(articles)
    if args.dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']} | {a.get('section')}] {a.get('heading')}"] + a["paragraphs"]))
        print(json.dumps(log, ensure_ascii=False, indent=1))
        return 0
    if len(articles) != 104:
        raise SystemExit(f"{len(articles)} articles in 30/20")
    laws = {i: "\n".join(r.full for r in zzh_gazette.rows(fetch(i, args.offline))) for i in FILES if i != "30/20"}
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    check_edits(edits, laws)
    amend.apply(articles, edits)
    if problems := check_sequence(articles):
        raise SystemExit(f"{problems}")
    meta = {"title": "Zakon o proračunima u Županiji Zapadnohercegovačkoj", "jurisdiction": JURISDICTION, "rank": "law",
            "gazette": "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26",
            "source_urls": [url for url, _ in FILES.values()],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False,
            "articles": count_articles(articles), "notes": NOTES,
            "published": {"issue": "30/20", "date": "2020-12-23", "source":
                          "the masthead of the gazette page ('STRANICA 808 - BROJ 30 SRIJEDA 23. PROSINCA 2020.')"}}
    order = ("article", "part", "section", "heading", "paragraphs")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if k in a}, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {count_articles(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
