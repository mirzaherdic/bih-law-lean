#!/usr/bin/env python3
"""Ingests fourteen school and preschool bylaws of Srednjobosanski kanton (MH-3191): supervision, school boards, pupils with
difficulties, the professional exam, subject and grade exams, excursions, own revenue and the criteria for exemption from
fees, the finance ministry's rulebook on own public revenue, the register of secondary schools, experimental programmes, and the conditions, the records and the compulsory
programme of preschool institutions.

  python3 scripts/corpus/sbk_school_rulebooks.py [--offline] [slug …]

Sources. Acts of 2014 to 2026: the whole issues on the Government's site, the Bosnian edition of each. Acts of 2003 to 2006:
the Ministry's Word-made PDFs of the Croatian edition, since the gazette site posts issues from 2013 only. The supervision
rulebook 6/15 has its amendments 5/22 and 7/26 applied by amend.py, and the professional exam rulebook 3/14 its amendments
16/20, 2/22, 3/22 and 12/26 (scripts/corpus/amendments/canton-srednjobosanski-<slug>.json); every inserted text is checked to be in the gazette page.

The reading is sbk_spatial.py's. What the page prints otherwise than the layout step or the splitter reads it is listed per act:
`titles` (lines of the act's title and of division titles), `breaks`, `continues`, `fixes`. Notes: sbk_school_rulebooks_notes.json.

--offline uses the files already in each act's raw/ folder.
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
import sbk_spatial as spatial  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

ITEM = re.compile(r"- |[a-z]\) |\d+\. ")
READ = "2027-01-01"
START = "P R A V I L N I K"
MINISTRY = "https://mozks-ksb.ba/wp-content/uploads/2019/"
OLD = spatial.SITE + "/media/documents/sluzbene/"

FILES = {
    "6/15": {"url": OLD + "2015/bosanski_jezik_sluzbene_novine_6_2015.pdf", "file": "sn-sbk-06-2015.pdf",
             "sha256": "92df6d8d11bd75f2dd72b9e12e22857f01733fe2962c0fa3b87ce6e9ccad8a70"},
    "8/15": {"url": OLD + "2015/bosanski_jezik_sluzbene_novine_8_2015.pdf", "file": "sn-sbk-08-2015.pdf",
             "sha256": "f9a8499f431682ff8f83e54c73c4cc67c548778e8d1b94aea4baa47c89c5eecf"},
    "13/14": {"url": OLD + "2014/bosanski_jezik_sluzbene_novine_13_2014.pdf", "file": "sn-sbk-13-2014.pdf",
              "sha256": "72141c292c8ea1dbdfa82e517017303b232a80df748972703a4acd045e087872"},
    "3/14": {"url": OLD + "2014/bosanski_jezik_sluzbene_novine_3_2014.pdf", "file": "sn-sbk-03-2014.pdf",
             "sha256": "3900d246c3a3ccc5b1f89b78ac67ba6aef1c843810f51f6d92c9f03ca7195930"},
    "16/20": {"url": OLD + "2020/Slubene%20novine%20SBK%20br.16%20%20-%202020.pdf", "file": "sn-sbk-16-2020.pdf",
              "sha256": "7f31782be48348868d0c2e0733c1bfde693ac441801bd90f52241bc2ced7caa7"},
    "2/22": {"url": spatial.SITE + "/media/documents/br%202%202022.pdf", "file": "sn-sbk-02-2022.pdf",
             "sha256": "cae2e77067b0c07737f0a333adf6ed50e41e302630d5fa63b24edb9fb9aa69a5"},
    "3/22": {"url": OLD + "2022/Slubene%20novine%20SBK%20br.%2003-2022.pdf", "file": "sn-sbk-03-2022.pdf",
             "sha256": "4f32366299743a421c542b59115d2ad07d6cd872f3aca1d87b0448a1e5715b2e"},
    "13/15": {"url": OLD + "2015/bosanski_jezik_sluzbene-novine_13_2015.pdf", "file": "sn-sbk-13-2015.pdf",
              "sha256": "fb05bfb03be2fbb6565a32a35f22ad419a564de162e339657d1645ce220c4a79"},
    "2/20": {"url": OLD + "2020/Slubene%20novine%20SBK%20br.2%20%20-%202020.pdf", "file": "sn-sbk-02-2020.pdf",
             "sha256": "a65c0999a90b65c251c988f49d260a420da260b1f83a0d31818fa6de2f6ac644"},
    "13/06": {"url": MINISTRY + "11/Pravilnik-o-odgoju-i-obrazovanju-djece-s-teskocama-u-razvoju-i-s-posebnim-obrazovnim-"
                     "potrebama-u-osnovnoj-i-srednjoj-skoli.pdf", "file": "mozks-pravilnik-13-06.pdf",
              "sha256": "9ed57f42d7ac52bd60a4411bb4c04d27637242098718376ec63b2a4318a7efeb"},
    "10/03": {"url": MINISTRY + "11/Pravilnik-o-polaganju-predmetnih-i-razrednih-ispita-u-osnovnoj-skoli.pdf",
              "file": "mozks-pravilnik-10-03.pdf",
              "sha256": "2be4ed02646c1ab233a3c9492cac8e206df74a1a5e141e0191a8f7479f076dcc"},
    "3/05": {"url": MINISTRY + "11/Pravilnik-o-postupku-utvr%C4%91ivanja-uvjeta-za-upis-u-registar-srednjih-%C5%A1kola.pdf",
             "file": "mozks-pravilnik-3-05.pdf",
             "sha256": "7195a2aa435ce6d267c9b6e07c845dd728450e0d28a9dd9df1e3f3a892e98c46"},
    "4/03": {"url": MINISTRY + "11/Pravilnik-o-uvjetima-i-na%C4%8Dinu-ostvarivanja-eksperimentalnih-programa-u-osnovnim-"
                    "%C5%A1kolama.pdf", "file": "mozks-pravilnik-4-03.pdf",
             "sha256": "8c2978cc6b7f5b6643f753869980154578dca1630ebde73e7cf9ee6231dfcdf6"},
    "5/22": {"url": OLD + "2022/Slubene%20novine%20SBK%20br.%2005-2022.pdf", "file": "sn-sbk-05-2022.pdf",
             "sha256": "4e43e7e1c02d1943fc7cc861fb9cffeff61521306715c0be8d6999eb79d94eed"},
    "5/26": {"url": spatial.SITE + "/media/documents/NOVINE%205-26.pdf", "file": "sn-sbk-05-2026.pdf",
             "sha256": "27b4eb235178b8910a756e01ed4828b3abd3e620f952e8ba01769ddf974313ee"},
    "7/26": {"url": spatial.SITE + "/media/documents/NOVINE%207-26.pdf", "file": "sn-sbk-07-2026.pdf",
             "sha256": "357ae9cd6e09e70dc7ae7b8d10cb3ba79999f8418d2cfa3e5fbe0087a9e15350"},
    "12/26": {"url": spatial.SITE + "/files/SN%20-%20br.%2012.pdf", "file": "sn-sbk-12-2026.pdf",
              "sha256": "2c26cc3961f347923b8473723577312dfc18a9fab2e8d93a57e2be5df27d40e3"},
    "4/16": {"url": OLD + "2016/Sluzbene%20novine%20SBK%204%202016.pdf", "file": "sn-sbk-04-2016.pdf",
             "sha256": "0d3b80cd98aceb3b2cf8ddf65779bf0fcd201524cfba478bde80aafd03fa0c65"},
    "6/19": {"url": OLD + "2019/Slubene%20novine%20SBK%20br.6.pdf", "file": "sn-sbk-06-2019.pdf",
             "sha256": "6618580d491693d9f64366d51417ef4d64c6b9922e2da1c11752f5404f18da5b"},
    "6/24": {"url": spatial.SITE + "/media/documents/Binder%206.pdf", "file": "sn-sbk-06-2024.pdf",
             "sha256": "4a2ee2bcb72a15dbe2f987d3296d648c3b83aa63bbc92aac2836013626928543"},
    "2003": {"url": MINISTRY + "10/Pravilnik-o-posebnim-uvjetima-i-mjerilima-ostvarivanja-programa-pred%C5%A1kolskog-odgoja"
                    ".pdf", "file": "mozks-pravilnik-01-38-311-03.pdf",
             "sha256": "afdb06c97bb3527c1c8604196731a4c1ba08a6891da5482e977d738ff468eef6"},
}

# file: the key in FILES; pages: 0-based first, end; after: the line the act is cut after (its item number; None: the file holds
# the act alone); titles: how many lines after START are the act's title; compounds: hyphens at a line end, each a compound's
ACTS = json.loads((HERE / "sbk_school_rulebooks_acts.json").read_text(encoding="utf8"))
NOTES = json.loads((HERE / "sbk_school_rulebooks_notes.json").read_text(encoding="utf8"))


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    source = FILES[number]
    path = folder / "raw" / source["file"]
    raw = usk.fetch(source["url"], path, offline or path.exists())
    digest = hashlib.sha256(raw).hexdigest()
    if digest != source["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {source['sha256']}")
    return raw


def only(lines: list[str], start: str, whole: bool) -> int:
    found = [i for i, line in enumerate(lines) if (line == start if whole else line.startswith(start))]
    if len(found) != 1:
        raise SystemExit(f"a line starting {start!r} found {len(found)} times")
    return found[0]


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    breaks = spatial.BREAKS + tuple(act.get("breaks", []))
    lines, hyphens = usk.joined_lines(spatial.some_pages(raw, *act["pages"]), breaks=breaks)
    at = lines.index(act["after"]) if act.get("after") else 0
    first = lines.index(act.get("start", START), at)
    end = next(i for i in range(first, len(lines)) if usk.SIGNATURE.match(lines[i]))
    annex = lines[lines.index(act["annex"]["from"], end):] if "annex" in act else []
    lines = lines[first + 1 + act["titles"]:end]
    lines, _, joined = usk.rejoin(lines, hyphens, tuple(act.get("continues", [])), breaks=breaks)
    for title in act.get("joined_titles", []):    # a title, or a table row, printed over several lines
        i = only(lines, title[0], True)
        if lines[i:i + len(title)] != title:
            raise SystemExit(f"title {title!r}: {lines[i:i + len(title)]}")
        lines[i:i + len(title)] = [" ".join(title).replace("- ", "-")]
    for old, new in act.get("fixes", []):    # the line starting `old` starts with `new`, its last line taking the rest
        i = only(lines, old, False)
        lines[i:i + 1] = new[:-1] + [new[-1] + lines[i][len(old):]]
    text = "\n".join(lines + annex)
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    if kept != sorted(act.get("compounds", [])):
        raise SystemExit(f"{act['title']}: line-end hyphens {kept}")
    articles = points(lines) if act.get("points") else usk.unmask(split_articles(usk.mask(lines, True)))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{act['title']}: {count_articles(articles)} articles: {problems[:5]}")
    if act.get("by_position"):
        for article in articles:
            article["paragraphs"] = by_position(article["paragraphs"])
    if annex:
        articles.append(annex_entry(annex, act["annex"]))
    return articles, {"joined": joined, "kept": kept}


def points(lines: list[str]) -> list[dict]:
    """An act divided into points with a Roman number on a line of its own ("IV."): the entries "čl. IV", as in the cantonal
    decisions of that form."""
    articles: list[dict] = []
    for line in lines:
        number = re.fullmatch(r"([IVX]+)\.", line)
        if number:
            articles.append({"article": f"čl. {number.group(1)}", "paragraphs": []})
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def by_position(paragraphs: list[str]) -> list[str]:
    """One entry per printed paragraph of an act that numbers none and cites them by position ('stavak 2. ovoga članka'); list
    items ("- …", "a) …", "1. …") stay with the paragraph they follow."""
    out: list[str] = []
    for line in "\n".join(paragraphs).split("\n"):
        if out and ITEM.match(line):
            out[-1] += "\n" + line
        else:
            out.append(line)
    return out


def annex_entry(lines: list[str], spec: dict) -> dict:
    """The annex as one entry: paragraphs start at the lines listed in `paragraphs`, every other line is an item of one."""
    lines = lines[spec["skip"]:]
    for old, new in spec.get("fixes", []):
        i = only(lines, old, False)
        lines[i] = new + lines[i][len(old):]
    lines, _, _ = usk.rejoin(lines, [], tuple(spec.get("continues", [])), breaks=tuple(spec["paragraphs"]))
    paragraphs: list[str] = []
    for line in lines:
        if not paragraphs or line.startswith(tuple(spec["paragraphs"])):
            paragraphs.append(line)
        else:
            paragraphs[-1] += "\n" + line
    return {"article": spec["entry"], "part": "", "heading": spec["heading"], "paragraphs": paragraphs}


def amending_text(raw: bytes, number: str, act: dict) -> str:
    """The pages of an amending rulebook as one line; `divided`: words its page divides at a line or page end."""
    spec = act["amendments"][number]
    lines, _ = usk.joined_lines(spatial.some_pages(raw, *spec["pages"]))
    text = " ".join(" ".join(lines).split())
    for word in spec.get("divided", []):    # "uči-telje", and "odgojno- obrazovni" over a page end, "odgojno - obrazovnih"
        if word not in text:
            raise SystemExit(f"{number}: {word!r} not on the page")
        text = text.replace(word, word.replace(" ", "") if " " in word else "".join(word.rsplit("-", 1)))
    return text


def build(slug: str, offline: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / spatial.JURISDICTION / slug
    articles, report = act_articles(fetch(act["file"], folder, offline), act)
    files, log = [act["file"], *act.get("amendments", {})], []
    if len(files) > 1:
        edits = json.loads((HERE / "amendments" / f"{spatial.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {n: amending_text(fetch(n, folder, offline), n, act) for n in files[1:]})
        log = amend.apply(articles, edits)
    meta = {
        "title": act["title"],
        "jurisdiction": spatial.JURISDICTION,
        "rank": "bylaw",
        "gazette": act.get("gazette") or f"{spatial.GAZETTE_NAME} {', '.join(files)}",
    }
    if "published" in act:
        meta["published"] = {"issue": act["file"], **act["published"]}
    meta |= {
        "source_urls": [FILES[n]["url"] for n in files],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [NOTES["check"]] + [
            f"Files read on {READ}: " + "; ".join(f"{FILES[n]['file']}, SHA-256 {FILES[n]['sha256']}" for n in files) + ".",
            "Text as extracted (scripts/corpus/sbk_school_rulebooks.py): lines joined into paragraphs; the enacting clause above "
            "the title and the signature left out."
            + (" Lines rejoined where the layout step broke a paragraph: " + "; ".join(report["joined"]) + "."
               if report["joined"] else "")
            + (" Line-end hyphens, each a compound's, kept: " + ", ".join(report["kept"]) + "." if report["kept"] else ""),
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: v for k, v in a.items() if v}, ensure_ascii=False) + "\n")
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("consolidation", "norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} entries, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    parser.add_argument("slugs", nargs="*", help="only these acts")
    args = parser.parse_args()
    for slug in args.slugs or ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
