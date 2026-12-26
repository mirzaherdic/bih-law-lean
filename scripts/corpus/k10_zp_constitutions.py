#!/usr/bin/env python3
"""Ingests the constitutions of Kanton 10 (Hercegbosanska županija) and of Županija Posavska (MH-2241):

  python3 scripts/corpus/k10_zp_constitutions.py [k10|zp] [--offline] [--dump]

  * k10: Ustav Hercegbosanske županije, the consolidated text of 3/96 (a scan, transcribed by eye: scripts/corpus/transcribed/),
         with Amendments I to X (9/00, 9/04, 10/05) and the judgment U-11/97 of the Constitutional Court of FBiH applied by amend.py.
  * zp:  Ustav Županije Posavske, the official consolidated text of 15/23. To check it, the recipe also applies all the amendments
         (3/96, 7/99, 3/00, 5/00, 7/04, 18/21) to the text of 1/96 and compares the two, article by article: the articles whose
         words differ must be those the notes record.

Every paragraph an edit writes must stand in the gazette's text of the amendments (letters and digits compared), and every word it
inserts too. The files are tied to their SHA-256; those of Županija Posavska come from the Government's Proton Drive share
(proton_drive.py, as in zp_health.py). Notes: k10_zp_constitutions_notes.py. --offline uses the files in raw/. Python 3 standard
library.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import doc_text  # noqa: E402
import pdf_text  # noqa: E402
from attorney_appointments import check_edits  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from hnk_government_constitution import transcription  # noqa: E402
from k10_zp_constitutions_notes import ACTS  # noqa: E402
from usk_education import fetch  # noqa: E402
from zp_civil_service import pages_of  # noqa: E402
from zp_health import SHARE  # noqa: E402

HEAD = re.compile(r"Članak (\d+[a-c]?)\.")
ITEM = re.compile(r"[a-z]\) |- ")
NUMBER = re.compile(r"\d\. ")
# the letters the fonts of the issues 18/21 and 15/23 draw under wrong code points
LETTERS = str.maketrans("ţŢĉĈĊ", "žŽčČđ")


def read_file(act: dict, name: str, offline: bool, share: list) -> bytes:
    spec, path = act["files"][name], ROOT / "corpus" / act["jurisdiction"] / act["slug"] / "raw" / name
    if "url" in spec:
        raw = fetch(spec["url"], path, offline or path.exists())
    else:
        if not path.exists():
            if offline:
                raise SystemExit(f"{path} missing (run without --offline)")
            import proton_drive
            share[:] = share or [proton_drive.Share(SHARE)]
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(share[0].download(share[0].find(spec["path"].split("/"))))
        raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != spec["sha256"]:
        raise SystemExit(f"{name} is not the file read (SHA-256)")
    return raw


def text_lines(raw: bytes, spec: dict) -> list[str]:
    """The lines of one gazette file between `first` and `end`; the Word files print 'đ' as '/'."""
    if raw[:4] == b"%PDF":
        lines = [t.translate(LETTERS) for t in pdf_text.pdf_lines(pages_of(raw, *spec["pages"]))]
    else:
        lines = [re.sub(r"(?<=[^\W\d])/(?=[^\W\d])", "đ", t) for t in doc_text.doc_paragraphs(raw)]
    for word in spec.get("hyphenated", []):              # a compound the layout step joined at a line end
        lines = [t.replace(word.replace("-", ""), word) for t in lines]
    lines = [" ".join(t.split()) for t in lines if t.strip()]
    first = next(i for i, t in enumerate(lines) if t.startswith(spec["first"]))
    end = next(i for i in range(first, len(lines)) if lines[i].startswith(spec["end"])) if "end" in spec else len(lines)
    return lines[first:end]


def rejoin(lines: list[str], layout: list) -> list[str]:
    """Lines the file breaks or runs together, and a misprinted heading, put right; each is named in the notes."""
    for old, new in layout:
        at = [i for i in range(len(lines)) if [t[:len(o)] for t, o in zip(lines[i:], old)] == old]
        if len(at) != 1:
            raise SystemExit(f"{old} found {len(at)} times")
        i = at[0]
        lines[i:i + len(old)] = [" ".join(lines[i:i + len(old)])] if new is None else new
    return lines


def base_lines(act: dict, raw: bytes) -> list[str]:
    if "text" in act:
        return [t for t in transcription(act["text"]) if t[0] != "#"]
    return rejoin(text_lines(raw, act["files"][act["base"]]), act["layout"])


def split(lines: list[str], titles: dict[str, str]) -> list[dict]:
    """The articles; `titles` gives each printed title its level: division, power (a part of it) or section."""
    articles: list[dict] = []
    division = power = section = ""
    seen = set()
    for t in lines:
        if m := HEAD.fullmatch(t):
            part = f"{division} / {power}" if power else division
            articles.append({"article": f"čl. {m[1]}", "part": part} | ({"section": section} if section else {}) | {"paragraphs": []})
        elif t in titles:
            seen.add(t)
            if titles[t] == "division":
                division, power, section = t, "", ""
            elif titles[t] == "power":
                power, section = t, ""
            else:
                section = t
        elif not articles:
            continue                                    # the enacting clause and the title
        elif articles[-1]["paragraphs"] and (ITEM.match(t) or NUMBER.match(t)      # "1." is a list item only under a lead-in
                                             and articles[-1]["paragraphs"][-1].split("\n")[0][-1] == ":"):
            articles[-1]["paragraphs"][-1] += "\n" + t
        else:
            articles[-1]["paragraphs"].append(t)
    if missing := set(titles) - seen:
        raise SystemExit(f"titles not found: {missing}")
    return articles


def squash(text: str) -> str:
    return re.sub(r"[\W_]+", "", text)


def check_paragraphs(edits: list[dict], law: str) -> None:
    """Every line an edit writes as a whole stands in the text of the amendments."""
    whole = squash(law)
    for e in edits:
        article = e["article"] if isinstance(e.get("article"), dict) else {}
        new = [e.get("text", ""), *e.get("paragraphs", []), *article.get("paragraphs", [])]
        for line in "\n".join(new).split("\n"):
            if squash(line) not in whole:
                raise SystemExit(f"{e['by']}: not in the amendments: {line}")


def official_lines(act: dict, raw: bytes) -> list[str]:
    """The lines of an official consolidated text without its footnotes: their numbers are taken off in order, so none is missed."""
    spec = act["official"]
    lines = [t for t in text_lines(raw, act["files"][spec["file"]]) if not re.match(spec["footnotes"], t)]
    out, n = [], spec["first_note"]
    for t in lines:
        t = re.sub(r"^[\uf000-\uf0ff•]\s*", "- ", t)        # a list bullet
        while m := re.search(rf"(?<=[^\d\s]) ?{n}(?=$| [A-Z])", t):
            t, n = t[:m.start()] + t[m.end():], n + 1
        if m := re.match(r"(Članak \d+\.)([a-c]?) (.+)", t):
            out += [m[1][:-1] + m[2] + ".", m[3]]
        elif not re.fullmatch(r"[a-z]\)", t):            # a deleted point: only its letter is printed
            out.append(re.sub(r"^([a-z]\)) \1", r"\1", t))
    if n != spec["last_note"] + 1:
        raise SystemExit(f"footnote {n} not found")
    return rejoin(out, spec["layout"])


def differences(ours: list[dict], official: list[dict]) -> list[str]:
    a, b = ({x["article"]: squash("".join(x["paragraphs"])) for x in side} for side in (ours, official))
    if list(a) != list(b):
        raise SystemExit(f"articles differ: {set(a) ^ set(b)}")
    return [k for k in a if a[k] != b[k]]


def build(act: dict, offline: bool, dump: bool) -> None:
    folder, share = ROOT / "corpus" / act["jurisdiction"] / act["slug"], []
    raws = {name: read_file(act, name, offline, share) for name in act["files"]}
    articles = split(base_lines(act, raws[act["base"]]), act["titles"])
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["base_articles"] + 1)]:
        raise SystemExit(f"{len(articles)} articles in the first text")
    official = act.get("official")
    law = "\n".join(t for name, raw in raws.items() if name not in (act["base"], official and official["file"])
                    for t in text_lines(raw, act["files"][name]))
    edits = json.loads((HERE / "amendments" / act["edits"]).read_text(encoding="utf8"))
    check_edits(edits, law)
    check_paragraphs(edits, law)
    amend.apply(articles, edits)
    if official:
        ours, articles = articles, split(official_lines(act, raws[official["file"]]), official["titles"])
        if (found := differences(ours, articles)) != official["differ"]:
            raise SystemExit(f"articles that differ from the amendments applied to 1/96: {found}")
        if dump:
            mine = {a["article"]: a["paragraphs"] for a in ours}
            for a in articles:
                if a["article"] in official["differ"]:
                    print(a["article"], *difflib.unified_diff("\n".join(mine[a["article"]]).split(), "\n".join(a["paragraphs"]).split(),
                                                              "applied", "official", n=1, lineterm=""), sep="\n  ")
    if problems := [p for p in check_sequence(articles) if not p.endswith("has no text")]:
        raise SystemExit(f"{problems}")
    empty = [a["article"] for a in articles if not a["paragraphs"]]
    if empty != list(act["repealed"]):
        raise SystemExit(f"articles without text {empty}, recorded {list(act['repealed'])}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a.get('part')} | {a.get('section')}]"] + [f"¶ {p}" for p in a["paragraphs"]]))
        return
    meta = {"title": act["title"], "jurisdiction": act["jurisdiction"], "rank": "constitution", "gazette": act["gazette"],
            "source_urls": act["source_urls"], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": bool(official)}
    if official:
        meta["consolidation"] = official["consolidation"]
    meta |= {"paragraphs_by_position": True, "articles": count_articles(articles), "notes": act["notes"],
             "published": act["published"], "repealed": act["repealed"]}
    old = folder / "meta.json"
    if old.exists() and (kept := json.loads(old.read_text(encoding="utf8")).get("validity")):
        meta["validity"] = kept                         # written by hand (corpus/README.md, "Validity dates")
    order = ("article", "part", "section", "paragraphs")
    (folder / "articles.jsonl").write_text("".join(
        json.dumps({k: a[k] for k in order if a.get(k) or k == "paragraphs"}, ensure_ascii=False) + "\n" for a in articles),
        encoding="utf8")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("act", nargs="?", choices=sorted(ACTS), help="one act only")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles")
    args = parser.parse_args()
    for name in [args.act] if args.act else list(ACTS):
        build(ACTS[name], args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
