#!/usr/bin/env python3
"""Ingests the Council of Ministers' decisions on allowances in the institutions of Bosnia and Herzegovina (MH-1891).

  python3 scripts/corpus/state_benefit_bylaws.py [--offline]

Nine decisions under the Zakon o plaćama i naknadama u institucijama BiH: transport to work (72/17 with 61/22 and 41/26),
jubilee awards (58/09 with 65/10), support on death (38/09) and on serious illness (67/09), training (77/09), overtime (4/09),
pay during annual and paid leave (58/09), and the allowance for the extended employment status (58/09, 31/10, 6/12) with the
decision that repealed it (37/17). Sources as in state_pay_bylaws.py, whose reader it uses: act pages of sluzbenilist.ba and,
for 2009, the Ministry of Finance and Treasury's copies in the Wayback Machine. The copy of 4/09 is a scan with no text layer,
transcribed by eye (scripts/corpus/transcribed/) and tied to the file's SHA-256. The build is labour_bylaws.py's.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import state_pay_bylaws as pay  # noqa: E402

BIH = "u institucijama Bosne i Hercegovine"
PAGE = "https://web.archive.org/web/{}id_/https://mft.gov.ba/Content/OpenAttachment?id={}&lang=bs"
WAY = "Odluka o načinu i postupku ostvarivanja prava na "
SLUG = "odluka-o-nacinu-i-postupku-ostvarivanja-prava-na-"
END = "-u-institucijama-bosne-i-hercegovine"
YU = " Latin YU font, decoded with yu_font.py."
NO_BOSNIAN = ("sluzbenilist.ba says of each act page used that the act 'was not entered in Bosnian'; the Latin text on the page is the one taken.")
OVERTIME_SHA = "1a51e4da05749af6c1c33874423027c96cc9ffd5337f7ef129aca0b8bbc02cf8"
TRANSCRIPT = Path(__file__).resolve().parent / "transcribed" / "state-odluka-prekovremeni-rad-4-09.txt"


def check(what: str) -> str:
    return pay.CHECK.format(what)


def decision(slug: str, title: str, issues: str, date: str, url: str, law: str, notes: list[str], **extra) -> dict:
    act = pay.decision(slug, title, issues, date, url, f"Zakon o plaćama i naknadama {law}", notes, **extra)
    act["published"]["source"] = act["published"]["source"].replace("MH-1879", "MH-1891")
    return act


def date_line(raw: bytes) -> list[str]:
    """The day of application, which the copy of 38/09 sets on a line of its own, joined to its sentence."""
    out: list[str] = []
    for line in pay.read(raw):
        if re.match(r"\d\d\. \d\d\. \d{4}\. godine", line):
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def overtime(raw: bytes) -> list[str]:
    """The transcription, only for the scan it was made from."""
    if hashlib.sha256(raw).hexdigest() != OVERTIME_SHA:
        raise SystemExit("4/09: the scan is not the one transcribed")
    lines = [x for x in TRANSCRIPT.read_text(encoding="utf8").splitlines() if x and not x.startswith("===")]
    start = lines.index("ODLUKU")
    return lines[:start] + lines[start + 2:]


TRANSPORT = decision(
    "odluka-o-visini-nacinu-i-postupku-ostvarivanja-prava-na-naknadu-za-prijevoz-na-posao-i-prijevoz-s-posla" + END,
    f"Odluka o visini, načinu i postupku ostvarivanja prava na naknadu za prijevoz na posao i prijevoz s posla {BIH}",
    "72/17, 61/22, 41/26", "2017-10-06", pay.GAZETTE + "9V8ocqptyKw=", "čl. 41 st. 2",
    ["Decision of the Council of Ministers, 24 August 2017 (VM 218/17), on the allowance for transport to and from work; in force on adoption, "
     "applied from 1 October 2017 (čl. 12). It replaced 4/09, 58/09 and 6/12 (čl. 11).",
     "Not an official consolidated text. 61/22 (28 July 2022, VM broj 89/22; applied from 1 September 2022) raised the monthly limit of čl. 3 st. 3 "
     "from 300,00 to 400,00 KM and replaced čl. 4; 41/26 (21 May 2026, VM broj 91/26; applied from the entry into force of the budget for 2026) "
     "raised it to 460,00 KM and replaced čl. 4 again, in the same words both times, so that only the tables changed.",
     "The two tables (Tabela 1 and 2: amounts for 1 to 500 km) are not ingested. The ones in force are images: Tabela 1 on the act page of 41/26, "
     "Tabela 2 on that of its correction 54/26 (31 July 2026, https://www.sluzbenilist.ba/page/akt/bUr6u2LRxLs=), as 41/26 had left it out. Read there: "
     "1,49 KM for 1 km, 30,79 KM for 80 km (Tabela 1), 178,47 KM for 500 km (Tabela 1); a day's and a week's amount are the same for each "
     "distance compared (one arrival and one departure).",
     NO_BOSNIAN, "Kept as published: 'nepromjenjen' (čl. 5), 'Izuzetci' and 'odlazaka' (čl. 7), 'načini' (čl. 11).",
     check("61/22 and 41/26 are the only amending acts, 54/26 corrects 41/26.")],
    end_line="VM 218/17",
    amendments=[{"act": "61/22", "file": "61-22.html", "url": pay.GAZETTE + "ggOOg4ODQOc="},
                {"act": "41/26", "file": "41-26.html", "url": pay.GAZETTE + "oFPHRovdCZs="}])
JUBILEE = decision(
    SLUG + "novcanu-naknadu-na-osnovu-jubilarnih-nagrada" + END, f"{WAY}novčanu naknadu na osnovu jubilarnih nagrada {BIH}",
    "58/09, 65/10", "2009-07-27", "https://web.archive.org/web/20171031084339id_/http://mft.gov.ba:80/bos/images/stories/odluke/04.%20naknada%20za%20jubilarne%20nagrade.pdf",
    "čl. 45 st. 2",
    ["Decision of the Council of Ministers, 17 June 2009 (VM broj 167/09), on jubilee awards; in force on the day after publication (čl. 6).",
     pay.COPY + YU, "Not an official consolidated text. 65/10 (6 July 2010, VM broj 187/10; act page of sluzbenilist.ba) added čl. 3 st. 3. The ministry's unofficial "
     "consolidation of 58/09 and 65/10 (7 December 2021, the Serbian edition) has the same articles.",
     "Kept as printed: 'članu 50.' (čl. 1); 'člana (2) stav (1)' in čl. 3 st. 3.", check("65/10 is the only amending act.")],
    amendments=[{"act": "65/10", "file": "65-10.html", "url": pay.GAZETTE + "jLlKgzuOyZM="}])
DEATH = decision(
    SLUG + "naknadu-u-slucaju-smrti-zaposlenog" + END, f"{WAY}naknadu u slučaju smrti zaposlenog {BIH}", "38/09", "2009-05-18",
    pay.MINISTRY.format("20200905060756", "odluka_naknada_smrt_38_09_sl_g_BOS.pdf"), "čl. 43 st. 2",
    ["Decision of the Council of Ministers, 26 March 2009 (VM broj 80/09), on support for the family of an employee who died; in force on the day after "
     "publication, applied from 1 January 2009 (čl. 10).", pay.COPY + YU,
     "Kept as printed: 'naknadu.u' and 'članu 50.' (čl. 1).", check("no amending act.")])
DEATH["reader"] = date_line
ILLNESS = decision(
    SLUG + "naknadu-u-slucaju-teske-povrede-na-radu-zaposlenog-teske-bolesti-i-invalidnosti-zaposlenog-ili-clana-njegove-uze-porodice-i-smrti-clana-"
    "uze-porodice-zaposlenog", WAY + "naknadu u slučaju teške povrede na radu zaposlenog, teške bolesti i invalidnosti zaposlenog ili člana njegove uže "
    "porodice i smrti člana uže porodice zaposlenog", "67/09", "2009-08-25",
    PAGE.format("20240902035147", "5d5f8c09-8681-45be-beb1-51dc9b619329"), "čl. 42 st. 3",
    ["Decision of the Council of Ministers, 2 July 2009 (VM broj 179/09), on support for serious injury at work, serious illness, disability and death in the "
     "family; in force on the day after publication, applied from 1 January 2009 (čl. 11).",
     pay.COPY + " The copy's text layer prints 'Ď' for 'đ', put right here.",
     "Kept as printed: 'nekontrolsani', 'transplatacija', 'zahtjevaju' (čl. 3 st. 1), 'organizmastepena' (čl. 3 st. 2: two wordings run together), 'članu 50.' (čl. 1).",
     check("no amending act.")])
TRAINING = decision(
    SLUG + "naknadu-za-obrazovanje-i-strucno-usavrsavanje" + END, f"{WAY}naknadu za obrazovanje i stručno usavršavanje {BIH}", "77/09", "2009-09-29",
    pay.MINISTRY.format("20200905060652", "naknade_obrazovanje_BS.pdf"), "čl. 44",
    ["Decision of the Council of Ministers, 3 September 2009 (VM broj 210/09), on the costs of education and training; in force on the day after "
     "publication (čl. 8).", pay.COPY + YU, "Kept as printed: 'članu 50.' (čl. 1), 'uposlenog' (čl. 5 st. 3).", check("no amending act.")])
OVERTIME = decision(
    SLUG + "naknadu-za-prekovremeni-rad-rad-u-neradne-dane-nocni-rad-i-rad-u-dane-drzavnih-praznika" + END,
    f"{WAY}naknadu za prekovremeni rad, rad u neradne dane, noćni rad i rad u dane državnih praznika {BIH}", "4/09", "2009-01-20",
    pay.MINISTRY.format("20200905062706", "Odluka%20o%20naknadama%20za%20prekovremeni%20rad-bos.pdf"), "čl. 36 st. 3",
    ["Decision of the Council of Ministers, 29 December 2008 (VM broj 234/08, the number written by hand), on pay for overtime, work on non-working days, at night "
     "and on state holidays; in force on the day after publication, applied from 1 January 2009 (čl. 9).",
     "Text: the Ministry of Finance and Treasury's scan of the signed decision (three pages, no text layer), read from the Wayback Machine and transcribed by eye "
     "(scripts/corpus/transcribed/state-odluka-prekovremeni-rad-4-09.txt). The act lists of Službeni glasnik BiH give the issue; its text needs a subscription and was not compared.",
     "Kept as printed: 'sjednici sjednici' (recital), 'postupak ostvarivanje' (čl. 1), 'naveče' (čl. 4), no full stop at the end of čl. 7 st. 1.",
     check("no amending act.")])
OVERTIME["reader"] = overtime
LEAVE = decision(
    SLUG + "naknadu-za-godisnji-odmor-i-placeno-odsustvo" + END, f"{WAY}naknadu za godišnji odmor i plaćeno odsustvo {BIH}", "58/09", "2009-07-27",
    pay.MINISTRY.format("2020", "03.%20naknada%20za%20GO.pdf"), "čl. 30 st. 2, 31",
    ["Decision of the Council of Ministers, 17 June 2009 (VM broj 166/09), on pay during annual and paid leave; in force on the day after publication "
     "(čl. 6).", pay.COPY + YU, check("no amending act.")])
REPEAL_URL = pay.GAZETTE + "0PNOuMWyxz4="
EXTENDED = decision(
    SLUG + "naknadu-za-vrijeme-produzenog-radnopravnog-statusa-izabranih-lica-i-imenovanih-zvanicnika" + END,
    f"{WAY}naknadu za vrijeme produženog radnopravnog statusa izabranih lica i imenovanih zvaničnika {BIH}", "58/09, 31/10, 6/12", "2009-07-27",
    PAGE.format("20240901164506", "3ee4d6a2-3f28-4a07-9629-9c7f42881762"), "čl. 48 (deleted by 16/16)",
    ["NO LONGER IN FORCE: repealed by 37/17 (12 April 2017), with effect from the entry into force of 16/16, the law that deleted čl. 48. Ingested for BIH-2519.",
     "Decision of the Council of Ministers, 17 June 2009 (VM broj 172/09), on the allowance of former elected and appointed officials.",
     "Text: 'Neslužbeni prečišćeni tekst (\"Službeni glasnik BiH\", br. 58/09, 31/10 i 6/12)' of the Ministry of Finance and Treasury, posted on 21 December 2021, after "
     "the repeal, and read from the Wayback Machine. The act pages of 31/10 (a correction of the words for officials) and 6/12 (čl. 3 st. 2) were read on "
     "sluzbenilist.ba and agree with it; the text of 58/09 needs a subscription.",
     check("31/10, 6/12 and the repeal, 37/17.")], consolidated=True)
REPEAL = decision(
    "odluka-o-stavljanju-van-snage-odluke-o-nacinu-i-postupku-ostvarivanja-prava-na-naknadu-za-vrijeme-produzenog-radnopravnog-statusa-izabranih-lica-i-"
    "imenovanih-zvanicnika" + END,
    "Odluka o stavljanju van snage Odluke o načinu i postupku ostvarivanja prava na naknadu za vrijeme produženog radnopravnog statusa izabranih lica i "
    f"imenovanih zvaničnika {BIH}", "37/17", "2017-05-23", REPEAL_URL, "čl. 48 (deleted by 16/16)",
    ["Decision of the Council of Ministers, 12 April 2017 (VM broj 72/17), which repeals the decision on the allowance for the extended employment status; in "
     "force on adoption (čl. 3), the repeal with effect from the entry into force of the law 16/16 (čl. 2).", NO_BOSNIAN,
     "Kept as published: 'Službeni glasnik BiH, broj 16/16' without the closing quotation mark (čl. 2).", check("no amending act.")])
ACTS = [TRANSPORT, JUBILEE, DEATH, ILLNESS, TRAINING, OVERTIME, LEAVE, EXTENDED, REPEAL]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    offline = parser.parse_args().offline
    for act in ACTS:
        act["end"] = act.pop("end_line", "VM broj")
        labour_bylaws.build(act, offline)
    path = labour_bylaws.folder(EXTENDED) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["consolidation"] = {"status": "unofficial", "by": "Ministry of Finance and Treasury of BiH", "by_bs": "Ministarstvo finansija i trezora BiH",
                             "label": "Neslužbeni prečišćeni tekst", "evidence": "Text: 'Neslužbeni prečišćeni tekst"}
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
