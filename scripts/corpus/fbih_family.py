#!/usr/bin/env python3
"""Ingests the Porodični zakon Federacije Bosne i Hercegovine (35/05 with the amending law 31/14 and
the Constitutional Court of FBiH's judgment U-22/16, 32/19; MH-1251).

  python3 scripts/corpus/fbih_family.py [--offline]

Text: the Government of FBiH's old register of laws, Bosnian PDF of 35/05. The amending law and the judgment
are applied by scripts/corpus/amendments/fbih-<slug>.json; the correction 41/05 was not found (NOTES, MH-1256). --compare prints
every word difference between the built text and the Federal inspectorate's consolidated text. The build is procurement.py's (build_act). Python 3 standard library and the
vendored pypdf (pdf_text).
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
INSPECTORATE = "https://fuzip.gov.ba/wp-content/uploads/2022/10/Porodicni_zakon_fbih_sl_novine_fbih_br_35_05_32_19-2.pdf"
JUDGMENT = "https://www.ustavnisudfbih.ba/hr/open_page_nw.php?l=hr&pid=592"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 35/05 (20. 6. 2005), in force on the eighth day "
    "after publication and applied from the end of six months after that (čl. 388).",
    "Text: the Bosnian PDF of the Government of FBiH's old register of laws, its copy of the law as published, not a gazette page. "
    "Consolidated here (amend.py, scripts/corpus/amendments/fbih-porodicni-zakon-federacije-bosne-i-hercegovine.json): the "
    "amending law 31/14 and the judgment U-22/16 (32/19). No official consolidated text was found.",
    "Correction 41/05 (13. 7. 2005, 'Ispravka Porodičnog zakona … (objavljenog na bosanskom jeziku)'): NOT applied, because its text was "
    "not found (MH-1256; the places searched are in corpus/sources/fbih.md) and the gazette needs a subscription. The register's PDF was made "
    "on 12. 7. 2005 from a file last changed on 29. 6. 2005 (its metadata), before the correction came out, so it does not contain it. "
    "What it corrected is not known. Copies that cite 41/05 differ in one place of substance, čl. 387: the Federal Administration for "
    "Inspection Affairs' and other copies print 'Danom početka primjene ovog Zakona prestaje primjena …'; the judiciary's portal "
    "(portalfo2.pravosudje.ba, vijest/download/162209) and others keep 'Danom stupanja na snagu', as the register does in Bosnian and in "
    "Croatian. The register's words are kept. The two readings differ only for the six months of 2005 before the law applied.",
    "The register's Bosnian and Croatian texts, compared article by article (MH-1256): the same 388 articles, with the same numbers "
    "(paragraphs, cited articles, time limits, amounts) in each; no missing paragraph or wrong reference of the Bosnian text shows that way. "
    "Words were not compared.",
    "The Constitutional Court of BiH cites for this law also '94/20 – rješenje USFBiH' (AP 2279/21, Službeni glasnik BiH 67/21; AP 94/21, "
    "14/21), a ruling of the Constitutional Court of FBiH; not read (the act list of 94/20 names nine rulings without their subject; MH-1152).",
    "Amending law 31/14 (23. 4. 2014), in force on the day after publication: deletes čl. 43 (the husband's bar on suing for divorce; "
    "meta.json 'repealed') and rewrites čl. 45 st. 1.",
    "Judgment of the Constitutional Court of FBiH U-22/16 of 6. 3. 2019 (32/19, 15. 5. 2019), operative part 5: čl. 258 st. 2 (the marriage "
    "contract must be notarially processed) is not in conformity with the FBiH Constitution, čl. 238 is; st. 2 could be applied for at "
    "most six months from publication (part 7). It is removed here; čl. 258 keeps the number (1). Bills to replace it are known (2019, "
    "2020, 2024, 18. 3. 2026); the act lists show no act adopting one.",
    "Compared (--compare) word by word with the inspectorate's consolidated text: besides čl. 387 and the changes above only spelling differs "
    "('dejstvo'/'djejstvo', 'srodnika'/'sronika', 'ovlašćenom'/'ovlaštenom' in čl. 45 st. 1).",
    "Act lists of Službene novine FBiH 2005-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-24, MH-1251): 35/05, "
    "41/05 and 31/14 and no other amending or new family law. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004 and 005 were not "
    "conclusive. Judgments are listed without the law's name (MH-1152).",
    "Kept as published: 'parnter' (čl. 230), 'predlagalač' (čl. 339), 'obavijesti' for 'obavijestiti' (čl. 270), 'materinstva' in čl. 74, "
    "which is on the man who considers himself the father (čl. 76 st. 2 has his action for paternity with another time limit), 'na način iz "
    "st. 1., 2. i 3. ovog člana' in čl. 90 st. 3, '4)' in čl. 330, čl. 342 'roditeljsko pravo', čl. 383 st. 1 item 'lj)' printed in the line "
    "of l), and čl. 293, which cites čl. 47 for the conditions of a consensual divorce that čl. 44 sets.",
]

# Lines the PDF breaks inside a paragraph (a page end or a number at a line start).
CONTINUED = ["odmah dostaviti primjerak zapisnika", "10. godine života djeteta.", "utvrđuje da li su ispunjeni uvjeti",
             "3. ovog člana.", "pokreće se i vodi po službenoj", "rukovodit će se prvenstveno",
             "kako će postupiti i određuje rok", "Ukoliko staratelj ne naknadi utvrđenu štetu"]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    for start in CONTINUED:
        hits = [i for i, x in enumerate(lines) if x.startswith(start)]
        if len(hits) != 1:
            raise SystemExit(f"{start!r} starts {len(hits)} lines")
        lines[hits[0] - 1:hits[0] + 1] = [lines[hits[0] - 1] + " " + lines[hits[0]]]
    lines = [re.sub(r"^(Postupak zaštite od nasilničkog ponašanja u porodici)$", r"1. \1", x) for x in lines]
    lines = [re.sub(r"^4\) (?=O oduzimanju ili vraćanju)", "(4) ", x) for x in lines]   # čl. 330
    out: list[str] = []
    for x in lines:   # čl. 383 prints the item lj) in the line of l)
        out += x.split(" lj) ", 1)[:1] + ["lj) " + x.split(" lj) ", 1)[1]] if " lj) ne obavijesti" in x else [x]
    return out, ["Lines the PDF breaks inside a paragraph joined: " + "; ".join(repr(x[:30]) for x in CONTINUED) + ". The item lj) of čl. "
                 "383 st. 1, printed in the line of l), is a line of its own."]


SPACED = {"II. B R A K": "II. BRAK", "III. O D N O S I R O D I T E LJ A I D J E C E": "III. ODNOSI RODITELJA I DJECE",
          "B. U S V O J E NJ E": "B. USVOJENJE", "IV. S T A R A T E LJ S T V O": "IV. STARATELJSTVO",
          "V. I Z D R Ž A V A NJ E": "V. IZDRŽAVANJE", "VI. I M O V I N S K I O D N O S I": "VI. IMOVINSKI ODNOSI"}


def fix(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:
        for old, new in SPACED.items():
            a["part"] = re.sub(rf"(?<!\w){re.escape(old)}(?= / |$)", new, a["part"])
        if a.get("section", "").startswith("1. Postupak zaštite od nasilničkog"):
            a["section"] = a["section"][3:]
    return ["Letter-spaced division titles ('B R A K') are written without the spaces, and '4)' of čl. 330 as '(4)'."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "porodicni-zakon-federacije-bosne-i-hercegovine",
    "title": "Porodični zakon Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)",
    "url": REGISTER + "2005/zakoni/25bos.pdf",
    "read": read,
    "fix": fix,
    "reader": "fbih_register",
    "start": "PRVI DIO",
    "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
    "amendments": [
        {"act": "31/14", "file": "31-14.html", "url": REGISTER + "2014/zakoni/10.html"},
    ],
    "repealed": {"čl. 43": {"by": "31/14 čl. 1", "footnote": 'U Porodičnom zakonu Federacije Bosne i Hercegovine ("Službene novine '
                            'Federacije BiH", br. 35/05 i 41/05), član 43. briše se.'}},
    "also": [INSPECTORATE, REGISTER + "2005/zakoni/25hrv.pdf", REGISTER + "2014/zakoni/10h.html", JUDGMENT],
    "notes": NOTES,
    "published": {"issue": "35/05", "date": "2005-06-20",
                  "source": "act list of Službene novine FBiH 35/05 on sluzbenilist.ba (gazette_toc.py, MH-1251)"},
}


def words(text: str) -> list[str]:
    return re.findall(r"\w+", re.sub(r"\b(Član|Čl\.) (\d+)\.?", r"\1 \2 ", text))


def compare() -> None:
    folder = procurement.folder(ACT)
    ours = [w for a in map(json.loads, (folder / "articles.jsonl").open(encoding="utf8"))
            for w in words(a["article"].replace("čl.", "Član") + " " + " ".join(a["paragraphs"]))]
    lines = [x for x in pdf_lines(labour_bylaws.fetch(INSPECTORATE), labour_bylaws.PROTECT)]
    theirs = words(" ".join(lines[next(i for i, x in enumerate(lines) if x.startswith("Član 1")):]))
    for op, i, j, p, q in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        if op in ("delete", "replace"):   # an insertion is a title, which 'ours' leaves out
            print(f"{' '.join(ours[max(0, i - 4):i])} [{' '.join(ours[i:j])[:200]} | {' '.join(theirs[p:q])[:200]}]")
    print(f"{len(ours)} words compared with {len(theirs)}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="compare with the inspectorate's text (downloaded)")
    args = parser.parse_args()
    if args.compare:
        compare()
    else:
        procurement.build_act(ACT, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
