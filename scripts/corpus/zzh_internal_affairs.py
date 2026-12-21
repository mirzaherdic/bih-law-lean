#!/usr/bin/env python3
"""Ingests the internal affairs laws of Zapadnohercegovački kanton / Županija Zapadnohercegovačka (roadmap phase 5;
MH-215) from Narodne novine Županije Zapadnohercegovačke.

  python3 scripts/corpus/zzh_internal_affairs.py [--offline] [--only SLUG]

The canton's laws on internal affairs and police officials, each in its current version (no consolidated text of
either was found; the amending acts are applied by amend.py from
scripts/corpus/amendments/canton-zapadnohercegovacki-<slug>.json):

  * Zakon o unutarnjim poslovima, 12/03, with the correction 1/04 and the amending laws 16/08, 14/16 and 15/21 (the
    Assembly's decision of July 2025 on the Nezavisni odbor cites it as "broj: 12/03, 1/04, 16/08, 14/16 i 15/21");
  * Zakon o policijskim službenicima Županije Zapadnohercegovačke, 8/07, with the amending laws 16/07, 13/08, 17/08,
    12/15, 4/18, 21/21, 29/21, 27/23 and 2/25 (2/25 cites it as "broj: 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21,
    29/21 i 27/23").

Sources: the Ministry of Internal Affairs (mupzzh.gov.ba, 'Zakoni i propisi') posts the gazette pages of 8/07 and of
every amending act except 27/23, with a text layer, and of 12/03 and 1/04 as scans without one. The 12/03 pages with a
text layer are the Ministry's earlier copy of the same pages (mupzzh.ba, 2015), read from the Wayback Machine; its
fonts carry Croatian letters on Windows-1250 code points read as WinAnsi ('è' č, 'æ' ć, 'ð' đ, 'È' Č, 'Æ' Ć, 'Ð' Đ)
and draw ž and Ž with one code (0x95, read '•'): the case is decided by the word (ZH_CASE) and every decision was read
on the scan. 27/23 is not on the Ministry's site; its text is the Government's bill as the Assembly adopted it
(scripts/corpus/transcribed/, the Assembly's scan of the bill; the gazette issue was not read). 1/04 (a correction) is
transcribed from the Ministry's scan. Pages are read by scripts/corpus/zzh_gazette.py.

Every text an edit writes into an act is checked word for word (quotation marks aside) against the text of the act
the edit names.

--offline uses the files already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402
import zzh_gazette as zg  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
GAZETTE_NAME = "Narodne novine Županije Zapadnohercegovačke"
MINISTRY = "https://mupzzh.gov.ba/wp-content/uploads/"
MINISTRY_PAGE = "https://mupzzh.gov.ba/zakoni-i-propisi/"
WAYBACK_ZUP = ("https://web.archive.org/web/2020id_/http://mupzzh.ba:80/wp-content/uploads/2015/05/"
               "Zakon-o-unutarnjim-poslovima1.pdf")
ASSEMBLY_27_23 = ("https://www.skupstina-zzh.ba/Documents/2023/3871/Prijedlog%20Zakona%20o%20izmjenama%20i%20dopunama"
                  "%20Zakona%20o%20policijskim%20sluzbenicima%20ZZH.pdf")
QUOTES = "„“”\"‘’«»"


def src(name: str, sha: str, url: str | None = None) -> dict:
    return {"url": url or MINISTRY + name, "file": name, "sha": sha}


# issue -> source file, date of the issue (masthead), item number, what it is
ZUP_FILES = {
    "12/03": dict(src("Zakon-o-unutarnjim-poslovima1.pdf",
                      "6e018ad03860177cae0d7b2101bc7d6e1493b9482bc13d30636de7debf6956b7", WAYBACK_ZUP),
                  date="2003-12-31", item="190", pages="252–264"),
    "12/03 scan": dict(src("Zakon-o-unutarnjim-poslovima.pdf",
                           "1e929beac47b53b94c112041bde296a126bbe4e1a288ac381cca063cbe3ad0ec"),
                       date="2003-12-31", item="190", pages="252–264"),
    "1/04": dict(src("Izmjena-Zakona-o-unutarnjim-poslovima-01-04.pdf",
                     "338852671e172806576b676541b3cde89143e1bc8424aa9b4f9e6d27a88f5cc8"),
                 date="2004-02-09", item="12", pages="7",
                 transcription="canton-zapadnohercegovacki-ispravka-zakona-o-unutarnjim-poslovima-1-04.txt"),
    "16/08": dict(src("Izmjena-Zakona-o-unutarnjim-poslovima-16-08.pdf",
                      "b73a3139edb96f21d62085dc9bba27d56616f6bb168979f0cce9151d7d6833c2"),
                  key="U Zakonu o unutarnjim poslovima"),
    "14/16": dict(src("Izmjena-Zakona-o-unutarnjim-poslovima-14-16.pdf",
                      "4d8a4d29c8db53d0d1edb28817a1be3c95786f3c49657383ffb514e35cc8d69d"),
                  key="U Zakonu o unutarnjim poslovima"),
    "15/21": dict(src("Izmjena-Zakona-o-unutarnjim-poslovima-15-21.pdf",
                      "cd4c608c9528880401c7aef3edf877cc5c71321835df11e96aa838985d162415"),
                  key="U Zakonu o unutarnjim poslovima"),
}
ZPS_FILES = {
    "8/07": dict(src("Zakon-o-policijskim-sluzbenicima-8-07.pdf",
                     "4886d45e0c3ac13a3cd98f40fb98308afa82338759c2e7a837d0951ab69c4d20")),
    "16/07": dict(src("Izmjene-Zakona-o-policijskim-sluzbenicima-16-07.pdf",
                      "7dd77fdf0182a224f5b7e60605c9c3fd9474e846a29e1445183531ac2d1a6bc3"),
                  key="U Zakonu o policijskim službenicima"),
    "13/08": dict(src("Izmjene-Zakona-o-policijskim-sluzbenicima-13-08.pdf",
                      "11508b6554b9fb35f1890306119ba650b4961839a59c72e9d205bddde91db72f"),
                  key="U Zakonu o policijskim službenicima"),
    "17/08": dict(src("Izmjene-Zakona-o-policijskim-sluzbenicima-17-08.pdf",
                      "4b0ffc1126b285e0d5e309cb6fd73ef1e2aa9567b8e3478e1ea8f7021d8c9672"),
                  key="U Zakonu o policijskim službenicima"),
    "12/15": dict(src("Izmjene-Zakona-o-policijskim-sluzbenicima-12-15.pdf",
                      "0ecd00c921c443a0f7fa00e62fee2e832d00fb1836f36552d7b410203131e119"),
                  key="U Zakonu o policijskim službenicima"),
    "4/18": dict(src("Izmjene-Zakona-o-policijskim-sluzbenicima-4-18-1.pdf",
                     "ddccb99d79a547113c843bb0aaee17a654b6981e97af50e2c5c38caa412c4144"),
                 key="U Zakonu o policijskim službenicima"),
    "21/21": dict(src("Izmjene-Zakona-o-policijskim-sluzbenicima-21-21.pdf",
                      "747a19b0ac9086b06e6f8e950aea8e7ba3c15f6b22cb3173fa4a8985a2528161"),
                  key="U Zakonu o policijskim službenicima"),
    "29/21": dict(src("Izmjene-Zakona-o-policijskim-sluzbenicima-29-21.pdf",
                      "9c4fd4cebad4bcb41b649800366dea6115aad19d413dca22c8c5e466325be51e"),
                  key="U Zakonu o policijskim službenicima"),
    "27/23": dict(src("prijedlog-27-23.pdf", "63b716669a729d32b478391fa395695318924c6178c881e9bd2e0970f3054c48",
                      ASSEMBLY_27_23),
                  transcription="canton-zapadnohercegovacki-prijedlog-zakona-o-izmjenama-i-dopunama-zakona-o-"
                                "policijskim-sluzbenicima-27-23.txt"),
    "2/25": dict(src("Zakon-o-izmjeni-i-dopuni-Zakona-o-policijskim-sluzbenicima-2-25.pdf",
                     "87404a14306997438eced033dd68a39bfcdb1ef48b10f766ad3b055b7783f852"),
                 key="U Zakonu o policijskim službenicima"),
}


def fetch(source: dict, folder: Path, offline: bool) -> bytes:
    path = folder / "raw" / source["file"]
    if offline or path.exists():
        raw = path.read_bytes()
    else:
        request = urllib.request.Request(source["url"], headers={"User-Agent": fetch_act.USER_AGENT})
        with urllib.request.urlopen(request, timeout=300) as response:
            raw = response.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != source["sha"]:
        raise SystemExit(f"{path.name}: SHA-256 {digest}, expected {source['sha']} (the source changed: read it again)")
    return raw


def transcription(name: str) -> str:
    text = (HERE / "transcribed" / name).read_text(encoding="utf8")
    return "\n".join(line for line in text.splitlines() if not line.startswith(("#", "=== str.")))


def amending_text(raw: bytes, key: str) -> str:
    """The amending act's text from its first article ('U Zakonu o …') to its signature, as one string."""
    rows = zg.rows(raw)
    start = next(i for i, r in enumerate(rows) if r.text.startswith(key))
    out = []
    for r in rows[start:]:
        if r.text.startswith("Bosna i Hercegovina"):
            break
        out.append(r.full)
    return " ".join(out)


def plain(text: str, compound: bool = False) -> str:
    text = "".join(c for c in text if c not in QUOTES)
    # a hyphen at a line end of the amending act: a divided word (joined) or a compound (kept)
    text = re.sub(r"(\w)-\s+(\w)", r"\1-\2" if compound else r"\1\2", text)
    text = " ".join(text.split())
    return text.replace(" ,", ",").replace(" .", ".")


def check_inserted(edits: list[dict], texts: dict[str, str]) -> int:
    """Every text an edit writes into the act is in the amending act it names, word for word once quotation marks,
    line-end divisions and a space before a comma are left out; an item label or paragraph number the edit adds
    ('4) ', listed in the act's notes) is not part of the check."""
    checked = 0
    for edit in edits:
        act = edit["by"].split()[0]
        for words in usk.inserted(edit):
            words = re.sub(r"^\(?\d{1,2}\)\s*", "", words)
            for piece in words.split("\n"):
                piece = re.sub(r"^\(?\d{1,2}\)\s*", "", piece)
                piece = piece.replace(" | ", " ")
                if piece.strip() and plain(piece) not in plain(texts[act]) \
                        and plain(piece) not in plain(texts[act], compound=True):
                    raise SystemExit(f"edit {edit['by']} {edit.get('article')}: {piece!r} not in the text of {act}")
            checked += 1
    return checked


def check_words(cut: list, articles: list[dict]) -> int:
    """The paragraphs carry exactly the words of the cut's body rows (not bold or italic: no heading or title), in
    any order (labels put back in front of their lines move words): no word lost or added by the reader."""
    printed: Counter = Counter()
    for r in cut:
        if not (r.bold or r.italic):
            printed.update(r.full.split())
    built: Counter = Counter()
    for a in articles:
        for p in a["paragraphs"]:
            built.update(p.replace(" | ", " ").split())
    missing, extra = printed - built, built - printed
    if missing or extra:
        raise SystemExit(f"word check: missing {sorted(missing.items())[:20]}, extra {sorted(extra.items())[:20]}")
    return sum(printed.values())


# ---------------------------------------------------------------- Zakon o unutarnjim poslovima (12/03)

WINANSI_1250 = str.maketrans("èæðÈÆÐ", "čćđČĆĐ")


def zh_case(text: str) -> str:
    """'•' is ž or Ž: Ž in a word of capitals ('DU•NOSTI', '•UPANIJA') and at the start of the noun Županija and its
    forms used as the canton's name; ž elsewhere. The exceptions, read on the scan, are in ZH_LOWER (lower case where
    the rule says Ž) and ZH_UPPER (capital where it says ž), each with the words around it."""
    def word(m: re.Match) -> str:
        w = m.group(0)
        letters = [c for c in w if c.isalpha() and c != "•"]
        if letters and all(c.isupper() for c in letters):
            return w.replace("•", "Ž")
        if w.startswith("•upanij") and re.match(r"•upanij(a|e|i|u|om|ama|ski|sk)", w):
            if re.match(r"•upanijsk", w):
                return "ž" + w[1:].replace("•", "ž")
            return "Ž" + w[1:].replace("•", "ž")
        return w.replace("•", "ž")
    out = re.sub(r"[\w•]*•[\w•]*", word, text)
    for before, after in ZH_FIXES:
        if before not in out:
            continue
        out = out.replace(before, after)
    return out


# (as the rule gives it, as printed): word-initial cases the rule decides wrongly, read on the scan of 12/03
ZH_FIXES: list[tuple[str, str]] = [
    ("drugih Županija - kantona", "drugih županija - kantona"),
    ("Ministarstava drugih Županija - kantona", "Ministarstava drugih županija - kantona"),
    ("Ustavu Federacije, Ustavu Županija, županijskim", "Ustavu Federacije, Ustavu županija, županijskim"),
    ("žalba ne odlaže izvršenje rješenja", "Žalba ne odlaže izvršenje rješenja"),
]
ZH_FIXES = [(a, b) for a, b in ZH_FIXES if a != b]

ZUP = {
    "slug": "zakon-o-unutarnjim-poslovima",
    "title": "Zakon o unutarnjim poslovima",
    "title_start": "O UNUTARNJIM",
    "expected": 45,
}


def zup_base(raw: bytes) -> tuple[list[dict], list]:
    rows = zg.rows(raw)
    previous_title = False
    for r in rows:
        r.text = zh_case(r.text.translate(WINANSI_1250))
        stripped = r.text.strip()
        chapter = bool(re.match(r"^[IVX]+\.\s+[A-ZČĆŽŠĐ, ]+$", stripped))
        caps = bool(re.fullmatch(r"[A-ZČĆŽŠĐ ,]{3,}", stripped))
        if zg.ARTICLE.match(stripped) or chapter or (previous_title and caps):
            r.font += "-Bold"
        previous_title = chapter or (previous_title and caps)
    cut = zg.cut_act(rows, ZUP["title_start"])
    built = zg.build(cut, zg.column_edges(rows), levels=((r"[IVX]+\.\s", 0), (r"[a-z]\)\s", "section")),
                     keep_breaks=("Nezavisni odbor:",))
    articles = built.articles
    for a in articles:   # items '1.' printed inline after a lead-in that ends ':' (čl. 48, 90): lines of its paragraph
        merged: list[str] = []
        for p in a["paragraphs"]:
            if merged and re.match(r"^\d{1,2}\.\s", p) and (merged[-1].split("\n")[0].endswith(":")):
                merged[-1] += "\n" + p
            else:
                merged.append(p)
        a["paragraphs"] = merged
    built.words = check_words(cut, articles)
    return articles, built


# ---------------------------------------------------------------- Zakon o policijskim službenicima (8/07)

ZPS = {
    "slug": "zakon-o-policijskim-sluzbenicima-zupanije-zapadnohercegovacke",
    "title": "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
    "title_start": "O POLICIJSKIM",
    "expected": 144,
}

# čl. 101 second paragraph: the table of leave days printed in two columns (read on the page), one row per line with
# its cells joined by ' | '
TABLE_101 = ("Godine radnog iskustva Radni dani od 6 mjeseci do 3 godine 18 od 3 do 5 godina 20 od 5 do 7 godina 22 "
             "od 7 do 10 godina 23 od 10 do 12 godina 24 od 12 do 15 godina 25 od 15 do 20 godina 27 od 20 do 25 "
             "godina 29 preko 25 godina 30")
TABLE_101_ROWS = ["Godine radnog iskustva | Radni dani", "od 6 mjeseci do 3 godine | 18", "od 3 do 5 godina | 20",
                  "od 5 do 7 godina | 22", "od 7 do 10 godina | 23", "od 10 do 12 godina | 24",
                  "od 12 do 15 godina | 25", "od 15 do 20 godina | 27", "od 20 do 25 godina | 29",
                  "preko 25 godina | 30"]


# čl. 112 third paragraph: the table of fines (three columns over two pages, read on the page), one row per line
TABLE_112_HEAD = "3) Novčana kazna za teže povrede službene dužnosti te prestanak radnoga odnosa izriču se prema sljedećoj tabeli:"
TABLE_112_ROWS = [
    "Bodovi | Minimalna mjera utemeljena na postotku osnovne jednomjesečne plaće | Maksimalna mjera utemeljena na "
    "postotku osnovne jednomjesečne plaće",
    "od 5 do 9 | kazna od 15 % za 2 mjeseca | kazna od 15% za 3 mjeseca",
    "od 10 do 14 | kazna od 15 % za 3 mjeseca | kazna od 20% za 4 mjeseca",
    "od 15 do 19 | kazna od 20% za 4 mjeseca | kazna od 30% za 5 mjeseci",
    "od 20 do 24 | kazna od 20% za 5 mjeseci | kazna od 30% za 6 mjeseci",
    "od 25 ili više | kazna od 20% za 6 mjeseci | prestanak radnog odnosa",
]


def table(article: dict, index: int, head: str, rows: list[str]) -> None:
    """Writes a table printed in columns as rows (cells joined by ' | '), after checking that the rows hold exactly the
    words the reader gave for the paragraph, in that order."""
    flat = " ".join(" ".join([head] + rows).replace(" | ", " ").split())
    if " ".join(article["paragraphs"][index].split()) != flat:
        raise SystemExit(f"{article['article']}: unexpected table paragraph {article['paragraphs'][index]!r}")
    article["paragraphs"][index] = "\n".join([head] + rows)


def zps_base(raw: bytes) -> tuple[list[dict], object]:
    rows = zg.rows(raw)
    cut = zg.cut_act(rows, ZPS["title_start"])
    built = zg.build(cut, zg.column_edges(rows))
    articles = built.articles
    a = next(x for x in articles if x["article"] == "čl. 101")
    head = "Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli:"
    if a["paragraphs"][1] != head + " " + TABLE_101:
        raise SystemExit(f"čl. 101: unexpected second paragraph {a['paragraphs'][1]!r}")
    if " ".join(" ".join(TABLE_101_ROWS).replace(" | ", " ").split()) != TABLE_101:
        raise SystemExit("čl. 101: the table rows do not give the printed words")
    built.words = check_words(cut, articles)
    a["paragraphs"][1] = "\n".join([head] + TABLE_101_ROWS)
    table(next(x for x in articles if x["article"] == "čl. 112"), 2, TABLE_112_HEAD, TABLE_112_ROWS)
    return articles, built


# ---------------------------------------------------------------- build

def edits_for(slug: str) -> list[dict]:
    return json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))


def write(folder: Path, articles: list[dict], meta: dict) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def texts_of(files: dict, folder: Path, offline: bool) -> dict[str, str]:
    texts = {}
    for issue, source in files.items():
        if "key" in source:
            texts[issue] = amending_text(fetch(source, folder, offline), source["key"])
        elif "transcription" in source:
            fetch(source, folder, offline)   # kept for the record; the text is the transcription
            texts[issue] = transcription(source["transcription"])
    return texts


def build_act(spec: dict, files: dict, base_issue: str, reader, notes: list[str], extra: dict,
              offline: bool) -> int:
    folder = ROOT / "corpus" / JURISDICTION / spec["slug"]
    raw = fetch(files[base_issue], folder, offline)
    for issue, source in files.items():
        if issue != base_issue and "key" not in source and "transcription" not in source:
            fetch(source, folder, offline)   # a copy kept for the record (the scan of 12/03)
    articles, built = reader(raw)
    texts = texts_of(files, folder, offline)
    edits = edits_for(spec["slug"])
    checked = check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    repealed = extra.get("repealed", {})
    problems = [p for p in check_sequence(articles)
                if not any(p.startswith(f"{k} has no text") for k in repealed)]
    if problems:
        raise SystemExit(f"{spec['slug']}: {problems[:8]}")
    if count_articles(articles) != spec["expected"]:
        raise SystemExit(f"{spec['slug']}: {count_articles(articles)} articles, expected {spec['expected']}")
    print(f"{spec['slug']}: {count_articles(articles)} articles; {len(log)} edits, {checked} inserted texts checked; "
          f"{built.words} words of the base checked; {len(built.breaks)} paragraph breaks by indent, {len(built.hyphens)} line-end hyphens")
    meta = {
        "title": spec["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} {extra['gazette']}",
        "source_urls": [MINISTRY_PAGE] + [s["url"] for s in files.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": extra["published"],
        "notes": notes + [
            "Paragraph breaks decided by indent (zzh_gazette.build; article numbers as in the base text, before the amending acts): "
            + ("; ".join(built.breaks) or "none") + ".",
            "Line-end hyphens: " + ("; ".join(built.hyphens) or "none (the gazette divides no word at a line end)")
            + ".",
            "Edits applied: " + "; ".join(log) + ".",
        ],
    }
    for key in ("paragraphs_by_position", "repealed"):
        if key in extra:
            meta[key] = extra[key]
    write(folder, articles, meta)
    return 0


def main() -> int:
    import zzh_internal_affairs_notes as notes   # noqa: PLC0415  (the long notes of each act)
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only")
    args = parser.parse_args()
    if args.only in (None, ZUP["slug"]):
        build_act(ZUP, ZUP_FILES, "12/03", zup_base, notes.ZUP_NOTES, notes.ZUP_EXTRA, args.offline)
    if args.only in (None, ZPS["slug"]):
        build_act(ZPS, ZPS_FILES, "8/07", zps_base, notes.ZPS_NOTES, notes.ZPS_EXTRA, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
