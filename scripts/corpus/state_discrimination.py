#!/usr/bin/env python3
"""Ingests the state law on the prohibition of discrimination, Zakon o zabrani diskriminacije (MH-1788).

  python3 scripts/corpus/state_discrimination.py [--offline]        --offline: split the originals in raw/

Službeni glasnik BiH 59/09 and 66/16, from the Parliamentary Assembly's unofficial consolidated text (September 2016).
That text gives the provisions 66/16 wrote in other words than the gazette, so they are put in the gazette's wording by
amend.py (scripts/corpus/amendments/state-<slug>.json), each text checked against the act page of 66/16. The build is
procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

PARLIAMENT = "https://www.parlament.ba/law/"
GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
BROKEN = ("u suprotnosti s članom 7.", "(Centralna institucija za zaštitu od diskriminacije), stav (6)")   # čl. 20 st. 1 a)


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Every article has a title; one sentence the page breaks after 'članom 7.' is joined."""
    for a in articles:
        if not a.get("heading"):
            raise SystemExit(f"{a['article']}: no title")
    paragraphs = next(a for a in articles if a["article"] == "čl. 20")["paragraphs"]
    if paragraphs[0].count("\n".join(BROKEN)) != 1:
        raise SystemExit("čl. 20: the line break after 'članom 7.' is gone")
    paragraphs[0] = paragraphs[0].replace("\n".join(BROKEN), " ".join(BROKEN))
    return ["čl. 20 st. 1 tač. a: the line break of the source after 'članom 7.', inside a sentence, was joined."]


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-zabrani-diskriminacije",
    "title": "Zakon o zabrani diskriminacije",
    "gazette": "Službeni glasnik BiH 59/09, 66/16",
    "url": PARLIAMENT + "DownloadDocument?lawDocumentId=cbaa795e-85cf-42ca-8982-cec19b7134ab&langTag=bs",
    "published": {"issue": "59/09", "date": "2009-07-28",
                  "source": "act list of Službeni glasnik BiH 59/09 on sluzbenilist.ba (gazette_toc.py, MH-1788)"},
    "consolidated": True,
    "start": "POGLAVLJE I. OPĆE ODREDBE",
    "end": "***",
    "fix": fix,
    "amendments": [{"act": "66/16", "file": "66-16.html", "url": GAZETTE + "GZufCWKyq0Y="}],
    "also": [PARLIAMENT + "LawDetails?lawId=1100", PARLIAMENT + "LawDetails?lawId=866"],
    "notes": [
        "Law of the Parliamentary Assembly of BiH, PSBiH 405/09, Službeni glasnik BiH 59/09 (28. 7. 2009), amended by 66/16 (6. 9. 2016), "
        "each in force on the eighth day after publication.",
        "The text is the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst' (septembar 2016., parlament.ba, law 1100), an unofficial "
        "text for internal use. The PDF has no struck-through words (struck_text.py).",
        "The consolidation prints the provisions 66/16 wrote or replaced in other words than the gazette ('osoba' for 'lice', 'načelo' for "
        "'princip', 'tužitelj' for 'tužilac', čl. 24 st. 4 throughout). They are put here in the wording of the act page of 66/16 on "
        "sluzbenilist.ba; the edits named '66/16 čl. N' below carry out that correction, not the amendment as such.",
        "The provisions 66/16 did not touch were compared letter by letter (č, ć and đ apart, which that file loses) with a copy of 59/09 as "
        "published, posted by a law office (advokatvukajlovic.ba, not an official site; used for comparison only): no difference but the place of "
        "the articles' titles and capital letters. The gazette page of 59/09 was not read: sluzbenilist.ba lists its acts without their "
        "text and the PDF of the issue needs a subscription.",
        "čl. 7 st. 2: 66/16 čl. 4 inserts words that end 'na način da:' before 'u okviru svoje nadležnosti:'; the first colon is left out, as in "
        "the consolidation. In tač. c the same article adds 'u skladu s posebnim propisima;' after 'istražni postupak', words the law does not "
        "print (it has 'postupak istraživanja'); the addition stands after those, as in the consolidation.",
        "čl. 14 of 66/16 is transitional and not part of this text: cases with no first-instance court decision on the day 66/16 entered into force "
        "go on under the amended law, cases with one under the earlier provisions.",
        "Kept as printed: 'invaliditet, starosna dob' (čl. 2 st. 1, nominative among genitives, so in 66/16 čl. 1), 'zatjev' (čl. 7 st. 6), "
        "'prukupljanja' (čl. 8 st. 6), 'lica koje je povrijedila' (čl. 17 st. 1, so in 66/16 čl. 11). čl. 7 st. 5 is followed by a paragraph without a number.",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 2009 to 2026 (gazette_toc.py --gazette bih --match DISKRIMINACIJ, "
        "2026-12-25): 66/16 only. Issues whose list was not conclusive: "
        "2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; "
        "2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5. "
        "The Ministry's rulebook of 25. 4. 2025 (Službeni glasnik BiH 24/25, act page 29LcBW6Ox1g= of sluzbenilist.ba) cites the law as 59/09 and "
        "66/16, so of these issues only 2025: 27, 55, 61, 80 and 2026: 1, 5 are later.",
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
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["consolidation"] = CONSOLIDATION
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
