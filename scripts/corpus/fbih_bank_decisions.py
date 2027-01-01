#!/usr/bin/env python3
"""Ingests further decisions of the Agencija za bankarstvo Federacije BiH on banks (MH-3131).

  python3 scripts/corpus/fbih_bank_decisions.py [--offline] [--only KEY]

  recovery-plans   Odluka o planovima oporavka banke i bankarske grupe (81/17), with 48/21 and 26/22 applied.
  external-audit   Odluka o eksternoj reviziji i sadržaju revizije u banci (81/17), with 26/22 applied.
  disclosure       Odluka o objavljivanju podataka i informacija banke (39/21).
  outsourcing      Odluka o upravljanju eksternalizacijom u banci (75/22).
  ict-risk         Odluka o upravljanju informaciono-komunikacionim sistemom i IKT rizikom u banci (16/25).
  exposure-limits  Odluka o privremenim mjerama za ograničavanje izloženosti banke (26/23), with 55/24, 96/24, 87/25 and
                   91/26 applied: applied until 31. 12. 2027.
  interest-rates   Odluka o privremenim mjerama za ublažavanje rizika rasta kamatnih stopa (79/22), with 26/23, 85/23,
                   41/24, 89/24 and 98/25 applied: its application ended on 30. 6. 2026.

The reading, the repairs of the PDFs' lines and the download from fba.ba are those of banking_bylaws.py (agency_read,
agency_fix), which holds the Agency's other decisions; this file adds "words": spellings the text layer damages (a hyphen
lost at a line end, a Cyrillic letter typed in a Latin word), put right one by one with a count. The source record is
corpus/sources/fbih--banking.md. --offline re-splits the originals already in corpus/fbih/<slug>/raw/.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws as bb  # noqa: E402
import procurement  # noqa: E402

DOCS = bb.FBA + "/upload/docs/"
OLD = bb.FBA + "/images/banke_podzakonski_2/"
PAGE = bb.FBA + "/bs/podzakonski-akti-banke"
GAZETTE = "Službene novine Federacije BiH"
TOC_SOURCE = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-3131)"
TOC = ("Amendments: the act lists of Službene novine FBiH {}–2026 (gazette_toc.py --gazette fbih, by the words of the title and "
       "'ISPRAVK', read 2027-01-01 up to issue 100/26, MH-3131; {} list no act and were not conclusive) list {}. The "
       "Agency's page 'Podzakonski akti - Banke' shows the same.")
OPEN_17 = "issues 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005"
OPEN_21 = "issues 2022/004 and 2022/005"


def decision(date: str, number: str, basis: str, issue: str, day: str, more: str) -> str:
    return (f"Decision of the Upravni odbor of the Agencija za bankarstvo Federacije Bosne i Hercegovine of {date} (broj "
            f"{number}) under {basis} and Zakon o Agenciji za bankarstvo FBiH 75/17 čl. 5 st. 1, čl. 19 st. 1 tač. c; "
            f"{GAZETTE} {issue} ({day}). {more}")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """agency_read on lines whose damaged words ("words": printed, read, count, why) are put right first."""
    plain = bb.labour_bylaws.text_lines

    def repaired(recipe: dict, raw: bytes) -> list[str]:
        lines = plain(recipe, raw)
        for wrong, right, count, _ in act.get("words", []):
            found = sum(line.count(wrong) for line in lines)
            if found != count:
                raise SystemExit(f"{act['slug']}: {wrong!r} found {found} times, expected {count}")
            lines = [line.replace(wrong, right) for line in lines]
        return lines

    bb.labour_bylaws.text_lines = repaired
    try:
        lines, notes = bb.agency_read(act, offline)
    finally:
        bb.labour_bylaws.text_lines = plain
    if act.get("words"):
        notes.append("Words the text layer damages, read as printed on the page: " + "; ".join(
            f"'{wrong}' as '{right}' ({count}×, {why})" for wrong, right, count, why in act["words"]) + ".")
    return lines, notes


def fix(act: dict, articles: list[dict]) -> list[str]:
    """The title printed below the heading of single articles ("titled"), its line split off; then agency_fix."""
    titles = []
    for ident in act.get("titled", []):
        a = next(a for a in articles if a["article"] == ident)
        title, *rest = a["paragraphs"][0].split("\n")
        if a.get("heading") or bb.MARKER.match(title) or title.endswith((".", ":", ";")):
            raise SystemExit(f"{act['slug']}: {ident} has no title line under its heading")
        a["heading"] = title
        a["paragraphs"][:1] = ["\n".join(rest)] if rest else []
        titles.append(ident)
    notes = [f"Unlike the other articles, {', '.join(titles)} print a title below the heading; kept as 'heading'."] if titles else []
    return notes + bb.agency_fix(act, articles)


def recipe(slug: str, title: str, issues: str, published: str, url: str, **more) -> dict:
    act = {"jurisdiction": "fbih", "rank": "bylaw", "slug": slug, "title": title, "gazette": f"{GAZETTE} {issues}",
           "published": {"issue": issues.split(",")[0], "date": published, "source": TOC_SOURCE}, "url": url,
           "read": read, "fix": fix, "join_lower": True, "start": "Na osnovu", "drop": [("ODLUKU", "Član 1.")],
           "layout": {"preamble_start": "Na osnovu", "title_below": True}, "amendments": [], "also": [PAGE]}
    act.update(more)
    return act


HYPHEN = "a compound's hyphen at the line end"
CYRILLIC = "a Cyrillic 'ј' typed in a Latin word"

ACTS = {
    "recovery-plans": recipe(
        "odluka-o-planovima-oporavka-banke-i-bankarske-grupe", "Odluka o planovima oporavka banke i bankarske grupe",
        "81/17, 48/21, 26/22", "2017-10-20", OLD + "12_odluka_o_planovima_oporavka_bos.pdf",
        end="Broj: U.O.-08-13/17",
        drop=[("ODLUKU", "I. OSNOVNE ODREDBE")],
        layout={"preamble_start": "Na osnovu", "title_above": True},
        titled=["čl. 22", "čl. 23"],
        words=[("ј", "j", 13, CYRILLIC)],
        amendments=[
            {"act": "48/21", "file": "48-21.pdf",
             "url": DOCS + "odluka_o_izmj_odluke_o_plan_oporavka_banke_bos_11_06_21_usvojena_pZi.pdf"},
            {"act": "26/22", "file": "26-22.pdf",
             "url": DOCS + "2_odluka_o_izmj_i_dop_odluke_o_plan_oporavka_banke_za_uo_31_03_22_bos_sA1.pdf"},
        ],
        notes=[
            decision("13 October 2017", "U.O.-08-13/17", "Zakon o bankama 27/17 čl. 132, 133, 135, 136 and 248", "81/17",
                     "20. 10. 2017", "In force on the eighth day after publication (čl. 23); the first recovery plan was due by 30. "
                     "9. 2018 (čl. 22 st. 2)."),
            bb.FBA_SOURCE.format("PDFs 12_odluka_o_planovima_oporavka_bos.pdf, odluka_o_izmj_odluke_o_plan_oporavka_banke_bos_"
                                 "11_06_21_usvojena_pZi.pdf and 2_odluka_o_izmj_i_dop_odluke_o_plan_oporavka_banke_za_uo_31_03_22_"
                                 "bos_sA1.pdf"),
            "Not an official consolidated text: the decisions on amendments U.O.-62-03/21 of 11 June 2021 (48/21, 18. 6. 2021) and "
            "U.O.-74-03/22 of 31 March 2022 (26/22, 6. 4. 2022), each in force on the eighth day after publication, applied by "
            "scripts/corpus/fbih_bank_decisions.py (amend.py). 26/22 čl. 8 applies it to the recovery plans due by 30. 9. 2022.",
            "Readings of the amendments: 26/22 čl. 2 names 'stav (1) tačka b) alineja 1)' of čl. 5, which has one unnumbered "
            "paragraph: its tač. b) 1). The new čl. 6 st. 10 is quoted in two printed paragraphs, the second without a number; kept "
            "as two lines of st. 10. 26/22 čl. 5 gives 'kod koje Agencija nije utvrdila postojanje ključnih funkcija' for the words "
            "'čija neto bilansna aktiva ne prelazi dvije milijarde KM' in čl. 16 st. 3, which now reads 'nije sistemski značajna i "
            "kod koje Agencija nije utvrdila …'.",
            "Prilog 1 (the table of indicators, čl. 6 st. 24) is kept in the version of 26/22 čl. 7 as an entry after the articles, "
            "a line per row: the title, the three column heads, the indicators with their two empty columns left out, and the three "
            "footnotes. Prilog 2 to 5 (čl. 9 st. 2, čl. 13 st. 6, čl. 16 st. 6) are blank forms for the bank to fill in and are not "
            "ingested.",
            "Kept as printed: 'Zakona o o bankama' (čl. 1 st. 3) and the lines 'Odredbe ove odluke primjenjuju se i na sadržaj plana "
            "oporavka bankarske grupe.' under čl. 19 st. 2, which has no number of its own.",
            TOC.format(2017, OPEN_17, "48/21 and 26/22 as the only acts amending this decision, and none repealing it"),
        ]),
    "external-audit": recipe(
        "odluka-o-eksternoj-reviziji-i-sadrzaju-revizije-u-banci", "Odluka o eksternoj reviziji i sadržaju revizije u banci",
        "81/17, 26/22", "2017-10-20", OLD + "9_odluka_o_eksternoj_reviziji_i_sadrzaju_bos.pdf",
        end="Broj: U.O.-08-10/17",
        drop=[("ODLUKU O", "I. OPŠTE ODREDBE")],
        layout={"preamble_start": "Na osnovu"},
        titled=["čl. 10", "čl. 11", "čl. 12", "čl. 13", "čl. 14"],
        join_also=["Zakon)."],
        amendments=[
            {"act": "26/22", "file": "26-22.pdf",
             "url": DOCS + "1_odluka_o_izmj_i_dop_odluke_eksterna_revizija_za_uo_31_03_22_bos_New.pdf"},
        ],
        notes=[
            decision("13 October 2017", "U.O.-08-10/17", "Zakon o bankama 27/17 čl. 119, 123, 124, 128 and 248", "81/17",
                     "20. 10. 2017", "In force on the eighth day after publication (čl. 19). It replaced the decisions on minimum "
                     "standards of internal and external audit 3/03 and on the scope of the economic and financial audit of banks "
                     "48/12 (čl. 18)."),
            bb.FBA_SOURCE.format("PDFs 9_odluka_o_eksternoj_reviziji_i_sadrzaju_bos.pdf and 1_odluka_o_izmj_i_dop_odluke_eksterna_"
                                 "revizija_za_uo_31_03_22_bos_New.pdf"),
            "Not an official consolidated text: the decision on amendments U.O.-74-02/22 of 31 March 2022 (26/22, 6. 4. 2022), in "
            "force on the eighth day after publication, applied by scripts/corpus/fbih_bank_decisions.py (amend.py).",
            "Readings of the amendment: 26/22 čl. 2 st. 3 letters the items of čl. 2 st. 1 left after the deletion of tač. c) anew "
            "(d to h become c to g) but does not touch čl. 2 st. 3, which still names 'stav (1) tačka g)': before the amendment the "
            "ban on other services, now the item on the same audit firm; the ban is tač. f). 26/22 čl. 3 replaces 'ocjenom/mišljenjem' "
            "only in čl. 9; čl. 5 st. 1 tač. c and čl. 9 st. 2 tač. d and st. 3 second sentence keep 'ocjena'. čl. 9 st. 5 after the "
            "amendment reads 'U slučaju da mišljenje stanja informacionog sistema …', as the amendment orders.",
            TOC.format(2017, OPEN_17, "26/22 as the only act amending this decision, and none repealing it"),
        ]),
    "disclosure": recipe(
        "odluka-o-objavljivanju-podataka-i-informacija-banke", "Odluka o objavljivanju podataka i informacija banke",
        "39/21", "2021-05-19",
        DOCS + "3_odluka_o_objavljivanju_podataka_i_informacija_banke_uo_12_05_21_bos_final_FqA.pdf",
        end="Broj: U.O.-60-03/21", join_preamble=True,
        notes=[
            decision("12 May 2021", "U.O.-60-03/21", "Zakon o bankama 27/17 čl. 111", "39/21", "19. 5. 2021",
                     "In force on the eighth day after publication; it replaced the decision of the same title 81/17 (čl. 20)."),
            bb.FBA_SOURCE.format("PDF 3_odluka_o_objavljivanju_podataka_i_informacija_banke_uo_12_05_21_bos_final_FqA.pdf"),
            TOC.format(2021, OPEN_21, "no act amending or repealing this decision"),
        ]),
    "outsourcing": recipe(
        "odluka-o-upravljanju-eksternalizacijom-u-banci", "Odluka o upravljanju eksternalizacijom u banci",
        "75/22", "2022-09-21", DOCS + "odluka_o_upravljanju_eksternalizacijom_za_uo_final_13_09_22_bos_5xI.pdf",
        end="Broj: U.O.-02-05/22", drop=[("O D L U K U", "Član 1.")],
        words=[("materijalnoznačajnim", "materijalno-značajnim", 1, HYPHEN), ("ј", "j", 1, CYRILLIC)],
        join_also=["„step in“ rizik)"],
        append_lines=["6., 7. i 16. ove odluke.", "5. ove odluke, ako je primjenjivo,", "15. i 16. ove odluke,"],
        notes=[
            decision("13 September 2022", "U.O.-02-05/22", "Zakon o bankama 27/17 čl. 75, 77 and 78", "75/22", "21. 9. 2022",
                     "In force on the eighth day after publication; it replaced the decision of the same title 81/17, and banks had "
                     "until 31. 12. 2022 to bring their outsourcing into line (čl. 32, 33)."),
            bb.FBA_SOURCE.format("PDF odluka_o_upravljanju_eksternalizacijom_za_uo_final_13_09_22_bos_5xI.pdf"),
            TOC.format(2022, OPEN_21, "no act amending or repealing this decision"),
        ]),
    "ict-risk": recipe(
        "odluka-o-upravljanju-informaciono-komunikacionim-sistemom-i-ikt-rizikom-u-banci",
        "Odluka o upravljanju informaciono-komunikacionim sistemom i IKT rizikom u banci",
        "16/25", "2025-03-05", DOCS + "odluka_o_upr_inf_sistemima_u_banci_za_uo_25_02_25_bos_y9R.pdf",
        end="Broj: U.O.-32-03/25", drop=[("ODLUKU", "I OPĆE ODREDBE")], join_preamble=True,
        words=[("informacionekomunikacione", "informacione-komunikacione", 1, HYPHEN), ("TLPTju", "TLPT-ju", 1, HYPHEN)],
        split_before=["bb) Korisnički", "ff) Operativni", "mm)Povjerljivost", "nn) Prioritetni", "oo) Prioritetna",
                      "pp) Promjena", "qq) Pružalac", "ss) Raspoloživost", "tt) Razvoj", "uu) Resursi", "vv) Rizik",
                      "ww) Rizik", "yy) Sigurnost", "zz) Saznanja", "bbb) Treća"],
        append_lines=["- 27. ove odluke.", "(6), (7) i (12)", "a) ovog stava, osiguravajući", "(3) ovog člana, te trebaju"],
        join_also=["Odluke o upravljanju eksternalizacijom u banci."],
        notes=[
            decision("25 February 2025", "U.O.-32-03/25", "Zakon o bankama 27/17 čl. 81", "16/25", "5. 3. 2025",
                     "In force on the eighth day after publication, applied from 31. 12. 2025 (čl. 57); on that day it replaced the "
                     "Odluka o upravljanju informacionim sistemom u banci 81/17 (čl. 56)."),
            bb.FBA_SOURCE.format("PDF odluka_o_upr_inf_sistemima_u_banci_za_uo_25_02_25_bos_y9R.pdf"),
            TOC.format(2025, "no issue of these years", "no act amending or repealing this decision"),
        ]),
    "exposure-limits": recipe(
        "odluka-o-privremenim-mjerama-za-ogranicavanje-izlozenosti-banke",
        "Odluka o privremenim mjerama za ograničavanje izloženosti banke",
        "26/23, 55/24, 96/24, 87/25, 91/26", "2023-04-12",
        DOCS + "odluka_o_privremenim_mjerama_za_ogranicavanje_izlozenosti_banke_fin_KtO.pdf",
        end="Broj: U.O.-10-02/23", split_titles=["Stupanje na snagu"],
        amendments=[
            {"act": "55/24", "file": "55-24.pdf", "url": DOCS + "odluka_o_izmj_odluke_o_pm_za_ogr_izloz_banke_10_07_24_final_bos_j0F.pdf"},
            {"act": "96/24", "file": "96-24.pdf", "url": DOCS + "odluka_o_izmj_odl_o_pm_za_ogr_izl_banke_bos_26_11_24_Y0Z.pdf"},
            {"act": "87/25", "file": "87-25.pdf", "url": DOCS + "odluka_o_izmj_odl_o_pm_za_ogr_izl_banke_za_uo_04_11_25_bos_Tsv.pdf"},
            {"act": "91/26", "file": "91-26.pdf",
             "url": DOCS + "odluka_o_izmjeni_odluke_o_privremenim_mjerama_za_ogranicavanje_izlozenosti_banke_g2q.pdf"},
        ],
        notes=[
            decision("4 April 2023", "U.O.-10-02/23", "Zakon o bankama 27/17 čl. 90", "26/23", "12. 4. 2023",
                     "In force on the eighth day after publication (čl. 5). Temporary: it applies until 31. 12. 2027 or until the "
                     "Agency revokes it (čl. 4 st. 2 as amended by 91/26), so it still applied when ingested (2027-01-01)."),
            bb.FBA_SOURCE.format("one PDF for the decision and one for each of the four amendments (the URLs are in source_urls)"),
            "Not an official consolidated text: the decisions on amendments U.O.-26-03/24 of 10 July 2024 (55/24, 17. 7. 2024: two "
            "references corrected), U.O.-30-02/24 of 26 November 2024 (96/24, 4. 12. 2024), U.O.-39-02/25 of 4 November 2025 (87/25, "
            "12. 11. 2025) and U.O.-51-03/26 of 5 November 2026 (91/26, 18. 11. 2026), each in force on the eighth day after "
            "publication, applied by scripts/corpus/fbih_bank_decisions.py (amend.py). The last three each moved the last day of "
            "application by a year: 31. 12. 2024, 2025, 2026, 2027.",
            TOC.format(2023, "no issue of these years", "55/24, 96/24, 87/25 and 91/26 as the only acts amending this decision, and "
                       "none repealing it"),
        ]),
    "interest-rates": recipe(
        "odluka-o-privremenim-mjerama-za-ublazavanje-rizika-rasta-kamatnih-stopa",
        "Odluka o privremenim mjerama za ublažavanje rizika rasta kamatnih stopa",
        "79/22, 26/23, 85/23, 41/24, 89/24, 98/25", "2022-10-05",
        DOCS + "odluka_o_privr_mjer_za_upravlj_rastom_ks_28_09_22_bos_za_uo_sRQ.pdf",
        end="Broj: U.O.-03-02/22",
        amendments=[
            {"act": "26/23", "file": "26-23.pdf", "url": DOCS + "odluka_o_dopuni_odluke_za_ublazavanje_rizika_rasata_kamatnih_stopa_bos_fin_7Yx.pdf"},
            {"act": "85/23", "file": "85-23.pdf", "url": DOCS + "3_odluke_o_izmj_odluke_o_privremenim_mjerama_za_uo_bos_27_10_23_KeE.pdf"},
            {"act": "41/24", "file": "41-24.pdf", "url": DOCS + "11_izm_odluke_o_pm_za_ubl_ks_28_05_bos_Rq5.pdf"},
            {"act": "89/24", "file": "89-24.pdf", "url": DOCS + "3_izmj_rizika_rasta_ks_za_uo_bos_05_11_24_I7Q.pdf"},
            {"act": "98/25", "file": "98-25.pdf", "url": DOCS + "4_odl_o_izmj_odl_o_pm_ubl_rizika_rasta_ks_16_12_25_za_uo_bos_RFO.pdf"},
        ],
        notes=[
            decision("28 September 2022", "U.O.-03-02/22", "Zakon o bankama 27/17 čl. 80 and 81", "79/22", "5. 10. 2022",
                     "In force on the eighth day after publication (čl. 9). Temporary, and NO LONGER APPLIED: čl. 8 st. 3, last "
                     "amended by 98/25, has it apply until 30. 6. 2026 or until the Agency revokes it, and no later act extends it "
                     "(act lists read up to issue 100/26 of 2026). It is kept as the text that governed until that day."),
            bb.FBA_SOURCE.format("one PDF for the decision and one for each of the five amendments (the URLs are in source_urls)"),
            "Not an official consolidated text: the decisions on amendments U.O.-10-03/23 of 4 April 2023 (26/23, 12. 4. 2023: the new "
            "čl. 4 st. 1, applied from the reporting date 30. 4. 2023), U.O.-16-02/23 of 27 October 2023 (85/23, 3. 11. 2023), "
            "U.O.-24-02/24 of 28 May 2024 (41/24, 5. 6. 2024), U.O.-29-05/24 of 5 November 2024 (89/24, 13. 11. 2024) and "
            "U.O.-41-04/25 of 16 December 2025 (98/25, 24. 12. 2025), each in force on the eighth day after publication, applied by "
            "scripts/corpus/fbih_bank_decisions.py (amend.py). The last four moved the last day of application: 31. 12. 2023, 30. 6. "
            "2024, 31. 12. 2024, 31. 12. 2025, 30. 6. 2026.",
            TOC.format(2022, OPEN_21, "26/23, 85/23, 41/24, 89/24 and 98/25 as the only acts amending this decision, and none "
                       "repealing it"),
        ]),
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
