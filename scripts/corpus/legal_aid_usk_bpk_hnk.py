#!/usr/bin/env python3
"""Ingests the laws on free legal aid of three FBiH cantons (MH-2887).

  python3 scripts/corpus/legal_aid_usk_bpk_hnk.py [--offline] [--only usk|bpk|hnk] [--dump]

  * usk  Unsko-sanski: 22/12 with 3/16 and 7/24
  * bpk  Bosansko-podrinjski: 2/13
  * hnk  Hercegovačko-neretvanski: 7/13 with 3/26

Every act is read from scripts/corpus/transcribed/ (one line per paragraph, title or list item). Where a text layer
exists (usk 22/12, hnk 3/26, and the whole issue bpk 2/13 in the gazette archive), the transcription must have exactly the
same letters, digits and marks as the act in it (compare). The amending laws are applied by amend.py from
amendments/<canton>-<slug>.json; every inserted text must stand in the amending law's transcription.
--offline uses the files in each act's raw/ folder; --dump prints the articles as published instead of writing.
Sources: corpus/sources/several--legal-aid.md (MH-2828, MH-2887).
"""
import argparse
import collections
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402

TITLE, SLUG = "Zakon o pružanju besplatne pravne pomoći", "zakon-o-pruzanju-besplatne-pravne-pomoci"
ZAVOD = "https://www.zbpp-usk.ba/files/media/"
HNK = "http://mpulshnk.gov.ba/wp-content/uploads/"
BPK = "https://www.bpkg.gov.ba/media/images/2011/"

# "files": issue -> (file in raw/, address, SHA-256); "whole": the whole issue, where that is the file with the text layer;
# "layer": issue whose file has a text layer -> (PDF pages, or None for all, first words of the act there, first words after
# it); "alone": starts of unnumbered (or misnumbered) paragraphs that the splitter leaves in the paragraph above
ACTS = {
    "usk": {
        "canton": "canton-unsko-sanski", "gazette": "Službeni glasnik Unsko-sanskog kantona", "expected": 48, "after": 48,
        "files": {
            "22/12": ("sg-usk-22-12.pdf", ZAVOD + "676e76b5160b5.pdf", "551481f9fc10a7ca7a3b10cc9954812873b50de7df48250ef7a27c67cbd355fd"),
            "3/16": ("sg-usk-3-16.pdf", ZAVOD + "676e76cb78b3b.pdf", "61403ed72ae87c53058e0ff1167c1eb2c9668a58063ef10eff45897f039125d5"),
            "7/24": ("sg-usk-7-24.pdf", ZAVOD + "676e76e097704.pdf", "ae21a28e59ba8a008ca081d304c0be5195ee17027e98d296cf5e2cb2b5337b79"),
        },
        "layer": {"22/12": (None, "ZAKON O PRUŽANJU", "Broj 01-02-1-385/12")},
        "alone": {"čl. 6": "4) Pravna pomoć iz stava (1)", "čl. 26": "Pravni zastupnik može biti postavljen"},
        "published": ("2012-08-10", "the issue's masthead ('Godina XVI - Broj 22 / 10. augusta 2012.')"),
        "repealed": {"čl. 15": ("3/16 čl. 1", "član 15. briše se."), "čl. 21": ("3/16 čl. 4", "Član 21. Zakona briše se."),
                     "čl. 24": ("3/16 čl. 7", "Član 24. briše se."), "čl. 44": ("3/16 čl. 8", "Član 44. briše se.")},
    },
    "bpk": {
        "canton": "canton-bosansko-podrinjski", "gazette": "Službene novine Bosansko-podrinjskog kantona Goražde", "expected": 45, "after": 45,
        "files": {
            "2/13": ("sn-bpk-2-13.pdf", BPK + "05/Zakon-o-pru%C5%BEanju-besplatne-pravne-pomo%C4%87i-u-BPK.pdf",
                     "d1bc3298457ddb07a565a32199f78968edbe5cc6ee5bab6a934108e911513d82"),
        },
        "whole": {"2/13": ("sn-bpk-2-13-whole-issue.pdf", BPK + "07/novine-02-13.pdf", "def8b23e54e3d7a4b23a63efeb623d66142b7b226829830d8e3024c4b575193f")},
        "layer": {"2/13": (None, "Z A K O N O PRUŽANJU BESPLATNE", "Broj:01-02-70/13")},
        "alone": {"čl. 37": "U okviru rada Zavoda"},
        "published": ("2013-02-05", "the running header of the gazette pages ('05. februar/veljača 2013 … Broj 2 – strana 157')"),
    },
    "hnk": {
        "canton": "canton-hercegovacko-neretvanski", "gazette": "Službene novine Hercegovačko-neretvanskog kantona", "expected": 51, "after": 52,
        "files": {
            "7/13": ("sn-hnk-7-13.pdf", HNK + "2024/01/Zakon-o-pruzanju-besplatne-pravne-pomoci.pdf",
                     "34780826a9c20272224cd2d92183f56c21159f94d018e7fb8960b8b2c3aa77c9"),
            "3/26": ("sn-hnk-3-26.pdf", HNK + "2026/05/Zakon-o-izmjenama-i-dopunama-Zakona-o-pruzanju-besplatne-pravne-pomoci-HNK-3-26.pdf",
                     "964cdf8fb7ec5847c986d3b5bcfb5c7fdfdbd63e321edfbb0ab35c1a490f43ad"),
        },
        "layer": {"3/26": (None, "ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O PRUŽANJU", "Bosna i Hercegovina Federacija")},
        "published": ("2013-07-15", "the running header of the gazette pages ('15. juli, 2013. … Broj 7 - Strana 3')"),
    },
}
CHECKED = ("Transcription: scripts/corpus/transcribed/, one line per paragraph; the recipe scripts/corpus/legal_aid_usk_bpk_hnk.py "
           "checks that it has the same characters as the text layer of {} (white space and hyphens aside).")
NOTES = {
    "usk": [
        "No consolidated text: the law as published in 22/12 of 10. 8. 2012 (pp. 1029 to 1037; Broj 01-02-1-385/12, adopted 18. 7. 2012) with "
        "the Zakon o izmjenama i dopunama 3/16 of 10. 2. 2016 (item 85; Broj 01-02-1-262/16, 25. 1. 2016; in force the day after publication) and the "
        "Zakon o dopunama 7/24 of 7. 3. 2024 (item 269; Broj 01/1-2-45-268/24, 21. 2. 2024; applies from 1. 4. 2024) applied. The law entered into "
        "force on the eighth day after publication and applies from the day the institute began to work (čl. 48), a date not found.",
        "Source: the gazette pages on the site of the canton's institute for free legal aid (zbpp-usk.ba). 3/16 and 7/24 are scans, transcribed by "
        "hand. " + CHECKED.format("22/12"),
        "Amendment check (2026-12-29): the text of the gazette's issues 5/24 to 29/26 (23. 12. 2026) names no later amendment; four files (ids 669 to "
        "672) are scans without text and were not read. The Government's programme printed in 7/26 plans an amending law (draft in May, proposal in "
        "August) on the means test: check again. Between 22/12 and 7/24 the citation in 7/24 ('22/12 i 3/16') was relied on.",
        "How the amendments were read: 3/16 čl. 5 deletes the words 'potpuno ili djelomično' in čl. 22 st. (1), where 22/12 prints 'potpuno ili "
        "djelimično': those words were deleted. 3/16 čl. 3 adds 'od strane Zavoda ili stranke.' before 'opozvana' in čl. 20 st. (1): added without its "
        "full stop. 3/16 čl. 2 leaves 'pomoći, i o otkazivanju' in čl. 19 st. (1). čl. 15, 21, 24 and 44 are deleted and kept empty ('repealed').",
        "As printed: the paragraph '4)' of čl. 6 lacks its first bracket; čl. 13 a) has no mark at its end and e) a comma; '( daljem tekstu: Zavod)' "
        "(čl. 4 e); 'Pravni zastupnik kao branitelji' (čl. 38); 'stanke' (čl. 44, deleted); čl. 31 is titled 'Pomoćnici direktora' and speaks of the "
        "legal representatives; čl. 16 st. (4) shuts out the appeal that čl. 19 st. (2) gives; čl. 16 st. (1) a) names čl. 13 only, not čl. 14. "
        "Spaces were added after list letters ('a)Pravo').",
    ],
    "bpk": [
        "As published in 2/13 of 5. 2. 2013 (item 122, pp. 157 to 167; Broj: 01-02-70/13, adopted 22. 1. 2013; in force on the eighth day after "
        "publication, čl. 45).",
        "Source: the act's pages on the Government's site, drawn as outlines, transcribed by hand from renderings (render_outlines.py). "
        + CHECKED.format("the whole issue 2/13 in the Government's gazette archive"),
        "Amendment check (2026-12-29): the text of the issues of 2013 to 2016 names no amendment (4/16, a scan, was not among the files searched); "
        "MH-2828 searched 2017 to 2026 and the Assembly's list of laws. 5/14 (item 276) has the Minister's rulebook on records and forms (čl. 44), "
        "not ingested.",
        "As printed: the items of čl. 6 st. (2) are labelled '1.' to '5.', then 'f)' and 'g)'; čl. 18 st. (3) cites st. (3) and čl. 27 st. (2) "
        "cites st. (2), each itself; čl. 42 st. (2) says 'stava (1) ovog Zakona'; two chapters are numbered XI; čl. 25 has a paragraph (1) only; "
        "'28. Ovog Zakona' (čl. 29), 'ministartvu' (čl. 38), 'predstavlju' (čl. 42), 'punoljenih' (čl. 44).",
    ],
    "hnk": [
        "No consolidated text: the law as published in 7/13 of 15. 7. 2013 (item 284, pp. 3 to 10; Broj: 02-01-XXV-185/13, adopted 28. 6. 2013) with "
        "the Zakon o izmjenama i dopunama 3/26 of 29. 1. 2026 (item 101, pp. 98 and 99; Broj: 01-02-95/26; in force on the eighth day after "
        "publication) applied. The law entered into force on the eighth day after publication and applies from the day the institute began to work "
        "(čl. 51), a date not found.",
        "Source: the gazette pages on the site of the canton's Ministry of Justice (mpulshnk.gov.ba), Bosnian edition. 7/13 is a scan without a text "
        "layer, transcribed by hand with no second text to compare. " + CHECKED.format("3/26"),
        "Amendment check (2026-12-29): 3/26 cites the law with 7/13 alone, so there was no amendment before it; the gazette is not free online and "
        "issues after 3/26 were not searched.",
        "How the amendment was read: čl. 45 numbers no paragraph; 3/26 čl. 4 calls its text 'stav (1)' and adds a paragraph (2), so the first stays "
        "without a number. 3/26 čl. 1 deletes 'bez roditeljskog staranja' in čl. 11 st. (1) a), which leaves 'dijete'. A second opening quotation "
        "mark inside the new čl. 46a was left out.",
        "As printed: čl. 11 st. (1) has a paragraph without a letter between f) and g) ('Nezaposleno lice …'), kept as a line there; 'a protiv "
        "stranka su' (čl. 13), 'udruženja i fondacija registrovane' (čl. 24); chapter VI lacks the word 'POGLAVLJE'; čl. 48 st. (2) says "
        "'stava (1) ovog Zakona'; čl. 36 has a paragraph (1) only.",
    ],
}


def fetch(act: dict, issue: str, offline: bool, kind: str = "files") -> bytes:
    name, url, sha = act[kind][issue]
    raw = usk.fetch(url, ROOT / "corpus" / act["canton"] / SLUG / "raw" / name, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha:
        raise SystemExit(f"{name}: SHA-256 {digest}, expected {sha}")
    return raw


def transcription(act: dict, issue: str) -> list[str]:
    path = HERE / "transcribed" / f"{act['canton']}-{SLUG}-{issue.replace('/', '-')}.txt"
    return [line for line in path.read_text(encoding="utf8").splitlines() if line and not line.startswith(("#", "==="))]


RUNNING = re.compile(r"^(?:\d+\. \w+(?:/\w+)?,? 20\d\d|Broj \d+ ?[-–]? ?[Ss]trana|SLUŽBENE NOVINE$|Hercegovačko-neretvanskog kantona$|\d+\.$)")


def compare(act: dict, issue: str, raw: bytes) -> None:
    """The transcription and the act in the text layer have the same characters, white space and hyphens aside. They are
    counted, not compared in order, as the layer mixes the columns of one page."""
    pages, start, end = act["layer"][issue]
    reader = usk.pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    lines = [line for i in (pages or range(len(reader.pages))) for line in (reader.pages[i].extract_text() or "").splitlines()]
    text = " ".join(" ".join(line for line in lines if not RUNNING.match(line.strip())).split())
    first = text.index(start)
    layer = text[first:text.index(end, first)]
    counts = [collections.Counter(re.sub(r"[\s\-\u00ad]", "", t)) for t in (layer, "".join(transcription(act, issue)))]
    if counts[0] != counts[1]:
        raise SystemExit(f"{issue}: only in the text layer {dict(counts[0] - counts[1])}, only transcribed {dict(counts[1] - counts[0])}")


def base_articles(act: dict, issue: str) -> list[dict]:
    lines = transcription(act, issue)[2:]   # after the title
    articles = usk.unmask(fetch_act.split_articles(usk.mask(lines), allow_irregular=True))
    for ident, start in act.get("alone", {}).items():
        a = next(a for a in articles if a["article"] == ident)
        i = next(i for i, p in enumerate(a["paragraphs"]) if "\n" + start in p)
        before, after = a["paragraphs"][i].split("\n" + start)
        a["paragraphs"][i:i + 1] = [before, start + after]
    return articles


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    issues = list(act["files"])
    for issue in issues:
        raw = fetch(act, issue, offline)
        if issue in act.get("layer", {}):
            compare(act, issue, fetch(act, issue, offline, "whole") if "whole" in act else raw)
    articles, log = base_articles(act, issues[0]), []
    if dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            for i, p in enumerate(a["paragraphs"], 1):
                print(f"[{i}] {p}")
        return
    if fetch_act.count_articles(articles) != act["expected"]:
        raise SystemExit(f"{key}: {fetch_act.count_articles(articles)} articles, expected {act['expected']}")
    if issues[1:]:
        texts = {issue: " ".join(" ".join(transcription(act, issue)).split()) for issue in issues[1:]}
        edits = json.loads((HERE / "amendments" / f"{act['canton']}-{SLUG}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    problems, n = fetch_act.check_sequence(articles), fetch_act.count_articles(articles)
    problems = [p for p in problems if p not in {f"{a} has no text" for a in act.get("repealed", {})}]
    if problems or n != act["after"]:
        raise SystemExit(f"{key}: {n} articles; {problems[:5]}")
    date, source = act["published"]
    meta = {
        "title": TITLE, "jurisdiction": act["canton"], "rank": "law", "gazette": f"{act['gazette']} {', '.join(issues)}",
        "source_urls": [act["files"][i][1] for i in issues],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": n, "published": {"issue": issues[0], "date": date, "source": source},
        "source_files": {i: {"name": act["files"][i][0], "sha256": act["files"][i][2]} for i in issues},
    }
    if act.get("repealed"):
        meta["repealed"] = {a: {"by": by, "footnote": words} for a, (by, words) in act["repealed"].items()}
    meta["notes"] = NOTES[key] + (["Edits applied: " + "; ".join(log) + "."] if log else [])
    folder = ROOT / "corpus" / act["canton"] / SLUG
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['canton']}/{SLUG}: {n} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendments")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
