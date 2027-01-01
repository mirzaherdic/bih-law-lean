#!/usr/bin/env python3
"""Ingests Brčko District's laws on foreign exchange and on payment transactions (MH-3141).

  python3 scripts/corpus/brcko_payments.py [--offline] [--only SLUG]

The Assembly's register of laws (skupstinabd.ba) holds the texts as PDFs, no consolidated version. They are split by
procurement.build_act.

  zakon-o-deviznom-poslovanju-u-…     23/16, a text layer.
  zakon-o-platnim-transakcijama-…     5/01, printed with Win2PDF (win2pdf.py), with the amending law 23/16 applied by amend.py.
      Edits: scripts/corpus/amendments/brcko-<slug>.json.

--offline re-splits the originals already in the acts' raw/ folders.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import BRCKO_LETTERHEAD, brcko_page, brcko_url  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import win2pdf  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

EXCHANGE = "Zakon o deviznom poslovanju u Brcko distriktu Bosne i Hercegovine"
PAYMENTS = "Zakon o platnim transakcijama"
LATER = ("No later act: the register's folder holds none (read 2027-01-01), and the public act lists of the District's gazette for the "
         "issues 35/2017 to 40/2026 (paragraf.ba, titles only, used to check, not as a source of text) name none. Issues between "
         "23/16 and 35/17 were not checked that way. The gazette page was not read, so the day of publication is not known.")

# Letters 5/01 types on the code points of an old YU font, which the page prints as signs; the Croatian edition has the words.
YU_LEFT = [("podi}i", "podići"), ("odga|anja", "odgađanja"), ("neva`e}e", "nevažeće"), ("pa`nje", "pažnje"),
           ("pridržavaju}i", "pridržavajući")]
# Compounds of 5/01 that lost their hyphen at a line end ("debit-" / "transferu"); elsewhere the act prints it.
COMPOUNDS = [("debittransferu", "debit-transferu"), ("debittransfer ne", "debit-transfer ne"),
             ("credittransferu", "credit-transferu"), ("(online)", "(on-line)")]
# Lines of 5/01 the page breaks inside a sentence: the start of the second line, each found once.
BROKEN = ["bilo na osnovu bankovne licence", "poduzeti radnju ili dostaviti"]


def read_exchange(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    return [line for line in lines if line not in BRCKO_LETTERHEAD and line != LETTERHEAD_STATE
            and line != LETTERHEAD_DISTRICT], []


LETTERHEAD_STATE = "BOSNA I HERCEGOVINA БОСНА И ХЕРЦЕГОВИНА"   # both scripts on one line
LETTERHEAD_DISTRICT = "Brčko distrikt BiH Брчко дистрикт БиХ"


def read_payments(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = procurement.win2pdf_lines(labour_bylaws.source(act, offline))
    first = lines.index("I - OSNOVNE ODREDBE")   # the contents print "I – OSNOVNE ODREDBE" with dot leaders
    last = next(i for i, line in enumerate(lines) if line.startswith("Ovaj zakon stupa na snagu"))
    out, joined, pages = [], [], 0
    for line in lines[first:last + 1]:
        if re.fullmatch(r"\d{1,2}", line):
            pages += 1
            continue
        start = next((b for b in BROKEN if line.startswith(b)), None)
        if start:
            joined.append(start)
            out[-1] += " " + line
            continue
        out.append(line)
    text = "\n".join(out)
    repairs = [(a, b) for a, b in YU_LEFT + COMPOUNDS] + [
        ("transakcijama,ili 3.Centralnu banku. Filijala ili", "transakcijama,ili\n3.Centralnu banku.\nFilijala ili"),
        ("\nčlan 37\n", "\nČlan 37\n")]
    for old, new in repairs:
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    if sorted(joined) != sorted(BROKEN) or pages != 19 or win2pdf.UNKNOWN in text:
        raise SystemExit(f"{act['slug']}: joined {joined}, {pages} page numbers, unread letters {text.count(win2pdf.UNKNOWN)}")
    return text.split("\n"), []


ACTS = [
    {
        "jurisdiction": "brcko",
        "slug": "zakon-o-deviznom-poslovanju-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o deviznom poslovanju u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 23/16",
        "url": brcko_url(EXCHANGE, "01 2316 Zakon o deviznom poslovanju u Brc+ko distriktu Bosne i Hercegovine B.pdf"),
        "also": [brcko_page(EXCHANGE)],
        "read": read_exchange,
        "start": "DIO PRVI – OPĆE ODREDBE",
        "end": "Broj: 01-02- 656/16",
        "layout": {"title_below": True},
        "amendments": [],
        "notes": [
            "Law of the Assembly of Brčko District BiH, adopted on 8 June 2016 (Broj: 01-02-656/16), Službeni glasnik Brčko distrikta "
            "BiH 23/16, Bosnian edition of the Assembly's register (skupstinabd.ba). In force on the eighth day after publication, "
            "applied from 1 January 2017 (čl. 68). It ended the application of the FBiH law 36/98 in the District (čl. 67). " + LATER,
            "The Croatian edition (the register's file '01 2316 … H.pdf') has the same articles, paragraph and item labels and numbers, "
            "compared by a script; its wording was not compared. The Serbian edition was not compared.",
            "The letterhead, the enacting clause and the signature are left out.",
            "As published: čl. 47 has two paragraphs '(3)'; čl. 1 'Bosne I Hercegovine'; čl. 16 st. 3 'BIH'; čl. 59 st. 3 'poduzetnik' "
            "where the law else says 'preduzetnik'; čl. 64 'JRT' and čl. 46 st. 2 'Jedinstveni račun Trezora', neither defined.",
            "Wrong reference as printed: čl. 58 st. 1 tač. b cites čl. 54 (a criminal offence) for the duty to let inspectors see the "
            "business and the papers, which is in čl. 53 (and čl. 51 st. 2).",
        ],
    },
    {
        "jurisdiction": "brcko",
        "slug": "zakon-o-platnim-transakcijama-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o platnim transakcijama Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 5/01, 23/16",
        "url": brcko_url(PAYMENTS, "000 05-01 Zakon o platnim transakcijama.pdf"),
        "also": [brcko_page(PAYMENTS)],
        "read": read_payments,
        "reader": "win2pdf",
        "start": "I - OSNOVNE ODREDBE",
        "layout": {"title_above": True},
        "amendments": [
            {"act": "23/16", "file": "23-16.pdf", "url": brcko_url(
                PAYMENTS, "001 23-16 Zakon o izmjenama i dopunama Zakona o platnim transakcijama Brc+ko distrikta Bosne i "
                          "Hercegovine B.pdf")},
        ],
        "notes": [
            "Law of the Assembly of Brčko District BiH, adopted on 30 April 2001 (Broj: 0-02-022-231/01), Službeni glasnik Brčko "
            "distrikta BiH 5/01, in force on the eighth day after publication (čl. 39).",
            "Not an official consolidated text: the Assembly's register (skupstinabd.ba) holds the law and one amending law, no "
            "consolidated version. The text is the Bosnian edition of 5/01 with 23/16 (adopted 8 June 2016, Broj: 01-02-657/16) applied, "
            "in force on the eighth day after publication and applied from 1 January 2017 (its čl. 5). " + LATER,
            "The PDF of 5/01 was printed with Win2PDF, its č, ć, đ, š, ž drawn as outlines; scripts/corpus/win2pdf.py reads them (the "
            "capitals and the bold đ of the headings added in MH-3141). No letter of the text is unread.",
            "Repaired: five words typed on the code points of an old YU font, which the page prints as signs ('podi}i', 'odga|anja', "
            "'neva`e}e', 'pa`nje', 'pridržavaju}i' are podići, odgađanja, nevažeće, pažnje, pridržavajući; three of them are so "
            "in the Croatian edition); four hyphens lost at a line end (debit-transfer, credit-transfer, on-line); two lines the page breaks inside "
            "a sentence joined; '3.Centralnu banku.' and the sentence after it (čl. 2 tač. 5) put on lines of their own; 'član 37' as a "
            "heading written 'Član 37'. The contents, page numbers and signature are left out.",
            "The Croatian editions of both files have the same articles, labels and numbers, compared by a script; their wording was "
            "not compared. The Serbian PDF of 5/01 has no readable text layer and was not compared.",
            "As published: čl. 35 and 37 have no title; čl. 3 st. 1 (23/16) has a second, unnumbered paragraph; čl. 36e has one "
            "paragraph, numbered (1); forms with dj ('medju-', 'uredjuje') stand beside forms with đ; čl. 2 tač. 8 'mutilateralnih', čl. 4 st. 1 "
            "'debit-trasfer', čl. 9 'transkacija', čl. 19 st. 1 'credit-trasfer', čl. 29 st. 1 'skadu'.",
            "Wrong reference as printed: čl. 36b st. 1 (23/16) makes its exceptions from čl. 37, the mayor's duty to issue rules; the duty to "
            "pay through bank accounts is in čl. 36a.",
        ],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", metavar="SLUG", help="only the act with this folder name")
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
