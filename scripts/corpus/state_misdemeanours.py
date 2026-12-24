#!/usr/bin/env python3
"""Ingests the state law on misdemeanours, Zakon o prekršajima (MH-1466).

  python3 scripts/corpus/state_misdemeanours.py [--offline]        --offline: split the original in raw/

Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15 and 65/20, from the Parliamentary Assembly's unofficial consolidated
text. The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

PARLIAMENT = "https://www.parlament.ba/law/"
MINISTRY_KS = "https://mup.ks.gov.ba/sites/default/files/2023-05/"
GAZETTE = "https://www.sluzbenilist.ba/page/akt/"

# (text as the PDF's lines give it, text meant); each must occur exactly once
REPAIRS = [("(7 Svaki ovlašteni organ", "(7) Svaki ovlašteni organ")]
# (end of a line, start of the next) that the page breaks inside a sentence; each must occur exactly once
BROKEN = [("(u daljnjem tekstu:", "Krivični zakon)"), ("ali ne duže od", "72 sata."),
          ('"Žalba na prvostepenu presudu";', '"Ponavljanje postupka"'), ("predviđeno u čl.", "22. i 23. ovog Zakona."),
          ("odredbe člana 231.", "Zakona o krivičnom postupku.")]
TITLE = re.compile(r"(\((?!\d)[^()]+\)) (\S.*)")   # an article's title with its only paragraph on the same line


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(act["url"]))
    out: list[str] = []
    used: list[tuple[str, str]] = []
    for line in labour_bylaws.text_lines(act, path.read_bytes()):
        for printed, meant in REPAIRS:
            if printed in line:
                line = line.replace(printed, meant)
                used.append((printed, meant))
        joint = next((b for b in BROKEN if out and out[-1].endswith(b[0]) and line.startswith(b[1])), None)
        title = TITLE.fullmatch(line) if out and re.fullmatch(r"Član \d+[a-z]?\.", out[-1]) else None
        if joint:
            out[-1] += " " + line
            used.append(joint)
        elif title:
            out += [title[1], title[2]]
        else:
            out.append(line)
    if sorted(used) != sorted(REPAIRS + BROKEN):
        raise SystemExit(f"{act['slug']}: repairs not used exactly once: {sorted(set(REPAIRS + BROKEN) ^ set(used)) or used}")
    return out, []


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-prekrsajima",
    "title": "Zakon o prekršajima",
    "gazette": "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20",
    "url": PARLIAMENT + "DownloadDocument?lawDocumentId=afda65a7-0b63-42e5-a1c1-f37289d2c568&langTag=bs",
    "published": {"issue": "41/07", "date": "2007-06-04",
                  "source": "act list of Službeni glasnik BiH 41/07 on sluzbenilist.ba (gazette_toc.py, MH-1466)"},
    "consolidated": True,
    "read": read,
    "start": "I. OPĆE ODREDBE",
    "end_line": "*",
    "amendments": [],
    "also": [PARLIAMENT + "LawDetails?lawId=1178",
             MINISTRY_KS + "Zakon%2520o%2520prekrsajima.pdf",
             PARLIAMENT + "LawDetails?lawId=726",
             PARLIAMENT + "LawDetails?lawId=621",
             GAZETTE + "eohz4nh78h77DutUG6c14=",
             GAZETTE + "tYzTNvxaYDA="],
    "notes": [
        "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 41/07 (4. 6. 2007), amended by 18/12 (6. 3. 2012), 36/14 (12. 5. 2014), 81/15 (19. 10. "
        "2015) and 65/20 (16. 10. 2020), each in force on the eighth day after publication. 41/07 applies from the day the entity laws on "
        "misdemeanours began to apply (čl. 49), a day the act does not give; from then the Zakon o prekršajima Bosne i Hercegovine, "
        "20/04, is out of force (čl. 48).",
        "The text is the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst' (mart 2021., parlament.ba, law 1178), an unofficial text "
        "for internal use. It was compared word by word with 41/07 in the copy of the Ministry of the Interior of Kanton Sarajevo "
        "(mup.ks.gov.ba, not a gazette page): every difference was read in the amending laws, 18/12 and 36/14 in the Assembly's own "
        "copies (laws 726 and 621), 81/15 and 65/20 on their act pages of sluzbenilist.ba. The PDF has no struck-through words "
        "(struck_text.py).",
        "Where the consolidation differs from the amending law it is kept as the Assembly prints it: čl. 27 st. 2 'zaštitnu mjeru "
        "oduzimanja predmeta' (81/15 čl. 1: 'oduzimanje predmeta'); čl. 28 st. 4 'ukoliko lice' (81/15 čl. 2: 'ako lice').",
        "Repaired: the paragraph number '(7' of čl. 28, '(7)' under 81/15 čl. 2; five sentences the page breaks across lines (čl. 3 st. 3, 6 st. 4, 16 st. 2, "
        "25 st. 3, 36 st. 2). The titles of articles with one paragraph, printed on the paragraph's line, are taken out of it. The "
        "footnote on the consolidation and the final articles of the amending laws are left out.",
        "The act lists of Službeni glasnik BiH 2004–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih --match PREKRŠAJ, read 2026-12-24, MH-1466) list these four amending laws and no other. Issues whose page lists no act and whose PDF was not conclusive are not covered: 2007/017, 025, 2013/016, 2014/091, 2015/015, 047, 049, 064, 066, 2016/027, 050, 073, 2017/031, 061, 063, 065, 2018/073, 2019/018, 031, 047, 049, 051, 057, 058, 067, 071, 2020/003, 005, 009, 011, 019, 037, 042, 050, 2021/037, 055, 072, 2022/002, 007, 009, 020, 032, 034, 036, 048, 052, 058, 061, 063, 088, 2023/033, 067, 069, 073, 089, 2024/001, 030, 045, 076, 2025/019, 027, 055, 061, 080, 2026/001, 005.",
        "References that do not fit, kept as printed: čl. 37 st. 2 cites čl. 31 for the request for a court decision, which is in čl. "
        "32; čl. 37 st. 4 cites čl. 39 for the Registar novčanih kazni, which is in čl. 40 and 41; čl. 24 executes a protective measure of "
        "public announcement that čl. 20 st. 2 does not list (st. 3 lets other laws add measures).",
        "čl. 29 st. 3 presumes delivery by post after five working days. The Constitutional Court of BiH found the same presumption of the "
        "FBiH Zakon o prekršajima not in conformity (U-16/21, U-18/22; corpus/fbih/zakon-o-prekrsajima); whether it decided on this "
        "law was not searched.",
    ],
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
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["consolidation"] = CONSOLIDATION
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
