#!/usr/bin/env python3
"""Ingests the FBiH Zakon o krivičnom postupku (Službene novine FBiH 35/03) as amended to 74/20 (MH-1289).

  python3 scripts/corpus/fbih_criminal_procedure.py [--offline]

No official consolidated text was found. The texts are the Government of FBiH's registers of laws (fbih_register.py), its
Bosnian copies of the acts as published, not gazette pages; the two amending laws the High Representative imposed (78/04,
27/07) are not in the registers and come from ohr.int. amend.py applies the edits in
scripts/corpus/amendments/fbih-<slug>.json and labour_bylaws checks every inserted text against the amending act. The
build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

GOVERNMENT = "https://fbihvlada.gov.ba/"
REGISTER = GOVERNMENT + "bosanski/zakoni/"
OHR = "https://www.ohr.int/odluka-kojom-se-"
OHR_LAW = "-zakon-o-izmjenama-i-dopunama-zakona-o-krivicnom-postupku-federacije-bosne-i-hercegovine/"
PROSECUTOR = "https://tuzilastvobih.gov.ba/files/docs/"
CHAPTER = ("DIO DRUGI - TOK POSTUPKA / GLAVA XXIV - VANREDNI PRAVNI LIJEK", "Ponavljanje postupka")

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 35/03 (28. 7. 2003), in force on 1. 8. 2003 "
    "(čl. 459), as amended by 78/04 (31. 12. 2004), 28/05 (two acts, 11. 5. 2005), 55/06 (20. 9. 2006), 27/07 (18. 4. 2007), "
    "53/07 (8. 8. 2007), 9/09 (11. 2. 2009), 12/10 (15. 3. 2010), 8/13 (30. 1. 2013), 59/14 (23. 7. 2014) and 74/20 (16. 10. "
    "2020); corrections 37/03 and 56/03. 78/04 and 27/07 were enacted by the High Representative (decisions of 16. 12. 2004 "
    "and 13. 4. 2007).",
    "Text: the Government of FBiH's registers of laws (fbihvlada.gov.ba, Bosnian), its copies of the acts as published, not "
    "gazette pages; 78/04 and 27/07 from ohr.int. Consolidated here: the amendments applied by amend.py from "
    "scripts/corpus/amendments/fbih-zakon-o-krivicnom-postupku-federacije-bosne-i-hercegovine.json. The result without 74/20 "
    "was compared word by word with the judiciary's unofficial consolidated text to 59/14 (portalfo1.pravosudje.ba, document "
    "55715): the same articles and words, except the places named below and slips of that copy.",
    "The act lists of Službene novine FBiH 2003-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-24, "
    "MH-1289) show these acts and no other amending act. Issues whose page lists no act and whose PDF was not conclusive are not "
    "covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. The lists do not show 37/03's correction, which only corrects a "
    "signatory's name (tuzilastvobih.gov.ba); nothing of it is in the articles. A Government bill of November 2025 (čl. 21, 53, "
    "57, 59, 59a, 60, 63, new 60a and 456a) is not adopted. The website of the FBiH Constitutional Court was not searched for "
    "judgments on this law.",
    "In the edit list '28/05(2)' is the second act in 28/05 (one change, čl. 146 st. 1 c)). 28/05 replaced the wording of 78/04 in "
    "the same places. 53/07 enacts the changes of 27/07 again in its own words: its čl. 1 st. 1 replaces 27/07's čl. 149 st. 4, "
    "its čl. 3 the words in čl. 152 st. 3; the rest was already in the text (čl. 149 st. 5, 151, 302).",
    "53/07 and 27/07 replace 'šest (6) mjeseci' and '(do) pravosnažnosti', the law had 'šest mjeseci' and 'pravomoćnosti'. "
    "9/09 čl. 9, 10 and 60 change words the register's text already has as changed (čl. 33 st. 2, čl. 34 st. 1 'saslušanju', the "
    "title of čl. 187 and 'pismeno'): nothing to apply. Some words 9/09 quotes "
    "differ from the text only in form ('pouku'/'pouka' in čl. 79, 'Zvučna snimka'/'Zvučni snimak' in čl. 169, 'optuženika'/'optuženog' in "
    "čl. 249, a comma in čl. 351); the change was made to the words as they stand.",
    "Literal results that do not read well, kept: čl. 87 st. 2 'o preduzetim mjerama odlučuje od sudije' (9/09 čl. 25), čl. 236 "
    "'osim pregleda obdukcije i ekshumacije' (čl. 74), čl. 263 st. 1 'ne dođe ili bez odobrenja napusti glavnu raspravu na "
    "glavni pretres' (čl. 91), čl. 409 st. 2 'da je sposoban učestvuje' (čl. 136). In čl. 45 st. 2 c) 'zakonu' became 'članom 98. "
    "ovog Zakona', in the case the sentence needs. In čl. 204 the words 'i punomoćnika oštećenog' were added after every 'izdaci "
    "branitelja'; the unofficial text has them in fewer places.",
    "12/10 adds a 'second sentence' to čl. 152 st. 3, here the second of four; the unofficial consolidated text puts it last. "
    "The place matters: second, the six more months extend the nine months after the first judgment; last, the year after "
    "a judgment is quashed.",
    "In the 9/09 page some letters are printed '?' (čl. 140b st. 7, 140c st. 1, 266 st. 1); read as in the prosecutor's office's "
    "copy of 9/09: 'prijema', 'osumnjičenog', 'optuženog', 'tok'. The 74/20 page prints 'pretpostav e' (čl. 240 st. 4: "
    "'pretpostavke') and repeats the end of the new čl. 132 st. 3 after its closing quotation mark (left out). Lines these pages "
    "break inside a paragraph are joined.",
    "Kept as published: two paragraphs (3) in čl. 340a, the first paragraph of čl. 300 without a number, 'Glava XIX', "
    "'uračunljivostii' (čl. 410), 'žalba' with a small letter (čl. 149 st. 4). The amending acts use other terms "
    "than the law: 'tužilac' and 'branilac' beside 'tužitelj' and 'branitelj', 'glavna rasprava' beside 'glavni pretres', "
    "'pravosnažan' beside 'pravomoćan', 'vijeće žalbenog odjeljenja' (čl. 333) beside 'drugostepeni sud'.",
    "74/20: čl. 144a-144e apply six months after it entered into force (čl. 8); investigations ordered before it continue under "
    "the earlier text (čl. 7). 53/07 (čl. 5) and 12/10 (čl. 2) apply to all cases without a final judgment.",
]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Repairs the page's layout: a chapter title read into čl. 339, the signatures, an item set on another's line."""
    by = {a["article"]: a for a in articles}

    def once(ident: str, old: str, new: str) -> None:
        texts = by[ident]["paragraphs"]
        found = [i for i, text in enumerate(texts) if old in text]
        if len(found) != 1:
            raise SystemExit(f"{ident}: {old!r} in {len(found)} paragraphs")
        texts[found[0]] = texts[found[0]].replace(old, new)

    title = "GLAVA XXIV - VANREDNI PRAVNI LIJEK"
    once("čl. 339", f"\n{title}\n{CHAPTER[1]}", "")
    for number in range(340, 350):
        a = by[f"čl. {number}"]
        a["part"] = CHAPTER[0]
        rest = {k: a.pop(k) for k in ("heading", "paragraphs")}
        a.update(section=CHAPTER[1], **rest)
    last = by["čl. 459"]["paragraphs"]
    last[-1] = last[-1].split("\nPredsjedavajući", 1)[0]
    once("čl. 130", "e)prikriveni", "e) prikriveni")
    once("čl. 130", "predmeta, e) ", "predmeta,\ne) ")
    once("čl. 95", "(6)Naredbu", "(6) Naredbu")
    return [
        f"The title '{title}' and the subtitle '{CHAPTER[1]}' stand on lines the splitter reads into čl. 339; they are the "
        "division and section titles of čl. 340-349.",
        "čl. 130 st. 2 prints item e) on the line of item d), without a space, and čl. 95 st. 6 prints '(6)Naredbu': set as the "
        "others.",
    ]


def amending(act: str, file: str, url: str) -> dict:
    return {"act": act, "file": file, "url": url}


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-krivicnom-postupku-federacije-bosne-i-hercegovine",
    "title": "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, "
               "12/10, 8/13, 59/14, 74/20",
    "url": REGISTER + "2003/zakoni/46bos.htm",
    "published": {"issue": "35/03", "date": "2003-07-28",
                  "source": "act list of Službene novine FBiH 35/03 on sluzbenilist.ba (gazette_toc.py, MH-1289)"},
    "consolidated": False,
    "reader": "fbih_register",
    "start": "DIO PRVI",
    "end_line": "Predsjedavajući",
    "layout": {"title_below": True},
    "fix": fix,
    "amendments": [
        amending("56/03", "56-03.html", REGISTER + "2003/zakoni/46-ispr-bos.htm"),
        amending("78/04", "78-04.html", OHR + "proglasava" + OHR_LAW),
        amending("28/05", "28-05.html", REGISTER + "2005/zakoni/19bos.htm"),
        amending("28/05(2)", "28-05-2.html", REGISTER + "2005/zakoni/20bos.htm"),
        amending("55/06", "55-06.html", REGISTER + "2006/zakoni/37bos.htm"),
        amending("27/07", "27-07.html", OHR + "donosi" + OHR_LAW),
        amending("53/07", "53-07.html", REGISTER + "2007/zakoni/11bos.htm"),
        amending("9/09", "9-09.html", REGISTER + "2009/zakoni/6bos.htm"),
        amending("12/10", "12-10.html", REGISTER + "2010/zakoni/18bos.htm"),
        amending("8/13", "8-13.html", REGISTER + "2013/zakoni/5.html"),
        amending("59/14", "59-14.html", REGISTER + "2014/zakoni/20.html"),
        amending("74/20", "74-20.html", REGISTER + "2020/Zakoni/14.htm"),
    ],
    "also": [PROSECUTOR + "zakoni/ZKP_FBiH/ZKP_FBiH_ispravka_bos_37_03.pdf",
             PROSECUTOR + "zakoni/ZKP_FBiH/ZKP_FBiH_ispravka_56_03_bos.pdf",
             PROSECUTOR + "ZKP_FBiH_izmjene_9_09_bos.pdf",
             PROSECUTOR + "Zakon_o_krivicnom_postupku_FBiH_izmjene_i_dopune_8_13_bos.pdf",
             "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/55715"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
