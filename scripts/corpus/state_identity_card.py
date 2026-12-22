#!/usr/bin/env python3
"""Ingests the state Zakon o ličnoj karti državljana Bosne i Hercegovine as amended (MH-870).

  python3 scripts/corpus/state_identity_card.py [--offline]

No consolidated text is published, so the law (Službeni glasnik BiH 32/01) is read from the PDF of the Agency for
Identification Documents (IDDEEA) and its four amending acts are applied by amend.py with the edits in
scripts/corpus/amendments/state-<slug>.json; labour_bylaws checks every inserted text against the amending act. The build
is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

IDDEEA = "https://www.iddeea.gov.ba/wp-content/uploads/WEB/ZAKONODAVSTVO/ZAKONI/2/"
OHR = "https://www.ohr.int/"

NOTES = [
    "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 32/01 (28. 12. 2001); in force 30 days after "
    "publication (čl. 42). Text as amended by 16/02 (imposed by the High Representative on 28. 6. 2002; adopted by the "
    "Assembly unchanged, 32/07), 53/07 (imposed by the High Representative on 9. 7. 2007), 56/08 and 18/12.",
    "No consolidated text is published. The base law and the acts 16/02, 32/07, 56/08 and 18/12 are the PDFs of the "
    "Agency for Identification Documents, Registers and Data Exchange (IDDEEA, 'Zakoni vezani za rad Agencije'), which "
    "are its copies, not gazette pages; 18/12 agrees with the Parliamentary Assembly's copy. The Agency's link for 53/07 "
    "opens a decision on travel documents instead, so 53/07 is read from the High Representative's site (ohr.int, decision "
    "of 9. 7. 2007). No act adopting 53/07 was found; it applies 'on an interim basis' until the Assembly adopts it.",
    "The act lists of Službeni glasnik BiH 2001–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih, read "
    "2026-12-22, MH-870) list no later amending act, only bylaws (39/02, 2/09, 102/12, 8/13, 13/13, 14/13, 41/14, "
    "46/21, 10/26), which are not ingested. "
    "Issues whose page lists no act and whose PDF was not conclusive are not covered: 2007/017, 025, 2013/016, "
    "2014/091, 2015/015, 047, 049, 064, 066, 2016/027, 050, 073, 2017/031, 061, 063, 065, 2018/073, 2019/018, "
    "031, 047, 049, 051, 057, 058, 067, 071, 2020/003, 005, 009, 011, 019, 037, 042, 050, 2021/037, 055, 072, "
    "2022/002, 007, 009, 020, 032, 034, 036, 048, 052, 058, 061, 063, 088, 2023/033, 067, 069, 073, 089, "
    "2024/001, 030, 045, 076, 2025/019, 027, 055, 061, 080, 2026/001, 005.",
    "čl. 19a (53/07) applied until 30. 6. 2008 (čl. 41a) and is kept as printed.",
    "56/08 čl. 12 replaces the words 'Ministarstvo civilnih poslova i komunikacija BiH - MCPK' in the whole law, in the "
    "right case: 'MCPK' → 'MCP' and 'civilnih poslova i komunikacija' → 'civilnih poslova' wherever they stand, "
    "although the law never prints the quoted phrase in one piece. čl. 41 then speaks of the 'rješenje MCP-a' that began "
    "the issue of cards in 2002, an act of the earlier ministry.",
    "Amending words that do not match the text they amend, applied to the words meant: 18/12 čl. 3 quotes 'Zakonom o "
    "zaštiti ličnih podataka BiH i Zakonom o centralnoj …', čl. 4 reads 'BiH Zakonom o zaštiti ličnih podataka i BiH "
    "Zakonom o centralnoj …'; 18/12 čl. 8 quotes 'zakonom kojim se regulira oblast centralne evidencije …', čl. 22 st. 1 "
    "(56/08) reads 'zakonom koji reguliše oblast …'. 18/12 čl. 12 replaces 'organ koji vodi centralnu evidenciju' in "
    "čl. 40 st. 3: applied to the opening words only, where the phrase stands in that case; tač. d) keeps 'između organa "
    "koji vodi centralnu evidenciju'.",
    "čl. 40 st. 2: 18/12 deletes tač. c) and makes d) and e) into c) and d) but says nothing of f), which stays f): the "
    "list has no tač. e). čl. 40 st. 3 tač. e) (18/12) ends 'Tačka b) osnovnog teksta zakona.' as printed.",
    "The font of the copy of 56/08 prints 'đ' as '|' ('gra|ana', 'vo|enje', 'izme|u'); written 'đ' in čl. 40 st. 3.",
    "The paragraphs are printed without numbers (only čl. 19a has '(1)') and are cited by position, as the law itself "
    "does. Items are '1.' in čl. 5, 6, 13, 36 and 37 and letters elsewhere; those of čl. 5 and 13 mostly end without "
    "punctuation.",
    "Kept as printed: 'dojelu' (čl. 5 item 3), 'ojavljeno' (čl. 5 item 7), 'periodu od 6. aprila 1991. god.' beside "
    "'prije 6. aprila 1992. god.' (čl. 5 item 4), 'korišenja' (čl. 19 st. 1), 'zamjenjene ili poništne' (čl. 22 st. 2), "
    "'u glavi poglavljuVI' (čl. 23 st. 1 tač. b), 'regulisala' without its accent (čl. 41); the chapters are "
    "'poglavlja' and 'glave' by turns.",
]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """čl. 1 st. 1: the page breaks the line before 'BiH).', which the splitter reads as a paragraph."""
    paragraphs = articles[0]["paragraphs"]
    if paragraphs[1] != "BiH).":
        raise SystemExit(f"{act['slug']}: čl. 1 has no broken line")
    paragraphs[0] += " " + paragraphs.pop(1)
    return ["čl. 1 st. 1: the line the page breaks before 'BiH).' joined."]


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-licnoj-karti-drzavljana-bosne-i-hercegovine",
    "title": "Zakon o ličnoj karti državljana Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12",
    "url": IDDEEA + "zakon_o_licnoj_karti_drzavljana_bih_32_01_bos.pdf",
    "published": {"issue": "32/01", "date": "2001-12-28",
                  "source": "act list of Službeni glasnik BiH 32/01 on sluzbenilist.ba (gazette_toc.py, MH-870)"},
    "consolidated": False,
    "start": "Poglavlje I - OPŠTE ODREDBE",
    "end_line": "PS BiH broj 70/'01 20. oktobra 2001.godine Sarajevo",
    "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d+\. \S")},
    "fix": fix,
    "amendments": [
        {"act": "16/02", "file": "16-02.pdf",
         "url": IDDEEA + "odluka_visokog_predstavnika_o_izmjenama_i_dopunama_zakona_o_licnoj_karti_drzavljana_bih_16_02_bos.pdf"},
        {"act": "53/07", "file": "53-07.html",
         "url": OHR + "odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-o-licnim-kartama-drzavljana-bosne-i-hercegovine/"},
        {"act": "56/08", "file": "56-08.pdf",
         "url": IDDEEA + "zakon_o_izmjenama_i_dopunama_zakona_o_licnoj_karti_drzavljana_bosne_i_hercegovine_56_08_bos.pdf"},
        {"act": "18/12", "file": "18-12.pdf",
         "url": IDDEEA + "zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20licnoj%20karti%20drzavljana%20bih_18-12_bos.pdf"},
    ],
    "also": [
        "https://www.iddeea.gov.ba/bs/zakoni-vezani-za-rad-agencije/",
        IDDEEA + "zakon_o_usvajanju_zakona_o_izmjenama_i_dopunama_zakona_o_licnoj_karti_drzavljana_bih_32_07_bos.pdf",
        OHR + "odluka-kojom-se-proglasava-zakon-o-izmjenama-i-dopunama-zakona-o-licnoj-karti-drzavljana-bosne-i-hercegovine/",
        "https://www.parlament.ba/law/LawDetails?lawId=746",
    ],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
