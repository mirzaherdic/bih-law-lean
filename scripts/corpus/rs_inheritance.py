#!/usr/bin/env python3
"""Ingests the RS Zakon o nasljeđivanju (roadmap phase 4, inheritance and property sweep, stage 1; MH-390, the RS
inheritance law left over from MH-135).

  python3 scripts/corpus/rs_inheritance.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the other RS laws
are, by rs_education.build: the National Assembly's adopted Latin text (narodnaskupstinars.net, legacy .doc in a ZIP) is
split, compared word by word, then with case and punctuation too ("strict", MH-362), with the copy it is checked
against, and the amending laws are applied by amend.py from scripts/corpus/amendments/rs-zakon-o-nasljedjivanju.json,
every inserted text looked up in the amending law's adopted text.

No gazette page of 1/09 was found on a free official site. The copy the text is checked against is the Ministry of
Justice of RS's Cyrillic PDF of the law ('закон о насљеђивању.pdf' under vladars.net/…/mpr/Documents/, captured by the
Wayback Machine; vladars.net does not answer from the runner): the law as adopted on 15 December 2008, with no
masthead, so not a gazette page. No copy of the amending laws' gazette pages was found either.

  zakon-o-nasljedjivanju   Zakon o nasljeđivanju 1/09, Ispravka 55/09 (not read), 91/16, 82/19 (with the Constitutional
                           Court's decision U-24/18, 28/19, on the same words of čl. 30 st. 2).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the Ministry's copy, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni"
MPR = ("http://www.vladars.net:80/sr-sp-cyrl/vlada/ministarstva/mpr/Documents/"
       "%D0%B7%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D0%BD%D0%B0%D1%81%D1%99%D0%B5%D1%92%D0%B8%D0%B2%D0%B0%D1%9A%D1%83.pdf")
WAYBACK = "https://web.archive.org/web/20120523195542id_/"

NOTES = [
    "Law of the National Assembly of Republika Srpska, adopted on 15 December 2008 (Broj: 01-1999/08), Službeni glasnik "
    "Republike Srpske 1/09 (5 January 2009, from the act list). In force on the eighth day after publication (čl. 173); on its entry into force the "
    "Zakon o nasljeđivanju, Službeni list SRBiH 7/80 i 15/80, stopped applying in Republika Srpska (čl. 172), and "
    "inheritances opened before it are decided under the rules then in force (čl. 171). It covers the substantive "
    "inheritance law only (legal and testamentary succession, inheritance contracts, passing of the estate); unlike the "
    "FBiH and Brčko laws, it has no part on the procedure in inheritance matters.",
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "1/09 with the Zakon o izmjenama i dopunama Zakona o nasljeđivanju 91/16 (28 October 2016; adopted 13 October 2016, Broj: "
    "02/1-021-1176/16; 12 articles; in force on the eighth day after publication, except its čl. 1 (the new čl. 72 st. 2), "
    "in force on 1 June 2017, its čl. 12) and the Zakon o izmjeni Zakona o nasljeđivanju 82/19 (4 October 2019; adopted 19 "
    "September 2019, Broj: 02/1-021-896/19; in force on the eighth day after publication, its čl. 2) applied by hand "
    "(MH-390), as recorded edit by edit in scripts/corpus/amendments/rs-zakon-o-nasljedjivanju.json and rebuilt by "
    "scripts/corpus/rs_inheritance.py. 91/16 cites the act as 'br. 1/09 i 55/09', 82/19 as 'br. 1/09, 55/09 i 91/16'.",
    "**The Ispravka Zakona o nasljeđivanju, Službeni glasnik Republike Srpske 55/09 (24 June 2009), is not applied: its text was "
    "not found on a free official site** (the act list of 55/09 names it; the National Assembly's list of adopted laws, searched for 'nasljeđivanju', shows "
    "the law and 82/19 and no correction; vladars.net does not answer from the runner, and none of the 207 files of the "
    "Ministry of Justice's 'mpr/Documents/' in the Wayback Machine, CDX 2026-12-16, is named as a correction or as this "
    "law other than the law itself). Searched again in MH-399 (2026-12-16) and not found: the Ministry's other "
    "Wayback folders (mpr/PAO/, mpr/Ispiti/, mpr/media/); the old gazette site in the Wayback Machine, whose issue "
    "PDFs (static/uploads/documents/secure/2009/serbian/broj_NNN.pdf) answer 401 in every capture and whose list of "
    "55/09 (capture of 13 October 2010) names 'Исправка Закона о насљеђивању' and no more; the Wayback captures of "
    "esrpska.com, ustavnisud.org and vrhovnisud-rs.org; the RS laws the courts post on pravosudje.ba; web searches; "
    "corpus/sources/rs.md, the RS inheritance row, lists the places). So where 55/09 corrected the text of 1/09, this text "
    "keeps the uncorrected wording. A free unofficial consolidated copy (a law office's website, not a source of this "
    "corpus and not used for the text) differs from the adopted text in about 80 words, mostly spelling ('trnutku', "
    "'nasljuđuju', 'zaostavštvine', 'žiota', 'boraište', 'tesatamentom'), and in čl. 12 st. 3, where the adopted text "
    "reads that brothers and sisters by the father alone inherit 'majčin dio' and that copy reads 'očev dio'; whether "
    "these are the corrections of 55/09 or that editor's own was not established.",
    "Constitutional Court of Republika Srpska, decision U-24/18 of 27 March 2019 (Službeni glasnik Republike Srpske 28/19, 4 April "
    "2019, whose act list names 'Одлука број: У-24/18' under the Constitutional Court): 'Utvrđuje se da član 30. stav 2, u "
    "dijelu koji glasi: „ ... njegovi usvojenici i njihovi potomci ...“ Zakona o nasljeđivanju („Službeni glasnik "
    "Republike Srpske“ br. 1/09, 55/09 i 91/16) nije u saglasnosti sa Ustavom Republike Srpske.' (read in the court's PDF, "
    "ustavnisud.org/database/pdf/U-24_18.pdf; the rest of čl. 30 st. 1 and 2 was upheld: 'Ne prihvata se inicijativa …'). "
    "82/19 čl. 1 then deleted the same words ('poslije riječi: „ostali potomci umrlog“ zapeta i riječi: „njegovi "
    "usvojenici i njihovi potomci“ brišu se'); the text carries that deletion as the edit of 82/19, so it reads the same "
    "from either date. The decision is not an edit of its own.",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2008–2026 (gazette_toc.py --match NASLJE --match NASLE, "
    "read 2026-12-16, MH-390) list the law (1/09), the Ispravka (55/09, under the heading of the Statistics Institute, as "
    "the list prints corrections after the last body named), 91/16 and 82/19, and no other act of that title (the other "
    "hits name the Institute for the protection of cultural, historical and natural heritage, 'насљеђа'). Decisions of the "
    "Constitutional Court are listed by number only ('Одлука број: У-24/18'), so such a search does not find them; "
    "U-24/18 was found through later citations of the law, and another decision on it would not be found this way. "
    "Issues whose page lists no act and whose PDF was not conclusive are not covered: 2008/050, 058, 082, 109, 119; "
    "2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; "
    "2022/116; 2024/074, 104.",
    "Sources. The words are the National Assembly's adopted Latin text of each law (narodnaskupstinars.net, list 'Usvojeni "
    "zakoni': 1/09 as a legacy Word .doc, 'Zakon_o_nasljedjivanju_0.zip', law page dated 15.12.2008; 91/16 as a legacy "
    ".doc, 'Zakon o nasljedjivanju_la.zip', on the page 'zakon-o-izmjenama-i-dopunama-zakona-o-nasljedjivanju', whose "
    "title spells 'naslјeđivanju' with a Cyrillic 'ј', so the list's search for 'nasljeđivanju' does not find it; 82/19 "
    "as a DOCX). The paragraph numbers '(1)' and list labels 'a)' are typed in the .doc files, not Word list numbering.",
    "Checked against: no gazette page of 1/09, 91/16 or 82/19 was found on a free official site. The base text was "
    "compared with the Ministry of Justice of RS's Cyrillic PDF of the law (vladars.net, 'mpr/Documents/закон о "
    "насљеђивању.pdf', 32 pages, text layer; Wayback Machine capture of 23 May 2012, the same file as the captures of "
    "2022 and 2026), which prints the law as adopted (title, articles and the Assembly's signature, no gazette masthead): "
    "after transliteration the two are the same word for word and, keeping case and the marks . , ; : ( ) /, token for "
    "token (rs_education 'strict'), every title, paragraph number and list label included. So the Ministry's copy, "
    "captured three years after 55/09, does not carry the correction either, and both copies keep the typing slips the "
    "unofficial copy corrects. The amending laws were read in their adopted texts only.",
    "How 91/16 was read: čl. 3 replaces čl. 74 and its title; the new text has two paragraphs printed without numbers, each "
    "a lead-in with items a)–g) and a)–d) (the second item list ends 'iz t. a), b), v) i g) ovog stava'); kept as printed. "
    "čl. 5 adds 'ili notara' after 'suda' (čl. 96 st. 2, 'kod osnovnog suda ili notara') and, after 'zapečati', a comma "
    "and its words. čl. 6 inserts čl. 145 st. 2 and renumbers st. 2 as 3; čl. 7 replaces the comma after 'pomoć' in čl. "
    "149 t. g) with ' i', deletes t. d) (a citizen who fled the country to escape conviction) and letters t. đ) as d); čl. "
    "8 deletes čl. 150 st. 3 (no pardon for such a flight) and renumbers st. 4 as 3, which still cites 'tačke g) člana "
    "149.'. čl. 1 (čl. 72 st. 2, the notarial will) applies from 1 June 2017.",
    "Language as published: ijekavian, with the adopted text's typing slips kept (e.g. 'nasljuđuju' čl. 8 st. 2, "
    "'trnutku' čl. 10, 'zaostavštvine' čl. 15 st. 2, 'tesatamentom' in the title of čl. 45, 'žiota' čl. 64, 'boraište' "
    "čl. 83, 'nasleđivanja' čl. 30 st. 3, 'zaključeno' čl. 82). Division titles 'I OSNOVNE ODREDBE' … 'VI PRELAZNE I "
    "ZAVRŠNE ODREDBE' are recorded as 'part'; the second prints 'II NASLjEĐIVANjE NA OSNOVU ZAKONA ZAKONSKI NASLjEDNICI' "
    "on one line in both copies, kept so. Each article's title stands on the line under 'Član N.' ('heading'; the title "
    "of čl. 76 wraps onto a second line, joined; čl. 141's title ends with a full stop, kept). Articles printed without a "
    "title: čl. 1, 22, 28, 29, 61, 66, 84, 86, 88, 92–94, 114, 150, 155, 161, 171–173. čl. 23 st. 1 prints its second "
    "sentence on a line of its own, kept as a line of that paragraph. Articles whose paragraphs the source does not number "
    "have one paragraph each.",
]

ACTS = [
    {
        "slug": "zakon-o-nasljedjivanju",
        "strict": True,
        "title": "Zakon o nasljeđivanju",
        "gazette": "Službeni glasnik Republike Srpske 1/09, 55/09 (Ispravka), 91/16, 28/19 (odluka Ustavnog suda), 82/19",
        "published": {"issue": "1/09", "date": "2009-01-05",
                      "source": "act list of Službeni glasnik Republike Srpske 1/09 on online.slglasnik.org (gazette_toc.py, MH-390)"},
        "base": {"act": "1/09", "url": ASSEMBLY + "Zakon_o_nasljedjivanju_0.zip", "file": "Zakon_o_nasljedjivanju_0.zip"},
        "title_below": True,   # titles stand under "Član N."; articles of one line, or opening with "(1)", have none
        # the title of čl. 76 wraps onto a second line in both copies: joined
        "join_lines": ["konzularnim ili diplomatskim predstavnikom u"],
        # the signature under čl. 173 (the comparison copy is cut above it), dropped so that the splitter does not read
        # čl. 173's one line as a title over the signature
        "line_fixes": [("Broj: 01-1999/08 PREDSJEDNIK", None), ("Datum: 15. decembar 2008. godine NARODNE SKUPŠTINE", None),
                       ("Mr Igor Radojičić", None)],
        "gazette_pages": {
            "1/09": {"url": WAYBACK + MPR, "file": "MPR_zakon_o_nasljedjivanju.pdf",
                     "start": "ЗАКОН\nО НАСЉЕЂИВАЊУ", "end": "Број: 01-1999/08"},
        },
        "amendments": [
            # the list's search does not find 91/16: its title on the law page spells "naslјeđivanju" with a Cyrillic "ј"
            {"act": "91/16", "url": ASSEMBLY + "Zakon%20o%20nasljedjivanju_la.zip", "file": "Zakon_o_nasljedjivanju_la.zip",
             "end": "Broj: 02/1-021-1176/16"},
            {"act": "82/19", "url": ASSEMBLY + "Zak%20o%20izmj%20Zak%20o%20nasljedjivanju_la.zip",
             "file": "Zak_o_izmj_Zak_o_nasljedjivanju_la.zip", "end": "Broj: 02/1-021-896/19"},
        ],
        "corrections": [],
        "notes": NOTES,
        "recipe": "rs_inheritance.py",
        "other_urls": [LIST + "/zakon-o-nasljedjivanju", LIST + "/zakon-o-izmjenama-i-dopunama-zakona-o-nasljedjivanju",
                       LIST + "/zakon-o-izmjeni-zakona-o-nasljedjivanju",
                       "https://www.ustavnisud.org/database/pdf/U-24_18.pdf"],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the Ministry's copy")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
