#!/usr/bin/env python3
"""Ingests the state Zakon o jedinstvenom matičnom broju from its consolidated text and applies 84/15 (MH-890).

  python3 scripts/corpus/state_personal_number.py [--offline] [--struck]

The Parliamentary Assembly's unofficial consolidated text holds 32/01, 63/08, 103/11 and 87/13. It prints the words 63/08
deleted struck through, read and left out as in state_road_traffic.py (--struck prints them). It has no 84/15, and it
departs from 103/11 in two places: the edits in scripts/corpus/amendments/state-<slug>.json apply the one and repair the
others. Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from state_personal_number_notes import NOTES  # noqa: E402
from state_road_traffic import MARK, struck_lines, without_struck  # noqa: E402

PARLIAMENT = "https://www.parlament.ba/law/"
LAWS = "https://www.iddeea.gov.ba/wp-content/uploads/WEB/ZAKONODAVSTVO/ZAKONI/4/"

# Lines the page breaks inside a sentence: how the second half starts, each once.
BROKEN = ["Ministarstvo civilnih poslova BiH – MCP.", "5. ovog člana može se obaviti", "Ministarstvu civilnih poslova BiH – Agenciji.",
          "Zakonom o kretanju i boravku stranaca i azilu (", "DRŽAVLJANIMA", "JMB.",
          "Ministarstvo civilnih poslova BiH – MCP raspolaže", "– MCP dokumentaciju dalje",
          "Ministarstvo civilnih poslova BiH – MCP donosi podzakonske akte"]
# čl. 4: the page prints the six groups as a table, one group a row.
GROUPS = re.compile(r" (?=(?:II|III|IV|V|VI) grupa )")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(act["url"]))
    lines = without_struck(struck_lines(path.read_bytes()))
    first = next(i for i, line in enumerate(lines) if line.startswith("1Neslužbeni prečišćeni tekst"))
    last = next(i for i, line in enumerate(lines) if line.startswith("Ovaj neslužbeni prečišćeni tekst služi"))
    lines = lines[:first] + lines[last + 1:]
    lines = [line for line in lines if line.strip(MARK + " ")]  # a strike mark alone on its line
    out, joins, left = [], [], list(BROKEN)
    for line in lines:
        start = next((b for b in left if line.startswith(b)), None)
        if start:
            left.remove(start)
            joins.append(f"{out[-1][-20:]!r} + {line[:20]!r}")
            out[-1] += " " + line
        elif " grupa " in line and line.startswith(("I grupa", "- žene")):
            out += GROUPS.sub("\n", line).split("\n")
        elif line == "Član 15.":
            out += ["Član 14.", "(brisano)", line]
        else:
            out.append(line)
    if left:
        raise SystemExit(f"{act['slug']}: broken lines not found: {left}")
    return out, [
        "The footnote on the consolidation, printed inside čl. 3, is left out.",
        f"Lines the page breaks inside a sentence joined with a space ({len(joins)}×): " + "; ".join(joins) + "."]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """čl. 15: the consolidation leaves out item 3, which no act deletes; restored from the base law."""
    entry = next(a for a in articles if a["article"] == "čl. 15")
    if len(entry["paragraphs"]) != 1 or "\n2. prezime\n4. ime jednog roditelja\n" not in entry["paragraphs"][0]:
        raise SystemExit(f"{act['slug']}: čl. 15 is not as expected")
    entry["paragraphs"][0] = entry["paragraphs"][0].replace("\n2. prezime\n", "\n2. prezime\n3. djevojačko prezime\n")
    return ["čl. 15: item '3. djevojačko prezime' restored. The consolidation goes from item 2 to item 4; 32/01 has the item in "
            "both editions IDDEEA posts (Croatian '3. djevojačko prezime;', Serbian) and no amending act deletes it."]


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-jedinstvenom-maticnom-broju",
    "title": "Zakon o jedinstvenom matičnom broju",
    "gazette": "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15",
    "url": PARLIAMENT + "DownloadDocument?lawDocumentId=2c35d62c-7a60-407a-9dc5-9dd364e05978&langTag=bs",
    "published": {"issue": "32/01", "date": "2001-12-28",
                  "source": "act list of Službeni glasnik BiH 32/01 on sluzbenilist.ba (gazette_toc.py, MH-890)"},
    "consolidated": True,
    "read": read,
    "start": "Poglavlje I - OPĆE ODREDBE",
    "layout": {"line_paragraphs": True,
               "list_item": re.compile(r"\d+\. \S|(?:I|II|III|IV|V|VI) grupa |- (?:muškarci|žene) ")},
    "fix": fix,
    "amendments": [
        {"act": "103/11", "file": "103-11.pdf",
         "url": LAWS + "zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20jedinstvenom%20maticnom%20broju_103-11_bos.pdf"},
        {"act": "84/15", "file": "84-15.html", "url": "https://www.sluzbenilist.ba/page/akt/qCm85jT0tqI="},
    ],
    "also": [
        "https://www.iddeea.gov.ba/bs/zakoni-vezani-za-rad-agencije/",
        LAWS + "zakon_o_jedinstvenom_maticnom_broju_32_01_bos.pdf",
        LAWS + "zakon_o_jedinstvenom_maticnom_broju_32_01_srp.pdf",
        LAWS + "zakon_o_izmjenama_i_dopunama_zakona_o_jedinstvenom_maticnom_broju_63_08_bos.pdf",
        LAWS + "zakonizmdopzakonjmb_87-13_bos.pdf",
    ],
    "notes": NOTES,
}

CONSOLIDATION = {
    "status": "unofficial",
    "by": "Parliamentary Assembly of BiH",
    "by_bs": "Parlamentarna skupština BiH",
    "label": "Neslužbeni prečišćeni tekst",
    "evidence": "an unofficial text for internal use",
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    parser.add_argument("--struck", action="store_true", help="print the struck-through text of the PDF in raw/ and stop")
    args = parser.parse_args()
    if args.struck:
        for line in struck_lines((procurement.folder(ACT) / "raw" / "source.pdf").read_bytes()):
            if MARK in line:
                print(re.sub(f"(?:[^{MARK}]{MARK})+", lambda m: "[[" + m[0].replace(MARK, "") + "]]", line))
        return 0
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    meta["consolidation"] = CONSOLIDATION
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
