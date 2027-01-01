#!/usr/bin/env python3
"""Ingests the decisions of the Banking Agency of RS on the restructuring of banks (MH-3133).

  python3 scripts/corpus/rs_bank_restructuring.py [--offline] [--only KEY]

  counterparties  Одлука о мјерама заштите других уговорних страна (20/18)
  sale            Одлука о продаји акција, имовине, права и обавеза банке у реструктурирању (20/18)
  bridge-bank     Одлука о банци за посебне намјене (20/18), with 96/25 applied
  asset-company   Одлука о давању сагласности и одобрења друштву за управљање имовином (20/18)
  resolvability   Одлука о процјени могућности реструктурирања банке и банкарске групе (20/18), with 106/25 applied
  reorganisation  Одлука о плановима реорганизације пословања банке (20/18)
  valuation       Одлука о условима и начину вршења независне процјене вриједности … (20/18), with 96/25 applied
  insolvency      Одлука о условима када се банка сматра несолвентном (20/18)
  mrel            Одлука о минималним захтјевима за капитал и прихватљиве обавезе (19/23, a scan), with 106/25 applied
  data            Одлука о подацима и информацијама … за потребе израде и ажурирања плана реструктурирања … (68/23, a scan)
  write-down      Одлука о поступку и начину вршења отписа и конверзије инструмената капитала и прихватљивих обавеза (106/25)
  control         Одлука о начину спровођења контроле и налагања мјера … из надлежности реструктурирања банака (106/25)

Text: the Agency's PDFs of the decisions as its Management Board adopted them (abrs.ba, category 176 'Реструктурирање
банака'), read and repaired by agency_read and agency_fix of banking_bylaws.py; the two scans are transcribed in
scripts/corpus/transcribed/. Sources, and what the page holds besides: corpus/sources/rs--banking.md.
--offline re-splits the originals already in corpus/rs/<slug>/raw/.
"""
import argparse
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

ABRS = banking_bylaws.ABRS
PAGE = "https://abrs.ba/restrukturiranje-banaka/"
TOC = "issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, MH-3133)"
DATES = {"20/18": "2018-03-09", "19/23": "2023-02-27", "68/23": "2023-07-31", "106/25": "2025-12-05"}


def fetch(url: str) -> bytes:
    """abrs.ba refuses Python's own client at times; curl with a browser's user agent is answered."""
    return subprocess.run(["curl", "--http1.1", "-fsSL", "--retry", "3", "-A", "Mozilla/5.0 (X11; Linux x86_64) Chrome/130",
                           url], check=True, capture_output=True).stdout


# The amending acts are downloaded by labour_bylaws.apply_amendments, the acts by banking_bylaws.source.
banking_bylaws.fetch = labour_bylaws.fetch = fetch

SCOPE = ("Decision of the Управни одбор of the Агенција за банкарство Републике Српске (Zakon o Agenciji za bankarstvo Republike "
         "Srpske 59/13, 4/17 čl. 5 st. 1 tač. b, čl. 20 st. 2 tač. b, čl. 37).")
SOURCE = ("Text: the Agency's PDF of the decision as adopted by its Управни одбор (abrs.ba, 'Реструктурирање банака', {}), not "
          "the gazette page: Službeni glasnik Republike Srpske has no free act text. Not compared with the gazette.")
TWINS = ("The text layer types many words with Latin letters that look like Cyrillic ones ('Aгeнциja'), as the Agency's file "
         "does; kept as in the file (as in MH-118).")
CHECKED = ("Amendments: the tables of contents of Službeni glasnik Republike Srpske 2018–2026 (gazette_toc.py --gazette rs, titles "
           "matched on restructuring and on the decision's own words, read 2027-01-01, MH-3133; issues 2018/055, 2018/110, "
           "2020/113, 2021/003, 2022/116, 2024/074 and 2024/104 list no act and were not conclusive) list {}; the Agency's page "
           "lists the same.")
NONE = "no act amending or repealing this decision"
NO_TEXT = ("Not an official consolidated text: the {} (broj {}; Službeni glasnik Republike Srpske {}; in force on the eighth day "
           "after publication) applied by scripts/corpus/rs_bank_restructuring.py (amend.py).")


def decision(slug: str, title: str, issue: str, file: str, number: str, first: str, drop: str, notes: list[str],
             amended: tuple = (), transcription: str = "", **more) -> dict:
    """One decision: 'first' is the title of čl. 1, printed between the enacting sentence and the article; 'drop' the
    line that begins the decision's own title; 'amended' (issue, file) of its amending act."""
    act = {
        "jurisdiction": "rs", "rank": "bylaw", "slug": slug, "title": title,
        "gazette": "Službeni glasnik Republike Srpske " + ", ".join([issue, *amended[:1]]),
        "published": {"issue": issue, "date": DATES[issue], "source": TOC},
        "url": ABRS + file,
        "read": banking_bylaws.agency_read, "fix": banking_bylaws.agency_fix,
        "join_lower": True, "join_preamble": True, "cyrillic_headings": True,
        "start": "На основу ", "end": f"Број: {number}",
        "drop": [(drop, first or "Члан 1.")],
        "layout": {"preamble_start": "На основу", "title_above": True},
        "amendments": [{"act": amended[0], "file": amended[0].replace("/", "-") + ".pdf", "url": ABRS + amended[1]}]
                      if amended else [],
        "also": [PAGE],
        "notes": [notes[0] + " " + SCOPE, SOURCE.format("PDF /wp-content/uploads/" + file + (
                      " and, for the amendment, /" + amended[1] if amended else "")), *notes[1:]],
    }
    if first:
        act["heading_from_preamble"] = ("čl. 1", first)
    if transcription:
        act["transcription"] = transcription
    act.update(more)
    return act


ACTS = {
    "counterparties": decision(
        "odluka-o-mjerama-zastite-drugih-ugovornih-strana", "Одлука о мјерама заштите других уговорних страна", "20/18",
        "2023/12/OdlMjereZastiteDrUgStrane.pdf", "УО-368/18", "Предмет Oдлуке", "О Д Л У К У",
        ["Broj УО-368/18 of 26 February 2018, under Zakon o bankama Republike Srpske 4/17 čl. 258 st. 7; in force on the eighth day after "
         "publication (čl. 6).", CHECKED.format(NONE)]),
    "sale": decision(
        "odluka-o-prodaji-akcija-imovine-prava-i-obaveza-banke-u-restrukturiranju",
        "Одлука о продаји акција, имовине, права и обавеза банке у реструктурирању", "20/18",
        "2023/12/03_OdlProdAkcImovPravaObav.pdf", "УО-370/18", "Предмет Одлуке", "O Д Л У К У",
        ["Broj УО-370/18 of 26 February 2018, under Zakon o bankama Republike Srpske 4/17 čl. 241; in force on the eighth day "
         "after publication.", TWINS, CHECKED.format(NONE)]),
    "bridge-bank": decision(
        "odluka-o-banci-za-posebne-namjene", "Одлука о банци за посебне намјене", "20/18", "2023/12/04_OdlBanPosNamjene.pdf",
        "УО-371/18", "Опште одредбе", "O Д Л У К У",
        ["Broj УО-371/18 of 26 February 2018, under Zakon o bankama Republike Srpske 4/17 čl. 243 and 245; in force on the "
         "eighth day after publication.", TWINS,
         NO_TEXT.format("Одлука о измјенама Одлуке о банци за посебне намјене", "УО-199/25 of 4 November 2025", "96/25, 7. 11. 2025"),
         CHECKED.format("96/25 as the only act amending this decision, and none repealing it")],
        amended=("96/25", "2025/11/UO199Izm1OdlBanPosNamjene04112025.pdf")),
    "asset-company": decision(
        "odluka-o-davanju-saglasnosti-i-odobrenja-drustvu-za-upravljanje-imovinom",
        "Одлука о давању сагласности и одобрења друштву за управљање имовином", "20/18",
        "2023/12/05_OdlSaglOdobrDrustvoZaUpravImov.pdf", "УО-372/18", "Предмет Одлуке", "O Д Л У К У",
        ["Broj УО-372/18 of 26 February 2018, under Zakon o bankama Republike Srpske 4/17 čl. 247; in force on the eighth day after "
         "publication.", TWINS, CHECKED.format(NONE)]),
    "resolvability": decision(
        "odluka-o-procjeni-mogucnosti-restrukturiranja-banke-i-bankarske-grupe",
        "Одлука о процјени могућности реструктурирања банке и банкарске групе", "20/18",
        "2023/12/06_OdlProcjMogRestrBankeBankGrupe.pdf", "УО-374/18", "Предмет Одлуке", "О Д Л У К У",
        ["Broj УО-374/18 of 26 February 2018, under Zakon o bankama Republike Srpske 4/17 čl. 227 st. 5; in force on the eighth "
         "day after publication.", TWINS,
         NO_TEXT.format("Одлука о измјени Одлуке о процјени могућности реструктурирања банке и банкарске групе",
                        "УО-219/25 of 3 December 2025", "106/25, 5. 12. 2025"),
         CHECKED.format("106/25 as the only act amending this decision, and none repealing it")],
        amended=("106/25", "2025/12/UO219Izm1OdlProcjMogRestrBankeBankGrupe03122025.pdf")),
    "reorganisation": decision(
        "odluka-o-planovima-reorganizacije-poslovanja-banke", "Одлука о плановима реорганизације пословања банке", "20/18",
        "2023/12/07_OdlPlanReorgPoslovanja.pdf", "УО-375/18", "Предмет Одлуке", "OДЛУКУ",
        ["Broj УО-375/18 of 26 February 2018, under Zakon o bankama Republike Srpske 4/17 čl. 254; in force on the eighth day "
         "after publication.", TWINS, CHECKED.format(NONE)], join_also=["Закон),"]),
    "valuation": decision(
        "odluka-o-uslovima-i-nacinu-vrsenja-nezavisne-procjene-vrijednosti-imovine-i-obaveza-banke-prije-i-u-toku-postupka-"
        "restrukturiranja-banke",
        "Одлука о условима и начину вршења независне процјене вриједности имовине и обавеза банке прије и у току поступка "
        "реструктурирања банке", "20/18", "2023/12/08_OdlNezProcjVrImovObavBankeRestr.pdf", "УО-376/18", "Опште одредбе",
        "O Д Л У К У",
        ["Broj УО-376/18 of 26 February 2018, under Zakon o bankama Republike Srpske 4/17 čl. 232 and 257; in force on the "
         "eighth day after publication (čl. 24).", TWINS,
         NO_TEXT.format("Одлука о измјени и допунама Одлуке о условима и начину вршења независне процјене …",
                        "УО-200/25 of 4 November 2025", "96/25, 7. 11. 2025"),
         CHECKED.format("96/25 as the only act amending this decision, and none repealing it")],
        amended=("96/25", "2025/11/UO200Izm1OdlNezProcjVrImovObavBankeRestr04112025.pdf"), sections=True,
        join_also=["Агенција) и било којег"]),
    "insolvency": decision(
        "odluka-o-uslovima-kada-se-banka-smatra-nesolventnom", "Одлука о условима када се банка сматра несолвентном", "20/18",
        "2023/12/11_OdlUsloviNesolventnostBanke.pdf", "УО-378/18", "", "O Д Л У К У",
        ["Broj УО-378/18 of 26 February 2018, under Zakon o bankama Republike Srpske 4/17 čl. 272; in force on the eighth day after "
         "publication.", CHECKED.format(NONE)]),
    "mrel": decision(
        "odluka-o-minimalnim-zahtjevima-za-kapital-i-prihvatljive-obaveze",
        "Одлука о минималним захтјевима за капитал и прихватљиве обавезе", "19/23",
        "2023/12/OdlMinZahtjevKapitPrihvObavBankeMREL.pdf", "УО-410/23", "Предмет", "О Д Л У К У",
        ["Broj УО-410/23 of 20 February 2023, under Zakon o bankama Republike Srpske 4/17, 19/18, 54/19 čl. 250; in force on the "
         "eighth day after publication. It replaced the decision of 20/18 on the same subject (čl. 10).",
         NO_TEXT.format("Одлука о измјенама и допунама Одлуке о минималним захтјевима за капитал и прихватљиве обавезе",
                        "УО-222/25 of 3 December 2025", "106/25, 5. 12. 2025"),
         "Readings of 106/25: čl. 6 st. 1 deletes the words 'став 4.' of čl. 6 st. 1, printed there 'став. 4': deleted. The "
         "formulas of its čl. 4 and 5, whose parts the text layer scatters, were read on a rendering of the page and are written "
         "on one line each.",
         "Left by 106/25 as they are: čl. 3 st. 9 (the old st. 10) still cites 'укупне обавезе из члана 2. став 3. ове Одлуке', "
         "the paragraph 106/25 čl. 2 deleted (the present st. 3 is the old st. 4, on the Agency's rješenje); čl. 7 st. 1 "
         "and 3 still cite čl. 4, 5 and 6 as replaced.",
         CHECKED.format("106/25 as the only act amending this decision, and none repealing it")],
        amended=("106/25", "2025/12/UO222Izm1OdlMinZahtjevKapitPrihvObavBankeMREL03122025.pdf"),
        transcription="rs-odluka-o-minimalnim-zahtjevima-za-kapital-i-prihvatljive-obaveze-19-23.txt"),
    "data": decision(
        "odluka-o-podacima-i-informacijama-koje-se-dostavljaju-agenciji-za-bankarstvo-republike-srpske-za-potrebe-izrade-i-"
        "azuriranja-plana-restrukturiranja-banke-i-bankarske-grupe",
        "Одлука о подацима и информацијама које се достављају Агенцији за банкарство Републике Српске за потребе израде и "
        "ажурирања плана реструктурирања банке и банкарске групе", "68/23", "2023/12/100_OdlukaIzvjestavanjeRestr.pdf",
        "УО-442/23", "Предмет", "О Д Л У К У",
        ["Broj УО-442/23 of 24 July 2023, under Zakon o bankama Republike Srpske 4/17, 19/18, 54/19 čl. 225 st. 3; in force on the "
         "eighth day after publication. It replaced the decision of the same title 51/19, 120/21 (čl. 5 st. 4).",
         "The instruction of čl. 2 st. 8 and čl. 5 st. 2 (Д-19/23, 76/23) ceased to apply by the director's decision Д-3/26 "
         "(15/26, 23. 2. 2026); the Agency then posted an 'Инструкција' of 3 March 2026 with the same subject, not in the "
         "gazette's tables of contents (corpus/sources/rs--banking.md). The forms are not ingested.",
         CHECKED.format(NONE)],
        transcription="rs-odluka-o-podacima-i-informacijama-za-plan-restrukturiranja-68-23.txt"),
    "write-down": decision(
        "odluka-o-postupku-i-nacinu-vrsenja-otpisa-i-konverzije-instrumenata-kapitala-i-prihvatljivih-obaveza-banke",
        "Одлука о поступку и начину вршења отписа и конверзије инструмената капитала и прихватљивих обавеза банке", "106/25",
        "2025/12/UO220OdlOtpisKonvKapObav03122025.pdf", "УО-220/25", "Предмет Одлуке", "O Д Л У К У",
        ["Broj УО-220/25 of 3 December 2025, under Zakon o bankama Republike Srpske čl. 230 and 249; in force on the eighth day "
         "after publication. It replaced the decision УО-369/18 (20/18; čl. 12 st. 2).", CHECKED.format(NONE)],
        join_also=["Закона и Одлук"], append_lines=["1. овог става мање од збира"]),
    "control": decision(
        "odluka-o-nacinu-sprovodjenja-kontrole-i-nalaganja-mjera-u-svrhu-izvrsavanja-zadataka-i-ciljeva-iz-nadleznosti-"
        "restrukturiranja-banaka",
        "Одлука о начину спровођења контроле и налагања мјера у сврху извршавања задатака и циљева из надлежности "
        "реструктурирања банака", "106/25", "2025/12/UO221OdlNacinSprovodjKontroleRestrukturiranjaBanaka03122025.pdf",
        "УО-221/25", "Опште одредбе", "О Д Л У К У",
        ["Broj УО-221/25 of 3 December 2025, under Zakon o Agenciji za bankarstvo Republike Srpske čl. 5, 20 and 37; in force on the eighth day "
         "after publication. It replaced the decision of the same title 62/21, 15/22, 84/24 (УО-235/21, УО-306/22, УО-91/24; čl. 13 "
         "st. 2).", CHECKED.format(NONE)], join_also=["285, 287, 288, 289. и 290. Закона"]),
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
