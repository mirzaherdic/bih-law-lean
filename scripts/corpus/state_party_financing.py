#!/usr/bin/env python3
"""Ingests the state law on financing political parties and the by-laws of the Central Election Commission under it (MH-2867).

  python3 scripts/corpus/state_party_financing.py [--offline] [--only law|reports|candidates|account|programme|audit]

law         Zakon o finansiranju političkih stranaka 95/12 with 41/16 applied.
reports     Pravilnik o finansijskim izvještajima političkih stranaka 19/26.
candidates  Pravilnik o … finansijskim izvještajima … nezavisnih kandidata 32/26.
account     Uputstvo o … posebnog računa …, the Commission's consolidated text 32/26.
programme   Uputstvo o donošenju programa utroška sredstava političke stranke 32/26.
audit       Pravilnik o administrativnim procedurama … 103/08 (izbori.ba) with 5/22 and 39/25 applied.
The act pages of Službeni glasnik BiH on sluzbenilist.ba, and izbori.ba for 103/08. The build is procurement.py's (build_act).
Python 3 standard library and the vendored pypdf.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from state_party_financing_notes import ACCOUNT, AUDIT, CANDIDATES, LAW, PROGRAMME, REPORTS  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=1&GodinaIzdanja={}"
CEC = "https://www.izbori.ba/Documents/"
LISTS = "act list of Službeni glasnik BiH {} on sluzbenilist.ba (gazette_toc.py, MH-2867)"


def published(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": LISTS.format(issue)}


def rows_as_lines(raw: bytes) -> bytes:
    """19/26 prints the lists of forms in čl. 5, 9 and 10 as tables of two columns (the item, its form): one line per row."""
    def row(match: re.Match) -> str:
        cells = re.findall(r"(?is)<td.*?</td>", match[0])
        texts = [" ".join(re.sub(r"<[^>]+>", "", c).replace("&nbsp;", " ").split()) for c in cells]
        return "<p>" + " | ".join(t for t in texts if t) + "</p>"
    return re.sub(r"(?is)<tr\b.*?</tr>", row, raw.decode("utf8")).encode("utf8")


def read_reports(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, rows_as_lines(labour_bylaws.source(act, offline)))
    title = "(Teritorijalna organizacija političke stranke)"
    if lines.count(title) != 1 or "Član 14." in lines:
        raise SystemExit("19/26: the page's čl. 14 has changed")
    lines.insert(lines.index(title), "Član 14.")
    return corrected(lines, REPORTS_PAGE, 2), []


def corrected(lines: list[str], edits: list[tuple[str, str]], count: int) -> list[str]:
    """The page's lines with those it gives otherwise than the PDF of the issue replaced (a new line inside: a line it leaves out)."""
    for old, new in edits:
        if lines.count(old) != count:
            raise SystemExit(f"{old!r} found {lines.count(old)} times")
        lines = [new if line == old else line for line in lines]
    return "\n".join(lines).split("\n")


# The page moves the forms of čl. 5 and 9 up by one row; the PDF of 19/26 prints them so (as čl. 15 and 16 name them).
ACCOUNTS = "1) Pregled prometa svih transakcijskih računa političke stranke"
REPORTS_PAGE = [("b) Pregled prometa novčanih sredstava političke stranke | Obrazac 2", "b) Pregled prometa novčanih sredstava političke stranke"),
                (ACCOUNTS + " | Obrazac 2.1.", ACCOUNTS + " | Obrazac 2"),
                ("2) Pregled prometa blagajne", "2) Pregled prometa blagajne | Obrazac 2.1.")]
# Lines of čl. 13 st. 1 and a word of čl. 31 that the page leaves out; the PDF of 32/26 prints them.
INCOME = "ukupan iznos ostvarenog prihoda u KM"
CANDIDATES_PAGE = [(line, line + "\n" + total) for line, total in (
    ("b) Prilozi pravnih lica (detalji u Obrascu N3.2.)", "ukupan iznos naplaćen u KM"),
    ("c) Nenovčane donacije i računi koje nezavisni kandidat nije imao obavezu platiti (detalji u Obrascu N3.3.)", INCOME),
    ("d) Prihodi nezavisnog kandidata iz budžeta (detalji u Obrascu N3.4.)", INCOME),
    ("e) Prihodi od prodaje propagandnog materijala i prihodi od organiziranja manifestacija (detalji u Obrascu N3.5.)", INCOME),
    ("f) Ostali prihodi u izvještajnom periodu (detalji u Obrascu 3.6.)", "ukupan iznos ostalih prihoda u KM"))]


def read_candidates(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = corrected(labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)), CANDIDATES_PAGE, 1)
    short = [i for i, line in enumerate(lines) if '"Službenim novinama FBiH"' in line]
    if len(short) != 1:
        raise SystemExit("32/26: the page's čl. 31 has changed")
    lines[short[0]] = lines[short[0]].replace('"Službenim novinama FBiH"', '"Službenim novinama Federacije BiH"')
    return lines, []


ACTS = {
    "law": {
        "slug": "zakon-o-finansiranju-politickih-stranaka", "title": "Zakon o finansiranju političkih stranaka",
        "gazette": "Službeni glasnik BiH 95/12, 41/16", "url": SL + "FQ7vx2lEXck=", "published": published("95/12", "2012-11-27"),
        "start": "Član 1.", "end": "Broj 01,02-1-28/12", "notes": LAW,
        "amendments": [{"act": "41/16", "file": "41-16.html", "url": SL + "7n7ohz4nh78h77ULX87ic="}]},
    "reports": {
        "slug": "pravilnik-o-finansijskim-izvjestajima-politickih-stranaka", "rank": "bylaw",
        "title": "Pravilnik o finansijskim izvještajima političkih stranaka",
        "gazette": "Službeni glasnik BiH 19/26", "url": SL + "f0rFAYJQMr0=", "published": published("19/26", "2026-03-10"),
        "read": read_reports, "start": "POGLAVLJE I - ", "end": "Broj 03-02-2-333-1/26", "notes": REPORTS,
        "also": [ISSUE.format(19, 2026), CEC + "2026/03/pravilnik_o_finansijskim_izvjestajima_politickih_stranaka-bos.pdf"]},
    "candidates": {
        "slug": "pravilnik-o-finansijskim-izvjestajima-nezavisnih-kandidata", "rank": "bylaw",
        "title": "Pravilnik o predizbornim i postizbornim finansijskim izvještajima i izvještajima o prometu posebnog računa za "
                 "finansiranje izborne kampanje nezavisnih kandidata",
        "gazette": "Službeni glasnik BiH 32/26", "url": SL + "8OopElKbOy8=", "published": published("32/26", "2026-05-07"),
        "read": read_candidates, "start": "POGLAVLJE I. ", "end": "Broj 05-01-02-2-714-1/26", "notes": CANDIDATES,
        "also": [ISSUE.format(32, 2026)]},
    "account": {
        "slug": "uputstvo-o-posebnom-racunu-za-finansiranje-troskova-izborne-kampanje", "rank": "bylaw", "consolidated": True,
        "title": "Uputstvo o postupku otvaranja i korištenja posebnog računa za finansiranje troškova izborne kampanje",
        "gazette": "Službeni glasnik BiH 31/24, 32/26 (prečišćeni tekst: 32/26)", "url": SL + "uEVQxprWfrc=",
        "published": published("31/24", "2024-05-08"), "start": "Član 1.", "end": "Broj 05-1-02-2-726-1/26", "notes": ACCOUNT,
        "also": [SL + "SN5YbvUhGsY="],
        "consolidation": {"status": "official", "by": "Central Election Commission of BiH", "by_bs": "Centralna izborna komisija BiH",
                          "label": "Prečišćeni tekst", "evidence": "established ('utvrdila') by the Central Election Commission of BiH"}},
    "programme": {
        "slug": "uputstvo-o-donosenju-programa-utroska-sredstava-politicke-stranke", "rank": "bylaw",
        "title": "Uputstvo o donošenju programa utroška sredstava političke stranke",
        "gazette": "Službeni glasnik BiH 32/26", "url": SL + "pELKXv8k3UM=", "published": published("32/26", "2026-05-07"),
        "start": "Član 1.", "end": "Broj 05-1-02-2-724-1/26", "notes": PROGRAMME},
    "audit": {
        "slug": "pravilnik-o-administrativnim-procedurama-pregleda-kontrole-i-revizije-finansijskih-izvjestaja-politickih-stranaka",
        "rank": "bylaw",
        "title": "Pravilnik o administrativnim procedurama pregleda, kontrole i revizije finansijskih izvještaja političkih stranaka",
        "gazette": "Službeni glasnik BiH 103/08, 5/22, 39/25",
        "url": CEC + "documents/2008/pravilnici/pravilnik_o_administrativnim_procedurama-BOS.pdf",
        "published": published("103/08", "2008-12-29"), "start": "POGLAVLJE I. ", "end": "Broj: 01-07-6-", "notes": AUDIT,
        "amendments": [{"act": "5/22", "file": "5-22.html", "url": SL + "Dzmslad1FLY="},
                       {"act": "39/25", "file": "39-25.html", "url": SL + "LQjtygbmWmg="}],
        "also": [CEC + "Revizija/podzakonski_akti/p_o_a_p_p_k_i_r_fips_03_02_2_68_22-bos.pdf"]},
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    parser.add_argument("--only", choices=list(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act({"jurisdiction": "state", "amendments": [], **act}, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
