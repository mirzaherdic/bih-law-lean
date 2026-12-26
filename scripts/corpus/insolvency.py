#!/usr/bin/env python3
"""Ingests the bankruptcy and liquidation laws of the Federation and of Brčko District (MH-2321).

  python3 scripts/corpus/insolvency.py [--offline] [--only fbih/zakon-o-stecaju]        --offline: read the originals in raw/
  python3 scripts/corpus/insolvency.py --differences [FROM TO]      where the two bankruptcy laws differ, by article, in more than usage

Sources: the Government of the Federation's register of laws (53/21, 29/03, and 19/25 applied by amend.py) and the Assembly of Brčko
District's register (the official consolidated text 18/25; 16/19). The build is procurement.py's (build_act). The generic user agent is
on purpose: no request names this project. After a rebuild run insolvency_norms.py again.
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

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

ITEM = re.compile(r"(\d{1,2}|[a-zčćšđž]{1,2})\) |- ")


def repair(act: dict, articles: list[dict]) -> list[str]:
    """Joins the lines the PDF breaks inside a sentence (every line that opens no list item) and takes the titles it breaks."""
    joined, titles = [], []
    for a in articles:
        if not a.get("heading") and a["paragraphs"][0].startswith("(") and not a["paragraphs"][0].startswith("(1)"):
            title, _, rest = a["paragraphs"][0].replace("\n", " ").partition(") ")
            a["heading"] = title.rstrip(")") + ")"
            a["paragraphs"][:1] = [rest] if rest else []
            titles.append(a["article"])
        for i, text in enumerate(a["paragraphs"]):
            out: list[str] = []
            for line in text.split("\n"):
                if out and not ITEM.match(line):
                    out[-1] += " " + line
                    joined.append(a["article"])
                else:
                    out.append(line)
            a["paragraphs"][i] = "\n".join(out)
    notes = []
    if act["slug"] == "zakon-o-likvidacionom-postupku":
        first = next(a for a in articles if a["article"] == "čl. 13")["paragraphs"]
        if not first[0].startswith("1) Likvidacioni upravnik"):
            raise SystemExit("čl. 13 st. 1")
        first[0] = "(" + first[0]
        notes.append("čl. 13 st. 1: the source prints '1)' for '(1)'; written '(1)'. The Assembly's letterhead, printed inside čl. 4 at a page end, left out.")
    if titles != act["broken_titles"] or joined != act["broken_lines"]:
        raise SystemExit(f"{act['slug']}: titles {titles}, lines {joined}")
    return notes + ["Lines the PDF breaks inside a sentence joined in " + ", ".join(dict.fromkeys(joined)) +
            "; titles it breaks or runs into the text set apart in " + ", ".join(titles) + "."]


VLADA = "https://fbihvlada.gov.ba/"
PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/"
BD = "https://skupstinabd.ba/3-zakon/ba/"
ACTS = [
    {
        "jurisdiction": "fbih", "slug": "zakon-o-stecaju", "title": "Zakon o stečaju",
        "gazette": "Službene novine Federacije BiH 53/21, 19/25",
        "url": VLADA + "bosanski/zakoni/2021/Zakoni/15BOS.htm", "reader": "fbih_register",
        "start": "GLAVA I.", "end": "Predsjedavajući", "keep": ("č) ", "ć) ", "dž) ", "đ) "),
        "amendments": [{"act": "19/25", "url": VLADA + "bs/11-zakon-o-dopunama-zakona-o-stecaju", "file": "19-25.html"}],
        "also": [PARLIAMENT + "Usvojeni%20materijali_2021/Zakon%20o%20stecaju%20bos.pdf",
                 PARLIAMENT + "Usvojeni%20materijali_2025/B%20Zakon%20o%20dopunama%20Zakona%20o%20ste%C4%8Daju.pdf"],
        "published": {"issue": "53/21", "date": "2021-07-07", "source": "act list of Službene novine FBiH 53/21 on sluzbenilist.ba (gazette_toc.py, MH-2321)"},
        "notes": [
            "Law of the Parliament of the Federation of BiH; not an official consolidated text: 53/21 with čl. 75a and 75b added by 19/25 čl. 1.",
            "Text: the Government of FBiH's register of laws, Bosnian edition, not the gazette pages. Compared word by word with the Parliament's PDF of "
            "the adopted law: 30 differences, all in spacing, punctuation, a repeated title and capitals in the signatures. 19/25 compared "
            "with the Parliament's PDF: only 'upravnikje' (čl. 75a st. 1) for 'upravnik je', kept as printed.",
            "Rule outside the law's own text: 19/25 čl. 2 obliges bankruptcy trustees appointed before it took effect to attend the compulsory training "
            "of čl. 75a within six months of its entry into force (the eighth day after publication, čl. 3).",
            "Repeals the Zakon o stečajnom postupku 29/03, 32/04, 42/06, 52/18 (čl. 298); procedures started before end under the law then in force "
            "(čl. 296 st. 1), and its bylaws apply until new ones are adopted (čl. 297 st. 2). None of these is in the corpus.",
            "Kept as printed: čl. 295 has no title; čl. 81 st. (11), (15), (16) and (17) cite paragraphs "
            "(8), (12), (13) and (14), two short of the ones meant (Brčko's law cites 10, 14, 15 and 16); čl. 93 st. (1) tač. d cites čl. 147 for related persons (čl. 146); čl. 162 st. (12) "
            "cites st. (10) for (11); čl. 249 st. (4) cites čl. 145 for 144; čl. 246 st. (1) cites čl. 191 and čl. 261 st. (2) tač. c čl. 244.",
            "53/21 was published on 7. 7. 2021 (in force 15. 7. 2021, čl. 299), 19/25 on 14. 3. 2025 (in force 22. 3. 2025). The act lists of Službene novine FBiH 2003–2026 on sluzbenilist.ba (gazette_toc.py --match STEČAJ --match LIKVIDAC, read 26. 12. 2026) "
            "show no other act that amends this law. Issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and were not conclusive.",
        ],
    },
    {
        "jurisdiction": "fbih", "slug": "zakon-o-likvidacionom-postupku", "title": "Zakon o likvidacionom postupku",
        "gazette": "Službene novine Federacije BiH 29/03",
        "url": VLADA + "bosanski/zakoni/2003/zakoni/33bos.htm", "reader": "fbih_register",
        "start": "Član 1.", "end": "Predsjedavajući", "layout": {"title_below": True}, "amendments": [],
        "also": [VLADA + "bosanski/zakoni/2003/zakoni/33hrv.htm"],
        "published": {"issue": "29/03", "date": "2003-06-30", "source": "act list of Službene novine FBiH 29/03 on sluzbenilist.ba (gazette_toc.py, MH-2321)"},
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 29/03 (30. 6. 2003), in force the next day (čl. 17: 1. 7. 2003).",
            "Text: the Government of FBiH's register of laws, Bosnian edition, not the gazette page. The list items of čl. 4 st. (1) are printed '1.', '2.', '3.'.",
            "It cites the Zakon o stečajnom postupku of the same issue (čl. 3, čl. 8: its čl. 10 and 62, čl. 10: its čl. 237), which the Zakon o stečaju "
            "53/21 čl. 298 repealed; no act says which provisions now stand in their place.",
            "The act lists of Službene novine FBiH 2003–2026 on sluzbenilist.ba (gazette_toc.py --match STEČAJ --match LIKVIDAC, read 26. 12. 2026) show no act that amends or repeals this law. Issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and were not conclusive.",
        ],
    },
    {
        "jurisdiction": "brcko", "slug": "zakon-o-stecaju", "title": "Zakon o stečaju", "consolidated": True,
        "gazette": "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)",
        "url": BD + "Zakon%20o%20stec--aju/05B18-25%20Zakon%20o%20stec--aju%20%20-%20prec--is--c-eni%20tekst.pdf",
        "start": "DIO PRVI", "amendments": [], "fix": repair,
        "consolidation": {
            "status": "official", "by": "Legislative Commission of the Assembly of Brčko District", "by_bs": "Zakonodavna komisija Skupštine Brčko distrikta BiH",
            "label": "Prečišćeni tekst",
            "evidence": "the Legislative Commission of the Assembly established this text on 6. 5. 2025 (no. 01.3-02-734/25)"},
        "also": [BD + "Zakon%20o%20stec--aju/001%2016-19%20Zakon%20o%20stec--aju%20B.pdf"],
        "notes": [
            "Text: the Assembly of Brčko District's register, the consolidated text 18/25 headed 'Prečišćeni tekst': the Legislative Commission of the Assembly established this text "
            "on 6. 5. 2025 (no. 01.3-02-734/25), from 16/19 with 29/20, 16/22 and 13/25. Not the gazette pages.",
            "Compared word by word with 16/19 in the same register folder: the differences are the changes of 29/20 (čl. 296), 16/22 and 13/25, which were read there, and "
            "the final article. 16/22 cites 29/20 as '19/20'. The register holds no later act (read 26. 12. 2026).",
            "Entry into force (čl. 299): 16/19 on 29. 6. 2019, 29/20 on 18. 8. 2020, 16/22 on 9. 6. 2022, 13/25 on 30. 4. 2025. Replaces the Zakon o stečaju, prinudnom "
            "poravnanju i likvidaciji 1/02 (čl. 298).",
            "Kept as printed: čl. 295 has no title; čl. 295 fines the failure to propose bankruptcy within 30 days, čl. 58 st. (6) and (15) give 60 days; čl. 72 has two items 'c)'; "
            "čl. 169 st. (1) lost words between 'štetu povjeriocu' and 'se mora'; čl. 200 st. (1) cites čl. 188 for 198; čl. 246 st. (1) cites čl. 191 and čl. 261 st. (2) tač. c čl. 244; "
            "čl. 268 st. (3) 'u Brčko distrikta BiH'.",
        ],
        "broken_titles": ["čl. 229", "čl. 293"], "broken_lines": ["čl. 4", "čl. 22", "čl. 25", "čl. 298", "čl. 299"],
    },
    {
        "jurisdiction": "brcko", "slug": "zakon-o-likvidacionom-postupku", "title": "Zakon o likvidacionom postupku",
        "gazette": "Službeni glasnik Brčko distrikta BiH 16/19",
        "url": BD + "Zakon%20o%20likvidacionom%20postupku/001%2016-19%20Zakon%20o%20likvidacionom%20postupku%20B.pdf",
        "start": "DIO PRVI", "end": "Broj: 01-02-650/19", "amendments": [], "fix": repair,
        "notes": [
            "Law of the Assembly of Brčko District. Text: the Assembly's register, Bosnian PDF of 16/19, the only act in its folder (read 26. 12. 2026); not the gazette page.",
            "In force on the eighth day after publication (čl. 61); the day of publication was not found. Replaces the Zakon o stečaju, prinudnom poravnanju i likvidaciji 1/02 (čl. 60).",
            "The Zakon o stečaju applies where this law has no rule (čl. 4), except on restructuring and reorganisation, creditors' assembly and committee, contesting of acts and the hearing for the main distribution.",
        ],
        "drop": [("BOSNA I HERCEGOVINA", "(2) U likvidacionom postupku neće")],
        "broken_titles": ["čl. 15"], "broken_lines": ["čl. 14", "čl. 16", "čl. 54", "čl. 60"],
    },
]


USAGE = [  # what only the drafting offices write differently: marks, abbreviations, places of publication, names of the legal order
    ("[“”„]", '"'), (r"(čl\w*\.? \d+)\.", r"\1"), (r"\bsa\b", "s"), (r"\bčl\. ", "članova "), (r"\bst\. |\bstavovi\w* ", "stavova "),
    (r"\((\d+)\)", r"\1"), (r"(\d+)\.", r"\1"), (r"Federaciji( Bosne i Hercegovine)?|Brčko distriktu BiH", "U_BIH"), (r"\bopć", "opšt"), (";", ","),
    (r"Federacije( Bosne i Hercegovine)?|Brčko distrikta BiH", "OD_BIH"), ("organizira", "organizova"), ("zainteresira", "zainteresova"),
    (r"(^| )([a-zčćđž]{1,2})\) ", " ")]


def words(article: dict) -> list[str]:
    text = " ¶ ".join(article["paragraphs"]).replace("\n", " ")
    for pattern, new in USAGE:
        text = re.sub(pattern, new, text)
    return text.split()


def differences(first: int, last: int) -> None:
    laws = [{a["article"]: a for a in map(json.loads, (procurement.folder(ACTS[i]) / "articles.jsonl").open(encoding="utf8"))} for i in (0, 2)]
    for key, theirs in laws[0].items():
        if not first <= int(re.search(r"\d+", key)[0]) <= last:
            continue
        if key not in laws[1]:
            print(f"## {key}: only in the Federation's law")
            continue
        f, b = words(theirs), words(laws[1][key])
        found = [(f[max(0, i - 3):j + 1], b[max(0, k - 3):m + 1]) for op, i, j, k, m in difflib.SequenceMatcher(None, f, b, autojunk=False).get_opcodes()
                 if op != "equal" and difflib.SequenceMatcher(None, "".join(f[i:j]), "".join(b[k:m])).ratio() < .8]
        if found:
            print(f"## {key}")
        for x, y in found:
            print("  FBiH: ", " ".join(x), "\n  Brčko:", " ".join(y))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    parser.add_argument("--only", help="<jurisdiction>/<slug>")
    parser.add_argument("--differences", nargs="*", type=int, metavar="ARTICLE", help="compare the two bankruptcy laws, all articles or FROM TO")
    args = parser.parse_args()
    if args.differences is not None:
        differences(*(args.differences or (1, 299)))
        return 0
    for act in ACTS:
        if args.only in (None, f"{act['jurisdiction']}/{act['slug']}"):
            procurement.build_act(act, args.offline)
            if act.get("consolidation"):   # build_act does not write it
                path = procurement.folder(act) / "meta.json"
                meta = json.loads(path.read_text(encoding="utf8"))
                meta = {k: v for name, value in meta.items() for k, v in
                        ([(name, value), ("consolidation", act["consolidation"])] if name == "consolidated" else [(name, value)])}
                path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
