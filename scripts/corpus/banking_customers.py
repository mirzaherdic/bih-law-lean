#!/usr/bin/env python3
"""Ingests the FBiH Banking Agency's acts on credit, customers, complaints and the ombudsman (MH-3135).

  python3 scripts/corpus/banking_customers.py [--offline] [--only KEY]

Sixteen acts of the Upravni odbor of the Agencija za bankarstvo Federacije Bosne i Hercegovine, each from the Agency's
own PDF on fba.ba (text layer, Bosnian): Službene novine Federacije BiH has no free act text. ACTS below gives each act's
gazette issue, file and repairs; corpus/sources/fbih--banking.md says what was searched and what was not found.

The build is procurement.build_act (rank "bylaw"). What a PDF's layout did to the text is undone by "repairs", a list of
operations on the lines pdf_text gives, each of which must match exactly once (or the run stops):

  ("join", START)              the line that starts with START continues the line above (a line broken after "broj:")
  ("split", TITLE, NEXT)       a line "TITLE NEXT …": the article's title printed on the line of its first sentence
  ("sub", OLD, NEW)            OLD, inside a line, is replaced by NEW ("\\n" in NEW starts a new line)
  ("after", START, [LINES])    lines added below the line that starts with START (a formula set as a picture)
  ("cut", FIRST, N, [LINES])   the first N lines from the line that equals FIRST are replaced by LINES

"annexes" are functions from the act's lines to its entries after the articles. Amendments are applied by amend.py
(scripts/corpus/amendments/fbih-<slug>.json), every inserted text looked up in the amending act.
--offline re-splits the originals already downloaded to corpus/fbih/<slug>/raw/.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws  # noqa: E402  (routes labour_bylaws.fetch to a fetch that verifies fba.ba's certificate)
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

FBA = banking_bylaws.FBA
TOC = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-3135)"
SCOPE = banking_bylaws.FBA_SCOPE
SCOPE_ALL = ("Act of the Upravni odbor of the Agencija za bankarstvo Federacije Bosne i Hercegovine (Zakon o Agenciji za "
             "bankarstvo FBiH 75/17 čl. 5 st. 1 tač. h, čl. 19 st. 1). It reaches beyond banks: {}.")
LISTS = ("Amendments: the act lists of Službene novine FBiH 2014–2026 (gazette_toc.py --gazette fbih, issuing body Agencija za "
         "bankarstvo FBiH, 302 acts, read 2027-01-01 up to issue 100/26, MH-3135; issues 2018/090, 2019/059, 2019/061, 2022/004 "
         "and 2022/005 were not conclusive) list {}.")
SOURCE = ("Text: the Agency's PDF of the act as adopted by its Upravni odbor (fba.ba, {}; text layer, Bosnian), not the gazette "
          "page: Službene novine Federacije BiH has no free act text. Not compared with the gazette.")
LOOKALIKE = str.maketrans("јаеосрхЈАЕОСРХМТКВН", "jaeocpxJAEOCPXMTKBH")


def repair(act: dict, lines: list[str]) -> tuple[list[str], list[str]]:
    """Applies the act's "repairs"; returns the lines and the notes on them."""
    joins, splits, subs, added = [], [], [], []

    def one(test, what: str) -> int:
        hits = [i for i, line in enumerate(lines) if test(line)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: {what!r} found {len(hits)} times")
        return hits[0]

    for op, *args in act.get("repairs", []):
        if op == "join":
            i = one(lambda line: line.startswith(args[0]), args[0])
            joins.append(f"{lines[i - 1][-20:]!r} + {args[0][:20]!r}")
            lines[i - 1:i + 1] = [lines[i - 1] + " " + lines[i]]
        elif op == "split":
            i = one(lambda line: line.startswith(args[0] + " " + args[1]), args[0])
            lines[i:i + 1] = [args[0], lines[i][len(args[0]) + 1:]]
            splits.append(args[0])
        elif op == "sub":
            i = one(lambda line: args[0] in line, args[0])
            if lines[i].count(args[0]) != 1:
                raise SystemExit(f"{act['slug']}: {args[0]!r} twice in a line")
            lines[i:i + 1] = lines[i].replace(args[0], args[1]).split("\n")
            if args[0].strip() != args[1].replace("\n", " ").strip():
                subs.append(f"{args[0]!r} → {args[1]!r}")
        elif op == "after":
            i = one(lambda line: line.startswith(args[0]), args[0])
            lines[i + 1:i + 1] = args[1]
            added += args[1]
        elif op == "cut":
            i = lines.index(args[0])
            lines[i:i + args[1]] = args[2]
            added += args[2]
        else:
            raise SystemExit(f"unknown repair {op!r}")
    notes = []
    if joins:
        notes.append(f"Lines the PDF breaks inside a sentence joined ({len(joins)}×): " + "; ".join(joins) + ".")
    if splits:
        notes.append("Titles the PDF prints on the line of the article's first sentence split off as its heading: "
                     + "; ".join(splits) + ".")
    if subs:
        notes.append("Layout of the PDF repaired (a space inside a number, a hyphen lost at a line end): " + "; ".join(subs) + ".")
    if added:
        notes.append("Formulas, which the PDF's text layer scatters or omits, read from a rendering of the page and written on "
                     "one line in their place: " + "; ".join(f"'{a}'" for a in added) + ".")
    return lines, notes


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, banking_bylaws.source(act, offline))
    twins = []

    def latin(m: "re.Match") -> str:
        word = m.group(0)
        if not re.search("[a-zA-ZčćžšđČĆŽŠĐ]", word) or not re.search("[ј-џЀ-ӿ]", word):
            return word
        twins.append(word)
        return word.translate(LOOKALIKE)
    lines = [re.sub(r"\w+", latin, line) for line in lines]
    lines, notes = repair(act, lines)
    if twins:
        notes.append("Cyrillic letters inside Latin words replaced by the Latin letters they look like: "
                     + ", ".join(sorted(set(twins))) + ".")
    act["_annexes"] = [annex(lines) for annex in act.get("annexes", [])]
    return lines, notes


def fix(act: dict, articles: list[dict]) -> list[str]:
    articles += act["_annexes"]
    return []


def between(lines: list[str], first: str, last: str) -> list[str]:
    """The lines from the one that starts with `first` to the one that starts with `last`, both included."""
    i = next(k for k, line in enumerate(lines) if line.startswith(first))
    j = next(k for k in range(i, len(lines)) if lines[k].startswith(last))
    return lines[i:j + 1]


CONTINUES = re.compile(r"(•|- |\d\) [a-zčćžšđ]|t\(0\) =|t\(k\) =|dat\(|d/t =|NNTk ×|∑|EKS = |DIKk = |DTNDk = |pri čemu je)")


def methodology(lines: list[str]) -> dict:
    """The Metodologija of the effective interest rate decision (čl. 4: 'sastavni dio ove odluke')."""
    body = between(lines, "Metodologija za obračun i iskazivanje", "- Plan isplate depozita, Obrazac 2.")
    paragraphs: list[str] = []
    for line in body[1:]:
        if CONTINUES.match(line):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    return {"article": "Metodologija", "heading": body[0], "paragraphs": paragraphs}


CATEGORIES = ("Makroekonomski faktori", "Lanac snabdijevanja", "Troškovi energije", "Administrativne barijere", "Ostali faktori")


def indicators(lines: list[str]) -> dict:
    """Prilog 1 of the support measures decision: 14 indicators, one table row per line."""
    body = between(lines, "Prilog 1. Indikatori povećane", "- Prekid obavljanja transakcija")
    rows, category, cells = [], "", []
    for line in body[3:]:
        for name in CATEGORIES:
            if line.startswith(name):
                category, line = name, line[len(name):].strip()
        m = re.match(r"(\d{1,2})(?: (.+))?$", line)
        if m and int(m[1]) == len(rows) + 1:
            cells = [f"{m[1]}.", "–" if m[1] == "14" else category] + ([m[2]] if m[2] else [])
            rows.append(cells)
        elif line:
            cells.append(line)
    rows[13][2:4] = [" ".join(rows[13][2:4])]   # the indicator's name runs over two lines
    rows[13][3:] = [" ".join(rows[13][3:])]
    if len(rows) != 14 or any(len(row) != 4 for row in rows):
        raise SystemExit(f"Prilog 1: rows {[len(row) for row in rows]}")
    header = "Br. | Kategorija indikatora | Indikator | Opis / način procjene"
    return {"article": "Prilog 1", "heading": body[0].removeprefix("Prilog 1. "),
            "paragraphs": [header] + [" | ".join(row) for row in rows]}


def declaration(lines: list[str]) -> dict:
    """The form of the declaration of assets (čl. 5: 'sastavni dio ove odluke')."""
    paragraphs: list[str] = []
    for line in between(lines, "1. Naziv banke:", "Potpis:"):
        if re.match(r"[a-f]\) ", line):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    return {"article": "Obrazac", "heading": "Izjava o imovinskom stanju", "paragraphs": paragraphs}


def act(slug: str, title: str, gazette: str, date: str, path: str, end: str, notes: list[str], **more) -> dict:
    issue = re.match(r"\d+/\d+", gazette)[0]
    below = more.pop("title_below", True)
    layout = {"title_below": True} if below else {}
    start = more.pop("start", "Na osnovu")
    if start == "Na osnovu":
        layout["preamble_start"] = start
        more.setdefault("drop", [(more.pop("act_word", "ODLUKU"), more.pop("first", "Član 1."))])
    source = more.pop("source", SOURCE.format(path))
    return {"jurisdiction": "fbih", "rank": "bylaw", "slug": slug, "title": title,
            "gazette": "Službene novine Federacije BiH " + gazette,
            "published": {"issue": issue, "date": date, "source": TOC}, "url": FBA + path, "read": read, "fix": fix,
            "start": start, "end": end, "layout": layout, "amendments": more.pop("amendments", []),
            "notes": [notes[0], source, *notes[1:]], **more}


CREDIT_LAW = "Zakon o bankama 27/17"
USERS_LAW = "Zakon o zaštiti korisnika finansijskih usluga 31/14"

ACTS = {
    "documentation": act(
        "odluka-o-uslovima-za-dokumentovanje-digitalizaciju-i-automatizaciju-kreditnih-aktivnosti-banke",
        "Odluka o uslovima za dokumentovanje, digitalizaciju i automatizaciju kreditnih aktivnosti banke",
        "85/23", "2023-11-03", "/upload/docs/1_odluka_o_usl_za_dok_digit_i_autom_kred_aktivnosti_za_uo_bos_27_10_23_GPP.pdf",
        "Broj: U.O.-16-04/23",
        ["Decision of 27 October 2023 (broj U.O.-16-04/23) under " + CREDIT_LAW + " čl. 81 st. 14, " + USERS_LAW + " čl. 16 st. 7 "
         "and Zakon o zaštiti žiranata 100/13 čl. 13; in force on the eighth day after publication, applied from 30. 6. 2024. It "
         "ends the decisions on documenting credit activity 3/03 and 23/14 and on assessing creditworthiness 23/14 (čl. 10).",
         SCOPE, "The Agency's page titles it '… dokumentiranje …'; the act itself has 'dokumentovanje'.",
         LISTS.format("no act amending or repealing it")],
        first="I. OPĆE ODREDBE",
        repairs=[("join", "27/17), člana 16. stav (7)"), ("join", "Odluka o kupoprodaji) i odredbama"),
                 ("join", "Agencija) izdala bankarsku")]),
    "credit-framework": act(
        "odluka-o-uspostavljanju-okvira-za-pracenje-kreditne-aktivnosti-banke-i-mjerama-usmjerenim-na-duznike",
        "Odluka o uspostavljanju okvira za praćenje kreditne aktivnosti banke i mjerama usmjerenim na dužnike",
        "100/25", "2025-12-31", "/upload/docs/2_odluka_bbm_23_12_25_za_uo_bos_D5u.pdf", "Broj: U.O.-42-04/25",
        ["Decision of 23 December 2025 (broj U.O.-42-04/25) under " + CREDIT_LAW + " čl. 80, 81 and 130: the loan-to-value, "
         "loan-to-income, debt-to-income and debt-service-to-income ratios and the limits on non-purpose loans to natural persons "
         "(čl. 10: ten years, 50.000 KM).", SCOPE,
         "In the formulas 'Lc', 'Vc', 'Ia' and 'Im' carry a subscript index, written on the line.",
         LISTS.format("no act amending or repealing it")],
        repairs=[("join", "Agencija) može donijeti"), ("sub", "loan-tovalue", "loan-to-value"),
                 ("sub", "loan-to-valuecurrent", "loan-to-value-current"), ("sub", "loan-toincome", "loan-to-income"),
                 ("sub", "loan- to-income", "loan-to-income"), ("sub", "debt-toincome", "debt-to-income"),
                 ("sub", "debt-serviceto-income", "debt-service-to-income"),
                 ("cut", "𝐿𝑇𝑉 − 𝑂 =", 2, []), ("cut", "𝐿𝑇𝑉 − 𝐶 =", 2, []), ("cut", "𝐷𝑇𝐼 − 𝑂 =", 4, []),
                 ("cut", "𝐷𝑆𝑇𝐼 − 𝑂 =", 2, []),
                 ("after", "(1) Omjer kredita i vrijednosti kolaterala kod odobravanja ili LTV-O", ["LTV-O = L / V"]),
                 ("after", "(1) Tekući omjer kredita i vrijednosti kolaterala ili LTV-C", ["LTV-C = Lc / Vc"]),
                 ("after", "Omjer kredita i raspoloživog dohotka kod odobravanja ili LTI-O", ["LTI-O = L / Ia"]),
                 ("after", "(1) Omjer ukupnog duga i raspoloživog dohotka kod odobravanja ili DTI-O", ["DTI-O = D / Ia"]),
                 ("after", "(1) Omjer otplate duga i raspoloživog dohotka kod odobravanja ili DSTI-O",
                  ["DSTI-O = DS / Im"])]),
    "sale-of-placements": act(
        "odluka-o-kupoprodaji-plasmana-banke", "Odluka o kupoprodaji plasmana banke",
        "81/17, 86/20, 35/25", "2017-10-20", "/upload/docs/odluka_o_kupoprodaji_plasmana_banke_nesl_pr_tekst_final_kH2.pdf",
        "PRILOG 1.",
        ["Decision of 13 October 2017 (81/17) amended by 86/20 (27. 11. 2020) and 35/25 (14. 5. 2025), under " + CREDIT_LAW + ".",
         "Neslužbeno prečišćeni tekst of the Agency: its text was compared word by word with the Agency's PDF of the decision as "
         "first published (/images/banke_podzakonski_2/11_odluka_o_kupoprodaji_plasmana_bos.pdf) and with the two amending decisions; "
         "every difference follows from them, except spelling ('donijeti će' for 'donijet će') and spacing (MH-3135). It prints no "
         "preamble.", SCOPE,
         "čl. 7 cites 'članom 1 0.' and 'članu 1 1.' (the numbers printed with a space): written 10. and 11.",
         "Kept as printed: 'Nominalnu knjigovodstvena vrijednost' (čl. 2 st. 1 tač. e).",
         "Prilog 1 (the form of the request for the Agency's consent) and Prilog 2 (the form of the report on the sale) are tables to "
         "be filled in and are not ingested.",
         LISTS.format("86/20 and 35/25 as the only acts amending it and none repealing it")],
        start="1. OPĆE ODREDBE",
        source="Text: the consolidated text on the Agency's page (fba.ba, PDF with a text layer, Bosnian), labelled 'Neslužbeno "
               "prečišćeni tekst'. Not compared with the gazette, which has no free act text.",
        also=[FBA + "/images/banke_podzakonski_2/11_odluka_o_kupoprodaji_plasmana_bos.pdf",
              FBA + "/upload/docs/3_odluke_o_izmjeni_i_dopuni_odluke_o_kupoprod_plasm_banke_19_11_20_bos_M5t.pdf",
              FBA + "/upload/docs/3_odluka_o_izm_odluke_o_kupoprodaji_plasm_banke_za_uo_bos_aAg.pdf"],
        consolidated=True,
        consolidation={"status": "unofficial", "by": "Agencija za bankarstvo Federacije Bosne i Hercegovine",
                       "by_bs": "Agencija za bankarstvo Federacije Bosne i Hercegovine",
                       "label": "Neslužbeno prečišćeni tekst",
                       "evidence": "Neslužbeno prečišćeni tekst of the Agency"},
        repairs=[("sub", "članom 1 0. ove", "članom 10. ove"), ("sub", "članu 1 1. ove", "članu 11. ove"),
                 ("sub", "prodavca . Ugovorom", "prodavca. Ugovorom")]),
    "bank-secrecy": act(
        "odluka-o-izuzecima-od-cuvanja-bankarske-tajne", "Odluka o izuzecima od čuvanja bankarske tajne",
        "81/17", "2017-10-20", "/images/banke_podzakonski_2/15_odluka_o_izuzecima_od_cuvanja_bank_tajne_bos.pdf",
        "Broj: U.O.-08-16/17",
        ["Decision of 13 October 2017 (broj U.O.-08-16/17) under " + CREDIT_LAW + " čl. 104 and 248: customer data given to third "
         "persons with the customer's consent, to a credit bureau and after the customer's death. In force 'osam dana od dana "
         "objavljivanja' (čl. 6).", SCOPE, LISTS.format("no act amending or repealing it")],
        title_below=False),
    "effective-interest-rate": act(
        "odluka-o-jedinstvenom-nacinu-obracuna-i-iskazivanja-efektivne-kamatne-stope-na-kredite-i-depozite",
        "Odluka o jedinstvenom načinu obračuna i iskazivanja efektivne kamatne stope na kredite i depozite",
        "81/17", "2017-10-20", "/images/banke_podzakonski_2/19_odluka_o_jedinstvenom_obracunu_eks_na_kredite_i_depo_bos.pdf",
        "Broj: U.O.-08-20/17",
        ["Decision of 13 October 2017 (broj U.O.-08-20/17) under " + CREDIT_LAW + " čl. 114 and 248, Zakon o mikrokreditnim "
         "organizacijama 59/06 čl. 17 and " + USERS_LAW + " čl. 11; in force on the eighth day after publication. It ends the "
         "decision of the same title 48/12 (consolidated) and 23/14, except its čl. 17 for the reports of čl. 10 st. 2.",
         SCOPE_ALL.format("it binds microcredit organisations too (čl. 1)"),
         "The Metodologija, which čl. 4 makes part of the decision, is the entry 'Metodologija' after the articles. Its Obrazac 1 "
         "(Plan otplate kredita) and Obrazac 2 (Plan isplate depozita) are empty tables whose columns the Metodologija describes in "
         "parts IV and V: not ingested.",
         "In the formulas the index of NNTk, DIKk, IKk, DTNDk and TNDk is a subscript, the exponent is written after '^', and a "
         "fraction with '/'. Kept as printed: part IV tač. 14 refers to 'tački 1.'; 'UDTNDk =∑k DTNDk' in tač. 15.",
         LISTS.format("no act amending or repealing it")],
        annexes=[methodology],
        repairs=[("join", "Zakona o bankama („Službene novine"), ("split", "Pojmovi", "Pojedini izrazi"),
                 ("split", "Metodologija izračuna efektivne kamatne stope", "Elementi za izračun"),
                 ("join", "48/12-prečišćen tekst i 23/14), osim"), ("join", "Odluka)."),
                 ("after", "13) U kolonu \"Diskontovani neto", ["NNTk × (1 + GKS/100)^(-(d/t))"]),
                 *[("cut", "𝑑 𝑡", 6, ["d/t = [(yyyy(0).12.31. - dat(0)) / t(0)] + [yyyy(k) - yyyy(0) - 1] + "
                                      "[(dat(k) - (yyyy(k) - 1).12.31.) / t(k)]"])] * 2,
                 ("sub", " t(k) = 1+yyyy(k).12.31.-yyyy(k).01.01. pri čemu je dat(0) - datum 0-tog perioda dat(k)",
                  "\nt(k) = 1+yyyy(k).12.31.-yyyy(k).01.01.\npri čemu je\ndat(0) - datum 0-tog perioda\ndat(k)"),
                 ("sub", " t(k) = 1+yyyy(k).12.31.-yyyy(k).01.01. dat(0) - datum 0-tog perioda dat(k)",
                  "\nt(k) = 1+yyyy(k).12.31.-yyyy(k).01.01.\ndat(0) - datum 0-tog perioda\ndat(k)"),
                 ("after", "Otplatni plan završava redom", ["∑k [NNTk × (1 + GKS/100)^(-(d/t))] = 0."]),
                 ("after", "Dobivena godišnja stopa u procentu", ["EKS = GKS × UDIK / (UDIK - UDTND)"]),
                 ("after", "14. \"Diskontovane isplate", ["DIKk = [(IKk) × (1 + GKS/100)^(-(d/t))]"]),
                 ("after", "15. \"Diskontovani tokovi", ["DTNDk = [(TNDk) × (1 + GKS/100)^(-(d/t))]"]),
                 ("after", "13. U kolonu \"Diskontovani neto", ["NNTk × (1 + EKS/100)^(-(d/t))"]),
                 ("after", "Plan isplate depozita završava", ["∑k [NNTk × (1 + EKS/100)^(-(d/t))] = 0."])]),
    "guarantors": act(
        "odluka-o-uslovima-i-nacinu-postupanja-po-zahtjevu-ziranta-za-oslobadjanje-od-obaveze-jemstva",
        "Odluka o uslovima i načinu postupanja po zahtjevu žiranta za oslobađanje od obaveze jemstva",
        "31/18", "2018-04-25",
        "/images/banke_podzakonski_2/05_odluka_o_usl_i_nacinu_post_po_zaht_ziran_za_osl_od_jemstva_-_16_04_18_bos.pdf",
        "Broj: U.O.-19-05/18",
        ["Decision of 16 April 2018 (broj U.O.-19-05/18) under Zakon o zaštiti žiranata u Federaciji Bosne i Hercegovine 100/13 čl. "
         "36. In force 'osam dana od dana objavljivanja' (čl. 10). It ends the decision of the same title 23/14, 62/14 (čl. 9).",
         SCOPE_ALL.format("the creditor may be a bank, a microcredit organisation or a leasing company (čl. 1)"),
         "Kept as printed: 'oslobadanje' (čl. 1), 'Agencija se dostavlja strankama' (čl. 6), 'poduzmanje' (čl. 8).",
         LISTS.format("no act amending or repealing it")],
        title_below=False),
    "information-sheet": act(
        "odluka-o-dodatnim-elementima-standardnog-informacionog-lista",
        "Odluka o dodatnim elementima standardnog informacionog lista",
        "73/25", "2025-09-24", "/upload/docs/odluka_o_dodatnim_elem_stand_inf_lista_final_16_09_25_bos_Ujb.pdf",
        "Broj: U.O.-38-05/25",
        ["Decision of 16 September 2025 (broj U.O.-38-05/25) under " + USERS_LAW + " čl. 15 st. 4; in force on the eighth day after "
         "publication, applied from 31. 3. 2026 (čl. 4).",
         SCOPE_ALL.format("it binds banks, microcredit organisations and lessors (čl. 1)"),
         LISTS.format("no act amending or repealing it")]),
    "financial-inclusion": act(
        "odluka-o-mjerama-za-jacanje-finansijske-inkluzije-i-odrzivog-poslovanja-banke",
        "Odluka o mjerama za jačanje finansijske inkluzije i održivog poslovanja banke",
        "91/26, 100/26", "2026-11-18",
        "/upload/docs/odluka_o_mjerama_za_jacanje_finansijske_inkluzije_i_odrzivog_poslovanja_banke_xgm.pdf",
        "Broj: U.O.-51-02/26",
        ["Decision of 5 November 2026 (broj U.O.-51-02/26) under " + CREDIT_LAW + ", 22/25, 59/26 čl. 79, 80, 81 and 111; in force on "
         "the eighth day after publication, applied from 28. 2. 2027. It then ends the decision of the same title 85/23 "
         "(corpus/fbih/odluka-o-mjerama-za-jacanje-finansijske-inkluzije-i-odrzivog-poslovanja-banke-85-23), which applies until that "
         "day.", "The Ispravka of 14 December 2026 (broj 01-7893/26) is applied: čl. 10 st. 3 has 28.02.2027. instead of 31.03.2027. "
         "Its issue, 100/26, is the one the Agency's page gives (documentation/tier2/mh-2793.md); the act list of that issue, read "
         "2027-01-01, has no line for it.",
         SCOPE, LISTS.format("no other act amending or repealing it")],
        amendments=[{"act": "100/26", "file": "100-26.pdf",
                     "url": FBA + "/upload/docs/ispravka_odluke_o_mjerama_za_jacanje_finansijske_inkluzije_i_odrzivog_"
                            "poslovanja_banke_ChF.pdf"}],
        repairs=[("join", "27/17, 22/25 i 59/26)"), ("join", "Zakona o zaštiti korisnika finansijskih usluga."),
                 ("join", "85/23).")]),
    "financial-inclusion-2023": act(
        "odluka-o-mjerama-za-jacanje-finansijske-inkluzije-i-odrzivog-poslovanja-banke-85-23",
        "Odluka o mjerama za jačanje finansijske inkluzije i održivog poslovanja banke",
        "85/23", "2023-11-03", "/upload/docs/2_odluka_o_mjerama_za_jacanje_fin_inkl_i_odr_poslovanja_za_uo_bos_27_10_23_6t3.pdf",
        "Broj: U.O.-16-05/23",
        ["Decision of 27 October 2023 (broj U.O.-16-05/23) under " + CREDIT_LAW + " čl. 79, 80, 81 and 111; applied from 31. 3. 2024 "
         "(čl. 11). It ends on 28. 2. 2027, when the decision of the same title 91/26 begins to apply "
         "(corpus/fbih/odluka-o-mjerama-za-jacanje-finansijske-inkluzije-i-odrzivog-poslovanja-banke, čl. 10 st. 2 and 3): until then "
         "this is the text that applies.", SCOPE,
         LISTS.format("91/26 as the act that ends it and no act amending it")],
        repairs=[("join", "27/17), čl. 5. stav (1)"), ("join", "Zakona o zaštiti korisnika finansijskih usluga.")]),
    "support-measures": act(
        "odluka-o-posebnim-mjerama-za-podrsku-klijentima-banke-u-uslovima-vanjskih-poremecaja",
        "Odluka o posebnim mjerama za podršku klijentima banke u uslovima vanjskih poremećaja",
        "47/26", "2026-06-24",
        "/upload/docs/odluka_o_posebnim_mjerama_za_podrsku_klijentima_banke_u_uslovima_vanjskih_poremecaja_bos_hhb.pdf",
        "Broj: U.O. -48-01/26",
        ["Decision of 22 June 2026 (broj U.O.-48-01/26) under " + CREDIT_LAW + ", 22/25 čl. 80 st. 5 and čl. 81 st. 15; in force on the "
         "day after publication (čl. 13), until the Agency revokes it (čl. 12).", SCOPE,
         "Prilog 1 (čl. 10 st. 5) is the entry 'Prilog 1' after the articles, one table row per line with the cells separated by ' | '. "
         "The number, printed between the category and the indicator, is the first cell with a full stop added, and the category, "
         "printed once for its rows, is repeated in each; row 14 stands outside the five categories (its cell is empty, '–').",
         LISTS.format("no act amending or repealing it")],
        act_word="ODLUKU O POSEBNIM MJERAMA", annexes=[indicators],
        repairs=[("join", "27/17 i 22/25), čl. 5."), ("join", "a) i h) i 12. stav (1)"), ("join", "FBiH), a odnose se na:"),
                 ("join", "Odluke o izračunavanju kapitala banke i/ili"), ("join", "(2) i (3) ovog člana smatra kršenjem")]),
    "complaints": act(
        "odluka-o-uslovima-i-nacinu-podnosenja-prigovora-klijenata-i-postupanje-subjekata-bankarskog-sistema-i-agencije-za-"
        "bankarstvo",
        "Odluka o uslovima i načinu podnošenja prigovora klijenata i postupanje subjekata bankarskog sistema i Agencije za "
        "bankarstvo Federacije Bosne i Hercegovine",
        "46/23", "2023-06-21", "/upload/docs/odluka_o_usl_i_nac_post_sbs_po_prig_klijenata_za_uo_15_05_23_bos_1_Avi.pdf",
        "Broj: U.O.-13-04/23",
        ["Decision of 15 June 2023 (broj U.O.-13-04/23) under " + CREDIT_LAW + " čl. 113 and 115 and the other laws its preamble "
         "names; in force on the eighth day after publication. It ends the decision of 81/17 on the same matter (čl. 10).",
         SCOPE_ALL.format("it binds every provider of financial services the Agency supervises (čl. 1)"),
         LISTS.format("no act amending or repealing it")],
        repairs=[("join", "Agencija) i postupanje Agencije")]),
    "ombudsman": act(
        "pravilnik-o-ombudsmenu-za-bankarski-sistem-federacije-bosne-i-hercegovine",
        "Pravilnik o Ombudsmenu za bankarski sistem Federacije Bosne i Hercegovine",
        "46/18, 26/22", "2018-06-13", "/images/Ombudsmen/pravilnik_o_ombudsmenu_za_bankarski_sistem_fbih_-_uo_30_05_2018_bos.pdf",
        "Broj: U.O.-21-04/18",
        ["Rulebook of 30 May 2018 (broj U.O.-21-04/18) under Zakon o Agenciji za bankarstvo FBiH 75/17 čl. 19 st. 1 tač. g and čl. 37 "
         "st. 2; in force on the eighth day after publication.",
         SCOPE_ALL.format("it regulates the ombudsman, whom users of every entity of the banking system may address"),
         "Not an official consolidated text: the Pravilnik o izmjenama i dopunama of 31 March 2022 (broj U.O.-74-06/22; 26/22, "
         "6. 4. 2022, in force on the eighth day after publication) is applied by scripts/corpus/banking_customers.py (amend.py).",
         "Readings of 26/22: čl. 7 st. 2 replaces 'Ombudsmen' after 'Plan rada' in čl. 15 st. 2, where the text has 'Ombudsmena'. "
         "čl. 2 and 4 move the short names 'Agencija' and 'Zakon' to other articles.",
         "Kept as printed: 'RAZJEŠENJE' (chapter VIII), 'jedan od ombudsmen' (čl. 3 st. 2), 'zaprimljenih predmeta' (čl. 3 st. 4).",
         LISTS.format("26/22 as the only act amending it and none repealing it")],
        act_word="PRAVILNIK", first="I OPŠTE ODREDBE",
        amendments=[{"act": "26/22", "file": "26-22.pdf",
                     "url": FBA + "/upload/docs/4_pravilnik_o_izmj_i_dop_pravilnika_o_ombudsmenu_31_03_22_za_uo_bos_t50.pdf"}],
        repairs=[("join", "Ombudsmen), finansiranje"), ("split", "(Predmet Pravilnika)", "Ovim pravilnikom")]),
    "ombudsman-procedure": act(
        "pravila-o-uslovima-i-nacinu-postupanja-ombudsmena-za-bankarski-sistem-federacije-bosne-i-hercegovine-po-prigovoru-"
        "klijenta",
        "Pravila o uslovima i načinu postupanja Ombudsmena za bankarski sistem Federacije Bosne i Hercegovine po prigovoru klijenta",
        "46/23", "2023-06-21", "/upload/docs/pravila_o_usl_i_nacinu_post_ombud_za_uo_15_06_23_bos_1_G0z.pdf",
        "Broj: U.O.-13-03/23",
        ["Rules of 15 June 2023 (broj U.O.-13-03/23) under " + USERS_LAW + " čl. 41 and the other laws their preamble names; in force "
         "on the eighth day after publication. They end the Pravila postupanja Ombudsmena 62/14, 93/15 (čl. 25).",
         SCOPE_ALL.format("they regulate complaints against every entity of the banking system and requests of guarantors"),
         "Kept as printed: čl. 1 st. 4 and čl. 9 st. 4 cite 'člana 7.' for the provider's deadline, which stands in čl. 8; 'u roku od "
         "60 od dana pokretanja postupka' (čl. 19 st. 2); čl. 22 st. 5 ends without a full stop; 'Ova odluka' (čl. 26).",
         "The forms PR1 (Prilog br. 1, complaint) and PR2 (Prilog br. 2, proposal for mediation) are fields to be filled in and are not "
         "ingested.", LISTS.format("no act amending or repealing them")],
        act_word="PRAVILA", first="I OSNOVNE ODREDBE",
        repairs=[("split", "(Značenje pojedinih pojmova)", "U smislu ovih pravila"), ("join", "4. Zakona o zaštiti žiranata")]),
    "insolvency": act(
        "odluka-o-uslovima-kada-se-banka-smatra-nesolventnom", "Odluka o uslovima kada se banka smatra nesolventnom",
        "16/23", "2023-03-08", "/upload/docs/final_odluka_o_solventnosti_bos_27_02_23_2_sIW.pdf", "Broj: U.O.-09-03/23",
        ["Decision of 27 February 2023 (broj U.O.-09-03/23) under " + CREDIT_LAW + " čl. 229; in force on the eighth day after "
         "publication. It ends the decision of the same title 81/17 (čl. 3).", SCOPE,
         LISTS.format("no act amending or repealing it")],
        title_below=False),
    "declaration-of-assets": act(
        "odluka-o-izjavi-o-imovinskom-stanju", "Odluka o izjavi o imovinskom stanju",
        "81/17", "2017-10-20", "/images/banke_podzakonski_2/25_odluka_o_imovinskom_stanju_bos.pdf", "Broj: U.O.-08-26/17",
        ["Decision of 13 October 2017 (broj U.O.-08-26/17) under " + CREDIT_LAW + " čl. 70 and 248; in force on the eighth day after "
         "publication. It ends the decision of the same title 3/03 (čl. 7).", SCOPE,
         "The form of the declaration, which čl. 5 makes part of the decision, is the entry 'Obrazac' after the articles.",
         LISTS.format("no act amending or repealing it")],
        title_below=False, annexes=[declaration], repairs=[("join", "Zakona o bankama (\"Službene novine")]),
    "general-terms": act(
        "odluka-o-minimalnim-zahtjevima-u-pogledu-sadrzaja-razumljivosti-i-dostupnosti-opcih-i-posebnih-uslova-poslovanja-"
        "davaoca-finansijskih-usluga",
        "Odluka o minimalnim zahtjevima u pogledu sadržaja, razumljivosti i dostupnosti općih i posebnih uslova poslovanja davaoca "
        "finansijskih usluga",
        "62/14", "2014-08-01", "/upload/docs/2_odluke_o_min_zahtj_u_podledu_sadrzaja_bos_62_14_6s5.pdf", "Broj: U.O.-61-7/14",
        ["Decision of 25 July 2014 (broj U.O.-61-7/14); in force on the day after publication (čl. 12).",
         "Decision of the Upravni odbor of the Agencija za bankarstvo Federacije Bosne i Hercegovine under the earlier Zakon o "
         "Agenciji za bankarstvo FBiH (čl. 9 and 25). It reaches beyond banks: it binds every provider of financial services the "
         "Agency supervises (čl. 1).",
         "čl. 4 st. 6 cites the decision on assessing creditworthiness 23/14, which the decision 85/23 on documenting credit activity "
         "ended for banks (its čl. 10).", LISTS.format("no act amending or repealing it")],
        title_below=False),
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, recipe in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(recipe, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
