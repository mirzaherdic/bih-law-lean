#!/usr/bin/env python3
"""Ingests the FBiH law on security agencies and internal security services and the decree on alarm and video protection (MH-2920).

  python3 scripts/corpus/fbih_security_agencies.py [--offline]

Three acts: the law as published (78/08), the law with 67/13 applied (amend.py, edits in scripts/corpus/amendments/fbih-<slug>.json)
and the decree 72/15. The law's text is the Government's page, corrected to the gazette copy of 78/08 (GAZETTE) and compared with it
word by word; 67/13 is the Government's page, corrected to the text the Parliament adopted (SLIPS) and compared with that. The decree is
the Croatian text of the gazette issue. The notes are in fbih_security_agencies_notes.py. --offline reads the files in raw/.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import copy
import datetime as dt
import difflib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
from fbih_register import text_lines, unwrap  # noqa: E402
from fbih_register_bylaws import squeeze  # noqa: E402
from fbih_register_bylaws_2 import check_edits  # noqa: E402
from fbih_security_agencies_notes import DECREE, LAW, OLD_LAW  # noqa: E402
from fetch_act import ARTICLE, check_sequence, count_articles, download, split_articles  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

# (the Government's page, the gazette or the adopted text); each occurs once
GAZETTE = [("upoznati odgovono lice", "upoznati odgovorno lice"), ("evidenciju o licim zaposlenim", "evidenciju o licima zaposlenim"),
           ("ministar unutarnjih poslova", "ministar unutrašnjih poslova"), ("\nX. KAZNENE", "\nXI. KAZNENE"),
           ("članu 7. ovog zakona", "članu 7. ovog Zakona"), ("stupanja na snagu ovog zakona", "stupanja na snagu ovog Zakona")]
SLIPS = [("?GENCIJAMA", "AGENCIJAMA"), ("koje ima odobrenja obavljanje", "koje ima odobrenje za obavljanje"),
         ("predviđeno radon vrijeme", "predviđeno radno vrijeme"), ("zc,štite", "zaštite"), ("iz stav? 1.", "iz stava 1."),
         ("zaštite i 10) zaštitu", "zaštite i\n10) zaštitu"),
         ("zaštitno- dojavno", "zaštitno-dojavno"), ("život čuvara. Zabranjeno je", "život čuvara.\nZabranjeno je")]
# Lines the gazette's columns break or run on, read back as printed.
DECREE_LAYOUT = [("članka 3. stavka\n(2) ove", "članka 3. stavka (2) ove"), ("iz stavka\n(1) ovoga članka ne smiju", "iz stavka (1) ovoga članka ne smiju"),
                 ("iz stavka\n(1) ovoga članka mogu", "iz stavka (1) ovoga članka mogu"), ("člankom 20.\nZakona", "člankom 20. Zakona"),
                 ("stavka 1.\nZakona", "stavka 1. Zakona"), ("neposrednog\nnapada", "neposrednog napada"), ("tehničkih\nsredstava i opreme koji se koriste za obavljanje poslova tehničke zaštite predviđenih", "tehničkih sredstava i opreme koji se koriste za obavljanje poslova tehničke zaštite predviđenih"),
                 ("(članak\n28. stavak", "(članak 28. stavak"), ("dragocjenosti i aa) druga", "dragocjenosti i\naa) druga"),
                 ("stavak (1)); aa) ako", "stavak (1));\naa) ako"), ("(članak 45.); bb) ako", "(članak 45.);\nbb) ako"),
                 ("ove uredbe; cc) ako", "ove uredbe;\ncc) ako")]


def fixed(text: str, fixes: list) -> str:
    for old, new in fixes:
        if text.count(old) != 1:
            raise SystemExit(f"fix {old!r}: {text.count(old)} places, expected 1")
        text = text.replace(old, new)
    return text


def folder(slug: str) -> Path:
    return ROOT / "corpus" / "fbih" / slug


def raw(slug: str, file: dict, offline: bool) -> bytes:
    path = folder(slug) / "raw" / file["name"]
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(download(file["url"])[0])
    return path.read_bytes()


def differences(a: str, b: str) -> list[str]:
    """Word and punctuation differences that do not vanish without spaces; case counts, the form of quotation marks does not."""
    x, y = (re.findall(r"\w+|[.,;:()/\"]", re.sub("[„“”]", '"', t)) for t in (a, b))
    return [f"{' '.join(x[max(0, i - 4):i])} | {' '.join(x[i:j])} => {' '.join(y[k:m])}"
            for tag, i, j, k, m in difflib.SequenceMatcher(None, x, y, False).get_opcodes()
            if tag != "equal" and "".join(x[i:j]) != "".join(y[k:m])]


def between(text: str, start: str, end: str) -> str:
    return text[text.index(start):text.index(end)].strip()


def law(offline: bool) -> tuple[list[dict], str]:
    """The articles of 78/08 and the text of 67/13."""
    slug, files = LAW["slug"], LAW["files"]
    page = fixed("\n".join(text_lines(raw(slug, files[0], offline))), GAZETTE)
    gazette = "\n".join(pdf_lines(raw(slug, files[2], offline), ARTICLE))
    left = differences(between(page, "I. OSNOVNE", "\nPREDSJEDAVAJUĆI"), between(gazette, "I. OSNOVNE", "\nPredsjedavajući"))
    if left:
        raise SystemExit("78/08: page and gazette differ:\n" + "\n".join(left))
    articles = split_articles(page[:page.index("\nPREDSJEDAVAJUĆI")].split("\n"), line_paragraphs=True)
    change = fixed("\n".join(unwrap(text_lines(raw(slug, files[1], offline)))[0]), SLIPS)
    adopted = "\n".join(pdf_lines(raw(slug, files[3], offline), ARTICLE))
    left = differences(between(change, "Član 1.\n", "\nPredsjedavajući"), between(adopted, "Član 1.\n", "\nPREDSJEDAVAJUĆI"))
    if left != LAW["left"]:
        raise SystemExit("67/13: page and adopted text differ:\n" + "\n".join(left))
    return articles, change


def decree(offline: bool) -> list[dict]:
    lines = pdf_lines(raw(DECREE["slug"], DECREE["files"][0], offline), ARTICLE)
    text = "\n".join(lines)
    text = fixed(text[text.index("I. TEMELJNE ODREDBE"):text.index("\nV. broj 1173/2015")], DECREE_LAYOUT)
    text = re.sub(r"(?m)^Član 4\.$", "Članak 4.", text)
    chunks = re.split(r"(?m)^Članak (\d+)\.\n", text)
    titles, articles = chunks[0].split("\n"), []
    part = section = ""
    for number, body in zip(chunks[1::2], chunks[2::2]):
        joined = " ".join(titles).strip()
        found = re.match(r"((?:[IVX]+)\. [^a-z]+?)?(?: ?(\d\. .+))?$", joined)
        if joined and not found:
            raise SystemExit(f"čl. {number}: titles {joined!r}")
        if joined and found[1]:
            part, section = found[1].strip(), ""
        if joined and found[2]:
            section = found[2]
        body_lines, titles = body.rstrip("\n").split("\n"), []
        while re.match(r"(?:[IVX]+\. [A-ZČĆŠŽĐ]|\d\. [A-ZČĆŠŽĐ]|[A-ZČĆŠŽĐ ,]+$)", body_lines[-1]):
            titles.insert(0, body_lines.pop())
        heading = re.match(r"\((?!\d)((?:[^()]|\([^()]*\))+)\)\s", "\n".join(body_lines))
        if not heading:
            raise SystemExit(f"čl. {number}: no title")
        rest = "\n".join(body_lines)[heading.end():].strip()
        paragraphs = re.split(r"\n(?=\(\d\) )", rest)
        for p in paragraphs:
            for line in p.split("\n")[1:]:
                if not re.match(r"(?:\d{1,2}|[a-z]{1,2})\) ", line):
                    raise SystemExit(f"čl. {number}: broken line {line!r}")
        articles.append({"article": f"čl. {number}", "part": part} | ({"section": section} if section else {})
                        | {"heading": re.sub(r"\s+", " ", heading[1]), "paragraphs": paragraphs})
    return articles


def write(act: dict, articles: list[dict], log: list[str]) -> None:
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["articles"]:
        raise SystemExit(f"{act['slug']}: {problems} ({count_articles(articles)} articles)")
    meta = {"title": act["title"], "jurisdiction": "fbih", "rank": act["rank"], "gazette": act["gazette"], "published": act["published"],
            "source_urls": [f["url"] for f in act["files"]],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False,
            "articles": count_articles(articles)}
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    meta["notes"] = act["notes"] + ([f"Amendments applied (edits in scripts/corpus/amendments/fbih-{act['slug']}.json; every inserted text was "
                                     "found in 67/13): " + "; ".join(log) + "."] if log else [])
    base = folder(act["slug"])
    base.mkdir(parents=True, exist_ok=True)
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{act['slug']}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    args = parser.parse_args()
    articles, change = law(args.offline)
    write(OLD_LAW, articles, [])
    articles = copy.deepcopy(articles)
    edits = json.loads((HERE / "amendments" / f"fbih-{LAW['slug']}.json").read_text(encoding="utf8"))
    check_edits(edits, {"67/13": squeeze(change)})
    write(LAW, articles, amend.apply(articles, edits))
    write(DECREE, decree(args.offline), [])
    return 0


if __name__ == "__main__":
    sys.exit(main())
