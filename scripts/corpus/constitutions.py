#!/usr/bin/env python3
"""Ingests the four constitutional acts (roadmap phase 3, MH-55) with fetch_act.py.

  python3 scripts/corpus/constitutions.py [--offline] [--only state|fbih|rs|brcko]

Each act's source, layout options, corrections of the extracted text and notes are recorded here, so the
ingest can be repeated when an act is amended (roadmap phase 6). --offline re-splits the originals already
downloaded to corpus/<jurisdiction>/<slug>/raw/ instead of downloading them again.
"""
import argparse
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]

RS_XCI = ("Od datuma usvajanja amandmana na Ustave entiteta, Ustavna komisija Republike Srpske (koju je formirao "
          "Visoki predstavnik) će se pridržavati principa sadržanih u ovom dokumentu.")

ACTS = [
    {
        "url": "https://www.ustavnisud.ba/uploads/documents/ustav-bih-bs_1611076095.pdf",
        "jurisdiction": "state",
        "slug": "ustav-bosne-i-hercegovine",
        "title": "Ustav Bosne i Hercegovine",
        "gazette": "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); "
                   "Amandman I: Službeni glasnik BiH 25/09",
        "options": ["--from", "USTAV BOSNE I HERCEGOVINE", "--preamble", "Oslanjajući se", "--numbered-paragraphs",
                    "--title-below", "--drop", "Izjava u ime Republike Bosne i Hercegovine", "AMANDMAN I."],
        "notes": [
            "Text: Constitutional Court of BiH (ustavnisud.ba), 'Ustav Bosne i Hercegovine', Bosnian translation; its "
            "footnote names the source of the translation as 'Ustav Bosne i Hercegovine, OHR (Office of the High "
            "Representative), Sarajevo'. The Constitution was signed in English as Annex 4 of the General Framework "
            "Agreement; the Bosnian text is a translation.",
            "Amendment I (Službeni glasnik BiH 25/09, in force on the eighth day after publication) is printed after "
            "the annexes and is kept as the entry 'Amandman I'; it is not applied in čl. VI. Read čl. VI with it: "
            "Amendment I inserts a new paragraph VI.4 (Brčko Distrikt) after VI.3, and the former VI.4 ('Odluke') "
            "becomes VI.5.",
            "Paragraphs of the articles are numbered '1.', '2.' (cited as 'član IV, stav 4, tačka (d)'); each "
            "paragraph keeps its title line ('1. Kontinuitet') followed by its text. The annexes are the entries "
            "'Aneks I' and 'Aneks II'.",
            "The declarations of the Republic of BiH, the Federation of BiH and Republika Srpska approving the "
            "Constitution, and the enacting formula of Amendment I (which the PDF runs into the last declaration's "
            "signature line), are left out; they are not provisions.",
            "Quirks kept as published: 'zkonske' (čl. III st. 3 b), 'neo-graničen' (čl. II st. 8), 'Herceovini' "
            "(čl. V st. 5 b).",
        ],
    },
    {
        "url": "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumeti/kodeks/ustav_republike_srpske_lat.pdf",
        "jurisdiction": "rs",
        "slug": "ustav-republike-srpske",
        "title": "Ustav Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, "
                   "21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
        "consolidated": True,
        "options": ["--preamble", "Poštujući volju", "--line-paragraphs",
                    "--replace", "71 Član 94. Ustava dopunjen je tačkama 3, 4. i 5. Amandmana XLI", "",
                    "--replace", "(numeracija je izvršena po odgovarajućem redoslijedu – vidjeti Predgovor- prim. aut.)", "",
                    "--replace", RS_XCI, "Amandman XCI\n" + RS_XCI],
        "notes": [
            "Text: National Assembly of RS (narodnaskupstinars.net, /la/akti/ustav), consolidated Constitution in "
            "Latin script with amendments up to CXXI applied; its first footnote lists Službeni glasnik RS 21/92 – "
            "prečišćeni tekst … 117/05. Per-article footnotes naming the amendment that replaced, added or deleted "
            "each provision are dropped (pypdf extraction, listed on stderr).",
            "Later amendments: the OHR's English consolidated translation (ohr.int, 2024-RS-Constitution.pdf) lists "
            "Službeni glasnik RS 27/08 and 48/11 (Amendment CXXII: in čl. 79 'dva' becomes 'dva do četiri' "
            "potpredsjednika). This text's čl. 79 already reads 'dva do četiri', so CXXII is in substance applied; "
            "what 27/08 changed was not found (the OHR list names no amendment for it). Not checked against the "
            "gazette (slglasnik.org needs a login).",
            "Paragraphs (stavovi) are not numbered in the source: each line that is not a list item ('1)', '1.', "
            "'-') is a paragraph. In čl. 68 the sentence 'Odredbe tačke 3. ovog člana se ne odnose …', inserted "
            "inside the list, starts a paragraph that also holds items 4) to 18).",
            "The two transitional paragraphs printed after čl. 138a without an article heading ('Od datuma "
            "usvajanja amandmana …', 'Nakon sljedećih opštinskih izbora …') carry the footnote 'Amandman XCI'; they "
            "are the entry 'Amandman XCI', not paragraphs of čl. 138a.",
            "Deleted articles keep the source's marker as their text, e.g. čl. 47 '(brisan na osnovu tačke 7. "
            "Amandmana LVII)'. The source's own footnote on čl. 15 st. 5 says 'privatno lice' is a technical error "
            "for 'pritvoreno lice'; the text is kept as published.",
        ],
    },
    {
        "url": "https://predstavnickidom-pfbih.gov.ba/files/Ustav%20FBiH/"
               "Ustav%20FBIH%20sa%20amandmanima%20Visokog%20predstavnika%20u%20BIH%20-%20B.pdf",
        "jurisdiction": "fbih",
        "slug": "ustav-federacije-bosne-i-hercegovine",
        "title": "Ustav Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, "
                   "33/04, 71/05, 72/05, 88/08 (amendments I–CIX); amendments CX–CXXXI (79/22, correction 80/22; 31/23) not applied",
        "consolidated": True,
        # Six articles have no text (repealed; see the notes), so the sequence check needs --allow-irregular.
        "options": ["--qualified-numbers", "--preamble", "Uvjereni da", "--replace", "Član 1090)91)", "Član 10",
                    "--allow-irregular"],
        "notes": [
            "Text: House of Representatives of the FBiH Parliament (predstavnickidom-pfbih.gov.ba, Akti / Ustav "
            "FBiH), 'Ustav Federacije Bosne i Hercegovine – neslužbeni prečišćeni tekst – uključeni amandmani "
            "I-CIX' (PDF modified 2022-11-17). Its first footnote lists the amendments and gazettes: I (1/94), "
            "II–XXIV and XXV–XXVI (13/97), XXVII–LIV (16/02), LVI–LXIII (22/02), LXIV–LXXXVII (52/02; correction "
            "of LXXXI in 60/02), LXXXIX–XCIV (63/03), XCV–CII (9/04), CIII–CIV (20/04), CV (33/04), CVI–CVIII "
            "(71/05, 72/05), CIX (88/08). Per-article footnotes naming the amending amendment are dropped (listed "
            "on stderr).",
            "NOT APPLIED: the High Representative's Decision No. 06/22 of 2 October 2022 enacting Amendments "
            "CX–CXXX (Službene novine FBiH 79/22; read only in the OHR's English version, ohr.int "
            "2022_HR_79-22.pdf) and the High Representative's decision of 27 April 2023 unblocking the appointment "
            "of the FBiH Government (Amendment CXXXI, Službene novine FBiH 31/23; parlamentfbih.gov.ba holds only a "
            "scanned cover letter). The HR corrected the Bosnian, Croatian and Serbian texts of Decision 06/22 in "
            "Službene novine FBiH 80/22 (act lists of sluzbenilist.ba, MH-141). "
            "Their official Bosnian texts have not been read; until they are applied (follow-up issue), any finding "
            "on the House of Peoples, the President and Vice-Presidents, the Government's appointment or "
            "vital-interest procedure must check them first.",
            "Articles are numbered anew in each chapter and lettered section and are cited 'član IV.B.7' (chapter, "
            "section letter, article); the ids follow that ('čl. IV.B.7', 'čl. I.1', 'čl. IX.11f'). Numbered "
            "subsections ('3. Podjela izvršnih nadležnosti') are kept in 'section' and are not part of the id, "
            "although the source itself sometimes cites them ('član IV.B.3.7', 'član V.4.11'). Text under a "
            "chapter or section title outside any article is kept as 'čl. IV.A' (intro added by Amendment XXXI), "
            "'čl. VI.A' (Gradske vlasti), 'čl. VI.B' (Organizacija Sarajevo, printed with the misnumbered title "
            "'V. B.') and 'čl. VI.C' (Organizacija Mostara).",
            "Articles without text, their repeal given only in the source's footnotes: čl. IV.A.9 (fn. 21: ceased "
            "under Amendment XXXV), čl. IV.B.6 (fn. 37: ceased under Amendment XLVI), čl. IV.B.8 (fn. 41: deleted "
            "by Amendment XCI), čl. IV.B.10 (fn. 42: deleted by Amendment LXV), čl. V.12 (fn. 72: subchapter V.5 "
            "with čl. 12 deleted by Amendment LXXXV), čl. IX.10 (fn. 91: repealed by Amendment CII). Their headings "
            "are kept so the numbering stays complete.",
            "Quirks kept as published: chapter titles written in spaced capitals ('I. U S P O S T A V LJ A NJ E "
            "…'); 'Fedracija' (čl. I.2); an empty paragraph '(1)' and no '(3)' in čl. VI.A; numbered items '1)' in "
            "čl. VI.C and IX.11f stay inside one paragraph. The annex ('Aneks', instruments with constitutional "
            "force) is one entry, one paragraph per instrument.",
        ],
    },
    {
        "url": "https://skupstinabd.ba/images/dokumenti/ba/statut-brcko-distrikta.pdf",
        "jurisdiction": "brcko",
        "slug": "statut-brcko-distrikta-bosne-i-hercegovine",
        "title": "Statut Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, "
                   "14. 1. 2010.)",
        "consolidated": True,
        "options": ["--translate", "ţŢĉĈĎĊ", "žŽčČđđ", "--preamble", "U namjeri da",
                    "--replace", "6. Budžet Distrikta Član 41 Godišnji budžet Distrikta",
                    "6. Budžet Distrikta\nČlan 41 Godišnji budžet Distrikta"],
        "notes": [
            "Text: Assembly of Brčko District (skupstinabd.ba, Važni dokumenti / 'Statut Brčko Distrikta'), the "
            "consolidated text ('prečišćeni tekst') that the Assembly's professional service established on 14 "
            "January 2010 (No. 02-02-36/10) on the Supervisor's letter of 30 December 2009, made of the Revised "
            "Statute in force since 6 May 2008 (Službeni glasnik BD 17/08) and the amendments by the Supervisor's "
            "order of 21 December 2009 (Službeni glasnik BD 39/09). Later laws of the District cite the "
            "consolidated Statute as Službeni glasnik BD 2/10; that gazette issue was not read.",
            "No later amendment was found: the Statute is not in the Assembly's laws register, and the Supervisor's "
            "orders amending the Statute found on ohr.int amend the 2000 Statute (after four and five years of "
            "implementation), before the 2008 revision. Not checked against the Brčko gazette (bdcentral.net is "
            "unreachable from the runner).",
            "The Assembly's note on the consolidation before the preamble is not part of the Statute and is left "
            "out. Section '6. Budžet Distrikta' is printed on the same line as the heading of čl. 41 and is split "
            "off.",
        ],
    },
]


def command(act: dict, offline: bool) -> list[str]:
    cmd = [sys.executable, str(HERE / "fetch_act.py"), act["url"], "--jurisdiction", act["jurisdiction"],
           "--slug", act["slug"], "--title", act["title"], "--gazette", act["gazette"], "--rank", "constitution",
           "--force"]
    if act.get("consolidated"):
        cmd.append("--consolidated")
    if offline:
        raws = sorted((ROOT / "corpus" / act["jurisdiction"] / act["slug"] / "raw").glob("*"))
        if len(raws) != 1:
            raise SystemExit(f"--offline: expected one file in raw/ for {act['slug']}, found {len(raws)}")
        cmd += ["--file", str(raws[0])]
    cmd += act["options"]
    for note in act["notes"]:
        cmd += ["--note", note]
    return cmd


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["jurisdiction"] for a in ACTS], help="ingest one act")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["jurisdiction"] != args.only:
            continue
        result = subprocess.run(command(act, args.offline), stderr=subprocess.PIPE, text=True)
        for line in result.stderr.splitlines():
            if not line.startswith("pdf: "):   # dropped running headers and footnotes; see pdf_text.py
                print(line, file=sys.stderr)
        if result.returncode:
            return result.returncode
    return 0


if __name__ == "__main__":
    sys.exit(main())
