#!/usr/bin/env python3
"""Ingests implementing bylaws of the state Zakon o javnim nabavkama (roadmap phase 4, public procurement sweep,
stage 1b; MH-111).

  python3 scripts/corpus/procurement_bylaws.py [--offline] [--only SLUG] [--list]

Scope: BiH has one public procurement law for every level, the state Zakon o javnim nabavkama (39/14, 59/22, 50/24;
corpus/state/zakon-o-javnim-nabavkama), so its bylaws are state acts that bind the contracting authorities of FBiH, RS
and Brčko District too; the entities and Brčko have no procurement law of their own and so no procurement bylaws.
The bylaws were listed from the act lists of Službeni glasnik BiH 2014–2026 (gazette_toc.py, MH-111; see
corpus/SOURCES.md "Public procurement bylaws (MH-111)", which also lists those not ingested and why). This file
records, per ingested bylaw, its source, how the act is cut out of it and every correction, so the ingest can be
repeated when a bylaw is amended (roadmap phase 6).

Sources: the act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML), as for the state tax bylaws
(tax_bylaws.py). The act page of the Uputstvo za pripremu modela tenderske dokumentacije i ponuda (90/14) holds no
text, so that act is read from the free PDF of the whole issue 90/14 (text layer; the Bosnian version, cut from its
enacting sentence to its signature). Amending acts are applied by amend.py (edits in scripts/corpus/amendments/), and
every inserted text is checked against the amending act's page (labour_bylaws.apply_amendments).

Forms, annexes and programmes printed after an act's last article (obrasci, aneksi, prilog), which the act pages show
as images or tables, are not ingested; each act's notes say so. --offline re-splits the originals already downloaded
to corpus/state/<slug>/raw/.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws as lb  # noqa: E402  (sources, cut and amendments are shared)
import tax_bylaws as tb  # noqa: E402  (line preparation: joins, continuations, corrections)
from fetch_act import ROOT, check_sequence, count_articles, split_articles  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=1&GodinaIzdanja={}"

SOURCE = ("Text: the act page of Službeni glasnik BiH on sluzbenilist.ba (free HTML). sluzbenilist.ba says the act 'was "
          "not entered in Bosnian' ('Ovaj akt nije unešen na bosanskom jeziku'); the Latin text the page shows is the one "
          "taken (its wording is Bosnian).")
TOC = ("Amendments: the act lists of Službeni glasnik BiH 2014–2026 (gazette_toc.py, read 2026-12-15, MH-111) list {}. "
       "Issues whose page lists no act and whose PDF was not conclusive are not covered (gazette_toc.py prints them; 1 to "
       "13 a year).")
NO_AMENDMENT = "no act amending or repealing this one"
LAW = ("The law it implements, the Zakon o javnim nabavkama, binds the contracting authorities of every level (čl. 4, 5), "
       "so this state bylaw applies in FBiH, RS and Brčko District too.")
LAW_59_22 = ("Adopted under the law as it stood in 39/14; the law was later amended by 59/22 and 50/24, and this bylaw "
             "was not adapted to them: where it cites or repeats a provision of the law, read it with "
             "corpus/state/zakon-o-javnim-nabavkama.")

ACTS = [
    {
        "slug": "pravilnik-o-postupku-direktnog-sporazuma",
        "title": "Pravilnik o postupku direktnog sporazuma",
        "gazette": "Službeni glasnik BiH 90/14",
        "url": SL + "Np6FZDFrrohz4nh78h77I=",
        "start": "Na osnovu člana 90. Zakona o javnim nabavkama",
        "end": "Broj 01-02-2-2236-4/14",
        "published": {"issue": "90/14", "date": "2014-11-18",
                      "source": "act list of Službeni glasnik BiH 90/14 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Bylaw of the director of the Agencija za javne nabavke Bosne i Hercegovine, with the prior consent of the "
            "Agency's Board, under Zakon o javnim nabavkama čl. 90 (direct agreement), dated 11 November 2014; Službeni "
            "glasnik BiH 90/14 (18. 11. 2014), applied from 27 November 2014 (čl. 9). " + LAW,
            SOURCE,
            LAW_59_22 + " The act lists show no newer rulebook on direct agreement. Its čl. 2 (6.000,00 KM a year for "
            "like goods, services or works), čl. 4 st. 3 (a written decision opens the procedure) and čl. 7 (a contract "
            "above 1.000,00 KM) differ from the law as it now reads (čl. 87 st. 3: 6.000,00 KM per purchase and 10.000,00 "
            "KM a year; čl. 18 st. 3: no written decision; čl. 90 st. 5: concluded by attaching the invoice); a lead for "
            "the candidates stage, not examined here.",
            TOC.format(NO_AMENDMENT),
        ],
    },
    {
        "slug": "pravilnik-o-formi-garancije-za-ozbiljnost-ponude-i-izvrsenje-ugovora",
        "title": "Pravilnik o formi garancije za ozbiljnost ponude i izvršenje ugovora",
        "gazette": "Službeni glasnik BiH 90/14",
        "url": SL + "Sgztz5k76kjn45hWfM9kcVHM=",
        "start": "Na osnovu člana 61. stav (1) Zakona o upravi",
        "end": "Broj 01-02-2-2240-2/14",
        "published": {"issue": "90/14", "date": "2014-11-18",
                      "source": "act list of Službeni glasnik BiH 90/14 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Bylaw of the director of the Agencija za javne nabavke Bosne i Hercegovine, with the consent of the Agency's "
            "Board, under Zakon o upravi čl. 61 st. 1 and Zakon o javnim nabavkama čl. 61 st. 6 (guarantees), dated 12 "
            "November 2014; Službeni glasnik BiH 90/14 (18. 11. 2014); in force on the eighth day after publication, "
            "applied from 27 November 2014 (čl. 8 st. 2). " + LAW,
            SOURCE,
            LAW_59_22,
            "Forms not ingested: the forms of the bank guarantee for the seriousness of the tender and for the proper "
            "performance of the contract (čl. 2 st. 1, čl. 6 st. 2: 'dat u prilogu ovog Pravilnika'), which the act page "
            "does not print as text.",
            TOC.format(NO_AMENDMENT),
        ],
    },
    {
        "slug": "uputstvo-o-nacinu-vodjenja-zapisnika-o-otvaranju-ponuda",
        "title": "Uputstvo o načinu vođenja zapisnika o otvaranju ponuda",
        "gazette": "Službeni glasnik BiH 90/14",
        "url": SL + "5RIQwYGOgohz4nh78h77c=",
        "start": "Na osnovu člana 63. stav (5) i člana 92. stav (6) Zakona o javnim nabavkama",
        "end": "Broj 01-02-2-2238-2/14",
        "published": {"issue": "90/14", "date": "2014-11-18",
                      "source": "act list of Službeni glasnik BiH 90/14 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Instruction of the director of the Agencija za javne nabavke Bosne i Hercegovine, with the consent of the "
            "Agency's Board, under Zakon o javnim nabavkama čl. 63 st. 5 and čl. 92 st. 6, dated 11 November 2014; "
            "Službeni glasnik BiH 90/14 (18. 11. 2014); in force on the eighth day after publication, applied from 27 "
            "November 2014 (čl. 3). " + LAW,
            SOURCE,
            LAW_59_22,
            "Annex not ingested: the form of the minutes of the opening of tenders ('obrascu zapisnika koji je u Aneksu', "
            "čl. 1 st. 1), with tables 11 a) and 11 b) (čl. 1 st. 2–3), which the act page does not print as text.",
            TOC.format(NO_AMENDMENT),
        ],
    },
    {
        "slug": "uputstvo-za-pripremu-modela-tenderske-dokumentacije-i-ponuda",
        "title": "Uputstvo za pripremu modela tenderske dokumentacije i ponuda",
        "gazette": "Službeni glasnik BiH 90/14, 20/15",
        "url": ISSUE.format(90, 2014),
        "start": "Na osnovu čl. 53. stav (3), 55., 57., 58., 66., 67. i 88.",
        "end": "Broj 01-02-2-2239-2/14",
        "also": [SL + "yEHGAyDHbG8=", SL + "yO9Dohz4nh78h77cn66Ho="],
        # the enacting sentence is broken after its first line
        "joins": ["Na osnovu čl. 53. stav (3), 55., 57., 58., 66., 67. i 88."],
        # division and sub-titles, set on the articles after the split (TD_PARTS, TD_SECTIONS)
        "replace_lines": [(line, "", "a division or sub-title, recorded as the articles' 'part' or 'section'")
                          for line in ["I. GLAVA", "Opšte odredbe", "II. GLAVA", "Odredbe o tenderskoj dokumentaciji",
                                       "III. GLAVA", "Odredbe o ponudi", "Postupak prijema ponuda",
                                       "Poređenje cijena ponuda", "IV. GLAVA",
                                       "Sadržaj zapisnika o pregledu i ocjeni ponuda", "V. GLAVA",
                                       "Prelazne i završne odredbe"]]
                         + [("(Alternativna ponuda) Ukoliko je tenderskom dokumеntacijom dopuštno dostavljanje "
                             "alternativne ponude, onda je ponuđač dužan dostaviti dokaze da alternativna ponuda "
                             "zadovoljava minimum postavljenih zahtjeva u tenderskoj dokumentaciji, kao i detaljno "
                             "obrazloženje alternativne ponude.",
                             "(Alternativna ponuda)\nUkoliko je tenderskom dokumеntacijom dopuštno dostavljanje "
                             "alternativne ponude, onda je ponuđač dužan dostaviti dokaze da alternativna ponuda "
                             "zadovoljava minimum postavljenih zahtjeva u tenderskoj dokumentaciji, kao i detaljno "
                             "obrazloženje alternativne ponude.",
                             "the article's title, which the text layer puts on the line of its text"),
                            ("(Stupanje na snagu Uputstva) Ovo Uputstvo stupa na snagu danom objave u \"Službenom "
                             "glasniku BiH\", a primjenjuje se počev od 27.11.2014. godine.",
                             "(Stupanje na snagu Uputstva)\nOvo Uputstvo stupa na snagu danom objave u \"Službenom "
                             "glasniku BiH\", a primjenjuje se počev od 27.11.2014. godine.",
                             "the article's title, which the text layer puts on the line of its text")],
        # a point cited across a line break ('tač.' / 'a) do d) Zakona'), read as a new list item otherwise
        "continuations": [r"a\) do d\) (i \(4\) )?Zakona", r"Zakona;$", r"j\) ovoga člana neće"],
        "corrections": [("adresa epošte", "adresa e-pošte",
                         "the hyphen of 'e-pošte' at a line end, which pdf_text.py takes for a hyphenation; the "
                         "Croatian version of the issue prints 'e-pošte'")],
        "set_parts": [("čl. 1", "čl. 1", "I. GLAVA - Opšte odredbe"),
                  ("čl. 2", "čl. 7", "II. GLAVA - Odredbe o tenderskoj dokumentaciji"),
                  ("čl. 8", "čl. 17", "III. GLAVA - Odredbe o ponudi"),
                  ("čl. 18", "čl. 20", "IV. GLAVA - Sadržaj zapisnika o pregledu i ocjeni ponuda"),
                  ("čl. 21", "čl. 22", "V. GLAVA - Prelazne i završne odredbe")],
        "set_sections": [("čl. 15", "čl. 16", "Postupak prijema ponuda"), ("čl. 17", "čl. 17", "Poređenje cijena ponuda")],
        "titles_in_notes": True,
        "published": {"issue": "90/14", "date": "2014-11-18",
                      "source": "act list of Službeni glasnik BiH 90/14 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Instruction of the director of the Agencija za javne nabavke Bosne i Hercegovine, with the prior consent of "
            "the Agency's Board (13th session, 3 November 2014), under Zakon o javnim nabavkama čl. 53 st. 3, 55, 57, 58, "
            "66, 67 and 88; Službeni glasnik BiH 90/14 (18. 11. 2014). " + LAW,
            "Text: the act page of 90/14 on sluzbenilist.ba holds no text of this act (only the page frame), so it is "
            "read from the free PDF of the whole issue 90/14 on sluzbenilist.ba (text layer, extracted by pdf_text.py): "
            "the Bosnian version, cut from its enacting sentence to its signature line; the Croatian and Serbian "
            "versions that follow it are not used.",
            "Uputstvo o izmjeni Uputstva za pripremu modela tenderske dokumentacije i ponuda, Službeni glasnik BiH 20/15 "
            "(9. 3. 2015; director of the Agency, 9 February 2015; act page on sluzbenilist.ba): it changes only Annex I "
            "(the tender form, renamed 'Aneks II - Obrazac za ponudu', and the price forms) and three statements of "
            "qualification printed with the annexes, none of the articles; nothing of it is applied here.",
            LAW_59_22,
            "Annexes not ingested: the tender form, price forms and statements (Aneks 1, čl. 3 st. 2 tač. b) 7); "
            "Aneks 2–8, čl. 21 st. 1), which the issue prints after the three language versions.",
            "Kept as printed: čl. 3 has paragraphs (1), (2), (4) to (7), no (3) (the Croatian version too); in čl. 18 "
            "st. 1 and čl. 20 st. 1 the points from z) on run on in one line ('z) … aa) … bb) …'); 'dokumеntacijom' in "
            "čl. 10 with a Cyrillic 'е'; čl. 21 st. 1 tač. e) 'stav 81)' for 'stav (1)' and 'Anks 8'.",
            "Divisions: the act is divided into five 'GLAVA' (I. Opšte odredbe, čl. 1; II. Odredbe o tenderskoj "
            "dokumentaciji, čl. 2–7; III. Odredbe o ponudi, čl. 8–17; IV. Sadržaj zapisnika o pregledu i ocjeni ponuda, "
            "čl. 18–20; V. Prelazne i završne odredbe, čl. 21–22), recorded as each article's 'part' ('I. GLAVA - Opšte "
            "odredbe'); the sub-titles 'Postupak prijema ponuda' (over čl. 15) and 'Poređenje cijena ponuda' (over čl. "
            "17) as 'section', 'Postupak prijema ponuda' taken to run to čl. 16 (the next sub-title).",
            TOC.format("no act amending or repealing this one other than 20/15"),
        ],
    },
    {
        "slug": "uputstvo-o-uslovima-i-nacinu-objavljivanja-obavjestenja-i-dostavljanja-izvjestaja-o-postupcima-javnih-"
                "nabavki-na-portalu-javnih-nabavki",
        "title": "Uputstvo o uslovima i načinu objavljivanja obavještenja i dostavljanja izvještaja o postupcima javnih "
                 "nabavki na Portalu javnih nabavki",
        "gazette": "Službeni glasnik BiH 80/22",
        "url": SL + "bprha6Fdkgw=",
        "start": "Na osnovu člana 36. stav (2), člana 74. stav (3), člana 75. stav (1) i člana 90. stav (6)",
        "end": "Broj 02-02-2-806-17/22",
        "published": {"issue": "80/22", "date": "2022-12-09",
                      "source": "act list of Službeni glasnik BiH 80/22 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Instruction of the director of the Agencija za javne nabavke Bosne i Hercegovine, with the consent of the "
            "Agency's Board, under Zakon o javnim nabavkama čl. 36 st. 2, čl. 74 st. 3, čl. 75 st. 1 and čl. 90 st. 6 (as "
            "amended by 59/22) and Zakon o upravi čl. 61 st. 1, dated 5 December 2022; Službeni glasnik BiH 80/22 (9. 12. "
            "2022); in force on the day it was adopted, applied from 10 December 2022. It replaced the Uputstvo o uslovima "
            "i načinu objavljivanja obavještenja i dostavljanja izvještaja u postupcima javnih nabavki u informacionom "
            "sistemu 'e-Nabavke' (90/14, 53/15). " + LAW,
            SOURCE,
            TOC.format(NO_AMENDMENT),
        ],
    },
    {
        "slug": "uputstvo-o-uslovima-i-nacinu-na-koji-sektorski-ugovorni-organ-dodjeljuje-ugovore-povezanom-preduzecu",
        "title": "Uputstvo o uslovima i načinu na koji sektorski ugovorni organ dodjeljuje ugovore povezanom preduzeću, "
                 "poslovnom partnerstvu ili sektorskom ugovornom organu koji je sastavni dio poslovnog partnerstva",
        "gazette": "Službeni glasnik BiH 97/14",
        "url": SL + "9cjn6Q1jOGA=",
        "start": "Na osnovu člana 86. stav (2) Zakona o javnim nabavkama",
        "end": "VM broj 192/14",
        "replace_lines": [("UPUTSTVO", "", "the act's title"),
                          ("O USLOVIMA I NAČINU NA KOJI SEKTORSKI UGOVORNI ORGAN DODJELJUJE UGOVORE POVEZANOM "
                           "PREDUZEĆU, POSLOVNOM PARTNERSTVU ILI SEKTORSKOM UGOVORNOM ORGANU KOJI JE SASTAVNI DIO "
                           "POSLOVNOG PARTNERSTVA", "", "the act's title, which the splitter would take for a division")],
        "published": {"issue": "97/14", "date": "2014-12-16",
                      "source": "act list of Službeni glasnik BiH 97/14 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Instruction of the Council of Ministers of BiH, on the proposal of the Agencija za javne nabavke and with the "
            "prior consent of its Board, under Zakon o javnim nabavkama čl. 86 st. 2 (sector contracting authorities) and "
            "Zakon o Vijeću ministara čl. 17, adopted at its 113th session on 27 November 2014; Službeni glasnik BiH 97/14 "
            "(16. 12. 2014); in force on the eighth day after publication. The slug is shortened; the title is the act's "
            "own. " + LAW,
            SOURCE + " Kept as published: 'dodjeljujе' in čl. 1 st. 1 with a Cyrillic 'е'.",
            LAW_59_22,
            TOC.format(NO_AMENDMENT),
        ],
    },
    {
        "slug": "pravilnik-o-uspostavljanju-i-radu-komisije-za-nabavke",
        "title": "Pravilnik o uspostavljanju i radu komisije za nabavke",
        "gazette": "Službeni glasnik BiH 103/14, 49/23",
        "url": SL + "pohz4nh78h77bIgmkrWkE=",
        "start": "Na osnovu člana 17. Zakona o Vijeću ministara",
        "end": "VM broj 211/14",
        "set_parts": [("čl. 1", "čl. 2", "OPĆE ODREDBE")],
        "published": {"issue": "103/14", "date": "2014-12-30",
                      "source": "act list of Službeni glasnik BiH 103/14 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "amendments": [{"act": "49/23", "file": "49-23.html", "url": SL + "WzNCEUzbyMg="}],
        "notes": [
            "Bylaw of the Council of Ministers of BiH, on the proposal of the Agencija za javne nabavke, under Zakon o "
            "Vijeću ministara čl. 17 and Zakon o javnim nabavkama čl. 13 st. 2 (procurement commission), adopted at its "
            "114th session on 8 December 2014; Službeni glasnik BiH 103/14 (30. 12. 2014); in force on the eighth day "
            "after publication, applied from 27 November 2014 (as printed). " + LAW,
            SOURCE,
            "Not an official consolidated text: 103/14 with the Pravilnik o izmjenama i dopuni Pravilnika o uspostavljanju "
            "i radu komisije za nabavke (Službeni glasnik BiH 49/23, 14. 7. 2023; Council of Ministers, 13th session, 1 "
            "June 2023; act page on sluzbenilist.ba) applied: the title of čl. 4 replaced, a new st. 2 inserted, st. 3 "
            "(now 4) replaced and the former st. 4 deleted. 49/23 prints the new title with a space after the opening "
            "quotation mark and a full stop at its end; the title is taken without them, like the act's other titles.",
            LAW_59_22,
            TOC.format("no act amending or repealing this one other than 49/23"),
        ],
    },
    {
        "slug": "pravilnik-o-postupku-dodjele-ugovora-o-uslugama-iz-aneksa-ii-zakona-o-javnim-nabavkama",
        "title": "Pravilnik o postupku dodjele ugovora o uslugama iz Aneksa II. Zakona o javnim nabavkama",
        "gazette": "Službeni glasnik BiH 2/23",
        "url": SL + "jWEob01kuW0=",
        "start": "Na osnovu člana 8. stav (2) a u vezi sa članom 92. stav (7)",
        "end": "VM broj 182/22",
        "published": {"issue": "2/23", "date": "2023-01-10",
                      "source": "act list of Službeni glasnik BiH 2/23 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Bylaw of the Council of Ministers of BiH, on the proposal of the Agencija za javne nabavke and with the prior "
            "consent of its Board, under Zakon o javnim nabavkama čl. 8 st. 2 and čl. 92 st. 7 (as amended by 59/22) and "
            "Zakon o Vijeću ministara čl. 17, adopted at its 85th extraordinary session on 28 December 2022; Službeni "
            "glasnik BiH 2/23 (10. 1. 2023); in force on the day after publication. It repealed the Pravilnik o postupku "
            "dodjele ugovora o uslugama iz Aneksa II. Dio B Zakona o javnim nabavkama (66/16), which had replaced 104/14. "
            + LAW,
            SOURCE,
            TOC.format(NO_AMENDMENT),
        ],
    },
    {
        "slug": "pravilnik-o-uslovima-i-nacinu-koristenja-e-aukcije",
        "title": "Pravilnik o uslovima i načinu korištenja e-aukcije",
        "gazette": "Službeni glasnik BiH 80/23",
        "url": SL + "IdLowgF1MSo=",
        "start": "Na osnovu člana 123. stava (2) Zakona o javnim nabavkama",
        "end": "VM broj 270/23",
        "published": {"issue": "80/23", "date": "2023-11-24",
                      "source": "act list of Službeni glasnik BiH 80/23 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Bylaw of the Council of Ministers of BiH, on the proposal of the Agencija za javne nabavke, under Zakon o "
            "javnim nabavkama čl. 123 st. 2 and Zakon o Vijeću ministara čl. 17, adopted at its 25th session on 3 October "
            "2023; Službeni glasnik BiH 80/23 (24. 11. 2023); in force on the eighth day after publication, applied from 1 "
            "January 2024. It repealed the Pravilnik o uslovima i načinu korištenja e-Aukcije (66/16). " + LAW,
            SOURCE + " The page prints a stray line 'EI' above the enacting sentence; it is left out (the act is cut from "
            "the enacting sentence).",
            TOC.format(NO_AMENDMENT),
        ],
    },
    {
        "slug": "pravilnik-o-pracenju-postupaka-javnih-nabavki",
        "title": "Pravilnik o praćenju postupaka javnih nabavki",
        "gazette": "Službeni glasnik BiH 72/16",
        "url": SL + "r7Zf2bY8N3M=",
        "start": "Na osnovu člana 17. Zakona o Vijeću ministara",
        "end": "VM broj 196/16",
        "published": {"issue": "72/16", "date": "2016-09-27",
                      "source": "act list of Službeni glasnik BiH 72/16 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Bylaw of the Council of Ministers of BiH under Zakon o Vijeću ministara čl. 17 and Zakon o javnim nabavkama "
            "čl. 92 st. 3 tač. e) (monitoring by the Agency), adopted at its 71st session on 31 August 2016; Službeni "
            "glasnik BiH 72/16 (27. 9. 2016); in force on the eighth day after publication. It repealed the Pravilnik o "
            "monitoringu postupaka javnih nabavki (48/08, 50/10). " + LAW,
            SOURCE,
            LAW_59_22,
            TOC.format(NO_AMENDMENT),
        ],
    },
    {
        "slug": "pravilnik-o-obuci-sluzbenika-za-javne-nabavke",
        "title": "Pravilnik o obuci službenika za javne nabavke",
        "gazette": "Službeni glasnik BiH 8/18, 31/23",
        "url": SL + "8iu4i7LXBvE=",
        "start": "Na osnovu člana 92. stav (3) tačke i) Zakona o javnim nabavkama",
        "end": "VM broj 313/17",
        # the list of čl. 13 ends the article; the splitter would read its last items as a title over čl. 14
        "continuations": [(r"a\) Program obuke službenika", "\n"), (r"b\) Izvještaj Agencije \(Aneks I\)", "\n"),
                          (r"c\) Ocjena učesnika obuke", "\n")],
        "published": {"issue": "8/18", "date": "2018-02-02",
                      "source": "act list of Službeni glasnik BiH 8/18 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "amendments": [{"act": "31/23", "file": "31-23.html", "url": SL + "UFgztz5k76kjn45hODZiwzCU="}],
        "notes": [
            "Bylaw of the Council of Ministers of BiH, with the prior consent of the Board of the Agencija za javne "
            "nabavke, under Zakon o javnim nabavkama čl. 92 st. 3 tač. i) and Zakon o Vijeću ministara čl. 17, adopted at "
            "its 122nd session on 24 November 2017; Službeni glasnik BiH 8/18 (2. 2. 2018); in force on the eighth day "
            "after publication. " + LAW,
            SOURCE,
            "Not an official consolidated text: 8/18 with the Pravilnik o izmjenama i dopunama Pravilnika o obuci "
            "službenika za javne nabavke (Službeni glasnik BiH 31/23, 5. 5. 2023; Council of Ministers, 9th session, 12 "
            "April 2023; act page on sluzbenilist.ba) applied: čl. 4 numbered '(1)' and a new st. 2; čl. 5 st. 3 'svojoj "
            "veb stranici' replaced and st. 5 deleted; čl. 7 st. 2 the full stop after '30' replaced by new words; čl. 8 "
            "st. 3 and 4 words replaced.",
            "Readings of 31/23: čl. 4 replaces 'svojoj veb stranci' in čl. 8 st. 3, where 8/18 prints 'svojoj veb "
            "stranici' (the slip is 31/23's; the words 8/18 prints are replaced). čl. 3 deletes the full stop after '30' in čl. 7 st. 2 and adds its words there; the "
            "sentence then ends without a full stop, as 31/23 gives none ('…putem vebinara').",
            "Programme and annexes not ingested: the Prilog (Program obuke službenika za javne nabavke: duration, method "
            "and the 33 topics of the training) and Aneks I and II (forms of the Agency's report and of the "
            "participants' assessment), čl. 13; the programme is printed after the signature, the annexes are not printed "
            "as text.",
            LAW_59_22,
            TOC.format("no act amending or repealing this one other than 31/23"),
        ],
    },
    {
        "slug": "pravilnik-o-provodjenju-zajednicke-nabavke-centralizovane-nabavke-i-uspostavljanju-centralnog-"
                "nabavnog-organa",
        "title": "Pravilnik o provođenju zajedničke nabavke, centralizovane nabavke i uspostavljanju centralnog nabavnog "
                 "organa",
        "gazette": "Službeni glasnik BiH 29/24",
        "url": SL + "A4MoKgztz5k76kjn45hy2o8s=",
        "start": "Na osnovu člana 4. stav (2) Zakona o javnim nabavkama",
        "end": "VM broj 63/24",
        "published": {"issue": "29/24", "date": "2024-05-03",
                      "source": "act list of Službeni glasnik BiH 29/24 on sluzbenilist.ba (gazette_toc.py, MH-111)"},
        "notes": [
            "Bylaw of the Council of Ministers of BiH under Zakon o javnim nabavkama čl. 4 st. 2 (as amended by 59/22) and "
            "Zakon o Vijeću ministara čl. 17, adopted at its 42nd session on 12 March 2024; Službeni glasnik BiH 29/24 (3. "
            "5. 2024); in force on the eighth day after publication. It repealed the Pravilnik o provođenju postupka "
            "zajedničke nabavke i osnivanje centralnog nabavnog organa (55/15; the act cites it as 'Pravilnik o zajedničkoj "
            "nabavci i centralnom nabavnom organu'). " + LAW,
            SOURCE,
            TOC.format(NO_AMENDMENT),
        ],
    },
]
for _act in ACTS:
    _act["jurisdiction"] = "state"


def build(act: dict, offline: bool) -> None:
    lines, extra = tb.prepare_lines(act, offline)
    notes = list(act["notes"]) + extra
    articles = split_articles(lines, preamble_start=act["start"], **act.get("layout", {}))
    ids = [a["article"] for a in articles]
    for key, label in (("set_parts", "part"), ("set_sections", "section")):
        for first, last, title in act.get(key, []):
            for a in articles[ids.index(first):ids.index(last) + 1]:
                a[label] = title
            if key == "set_parts" and not act.get("titles_in_notes"):
                notes.append(f"The division title '{title}' over {first}–{last}, which the splitter reads as the "
                             "act's own title, is set on those articles.")
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['slug']}: irregular article sequence: {problems}")
    if act.get("amendments"):
        log = lb.apply_amendments(act, articles, offline)
        notes.append("Amendments applied by scripts/corpus/procurement_bylaws.py (amend.py, edits in scripts/corpus/"
                     f"amendments/state-{act['slug']}.json; every inserted text was found in the amending act): "
                     + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": "bylaw",
        "gazette": act["gazette"],
        "source_urls": [act["url"]] + act.get("also", []) + [a["url"] for a in act.get("amendments", [])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
        "published": act["published"],
    }
    base = lb.folder(act)
    base.mkdir(parents=True, exist_ok=True)
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the prepared lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        if args.list:
            print("\n".join(tb.prepare_lines(act, args.offline)[0]))
            continue
        build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
