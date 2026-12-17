#!/usr/bin/env python3
"""Ingests the FBiH Zakon o inspekcijama Federacije Bosne i Hercegovine (MH-530, gap found in MH-523).

  python3 scripts/corpus/fbih_inspections.py [--offline] [--show]

The Zakon o organizaciji organa uprave u FBiH 35/05 applies its inspection articles (čl. 117–136) to inspections
organised in special inspection administrations "samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu
drugačije uređena" (čl. 117); this is that law. Text: the Government of FBiH's old register of laws, which links the law
of Službene novine FBiH 73/14 as an HTML page (fbih_register.py list 2014: /bosanski/zakoni/2014/zakoni/34.htm,
Bosnian; 34h.htm, Croatian, not used), its copy of the law as published, not a gazette page.

The page is windows-1250 HTML. Article headings and their titles are centred <p> blocks; the division titles ("I. OPĆE
ODREDBE") and the numbered section titles of division VII ("1. Prava i obaveze subjekta nadzora") are plain <p> blocks;
the text of an article is one or more <p> blocks whose lines are separated by <br>. A <br> also falls inside sentences
(the page keeps the line breaks of a printed copy): a line that does not open with an item or paragraph label
("1)", "(1)", "1.", "a)", "-") continues the line before it and is joined with a space (checked against the Federal
Administration for Inspection Affairs' consolidation, whose PDF lines are paragraphs and items: see NOTES).

Paragraphs: the act numbers paragraphs "1)", "2)" (and cites them so: "stava 1) ovog člana"), except čl. 92 and 99,
which number them "(1)"; list items are "1)", "(1)", "1." or "a)". An article whose text opens with "1)" has numbered
paragraphs: a line "N)" opens paragraph N when N follows the last paragraph's number and the paragraph holds no open
list of "N)" items; any other labelled line is an item of the paragraph. An article whose text opens otherwise has
unnumbered paragraphs: each unlabelled line opens one (paragraph P is the P-th, as check_norms reads it).

The judgment of the Constitutional Court of FBiH U-1/15 (Službene novine FBiH 19/17) found čl. 37 and čl. 44 st. 1 and 3
unconstitutional; under čl. IV.C.12 b) of the FBiH Constitution such provisions are not applied. They are removed by the
edits in scripts/corpus/amendments/fbih-zakon-o-inspekcijama-federacije-bosne-i-hercegovine.json (amend.py), čl. 37
stays without paragraphs and meta.json 'repealed' records it, as for the RS Zakon o penzijskom i invalidskom osiguranju
(MH-393). Python 3 standard library only.
"""
import argparse
import datetime as dt
import html
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles  # noqa: E402

import urllib.request  # noqa: E402

JURISDICTION = "fbih"
SLUG = "zakon-o-inspekcijama-federacije-bosne-i-hercegovine"
TITLE = "Zakon o inspekcijama Federacije Bosne i Hercegovine"
URL = "https://fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/34.htm"
ALSO = [
    "https://fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/34h.htm",
    "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=492",
    "https://fuzip.gov.ba/wp-content/uploads/2022/11/Zakon_o_inspekcijama_federacije_bih_sl_novine_fbih_broj_73_2014_"
    "19_2017_odluka_us.pdf",
]
EDITS = ROOT / "scripts" / "corpus" / "amendments" / f"{JURISDICTION}-{SLUG}.json"

LABEL = re.compile(r"^(\d{1,2}\)|\(\d{1,2}\)|\d{1,2}\.|[a-zčćžšđ]\)|[-–•])\s")
NUM_PAR = re.compile(r"^(\d{1,2})\)\s")
PAREN_PAR = re.compile(r"^\((\d{1,2})\)\s")
# a line that ends inside a citation: the next line's "1)" is the cited paragraph, not a label (čl. 165 st. 4: "(član
# 117. stav" / "1) tačka 4.).")
CITING = re.compile(r"\b(stav|stava|st\.|tačka|tač\.)$")
HEADING = re.compile(r"^Član\s+(\d+[a-z]?)\.$")
PART = re.compile(r"^[IVX]+\.\s+\S")
SECTION = re.compile(r"^\d\.\s+[A-ZČĆŽŠĐ][a-zčćžšđ]")
# unnumbered sub-titles inside section "3. Upravne i druge mjere" (over čl. 133–135 and čl. 136–139)
SUBTITLES = ["Dostava pismena u inspekcijskom nadzoru", "Pravni lijekovi protiv rješenja i zaključaka inspektora"]

REPEALED = {
    "čl. 37": {
        "by": "19/17 (Ustavni sud FBiH U-1/15)",
        "footnote": "Utvrđuje se da član 37. i član 44. st. 1. i 3. Zakona o inspekcijama Federacije Bosne i "
                    "Hercegovine („Službene novine Federacije BiH“, broj: 73/14), nisu u skladu sa Ustavom Federacije "
                    "Bosne i Hercegovine.",
    },
}

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 73/14; in force on the day after "
    "publication (čl. 180). On its entry into force the Zakon o inspekcijama u Federaciji BiH 69/05 and the Zakon o "
    "tržišnoj inspekciji Federacije BiH 2/95 stopped applying, as did all federal laws in the part that regulates the "
    "single procedure and procedural actions of inspection (čl. 178), and the provisions of federal laws on the "
    "organisation of the federal inspections in the Federal Administration (čl. 179). It governs inspection within the "
    "competence of the federal administrative bodies, the federal inspections, the single inspection procedure in the "
    "Federation, the organisation and management of the Federal Administration for Inspection Affairs (Federalna uprava "
    "za inspekcijske poslove), inspectors' rights and duties, the rights and duties of supervised persons and the "
    "relations between the Federal Administration and the cantonal inspection bodies (čl. 1). Inspections organised "
    "otherwise under special laws are outside its organisational rules (čl. 6 st. 1).",
    "Text: the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/34.htm, Bosnian; "
    "scripts/corpus/fbih_inspections.py), its copy of the law as published, not a gazette page; the Croatian page "
    "(34h.htm) was not used. Not consolidated by an official body: the only change is the judgment U-1/15 (below), "
    "applied here.",
    "Amendments: the act lists of Službene novine FBiH 2005–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih "
    "--match INSPEKCIJAMA, read 2026-12-17, MH-530) list "
    "the law (73/14, 10. 9. 2014: 'Ukaz o proglašenju Zakona o inspekcijama Federacije Bosne i Hercegovine') and the "
    "law it repealed (69/05), and no amending act; issues whose page lists no act and whose PDF was "
    "not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. Decisions of the Constitutional "
    "Court do not show in these lists under the law's title. The Government's old register (2014–2018, "
    "fbih_register.py list) lists only 73/14. The Federal Administration for Inspection Affairs posts the law as "
    "'Sl. Novine FBIH br. 73/2014 i 19/2017 – odluka US' (fuzip.gov.ba, unofficial consolidation, PDF): compared word "
    "by word with the register page, it differs only in printing čl. 37 and čl. 44 st. 1 and 3 as '(prestalo da "
    "važi)', in its article headings without full stops and in the signatures it leaves out.",
    "Judgments of the Constitutional Court of FBiH on this law (the Court's decision search, ustavnisudfbih.ba, "
    "'Osporeni akt', read 2026-12-17; their gazette pages were not read): U-1/15 of 13 December 2016 (Službene novine "
    "FBiH 19/17), on the request of the President of the Federation: 'Utvrđuje se da član 37. i član 44. st. 1. i 3. "
    "Zakona o inspekcijama Federacije Bosne i Hercegovine („Službene novine Federacije BiH“, broj: 73/14), nisu u "
    "skladu sa Ustavom Federacije Bosne i Hercegovine.' The Court's Rješenje o neizvršenju (Službene novine FBiH 79/18) "
    "finds that judgment not carried out "
    "(the Government reported in January 2018 that an amending law was still being drafted); no amending act appears in "
    "the act lists up to 2026. Under čl. IV.C.12 b) of the FBiH "
    "Constitution a provision found unconstitutional 'neće se primjenjivati … osim ukoliko se izmjeni na način koji "
    "propiše Sud'; the judgment sets no transitional rule. The annulled text is removed (edits named '19/17 (Ustavni sud "
    "FBiH U-1/15)'): čl. 37 (certification of federal inspectors) stays without paragraphs and is recorded in "
    "'repealed'; čl. 44 keeps only its paragraph printed '2)' (appeal against the director's suspension decision under "
    "the Zakon o državnoj službi), which is its only paragraph, so norms cite it as 'čl. 44'. U-25/17 of 24 January "
    "2023 (Službene novine FBiH 15/23), on the request of the Mayor of Tuzla, found that čl. 40 does not violate the "
    "right to local self-government: no change.",
    "Paragraphs are numbered '1)', '2)' as published, and so cited by the act ('stava 1) ovog člana'); čl. 92 and 99 "
    "number them '(1)'. Items inside a paragraph are '(1)' (čl. 25 st. 1, čl. 62 st. 1 and 2, čl. 117; the act cites "
    "them 'stava 1) tačka (2)'), '1)', '1.' (čl. 23) or 'a)'. An article that does not open with '1)' has unnumbered "
    "paragraphs, one per line of text that is not an item. The page breaks lines inside sentences (<br>); such lines "
    "are joined with a space (JOINED lines).",
]


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def blocks(raw: bytes) -> list[tuple[bool, list[str]]]:
    """(centred, lines) of each non-empty <p> block, lines split at <br>, whitespace normalised."""
    page = raw.decode("windows-1250")
    out = []
    for m in re.finditer(r"(?is)<p([^>]*)>(.*?)</p>", page):
        text = re.sub(r"(?i)<br\s*/?>", "\n", m.group(2))
        text = html.unescape(re.sub(r"<[^>]+>", "", text)).replace("\xa0", " ")
        lines = [re.sub(r"\s+", " ", line).strip() for line in text.split("\n")]
        lines = [line for line in lines if line]
        if lines:
            out.append(('align="center"' in m.group(1), lines))
    return out


def logical_lines(lines: list[str]) -> tuple[list[str], int]:
    """A block's lines with each unlabelled line after the first joined to the line before it (and a line after one
    that ends inside a citation, CITING)."""
    out, joined = [], 0
    for line in lines:
        if out and (not LABEL.match(line) or CITING.search(out[-1])):
            out[-1] += " " + line
            joined += 1
        else:
            out.append(line)
    return out, joined


def paragraphs(article: str, lines: list[str]) -> list[str]:
    """Groups an article's lines into paragraphs (module docstring)."""
    if not lines:
        return []
    paras: list[list[str]] = []
    if PAREN_PAR.match(lines[0]) or NUM_PAR.match(lines[0]):
        pattern = PAREN_PAR if PAREN_PAR.match(lines[0]) else NUM_PAR
        for line in lines:
            m = pattern.match(line)
            open_list = paras and any(NUM_PAR.match(x) for x in paras[-1][1:]) and not paras[-1][-1].endswith(".")
            if m and int(m.group(1)) == len(paras) + 1 and not open_list:
                paras.append([line])
            elif paras:
                paras[-1].append(line)
            else:
                raise SystemExit(f"{article}: text before paragraph 1")
    else:
        for line in lines:
            if LABEL.match(line) and paras:
                paras[-1].append(line)
            else:
                paras.append([line])
    return ["\n".join(p) for p in paras]


def split(raw: bytes) -> tuple[list[dict], int]:
    articles: list[dict] = []
    part = section = top = ""
    body: list[str] = []
    joined = 0
    done = False

    def close():
        if articles and not articles[-1].get("_closed"):
            articles[-1]["paragraphs"] = paragraphs(articles[-1]["article"], body)
            articles[-1]["_closed"] = True

    for centred, lines in blocks(raw):
        if done:
            break
        first = lines[0]
        if HEADING.match(first):
            close()
            body = []
            entry = {"article": f"čl. {HEADING.match(first).group(1)}", "part": part}
            if section:
                entry["section"] = section
            rest = lines[1:]
            if rest and rest[0].startswith("(") and rest[0].endswith(")"):
                entry["heading"] = rest.pop(0)
            if rest:
                raise SystemExit(f"{entry['article']}: unexpected lines in the heading block: {rest}")
            entry["paragraphs"] = []
            articles.append(entry)
            continue
        if centred:
            if not articles:
                continue   # the act's title
            if first.startswith("(") and first.endswith(")") and len(lines) == 1 and "heading" not in articles[-1]:
                articles[-1]["heading"] = first
                continue
            if first.startswith("Predsjedavajući"):
                done = True
                continue
            raise SystemExit(f"unexpected centred block {lines}")
        if len(lines) == 1 and PART.match(first) and first.upper() == first.replace("BiH", "BIH"):
            close()
            body = []
            part, section = first, ""
            continue
        if len(lines) == 1 and SECTION.match(first):
            close()
            body = []
            section = top = first
            continue
        if len(lines) == 1 and first in SUBTITLES:
            close()
            body = []
            section = f"{top} / {first}"
            continue
        if not articles:
            continue
        if articles[-1].get("_closed"):
            raise SystemExit(f"text after a title: {lines}")
        if (not body and "heading" not in articles[-1] and len(lines) == 1 and first.startswith("(")
                and first.endswith(")") and not LABEL.match(first)):
            articles[-1]["heading"] = first   # čl. 25: its title printed as a plain block
            continue
        more, n = logical_lines(lines)
        body += more
        joined += n
    close()
    for a in articles:
        a.pop("_closed", None)
        if not a["part"]:
            a.pop("part")
    order = ["article", "part", "section", "heading", "paragraphs"]
    return [{k: a[k] for k in order if k in a} for a in articles], joined


def folder() -> Path:
    return ROOT / "corpus" / JURISDICTION / SLUG


def build(offline: bool, show: bool) -> None:
    path = folder() / "raw" / "source.html"
    if offline:
        raw = path.read_bytes()
    else:
        raw = fetch(URL)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    articles, joined = split(raw)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"irregular article sequence: {problems}")
    if show:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        return
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    log = amend.apply(articles, edits)
    empty = {a["article"] for a in articles if not a["paragraphs"]}
    if empty != set(REPEALED):
        raise SystemExit(f"'repealed' names {sorted(empty ^ set(REPEALED))} wrongly")
    notes = [n.replace("JOINED", str(joined)) for n in NOTES]
    notes.append("Edits applied (amend.py, scripts/corpus/amendments/" + EDITS.name + "): " + "; ".join(log) + ".")
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)",
        "source_urls": [URL] + ALSO,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    base = folder()
    if (base / "meta.json").exists():   # keep what later stages added (MH-63, MH-259)
        old = json.loads((base / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "validity"):
            if old.get(k):
                meta[k] = old[k]
    meta["published"] = PUBLISHED
    meta["repealed"] = REPEALED
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles, {joined} lines joined")


PUBLISHED = {"issue": "73/14", "date": "2014-09-10",
             "source": "act list of Službene novine FBiH 73/14 on sluzbenilist.ba (gazette_toc.py, MH-530)"}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the page in raw/ instead of downloading it")
    parser.add_argument("--show", action="store_true", help="print the articles as split, before the edits")
    args = parser.parse_args()
    build(args.offline, args.show)
    return 0


if __name__ == "__main__":
    sys.exit(main())
