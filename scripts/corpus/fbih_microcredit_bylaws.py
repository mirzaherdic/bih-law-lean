#!/usr/bin/env python3
"""Ingests the FBiH Banking Agency's decisions on microcredit organisations (Tier 2, banking; MH-3160).

  python3 scripts/corpus/fbih_microcredit_bylaws.py [--offline] [--only KEY]

  reserves        Odluka o visini i načinu formiranja i održavanju rezervi za pokriće kreditnih gubitaka (27/07)
  documentation   Odluka o minimalnim standardima za dokumentovanje kreditnih aktivnosti … (23/14), with 54/20 applied
  tariff          Odluka o tarifi naknada za mikrokreditne organizacije (46/18), with 69/19 and 86/20 applied
  supervision     Odluka o nadzoru mikrokreditnih organizacija i postupcima Agencije … (103/18), with 98/23 applied
  standards       Odluka o uslovima i ostalim standardima poslovanja i ograničenjima … (103/18)
  business-model  Odluka o ocjeni održivosti poslovnog modela mikrokreditne organizacije (16/25)
  reports         Odluka o izvještajima koje mikrokreditna organizacija dostavlja Agenciji … (30/25)
  licence         Odluka o uslovima i postupku izdavanja, odbijanja izdavanja i oduzimanja dozvole za rad … (100/25)
  consents        Odluka o uslovima i postupku izdavanja, odbijanja izdavanja i oduzimanja dozvola i saglasnosti … (100/25)
  donations       Odluka o postupanju i upotrebi doniranih sredstava … mikrokreditne fondacije (96/26)

Texts: the Agency's PDFs (fba.ba, 'Podzakonski akti - Mikrokreditne organizacije'), as adopted by its Upravni odbor, with a text
layer; not the gazette pages. The hooks are those of banking_bylaws.py (agency_read, agency_fix), the build is
procurement.build_act; `validity` (corpus/README.md, "Validity dates") is written here from the act's final article.
Sources and what was left out: corpus/sources/fbih--microcredit-leasing-factoring.md.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws as bb  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

ISSUE = "MH-3160"
FBA = bb.FBA
OLD = FBA + "/images/Micro_Documents/"
NEW = FBA + "/upload/docs/"
TOC = f"act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, {ISSUE})"
DATES = {   # gazette number → date of the issue, from the act lists
    "27/07": "2007-04-18", "23/14": "2014-03-26", "46/18": "2018-06-13", "103/18": "2018-12-26", "69/19": "2019-09-20",
    "54/20": "2020-08-07", "86/20": "2020-11-27", "98/23": "2023-12-20", "16/25": "2025-03-05", "30/25": "2025-04-23",
    "100/25": "2025-12-31", "96/26": "2026-12-09",
}
SOURCE = ("Text: the Agency's PDF of the decision as adopted by its Upravni odbor (fba.ba, 'Podzakonski akti - Mikrokreditne "
          "organizacije'; text layer, Bosnian), not the gazette page: Službene novine Federacije BiH has no free act text. Not "
          "compared with the gazette.")
LISTS = ("the act lists of Službene novine FBiH 2006–2026 (gazette_toc.py --gazette fbih, patterns MIKROKREDIT, LIZING, FAKTORING and "
         f"TARIFI, read 2027-01-01, {ISSUE}; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and were "
         "not conclusive)")
IN_FORCE = re.compile(r"(?i:Ova odluka) stupa na snagu (?:osmog|narednog) dana (?:od dana|nakon) objav\w+ u [^\n]*?BiH[“”\"'’]+")
FORM = ("The act's Prilog, the questionnaire on a candidate's competence, experience, suitability and reputation (Upitnik; the same form "
        "in both decisions of 100/25), is a form to be filled in and is not ingested.")


def glue_read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """agency_read, then lines that continue the line above ("glue": a whole line, or a start ending in '*'; every
    occurrence) joined to it: a word or reference the PDF breaks off, which starts with a capital letter or a label."""
    lines, notes = bb.agency_read(act, offline)
    out: list[str] = []
    joined = []
    for line in lines:
        hit = next((g for g in act.get("glue", []) if line == g or (g[-1] == "*" and line.startswith(g[:-1]))), None)
        if hit and out:
            out[-1] += " " + line
            joined.append(hit)
        else:
            out.append(line)
    missing = [g for g in act.get("glue", []) if g not in joined]
    if missing:
        raise SystemExit(f"{act['slug']}: glue lines not found: {missing}")
    if joined:
        notes.append("These lines continue the line above them (a word, reference or title the PDF breaks), not a new line; joined: "
                     + "; ".join(repr(g.rstrip("*")) for g in act["glue"]) + ".")
    return out, notes


def tariff_fix(act: dict, articles: list[dict]) -> list[str]:
    """46/18 prints two articles 4; 69/19 čl. 2 and 3 say that the second should be 5 and the next one 6."""
    notes = bb.agency_fix(act, articles)
    if [a["article"] for a in articles[-3:]] != ["čl. 4", "čl. 4", "čl. 5"]:
        raise SystemExit(f"{act['slug']}: articles {[a['article'] for a in articles]}")
    articles[-2]["article"], articles[-1]["article"] = "čl. 5", "čl. 6"
    return notes + ["46/18 prints 'Član 4.' twice and then 'Član 5.'. 69/19 corrects this (čl. 2: the article that begins 'Danom stupanja "
                    "na snagu…' is to be 'Član 5.'; čl. 3: 'Član 5.' is to be 'Član 6.'); the numbers are the corrected ones."]


def decision(slug: str, title: str, url: str, page: str, first: str, day: str, number: str, basis: str, **more) -> dict:
    act = {
        "jurisdiction": "fbih", "rank": "bylaw", "slug": slug, "title": title,
        "gazette": "Službene novine Federacije BiH " + ", ".join([first] + [a["act"] for a in more.get("amendments", [])]),
        "url": url, "first": first, "day": day, "number": number, "basis": basis,
        "read": glue_read, "fix": bb.agency_fix, "join_lower": True, "join_preamble": True,
        "start": "Na osnovu", "end": "Broj: U.O.", "drop": [("ODLUKU", "I. OPĆE ODREDBE")],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "amendments": [], "also": [FBA + "/bs/" + page], "notes": [],
    }
    act.update(more)
    return act


ACTS = {
    "reserves": decision(
        "odluka-o-visini-i-nacinu-formiranja-i-odrzavanju-rezervi-za-pokrice-kreditnih-gubitaka-mikrokreditnih-organizacija",
        "Odluka o visini i načinu formiranja i održavanju rezervi za pokriće kreditnih gubitaka mikrokreditnih organizacija",
        FBA + "/images/documents_archive/podzakonskimk_12_1.pdf", "odluka-o-visini-i-nacinu-formiranja-i-odrzavanju-rezervi-za",
        "27/07", "14 March 2007", "01-1-393-10/07",
        "čl. 27 st. 2 and 37, and the earlier Zakon o Agenciji za bankarstvo FBiH (9/96 … 59/06) čl. 4, 9 and 25",
        end="Broj 01-1-393", drop=[("ODLUKU", "Član 1.")], glue=["FBA) dostavljati*"],
        layout={"preamble_start": "Na osnovu", "line_paragraphs": True},
        replace_lines=[{"first": "Dani kašnjenja Stope rezervisanja", "last": "Dani kašnjenja Stope rezervisanja", "count": 1, "lines": [
            "- Dani kašnjenja | Stope rezervisanja", "- 1-15 dana | 2%", "- 16-30 dana | 15%", "- 31-60 dana | 50%", "- 61-90 dana | 80%",
            "- 91-180 dana | 100%", "- preko 180 dana | Otpis"],
            "why": "Čl. 3: the table of days of delay and reserve rates, which the text layer runs into one line, was read on a pdf.js "
                   "rendering of page 1; each row is one line, its cells joined by ' | ', the dash before it ours."}],
        paragraphs_by_position=True,
        notes=["No paragraph is numbered; each entry of 'paragraphs' is one paragraph as printed, the table of čl. 3 part of the first.",
               "Still in force as far as the lists show: no later title and none of the later decisions read (46/18, 103/18, 30/25, 100/25) "
               "repeals it, and the Agency's page still links it. The other decisions of 27/07 on microcredit organisations were repealed by "
               "103/18 and 100/25 or replaced by later ones on the same subject (fees 46/11, reports 87/19, which were not read).",
               "Kept as printed: 'Ovom Odlukom', '100%- nom', 'restruktuiran', '05. 3. tekuće godine' (čl. 4)."]),
    "documentation": decision(
        "odluka-o-minimalnim-standardima-za-dokumentovanje-kreditnih-aktivnosti-mikrokreditnih-organizacija-i-procjenu-kreditne-"
        "sposobnosti",
        "Odluka o minimalnim standardima za dokumentovanje kreditnih aktivnosti mikrokreditnih organizacija i procjenu kreditne sposobnosti",
        OLD + "MKO_Minimalni_standradi_18_bos.pdf", "odluka-o-minimalnim-standardima-za-dokumentovanje-kreditnih-aktivnosti-mko-i",
        "23/14", "18 March 2014", "U.O.-56-9/14",
        "čl. 2, Zakon o zaštiti žiranata u FBiH 100/13 čl. 13 and the earlier Zakon o Agenciji za bankarstvo FBiH (9/96 … 77/12) čl. 9 and 25",
        drop=[("ODLUKU", "Član 1.")], layout={"preamble_start": "Na osnovu"},
        amendments=[{"act": "54/20", "title": "Odluka o izmjenama i dopunama Odluke o minimalnim standardima za dokumentovanje kreditnih "
                     "aktivnosti mikrokreditnih organizacija i procjenu kreditne sposobnosti", "file": "54-20.pdf",
                     "url": NEW + "odluka_o_izmjenama_odluke_o_dok_kred_akt_mko_29_07_20_final_bos_XiL.pdf"}],
        groups=[("54/20", ["čl. 5 st. 1", "čl. 5 st. 2", "čl. 5 st. 3", "čl. 5 st. 4", "čl. 7 st. 1"],
                 "54/20 inserts čl. 5 st. 2 to 4; in čl. 5 st. 1 it deletes tač. p, moves tač. q to v to p to u and writes 'garanta' for "
                 "'žiranta' in the old tač. q; in čl. 7 st. 1 it cuts tač. b and inserts tač. c. The rest of both paragraphs keeps the act's "
                 "dates.")],
        notes=["Not an official consolidated text: the Odluka o izmjenama i dopunama … (U.O.-47-02/20 of 29 July 2020; Službene novine "
               "Federacije BiH 54/20), in force on the eighth day after publication, applied here (amend.py).",
               "Čl. 5 prints its one paragraph without a number; 54/20 cites it as 'stav (1)' and adds st. (2) to (4), so the '(1)' is put "
               "before it here. 54/20 čl. 2 quotes the sentences it deletes with 'domačinstva' where the decision prints 'domaćinstva', "
               "read as the same words; its new tač. c is quoted without a closing quotation mark.",
               "Čl. 4 st. 1 refers to the Agency's decision on minimum standards against money laundering in microcredit organisations "
               "(48/12), since replaced by the decision 79/24 (corpus/fbih/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-"
               "teroristickih-aktivnosti).",
               "Kept as printed: 'odgovarajucih', 'otpate' (čl. 2, 3), 'potvđuje', 'potvrdjuje' (čl. 5), 'podrazumjievaju', 'MKO je dužan' "
               "(čl. 7), 'Zakonu o radu' (čl. 7 st. 2), 'ugovora kreditni odnos' (čl. 8 st. 3 and 4)."]),
    "tariff": decision(
        "odluka-o-tarifi-naknada-za-mikrokreditne-organizacije", "Odluka o tarifi naknada za mikrokreditne organizacije",
        OLD + "odluka_o_tarifi_naknada_za_mko_-_uo_30_05_18_bos.pdf",
        "odluka-o-tarifi-naknada-za-mikrokreditne-organizacijebrsluzbene-novine-federacije-bih", "46/18", "30 May 2018", "U.O.-21-07/18",
        "", drop=[("ODLUKU", "Član 1.")], layout={"preamble_start": "Na osnovu", "allow_irregular": True}, glue=["MKO) plaća*"], numbered_twice=["čl. 4"],
        fix=tariff_fix, basis_text="Zakon o Agenciji za bankarstvo FBiH 75/17 čl. 45",
        amendments=[{"act": "69/19", "title": "Odluka o izmjenama i dopuni Odluke o tarifi naknada za mikrokreditne organizacije",
                     "file": "69-19.pdf", "url": NEW + "5_izmjena_odluke_o_tarifi_naknada_za_mko_bos_11_09_19_1HK.pdf"},
                    {"act": "86/20", "title": "Odluka o izmjeni Odluke o tarifi naknada za mikrokreditne organizacije",
                     "file": "86-20.pdf", "url": NEW + "4_izmjena_i_dopuna_odluke_o_tarifi_naknada_za_mko_bos_19_11_20_Lle.pdf"}],
        groups=[("69/19", ["čl. 4 st. 1"], "69/19 replaces tač. b) 5) and tač. c) 1) and adds tač. b) 8); the rest of the paragraph keeps the "
                 "act's dates, but for tač. a) 2), changed by 86/20."),
                ("86/20", ["čl. 4 st. 1"], "86/20 replaces tač. a) 2) only; the rest of the paragraph keeps its dates.")],
        notes=["Not an official consolidated text: 69/19 (U.O.-36-5/19 of 11 September 2019) and 86/20 (U.O.-51-05/20 of 19 November 2020), "
               "each in force on the eighth day after publication, applied here (amend.py).",
               "Kept as printed: the sub-items '1)', '2)' of čl. 4 st. 1 are called 'alineja' or 'alinea'; 'koje se uplaćuje' (69/19, tač. "
               "c) 1))."]),
    "supervision": decision(
        "odluka-o-nadzoru-mikrokreditnih-organizacija-i-postupcima-agencije-za-bankarstvo-federacije-bosne-i-hercegovine",
        "Odluka o nadzoru mikrokreditnih organizacija i postupcima Agencije za bankarstvo Federacije Bosne i Hercegovine",
        OLD + "1_odluka_o_nadzoru_mko_i_postupcima_agencije_-_26_12_18_bos.pdf",
        "odluka-o-nadzoru-mikrokreditnih-organizacija-i-postupcima-agencije-za-bankarstvo-fbih-brsluzbene-novine-fbih-br-10318",
        "103/18", "17 December 2018", "U.O.-28-04/18", "čl. 21", glue=["MKO."],
        split_titles=["Oduzimanje dozvole za rad", "Izricanje novčane kazne", "Stupanje na snagu"],
        amendments=[{"act": "98/23", "title": "Odluka o izmjenama i dopunama Odluke o nadzoru mikrokreditnih organizacija i postupcima "
                     "Agencije za bankarstvo Federacije Bosne i Hercegovine", "file": "98-23.pdf",
                     "url": NEW + "mko06_odluka_o_izm_i_dop_odluke_o_nadzoru_mko_15_12_23_za_uo_bos_bMa.pdf"}],
        groups=[("98/23", ["čl. 3 st. 3", "čl. 12 st. 4", "čl. 14 st. 5", "čl. 14a"],
                 "98/23 inserts čl. 14 st. 5 and čl. 14a and changes words of čl. 3 st. 3 and čl. 12 st. 4 (and the title of čl. 14); the "
                 "rest of those paragraphs keeps the act's dates.")],
        notes=["Not an official consolidated text: the Odluka o izmjenama i dopunama … (U.O.-17-06/23 of 15 December 2023; Službene novine "
               "Federacije BiH 98/23), in force on the eighth day after publication, applied here (amend.py).",
               "Kept as printed: the comma closing čl. 2 st. 3 and čl. 14 st. 1; 'može podnijeli žalbu' (čl. 9 st. 5); no full stop after čl. "
               "10 st. 3; 'prema odredbama Odluka o nadzoru poslovanju' (čl. 18 st. 2); words typed with the Cyrillic 'ј' ('obavlјa', "
               "'cilјevi').",
               "Čl. 3 st. 2 names the reporting decision by a title it no longer has (now 30/25, corpus/fbih/odluka-o-izvjestajima-koje-"
               "mikrokreditna-organizacija-dostavlja-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine-nacinu-i-rokovima-"
               "izvjestavanja); čl. 15 the licence decision of 103/18, repealed by 100/25."]),
    "standards": decision(
        "odluka-o-uslovima-i-ostalim-standardima-poslovanja-i-ogranicenjima-u-mikrokreditnoj-organizaciji",
        "Odluka o uslovima i ostalim standardima poslovanja i ograničenjima u mikrokreditnoj organizaciji",
        OLD + "3_odluka_o_uslovima_ogranic_i_stand_poslovanja_mko_-_26_12_18_bos.pdf",
        "odluka-o-uslovima-i-ostalim-standardima-poslovanja-i-ogranicenjima-u-mikrokreditnoj-organizaciji-brsluzbene-novine-fbih-br-10318",
        "103/18", "17 December 2018", "U.O.-28-06/18", "čl. 21", glue=["Agencija).", "Zakona i ciljeva utvrđenih*"],
        layout={"preamble_start": "Na osnovu"},
        notes=["It repealed the Odluka o ostalim općim uslovima za poslovanje mikrokreditne organizacije 27/07 (čl. 14), not ingested.",
               "Kept as printed: 'iz člana 2. stav (1) ove odluke' (čl. 3 st. 5; čl. 2 has no numbered paragraph) and the semicolon closing it; "
               "'naknade … troškove' (čl. 4 st. 1), 'kod određivanje' (čl. 4 st. 2); čl. 13 st. 2 tač. a, which cites the standards 'iz člana "
               "11.' and has no closing punctuation."]),
    "business-model": decision(
        "odluka-o-ocjeni-odrzivosti-poslovnog-modela-mikrokreditne-organizacije",
        "Odluka o ocjeni održivosti poslovnog modela mikrokreditne organizacije",
        NEW + "odluka_o_ocj_odrz_posl_modela_mko_25_02_25_bos_S35.pdf",
        "odluka-o-ocjeni-odrzivosti-poslovnog-modela-mikrokreditne-organizacije-sluzbene-novine", "16/25", "25 February 2025",
        "U.O.-32-02/25", "", drop=[("ODLUKU", "Član 1.")], glue=["Agencija).", "(1) ili (4) ove odluke*"],
        basis_text="Zakon o Agenciji za bankarstvo FBiH 75/17 čl. 5 st. 1 tač. a, b and h and čl. 19 st. 1 tač. c (it names no article of the "
                   "Zakon o mikrokreditnim organizacijama)",
        replace_lines=[
            {"first": "PEKS Ponder rizika", "last": "<10,00%", "count": 2, "lines": [
                "- PEKS | Ponder rizika", "- <10,00% | 25%", "- 10,01% - 20,00% | 50%", "- 20,01% - 30,00% | 100%",
                "- 30,01% - 40,00% | 150%", "- 40,01% - 50,00% | 200%", "- 50,01% - 100,00% | 300%", "- >100,01% | 500%"],
             "why": "Čl. 3 st. 2: the table of effective interest rates and risk weights, which the text layer runs into one line, was read on a "
                    "pdf.js rendering of page 2; each row is one line, its cells joined by ' | ', the dash before it ours."},
            {"first": "KOPM =", "last": "KOPM - koeficijent", "count": 5, "lines": [
                "- [KOPM = K / ∑OI × 100]", "- gdje je:", "- KOPM - koeficijent održivosti poslovnog modela,",
                "- K - ukupni kapital MKO na izvještajni datum,", "- ∑OI - ukupna održiva izloženost."],
             "why": "Čl. 3 st. 4: the formula, printed as a fraction (K over ∑OI, times 100), was read on the same rendering and is written on "
                    "one line in square brackets (ours), the key of its symbols one symbol to a line, the dash before each line ours."}],
        applies=("2025-06-30", "a primjenjuje se počev od izvještavanja sa finansijskim datumom 30.06.2025. godine"),
        notes=["Kept as printed: the bands of čl. 3 st. 2 leave 10,00% and the values just above each bound (10,005%) and exactly 100,01% "
               "without a weight ('<10,00%', '10,01% - 20,00%', …, '>100,01%')."]),
    "reports": decision(
        "odluka-o-izvjestajima-koje-mikrokreditna-organizacija-dostavlja-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine-nacinu-i-"
        "rokovima-izvjestavanja",
        "Odluka o izvještajima koje mikrokreditna organizacija dostavlja Agenciji za bankarstvo Federacije Bosne i Hercegovine, načinu i "
        "rokovima izvještavanja",
        NEW + "1_odluka_o_izvjestajima_mko_15_04_25_final_bos_iZH.pdf",
        "odluka-o-izvjestajima-koje-mikrokreditna-organizacija-dostavlja-agenciji-federacije-bosne-i-hercegovine-nacinu-i-rokovima-"
        "izvjestavanja-sluzbene-novine-federacije-bih", "30/25", "15 April 2025", "U.O.-33-03/25", "čl. 19",
        drop=[("ODLUKU", "Član 1.")], glue=["Agencija) izvještaje*"],
        applies=("2025-06-30", "a primjenjuje se počev od izvještavanja sa finansijskim datumom 30.06.2025. godine"),
        notes=["It repealed the reporting decision 87/19, 85/23 from the start of its application (čl. 7). The forms are part of the director's "
               "Uputstvo 01-3770/25 of 26 June 2025 (čl. 5), not ingested.",
               "Kept as printed: the list of čl. 2 st. 1 has no 'q)' (p, r, s, t, u)."]),
    "licence": decision(
        "odluka-o-uslovima-i-postupku-izdavanja-odbijanja-izdavanja-i-oduzimanja-dozvole-za-rad-mikrokreditne-organizacije-za-"
        "obavljanje-poslova-davanja-mikrokredita",
        "Odluka o uslovima i postupku izdavanja, odbijanja izdavanja i oduzimanja dozvole za rad mikrokreditne organizacije za obavljanje "
        "poslova davanja mikrokredita",
        NEW + "4_odluka_o_usl_i_post_za_izd_dozvole_mko_23_12_25_za_uo_bos_94k.pdf",
        "odluka-o-uslovima-i-postupku-izdavanja-odbijanja-izdavanja-i-oduzimanja-dozvole-za-rad-mikrokreditne-organizacije-za-obavljanje-"
        "poslova-davanja-mikrokredita", "100/25", "23 December 2025", "U.O.-42-02/25", "čl. 5 st. 3 and 22",
        glue=["Agencija).", "MKF."],
        split_titles=["Zahtjev za izdavanje dozvole za rad MKO", "Obavezni elementi statuta",
                      "Dostava Agenciji ovjerene fotokopije o upisu u nadležni registar", "Oduzimanje dozvole za rad MKO"],
        notes=["It repealed the licence decision 103/18 and the decision 27/07, 31/18 on the licence of a foundation created by a change of form "
               "(čl. 13), not ingested.", FORM,
               "Kept as printed: 'iz člana 5. stav (1) tačka …' (čl. 6, 7 and 9; čl. 5 has one unnumbered paragraph), 'alineje' for the "
               "sub-items '1)', '2)', … of its tač. g and h."]),
    "consents": decision(
        "odluka-o-uslovima-i-postupku-izdavanja-odbijanja-izdavanja-i-oduzimanja-dozvola-i-saglasnosti-mikrokreditnoj-organizaciji",
        "Odluka o uslovima i postupku izdavanja, odbijanja izdavanja i oduzimanja dozvola i saglasnosti mikrokreditnoj organizaciji",
        NEW + "5_odluka_o_izd_i_odb_izd_i_oduz_dozvola_i_sagl_mko_23_12_25_za_uo_bos_mha.pdf",
        "odluka-o-uslovima-i-postupku-izdavanja-odbijanja-izdavanja-i-oduzimanja-dozvola-i-saglasnosti-mikrokreditnoj-organizaciji-"
        "sluzbene-novine-federacije-bih-broj", "100/25", "23 December 2025", "U.O.-42-03/25", "čl. 8, 10 st. 3 and 5, 18, 30 and 43",
        glue=["Agencija) definiše*", "MKD.", "MKO.", "- VII stepen stručne*", "h) stav (2) ovog člana*"],
        joins_division=[
            "II. IZDAVANJE PRETHODNE SAGLASNOSTI ZA STICANJE ILI POVEĆANJE",
            "II. IZDAVANJE PRETHODNE SAGLASNOSTI ZA STICANJE ILI POVEĆANJE VLASNIČKOG INTERESA U MKD I DOZVOLE ZA RAD MKD NASTALOM",
            "III. IZDAVANJE PRETHODNE SAGLASNOSTI ZA IMENOVANJE ORGANA",
            "IV. IZDAVANJE PRETHODNE SAGLASNOSTI ZA OSNIVANJE",
            "IV. IZDAVANJE PRETHODNE SAGLASNOSTI ZA OSNIVANJE ORGANIZACIONOG DIJELA MKO SA SJEDIŠTEM U FBiH, DOZVOLE ZA",
            "IV. IZDAVANJE PRETHODNE SAGLASNOSTI ZA OSNIVANJE ORGANIZACIONOG DIJELA MKO SA SJEDIŠTEM U FBiH, DOZVOLE ZA OSNIVANJE "
            "ORGANIZACIONOG DIJELA MKO SA SJEDIŠTEM U REPUBLICI",
            "IV. IZDAVANJE PRETHODNE SAGLASNOSTI ZA OSNIVANJE ORGANIZACIONOG DIJELA MKO SA SJEDIŠTEM U FBiH, DOZVOLE ZA OSNIVANJE "
            "ORGANIZACIONOG DIJELA MKO SA SJEDIŠTEM U REPUBLICI SRPSKOJ I DISTRIKTU BRČKO U FBiH I PROMJENE ORGANIZACIONIH",
            "V. IZDAVANJE PRETHODNE SAGLASNOSTI NA STATUT ODNOSNO IZMJENE",
            "VII. IZDAVANJE PRETHODNE SAGLASNOSTI ZA IMENOVANJE DRUŠTVA ZA"],
        split_titles=[
            "Zahtjev za izdavanje dozvole za rad MKD za obavljanje poslova davanja mikrokredita ulaganjem i prijenosom imovine MKF",
            "Zahtjev za izdavanje prethodne saglasnosti za sticanje vlasničkih udjela domaćeg ili stranog pravnog lica koje zajedno s MKF "
            "osniva novo MKD",
            "Dostava Agenciji ovjerene fotokopije upisa/izvoda kod nadležnih organa",
            "Odbijanje zahtjeva za izdavanje saglasnosti licu za obavljanje funkcije organa upravljanja i rukovođenja MKO",
            "Odbijanje zahtjeva za izdavanje prethodne saglasnosti ili dozvole za osnivanje organizacionog dijela MKO"],
        notes=[FORM,
               "Kept as printed: the list of čl. 19 has two items 'b)'; 'iz člana 5. stav (1) tačka …' (čl. 9 and 10; čl. 5 has one unnumbered "
               "paragraph); 'utvrđuju su' (čl. 1 st. 2), 'prethodne saglasnost' (čl. 1 st. 1), 'slijedeću', 'alineje. 3)' (čl. 5), "
               "'Distrikzu Brčko' (čl. 28), 'MKF koje postaje' (čl. 31 st. 2 tač. h), 'obavlјanja' with the Cyrillic 'ј' (čl. 20 st. 2)."]),
    "donations": decision(
        "odluka-o-postupanju-i-upotrebi-doniranih-sredstava-i-kriterijima-za-raspored-doniranog-kapitala-za-kreditni-fond-i-ostatka-"
        "imovine-mikrokreditne-fondacije",
        "Odluka o postupanju i upotrebi doniranih sredstava i kriterijima za raspored doniranog kapitala za kreditni fond i ostatka imovine "
        "mikrokreditne fondacije",
        NEW + "b_odluka_o_postupanju_i_upotrebi_doniranih_sredstava_i_kriterijima_za_raspored_doniranog_kapitala_za_kreditni_fond_i_ostatka_"
        "imovine_CN3.pdf",
        "odluka-o-postupanju-i-upotrebi-doniranih-sredstava-i-kriterijima-za-raspored-doniranog-kapitala-za-kreditni-fond-i-ostatka-"
        "imovine-mikrokreditne", "96/26", "1 December 2026", "U.O.-52-08/26", "čl. 21 and 46 st. 5 (as amended by 59/26)",
        drop=[("ODLUKU", "Član 1.")], glue=["MKF"],
        notes=["The act list of 96/26 prints its title twice.",
               "Kept as printed: no full stop after čl. 5; 'u skladu važećim' (čl. 6 st. 2); 'prenos' beside 'prijenos' in the earlier "
               "decisions."]),
}


def known(words: str, article: str, issue: str, applies: tuple | None = None) -> dict:
    """Entry into force, reckoned (eighth day) or read (the next day) from the publication, and application."""
    eighth = "osmog dana" in words
    date = (dt.date.fromisoformat(DATES[issue]) + dt.timedelta(days=8 if eighth else 1)).isoformat()
    force = {"date": date, "evidence": "reckoned" if eighth else "text", **({"rule": "published_plus_8"} if eighth else {}),
             "article": article, "words": words}
    if not eighth:
        force["note"] = f"the day after the publication of {issue} ({DATES[issue]})"
    if applies:
        return {"in_force": force, "applies_from": {"date": applies[0], "evidence": "text", "article": article, "words": applies[1]}}
    return {"in_force": force, "applies_from": {
        "date": date, "evidence": "reckoned", "rule": "from_in_force", "article": article, "words": words,
        "note": "the act names no other day of application: applied from its entry into force"}}


def finish(act: dict) -> None:
    """Writes `validity` into meta.json and the amending acts' final articles to amending_acts.jsonl."""
    base = procurement.folder(act)
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    last = json.loads((base / "articles.jsonl").read_text(encoding="utf8").splitlines()[-1])
    words = IN_FORCE.search("\n".join(last["paragraphs"])).group(0)
    validity = known(words, last["article"], act["first"], act.get("applies"))
    amended = " and ".join(a["act"] for a in act["amendments"])
    validity["ends"] = {"unrepealed": LISTS + f" list no act repealing it{' (amended by ' + amended + ')' if amended else ''}."}
    lines = []
    for issue, provisions, note in act.get("groups", []):
        amendment = next(a for a in act["amendments"] if a["act"] == issue)
        text = labour_bylaws.text_lines(act, (base / "raw" / amendment["file"]).read_bytes())
        at = max(i for i, line in enumerate(text) if re.fullmatch(r"Član \d+\.", line))
        final = IN_FORCE.search(text[at + 1]).group(0)
        article = "čl. " + re.search(r"\d+", text[at]).group(0)
        number = next(line for line in text if line.startswith("Broj: U.O.")).split()[1]
        lines.append({"act": issue, "title": amendment["title"], "number": number, "article": article, "paragraphs": [text[at + 1]],
                      "source": f"the Agency's PDF, text layer ({amendment['url']})", "issue": ISSUE})
        validity.setdefault("provisions", []).append({
            "provisions": provisions, "by": issue, "published": {"issue": issue, "date": DATES[issue], "source": TOC},
            **known(final, article, issue), "note": note})
    if lines:
        (base / "amending_acts.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf8")
    validity["issue"] = ISSUE
    meta["validity"] = validity
    if act.get("paragraphs_by_position"):
        meta["paragraphs_by_position"] = True
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    first = act["first"]
    act["published"] = {"issue": first, "date": DATES[first], "source": TOC}
    amended = " and ".join(a["act"] for a in act["amendments"])
    published = dt.date.fromisoformat(DATES[first])
    basis = act.get("basis_text") or f"Zakon o mikrokreditnim organizacijama 59/06 {act['basis']}"
    act["notes"] = [
        f"Adopted by the Upravni odbor of the Agency on {act['day']} (broj {act['number']}) under {basis}; Službene novine Federacije BiH "
        f"{first} ({published.day}. {published.month}. {published.year}).", SOURCE] + act["notes"] + [
        "Amendments: " + LISTS + (f" list {amended} as the only amendments" if amended else " list no act amending or repealing it")
        + "; the Agency's page lists the same."]
    procurement.build_act(act, offline)
    finish(act)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in ACTS:
        if args.only in (None, key):
            build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
