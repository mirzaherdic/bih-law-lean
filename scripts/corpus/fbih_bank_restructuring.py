#!/usr/bin/env python3
"""Ingests the FBiH Banking Agency's bylaws on the restructuring of banks (Tier 2, banking; MH-3139).

  python3 scripts/corpus/fbih_bank_restructuring.py [--offline] [--only KEY]

  resolvability   Odluka o procjeni mogućnosti restrukturiranja banke i bankarske grupe (26/18)
  reorganisation  Odluka o planovima reorganizacije poslovanja banke (26/18), with 35/25 applied
  valuation       Odluka o uslovima i načinu vršenja nezavisne procjene vrijednosti imovine i obaveza banke … (26/18)
  sale            Odluka o prodaji dionica, imovine, prava i obaveza banke u restrukturiranju (26/18)
  asset-company   Odluka o osnivanju, uslovima i načinu davanja saglasnosti društvu za upravljanje imovinom (26/18)
  write-down      Odluka o postupku i načinu vršenja otpisa ili konverzije instrumenata kapitala i obaveza banke (26/18)
  bridge-bank     Odluka o osnivanju banke za posebne namjene (26/18)
  safeguards      Odluka o vrsti ugovora i finansijskih instrumenata na koje se primjenjuju zaštitne mjere … (26/18)
  mrel            Odluka o minimalnim zahtjevima za kapitalom i prihvatljivim obavezama banke (26/18)
  plan-data       Odluka o podacima i informacijama koje se dostavljaju Agenciji … plana restrukturiranja … (44/19), with
                  61/21 applied (the Ispravka 48/19 changes no article)
  supervision     Odluka o uslovima i načinu provođenja nadzora i nalaganja mjera … restrukturiranja banaka (54/20), with
                  61/21 applied
  mrel-method     Metodologija … za određivanje minimalnog zahtjeva za kapitalom i prihvatljivim obavezama banke (26/22):
                  numbered chapters, each kept as an article, its points as paragraphs

Texts: the Agency's PDFs (fba.ba, 'Podzakonski akti - Restrukturiranje banaka'), as adopted by its Upravni odbor, with a
text layer; not the gazette pages. The hooks are those of banking_bylaws.py (agency_read, agency_fix), the build is
procurement.build_act; `validity` (corpus/README.md, "Validity dates") is written here from the act's final article.
Sources and what was left out: corpus/sources/fbih--bank-restructuring.md.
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

FBA = bb.FBA
OLD = FBA + "/images/banke_podzakonski_2/"   # the Agency's pages link "www.fba.ba./images/…", a host its certificate does not name
NEW = FBA + "/upload/docs/"
TOC = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-3139)"
DATES = {   # gazette number → date of the issue, from the act lists
    "26/18": "2018-04-06", "44/19": "2019-06-26", "54/20": "2020-08-07", "61/21": "2021-08-04", "26/22": "2022-04-06",
    "35/25": "2025-05-14",
}

SOURCE = ("Text: the Agency's PDF of the {} as adopted by its Upravni odbor (fba.ba, 'Podzakonski akti - Restrukturiranje "
          "banaka'; text layer, Bosnian), not the gazette page: Službene novine Federacije BiH has no free act text. Not "
          "compared with the gazette.")
LISTS = ("the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py --gazette fbih, patterns RESTRUKTURIRANJ, REORGANIZACIJE "
         "POSLOVANJA, PRIHVATLJIVIM OBAVEZ, POSEBNE NAMJENE, UPRAVLJANJE IMOVINOM, ZASTITNE MJERE, KONVERZIJ and AGENCIJ\\w* ZA "
         "BANKARSTVO, read 2027-01-01, MH-3139; issues 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and were not "
         "conclusive)")
IN_FORCE = re.compile(r"Ova (?:odluka|Odluka|Metodologija) stupa na snagu osmog dana od dana objav\w+ u [^\n]*?BiH[“”\"]\.")


# The boxes of each formula as the text layer gives them, the point they stand before, and the formula.
FORMULAS = [
    (["Iznos za pokriće gubitka gggugubitkagubitka zahtjev", "Stup I Stup II", "= +", "RWA x"], "3.5. ",
     "[Iznos za pokriće gubitka = RWA x (Stup I + Stup II)]"),
    (["Ukupan iznos izloženosti riziku minus Iznos za pokriće gubitka (max. 8% ukupne neto aktive)", "Stup I", "50% Stup II",
      "Kombinovani zaštitni sloj", "Iznos za dokapitalizaciju = x + +"], "5.6 ",
     "[Iznos za dokapitalizaciju = Ukupan iznos izloženosti riziku minus Iznos za pokriće gubitka (max. 8% ukupne neto aktive) x "
     "(Stup I + 50% Stup II + Kombinovani zaštitni sloj)]"),
    (["MREL zahtjev Iznos za pokriće gubitka Iznos za dokapitalizaciju", "= +"], "7.2. ",
     "[MREL zahtjev = Iznos za pokriće gubitka + Iznos za dokapitalizaciju]"),
]


def methodology_read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The methodology's lines, each numbered chapter title turned into 'Član N.' and its title."""
    lines, notes = bb.agency_read(act, offline)
    for stray, point, formula in FORMULAS:
        at = [i for i in range(len(lines)) if lines[i:i + len(stray)] == stray]
        to = [i for i, line in enumerate(lines) if line.startswith(point)]
        if len(at) != 1 or len(to) != 1:
            raise SystemExit(f"{act['slug']}: formula {stray[0]!r} found {len(at)} times, {point!r} {len(to)} times")
        lines[at[0]:at[0] + len(stray)] = []
        to = next(i for i, line in enumerate(lines) if line.startswith(point))
        lines.insert(to, formula)
    notes.append("Points 3.4, 5.5 and 7.1 each end with a formula drawn in boxes, whose words the text layer scatters over other points; "
                 "read on pdf.js renderings of pages 3, 4 and 5 and written in square brackets (ours) as the last line of the point.")
    out = []
    for line in lines:
        m = re.fullmatch(r"(\d{1,2})\. ([^.]+)", line)
        out += [f"Član {m.group(1)}.", m.group(2)] if m else [line]
    return out, notes


def methodology_fix(act: dict, articles: list[dict]) -> list[str]:
    """One paragraph per numbered point ('4.3.1. …'), its items '(i)' and formula on lines of their own."""
    for a in articles[1:]:
        number = a["article"].removeprefix("čl. ")
        points: list[str] = []
        for line in "\n".join(a["paragraphs"]).split("\n"):
            if re.match(rf"{number}\.\d+(\.\d+)?\.? ", line):
                points.append(line)
            elif line.startswith(("(i", "[")):
                points[-1] += "\n" + line
            else:
                points[-1] += " " + line
        labels = [[int(n) for n in re.match(r"[\d.]+", p).group(0).strip(".").split(".")] for p in points]
        if labels != sorted(labels):
            raise SystemExit(f"{act['slug']}: {a['article']}: points out of order: {labels}")
        a["paragraphs"] = points
    return ["The act has no articles: its eleven numbered chapters ('1. Opće odredbe' …) are the entries 'čl. 1' to 'čl. 11', the "
            "chapter's title as 'heading', and each numbered point ('3.4.', also '4.3.1.') is one entry of 'paragraphs'. The act "
            "cites them as 'tačka 3.3.' and 'tač. 3., 4. i 5. ove Metodologije'; cite 'čl. 3 st. 4' as its point 3.4. In chapter 4 "
            "the points 4.3.1 and 4.3.2 are the paragraphs 4 and 5, and 4.4 is the paragraph 6."]


def decision(key: str, slug: str, title: str, pdf: str, page: str, number: str, basis: str, **more) -> dict:
    """An act of 26/18: one decision of 29 March 2018, in force on the eighth day after publication."""
    act = {
        "jurisdiction": "fbih", "rank": "bylaw", "slug": slug, "title": title,
        "gazette": "Službene novine Federacije BiH 26/18", "url": OLD + pdf,
        "first": "26/18", "day": "29 March 2018", "number": number, "basis": basis,
        "read": bb.agency_read, "fix": bb.agency_fix, "join_lower": True, "join_preamble": True,
        "start": "Na osnovu", "end": "Broj: U.O.", "drop": [("ODLUKU", "I. OPŠTE ODREDBE")],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "amendments": [], "also": [FBA + "/bs/" + page], "kind": "decision", "notes": [],
    }
    act.update(more)
    return act


ACTS = {
    "resolvability": decision(
        "resolvability", "odluka-o-procjeni-mogucnosti-restrukturiranja-banke-i-bankarske-grupe",
        "Odluka o procjeni mogućnosti restrukturiranja banke i bankarske grupe",
        "1__03_odluka_o_procjeni_mogucnosti_restrukturiranja_-_29_03_18_bos.pdf",
        "odluka-o-procjeni-mogucnosti-restrukturiranja-banke-i-bankarske-grupe-brsluzbene", "U.O.-18-03/18",
        "čl. 184 st. 5 and 248", append_lines=["8. do 13. ove odluke"],
        notes=["Kept as printed: the double full stop at the end of čl. 6 st. 1 ('stečaja..'), 'su te garancije osigurne' (čl. 10 tač. "
               "a) 1)), 'adekvatni (stabilan)' (the same item), 'restrukruriranja' (čl. 7 st. 1), 'kojim je Agencija' (čl. 2), and the "
               "semicolon closing čl. 3 st. 1 tač. c."]),
    "reorganisation": decision(
        "reorganisation", "odluka-o-planovima-reorganizacije-poslovanja-banke",
        "Odluka o planovima reorganizacije poslovanja banke",
        "2__04_odluka_o_planovima_reorganizacije_poslovanja___29_03_18_bos.pdf",
        "odluka-o-planovima-reorganizacije-poslovanja-banke-brsluzbene-novine-federacije-bih", "U.O.-18-04/18",
        "čl. 209 st. 13 and 248",
        joins_division=["II. SADRŽAJ PLANA REORGANIZACIJE POSLOVANJA I IZVJEŠTAJA O",
                        "III. MINIMALNI KRITERIJI ZA PROCJENU PLANA REORGANIZACIJE"],
        split_titles=["Sadržaj plana reorganizacije", "Koordinacija između Agencije i drugih tijela"],
        append_lines=["Agencija).", "Zakona."],
        gazette="Službene novine Federacije BiH 26/18, 35/25",
        amendments=[{"act": "35/25", "title": "Odluka o izmjeni Odluke o planovima reorganizacije poslovanja banke",
                     "file": "35-25.pdf", "url": NEW + "6_odluka_o_izmjeni_odluke_o_planovima_reorg_banke_za_uo_bos_ftW.pdf"}],
        also=[FBA + "/bs/odluka-o-planovima-reorganizacije-poslovanja-banke-brsluzbene-novine-federacije-bih",
              FBA + "/bs/odluka-o-izmjeni-odluke-o-planovima-reorganizacije-poslovanja-banke-sluzbene-1",
              NEW + "odluka_o_planovima_reorg_poslovanja_banke_nesl_pr_tekst_final_2lD.pdf"],
        groups=[("35/25", ["čl. 3 st. 1"], "35/25 changes the words of tač. b only ('posebni upravnik' to 'imenovano lice ili lica'); "
                 "the rest of the paragraph keeps the act's dates.")],
        notes=["Not an official consolidated text: the Odluka o izmjeni … (U.O.-34-06/25 of 6 May 2025; Službene novine Federacije BiH "
               "35/25), in force on the eighth day after publication, applied here (amend.py). The Agency also posts a consolidation it "
               "marks 'Neslužbeno prečišćeni tekst' (26/18, 35/25): letter by letter it agrees with the text built here in every article.",
               "Kept as printed: 'Ovim odlukom' (čl. 1), 'odredbama Zakonom o bankama' (čl. 3 st. 2), and the unnumbered sentence 'Planom "
               "reorganizacije poslovanja se minimalno utvrđuju:' after čl. 6 st. 1, whose list a) to e) follows."]),
    "valuation": decision(
        "valuation", "odluka-o-uslovima-i-nacinu-vrsenja-nezavisne-procjene-vrijednosti-imovine-i-obaveza-banke-prije-i-u-toku-"
        "postupka-restrukturiranja-banke",
        "Odluka o uslovima i načinu vršenja nezavisne procjene vrijednosti imovine i obaveza banke prije i u toku postupka "
        "restrukturiranja banke",
        "3__05__odluka_o_neovisnim_procjeniteljima_i_neovisnoj_procjeni_29_03_18_bos.pdf",
        "odluka-o-uslovima-i-nacinu-vrsenja-nezavisne-procjene-vrijednosti-imovine", "U.O.-18-05/18",
        "čl. 189, 212 st. 4 and 248",
        joins_division=["III. NEZAVISNA PROCJENA VRIJEDNOSTI PRIJE POKRETANJA POSTUPKA",
                        "A. NEZAVISNA PROCJENA VRIJEDNOSTI RADI OBEZBJEĐIVANJA PODATAKA I",
                        "A. NEZAVISNA PROCJENA VRIJEDNOSTI RADI OBEZBJEĐIVANJA PODATAKA I INFORMACIJA O ISPUNJENOSTI USLOVA ZA "
                        "OTPIS ILI KONVERZIJU",
                        "B. NEZAVISNA PROCJENA VRIJEDNOSTI RADI PRUŽANJA PODATAKA I",
                        "B. NEZAVISNA PROCJENA VRIJEDNOSTI RADI PRUŽANJA PODATAKA I INFORMACIJA O MJERAMA KOJE TREBA PODUZETI U "
                        "VEZI SA OTPISOM I",
                        "B. NEZAVISNA PROCJENA VRIJEDNOSTI RADI PRUŽANJA PODATAKA I INFORMACIJA O MJERAMA KOJE TREBA PODUZETI U "
                        "VEZI SA OTPISOM I KONVERZIJOM INSTRUMENATA KAPITALA, ODNOSNO",
                        "IV. NEZAVISNA PROCJENA VRIJEDNOSTI NAKON POKRETANJA POSTUPKA"],
        append_lines=["(3) ovog člana."],
        notes=["Kept as printed: 'nezavisni procjenjivač' beside 'nezavisni procjenitelj' (čl. 11, 14 st. 2, 21 st. 2), 'neazavisnosti' "
               "(čl. 5 st. 7), 'bankarske grupu' (čl. 3 and 4), 'zakonske propise za provođenje stečajnog postupaka' (čl. 22 st. 3 tač. "
               "a), the semicolon closing čl. 5 st. 4, and the missing full stop after čl. 5 st. 8."]),
    "sale": decision(
        "sale", "odluka-o-prodaji-dionica-imovine-prava-i-obaveza-banke-u-restrukturiranju",
        "Odluka o prodaji dionica, imovine, prava i obaveza banke u restrukturiranju",
        "4_06_odluka_o_prodaji_dionica_imovine_prava_i_obveza_banke_u_restr_29_03_18_bos.pdf",
        "odluka-o-prodaji-dionica-imovine-prava-i-obaveza-banke-u", "U.O.-18-06/18", "čl. 198 st. 16 and 248",
        notes=["Kept as printed: 'mjere restrukturiranja mjera sanacije' (čl. 3 st. 1 tač. a), 'sljedećeg najboljeg rangiranog podnositelja' "
               "(čl. 19 st. 3), and 'iz članka 18.' (čl. 19 st. 1).",
               "Čl. 5 st. 2 and čl. 9 count the 'neposredna pogodba' (direct negotiation) among the forms of public advertising; part III "
               "has a sale with no public advertising at all (čl. 24 and 25)."]),
    "asset-company": decision(
        "asset-company", "odluka-o-osnivanju-uslovima-i-nacinu-davanja-saglasnosti-drustvu-za-upravljanje-imovinom",
        "Odluka o osnivanju, uslovima i načinu davanja saglasnosti društvu za upravljanje imovinom",
        "6_08_odluka_o_osnivanju_drustva_za_upravljanje_imovinom_29_03_18_bos.pdf",
        "odluka-o-osnivanju-uslovima-i-nacinu-davanja-saglasnosti-drustvu-za", "U.O.-18-08/18", "čl. 202 st. 14 and 248",
        notes=["Kept as printed: 'propisu se' (čl. 1), 'ostvarivanju ciljeva' (čl. 3 st. 2), 'u postupku restrukturiranju' (čl. 9 st. 2 "
               "tač. c), the comma closing čl. 9 st. 3, and 'UPRAVLJENJE' in the titles of parts III and IV."]),
    "write-down": decision(
        "write-down", "odluka-o-postupku-i-nacinu-vrsenja-otpisa-ili-konverzije-instrumenata-kapitala-i-obaveza-banke",
        "Odluka o postupku i načinu vršenja otpisa ili konverzije instrumenata kapitala i obaveza banke",
        "7_09_odluka_o_otpisu_ili__konverzija_instrumenata_kapitala__29_03_18_bos.pdf",
        "odluka-o-postupku-i-nacinu-vrsenja-otpisa-ili-konverzije-instrumenata", "U.O.-18-09/18", "čl. 187 st. 8, 204 st. 9 and 248",
        append_lines=["a) ovoga stava manje", "a) i b) ovoga stavka manje", "Zakona."],
        notes=["Kept as printed: 'U smislu člana (1) ove odluke' (čl. 4 st. 3, where stav (1) of the article seems meant), 'iznosa iz 13. "
               "stava (2)' without 'člana' (čl. 11 st. 1 tač. c), 'odredbama ovog zakona' in a decision (čl. 11 st. 3), 'za pozajmljivanje "
               "drugim aranžmana' (čl. 16 st. 1 tač. g), 'smanjene vrijednosti' (čl. 5 st. 2), the forms 'unutarnjeg' beside 'unutrašnjeg' "
               "and 'stavka' beside 'stava', and the semicolons closing čl. 5 st. 2 and čl. 8 st. 2.",
               "Čl. 15 st. 1 speaks of the exclusion of eligible liabilities 'iz člana 8.'; the exclusion the Agency decides on is "
               "regulated in čl. 9. Kept as printed."]),
    "bridge-bank": decision(
        "bridge-bank", "odluka-o-osnivanju-banke-za-posebne-namjene", "Odluka o osnivanju banke za posebne namjene",
        "8__10_odluka_o_osnivanju_banke_za_posebne_namjene__29_03_18_bos.pdf",
        "odluka-o-osnivanju-banke-za-posebne-namjene-brsluzbene-novine-federacije", "U.O.-18-10/18", "čl. 200 st. 17 and 18 and 248",
        append_lines=["Zakona i odredbama"],
        notes=["Kept as printed: the list of čl. 7 goes from p) to a second 'n)' and 'o)'; 'čl. 5., 6., i 7.' (čl. 8 st. 1); 'Agencije na "
               "zahtjev osnivača' (čl. 8 st. 4); 'dužna je Agenciji dostavi' (čl. 11 st. 9); 'prijenosi imovine' (čl. 6 and 7); the "
               "comma closing čl. 9 st. 3 and the semicolon closing čl. 16 st. 1.",
               "The decision uses 'Agencija' without introducing it: the Agencija za bankarstvo Federacije Bosne i Hercegovine."]),
    "safeguards": decision(
        "safeguards", "odluka-o-vrsti-ugovora-i-finansijskih-instrumenata-na-koje-se-primjenjuju-zastitne-mjere-za-druge-ugovorne-strane",
        "Odluka o vrsti ugovora i finansijskih instrumenata na koje se primjenjuju zaštitne mjere za druge ugovorne strane",
        "9_11__odluka_o_vrsti__ugovora_na_koje_se_primjenjuju_zastitne_mjere_29_03_18_bos.pdf",
        "odluka-o-vrsti-ugovora-i-finansijskih-instrumenata-na-koje-se", "U.O.-18-11/18", "čl. 213 st. 10 and 248",
        split_before=["1.2. i/ili obavlja"],
        notes=["Kept as printed: 'odredbama Zakonom o bankama' (čl. 3 st. 2), and the end of 'plaćanja … ovise od naplate' (čl. 3 st. 1 "
               "tač. c) 1))."]),
    "mrel": decision(
        "mrel", "odluka-o-minimalnim-zahtjevima-za-kapitalom-i-prihvatljivim-obavezama-banke",
        "Odluka o minimalnim zahtjevima za kapitalom i prihvatljivim obavezama banke",
        "10_12__odluka_o_minimalnim_zahtjevima_za_kapitalom_29_03_18_bos.pdf",
        "odluka-o-minimalnim-zahtjevima-za-kapitalom-i-prihvatljivim-obavezama-banke", "U.O.-18-12/18", "čl. 205 st. 4 and 248",
        drop=[("O D L U K U", "Član 1.")],
        notes=["Words typed with the Cyrillic 'ј' after 'l' ('prihvatlјive', 'uklјučuju', 'slјedeće') are kept as in the PDF: search for "
               "both spellings.",
               "The Agency's Metodologija 26/22 (corpus/fbih/metodologija-agencije-za-bankarstvo-federacije-bosne-i-hercegovine-za-"
               "odredjivanje-minimalnog-zahtjeva-za-kapitalom-i-prihvatljivim-obavezama-banke) works out how the requirement is set."]),
    "plan-data": decision(
        "plan-data", "odluka-o-podacima-i-informacijama-koje-se-dostavljaju-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine-za-"
        "potrebe-izrade-i-azuriranja-plana-restrukturiranja-banke-i-bankarske-grupe",
        "Odluka o podacima i informacijama koje se dostavljaju Agenciji za bankarstvo Federacije Bosne i Hercegovine za potrebe izrade "
        "i ažuriranja plana restrukturiranja banke i bankarske grupe", "", "", "U.O.-34-5/19", "čl. 182 st. 11 and 183 st. 4",
        url=NEW + "odluka_o_podacima_i_informacijama_restrukt_bos_20_06_19_fxr.pdf", first="44/19", day="20 June 2019",
        gazette="Službene novine Federacije BiH 44/19, 48/19, 61/21", drop=[("ODLUKU", "Član 1.")],
        append_lines=["(KF-B).", "- Procjena ključnih funkcija (PKF);", "26/18)."],
        amendments=[{"act": "61/21", "title": "Odluka o izmjeni i dopuni Odluke o podacima i informacijama koje se dostavljaju Agenciji za bankarstvo "
                     "Federacije Bosne i Hercegovine za potrebe izrade i ažuriranja plana restrukturiranja banke i bankarske grupe",
                     "file": "61-21.pdf", "url": NEW + "2_odluka_o_podacima_i_informacijama_izmj_i_dop_uo_29_07_21_bos_o7o.pdf"}],
        also=[NEW + "ispravka_odluke_restruktura_bos_2Du.pdf",
              FBA + "/bs/odluka-o-podacima-i-informacijama-koje-se-dostavljaju-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine-"
                    "za-potrebe-izrade-i-azuriranja",
              FBA + "/bs/odluka-o-izmjeni-i-dopuni-odluke-o-podacima-i-informacijama",
              FBA + "/bs/ispravka-odluke-o-podacima-i-informacijama-koje-se-dostavljaju-agenciji-za-bankarstvo-federacije-bosne-i-"
                    "hercegovine-za-potrebe-izrade-i"],
        groups=[("61/21", ["čl. 2 st. 1", "čl. 2 st. 3", "čl. 3 st. 1", "čl. 3 st. 2"],
                 "61/21 changes only the mark of one form in čl. 2 st. 1 tač. b and st. 3 tač. b; in čl. 3 it inserts st. 1 and 2 and "
                 "renumbers the old ones to st. 3 and 4, which keep the act's dates.")],
        notes=["Not an official consolidated text: the Odluka o izmjeni i dopuni … (U.O.-63-03/21 of 29 July 2021; Službene novine "
               "Federacije BiH 61/21), in force on the eighth day after publication, applied here (amend.py). It quotes the form as 'Z "
               "02.00 – Struktura obveza (SOB)'; the decision prints 'Z 02.00 - Struktura obaveza (SOB)', read as the same form.",
               "The Ispravka of the Agency's director (01-2534/19 of 3 July 2019; 48/19) changes no article: it says that the forms Z 01.00 "
               "to Z 10.02 were sent to the gazette with the decision by mistake and belong to the director's Uputstvo (čl. 2 st. 1, čl. 6 "
               "st. 1). That Uputstvo (the Agency's page has its version of June 2024) tells how to fill the forms in and is not ingested.",
               "It replaced the decision of a similar title of 26/18 (čl. 6 st. 3), not ingested and no longer on the Agency's page.",
               "Kept as printed: 'iz stava 1. ovog člana' without parentheses (čl. 2 st. 3), the semicolon before the list of čl. 2 st. 3 "
               "tač. b, 'banke ili, odnosno nadređene banke' (čl. 4 st. 2 tač. c)."]),
    "supervision": decision(
        "supervision", "odluka-o-uslovima-i-nacinu-provodjenja-nadzora-i-nalaganja-mjera-u-cilju-izvrsavanja-ovlastenja-iz-nadleznosti-"
        "restrukturiranja-banaka",
        "Odluka o uslovima i načinu provođenja nadzora i nalaganja mjera u cilju izvršavanja ovlaštenja iz nadležnosti "
        "restrukturiranja banaka", "", "", "U.O.-47-03/20", "čl. 185 and 192 st. 1",
        url=NEW + "odluka_o_uslovima_i_nacinu_prov_nadz_restruk_29_07_20_final_bos_HuW.pdf", first="54/20", day="29 July 2020",
        gazette="Službene novine Federacije BiH 54/20, 61/21", drop=[("ODLUKU", "I. OPĆE ODREDBE")],
        amendments=[{"act": "61/21", "title": "Odluka o dopuni Odluke o uslovima i načinu provedbe nadzora i nalaganja mjera u cilju izvršavanja "
                     "ovlaštenja iz nadležnosti restrukturiranja banaka",
                     "file": "61-21.pdf", "url": NEW + "1_odluka_o_uslovima_i_provodenju_nadzora_dopuna_uo_29_07_21_bos_Z42.pdf"}],
        also=[FBA + "/bs/odluka-o-uslovima-i-nacinu-provedbe-nadzora-i-nalaganje-mjera",
              FBA + "/bs/odluka-o-dopuni-odluke-o-uslovima-i-nacinu-provedbe-nadzora"],
        groups=[("61/21", ["čl. 9 st. 2"], "The inserted paragraph; the renumbering of the old st. 2, 3 and 4 to st. 3, 4 and 5 is the only "
                 "change to them, and they keep the act's dates.")],
        notes=["Not an official consolidated text: the Odluka o dopuni … (U.O.-63-02/21 of 29 July 2021; Službene novine Federacije BiH "
               "61/21), in force on the eighth day after publication, applied here (amend.py). 61/21 and the Agency's page name the decision "
               "'… o uslovima i načinu provedbe nadzora …'; its own title has 'provođenja', kept here.",
               "Kept as printed: 'ekternim' (čl. 2 st. 3), the quotation mark left open after '„Službene novine Federacije BiH' (čl. 3 st. 3), "
               "'Obavješenje', 'obavješetenje' and 'računarkse' (čl. 8), 'može podnijeli žalbu' (čl. 14 st. 5), 'obavlјanje', 'slјedećim' "
               "and the like with the Cyrillic 'ј'.",
               "Čl. 19 st. 1 gives an appeal against the 'rješenja iz odredbe člana 16.'; čl. 16 is on the written warning and the ruling "
               "(rješenje) is that of čl. 17. Kept as printed."]),
    "mrel-method": decision(
        "mrel-method", "metodologija-agencije-za-bankarstvo-federacije-bosne-i-hercegovine-za-odredjivanje-minimalnog-zahtjeva-za-"
        "kapitalom-i-prihvatljivim-obavezama-banke",
        "Metodologija Agencije za bankarstvo Federacije Bosne i Hercegovine za određivanje minimalnog zahtjeva za kapitalom i "
        "prihvatljivim obavezama banke", "", "", "U.O.-74-04/22", "", kind="methodology",
        url=NEW + "3_metodologija_mrel_za_uo_31_03_22_bos_qUR.pdf", first="26/22", day="31 March 2022",
        gazette="Službene novine Federacije BiH 26/22", read=methodology_read, fix=methodology_fix, join_preamble=False,
        drop=[("METODOLOGIJU", "Član 1.")],
        split_before=["(ii) iznos potreban", "(ii) dodatnih kapitalnih", "(ii) kapitalne zahtjeve", "(iii) visini ukupne"],
        also=[FBA + "/bs/metodologija-agencije-za-bankarstvo-federacije-bosne-i-hercegovine"
              "-za-odredivanje-minimalnog-zahtjeva-za-kapitalom-i-prihvatljivim-obavezama-banke-sluzbene-novine"],
        notes=["Kept as printed: point 5.3, which breaks off ('U dijelu koji se odnosi na kapitalne zahtjeve tj. za kombinovani zaštitni "
               "sloj.') and states no adjustment; '5.6' without a full stop; 'Stup I'. Point 3.1 cites the capital decision 81/17, 50/19, "
               "37/20, 81/20 and its čl. 34 and 37; that decision was replaced by 98/23 (corpus/fbih/odluka-o-izracunavanju-kapitala-banke).",
               "It replaced the Agency's Metodologija 01-26/20 of 7 January 2020 (point 11.1), not ingested. It binds: point 6.5 obliges the "
               "parent bank, point 10.2 the bank, and the other points the Agency."]),
}


def day(issue: str) -> str:
    return DATES[issue]


def force(words: str, article: str, issue: str) -> dict:
    """Entry into force and application, reckoned from the publication of the issue."""
    date = (dt.date.fromisoformat(day(issue)) + dt.timedelta(days=8)).isoformat()
    known = {"date": date, "evidence": "reckoned", "rule": "published_plus_8", "article": article, "words": words}
    return {"in_force": known, "applies_from": {**known, "rule": "from_in_force",
            "note": "the act names no other day of application: applied from its entry into force"}}


def finish(key: str, act: dict) -> None:
    """Writes `validity` into meta.json and the amending act's final article to amending_acts.jsonl."""
    base = procurement.folder(act)
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    last = json.loads((base / "articles.jsonl").read_text(encoding="utf8").splitlines()[-1])
    words = IN_FORCE.search("\n".join(last["paragraphs"])).group(0)
    validity = force(words, last["article"], act["first"])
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
        lines.append({"act": issue, "title": amendment["title"], "number": number, "article": article, "paragraphs": [final],
                      "source": f"the Agency's PDF, text layer ({amendment['url']})", "issue": "MH-3139"})
        validity.setdefault("provisions", []).append({
            "provisions": provisions, "by": issue, "published": {"issue": issue, "date": day(issue), "source": TOC},
            **force(final, article, issue), "note": note})
    if lines:
        (base / "amending_acts.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf8")
    validity["issue"] = "MH-3139"
    meta["validity"] = validity
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    first = act["first"]
    act["published"] = {"issue": first, "date": day(first), "source": TOC}
    amended = ", ".join(a["act"] for a in act["amendments"])
    basis = f" under Zakon o bankama 27/17 {act['basis']} and" if act["basis"] else " under"
    published = dt.date.fromisoformat(day(first))
    act["notes"] = [
        f"Adopted by the Upravni odbor of the Agency on {act['day']} (broj {act['number']}){basis} Zakon o Agenciji za bankarstvo FBiH "
        f"75/17 čl. 5 st. 1 and čl. 19 st. 1; Službene novine Federacije BiH {first} ({published.day}. {published.month}. "
        f"{published.year}); in force on the eighth day after publication. It applies to banks with their seat in FBiH that hold the "
        "Agency's licence and the banking groups it supervises on a consolidated basis, and to the Agency as the restructuring authority.",
        SOURCE.format(act["kind"])] + act["notes"] + [
        "Amendments: " + LISTS + (f" list {amended} as the only act amending this one" if amended else " list no act amending or repealing "
                                  "this one") + "; the Agency's page lists the same."]
    procurement.build_act(act, offline)
    finish(key, act)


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
