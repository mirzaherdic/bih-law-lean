#!/usr/bin/env python3
"""Ingests the four constitutional acts (roadmap phase 3, MH-55) with fetch_act.py.

  python3 scripts/corpus/constitutions.py [--offline] [--only state|fbih|rs|brcko]

Each act's source, layout options, corrections of the extracted text and notes are recorded here, so the
ingest can be repeated when an act is amended (roadmap phase 6). --offline re-splits the originals already
downloaded to corpus/<jurisdiction>/<slug>/raw/ instead of downloading them again.

An act with "amendments" gets them applied afterwards (amend.py, scripts/corpus/amendments/<jurisdiction>-<slug>.json;
MH-1153): each amendment's text is read from its own PDF, every inserted paragraph must stand in it word for word, and
it is written to amending_acts.jsonl with its entry-into-force clause.
"""
import argparse
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402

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
                   "21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11",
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
            "Later amendments: Amendment CXXII, Službeni glasnik RS 48/11 of 3 May 2011 (the decision proclaiming it is "
            "in the issue's act list), changes čl. 79: 'dva' becomes 'dva do četiri' potpredsjednika. This text's čl. 79 "
            "already reads so. The OHR's English consolidated translation (ohr.int, 2024-RS-Constitution.pdf) lists 27/08"
            " as well, but that issue (25 March 2008) has only the National Assembly's decision fixing a draft of "
            "amendments (01-469/08), which changed nothing. No later amendment in the act lists to 124/26 (gazette_toc.py"
            " --gazette rs, MH-2870, read 2026-12-29). The texts were not compared with the gazette (slglasnik.org needs "
            "a login).",
            "Constitutional Court of BiH, U-16/22 of 19 November 2026 (ustavnisud.ba; MH-1152, read 2026-12-24): "
            "Amendments LXXVII and LXXXII are in conformity with the Constitution of BiH; the part of the request "
            "on the clause of two thirds of a club was discontinued. No provision changed.",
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
                   "33/04, 71/05, 72/05, 88/08 (amendments I–CIX); not applied: 32/07 (correction of čl. VI.C st. 7), "
                   "amendments CX–CXXX (79/22, correction 80/22) and CXXXI (31/23), ingested as their own acts",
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
            "NOT APPLIED (MH-59): three decisions of the High Representative change this text and are ingested as "
            "their own acts, not applied here: Decision No. 44/07 (Službene novine FBiH 32/07, "
            "fbih/odluka-kojom-se-ispravlja-prijevod-zvanicne-odluke-visokog-predstavnika-kojom-se-proglasavaju-"
            "izmjene-i-dopune-ustava-federacije-bosne-i-hercegovine), Decision No. 06/22 enacting Amendments CX–CXXX "
            "(79/22, correction of the numeral CXXIX in 80/22; fbih/odluka-kojom-se-donose-amandmani-na-ustav-"
            "federacije-bosne-i-hercegovine) and Decision No. 09/23 with Amendment CXXXI (31/23, in force 1 May 2024; "
            "fbih/odluka-kojom-se-deblokira-imenovanje-vlade-federacije-bosne-i-hercegovine). Read each article "
            "below together with the amendment named (entry 'Amandman CX' etc. of that act); the amendment prevails. "
            "Nothing later amends the Constitution (OHR decision list; Službene novine FBiH act lists to 2026, "
            "MAINTENANCE.md).",
            "Map, 32/07 (Decision 44/07 čl. 1, deemed in force since 15 March 2004): čl. VI.C item 7) — first "
            "sentence 'Svaki građanin Bosne i Hercegovine koji ispunjava uslove za glasanje u Gradu Mostaru može "
            "biti izabran za gradonačelnika Grada Mostara' replaced by 'Samo vijećnici izabrani u Gradsko vijeće "
            "mogu biti birani za gradonačelnika Grada Mostara'.",
            "Map, Amendments CX–CXXX (79/22, in force 5 October 2022): CX adds čl. III.5 (loyalty and cooperation "
            "of the Federation and cantons); CXI replaces čl. IV.A.6 st. (2) (House of Peoples: 80 delegates, 23 "
            "per constituent people, 11 Others); CXII replaces čl. IV.A.8 st. (1) and st. (3); CXIII replaces čl. "
            "IV.A.10 (election of delegates within 30 days of certification); CXIV adds čl. IV.A.12a (citizens' "
            "participation); CXV replaces čl. IV.A.15 (45-day deadline for the other House); CXVI deletes from čl. "
            "IV.A.17a the words after 'sistem javnog informisanja' ('i druga pitanja … u Domu naroda'); CXVII "
            "replaces čl. IV.A.17b st. (3) (Vital Interest Panel judges chosen by the Constitutional Court); CXVIII "
            "replaces čl. IV.A.18 (new st. (1)–(10)); CXIX deletes čl. IV.A.18a; CXX replaces čl. IV.B.2 (election "
            "of the President and Vice-Presidents, new st. (1)–(14)); CXXI replaces čl. IV.B.3 st. (2); CXXII adds "
            "to čl. IV.B.5 st. (1) the words 'u roku od 30 dana od dana izbora predsjednika i dva potpredsjednika' "
            "(superseded by CXXXI, which replaces st. (1)); CXXIII replaces čl. IV.C.6 st. (1) and (2) (here items "
            "'1.' and '2.'), adds st. (3) and (4), renumbers former st. (3) as (5), and renumbers and replaces former "
            "st. (4) as (6); CXXIV replaces čl. IV.D.1 (new st. (1)–(4)); CXXV deletes čl. IV.D.1a; CXXVI replaces in "
            "čl. V.7b st. (3) (cited 'V.2.7b') the reference 'članu IV.6.18.a' by 'članu IV.A.18' (printed here as "
            "'članu IV. 6.', line break, '18.a.'); CXXVII replaces in čl. VI.C item 6) (cited 'VI.C.6') 'u skladu sa postupkom "
            "predviđenim u članu IV.A.18.a) tač. 5. do 8. ovog Ustava' by 'u skladu s postupkom predviđenim u članu "
            "IV.A.18., stavovima (7) do (10) ovog Ustava'; CXXVIII makes čl. IX.7 st. (1) and adds st. (2) (latest "
            "census for the House of Peoples); CXXIX adds čl. IX.11g (transitional: Constitutional Court vacancies "
            "in 2022); CXXX adds čl. IX.11h (rules of procedure and youth participation within one year).",
            "Map, Amendment CXXXI (31/23; Decision 09/23 čl. 3: in force 1 May 2024): replaces čl. IV.B.5 st. (1) "
            "and (2) (appointment of the Government within 30 days of the election of the President and "
            "Vice-Presidents), adds st. (3)–(7) (deadlock procedure, early elections), former st. (3) becomes st. "
            "(8).",
            "Constitutional Court of BiH, U-16/22 of 19 November 2026 (ustavnisud.ba; MH-1152, read 2026-12-24): "
            "Amendments XXXVII and XXXVIII st. (1) are in conformity with the Constitution of BiH; the part of "
            "the request on the clause of two thirds of a club was discontinued. No provision changed.",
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
            "are kept so the numbering stays complete; 'repealed' records each footnote verbatim (MH-271), so "
            "scripts/lint reads them as deleted.",
            "Footnotes on the provisions naming the judicial councils, read in the source PDF for MH-245 (the "
            "extraction drops them): čl. IV.C.4 fn. 45 'Amandmanom LVIII ovaj članak je dopunjen stavovima 3) i "
            "4). Amandmanom CIII stav (4) je promijenjen.'; čl. IV.C.6 fn. 46 'Prvobitne odredbe ovog člana "
            "izmijenjene su Amandmanom XLVII i Amandmanom LIX.'; čl. V.11 fn. 71 'Prvobitne odredbe ovog člana "
            "izmijenjene su Amandmanom LXII i dopunjene Amandmanom LXXXIV.'; čl. VI.7 fn. 76 'Prvobitne odredbe "
            "ovog člana zamijenjene su Amandmanom LXIII. Amandmanom CV mijenjan je stav (2) ovog člana.' By the "
            "first footnote's list, XLVII is in 16/02, LVIII–LXIII in 22/02, LXXXIV in 52/02, CIII in 20/04 and "
            "CV in 33/04.",
            "Quirks kept as published: chapter titles written in spaced capitals ('I. U S P O S T A V LJ A NJ E "
            "…'); 'Fedracija' (čl. I.2); an empty paragraph '(1)' and no '(3)' in čl. VI.A; numbered items '1)' in "
            "čl. VI.C and IX.11f stay inside one paragraph. The annex ('Aneks', instruments with constitutional "
            "force) is one entry, one paragraph per instrument.",
        ],
        # Read in the source PDF (MH-271): the footnote on each heading, copied verbatim.
        "repealed": [
            ("čl. IV.A.9", "Amendment XXXV", "21) Odredba ovog člana prestala je da važi na osnovu amandmana XXXV."),
            ("čl. IV.B.6", "Amendment XLVI", "37) Odredbe ovog člana prestale su da važe na osnovu Amandmana XLVI."),
            ("čl. IV.B.8", "Amendment XCI", "41) Član IV.B.3.8. se briše Amandmanom XCI."),
            ("čl. IV.B.10", "Amendment LXV", "42) Ovaj član je brisan Amandmanom LXV."),
            ("čl. V.12", "Amendment LXXXV", "72) Podpoglavlje V.5. (kantoni sa posebnim režimom), uključujući i član 12. "
                                            "koji je bio propisan Amandmanom I brisani su Amandmanom LXXXV."),
            ("čl. IX.10", "Amendment CII", "91) Član 10. je stavljen van snage Amandmanom CII."),
        ],
    },
    {
        "url": "https://skupstinabd.ba/images/dokumenti/ba/statut-brcko-distrikta.pdf",
        "jurisdiction": "brcko",
        "slug": "statut-brcko-distrikta-bosne-i-hercegovine",
        "title": "Statut Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, "
                   "14. 1. 2010.), 40/26 (Amandman I)",
        "consolidated": False,   # the consolidated text of 2010 with Amendment I applied by amend.py
        "amendments": [
            {
                "act": "40/26",
                "url": "https://skupstinabd.ba/images/dokumenti/ba/1735._Amandman_I_na_Statut_Brcko_distrikta_Bosne_i_"
                       "Hercegovine_BOS.pdf",
                "title": "Amandman I na Statut Brčko distrikta Bosne i Hercegovine",
                "number": "01-02-1735-K/26",
                "article": "Amandman I",
                "from": "U Statutu Brčko distrikta",
                "to": "Broj: 01-02-1735-K/26",
                "issue": "MH-1153",
            },
        ],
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
            "Not an official consolidated text since Amendment I: Amandman I na Statut Brčko distrikta Bosne i "
            "Hercegovine (No. 01-02-1735-K/26), adopted by the Assembly at its 43rd regular session on 16 December "
            "2026, replaces čl. 41 st. 2: the Assembly considers the proposed budget at its regular sessions during "
            "one month before approval, not two; the duty to adopt it at least 30 days before the fiscal year ends is "
            "repeated unchanged. Applied by amend.py (one edit) from the Assembly's Bosnian text (skupstinabd.ba, "
            "Važni dokumenti, 'Amandman I na Statut Brčko distrikta Bosne i Hercegovine 40-26'; PDF with a text layer, "
            "file of 18 December 2026; MH-1153); the Croatian text on the same site makes the same change. The second "
            "sentence of st. 2 stands on its own line, as the amendment prints it.",
            "Amendment I enters into force on the eighth day after publication in the gazette. The Assembly's page "
            "gives the issue, 40/26, but not its day, and the issue itself was not read (bdcentral.net does not answer "
            "from the runner), so the dates are 'unknown' in `validity`. Until that day the earlier wording governs: "
            "'… u toku perioda od dva mjeseca prije odobravanja budžeta.'",
            "No other later amendment was found: the Statute is not in the Assembly's laws register, and the "
            "Supervisor's orders amending the Statute found on ohr.int amend the 2000 Statute (after four and five "
            "years of implementation), before the 2008 revision. Not checked against the Brčko gazette.",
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
        raws = sorted(p for p in (ROOT / "corpus" / act["jurisdiction"] / act["slug"] / "raw").glob("*") if p.is_file())
        if len(raws) != 1:
            raise SystemExit(f"--offline: expected one file in raw/ for {act['slug']}, found {len(raws)}")
        cmd += ["--file", str(raws[0])]
    cmd += act["options"]
    for note in act["notes"]:
        cmd += ["--note", note]
    for art, by, footnote in act.get("repealed", []):
        cmd += ["--repealed", art, by, footnote]
    return cmd


def apply_amendments(act: dict, offline: bool) -> None:
    """Applies the act's amendments to the articles fetch_act.py wrote, each checked against its own official text."""
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    edits = json.loads((HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
    path = folder / "articles.jsonl"
    articles = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines()]
    raw_dir = folder / "raw" / "amendments"   # apart from the act's own original, which --offline expects alone
    rows = []
    for a in act["amendments"]:
        file = raw_dir / a["url"].rsplit("/", 1)[-1]
        if offline:
            raw = file.read_bytes()
        else:
            raw = fetch_act.download(a["url"])[0]
            raw_dir.mkdir(parents=True, exist_ok=True)
            file.write_bytes(raw)
        lines = [" ".join(line.split()) for line in fetch_act.lines_of(raw, file.name, "", False)]
        lines = [line for line in lines if line]
        start = next(i for i, line in enumerate(lines) if line.startswith(a["from"]))
        end = next(i for i, line in enumerate(lines) if i > start and line.startswith(a["to"]))
        printed = lines[start:end]
        for e in edits:
            text = e.get("text", e.get("new", ""))
            if e["by"].split(" ")[0] == a["act"] and " ".join(text.split()) not in " ".join(printed):
                raise SystemExit(f"{a['act']}: the text of the edit {e['by']!r} is not in {file.name}")
        rows.append({"act": a["act"], "title": a["title"], "number": a["number"], "article": a["article"],
                     "paragraphs": printed, "source": a["url"], "issue": a["issue"]})
    amend.apply(articles, edits)
    path.write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in articles), encoding="utf8")
    (folder / "amending_acts.jsonl").write_text(
        "".join(json.dumps(x, ensure_ascii=False) + "\n" for x in rows), encoding="utf8")
    meta = json.loads((folder / "meta.json").read_text(encoding="utf8"))
    meta["source_urls"] += [a["url"] for a in act["amendments"]]
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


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
        if act.get("amendments"):
            apply_amendments(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
