#!/usr/bin/env python3
"""Ingests the laws on weapons and on public order of Županija Zapadnohercegovačka and Županija Posavska (MH-1648).

  python3 scripts/corpus/zzh_zp_weapons_order.py [--offline] [--only SLUG] [--dump]

  canton-posavski (Narodne novine Županije Posavske)
    zakon-o-oruzju-i-streljivu                       4/18, amended by 11/22 and 8/25
    zakon-o-prekrsajima-protiv-javnog-reda-i-mira    2/16, amended by 18/21
  canton-zapadnohercegovacki (Narodne novine Županije Zapadnohercegovačke)
    zakon-o-oruzju-i-streljivu                       5/17, amended by 16/18, 9/19 and 2/21
    zakon-o-javnom-redu-i-miru                       4/09, not amended

No consolidated text of any of them was found: the amending laws are applied by amend.py from
scripts/corpus/amendments/<canton>-<slug>.json, and every text an edit writes into an act is checked against the text of
the amending law it names (check_inserted: letter for letter, white space and quotation marks aside).

Županija Posavska: whole issues from the Government's Proton Drive share, read with the layout functions of
zp_education.py. Županija Zapadnohercegovačka: the gazette pages the Ministry of Internal Affairs posts (mupzzh.gov.ba),
read with zzh_gazette.py; the pages of 4/09 are a scan without a text layer, transcribed by hand
(scripts/corpus/transcribed/). In 5/17 the reader needs three corrections, made by `prepare` on the layout alone:
an item label printed inline is split off; a citation carried to the start of a line ('stavka / (1) ovoga članka') is
not a label; an indented '(N)' starts a paragraph. The numbering of the paragraphs and items of every article is
checked afterwards (check_numbering), and the words of the act are counted before and after (check_words).

--offline uses only the files already in each act's raw/ folder. --dump prints the articles before the amendments.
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
import usk_education as usk  # noqa: E402
import zp_education as zp  # noqa: E402
import zzh_gazette as zg  # noqa: E402
import zzh_internal_affairs as zzh  # noqa: E402
import zzh_zp_weapons_order_notes as notes  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

ZP, ZZH = "canton-posavski", "canton-zapadnohercegovacki"
WEAPONS = "zakon-o-oruzju-i-streljivu"

# Issues of Narodne novine Županije Posavske: file in raw/, folder and name in the share, SHA-256, font corrections
ZP_ISSUES = {
    "2/16": {"file": "nn-zp-2016-02.pdf", "folder": "2010-2019/2016", "name": "Narodne novine ŽP broj 2_.pdf",
             "sha256": "bebcd6e955d136ac318c88c4332d583341cb5c8d00d82386e15b2d781359242b", "translate": zp.WRONG},
    "4/18": {"file": "nn-zp-2018-04.pdf", "folder": "2010-2019/2018", "name": "Narodne novine ŽP broj 4_.pdf",
             "sha256": "b38711535b338f140e59e9498022afb967eef1a0e7c661f2627092fead20f685", "translate": zp.WRONG},
    "18/21": {k: zp.ISSUES["18/21"][k] for k in ("file", "folder", "name", "sha256", "translate")},
    "11/22": {k: zp.ISSUES["11/22"][k] for k in ("file", "folder", "name", "sha256", "translate")},
    "8/25": {"file": "nn-zp-2025-08.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 8.pdf",
             "sha256": "9c3e598d83f264d960af5ca586e6e6a0e55c8715ec16060ab9a970910691e95e", "translate": None},
}
ZZH_FILES = {
    "5/17": zzh.src("ZAKON-O-ORUZJU-I-STRELJIVU-ZUPANIJE-ZAPADNOHERCEGOVACKE-05-17.pdf",
                    "9c8f5a861842a3e5c81814b14960089ccbe80d14f05cbd3d0e6deb6a4729f07f"),
    "16/18": zzh.src("Zakon-o-izmjenama-i-dopunama-Zakona-o-oruzju-i-streljivu-16-18.pdf",
                     "9299549c75dd0a549dca72f852cad45a8fea00b42b3faecd1967477b92a25f17"),
    "9/19": zzh.src("Zakon-o-izmjenama-Zakona-o-oruzju-i-streljivu-9-19.pdf",
                    "1fd5912293a947dc5da2702f25e8cc3ed5dd63a114c43165285e36909508141b"),
    "2/21": zzh.src("Zakon-o-izmjenama-i-dopunama-Zakona-o-oruzju-i-streljivu-2-21.pdf",
                    "da1dbf0d497dd2af67e388753009dbdfa3f54e927880bf7482784fb3baa05273"),
    "4/09": zzh.src("Zakon-o-javnom-redu-i-miru-Narodne-novine-Zupanije-Zapadnohercegovacke-broj-4-09.pdf",
                    "88f07b28a25b490d535b6eac4de7c0d0a1d11b63967c82dc3936bb2555947790"),
}

ACTS = {
    (ZP, WEAPONS): {
        "title": "Zakon o oružju i streljivu", "base": "4/18", "amendments": ["11/22", "8/25"],
        "date": "2018-07-10", "date_source": "the issue's masthead ('Godina 23 Broj 4 / Orašje, 10. srpanj 2018. godine')",
        "start": "ZAKON", "skip": ["o oružju i streljivu"], "expected": 73, "after": 78,
        "irregular": {"čl. 24": "1 2 3 4 5 6 7 5"},   # the second (5) is (8) since 11/22 čl. 12
        "splits": [
            {"at": "aa) Pravna osoba", "reason": "čl. 63 st. 1: tač. z) and aa) are printed in one paragraph"},
            {"join": "Županiji;", "reason": "čl. 5 st. 2 podtač. 39: the last word of the item, on a line of its own"},
        ],
    },
    (ZP, "zakon-o-prekrsajima-protiv-javnog-reda-i-mira"): {
        "title": "Zakon o prekršajima protiv javnog reda i mira", "base": "2/16", "amendments": ["18/21"],
        "date": "2016-04-19", "date_source": "the issue's masthead ('Godina 21 Broj 2 / Orašje, 19. travanj 2016. godine')",
        "start": "ZAKON", "skip": ["o prekršajima protiv javnog reda i mira"], "expected": 16, "after": 16,
        "numbered_paragraphs": True,
        "splits": [
            {"join": "REDA I MIRA I PREKRŠAJNE SANKCIJE", "reason": "the title of Poglavlje II, printed over two lines"},
            {"at": "lj) tko dojavom", "reason": "čl. 8 st. 5: tač. l) ends without punctuation at the column's edge"},
            {"join": "c) i d) ovog Zakona.", "reason": "čl. 9 st. 3: a citation of items carried to the next line"},
            {"join": "(3) i (4) ovog članka mogu", "reason": "čl. 10 st. 5: a citation of paragraphs carried to the next line"},
            {"join": "ODREDBE", "reason": "the title of Poglavlje III, printed over two lines"},
        ],
        # split_articles reads "5. (5)" as a line of st. 4; it opens st. 5 (MH-1667)
        "own_paragraph": {"čl. 10": "5. (5) Zaštitne mjere"},
    },
    (ZZH, WEAPONS): {
        "title": "Zakon o oružju i streljivu", "base": "5/17", "amendments": ["16/18", "9/19", "2/21"],
        "date": "2017-04-10", "date_source": "the running header of the gazette pages ('PONEDJELJAK 10. TRAVNJA 2017.')",
        "irregular": {"čl. 23": "- 2"},   # 16/18 čl. 4 adds st. (2) to an unnumbered text
        "title_start": "O ORUŽJU I", "expected": 94, "after": 97,
    },
    (ZZH, "zakon-o-javnom-redu-i-miru"): {
        "title": "Zakon o javnom redu i miru", "base": "4/09", "amendments": [],
        "date": "2009-03-18", "date_source": "the running header of the scanned pages ('SRIJEDA, 18. OŽUJKA 2009.')",
        "transcription": f"{ZZH}-zakon-o-javnom-redu-i-miru-4-09.txt", "expected": 28, "after": 28,
    },
}
# A line of the amending laws that opens their text, and the words that end it
ZP_AMENDING = {"18/21": "U Zakonu o prekršajima protiv javnog reda i mira", "11/22": "U Zakonu o oružju i streljivu",
               "8/25": "U Zakonu o oružju i streljivu"}


def zp_lines(folder: Path, number: str, offline: bool) -> tuple[list[str], list[str], dict]:
    issue = ZP_ISSUES[number]
    path = folder / "raw" / issue["file"]
    if not path.exists():
        if offline:
            raise SystemExit(f"{path} is missing")
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(issue["folder"].split("/") + [issue["name"]])))
    raw = path.read_bytes()
    digest = hashlib.sha256(raw).hexdigest()
    if digest != issue["sha256"]:
        raise SystemExit(f"{path}: SHA-256 {digest}, expected {issue['sha256']}")
    lines, hyphens, counts = zp.paragraph_lines(raw, issue["translate"])
    return lines, hyphens, dict(counts)


def zp_amending_text(lines: list[str], key: str) -> str:
    start = next(i for i, line in enumerate(lines) if line.startswith(key))
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(zp.SIGNATURE))
    return " ".join(lines[start:end])


def letters(text: str) -> str:
    """The text without white space and quotation marks: the amending laws set both irregularly ('„ ,osim', '7.ovog')."""
    return "".join(c for c in text if not c.isspace() and c not in zzh.QUOTES + "‚,")


def check_inserted(edits: list[dict], texts: dict[str, str]) -> int:
    """Every text an edit writes into an act is in the amending law it names. A comma is left out of the comparison,
    since the laws print ',,' for an opening quotation mark; edits marked "inflected" carry a case form of words the law
    names in the nominative ('u odgovarajućem padežu')."""
    plain = {n: letters(t) for n, t in texts.items()}
    checked = 0
    for edit in edits:
        if edit.get("inflected"):
            continue
        for words in usk.inserted(edit) + ([edit["text"]] if edit["op"] == "set_title" else []):
            for piece in words.split("\n"):
                piece = re.sub(r"^\(\d+[a-z]?\)\s*", "", piece)
                if letters(piece) not in plain[edit["by"].split()[0]]:
                    raise SystemExit(f"edit {edit['by']} {edit.get('article')}: {piece!r} not in the amending law")
                checked += 1
    return checked


def edits_for(canton: str, slug: str) -> list[dict]:
    path = HERE / "amendments" / f"{canton}-{slug}.json"
    return json.loads(path.read_text(encoding="utf8")) if path.exists() else []


def finish(canton: str, slug: str, act: dict, articles: list[dict], texts: dict[str, str], extra_notes: list[str],
           sources: dict) -> None:
    """Applies the edits, checks the result and writes meta.json and articles.jsonl."""
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    check_numbering(articles, act.get("irregular", {}))
    edits = edits_for(canton, slug)
    checked = check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["after"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['after']}; {problems[:5]}")
    check_numbering(articles, act.get("irregular", {}))
    name = zp.GAZETTE_NAME if canton == ZP else zzh.GAZETTE_NAME
    meta = {
        "title": act["title"],
        "jurisdiction": canton,
        "rank": "law",
        "gazette": f"{name} {', '.join([act['base']] + act['amendments'])}",
        "source_urls": sources["urls"],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": act["base"], "date": act["date"], "source": act["date_source"]},
        "source_files": sources["files"],
        "notes": notes.NOTES[canton, slug] + extra_notes
        + (["Amending laws applied with scripts/corpus/amend.py (scripts/corpus/amendments/"
            f"{canton}-{slug}.json; every word written into the act is checked against the amending law's text): "
            + "; ".join(log) + "."] if log else []) + [notes.AMENDMENT_CHECK[canton, slug]],
    }
    folder = ROOT / "corpus" / canton / slug
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(edits)} edits, {checked} inserted texts checked")


NUMBERED = re.compile(r"^(?:\((\d+)\)|(\d+)\.\s)")


def check_numbering(articles: list[dict], irregular: dict[str, str]) -> None:
    """The paragraphs of an article are all unnumbered or numbered 1, 2, 3 …; `irregular` names the articles that the
    gazette numbers otherwise, with the sequence printed."""
    for a in articles:
        found = [NUMBERED.match(p) for p in a["paragraphs"]]
        printed = " ".join((m.group(1) or m.group(2)) if m else "-" for m in found)
        regular = " ".join(str(i) for i in range(1, len(found) + 1))
        if printed not in (regular, "-") and irregular.get(a["article"]) != printed:
            raise SystemExit(f"{a['article']}: paragraphs numbered {printed}")


def split_own_paragraphs(articles: list[dict], openings: dict[str, str]) -> None:
    """Makes a paragraph of its own of the line that `openings` names, joined to the paragraph before it."""
    for name, opening in openings.items():
        article = next(a for a in articles if a["article"] == name)
        text = "\x00".join(article["paragraphs"])
        if text.count("\n" + opening) != 1:
            raise SystemExit(f"{name}: {opening!r} is not one line inside a paragraph")
        article["paragraphs"] = text.replace("\n" + opening, "\x00" + opening).split("\x00")


def build_zp(slug: str, offline: bool, dump: bool) -> None:
    act = ACTS[ZP, slug]
    folder = ROOT / "corpus" / ZP / slug
    lines, hyphens, counts = zp_lines(folder, act["base"], offline)
    lines = zp.apply_splits(zp.cut(lines, act["start"], act["skip"]), act["splits"])
    text = "\n".join(lines)
    articles = split_articles(lines, numbered_paragraphs=act.get("numbered_paragraphs", False))
    split_own_paragraphs(articles, act.get("own_paragraph", {}))
    if dump:
        show(articles)
        return
    texts = {n: zp_amending_text(zp_lines(folder, n, offline)[0], ZP_AMENDING[n]) for n in act["amendments"]}
    kept = sorted({h for h in hyphens if h in text})
    extra = [
        notes.ZP_SOURCE,
        notes.ZP_TEXT,
        "Paragraph boundaries set by hand where the layout does not show them, each read on the page: "
        + "; ".join(f"{s.get('at') or s.get('join')!r} ({s['reason']})" for s in act["splits"]) + ".",
        "Characters the issue's fonts map to wrong code points were corrected before the lines were joined: "
        + ", ".join(f"'{a}' to '{b}' ({counts[a]}× in the issue)" for a, b in zip(*zp.WRONG) if counts.get(a))
        + " ('Ċ' and 'Ď' both stand for a lower-case 'đ'; U+F02D is the list dash of the Symbol font).",
    ] + ([f"Hyphens at line ends kept, each a compound's: {', '.join(kept)}."] if kept else [])
    numbers = [act["base"]] + act["amendments"]
    finish(ZP, slug, act, articles, texts, extra, {
        "urls": [zp.SHARE, zp.SITE],
        "files": {n: {k: ZP_ISSUES[n][k] for k in ("folder", "name", "sha256")} for n in numbers}})


# ---------------------------------------------------------------- Županija Zapadnohercegovačka

ITEM_LABEL = re.compile(r"^((?:[a-zčćžšđ]|lj|nj|dž|aa|bb|cc|čč|ćć|dd|đđ|ee|ff|gg|hh|ii|jj|kk|ll|mm|nn|oo|pp|rr)\))\s*(\S.*)$")
# The row above ends inside a citation, so a label at the start of the next row is the rest of it
DANGLING = re.compile(r"(?:\b(?:stav(?:ka|ku|kom|ak|ci|cima|aka)?|toč(?:ka|ke|ki|kom|kama|aka)|član(?:ka|ku|ak|aka|cima)|st\.|čl\.|toč\.))\s*$")
# … or the row's own text goes on as a citation
CITED = re.compile(r"^(?:[,.;)]|(?:i|ili|do)\s+(?:\(?\d+\)|[a-zčćžšđ]\)|stav|toč|član)|ovo(?:g|ga)\s+(?:član|Zakon|zakon|stav)"
                   r"|(?:toč|stav|član)\w*\s)")


def prepare(cut: list, edges: dict) -> list[str]:
    """Corrects the labels of the rows in place on the layout alone (module docstring); returns what was unlabelled."""
    log = []
    for i, r in enumerate(cut):
        if r.bold and zg.ARTICLE.match(r.text.strip()):
            continue
        if not r.label:
            m = ITEM_LABEL.match(r.text)
            if m:
                r.label, r.label_x, r.text = m.group(1), r.x0, m.group(2)
                r.font = "regular"   # čl. 5 sets the lines that open its items bold or italic
        if not r.label or not i:
            continue
        above = cut[i - 1]
        if DANGLING.search(above.full) or CITED.match(r.text):
            log.append(f"{above.full[-30:]!r} / {r.full[:30]!r}")
            r.text, r.x0, r.label, r.label_x = r.full, min(r.x0, r.label_x), "", 0.0
        elif re.match(r"^\(\d+\)$", r.label):
            r.label_x = edges[(r.page, 0 if r.label_x < 290 else 1)][0]
    return log


def transcribed_lines(name: str) -> list[str]:
    """The transcription's lines, a line marked '+CONT+ ' joined to the last one of the page before."""
    out: list[str] = []
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        if line.startswith(("#", "=== str.")) or not line.strip():
            continue
        if line.startswith("+CONT+ "):
            out[-1] += " " + line[len("+CONT+ "):]
        else:
            out.append(line)
    return out[2:]   # the title, 'ZAKON' and 'O JAVNOM REDU I MIRU'


def zzh_amending_text(raw: bytes) -> str:
    """The amending law from its first article ('U Zakonu o oružju i streljivu …'; 9/19 prints no 'U') to its signature."""
    rows = zg.rows(raw)
    start = next(i for i, r in enumerate(rows) if "Zakonu o oružju i streljivu" in r.text)
    end = next(i for i in range(start, len(rows)) if rows[i].text.startswith("Bosna i Hercegovina"))
    return " ".join(r.full for r in rows[start:end])


def check_transcribed(articles: list[dict], lines: list[str]) -> None:
    """The articles carry every word of the transcription, in its order, titles counted once."""
    built, seen = [], {}
    for a in articles:
        for field in ("part", "section"):
            if a.get(field) and seen.get(field) != a[field]:
                built.append(a[field])
            seen[field] = a.get(field)
        built += [f"Članak {a['article'][4:]}.", a.get("heading", ""), *a["paragraphs"]]
    if " ".join(" ".join(built).split()) != " ".join(" ".join(lines).split()):
        a, b = " ".join(" ".join(built).split()), " ".join(" ".join(lines).split())
        k = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
        raise SystemExit(f"the articles do not give back the transcription: {a[k-60:k+60]!r} / {b[k-60:k+60]!r}")


def check_items(articles: list[dict]) -> None:
    """Prints every article whose list labels do not run a), b), c) … so that it can be read (on --dump)."""
    for a in articles:
        for p in a["paragraphs"]:
            labels = [m.group(1) for m in re.finditer(r"(?m)^([a-zčćžšđ]{1,2})\)", p)]
            plain = [c * n for n in (1, 2) for c in "abcdefghijklmnoprstuvz"]
            if labels != plain[:len(labels)]:
                print(f"items of {a['article']}: {' '.join(labels)}")


def build_zzh(slug: str, offline: bool, dump: bool) -> None:
    act = ACTS[ZZH, slug]
    folder = ROOT / "corpus" / ZZH / slug
    numbers = [act["base"]] + act["amendments"]
    raw = {n: zzh.fetch(ZZH_FILES[n], folder, offline) for n in numbers}
    if "transcription" in act:
        lines = transcribed_lines(act["transcription"])
        articles = split_articles(lines)
        for i, a in enumerate(articles):   # 'Odjeljak A. …' is a section title, as in the canton's other acts
            if " / Odjeljak " in a.get("part", ""):
                a["part"], section = a["part"].split(" / ")
                articles[i] = {"article": a["article"], "part": a["part"], "section": section,
                               **{k: v for k, v in a.items() if k not in ("article", "part")}}
        check_transcribed(articles, lines)
        extra = [notes.TRANSCRIPTION]
        texts = {}
    else:
        rows = zg.rows(raw[act["base"]])
        cut = zg.cut_act(rows, act["title_start"])
        edges = zg.column_edges(rows)
        carried = prepare(cut, edges)
        built = zg.build(cut, edges)
        articles = built.articles
        words = zzh.check_words(cut, articles)
        texts = {n: zzh_amending_text(raw[n]) for n in act["amendments"]}
        if dump:
            print("\n".join(["carried: " + c for c in carried] + ["break: " + b for b in built.breaks]
                            + ["hyphen: " + h for h in built.hyphens]))
        extra = [notes.ZZH_TEXT.format(words=words, carried=len(carried), breaks="; ".join(built.breaks) or "none",
                                       hyphens="; ".join(built.hyphens) or "none")]
    if dump:
        check_items(articles)
        show(articles)
        return
    finish(ZZH, slug, act, articles, texts, [notes.ZZH_SOURCE] + extra, {
        "urls": [zzh.MINISTRY_PAGE] + [ZZH_FILES[n]["url"] for n in numbers],
        "files": {n: {"name": ZZH_FILES[n]["file"], "sha256": ZZH_FILES[n]["sha"]} for n in numbers}})


def show(articles: list[dict]) -> None:
    for a in articles:
        print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
        for i, p in enumerate(a["paragraphs"], 1):
            print(f"[{i}] {p}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted({f"{c}/{s}" for c, s in ACTS}), help="canton/slug")
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for canton, slug in ACTS:
        if args.only in (None, f"{canton}/{slug}"):
            (build_zp if canton == ZP else build_zzh)(slug, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
