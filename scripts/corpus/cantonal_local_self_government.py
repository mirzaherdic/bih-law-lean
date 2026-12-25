#!/usr/bin/env python3
"""Ingests the laws on local self-government of six FBiH cantons (MH-1360, MH-1379, MH-1685).

  python3 scripts/corpus/cantonal_local_self_government.py [--act usk|zp|zzh|ks|zdk|hbz] [--offline] [--dump]

  * usk: Zakon o lokalnoj samoupravi Unsko-sanskog kantona, 8/11 (the gazette's own archive);
  * zp:  Zakon o lokalnoj samoupravi Županije Posavske, 15/19 (the Government's Proton Drive share);
  * zzh: Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke, 3/09 with 18/11 and 11/17 applied
         (scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-lokalnoj-samoupravi-zupanije-zapadnohercegovacke.json;
         the Ministry of Justice and Administration's scan of the gazette pages with a recognised text layer);
  * ks:  Zakon o lokalnoj samoupravi (prečišćeni tekst), 22/00 (Općina Centar Sarajevo's copy);
  * zdk: Zakon o lokalnoj samoupravi, Službene novine ZDK 13/98 with 8/00 and 2/05 applied (MH-1379): scans without a text
         layer, transcribed by hand (scripts/corpus/transcribed/); the recipe checks that the issues are the files transcribed.
  * hbz: Zakon o lokalnoj samoupravi, Narodne novine Hercegbosanske županije 4/98 with 13/00 and 10/05 applied (MH-1685): the
         Cantonal Court in Livno's copies of the gazette pages, transcribed (4/98 and 13/00 are scans).

The text layers are read with the functions of the cantons' other recipes. FIXES sets the words a scan's recognition
misread, or the breaks a layout step lost, to those of the rendered page; each fix is met the number of times it says.
Other cantons: corpus/sources/several.md, "FBiH cantons: laws on local self-government (MH-1360)". --offline uses the
originals in the acts' raw/ folders.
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
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from cantonal_local_self_government_notes import ACTS  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402

ARTICLE = re.compile(r"^(?:Član|Članaka?) (\d+)\.$")
PART = re.compile(r"^(?:POGLAVLJE )?[IVX]+(?:\.| -) ?(?:- )?[A-ZČĆŽŠĐ]{4}")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ]+$")
DASH = re.compile(r"^[-•] ")            # list items of the transcribed acts
SECTION = re.compile(r"^\d\. (?:Zajedničke odredbe|Općinsko vijeće|Općinski načelnik|Savjet općinskog načelnika)$", re.I)
ITEM = re.compile(r"^(?:[a-zčćžšđ]{1,2}\)|\d{1,2}[.)]) ")
# Items labelled with a letter of two characters or a diacritic, which the layout step runs into the item before.
RUN_IN = re.compile(r"(?<=[;,]) ((?:č|ć|dž|đ|lj|nj|š)\) )")
# The running headers of the scan as the recognition read them ("/ UI’ AN 11 Ii / A", "ž u ? a n i j k z A P", …).
ZZH_RUNNING = re.compile(r"^(?:STRANICA \d|UTORAK ?,|UI.ORAK|/\.? ?U|ž u \?|ŽU PA|ŽUPANIJI)")


def download(act: dict, path: Path) -> bytes:
    if act["key"] == "zp":
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        return share.download(share.find(act["share_path"]))
    with urllib.request.urlopen(urllib.request.Request(act["url"], headers={"User-Agent": USER_AGENT}), timeout=120) as r:
        return r.read()


def read(act: dict, offline: bool) -> bytes:
    path = folder(act) / "raw" / act["file"]
    if not (offline and path.exists()):
        data = download(act, path)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    if (digest := hashlib.sha256(data).hexdigest()) != act["sha256"]:
        raise SystemExit(f"{path.name}: SHA-256 {digest}, not {act['sha256']}: the file changed")
    return data


def folder(act: dict) -> Path:
    return ROOT / "corpus" / act["jurisdiction"] / act["slug"]


def between(lines: list[str], first: str, last: str) -> list[str]:
    """From the first division title to the line before the signature block."""
    start = lines.index(first)
    return lines[start:next(i for i in range(start, len(lines)) if lines[i].startswith(last))]


def act_lines(act: dict, raw: bytes) -> list[str]:
    """The act's lines, from its first division title to the line before the signature block."""
    if act["key"] == "zp":
        lines, _, _ = zp.paragraph_lines(zps.pages_of(raw, 1, act["pages"]), zp.WRONG)
    elif act["key"] == "ks":
        lines = [t.translate(str.maketrans("ĈĉĊ", "Ččđ")) for t in pdf_text.pdf_lines(raw, re.compile(r"^Ĉlan \d+\.$"))]
    else:
        lines = [" ".join(t.split()) for t in pdf_text.pdf_lines(raw, re.compile(r"^Članaka? \d+\.$"))]
    return between(lines, act["first"], act["last"])


def transcription(act: dict, number: str) -> list[str]:
    """The transcribed law's lines, page markers and comments left out."""
    path = HERE / "transcribed" / f"{act['jurisdiction']}-{act['slug']}-{number.replace('/', '-')}.txt"
    return [t for t in path.read_text(encoding="utf8").splitlines() if t.strip() and not t.startswith(("#", "=== str. "))]


def transcribed_articles(act: dict, offline: bool) -> list[dict]:
    """The first text of a transcribed act, once each issue is known to be the file that was transcribed."""
    for issue in act["issues"].values():
        read(act | issue, offline)
    return split_act(act, between(transcription(act, act["base"]), act["first"], act["last"]))


def fixed(act: dict, text: str) -> str:
    for old, new, *count in act["fixes"]:
        if text.count(old) != (count[0] if count else 1):
            raise SystemExit(f"{act['key']}: fix met {text.count(old)} times: {old!r}")
        text = text.replace(old, new)
    return text


def split_act(act: dict, lines: list[str]) -> list[dict]:
    if act["key"] == "zzh":
        lines = [t for t in lines if not ZZH_RUNNING.search(t)]
    text = RUN_IN.sub(r"\n\1", fixed(act, "\n".join(lines) + "\n"))
    articles: list[dict] = []
    part = section = ""
    title = False                       # the line before was a division title, which may go on
    for t in text.split("\n")[:-1]:
        paragraphs = articles[-1]["paragraphs"] if articles else []
        if m := ARTICLE.match(t):
            articles.append({"article": f"čl. {m[1]}", "part": part} | ({"section": section} if section else {})
                            | {"paragraphs": []})
            title = False
        elif PART.match(t):
            part, section, title = t, "", True
        elif SECTION.match(t):
            section, title = t, False
        elif title and CAPS.match(t):
            part += " " + t
        elif title:
            raise SystemExit(f"{act['key']}: under a division title: {t[:80]!r}")
        elif act["titles"] and "heading" not in articles[-1]:
            if not re.match(r"^\(\D.*\)$", t):
                raise SystemExit(f"{articles[-1]['article']}: {t[:80]!r} is no title")
            articles[-1]["heading"] = t
        elif not paragraphs:
            paragraphs.append(t)
        elif ITEM.match(t) or ("issues" in act and DASH.match(t)):
            paragraphs[-1] += "\n" + t
        elif m := re.match(r"^\((\d+)\) ", t):
            if int(m[1]) != len(paragraphs) + 1:
                raise SystemExit(f"{articles[-1]['article']}: paragraph {t[:60]!r} after {len(paragraphs)}")
            paragraphs.append(t)
        elif t[0].islower():
            # a list without labels (KS čl. 42), or a paragraph cut by the end of a column or page
            paragraphs[-1] += ("\n" if act["key"] == "ks" else " ") + t
        elif act["key"] == "ks" or "issues" in act:
            paragraphs.append(t)        # no paragraph of the act is numbered
        else:
            raise SystemExit(f"{articles[-1]['article']}: a line of no known shape: {t[:80]!r}")
    return articles


def usk_articles(act: dict, raw: bytes) -> tuple[list[dict], list[str]]:
    articles, report = usk.act_articles(raw, act["usk"])
    for a in articles:
        a["paragraphs"] = [RUN_IN.sub(r"\n\1", re.sub(r"^\(l\) ", "(1) ", p)).replace("\n1) ", "\nl) ")
                           for p in a["paragraphs"]]
    return articles, report["joined"]


def words(text: str) -> set[str]:
    return set(re.findall(r"\w+", text))


def apply_edits(act: dict, raw: bytes, articles: list[dict]) -> int:
    """Applies the edits; every word one inserts is in the amending laws' text or in the words it replaces."""
    path = HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json"
    if not path.exists():
        return 0
    edits = json.loads(path.read_text(encoding="utf8"))
    if "issues" in act:
        usk.check_inserted(edits, {n: " ".join(" ".join(transcription(act, n)).split()) for n in act["issues"]})
        amend.apply(articles, edits)
        return len(edits)
    text = "\n".join(pdf_text.pdf_lines(raw))
    known = words(text[text.index("U Zakonu o lokalnoj sam oupravi"):])
    for e in edits:
        article = e["article"] if isinstance(e["article"], dict) else {}
        new = words("\n".join([e.get("new", ""), e.get("text", ""), *article.get("paragraphs", [])]))
        if missing := new - known - words(e.get("old", "")):
            raise SystemExit(f"{e['by']}: words not in the amending laws: {missing}")
    amend.apply(articles, edits)
    return len(edits)


def build(act: dict, offline: bool, dump: bool) -> None:
    raw = b"" if "issues" in act else read(act, offline)
    joined: list[str] = []
    if "issues" in act:
        articles = transcribed_articles(act, offline)
    elif act["key"] == "usk":
        articles, joined = usk_articles(act, raw)
    else:
        articles = split_act(act, act_lines(act, raw))
    if len(articles) != act["base_articles"]:
        raise SystemExit(f"{act['key']}: {len(articles)} articles in the first text")
    edits = apply_edits(act, raw, articles)
    empty = {f"{a} has no text" for a in act.get("repealed", {})}     # deleted without renumbering
    if problems := [p for p in check_sequence(articles) if p not in empty]:
        raise SystemExit(f"{act['key']}: {problems[:5]}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']} | {a.get('section')}] {a.get('heading', '')}"]
                            + [f"¶ {p}" for p in a["paragraphs"]]))
        return
    meta = {"title": act["title"], "jurisdiction": act["jurisdiction"], "rank": "law", "gazette": act["gazette"],
            "source_urls": act["source_urls"], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": "consolidation" in act}
    meta |= {k: act[k] for k in ("consolidation", "published", "paragraphs_by_position", "repealed") if k in act}
    meta |= {"articles": count_articles(articles), "notes": act["notes"]
             + ([f"Lines rejoined where the layout step broke a paragraph at a column or page end: {'; '.join(joined)}."]
                if joined else []) + ([f"Edits applied: {edits}."] if edits else [])}
    order = ("article", "part", "section", "heading", "paragraphs")
    with (folder(act) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if k in a}, ensure_ascii=False) + "\n")
    (folder(act) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['jurisdiction']}/{act['slug']}: {count_articles(articles)} articles, {edits} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--act", choices=sorted(ACTS), help="one act only")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles, write nothing")
    args = parser.parse_args()
    for key in [args.act] if args.act else list(ACTS):
        build({"key": key} | ACTS[key], args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
