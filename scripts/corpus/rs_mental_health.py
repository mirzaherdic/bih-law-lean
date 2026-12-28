#!/usr/bin/env python3
"""Ingests the RS Zakon o zaštiti mentalnog zdravlja, 67/20 (MH-2783): the National Assembly's adopted Latin text.

  python3 scripts/corpus/rs_mental_health.py [--offline]

The split is fetch_act.py's (Word list numbers written into the text, titles above the articles); this adds the notes to meta.json.
The norms are in mental_disorders_norms.txt (mental_disorders_norms.py). --offline splits the original in raw/.
"""
import argparse
import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402

FOLDER = Path(__file__).resolve().parents[2] / "corpus" / "rs" / "zakon-o-zastiti-mentalnog-zdravlja"
FILE = ("https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
        "Zakon%20o%20zastiti%20mentalnog%20zdravlja...lat__la.zip")
PAGE = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/zakon-o-zastiti-mentalnog-zdravlja"
SHA256 = "4f254b890fb6a3dcce60106cb2dc7be12bce6d01b915f55287e24e0317881d21"
NOTES = [
    "Law of the National Assembly of Republika Srpska, adopted on 25 June 2020 (Broj: 02/1-021-604/20), published in Službeni glasnik Republike Srpske 67/20 of 10 July 2020 (act list), in force on the eighth "
    "day after publication (čl. 68). It repealed the Zakon o zaštiti lica sa mentalnim poremećajima, 46/04 (čl. 67), which is not in corpus/.",
    "Text: one gazette issue, no amendment. The words are the National Assembly's adopted Latin text (a DOCX in a ZIP). The gazette page was not found on a free official site and was not read, so the printed law may "
    "differ in small ways.",
    "The DOCX keeps the numbers of most list items, of the paragraphs of čl. 11 and 12 and of the first section title of GLAVA IV as Word list numbering; they are written into the text (fetch_act.py --word-numbering). Every "
    "line of the source was then found in the split text and every list runs 1, 2, 3, … without a gap.",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2020 to 2026 (gazette_toc.py --match MENTALN, read 2026-12-28) name no act that amends it. Issues that list no act and whose PDF was not conclusive: "
    "2020/113, 2021/003, 2022/116, 2024/074, 2024/104.",
    "Kept as printed: wrong references ('stava 2.' in čl. 17 st. 2, 'stava 5.' in čl. 42 st. 5, 'člana 26.' in čl. 42 st. 2 tač. 3 and in čl. 66, where čl. 25 lists the health workers), and čl. 63 st. 1 tač. 11, which fines a legal person "
    "that 'zabrani druge radnje koje su suprotne ovom zakonu'.",
]
PARTIAL = ("MH-2783: only the provisions on admission, detention or placement without consent, withdrawal of consent, release, the reference to other laws and the final provisions (čl. 8, 24, 29 to 35, 43, 67, 68) have norms, for the "
           "comparison with the law on non-contentious procedure; the rest of the act was read, not extracted.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    originals = sorted((FOLDER / "raw").glob("*.zip"))
    sys.argv = ["fetch_act.py", FILE, "--jurisdiction", "rs", "--slug", FOLDER.name, "--title", "Zakon o zaštiti mentalnog zdravlja",
                "--gazette", "Službeni glasnik Republike Srpske 67/20", "--consolidated", "--word-numbering", "--title-above", "--force",
                "--domain", "Health care and health insurance", "--domain", "Civil and non-contentious procedure", "--issue", "MH-2783"]
    sys.argv += ["--file", str(originals[0])] if args.offline else []
    if fetch_act.main():
        return 1
    original = sorted((FOLDER / "raw").glob("*.zip"))[0]
    if hashlib.sha256(original.read_bytes()).hexdigest() != SHA256:
        raise SystemExit("the file on the Assembly's site has changed: compare it before use")
    path = FOLDER / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["source_urls"] = [FILE, PAGE]
    meta["consolidation"] = {"status": "as_published", "by": "National Assembly of Republika Srpska", "by_bs": "Narodna skupština Republike Srpske",
                             "evidence": "one gazette issue, no amendment"}
    meta["published"] = {"issue": "67/20", "date": "2020-07-10",
                         "source": "act list of Službeni glasnik Republike Srpske 67/20 on online.slglasnik.org (gazette_toc.py, MH-2783: '067/2020 [10. јул 2020.]')"}
    meta["notes"] = NOTES
    meta["norms_partial"] = PARTIAL
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
