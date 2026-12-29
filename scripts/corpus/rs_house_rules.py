#!/usr/bin/env python3
"""Ingests two RS house rules from the site of the prison in Banja Luka (MH-2910).

  python3 scripts/corpus/rs_house_rules.py [--offline] [--only prison|juveniles]

  prison     Правилник о кућном реду за издржавање казне затвора, Službeni glasnik RS 58/20
  juveniles  Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом, 31/12

Both pages are the gazette's text pasted into WordPress. The first keeps the hyphens of the gazette's line ends and has lost three labels.
On the second, WordPress turned every line that began with a number into a list item without the number: paragraph numbers are gone, and so are
numbers inside sentences. Nothing lost is guessed: the places are in LOST and in the notes. Each correction below must match exactly once.
The text of each page is tied to its SHA-256 (of the article's text, since the page around it changes). Python 3 standard library only.
"""
import argparse
import datetime as dt
import hashlib
import html
import json
import re
import sys
import time
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from rs_house_rules_notes import NOTES  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
SITE = "https://kpzbanjaluka.net/"
LABEL = re.compile(r"(\d{1,2}\)|[а-шђјљњћџ]\)|\d\.) ")

# Numbers and signs the juveniles' page lost, as (article, words left); what stood there is not restored
LOST = [
    ("čl. 19", "траје од октобра до 15. априла"), ("čl. 45", "од 00 до 7.00 часова"), ("čl. 45", "обављају од 30 до 15.30 часова"),
    ("čl. 49", "Поднесак из става овог члана"), ("čl. 59", "одредбе чл. 10. и овог правилника"),
    ("čl. 68", "методом разговора интервјуа"), ("čl. 89", "дозвољени чланом овог правилника"), ("čl. 89", "у складу са чл. 10. и овог правилника"),
    ("čl. 100", "елемената из члана овог правилника"), ("čl. 102", "у смислу става овог члана"), ("čl. 109", "у складу са чланом овог правилника"),
]

ACTS = {
    "prison": {
        "slug": "pravilnik-o-kucnom-redu-za-izdrzavanje-kazne-zatvora",
        "title": "Правилник о кућном реду за издржавање казне затвора",
        "gazette": "Službeni glasnik Republike Srpske 58/20",
        "published": {"issue": "58/20", "date": "2020-06-17",
                      "source": "act list of Službeni glasnik Republike Srpske 58/20 on online.slglasnik.org (MH-2910: '058/2020 [17. јун 2020.]')"},
        "url": SITE + "paviljon/",
        "sha256": "3cac492a04a9fc1f0e4948afcfb91f1f2350fbe8a84b383686983e500a49e3fd",
        "articles": 63,
        "end": "Број: 08.030/020-3846/19",
        "fixes": [
            ("специфичностимакоје", "специфичностима које"), ("одго-варајућом", "одговарајућом"), ("упутни-цом", "упутницом"), ("писаноj", "писаној"), ("Закона o заштити", "Закона о заштити"), ("дру-гим", "другим"),
            ("у продавници\n– кантини", "у продавници – кантини"), ("из члана\n15. став 1.", "из члана 15. став 1."),
            ("траје од\n22.00", "траје од 22.00"), ("члану 49.\nовог", "члану 49. овог"),
            ("трајање посјете.По одобрењу", "трајање посјете.\n¶По одобрењу"), ("обавља рад,друга", "обавља рад,\nдруга"),
            ("интереси безбједности.Погодности", "интереси безбједности.\n¶Погодности"),
        ],
    },
    "juveniles": {
        "slug": "pravilnik-o-kucnom-redu-za-izvrsenje-vaspitne-mjere-upucivanja-u-vaspitno-popravni-dom",
        "title": "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом",
        "gazette": "Službeni glasnik Republike Srpske 31/12",
        "published": {"issue": "31/12", "date": "2012-04-05",
                      "source": "act list of Službeni glasnik Republike Srpske 31/12 on online.slglasnik.org (MH-2910: '031/2012 [05. април 2012.]')"},
        "url": SITE + "pravilnik-o-kucnom-redu-vp-dom/",
        "sha256": "b913ee4214fb2a27eeedc34e2d1e19952509e3f231490bb304778612e8c0b48f",
        "articles": 118,
        "end": None,
        "by_position": True,
        "fixes": [
            ("¶– ЗДРАВСТВЕНА", "IV – ЗДРАВСТВЕНА"), ("¶– ДУЖНОСТИ", "V – ДУЖНОСТИ"),
            ("Члан 52\n", "Члан 52.\n"), ("евиденција. Члан\n", "евиденција.\nЧлан 108.\n"), ("распоредомo", "распоредом о"),
            ("разговора\n¶интервјуа", "разговора интервјуа"), ("из члана\n¶овог", "из члана овог"), ("одго варајућим", "одговарајућим"), ("би ло", "било"),
            ("њихово коришће-\nње", "њихово коришћење"), ("самостално у\nтрајању", "самостално у трајању"), ("школског\nраспуста", "школског распуста"),
            ("малољетника, г) културно", "малољетника,\nг) културно"), ("могу бити: а) погодности", "могу бити:\nа) погодности"),
            ("са породицом, б) слободан", "са породицом,\nб) слободан"), ("сматрају се: а) понашање", "сматрају се:\nа) понашање"),
            ("од три дана, б) мјесечно", "од три дана,\nб) мјесечно"),
        ],
    },
}
HYPHENS = ("класификационо", "културно", "привредно", "пријемно")   # first halves of compounds: their hyphen stays


def fetch(url: str) -> bytes:
    """The site answers only some of the requests."""
    for attempt in range(20):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "curl/8"}), timeout=30) as r:
                return r.read()
        except OSError as error:
            last = error
            time.sleep(1 + attempt // 5)
    raise SystemExit(f"{url}: {last}")


def page_text(raw: bytes) -> str:
    """The article's text: one line per printed line, '¶' before each list item, '§' before a sub-title."""
    s = raw.decode("utf8")
    start = s.index('<div class="entry-content">')
    s = s[start:s.index("</article>", start)].replace("\n", " ")
    s = re.sub(r"<li[^>]*>", "\n¶", s)
    s = re.sub(r"<h4[^>]*>", "\n§", s)
    s = re.sub(r"<br\s*/?>|</?(p|ul|ol|li|h\d|div)\b[^>]*>", "\n", s)
    s = html.unescape(re.sub(r"<[^>]+>", "", s))
    lines = (re.sub(r"([¶§]) ", r"\1", re.sub(r"\s+", " ", line).strip()) for line in s.split("\n"))
    return "\n".join(line for line in lines if line.strip("¶§")) + "\n"


def join_hyphens(text: str) -> tuple[str, int]:
    """'ор- ганизација' of a line end in the gazette; the hyphen of a compound stays."""
    count = 0

    def join(m: re.Match) -> str:
        nonlocal count
        count += 1
        return m.group(1) + ("-" if m.group(1).lower() in HYPHENS else "")
    return re.sub(r"(\w+)- (?=[а-шђјљњћџ])", join, text), count


def split(act: dict, text: str) -> list[dict]:
    part = section = ""
    articles: list[dict] = []
    fresh = False
    for line in text.split("\n"):
        if re.fullmatch(r"[IVX]+ – [^a-zа-шђјљњћџ]+", line):
            part, section = line, ""
        elif line.startswith("§"):
            section = line[1:]
        elif m := re.fullmatch(r"Члан (\d+)\.", line):
            articles.append({"article": f"čl. {m.group(1)}", **({"part": part} if part else {}),
                             **({"section": section} if section else {}), "paragraphs": []})
            fresh = True
        elif line and articles:
            body = articles[-1]["paragraphs"]
            if fresh or line.startswith("¶") or re.match(r"\(\d+\) ", line):
                body.append(line.lstrip("¶"))
            elif LABEL.match(line) or (act["slug"].endswith("zatvora") and articles[-1]["article"] in ("čl. 47", "čl. 51")):
                body[-1] += "\n" + line
            elif articles[-1]["article"] == "čl. 109" or act.get("by_position") is None:
                raise SystemExit(f"{articles[-1]['article']}: a line of no known kind: {line!r}")
            else:
                raise SystemExit(f"{articles[-1]['article']}: a second plain paragraph: {line!r}")
            fresh = False
    return articles


def build(act: dict, notes: list[str], offline: bool) -> None:
    base = ROOT / "corpus" / "rs" / act["slug"]
    raw_path = base / "raw" / "source.html"
    if not offline:
        raw_path.parent.mkdir(parents=True, exist_ok=True)
        raw_path.write_bytes(fetch(act["url"]))
    text = page_text(raw_path.read_bytes())
    digest = hashlib.sha256(text.encode()).hexdigest()
    if digest != act["sha256"]:
        raise SystemExit(f"{act['slug']}: the page's text is not the one that was read: {digest}")
    if act["end"]:
        text = text[:text.index(act["end"])]
    text, joined = join_hyphens(text)
    for old, new in act["fixes"]:
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    articles = split(act, text)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        raise SystemExit(f"{act['slug']}: irregular article sequence")
    if act.get("by_position"):
        for ident, words in LOST:
            if words not in "\n".join(next(a for a in articles if a["article"] == ident)["paragraphs"]):
                raise SystemExit(f"{ident}: {words!r} not found")
        notes = notes + ["Places where a number (or, in čl. 68, a dash) is missing on the page; do not quote them as the gazette's text: "
                         + "; ".join(f"{i} '{w}'" for i, w in LOST) + "."]
    notes = notes + [f"Hyphens of line ends in the gazette, left inside words by the page, taken out ({joined}×; the hyphen of a compound is kept). Other corrections: "
                     + "; ".join(f"{a!r} → {b!r}" for a, b in act["fixes"]) + " ('¶' opens a list item or a separated paragraph)."]
    meta = {"title": act["title"], "jurisdiction": "rs", "rank": "bylaw", "gazette": act["gazette"], "source_urls": [act["url"]],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False,
            "articles": len(articles), "notes": notes, "published": act["published"]}
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        f.writelines(json.dumps(a, ensure_ascii=False) + "\n" for a in articles)
    old = json.loads((base / "meta.json").read_text(encoding="utf8")) if (base / "meta.json").exists() else {}
    if old.get("validity"):
        meta["validity"] = old["validity"]
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/rs/{act['slug']}: {len(articles)} articles, {sum(len(a['paragraphs']) for a in articles)} paragraphs, {joined} hyphens")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the pages in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(ACTS[key], NOTES[key], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
