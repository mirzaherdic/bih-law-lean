#!/usr/bin/env python3
"""Ingests the money-laundering acts of the supervisors other than the banking agencies (MH-3145).

  python3 scripts/corpus/aml_supervisors.py [--offline] [--only KEY]

  fbih-securities  Smjernice of the FBiH Securities Commission (16/25): the Bosnian text of the gazette pages it posts
  fbih-insurance   Smjernice of the FBiH Insurance Supervision Agency (96/25, 45/26): the Agency's own consolidated text
  rs-notaries      Правилник of the RS Notary Chamber (71/24), with 44/26 applied
  rs-securities    Правилник of the RS Securities Commission on obliged entities' reports (42/25), transcribed

What was found and not ingested (guidelines outside the gazette, the bar's rulebooks, the RS Insurance Agency's 114/24):
corpus/sources/several--anti-money-laundering.md. --offline re-splits the originals in corpus/<order>/<slug>/raw/.
"""
import argparse
import json
import re
import subprocess
import sys
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

HERE = Path(__file__).resolve().parent
KVP = "https://www.komvp.gov.ba"
ANO = "https://www.ano.ba/dokumenti/bs/smjernice/"
NOT = "https://notarrs.com/wp-content/uploads/"
SEC = "https://www.secrs.gov.ba/"
LAW = "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti 13/24"
FORCE = (f"Binding force: the act calls itself guidelines, but is published in the gazette and {LAW} obliges the entity to align "
         "its risk assessment with the supervisor's rulebooks, decisions or guidelines (čl. 10 st. 5; also čl. 34 st. 1, čl. 56 "
         "st. 1, čl. 57 st. 1).")
TOC_FBIH = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-3145)"
TOC_RS = "table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, MH-3145)"
LABEL = re.compile(r"^(\(?\w{1,3}[).]|[-–•])(\s|$)")


def fetch(url: str) -> bytes:
    """These servers refuse Python's own client; curl with a browser's user agent is answered."""
    return subprocess.run(["curl", "--http1.1", "-fskSL", "--retry", "3", "-m", "90", "-A",
                           "Mozilla/5.0 (X11; Linux x86_64) Chrome/130", urllib.parse.quote(url, safe=":/%")],
                          check=True, capture_output=True).stdout


labour_bylaws.fetch = fetch


def reader(joins: tuple = (), spelling: tuple = ()):
    """Lines of the PDF; a line in lower case without a list label, or one of 'joins', continues the line above."""
    def read(raw: bytes) -> list[str]:
        out: list[str] = []
        for line in labour_bylaws.text_lines({}, raw):
            if out and ((line[0].islower() and not LABEL.match(line)) or line.startswith(joins or ("\0",))):
                out[-1] += " " + line
            else:
                out.append(line)
        for old, new in spelling:
            out = [line.replace(old, new) for line in out]
        return out
    return read


def titles_inline(act: dict, articles: list[dict]) -> list[str]:
    """Titles the page prints in parentheses on the first line of the article's text."""
    for a in articles:
        m = None if a.get("heading") or not a["paragraphs"] else re.match(r"(\([^()]{6,}\))\s+(?=\S)", a["paragraphs"][0])
        if m:
            a["heading"] = m[1]
            a["paragraphs"][0] = a["paragraphs"][0][m.end():]
    return []


def transcription(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    labour_bylaws.source(act, offline)   # keeps the original in raw/
    text = (HERE / "transcribed" / act["transcription"]).read_text(encoding="utf8")
    return [line for line in text.splitlines() if line and not line.startswith("=== str.")], []


def indicators(act: dict, articles: list[dict]) -> list[str]:
    """Прилог 4 of the notaries' rulebook, the list of indicators as printed with 44/26."""
    raw = (labour_bylaws.folder(act) / "raw" / "44-26.pdf")
    if not raw.exists():   # first run: the amending act is downloaded only after this step
        raw.parent.mkdir(parents=True, exist_ok=True)
        raw.write_bytes(fetch(act["amendments"][0]["url"]))
    lines = act["reader"](raw.read_bytes())
    first = next(i for i, line in enumerate(lines) if line.startswith("Прилог број 4 - "))
    body = lines[first + 1:]
    while body[0].isupper():
        body.pop(0)
    paragraphs: list[str] = []
    for line in body:
        if LABEL.match(line):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    articles.append({"article": "Prilog 4", "heading": lines[first].split(" - ", 1)[1], "paragraphs": paragraphs})
    return [f"Прилог број 4 (the list of indicators čl. 34 st. 4 obliges notaries to adopt) is the entry 'Prilog 4', one paragraph per "
            f"titled group ({len(paragraphs)}), as printed after the signature of 44/26. No article of 44/26 says that it replaces the list of "
            "71/24; its title does ('… са Листом индикатора …'), and it prints the whole list again with indicators 19 to 22 on parties "
            "added to the first group. Not ingested: the forms Прилог 1, 2 and 3 of 71/24 (risk assessment, statement and questionnaire on "
            "politically exposed persons)."]


ACTS = {
    "fbih-securities": {
        "jurisdiction": "fbih", "rank": "bylaw",
        "slug": "smjernice-za-procjenu-rizika-i-provodjenje-zakona-o-sprecavanju-pranja-novca-za-obveznike-iz-nadleznosti-komisije-za-"
                "vrijednosne-papire",
        "title": "Smjernice za procjenu rizika i provođenje Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti "
                 "za obveznike iz nadležnosti Komisije za vrijednosne papire Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 16/25",
        "published": {"issue": "16/25", "date": "2025-03-05", "source": TOC_FBIH},
        "url": KVP + "/dokument/928", "raw_name": "source.pdf", "also": [KVP + "/legislativa/propisi"], "amendments": [],
        "reader": reader(("Zakona.", "Zakona i o tome", "– 92. Zakona", "– 92.")),
        "start": "Na osnovu člana 12. Zakona o Komisiji za vrijednosne papire", "end": "Broj 01-02-249/25",
        "drop": [("SMJERNICE", "PRVI DIO")],
        "layout": {"preamble_start": "Na osnovu"}, "fix": titles_inline,
        "notes": [
            "Broj 01-02-249/25, adopted on 13 February 2025 under Zakon o Komisiji za vrijednosne papire čl. 12 and " + LAW + " čl. 101; "
            "applies from the day of adoption (čl. 52). It ended the Commission's earlier guidelines (čl. 51).",
            FORCE, "Text: the gazette pages of 16/25 the Commission posts (text layer), the Bosnian version; the issue prints a "
            "Croatian one after it, not ingested.",
            "Amendments: the act lists of Službene novine FBiH 2024–2026 (read 2027-01-01) show none."],
        "consolidation": None,
    },
    "fbih-insurance": {
        "jurisdiction": "fbih", "rank": "bylaw",
        "slug": "smjernice-o-upravljanju-i-postupku-analize-i-procjene-rizika-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti-u-"
                "osiguranju",
        "title": "Smjernice o upravljanju i postupku analize i procjene rizika od pranja novca i finansiranja terorističkih aktivnosti "
                 "u osiguranju",
        "gazette": "Službene novine Federacije BiH 96/25, 45/26",
        "published": {"issue": "96/25", "date": "2025-12-17", "source": TOC_FBIH},
        "url": ANO + "Precisceni tekst - Smjernice o upravljanju i postupku analize i procjene rizika od PNFTA u osiguranju.pdf",
        "also": [ANO + "03_BOS_ANO Smjernice_o_SPN_FTA.pdf", ANO + "03_BOS_Izmjene i dopune smjernica pranje novca.pdf",
                 "https://www.ano.ba/smjernice/"],
        "amendments": [], "consolidated": True,
        "reader": reader(("Pravilnika o provođenju", "Pravilnika i ovim", "SPN/FTA/FP.", "PN/FTA/FP;", "18/24), a koja")),
        "start": "Na osnovu čl. 128. stav (2)", "end": "PREDSJEDNIK", "drop": [("S M J E R N I C E", "I. OPĆE ODREDBE")],
        "layout": {"preamble_start": "Na osnovu", "title_above": True},
        "notes": [
            "The Agency's own consolidated text, marked '-Neslužbeni prečišćeni tekst-', of 96/25 (17. 12. 2025) and 45/26 (17. 6. 2026). "
            "Compared word by word with the Agency's texts of both (MH-3145): every change of 45/26 is in it. It is not word "
            "for word: besides typing slips and punctuation, čl. 35 st. 4 reads 'sa ovim Smjernicama' where 96/25 prints 'smjernicama koje "
            "donosi Agencija za nadzor' and 45/26 changes nothing, and a few words differ in form, not in meaning (čl. 14 st. 3 'dužna su "
            "poduzeti' for 'dužno je poduzeti'; čl. 29 st. 2 'treba obuhvatiti' for 'treba da obuhvati').", FORCE,
            "Čl. 46 is not a provision of the guidelines: the consolidation writes there which two acts it covers. The final articles it "
            "leaves out (96/25 čl. 46, 47; 45/26 čl. 22, 23) are in amending_acts.jsonl: 96/25 applies from the day of adoption, 28 "
            "November 2025, with 90 days to align; 45/26 from the eighth day after publication, with 30 days.",
            "Čl. 44 st. 4 is typed partly with Cyrillic letters that look like Latin ones in the Agency's file ('Оbvеznik'); kept as in "
            "the file.",
            "Not compared with the gazette pages, which need a subscription. Amendments: the act lists of Službene novine FBiH 2024–2026 "
            "(read 2027-01-01) show only 45/26."],
        "consolidation": {"status": "unofficial", "by": "Insurance Supervision Agency of the Federation of BiH",
                          "by_bs": "Agencija za nadzor osiguranja Federacije BiH", "label": "Neslužbeni prečišćeni tekst",
                          "evidence": "The Agency's own consolidated text, marked '-Neslužbeni prečišćeni tekst-'"},
    },
    "rs-notaries": {
        "jurisdiction": "rs", "rank": "bylaw",
        "slug": "pravilnik-o-procjeni-rizika-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti-notarska-komora",
        "title": "Правилник о процјени ризика од прања новца и финансирања терористичких активности",
        "gazette": "Službeni glasnik Republike Srpske 71/24, 44/26",
        "published": {"issue": "71/24", "date": "2024-08-13", "source": TOC_RS},
        "url": NOT + "2024/08/Pravilnik-Komore-SPNFTA-71-2024.pdf", "also": ["https://notarrs.com/propisi/"],
        "reader": reader(("1. овог члана или посредством", "15. и 34. Закона"),
                         (("ЗСПН- ФТА", "ЗСПНФТА"), ("држав а ", "држава "), ("кривичног д јела", "кривичног дјела"),
                          ("зајму/ позајмици", "зајму/позајмици"), ("налога/ трансфера", "налога/трансфера"),
                          ("-ﬁ nancial", "-financial"), ("oﬀ shore", "offshore"))),
        "start": "На основу члана 10. став 1. тачка 10. Статута", "end": "Скупштина Број:",
        "drop": [("ПРАВИЛНИК", "I - УВОДНЕ")],
        "layout": {"preamble_start": "На основу"}, "fix": indicators,
        "amendments": [{"act": "44/26", "file": "44-26.pdf", "url": NOT + "2026/05/Izmjene-Pravilnika-Komore-ZOSPN.pdf"}],
        "notes": [
            "Broj 1511/2024, adopted by the Assembly of the Нотарска комора Републике Српске on 31 May 2024 under its Statute and " + LAW +
            " čl. 9 and 57 st. 2; in force on the eighth day after publication (čl. 42). It replaced the rulebook of 51/15 (čl. 41) and also binds "
            "notaries seated in Brčko who are entered in the Chamber's registers (čl. 40).",
            "Text: the gazette pages of both issues the Chamber posts (text layer). Not an official consolidated text: 44/26 (22. 5. 2026; in "
            "force on the eighth day after publication) is applied by this project.",
            "Readings of 44/26: čl. 3 prints two paragraphs '(4)' in the new čl. 14: kept as printed. Its čl. 8 numbers the new "
            "item of čl. 36 st. 1 '(4)'; written '4)' like the other items. Its own čl. 10 to 12 (subsidiary rules, 30 days to align, entry "
            "into force) are in amending_acts.jsonl.",
            "Words the text layer splits were joined ('држав а', 'кривичног д јела', 'ЗСПН- ФТА', 'oﬀ shore').",
            "Amendments: the tables of contents of Službeni glasnik Republike Srpske 2024–2026 (read 2027-01-01; 2024/074 and "
            "2024/104 not conclusive) show only 44/26."],
    },
    "rs-securities": {
        "jurisdiction": "rs", "rank": "bylaw",
        "slug": "pravilnik-o-sadrzaju-rokovima-i-nacinu-dostavljanja-izvjestaja-obveznika-komisiji-za-hartije-od-vrijednosti",
        "title": "Правилник о садржају, роковима и начину достављања извјештаја и информација о свим питањима и околностима битним за "
                 "обављање надзора и за праћење усклађености обвезника у смислу Закона о спречавању прања новца и финансирања "
                 "терористичких активности",
        "gazette": "Službeni glasnik Republike Srpske 42/25",
        "published": {"issue": "42/25", "date": "2025-05-20", "source": TOC_RS},
        "url": SEC + "Documents/Regulativa/2986c06b-62d2-42e1-8110-6c6420052025_sr-Latn-CS.pdf",
        "also": [SEC + "Regulativa/Zakoni.aspx"], "amendments": [], "read": transcription,
        "transcription": "rs-pravilnik-o-izvjestajima-obveznika-komisiji-za-hartije-od-vrijednosti-42-25.txt",
        "start": "На основу члана 254.", "drop": [("ПРАВИЛНИК", "Члан 1.")], "layout": {"preamble_start": "На основу"},
        "notes": [
            "Broj 01-11-CCLVII-245/25 of 12 May 2025, under Zakon o tržištu hartija od vrijednosti čl. 254 and 260 and " + LAW +
            " čl. 56 st. 5; in force on the eighth day after publication (čl. 9).",
            "Text: the gazette page (42/25, p. 31) the Commission posts. Its text layer has no Cyrillic letters, only digits and "
            "punctuation, so the page was rendered (render_outlines.py --text) and transcribed by hand; the digits of the transcription "
            "agree with the text layer. Čl. 4 st. 3 prints 'Годишњег извјештај': kept.",
            "Amendments: the tables of contents of Službeni glasnik Republike Srpske 2025–2026 (read 2027-01-01) show none."],
    },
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
