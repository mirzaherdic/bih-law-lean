#!/usr/bin/env python3
"""Ingests the state Zakon o osnovama sigurnosti saobraćaja na putevima u BiH from its consolidated text (MH-870).

  python3 scripts/corpus/state_road_traffic.py [--offline] [--struck]

The Parliamentary Assembly's unofficial consolidated text (July 2026) marks each amending law in its own typeface and
prints the words 8/17, 9/18 and 35/26 deleted STRUCK THROUGH, so a plain text extraction reads repealed provisions
(čl. 199, 200, 202, 221, …) as law. struck_lines() finds the strokes: a filled rectangle at most 2 pt high, 1.5 to 4 pt
above the baseline of the glyphs it crosses (an underline lies below the baseline), and leaves those glyphs out;
--struck prints them, to be read against the amending laws. procurement.build_act does the rest; the edits in
scripts/corpus/amendments/state-<slug>.json repair two places where the consolidation leaves a word or a comma of a deletion.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
from fetch_act import ARTICLE  # noqa: E402
from state_road_traffic_notes import NOTES  # noqa: E402

PARLIAMENT = "https://www.parlament.ba/law/"
IDDEEA = "https://www.iddeea.gov.ba/wp-content/uploads/"
LAWS = IDDEEA + "WEB/ZAKONODAVSTVO/ZAKONI/6/"
MARK = "\u0336"   # combining long stroke: follows every struck character until the lines are built
EMPTY = re.compile(r"^(\(\d+\)|\d+[a-z]?[.)])$")   # the number of a paragraph or item whose text is all struck


def strokes(page) -> list[tuple[float, float, float]]:
    """(left, right, y) of the page's thin filled rectangles: underlines and strike-throughs."""
    found, pending = [], []
    for operands, operator in page.get_contents().operations:
        if operator == b"re":
            pending.append([float(x) for x in operands])
        elif operator in (b"f", b"F", b"f*"):
            found += pending
            pending = []
        elif operator in (b"n", b"S"):
            pending = []
    return [(x, x + w, y) for x, y, w, h in found if 0 < h <= 2 and w >= 1]


def struck_lines(raw: bytes) -> list[str]:
    """The PDF's paragraph lines with MARK after every struck-through character."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    pages = []
    for page in reader.pages:
        pieces = interpreter.page(page)
        baselines = {round(p.y, 2) for p in pieces}
        through = [s for s in strokes(page) if any(1.5 <= s[2] - y <= 4 for y in baselines)]
        for p in pieces:
            width = max(p.x1 - p.x0, 0.01)
            if any(1.5 <= y - p.y <= 4 and min(p.x1, right) - max(p.x0, left) > width / 2 for left, right, y in through):
                p.text = "".join(c + MARK for c in p.text)
        pages.append((float(page.mediabox.bottom), float(page.mediabox.top), pdf_text.to_lines(pieces)))
    return pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages, ARTICLE)), ARTICLE)


def without_struck(lines: list[str]) -> list[str]:
    out = []
    for line in lines:
        text = re.sub(r"\s+", " ", re.sub(f"[^{MARK}]{MARK}", "", line)).strip()
        if MARK in line and (not text or EMPTY.match(text)):
            continue
        out.append(text)
    return [line for line in out if line]


def broken(a: str, b: str) -> bool:
    """The page breaks a sentence between these lines: a ends in a word or in an abbreviation that needs a number."""
    if a.isupper() or b.startswith(("- ", "***", "Član ")) or re.match(r"\d+[a-z]?\) ", b) or re.match(r"[IVX]+\. ", b):
        return False
    return bool(re.search(r"\w$|\bst\.$|\bst\. \(1\),$", a)) and not re.match(r"(Član \d+[a-z]?\.|\d+[a-z]?\.) ?[^.]*$", a)


# Articles the amending laws delete, each with the article it follows; kept as "(brisano)", like the corpus's other
# consolidations. 48/10 deletes 181, 201 and 229 (the consolidation leaves them out), 8/17 the others (struck through).
DELETED = {"180": ["181"], "198": ["199", "200", "201", "202"], "220": ["221"], "228": ["229"]}


def with_deleted(lines: list[str]) -> list[str]:
    out, pending = [], []
    for line in lines:
        m = re.match(r"Član (\d+[a-z]?)\.$", line)
        if m:
            at = len(out)
            while pending and re.match(r"([IVX]+|\d+[a-z]?)\. [A-ZČĆĐŠŽ]", out[at - 1]):
                at -= 1   # the titles printed above the next article belong to it
            out[at:at] = [x for number in pending for x in (f"Član {number}.", "(brisano)")]
            pending = DELETED.get(m[1], [])
            if m[1] in sum(DELETED.values(), []):
                raise SystemExit(f"čl. {m[1]} is not deleted")
        out.append(line)
    return out


# Words the PDF prints without the space between them, each once.
GLUED = [("zdravljai života", "zdravlja i života"), ("uvjeteza sigurno", "uvjete za sigurno"),
         ("pokrećesnagom", "pokreće snagom"), ("omogućitiuključivanje", "omogućiti uključivanje"),
         ("odnosnos proširenja", "odnosno s proširenja"), ("slučajevimakada", "slučajevima kada"),
         ("sepodručju", "se području"), ("Bosnei Hercegovine", "Bosne i Hercegovine")]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Joins the lines left inside a paragraph that start no list item ("9a)", "2." and "• …" are items here)."""
    whole = "\n".join(p for a in articles for p in a["paragraphs"])
    wrong = [old for old, _ in GLUED if whole.count(old) != 1]
    if wrong:
        raise SystemExit(f"{act['slug']}: not found once: {wrong}")
    joins = []
    for a in articles:
        for old, new in GLUED:
            a["paragraphs"] = [p.replace(old, new) for p in a["paragraphs"]]
        for k, text in enumerate(a["paragraphs"]):
            lines = text.split("\n")
            out = lines[:1]
            for line in lines[1:]:
                if re.match(r"\d+[a-z]?[.)] (?!ovog)|[a-zčćđšž]\) |[-•] ", line):
                    out.append(line)
                else:
                    joins.append(f"{a['article']} {out[-1][-20:]!r} + {line[:20]!r}")
                    out[-1] += " " + line
            a["paragraphs"][k] = "\n".join(out)
    return [f"Lines inside a paragraph that start no list item joined to the line above ({len(joins)}×): " + "; ".join(joins) + "."]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(act["url"]))
    lines = without_struck(struck_lines(path.read_bytes()))
    first = next(i for i, line in enumerate(lines) if line.startswith("1Neslužbeni prečišćeni tekst"))
    last = next(i for i, line in enumerate(lines) if line.startswith("Ovaj neslužbeni prečišćeni tekst služi"))
    lines = lines[:first] + lines[last + 1:]
    out, joins = [], []
    for line in lines[lines.index("I. OSNOVNE ODREDBE"):]:
        if out and broken(out[-1], line):
            joins.append(f"{out[-1][-20:]!r} + {line[:20]!r}")
            out[-1] += " " + line
        else:
            out.append(line)
    return with_deleted(out), [
        "The footnote on the consolidation, printed inside čl. 2, is left out.",
        f"Lines the page breaks inside a sentence joined with a space ({len(joins)}×): " + "; ".join(joins) + "."]


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini",
    "title": "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    "gazette": "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26",
    "url": PARLIAMENT + "DownloadDocument?lawDocumentId=bb3d215f-3977-4144-b9f8-b35c4249b412&langTag=bs",
    "published": {"issue": "6/06", "date": "2006-01-31",
                  "source": "act list of Službeni glasnik BiH 6/06 on sluzbenilist.ba (gazette_toc.py, MH-870)"},
    "consolidated": True,
    "read": read,
    "start": "I. OSNOVNE ODREDBE",
    "fix": fix,
    "amendments": [{"act": "8/17", "file": "8-17.html", "url": "https://www.sluzbenilist.ba/page/akt/i1yRBWySYJY="},
                   {"act": "9/18", "file": "9-18.html", "url": "https://www.sluzbenilist.ba/page/akt/CL23gRPvNnY="}],
    "also": [
        PARLIAMENT + "LawDetails?lawId=1235",
        LAWS + "zakon%20o%20osnovama%20sigurnosti%20saobracaja%20na%20putevima%20u%20bih_6-06_bos.pdf",
        LAWS + "ispravka%20zakona%20o%20osnovama%20sigurnosti%20saobracaja%20na%20putevima%20u%20bih_75-06_bos.pdf",
        LAWS + "zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20osnovama%20sigurnosti%20saobracaja%20na%20putevima%20u%20bih_44-07_bos.pdf",
        LAWS + "zakon%20izmjenama%20i%20dopunama%20zakona%20o%20osnovama%20sigurnosti%20saobracaja%20na%20putevima%20u%20bih_84-09_bos.pdf",
        LAWS + "zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20osnovama%20sigurnosti%20saobracaja%20na%20putevima%20u%20bih_48-10_bos.pdf",
        LAWS + "zakon%20o%20dopuni%20zakona%20o%20osnovama%20sigurnosti%20saobraaja%20na%20putevima%20u%20bih_18_13_bos.pdf",
        LAWS + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20osnovama%20sigurnosti%20prometa%20na%20cestama%20u%20BIH_Bosanski_8_17.pdf",
        IDDEEA + "2024/04/Sluzbeni-glasnik-BiH_89_17_BS.pdf",
        LAWS + "Zakon_o_izmjenama_Zakona_o_osnovama_sigurnosti_prometa_na_putevima_u_BIH_Bosanski_9_18.pdf",
        IDDEEA + "2024/04/Sluzbeni-glasnik-BiH_46_23_BS.pdf",
        IDDEEA + "2024/04/Sluzbeni-glasnik-BiH_46_23_BS_1.pdf",
        IDDEEA + "2024/04/Sluzbeni-glasnik-BiH_88_23_BS.pdf",
        "https://www.sluzbenilist.ba/page/akt/xz0WrZuCVLQ=",
    ],
    "notes": NOTES,
}


CONSOLIDATION = {
    "status": "unofficial",
    "by": "Parliamentary Assembly of BiH",
    "by_bs": "Parlamentarna skupština BiH",
    "label": "Neslužbeni prečišćeni tekst (juli 2026.)",
    "evidence": "an unofficial text for internal use",
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDF in raw/ instead of downloading")
    parser.add_argument("--struck", action="store_true", help="print the struck-through text of the PDF in raw/ and stop")
    args = parser.parse_args()
    if args.struck:
        article = ""
        for line in struck_lines((procurement.folder(ACT) / "raw" / "source.pdf").read_bytes()):
            plain = line.replace(MARK, "")
            article = plain if re.match(r"Član \d+[a-z]?\.$", plain) else article
            if MARK in line:
                print(article, "|", re.sub(f"(?:[^{MARK}]{MARK})+", lambda m: "[[" + m[0].replace(MARK, "") + "]]", line))
        return 0
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["consolidation"] = CONSOLIDATION
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
