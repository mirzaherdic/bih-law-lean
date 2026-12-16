#!/usr/bin/env python3
"""Ingests implementing bylaws of the health insurance laws (roadmap phase 4, health insurance sweep, stage 1b; MH-124).

  python3 scripts/corpus/health_insurance_bylaws.py [--offline] [--only SLUG] [--list]

Scope: the main bylaws (rulebooks) of the laws ingested by MH-123/MH-340/MH-341 that are freely available from an
official source. The survey of the four legal orders, with what could not be read and why, is in corpus/SOURCES.md
("Health insurance bylaws (MH-124)").

Sources:
  - RS: the gazette pages of Službeni glasnik Republike Srpske that the Health Insurance Fund of RS (Fond zdravstvenog
    osiguranja Republike Srpske) posts on its page 'Propisi → Pravilnici' (zdravstvo-srpske.org; the page's HTML is
    read through the site's WordPress API, /wp-json/wp/v2/pages/25979, because the page itself answers with an empty
    body to scripts). Each PDF is a page range of the gazette issue with a text layer (Cyrillic, extracted by
    pdf_text.py); it carries other acts before and after, so each act is cut from its enacting sentence ('На основу
    члана …', kept as the entry "preambula") to its signature line ('Број: …'). Amending rulebooks are posted the same
    way and applied by amend.py (edits in scripts/corpus/amendments/rs-<slug>.json), every inserted text checked
    against the amending act's page (labour_bylaws.apply_amendments).
  - state: the act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML).

Forms and lists printed after an act's last article (prilozi, obrasci, the list of medical devices) are not ingested;
each act's notes say so. --offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws as lb  # noqa: E402  (source, cut, joins, corrections, amendments and the build are shared)

FUND = "https://zdravstvo-srpske.org/wp-content/uploads/"
FUND_LIST = "https://zdravstvo-srpske.org/propisi-i-dokumenti/propisi/pravilnici/"
SL = "https://www.sluzbenilist.ba/page/akt/"

RS_SOURCE = ("Text: the gazette pages as posted by the Health Insurance Fund of RS (Fond zdravstvenog osiguranja "
             "Republike Srpske) on its page 'Propisi → Pravilnici' (" + FUND_LIST + ", read through the site's "
             "WordPress API on 2026-12-16). The PDF has a text layer (Cyrillic, extracted by pdf_text.py); the gazette "
             "number and date are those of the page's running header. The PDF holds other acts of the same issue "
             "before and after this one; they are cut off.")
RS_TOC = ("the act lists of Službeni glasnik Republike Srpske 2023–2026 (gazette_toc.py on online.slglasnik.org, read "
          "2026-12-16, MH-124; issues 2024/074 and 104 list no act and were not conclusive)")
RS_LIST = "Amendments: the Fund's page (read 2026-12-16) and " + RS_TOC + " list {}."
SPLIT = "a word the text layer splits with a space"
NUMBER = "a document number the text layer breaks after a hyphen"
HEADER = "the gazette's running header, which the text layer puts inside the paragraph"
LAW_RS = "Zakon o obaveznom zdravstvenom osiguranju (RS; corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju)"


def fund(path: str) -> str:
    """A file under the Fund's uploads folder, its Cyrillic name percent-encoded as urllib needs."""
    return FUND + urllib.parse.quote(path, safe="/")


def rs_act(slug: str, title: str, gazette: str, law: str, path: str, start: str, end: str, notes: list[str],
           **extra) -> dict:
    act = {"jurisdiction": "rs", "slug": slug, "title": title, "gazette": gazette, "law": law, "url": fund(path),
           "start": start, "end": end, "notes": notes[:1] + [RS_SOURCE] + notes[1:]}
    act.update(extra)
    return act


ACTS = [
    rs_act(
        "pravilnik-o-postupku-ostvarivanja-prava-na-zdravstvenu-zastitu-u-republici-srpskoj",
        "Правилник о поступку остваривања права на здравствену заштиту у Републици Српској",
        "Službeni glasnik Republike Srpske 53/25, 105/26", "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 28 st. 3",
        "2025/12/Pravilnik_o_postupku_ostvarivanja_prava_na_zdravstvenu_zatitu_u_Republici_Srpskoj_53_25.pdf",
        "На основу члана 28. став 3. Закона о обавезном здравственом осигурању", "Број: 11/06-505-79/25",
        [
            "Bylaw of the RS Minister of Health and Social Protection under " + LAW_RS + " čl. 28 st. 3 (the procedure "
            "for exercising the right to health care), on a proposal of the Fund's Management Board, 23 June 2025; in "
            "force on the eighth day after publication (čl. 25). Službeni glasnik Republike Srpske 53/25 (24. 6. 2025). "
            "It repealed the rulebook of the same title, 58/24 and 4/25 (čl. 24).",
            "The forms (Прилог 1–5: statement on choosing a doctor, proposal to authorise a doctor, pregnancy booklet, "
            "Болеснички лист, certificate for insured persons staying temporarily in the Republic) are not ingested.",
            "Amended by the Правилник о измјенама и допуни Правилника о поступку остваривања права на здравствену "
            "заштиту у Републици Српској (Službeni glasnik Republike Srpske 105/26, 11. 11. 2026, pp. 6–7; posted by the "
            "Fund; in force on the eighth day after publication, its čl. 8), applied here. Its čl. 5 prints the new čl. "
            "17 st. 3 with 'хигијенско-' at a line end, which the text layer gives as 'хигијенскоепидемиолошке'; read as "
            "'хигијенско-епидемиолошке', as the text it replaces has it.",
            RS_LIST.format("105/26 as the only amending act"),
        ],
        joins=["Право на здравствену заштиту у Републици на терет"],
        corrections=[("по- пуњава", "попуњава")],
        append_to_previous=["2025. године, доноси"],
        amendments=[{"act": "105/26", "file": "105-26.pdf",
                     "url": fund("2026/11/Правилник-о-измјенама-и-допуни-Правилника-о-поступку-остваривања-права-на-"
                                 "здравствену-заштиту-у-Републици-Српској.pdf"),
                     "start": "На основу члана 28. став 3. Закона о обавезном здравственом осигурању",
                     "end": "Број: 11/06-505-161/26"}],
    ),
    rs_act(
        "pravilnik-o-visini-i-nacinu-placanja-participacije",
        "Правилник о висини и начину плаћања партиципације",
        "Službeni glasnik Republike Srpske 112/25, 85/26", "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 49 st. 5",
        "2026/02/Pravilnik_o_visini_i_nacinu_placanja_participacije-1.pdf",
        "На основу чланa 49. став 5. Закона о обавезном здравственом осигурању", "Број: 11/06-505-134/25",
        [
            "Bylaw of the RS Minister of Health and Social Protection under " + LAW_RS + " čl. 49 st. 5 (amount and "
            "manner of paying the co-payment, participacija), on a proposal of the Fund's Management Board, 18 December "
            "2025; in force on 1 January 2026 (čl. 17). Službeni glasnik Republike Srpske 112/25 (23. 12. 2025), pp. "
            "66–68. It repealed the rulebook of the same title, 69/24 and 112/24 (čl. 16).",
            "Amended by the Правилник о измјенама Правилника о висини и начину плаћања партиципације (Službeni glasnik "
            "Republike Srpske 85/26, 9. 9. 2026, p. 9; posted by the Fund; in force on the eighth day after publication, "
            "its čl. 4), applied here: čl. 3 st. 2, čl. 4 and čl. 8 replaced (the fixed maximum of 370 KM per service "
            "becomes half the net lowest wage in the Republic in the previous calendar year).",
            RS_LIST.format("85/26 as the only amending act"),
        ],
        corrections=[("3,00 КМ, 23.12.2025. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 112 67", "3,00 КМ,", HEADER)],
        amendments=[{"act": "85/26", "file": "85-26.pdf",
                     "url": fund("2026/09/Правилник-о-измјенама-Правилника-о-висини-и-начину-плаћања-партиципације.pdf"),
                     "start": "На основу чланa 49. став 5. Закона о обавезном здравственом осигурању",
                     "end": "Број: 11/06-505-140/26"}],
    ),
    rs_act(
        "pravilnik-o-postupku-utvrdjivanja-privremene-sprijecenosti-za-rad",
        "Правилник о поступку утврђивања привремене спријечености за рад",
        "Službeni glasnik Republike Srpske 82/26", "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 76 st. 5",
        "2026/09/Правилник-о-поступку-утврђивања-привремене-спријечености-за-рад-ПРИМЈЕНА-ОД-10.9.2026.pdf",
        "На основу члана 76. став 5. и члана 101. тачка 3) Закона о обавезном здравственом осигурању",
        "Број: 02/002-3673-10/26",
        [
            "Bylaw of the Management Board of the Health Insurance Fund of RS, with the consent of the Minister of Health "
            "and Social Protection, under " + LAW_RS + " čl. 76 st. 5 and čl. 101 tač. 3 (procedure for establishing "
            "temporary inability to work), 30 July 2026; in force on the eighth day after publication (čl. 25); the "
            "Fund's page says it applies from 10 September 2026. Službeni glasnik Republike Srpske 82/26 (2. 9. 2026). "
            "It repealed the rulebook of the same title, 15/26 (čl. 24); procedures begun before it continue under 15/26 "
            "(čl. 23).",
            "The forms and annexes printed after the signature (ПРИЛОГ 1 …) are not ingested.",
            RS_LIST.format("no amending act"),
        ],
        append_to_previous=["Оштра Лука, Нови Град", "Угљевик, Лопаре", "Шековићи, Власеница", "Билећа, Љубиње"],
        corrections=[("меди- цине", "медицине")],
    ),
    rs_act(
        "pravilnik-o-postupku-obavljanja-kontrole-izvrsavanja-zakljucenih-ugovora-i-postupku-zastite-prava-osiguranih-lica",
        "Правилник о поступку обављања контроле извршавања закључених уговора и поступку заштите права осигураних лица",
        "Službeni glasnik Republike Srpske 58/24", "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 47 st. 4",
        "2025/12/Pravilnik_o_postupku_obavljanja_kontrole_izvrsavanja_zakljucenih_ugovora_i_postupku_zastite_prava_"
        "osiguranih_lica.pdf",
        "На основу члана 47. став 4. Закона о обавезном здравственом осигурању", "Број: 11/06-505-89/24",
        [
            "Bylaw of the RS Minister of Health and Social Protection under " + LAW_RS + " čl. 47 st. 4 (control of the "
            "performance of contracts with health care providers and protection of the rights of insured persons), on a "
            "proposal of the Fund's Management Board, 24 June 2024; in force on the eighth day after publication (čl. "
            "15). Službeni glasnik Republike Srpske 58/24 (28. 6. 2024), pp. 17–18. It repealed the rulebook of the same "
            "title, 50/23 (čl. 14).",
            "The form (Прилог 1, Пријава повреде права из здравственог осигурања, čl. 12 st. 2) is not ingested.",
            RS_LIST.format("no amending act"),
        ],
        corrections=[("ин- тернет", "интернет"), ("од 25. ап рила", "од 25. априла", SPLIT),
                     ("zastitnik.prava@ zdravstvo-srpske.org тражити", "zastitnik.prava@zdravstvo-srpske.org тражити",
                      SPLIT),
                     ("zastitnik.prava@ zdravstvo-srpske.org поднијети", "zastitnik.prava@zdravstvo-srpske.org "
                      "поднијети", SPLIT)],
    ),
    rs_act(
        "pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinskih-sredstava",
        "Правилник о условима и поступку за обезбјеђивање медицинских средстава",
        "Službeni glasnik Republike Srpske 14/25, 20/25 (ispravka), 28/26",
        "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 44 st. 12",
        "2025/12/Pravilnik_o_uslovima_i_postupku_-_primjena_od_1.3.2025_compressed.pdf",
        "На основу члана 44. став 12. и члана 101. став 1. тачка 3) Закона о обавезном здравственом осигурању",
        "Број: 02/002-5366-5/24",
        [
            "Bylaw of the Management Board of the Health Insurance Fund of RS, with the consent of the Minister of Health "
            "and Social Protection, under " + LAW_RS + " čl. 44 st. 12 and čl. 101 st. 1 tač. 3 (conditions and "
            "procedure for providing medical devices), 30 December 2024; in force on the eighth day after publication "
            "(čl. 58); the Fund's page says it applies from 1 March 2025. Službeni glasnik Republike Srpske 14/25 (21. 2. "
            "2025). It repealed the rulebook of the same title, 49/23, 73/23 and 95/23 (čl. 57).",
            "The annexes (Прилог 1, the list of medical devices financed from compulsory health insurance; Прилог 2, the "
            "price list; Прилог 3 and 4, the order form and the declaration of a medical device) are not ingested.",
            "The Исправка (Službeni glasnik Republike Srpske 20/25, 6. 3. 2025, p. 46; posted by the Fund) republishes "
            "Прилог 3 (the order form) only, so it changes nothing ingested.",
            "Amended by the Правилник о измјенама Правилника о условима и поступку за обезбјеђивање медицинских средстава "
            "(Službeni glasnik Republike Srpske 28/26, 3. 4. 2026, pp. 92 ff.; posted by the Fund; in force on the eighth "
            "day after publication, its čl. 9): its čl. 1, 2 (first sentence) and 3 replace Прилог 1–3, which are not "
            "ingested; the rest is applied here. Its čl. 6 inserts the new tač. 4 of čl. 49 st. 2 as quoted, "
            "'4) дентална медицинска средства', with no comma; kept so. Its čl. 8 (requests filed on orders issued "
            "before it entered into force are decided under 14/25 and 20/25) is a transitional provision of the "
            "amending rulebook and is not part of this text.",
            RS_LIST.format("20/25 (correction) and 28/26"),
        ],
        append_to_previous=["Брајеву писаћу машину, рачунар", "Цјеновник), који се налази у Прилогу 2",
                            "49/23, 73/23 и 95/23), рок трајања", "- са јавном здравственом установом у складу са законом"],
        corrections=[("11/04- 505-173/24", "11/04-505-173/24", NUMBER)],
        amendments=[{"act": "20/25", "file": "20-25.pdf",
                     "url": fund("2025/12/Ispravka_Pravilnika_o_uslovima_i_postupku_za_obezbjedjivanje_medicinskih_"
                                 "sredstava.pdf")},
                    {"act": "28/26", "file": "28-26.pdf",
                     "url": fund("2026/04/Правилник-о-измјенама-Правилника-о-условима-и-поступку-за-обезбјеђивање-"
                                 "медицинских-средстава.pdf"),
                     "start": "На основу члана 44. став 12. и члана 101. став 1. тачка 3)",
                     "end": "Број: 02/002-884-4/26"}],
    ),
    rs_act(
        "pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinske-rehabilitacije",
        "Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације",
        "Službeni glasnik Republike Srpske 69/24, 53/26", "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 43 st. 7",
        "2025/12/Pravilnik_o_uslovima_i_postupku_za_obezbjedjivanje_medicinske_rehabilitacije.pdf",
        "На основу члана 43. став 7. и члана 101. тачка 3) Закона о обавезном здравственом осигурању",
        "Број: 02/002-2259-2/24",
        [
            "Bylaw of the Management Board of the Health Insurance Fund of RS, with the consent of the Minister of Health "
            "and Social Protection, under " + LAW_RS + " čl. 43 st. 7 and čl. 101 tač. 3 (conditions and procedure for "
            "providing medical rehabilitation), 19 June 2024; in force on the eighth day after publication (čl. 19). "
            "Službeni glasnik Republike Srpske 69/24 (6. 8. 2024). It repealed the rulebook of the same title, 49/23 "
            "(čl. 18).",
            "The annexes (Прилог 1, the list of diseases, conditions and consequences of injury; Прилог 2, the proposal "
            "form) are not ingested.",
            "Amended by the Правилник о измјенама и допунама Правилника о условима и поступку за обезбјеђивање "
            "медицинске рехабилитације (Službeni glasnik Republike Srpske 53/26, 12. 6. 2026, pp. 24 ff.; posted by the "
            "Fund; in force on the eighth day after publication, its čl. 6), applied here; the replacement of Прилог 1 "
            "and 2 (its čl. 1 and 2) is not ingested. The new čl. 16a quotes the gazette title with the marks "
            "'(̔Службени гласник Републике Српске’' in the text layer; written with the quotation marks the rest of the "
            "act uses.",
            RS_LIST.format("53/26 as the only amending act"),
        ],
        corrections=[("11/04- 505-100/24", "11/04-505-100/24", NUMBER)],
        amendments=[{"act": "53/26", "file": "53-26.pdf",
                     "url": fund("2026/06/Правилник-о-измјенама-и-допунама-Правилника-о-условима-и-поступку-за-"
                                 "обезбјеђивање-медицинске-рехабилитације-1.pdf"),
                     "start": "На основу члана 43. став 7. и члана 101. тачка 3)", "end": "Број: 02/002-2163-7/26"}],
    ),
    {
        "jurisdiction": "state",
        "slug": "pravilnik-o-nacinu-ostvarivanja-zdravstvenog-osiguranja-osoba-kojima-je-priznata-medjunarodna-zastita-"
                "u-bosni-i-hercegovini",
        "title": "Pravilnik o načinu ostvarivanja zdravstvenog osiguranja osoba kojima je priznata međunarodna zaštita u "
                 "Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 16/17, 17/26",
        "law": "Zakon o azilu (state) čl. 78 st. 1 tač. f, čl. 81 st. 4",
        "url": SL + "uyqKHj5Qttk=",
        "start": "Na osnovu člana 4. i člana 12. stav (1) tačka 12) Zakona o ministarstvima",
        "end": "Broj 01-02-2-367-1/17",
        "amendments": [{"act": "17/26", "file": "17-26.html", "url": SL + "0EksmkPE2ts="}],
        "notes": [
            "Bylaw of the Ministry for Human Rights and Refugees of BiH under the Zakon o azilu (Službeni glasnik BiH "
            "11/16, 16/16) čl. 78 st. 1 tač. f and čl. 81 st. 4, and the Zakon o ministarstvima i drugim organima uprave "
            "BiH and Zakon o upravi, 10 February 2017; in force on the eighth day after publication (čl. 14 st. 1). "
            "Službeni glasnik BiH 16/17 (7. 3. 2017). It repealed the Pravilnik o načinu ostvarivanja zdravstvenog "
            "osiguranja i zdravstvene zaštite osoba kojima je priznata međunarodna zaštita u Bosni i Hercegovini (54/10; "
            "čl. 14 st. 2). The state has no health insurance law (corpus/SOURCES.md, 'Health insurance laws (MH-123)'): "
            "this rulebook makes the Ministry the payer of contributions for refugees and persons under subsidiary "
            "protection to the health insurance funds of RS, FBiH (cantonal institutes) and Brčko District, whose laws "
            "then govern their rights (čl. 5, 6).",
            "Text: the act page of Službeni glasnik BiH on sluzbenilist.ba (free HTML).",
            "Amended by the Pravilnik o dopuni … (Službeni glasnik BiH 17/26, 3. 3. 2026; act page on sluzbenilist.ba; in "
            "force 'osam dana od dana objavljivanja', its čl. 2), applied here. Its čl. 1 adds 'Zavodu zdravstvenog "
            "osiguranja i reosiguranja Federacije Bosne i Hercegovine' in čl. 6 st. 1 after the words 'Fondu "
            "zdravstvenog osiguranja Republike Srpske', while čl. 6 st. 1 reads 'Fondu za zdravstveno osiguranje "
            "Republike Srpske'; the words are added after that phrase, as written, with no comma (a reading: the "
            "amending act adds no punctuation).",
            "Amendments: the act lists of Službeni glasnik BiH 2009–2026 (gazette_toc.py --match ZDRAVSTVEN, read "
            "2026-12-16, MH-124) list 54/10, 16/17 and 17/26 and no other act on the health insurance of persons under "
            "international protection; issues whose page lists no act and whose PDF was not conclusive (0–13 a year) "
            "are not covered.",
            "Kept as published: čl. 7 st. 1 'stranca iz člana 2.' (čl. 2 is the gender clause; the persons are listed "
            "in čl. 3); čl. 5 st. 2 'ovoga član'; čl. 7 st. 5 'iz član 3.'.",
        ],
    },
]


MIXED = re.compile(r"\w*(?:[a-zA-Z][а-яА-ЯјЈђЂљЉњЊћЋџЏ]|[а-яА-ЯјЈђЂљЉњЊћЋџЏ][a-zA-Z])\w*")
# A whole word in Latin letters that all have a Cyrillic twin ('je' in 'којe je почело'), between Cyrillic words.
LATIN_TWIN = re.compile(r"(?<=\w )[aeojcpxyAEOJKMHCPTX]+(?= [а-яјђљњћџА-Я])")


def note_mixed_script(act: dict) -> None:
    """Cyrillic words with Latin letters of the same shape (Latin 'o', 'a', 'e', 'j' in 'Oсигураник', 'чланa', 'je'), as
    the text layer has them: kept (corpus/README.md: text as published), and listed in meta.json so a reader searching
    the text knows (as rs_capital.py did for 'мјесецi')."""
    base = lb.folder(act)
    words = []
    for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines():
        a = json.loads(line)
        for p in a["paragraphs"]:
            words += [f"{a['article']} '{w}'" for w in MIXED.findall(p) + LATIN_TWIN.findall(p)]
    if not words:
        return
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["notes"].append("Cyrillic words with Latin letters of the same shape in the text layer, kept as published: "
                         + ", ".join(words) + ".")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the cut-out lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        if args.list:
            print("\n".join(lb.cut(act, lb.text_lines(act, lb.source(act, args.offline)))))
            continue
        lb.build(act, args.offline)
        note_mixed_script(act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
