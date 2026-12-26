#!/usr/bin/env python3
"""Ingests the state decision on exemption from import and export duties (MH-2235).

  python3 scripts/corpus/state_customs_exemptions.py [--offline]        --offline: split the pages in raw/

Službeni glasnik BiH 24/18 from its act page on sluzbenilist.ba, with 79/26 (its act page) applied by amend.py
(scripts/corpus/amendments/state-<slug>.json). The page shows the annexes only as images: they are read from the
transcription in transcribed/. The build is procurement.py's (build_act). Python 3 standard library.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
UIO = "https://www.uino.gov.ba/portal/wp-content/uploads/PROPISI/3_Carina/4_Odluke/B/"
SCAN = "Odluka-o-uslovima-oslobadjanja-uvoznih-i-izvoznih-dazbina-sl-glasnik-24-18-17-04-18-B.pdf"
ANNEXES = Path(__file__).resolve().parent / "transcribed" / "state-customs-exemptions-annexes-24-18.txt"

SECTION_AU = "Odjeljak AU. Zajedničke odredbe za Odjeljak A. do Odjeljak AT."


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Reads the title of section AU, which ends with a full stop like a sentence, as a title; appends the annexes of the
    transcription, one paragraph per block (a table row or a line of text)."""
    of = {a["article"]: a for a in articles}
    text, title = of["čl. 92"]["paragraphs"][-1].rsplit("\n", 1)
    if title != SECTION_AU:
        raise SystemExit(f"čl. 92 no longer ends with the title of section AU: {title!r}")
    of["čl. 92"]["paragraphs"][-1] = text
    for number in (93, 94, 95):
        of[f"čl. {number}"]["part"] = of[f"čl. {number}"]["part"].split(" / ")[0] + " / " + SECTION_AU
    for part in ("\n" + ANNEXES.read_text(encoding="utf8")).split("\n=== ")[1:]:
        title, *rows = [block.strip() for block in part.split("\n\n")]
        name, heading = title.split("\n")
        articles.append({"article": name, "heading": heading, "paragraphs": rows})
    if [a["article"] for a in articles[-5:]] != [f"Prilog {n}" for n in range(1, 6)]:
        raise SystemExit("the transcription does not give annexes 1 to 5")
    return []


ACT = {
    "jurisdiction": "state",
    "slug": "odluka-o-uvjetima-i-postupku-ostvarivanja-prava-na-oslobadjanje-od-placanja-uvoznih-i-izvoznih-dazbina",
    "title": "Odluka o uvjetima i postupku ostvarivanja prava na oslobađanje od plaćanja uvoznih i izvoznih dažbina",
    "rank": "bylaw",
    "gazette": "Službeni glasnik BiH 24/18, 79/26",
    "url": GAZETTE + "PQMVaPuNJM0=",
    "published": {"issue": "24/18", "date": "2018-04-17",
                  "source": "act list of Službeni glasnik BiH 24/18 on sluzbenilist.ba (gazette_toc.py, MH-2235)"},
    "start": "GLAVA I - OPĆE ODREDBE",
    "end": "VM broj 38/18",
    "fix": fix,
    "amendments": [{"act": "79/26", "file": "79-26.html", "url": GAZETTE + "N7GJhgqwpNs="}],
    "also": [UIO + "B-11-" + SCAN] + [UIO + f"B-11-{n}-P{n}-" + SCAN for n in range(1, 6)] + [
        UIO + "B-H-S-11-6-O-o-izmj-i-dop-O-o-uvjetim-i-postupku-ostvarivanj-prava-na-oslobad-od-plac-uvoznih-dazbin-sl-glasnik-79-26-04-11-2026.pdf"],
    "notes": [
        "Decision of the Council of Ministers of BiH, VM broj 38/18 of 30. 1. 2018, Službeni glasnik BiH 24/18 (17. 4. 2018), under čl. 208 of the Zakon o carinskoj politici u BiH (58/15); in force on the "
        "eighth day after publication (čl. 104), 25. 4. 2018, the day from which čl. 207 of that law applies too (its čl. 279 st. 2 tač. b). The Indirect Taxation Authority's notice of 19. 4. 2018 gives the same day.",
        "Not an official consolidated text: the act page of 24/18 on sluzbenilist.ba with 79/26 applied (4. 11. 2026, VM broj 161/26 of 7. 10. 2026), in force on the eighth day after publication (79/26 čl. 3), 12. 11. 2026. "
        "Until then čl. 60 st. 4 read 'do 30.000,00 konvertibilnih maraka' and čl. 60 had no st. 8.",
        "Both act pages say that the act 'was not entered in Bosnian' ('Ovaj akt nije unešen na bosanskom jeziku') though the text is the Bosnian one. They were compared word by word with the Bosnian gazette pages posted by the "
        "Authority (uino.gov.ba; 24/18 a scan with an OCR text layer): the only differences are misread letters of the scan and its page headers.",
        "79/26 čl. 2 adds 'nadležnog organa' after the word 'dokaz' in čl. 61 st. 1 tač. c, where that word stands twice. It is added after the first one, next to the '80%' the same sentence amends; the second ('ili dokaz o utvrđenom "
        "težem obliku retardiranosti ili paralize') is left as it was. The amending act does not say that both are meant.",
        "Annexes 1 to 5 are images on the act page, transcribed by hand from them (scripts/corpus/transcribed/state-customs-exemptions-annexes-24-18.txt). Annexes 1, 3, 4 and 5 were compared with the OCR text layer of the gazette pages: only "
        "misread letters differ. That layer holds one line of annex 2, so annex 2 rests on the images alone. One paragraph per table row, its cells joined by ' | '; dashes and bullets of the second column on lines of their own; a title "
        "'– ostalo:' printed without a code stays under the row above it. In part A of annex 2 the third column holds one text for all rows, printed beside the first; codes 3706 90 52, 3706 90 91 and 3706 90 99 share one row.",
        "The title of section AU ends with a full stop ('… do Odjeljak AT.') and is read as a title, not as the last line of čl. 92.",
        "Kept as printed: 'poizvode' and 'sredstava' (čl. 20 st. 3), 'proporcionala' (čl. 34 st. 2), 'Herecgovine' (čl. 38 st. 2 tač. c), 'konzumirajuna' (title of čl. 71), 'Hecegovine' (čl. 73 st. 5), 'oslobađanje o plaćanja' (čl. 93 st. 1); "
        "annexes: 'u obrazovanje', 'namijenjenih' (1), 'merfolino' beside 'morfolino' (3), 'slabovide' and 'slabovidih' beside 'slabovidnih' (5).",
        "References that do not fit, kept as printed: čl. 17 st. 1 tač. a, 3 names 'stava (3) tačka c) ovog člana', but čl. 17 has two paragraphs; the rule is čl. 16 st. 3 tač. c. čl. 38 st. 2 tač. d says 'iz člana 36. stav (4) ovog člana'.",
        "The act lists of Službeni glasnik BiH 2015–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih --match OSLOB --match CARINSK, 2026-12-26, MH-2235) show no amending act but 79/26. Issues from 2018 on whose list was not conclusive: "
        "2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; "
        "2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the pages in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
