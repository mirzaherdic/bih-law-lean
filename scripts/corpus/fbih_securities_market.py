#!/usr/bin/env python3
"""Ingests the FBiH law on the securities market (Zakon o tržištu vrijednosnih papira 85/08, 109/12, 86/15, 25/17; MH-1964).

  python3 scripts/corpus/fbih_securities_market.py [--offline]

The text is the unofficial consolidated text of the Securities Commission of the Federation of BiH (Croatian version). Notes on
it: NOTES. The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf wheel (pdf_text.py).
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

PARLIAMENT = "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/"
COMMISSION = "https://komvp.gov.ba/dokument/"
# titles and paragraphs the PDF runs into one line: (line as read, its two lines)
RUN_IN = [
    ("Propisivanje uvjeta Burza može", "Propisivanje uvjeta", "Burza može"),
    ("Shodna primjena Direktor i zamjenik", "Shodna primjena", "Direktor i zamjenik"),
]
ITEM = re.compile(r"\(\d+\)|\d+\) ?|[a-zčćšđž]{1,2}\) ?|-|–")
HEADING = re.compile(r"Članak \d+[a-z]?\.?$")
DIVISION = re.compile(r"GLAVA |ODJELJAK ")
SUBTITLE = re.compile(r"\d[.)] [A-ZČĆŠŽĐ][^;:]*[^.;:,]$")
OPEN = re.compile(r" (?:točka|točka od|stavak|čl\.)$")   # the reference goes on in the next line, "(1)" or "a)"
REFERENCE = re.compile(r"stavak \d|\d+\. (?:ovoga? |stavak|st\.|toč|i \d|čl)")


TITLES: dict[str, tuple[str, str]] = {}   # article: its division titles and numbered sub-title


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    i = lines.index("Članak 132. - Brisan")
    lines[i:i + 1] = ["Članak 132.", "(brisano)"]
    i = next(k for k, line in enumerate(lines) if "korupciju, c)postoje prepreke" in line)
    lines[i:i + 1] = lines[i].replace("korupciju, c)", "korupciju,\nc)").split("\n")   # čl. 76c tač. c
    for whole, title, text in RUN_IN:
        i = [k for k, line in enumerate(lines) if line.startswith(whole)]
        if len(i) != 1:
            raise SystemExit(f"{whole!r} found {len(i)} times")
        lines[i[0]:i[0] + 1] = [title, text + lines[i[0]][len(whole):]]
    out: list[str] = []
    joined = 0
    for k, line in enumerate(lines):
        previous = out[-1] if out else ""
        capitals = line == line.upper() and re.search(r"[A-ZČĆŠŽĐ]{3}", line)
        if DIVISION.match(previous) and capitals and not DIVISION.match(line):
            out[-1] += " " + line   # a division title over several lines
        elif (previous and not HEADING.match(line) and not DIVISION.match(line) and not HEADING.match(previous)
              and not (len(out) > 1 and HEADING.match(out[-2]) and not ITEM.match(previous))
              and (REFERENCE.match(line) or OPEN.search(previous) or (re.search(r"[^.;:]$", previous) and not ITEM.match(line)
                                             and not SUBTITLE.match(line) and not SUBTITLE.match(previous)
                                             and not DIVISION.match(previous)))):
            out[-1] += " " + line
            joined += 1
        else:
            out.append(line)
    # the divisions and numbered sub-titles are taken out here and set in fix(): split_articles loses some of them
    text: list[str] = []
    chapter = section = subtitle = ""
    for line in out:
        if line.startswith("GLAVA "):
            chapter, section, subtitle = line, "", ""
        elif line.startswith("ODJELJAK "):
            section, subtitle = line, ""
        elif SUBTITLE.match(line):
            subtitle = line
        else:
            if HEADING.match(line):
                TITLES["čl. " + line.split()[1].rstrip(".")] = (" / ".join(t for t in (chapter, section) if t), subtitle)
            text.append(line)
            continue
        if line == act["start"]:
            text.append(line)
    return text, [f"{joined} lines the PDF breaks inside a paragraph or item were joined."]


def fix(act: dict, articles: list[dict]) -> list[str]:
    for i, article in enumerate(articles):
        part, section = TITLES[article["article"]]
        rest = {k: v for k, v in article.items() if k not in ("article", "part", "section")}
        articles[i] = {"article": article["article"], "part": part, **({"section": section} if section else {}), **rest}
    return []


NOTES = [
    "Zakon o tržištu vrijednosnih papira, Službene novine Federacije BiH 85/08 (26. 12. 2008), amended by 109/12 (19. 12. 2012), 86/15 (6. 11. 2015) and 25/17 "
    "(5. 4. 2017). It repealed the Zakon o vrijednosnim papirima, 39/98 and 36/99 (čl. 271).",
    "Text: the consolidated text of the Securities Commission of FBiH (Komisija za vrijednosne papire FBiH, komvp.gov.ba, dokument 133), Croatian version, which "
    "labels itself 'Neslužbeni prečišćeni tekst'. Not a gazette page. Its header cites the 2012 amendment as '102/12'; the Commission's list of laws and the act list have "
    "109/12.",
    "Checked against the amending acts (109/12, 86/15 and 25/17: the Parliament's texts as adopted, 25/17 also the Commission's copy of the gazette page): each change "
    "was found in the text, and every number in every article agrees with a law office's consolidated copy (used only for comparison), except the paragraph number in čl. 133 (below) and "
    "'stavak 2.' in čl. 262 st. 1 tač. 14, which that copy and the Commission's Bosnian text of 85/08 (dokument 137) leave out: čl. 51 has "
    "one paragraph. The transitional articles of the "
    "amending acts (109/12 čl. 36, 25/17 čl. 8) are not part of the text; 25/17 čl. 8 applied its new conditions also to persons already in office, with four months to "
    "prove them.",
    "As the text has it: čl. 133 prints two paragraphs (2) and ends with (4), though 109/12 čl. 10 renumbered the old (2) to (4) as (3) to (5); čl. 184 starts at "
    "(2), its first paragraph being deleted; čl. 54 st. 1 tač. d ends 'i u', which belongs to tač. e; čl. 262 has no title. Čl. 132, deleted by 109/12, reads "
    "'(brisano)'.",
    "Act lists of Službene novine FBiH 1996 to 100/26 (sluzbenilist.ba, read 2026-12-25): no other amending act; the lists of 2012/072, 2018/090, 2019/059, 2019/061, "
    "2022/004 and 2022/005 could not be read.",
]
CONSOLIDATION = {
    "status": "unofficial",
    "by": "Securities Commission of FBiH",
    "by_bs": "Komisija za vrijednosne papire Federacije BiH",
    "label": "Neslužbeni prečišćeni tekst",
    "evidence": "which labels itself 'Neslužbeni prečišćeni tekst'",
}
ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-trzistu-vrijednosnih-papira",
    "title": "Zakon o tržištu vrijednosnih papira",
    "gazette": "Službene novine Federacije BiH 85/08, 109/12, 86/15, 25/17",
    "url": COMMISSION + "133",
    "read": read,
    "start": "GLAVA I - OPĆE ODREDBE",
    "end": None,
    "layout": {"title_below": True, "numbered_subtitles": True},
    "fix": fix,
    "consolidated": True,
    "published": {"issue": "85/08", "date": "2008-12-26",
                  "source": "act list of Službene novine FBiH 85/08 on sluzbenilist.ba (gazette_toc.py, MH-1964)"},
    "amendments": [],
    "also": [COMMISSION + n for n in ("137", "136", "135", "134")] + [PARLIAMENT + n for n in (
        "propisi/usvojeni_p/Vrijednosni%20papiri.pdf", "propisi/usvojeni_p_14_18/trzistu_vrijednosni_papira.pdf")]
    + ["https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2017/Zakon_izm_dop_TVP%20bos.pdf"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["consolidation"] = CONSOLIDATION
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
