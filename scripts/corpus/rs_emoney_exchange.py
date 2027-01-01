#!/usr/bin/env python3
"""Ingests the RS Banking Agency's decisions on electronic money and exchange offices (MH-3161).

  python3 scripts/corpus/rs_emoney_exchange.py [--offline] [--only KEY]

Same source and machinery as banking_bylaws.py and rs_banking_risks.py: the PDFs the Агенција за банкарство Републике Српске
posts on abrs.ba (WordPress categories 189 and 239). Scans are read from scripts/corpus/transcribed/rs-abrs-*.txt; amending
decisions are applied by amend.py from scripts/corpus/amendments/rs-<slug>.json. The source record, also on what the pages hold
besides, is corpus/sources/rs--electronic-money-and-exchange-offices.md. --offline re-splits the originals in corpus/rs/<slug>/raw/.
Standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import banking_bylaws as bb  # noqa: E402
import procurement  # noqa: E402
import rs_bank_restructuring  # noqa: E402,F401  (sets the curl fetch abrs.ba answers)
from rs_banking_risks import amending, fix, read  # noqa: E402

TOC = ("issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, "
       "MH-3161)")
DATES = {"94/24": "2024-11-01", "95/24": "2024-11-05", "113/25": "2025-12-25", "9/26": "2026-02-06", "18/26": "2026-03-03"}
PAGES = {"emoney": "https://abrs.ba/wp-json/wp/v2/posts?categories=189&per_page=100",
         "exchange": "https://abrs.ba/wp-json/wp/v2/posts?categories=239&per_page=100"}
CHECKED = ("Amendments: the tables of contents of Službeni glasnik Republike Srpske 2023–2026 (gazette_toc.py --gazette rs, titles "
           "matched on electronic money, exchange and the Agency's name, read 2027-01-01, MH-3161; issues 2024/074 and 2024/104 list no "
           "act and were not conclusive) list {}; the Agency's page lists the same.")
NONE = "no act amending or repealing this decision"
SOURCE = ("Text: the Agency's PDF of the decision as adopted by its Управни одбор (abrs.ba, {}), not the gazette page: Službeni "
          "glasnik Republike Srpske has no free act text. Not compared with the gazette.")
APPLIED = ("Not an official consolidated text: {} applied by scripts/corpus/rs_emoney_exchange.py (amend.py); in force on the "
           "eighth day after publication.")
LAW = "Zakon o elektronskom novcu 1/24"
FX = "Zakon o deviznom poslovanju"
FORCE = "in force on the eighth day after publication"


def decision(slug: str, title: str, issue: str, page: str, url: str, number: str, first: str, drop: str, notes: list,
             amendments: tuple = (), applied: str = "", **more) -> dict:
    """One decision: 'first' is the title of čl. 1, printed above it; 'drop' the line that opens the decision's title."""
    amended = f"only the amending decision {amendments[0]['act']}" if amendments else NONE
    act = {
        "jurisdiction": "rs", "rank": "bylaw", "slug": slug, "title": title,
        "gazette": "Službeni glasnik Republike Srpske " + ", ".join([issue, *(a["act"] for a in amendments)]),
        "published": {"issue": issue, "date": DATES[issue], "source": TOC},
        "url": bb.ABRS + url, "read": read, "fix": fix, "join_lower": True, "join_preamble": True,
        "start": "На основу ", "end": f"Број: {number}", "drop": [(drop, first or "Члан 1.")],
        "layout": {"preamble_start": "На основу", "title_above": True, **more.pop("layout", {})},
        "amendments": list(amendments), "also": [PAGES[page]],
        "notes": [*notes, SOURCE.format("PDF /wp-content/uploads/" + url), CHECKED.format(amended)],
    }
    if applied:
        act["notes"].insert(1, APPLIED.format(applied))
    if first:
        act["heading_from_preamble"] = ("čl. 1", first)
    act.update(more)
    return act


SPACED = "О Д Л У К У"
BROKEN = "The text layer breaks the sentence of {} after 'у даљем тексту:'; joined."


def emoney(slug: str, title: str, url: str, number: str, first: str, drop: str, basis: str, extra: list, **more) -> dict:
    return decision(slug, title, "95/24", "emoney", "2024/11/" + url, number, first, drop,
                    [f"{number} of 29 October 2024 under {LAW} {basis}; Službeni glasnik Republike Srpske 95/24 (5. 11. 2024); "
                     f"{FORCE}.", *extra], **more)


ACTS: dict[str, dict] = {
    # exchange offices
    "exchange-licence": decision(
        "odluka-o-uslovima-i-postupku-izdavanja-dozvole-za-obavljanje-mjenjackih-poslova",
        "Одлука о условима и поступку издавања дозволе за обављање мјењачких послова", "113/25", "exchange",
        "2025/12/UO239Odluka_o_uslovima_i_postupku_za_izdavanja_dozvole_za_obavljanje_mjenjackih_poslova_24122025.pdf",
        "УО-239/25", "Предмет одлуке", "ОДЛУКУ",
        [f"УО-239/25 of 24 December 2025 under {FX} čl. 33a st. 5; Službeni glasnik Republike Srpske 113/25 (25. 12. 2025); {FORCE}. "
         "It repeals no earlier act by name.",
         "92/26 deletes čl. 7 (extension of the licence) and renumbers čl. 8–14 as čl. 7–13; the act's own references need no "
         "change, as none points to a renumbered article. Kept as printed: 'подио захтјев' (čl. 5 st. 2 tač. 5, čl. 7 st. 2 tač. 3)."],
        (amending("92/26", "2026/10/Izm1_UO297Odluka_o_uslovima_i_postupku_za_izdavanja_dozvole_za_obavljanje_mjenjackih_poslova_"
                  "290926.pdf", "rs-abrs-92-26-mjenjaci-dozvola-izmjena.txt"),),
        "the Одлука о измјени и допуни … (УО-297/26 of 29 September 2026; 92/26, 1. 10. 2026), a one-page scan, transcribed,",
        transcription="rs-abrs-113-25-mjenjaci-dozvola.txt"),
    "exchange-conditions": decision(
        "odluka-o-uslovima-i-nacinu-obavljanja-mjenjackih-poslova-i-obavljanju-kontrole-mjenjackih-poslova",
        "Одлука о условима и начину обављања мјењачких послова и обављању контроле мјењачких послова", "18/26", "exchange",
        "2026/03/UO258OdlUsloviNaciniObavl%D1%98anjaMjenjackihPoslovaSaKontrolom25022026.pdf",
        "УО-258/26", "Опште одредбе", SPACED,
        [f"УО-258/26 of 25 February 2026 under {FX} čl. 33a; Službeni glasnik Republike Srpske 18/26 (3. 3. 2026); {FORCE}. "
         "It repeals no earlier act by name.",
         "Kept as printed: single Latin letters inside Cyrillic words (čl. 5 st. 1, čl. 14–16); čl. 13 st. 1 'из члана 12.' without "
         "'ове одлуке'."]),
    "exchange-tariff": decision(
        "odluka-o-jedinstvenoj-tarifi-po-kojoj-se-naplacuju-naknade-od-mjenjaca-koji-obavljaju-mjenjacke-poslove-za-obavljanje-"
        "poslova-agencije-za-bankarstvo-republike-srpske",
        "Одлука о јединственој тарифи по којој се наплаћују накнаде од мјењача који обављају мјењачке послове за обављање послова "
        "Агенције за банкарство Републике Српске", "9/26", "exchange", "2026/02/UO240OdlJedTarifeMjenjaci25122025.pdf",
        "УО-240/25", "", SPACED,
        [f"УО-240/25 of 24 December 2025 under Zakon o Agenciji za bankarstvo Republike Srpske čl. 33, 35 and {FX} čl. 45 st. 7; "
         f"Službeni glasnik Republike Srpske 9/26 (6. 2. 2026), with the Government's consent in 8/26 (3. 2. 2026); {FORCE}."],
        transcription="rs-abrs-9-26-tarifa-mjenjaci.txt"),
    # electronic money
    "emoney-tariff": decision(
        "odluka-o-jedinstvenoj-tarifi-po-kojoj-se-naplacuju-naknade-od-drustava-za-izdavanje-elektronskog-novca-za-obavljanje-"
        "poslova-agencije-za-bankarstvo-republike-srpske",
        "Одлука о јединственој тарифи по којој се наплаћују накнаде од друштава за издавање електронског новца за обављање послова "
        "Агенције за банкарство Републике Српске", "94/24", "emoney", "2024/11/OdlJedTarifaNaknadeZaIzdavElektrNovca14102024.pdf",
        "УО-98/24", "", SPACED,
        [f"УО-98/24 of 14 October 2024 under {LAW} čl. 46 st. 9; Službeni glasnik Republike Srpske 94/24 (1. 11. 2024), with the "
         f"Government's consent in the same issue; {FORCE}.",
         "Kept as printed: the preamble gives the law's gazette as 4/24 (it is 1/24, as čl. 1 says); 'Дистричку', 'у износуи' (čl. 3 "
         "st. 1 tač. 2), 'издавањр' (čl. 3 st. 3)."],
        transcription="rs-abrs-94-24-enovac-tarifa.txt"),
    "emoney-holding": emoney(
        "odluka-o-uslovima-i-postupku-izdavanja-prethodne-saglasnosti-za-sticanje-kvalifikovanog-ucesca-u-drustvima-koja-obavljaju-"
        "djelatnost-izdavanja-elektronskog-novca-u-republici-srpskoj",
        "Одлука о условима и поступку издавања претходне сагласности за стицање квалификованог учешћа у друштвима која обављају "
        "дјелатност издавања електронског новца у Републици Српској",
        "OdlUsloviPostupkaIzdavanjaPrethodneSaglasnostiZaSticanjeKvalifUcescaUDrustvuZaIzdavanjeEnovca29102024.pdf",
        "УО-117/24", "", "ОДЛУКУ", "čl. 18–21",
        ["Kept as printed in čl. 5 (70/26): 'њиховом у власништву', 'ниову', 'намјерава да предложити'."],
        amendments=(amending("70/26", "2026/08/Izm1OdlUsloviPostupkaIzdavanjaPrethodneSaglasnostiZaSticanjeKvalifUcescaUDrustvuZaIzdavanje"
                             "Enovca21072026.pdf", "rs-abrs-70-26-enovac-ucesce-izmjena.txt"),),
        applied="the Одлука о измјенама … (УО-288/26 of 21 July 2026; 70/26, 28. 7. 2026), a two-page scan, transcribed,",
        transcription="rs-abrs-95-24-enovac-ucesce.txt"),
    "emoney-licence": emoney(
        "odluka-o-uslovima-i-postupku-izdavanja-i-prestanka-vazenja-dozvole-za-izdavanje-elektronskog-novca-drustvima-koja-obavljaju-"
        "djelatnost-izdavanja-elektronskog-novca-u-republici-srpskoj",
        "Одлука о условима и поступку издавања и престанка важења дозволе за издавање електронског новца друштвима која обављају "
        "дјелатност издавања електронског новца у Републици Српској",
        "OdlUsloviPostupakIzdDozvoleZaRadDrustvimaZaIzdavanjeEnovca_uRS29102024.pdf", "УО-114/24", "", "ОДЛУКУ", "čl. 22–26",
        ["Kept as printed: čl. 8 st. 2 'у складу са овим законом' (for the law on electronic money)."],
        transcription="rs-abrs-95-24-enovac-dozvola.txt"),
    "emoney-manager": emoney(
        "odluka-o-uslovima-i-postupku-izdavanja-oduzimanja-i-prestanka-vazenja-prethodne-saglasnosti-za-obavljanje-funkcije-"
        "rukovodioca-izdavaoca-elektronskog-novca",
        "Одлука о условима и поступку издавања, одузимања и престанка важења претходне сагласности за обављање функције "
        "руководиоца издаваоца електронског новца", "OdlIzdPrethodneSaglasnostiZaRukovodiocaIzdavENovca29102024.pdf", "УО-115/24",
        "Опште одредбе", "ОДЛУКУ", "čl. 16 and 17", [], transcription="rs-abrs-95-24-enovac-rukovodilac.txt"),
    "emoney-units": emoney(
        "odluka-o-uslovima-i-postupku-izdavanja-saglasnosti-za-osnivanje-poslovne-jedinice-drustvu-za-izdavanje-elektronskog-novca",
        "Одлука о условима и поступку издавања сагласности за оснивање пословне јединице у Републици Српској и изван Републике Српске "
        "друштву за издавање електронског новца са сједиштем у Републици Српској и за оснивање пословне јединице у Републици Српској "
        "друштву за издавање електронског новца са сједиштем у Федерацији Босне и Херцеговине или Брчко Дистрикту Босне и Херцеговине",
        "OdlIzdPrethodneSaglasnostiZaOsnivanjePoslovneJediniceDrustvaZaIzdavanjeEnovca29102024.pdf", "УО-116/24", "Опште одредбе",
        "ОДЛУКУ", "čl. 38, 42 and 43",
        ["The folder name is shortened. Kept as printed: 'Министартсва' (čl. 2 st. 2, čl. 4 st. 2), 'које је намјерава' (čl. 2 st. 5); "
         "čl. 3 st. 5 cites the licence decision (УО-114/24) under another title, 'Одлука о условима и поступку издавања дозволе за "
         "рад друштвима …'. The title printed on the decision has 'сједишем'; the gazette's table of contents 'сједиштем'."],
        transcription="rs-abrs-95-24-enovac-poslovne-jedinice.txt"),
    "emoney-capital": emoney(
        "odluka-o-izracunavanju-kapitala-i-izvjestavanju-o-kapitalu-i-kapitalnom-zahtjevu-drustava-za-izdavanje-elektronskog-novca",
        "Одлука о израчунавању капитала и извјештавању о капиталу и капиталном захтјеву друштава за издавање електронског новца",
        "OdlIzrKapitalaKapitalniZahtjeviDrustvaZaIzdavanjeEnovca29102024.pdf", "УО-108/24", "Предмет Одлуке", SPACED, "čl. 29 st. 8",
        ["The forms after the signature are not ingested: Прилози 1–3 (čl. 2 st. 5), whose rows repeat the conditions of čl. 4, 6 and 7, "
         "and the forms РК and МКЗ (čl. 14). Прилог 1 cites 'Члан 4. став 4.' for the conditions, which 95/24 had in st. 5 and "
         "96/25 moved to st. 3."],
        amendments=(amending("96/25", "2025/11/UO213Izm1OdlIzrKapitalaKapitalniZahtjeviDrustvaZaIzdavanjeEnovca04112025.pdf"),),
        applied="the Одлука о измјенама … (УО-213/25 of 4 November 2025; 96/25, 7. 11. 2025)"),
    "emoney-supervision": emoney(
        "odluka-o-nacinu-provodjenja-nadzora-drustava-za-izdavanje-elektronskog-novca-i-preduzimanju-mjera-nadzora",
        "Одлука о начину провођења надзора друштава за издавање електронског новца и предузимању мјера надзора",
        "OdlNacinProvodjenjaNadzoraDrustavaZaIzdavanjeEnovca29102024.pdf", "УО-109/24", "Опште одредбе", SPACED, "čl. 46 st. 10",
        ["The text layer runs the titles of čl. 1, 12 and 16 into the section titles above them; split. "
         + BROKEN.format("čl. 1 st. 2")],
        sections=True,
        patches=[("\n1. Опште одредбе Опште одредбе\n", "\n1. Опште одредбе\nОпште одредбе\n"),
                 ("\n3. Мјере надзора Мјере надзора\n", "\n3. Мјере надзора\nМјере надзора\n"),
                 ("\n4. Прелазне и завршне одредбе Прелазне и завршне одредбе\n",
                  "\n4. Прелазне и завршне одредбе\nПрелазне и завршне одредбе\n"),
                 ("(у даљем тексту:\nАгенција)", "(у даљем тексту: Агенција)")]),
    "emoney-audit": emoney(
        "odluka-o-obavljanju-spoljne-revizije-drustva-za-izdavanje-elektronskog-novca",
        "Одлука о обављању спољне ревизије друштва за издавање електронског новца",
        "OdlObavljSpoljne-Revizije-DrustvaZaIzdavanjeEnovca29102024.pdf", "УО-110/24", "Предмет одлуке", "ОДЛУКУ", "čl. 36 and 37",
        [BROKEN.format("čl. 1 st. 1"),
         "Kept as printed: 'Закону у о електронском новцу' (čl. 1 st. 3); čl. 10 st. 6 'неправилности из става 4.' (they are in st. 5)."],
        amendments=(amending("96/25", "2025/11/UO211Izm1OdlObavljSpoljne-Revizije-DrustvaZaIzdavanjeEnovca04112025.pdf"),),
        applied="the Одлука о измјенама … (УО-211/25 of 4 November 2025; 96/25, 7. 11. 2025)",
        patches=[("(у даљем тексту:\nОдлука)", "(у даљем тексту: Одлука)")]),
    "emoney-reports": emoney(
        "odluka-o-izvjestajima-koje-drustva-za-izdavanje-elektronskog-novca-dostavljaju-agenciji-za-bankarstvo-republike-srpske",
        "Одлука о извјештајима које друштва за издавање електронског новца достављају Агенцији за банкарство Републике Српске",
        "OdlIzvKojeDostavljajuDrustvaZaIzdavanjeEnovca29102024.pdf", "УО-111/24", "Предмет", SPACED, "čl. 34",
        [BROKEN.format("čl. 1 st. 1"),
         "The Agency's instruction on form and content (čl. 2 st. 3; 3. 12. 2024) and the Excel forms are not ingested."],
        patches=[("(у даљем тексту:\nАгенција)", "(у даљем тексту: Агенција)")]),
    "emoney-governance": emoney(
        "odluka-o-sistemu-upravljanja-i-sistemu-unutrasnjih-kontrola-drustva-za-izdavanje-elektronskog-novca",
        "Одлука о систему управљања и систему унутрашњих контрола друштва за издавање електронског новца",
        "OdlSistemiUpravljanjaUnutrasnjihKontrolaDrustvaZaIzdavanjeEnovca29102024.pdf", "УО-112/24", "Опште одредбе", SPACED,
        "čl. 27 st. 6",
        ["Kept as printed: čl. 1 st. 3 calls the law 'Закон о издавању електронског новца'."]),
    "emoney-outsourcing": emoney(
        "odluka-o-upravljanju-eksternalizacijom-drustava-za-izdavanje-elektronskog-novca",
        "Одлука о управљању екстернализацијом друштава за издавање електронског новца",
        "OdlUpravljanjeEksternalizacijomDrustavaZaIzdavanjeEnovca29102024.pdf", "УО-113/24", "Предмет Одлуке", SPACED, "čl. 39",
        ["Kept as printed: čl. 8 st. 1 tač. 2 cites čl. 3 for the conditions and čl. 4 for the material significance, which are čl. 4 "
         "and 5; slips such as 'екстернизацијом', 'начи спровођења' (čl. 6 st. 4), 'оцјеу' (čl. 10)."],
        amendments=(amending("96/25", "2025/11/UO212Izm1OdlUpravljanjeEksternalizacijomDrustavaZaIzdavanjeEnovca04112025.pdf"),),
        applied="the Одлука о измјенама … (УО-212/25 of 4 November 2025; 96/25, 7. 11. 2025)"),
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
