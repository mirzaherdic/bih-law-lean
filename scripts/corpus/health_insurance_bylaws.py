#!/usr/bin/env python3
"""Ingests implementing bylaws of the health insurance laws (roadmap phase 4, health insurance sweep, stage 1b; MH-124,
MH-395, MH-400, MH-401, MH-411, MH-416, MH-425).

  python3 scripts/corpus/health_insurance_bylaws.py [--offline] [--only SLUG] [--list]

Scope: the main bylaws (rulebooks) of the laws ingested by MH-123/MH-340/MH-341 that are freely available from an
official source. The survey of the four legal orders, with what could not be read and why, is in corpus/sources/
("Health insurance bylaws (MH-124)", "Health insurance bylaws, part 2 (MH-395)" and "… part 3 (MH-416)").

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
  - FBiH: the gazette pages of Službene novine Federacije BiH that the inspection authority of West Herzegovina Canton
    (Uprava za inspekcijske poslove ŽZH) posts on uip-zzh.com; the 2002 pages are set in the old YU font, decoded line
    by line (act["decode"] = yu_font.decode), and their paragraphs are not numbered (line_paragraphs). The Naredba o
    standardima i normativima (MH-401, MH-411) is read in Bosnian from the copies of the Sarajevo Canton Ministry of
    Health (82/14), the FBiH Institute of Public Health (107/14) and the Federal Ministry (58/18); its 1/26 amendment
    is a scan posted by JZU Dom zdravlja Tuzla, transcribed in GAZETTE_1_26.

  - RS, transcribed (MH-416): the Fund's copies of 44/23, 48/23 and 72/23 were printed with 'Microsoft: Print To
    PDF', which draws the Cyrillic letters as outlines. They were transcribed by hand from renderings
    (render_outlines.py --text) into scripts/corpus/transcribed/; act["read"] = transcribed reads them, and
    check_transcription.py compares their digits, Latin letters and punctuation with the PDF's text layer inside
    act["regions"] on every build. A transcribed amending act gives "transcription_file" and "regions" the same way.
    The Cyrillic letters are checked too (MH-455): the files are set in the font of 71/23 and 49/23, so outline_text.py
    reads their outlines with a glyph table per file (scripts/corpus/outline_glyphs/), and act["outline"] (or the
    amendment's) has every build compare that reading with the transcription word by word (outline_cross_check).
    106/23 (MH-425) is a scan traced to vector paths with no text at all: transcribed the same way from renderings
    (render_outlines.py), with no "regions". Its trace repeats each letter as one fixed path, in shapes of its own, so
    outline_text.py reads it with a table labelled for it alone (MH-461), and act["outline"] checks every word,
    digits and punctuation included.

The RS refund instruction is divided into points ('1. …'), not articles: points_as_articles stores point N as čl. N.
The FBiH Odluka o utvrđivanju osnovnog paketa zdravstvenih prava (21/09; Croatian gazette text, MH-400) is divided into
points I.–XX.: roman_points_as_articles stores point I as čl. I, and PACKAGE_ITEM keeps its items in their paragraphs.

Forms and lists printed after an act's last article (prilozi, obrasci) are not ingested; each act's notes say so. The
exceptions: Прилог 1 of the RS rulebook on medical devices, the List of devices (MH-456), and Прилог 1 and 2 of the RS
rulebook on medical rehabilitation, the List of diseases and the proposal form, in the 53/26 version and as first
published in 69/24 (MH-467), and the same two annexes of its predecessor 49/23, read glyph by glyph (MH-473):
act["annex"] appends them after the build (rs_medical_devices_list.py, rs_rehabilitation_annexes.py,
rs_rehabilitation_annexes_49_23.py). --offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_transcription  # noqa: E402
import labour_bylaws as lb  # noqa: E402  (source, cut, joins, corrections, amendments and the build are shared)
import yu_font  # noqa: E402

FUND = "https://zdravstvo-srpske.org/wp-content/uploads/"
FUND_LIST = "https://zdravstvo-srpske.org/propisi-i-dokumenti/propisi/pravilnici/"
SL = "https://www.sluzbenilist.ba/page/akt/"
ZZH = "https://uip-zzh.com/Datoteke/Legislativa/"
ZZH_SOURCE = ("Text: the gazette pages of Službene novine Federacije BiH as posted by the Uprava za inspekcijske poslove "
              "Županije Zapadnohercegovačke (the inspection authority of West Herzegovina Canton) on its page "
              "'Legislativa → Inspektorat zdravstva i veterinarstva' (https://uip-zzh.com/zakoni-detaljno?id=5, read "
              "2026-12-16). The PDF is a page range of the gazette issue with a text layer; it holds the end of an "
              "earlier act before this one, which is cut off.")

RS_SOURCE = ("Text: the gazette pages as posted by the Health Insurance Fund of RS (Fond zdravstvenog osiguranja "
             "Republike Srpske) on its page 'Propisi → Pravilnici' (" + FUND_LIST + ", read through the site's "
             "WordPress API on 2026-12-16). The PDF has a text layer (Cyrillic, extracted by pdf_text.py); the gazette "
             "number and date are those of the page's running header. The PDF holds other acts of the same issue "
             "before and after this one; they are cut off.")
RS_TOC = ("the act lists of Službeni glasnik Republike Srpske 2023–2026 (gazette_toc.py on online.slglasnik.org, read "
          "2026-12-16, MH-124; issues 2024/074 and 104 list no act and were not conclusive)")
RS_LIST = "Amendments: the Fund's page (read 2026-12-16) and " + RS_TOC + " list {}."
SPLIT = "a word the text layer splits with a space"
HYPHEN = "a word hyphenated at a line end, which the text layer gives as 'X - Y'"
COMPOUND = ("a compound hyphenated at a line end, which the text layer joins without its hyphen; the act writes it "
            "with the hyphen elsewhere")
NUMBER = "a document number the text layer breaks after a hyphen"
HEADER = "the gazette's running header, which the text layer puts inside the paragraph"
# Items of the FBiH Odluka o utvrđivanju osnovnog paketa zdravstvenih prava that fetch_act.LIST_ITEM does not know and
# that stay in their paragraph: 'a. Pro gram …', '4.1. hematološki …', '2. Preventivni programi za odrasle' (MH-400).
PACKAGE_ITEM = re.compile(r"^(\d{1,2}\.(\d{1,2}\.)?|[a-g]\.)\s")
AMENDMENTS_21_09 = ("Amendments: the act lists of Službene novine FBiH 2009–2026 (gazette_toc.py --gazette fbih --match "
                    "'OSNOVNOG PAKETA' --match 'PAKETA ZDRAVSTVENIH', read 2026-12-16, MH-400; 1 833 issues) list 21/09 "
                    "itself and no act amending it (MH-124 found none either); six issues list no act and their PDFs "
                    "were not conclusive (2012/072, 2018/090, 2019/059 and 061, 2022/004 and 005).")
LAW_RS = "Zakon o obaveznom zdravstvenom osiguranju (RS; corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju)"

NAREDBA_TOC = ("Amendments: the act lists of Službene novine FBiH 2014–2026 (gazette_toc.py --gazette fbih --match "
               "'STANDARDIMA I NORMATIVIMA', read 2026-12-16, MH-401; 1 333 issues) list 82/14 itself and the Naredbe o "
               "izmjenama i dopunama of 107/14, 58/18 and 1/26, and no other act of this title; issues 2018/090, 2019/059 "
               "and 061, 2022/004 and 005 list no act and their PDF was not conclusive.")
MZKS_82_14 = "https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/naredba_plava_knjiga.pdf"
ZZJZ_107_14 = "https://www.zzjzfbih.ba/wp-content/uploads/2014/10/Naredba-FMZ-standardi-i-normativi-ZZ-Sl-N-107-14.pdf"
DZT_1_26 = "https://dztuzla.ba/wp-content/uploads/2026/02/Standardi-i-normativi-iz-obaveznog-zdravstvenog-osiguranja-FBIH.pdf"
# Službene novine FBiH 1/26, pp. 106–107: the Bosnian text of the Naredba o izmjenama i dopunama, from a scan with no
# text layer (JZU Dom zdravlja Tuzla's copy, DZT_1_26). Transcribed from renderings of the scan's two layers (the CCITT
# text masks and the JPEG background, which holds some letters the masks miss), MH-411; one paragraph per line, the
# line breaks and the hyphenation of the page undone, quotation marks as printed ('zavoda"."' at the end of IIa st. 4).
GAZETTE_1_26 = """\
Na osnovu člana 35. stav (4) Zakona o zdravstvenom osiguranju ("Službene novine Federacije BiH", br. 30/97, 7/02, \
70/08, 48/11, 36/18 i 61/22), federalni ministar zdravstva donosi
NAREDBU
O IZMJENAMA I DOPUNAMA NAREDBE O STANDARDIMA I NORMATIVIMA ZDRAVSTVENE ZAŠTITE IZ OBAVEZNOG ZDRAVSTVENOG \
OSIGURANJA U FEDERACIJI BOSNE I HERCEGOVINE
I.
U Naredbi o standardima i normativima zdravstvene zaštite iz obaveznog zdravstvenog osiguranja u Federaciji Bosne i \
Hercegovine ("Službene novine Federacije BiH", br. 82/14, 107/14 i 58/18), u tački I. Prilog 1. "Standardi i \
normativi" mijenja se i glasi i čini sastavni dio ove naredbe (Prilog 1.).
II.
Iza tačke II. dodaje se nova tačka IIa. koja glasi:
"IIa.
(1) Standardi i normativi zdravstvene zaštite iz obaveznog zdravstvenog osiguranja ovom naredbom se utvrđuju kao \
minimum standarda i normativa.
(2) Prilikom izrade programa zdravstvene zaštite kantonalnog ministarstva zdravstva definisaće se mreža djelatnosti \
zdravstvene zaštite za područje kantona na način da se obezbjedi odgovarajuća dostupnost pojedinih djelatnosti \
zdravstvene zaštite uzimajući u obzir racionalno korištenje resursa.
(3) Programom zdravstvene zaštite iz stava (2) ove tačke, može se utvrditi standard i normativ zdravstvene zaštite iz \
obaveznog zdravstvenog osiguranja i iznad minimuma utvrđenog ovom naredbom, a uz obrazloženje nadležnog zavoda za \
javno zdravstvo kantona o opravdanosti. Cilj ovakvog programskog opredjeljenja je obezbjediti bolju dostupnost \
zdravstvene zaštite, unapređenje kvaliteta zdravstvene zaštite ili drugu dokazanu potrebu za zdravstvenom zaštitom \
na nivou kantona.
(4) Saglasno programu zdravstvene zaštite kantonalnog ministarstva zdravstva, standardi i normativi zdravstvene \
zaštite iz stava (3) ove tačke osnov su ugovaranja zavoda zdravstvenog osiguranja kantona sa zdravstvenim \
ustanovama, pri čemu se ne smije ugroziti poslovanje zavoda"."
III.
Tačka VI. mijenja se i glasi:
"VI.
(1) Standard hitne medicinske pomoći, higijensko-epidemiološke djelatnosti, centara za promociju zdravlja i \
prevenciju bolesti i javnog zdravstva utvrđuje se brojem stanovnika po jednom radnom timu, po specijalnosti, s tim \
da se dio sredstava finansira iz obaveznog zdravstvenog osiguranja, a dio iz budžeta.
(2) Učešće sredstava zdravstvenog osiguranja u finansiranju djelatnosti iz stava (1) ove tačke iznosi 85%.
(3) Ukoliko u određenom kantonu, udio osiguranih lica u ukupnom broju stanovnika odstupa značajno od procenta iz \
stava (2) ove tačke, kantonalno ministarstvo zdravstva može utvrditi drugi udio koji se za djelatnosti iz stava (1) \
ove tačke finansira iz sredstava obaveznog zdravstvenog osiguranja.".
IV.
Iza tačke VI. dodaje se nova tačka VIa koja glasi:
"VIa
Ukoliko se higijensko-epidemiološka djelatnost, djelatnost hitne medicinske pomoći, djelatnost ranog rasta i \
razvoja, djelatnost centara za promociju zdravlja i prevenciju bolesti, centara za mentalno zdravlje u zajednici, \
centara za fizikalnu rehabilitaciju obavlja u okviru doma zdravlja organizuje se na taj način da se uspostavlja rad \
kompletnih stručnih timova spram veličine područja za koji se osniva dom zdravlja.".
V.
Iza tačke XIII dodaje se nova tačka XIIIa. koja glasi:
"XIIIa.
(1) Sastav radnog tima je definisan određenim brojem članova tima po profilima i nivou obrazovanja.
(2) Navedeni nivo obrazovanja je po važećem kvalifikacionom okviru prikazan kao prvi ciklus VSS (Bachelor) i drugi \
ciklus VSS (Master), što podrazumijeva da je prvom ciklusu VSS ekvivalentan VŠ VI stepen obrazovanja, a drugom \
ciklusu VSS ekvivalentan je VSS VII stepen obrazovanja.
(3) Ukoliko za određenu djelatnost postoji kadar posebne struke, prednost pri popunjavanju timova će se dati tom \
profilu, a ukoliko ne postoji, uz saglasnost ministarstva, angažovaće se kadar raspoloživog profila.".
VI.
(1) Prilog 2. "Nomenklatura usluga zdravstvene zaštite", u dijelu "Nomenklatura usluga u primarnoj zdravstvenoj \
zaštiti" i u dijelu "Nomenklatura usluga javnog zdravstva", mijenja se i dopunjuje, te glasi i čini sastavni dio ove \
naredbe (Prilog 2.).
(2) Izmjene i dopune u naslovu "Nomenklatura usluga u primarnoj zdravstvenoj zaštiti" odnose se na sljedeće:
a) Usluge opšte i porodične medicine;
b) Usluge Centra za promociju zdravlja i prevenciju bolesti (CPP);
c) Usluge zdravstvene zaštite predškolske djece;
d) Usluge Centra za rani rast i razvoj;
e) Usluge zdravstvene zaštite žena i
f) Usluge zaštita zdravlja zuba i usta kod djece i mladih (do 18 godina).
(3) Dopune u dijelu "Nomenklatura usluga javnog zdravstva", odnose se na nove usluge u cilju podrške Centru za \
promociju zdravlja i prevenciju bolesti (CPP), i to za kantonalne zavode za javno zdravstvo i za Zavod za javno \
zdravstvo Federacije Bosne i Hercegovine.
(4) U preostalom dijelu Prilog 2. "Nomenklatura usluga zdravstvene zaštite" ostaje nepromijenjen.
VII.
Izuzetno od roka utvrđenog tačkom VIII. ove naredbe, standardi i normativi za djelatnost centara za promociju \
zdravlja i prevenciju bolesti mogu se primjeniti i tokom 2026. godine, ukoliko određeni dom zdravlja ispuni \
propisane uslove i ukoliko je to u skladu sa finansijskim planovima nadležnog zavoda zdravstvenog osiguranja kantona.
VIII.
Ova naredba stupa na snagu osmog dana od dana objavljivanja u "Službenim novinama Federacije BiH", a \
primjenjivaće se od 01.01.2027. godine.
Broj 02-02-7224-1/25
06. januara 2026. godine
Sarajevo
Ministar
Dr. Nediljko Rimac, s. r."""
FMOH_58_18 = ("https://fmoh.gov.ba/images/federalno_ministarstvo_zdravstva/novosti/dokumenti/Naredba_standardi_58_18.pdf")
NAREDBA_NOTES = [
    "Bylaw of the Federal Minister of Health under the Zakon o zdravstvenom osiguranju (FBiH; corpus/fbih/"
    "zakon-o-zdravstvenom-osiguranju) čl. 35 st. 4 (the standards and norms of health care from compulsory health "
    "insurance: they make the health standard of the Federation, its money value is set in points, and they are the "
    "basis of the contracts of the cantonal health insurance institutes with health institutions), 2 October 2014 "
    "(broj 01-37-6460/14); in force on the eighth day after publication and applied from 1 January 2015 (point XVII). "
    "Službene novine Federacije BiH 82/14 (8. 10. 2014). It repealed the Odluka o standardima i normativima "
    "zdravstvene zaštite iz obaveznog zdravstvenog osiguranja (5/03, 18/04, 57/07, 53/08) and the Naredbe of 36/05, "
    "6/11 and 104/13 (point XVI).",
    "**The Bosnian text is ingested** (since MH-411), the base act and all four amending acts in their Bosnian texts as "
    "published. Text of 82/14: the gazette pages 20–36 of issue 82/14 posted by the Ministry of Health of Sarajevo "
    "Canton on its page 'Propisi ministarstva' as '82/14' (" + MZKS_82_14 + ", read 2026-12-16; PDF with a text layer, "
    "its trailer damaged but readable): the Bosnian text (points on pp. 20–21, Prilog 1 on pp. 21–36), then the start "
    "of the Croatian text on p. 36. MH-401 had ingested the Croatian text of the West Herzegovina Canton inspection "
    "authority's copy (uip-zzh.com, pp. 36–52), the only complete version it found; the 1/26 amendment was found only "
    "in Bosnian (below), so the act was moved to the Bosnian text rather than mix languages.",
    "The Naredba is divided into points numbered in Roman numerals (I.–XVII.), not articles; point N is stored as the "
    "entry 'čl. N' with N in Arabic numerals (roman_points_as_articles with roman_points_arabic; points IIa, IIIa, VIa, "
    "XIIIa, XVa and XVb as 'čl. 2a', 'čl. 3a', 'čl. 6a', 'čl. 13a', 'čl. 15a' and 'čl. 15b'). Unlike the FBiH Odluka o "
    "utvrđivanju osnovnog paketa zdravstvenih prava (MH-400, 'čl. I'), the ids are Arabic because the amending acts "
    "insert lettered points, which check_norms.py and count_articles read only after an Arabic number, and because the "
    "act itself cites its points so ('iz člana 1. stav (2) ove naredbe' in point II means point I st. 2); the amending "
    "acts cite them as 'tačka'. Cite them as points: 'čl. 6' here is tačka VI.",
    "Not ingested: Prilog 1 'Standardi i normativi' (82/14 pp. 21–36: the composition of each team, the insured "
    "persons, inhabitants or beds per team and the yearly value of its work in points, by activity, mostly tables), "
    "which 58/18 point I and 1/26 point I each replace by a new Prilog 1 (58/18 pp. 22–37; 1/26 from p. 107 on, in the "
    "scan below); and Prilog 2, the nomenclature of health services that point XVa st. 2 (107/14) names (107/14 pp. 74 "
    "ff. in the FBiH Institute of Public Health's copy), whose parts on primary health care and on public health 1/26 "
    "point VI replaces and supplements.",
    "Amended by the Naredba o izmjenama i dopunama Naredbe … (Službene novine Federacije BiH 107/14, 31. 12. 2014; "
    "Federal Minister of Health, 29 December 2014, broj 01-37-8422/14; in force on the eighth day after publication, "
    "its point V), applied here from its Bosnian text on p. 74 of the issue as posted by the FBiH Institute of Public "
    "Health (" + ZZJZ_107_14 + ", read 2026-12-16; text layer; the Croatian and Serbian texts are on p. 73): it deletes "
    "point X b), point XI st. (1) (st. (2) becomes st. (1)) and point XII, and inserts points XVa and XVb, each under a "
    "subtitle in capitals, stored as the entry's part like the act's other titles. After the deletion point X ends 'a) "
    "normativ medicinskog kadra,' with the comma of 82/14, kept so. XVb st. 2 closes the quoted points with '\"' and "
    "point V follows on the same line ('ovom naredbom.\" V.'); the entry ends 'ovom naredbom.'.",
    "Amended by the Naredba o izmjenama i dopunama Naredbe … (Službene novine Federacije BiH 58/18, 25. 7. 2018, p. "
    "21; Federal Minister of Health, 19 July 2018, broj 01-37-4146-1/18; in force on the eighth day after publication "
    "and applied from 1 January 2019, its point VI), applied here from its Bosnian text. Text: the gazette pages 21–37 "
    "of issue 58/18 posted by the Federal Ministry of Health (" + FMOH_58_18 + ", read 2026-12-16; Bosnian, Croatian "
    "and Serbian texts and the new Prilog 1); the file uip-zzh.com posts as "
    "'5_20251124_1158_naredba-o-standardima-i-normativnima-58-18.pdf' is one page holding only a decision of the Federal "
    "Ministry of Agriculture on the veterinary medicines commission (p. 21). Its point I replaces Prilog 1 (not "
    "ingested), point II inserts point IIIa, point III replaces point IV, point IV deletes point V and point V replaces "
    "point VI.",
    "Amended by the Naredba o izmjenama i dopunama Naredbe … (Službene novine Federacije BiH 1/26, 9. 1. 2026, pp. "
    "106–107; Federal Minister of Health Dr. Nediljko Rimac, 6 January 2026, broj 02-02-7224-1/25), applied here from "
    "its Bosnian text. Text: the gazette pages 106–133 of issue 1/26 posted by JZU Dom zdravlja Tuzla, a public health "
    "centre, on its news page 'Novi standardi i normativi u Federaciji Bosne i Hercegovine' (" + DZT_1_26 + ", uploaded "
    "February 2026, read 2026-12-16): a scan of 28 pages (Canon copier, 24. 2. 2026) with no text layer. They open with "
    "the end of the Serbian text (p. 106, left column), then the whole Bosnian text (p. 106 right column to p. 107), "
    "then the new Prilog 1 and Prilog 2 to p. 133; the Croatian text, printed on pages before p. 106, is not in the "
    "scan. The Bosnian text was transcribed (GAZETTE_1_26 in health_insurance_bylaws.py, MH-411) from renderings of the "
    "scan's two layers: the CCITT masks that hold most of the text, and the JPEG background, which holds the letters "
    "the masks miss (in point VIa 'icinske', 'moć', 'asta', 'centara', 'pro', 'venc'; in XIIIa st. 2 '(Maste', 'razum', "
    "'prvo', 'ekviva', 'VI ste', 'anja,'). Point I replaces Prilog 1 and point VI Prilog 2 in part (not ingested); point "
    "II inserts point IIa, point III replaces point VI, point IV inserts point VIa and point V inserts point XIIIa.",
    "**1/26 is in force but applies only from 1 January 2027**: 'Ova naredba stupa na snagu osmog dana od dana "
    "objavljivanja u \"Službenim novinama Federacije BiH\", a primjenjivaće se od 01.01.2027. godine.' (its point VIII; "
    "published 9. 1. 2026, so in force from 17. 1. 2026). Its point VII: 'Izuzetno od roka utvrđenog tačkom VIII. ove "
    "naredbe, standardi i normativi za djelatnost centara za promociju zdravlja i prevenciju bolesti mogu se primjeniti "
    "i tokom 2026. godine, ukoliko određeni dom zdravlja ispuni propisane uslove i ukoliko je to u skladu sa finansijskim "
    "planovima nadležnog zavoda zdravstvenog osiguranja kantona.' The entries čl. 2a, 6, 6a and 13a hold the wording of "
    "1/26. Until 31 December 2026 point VI applies as 58/18 worded it: '(1) Standard hitne medicinske pomoći, "
    "higijensko-epidemiološke djelatnosti, te djelatnosti epidemiologije, higijene i socijalne medicine, organizacije i "
    "ekonomike zdravstva utvrđuje se brojem stanovnika po jednom radnom timu, po specijalnosti, s tim da se dio "
    "sredstava finansira iz obaveznog zdravstvenog osiguranja, a dio iz budžeta osnivača. (2) Učešće sredstava "
    "zdravstvenog osiguranja u finansiranju ovih djelatnosti iznosi 90%.', and points IIa, VIa and XIIIa do not yet "
    "apply.",
    "Kept as printed in 1/26: 'obezbjedi' and 'obezbjediti' (IIa st. 2 and 3), 'definisaće', 'angažovaće'; XIIIa st. 2 "
    "'što podrazumijeva da je prvom ciklusu VSS ekvivalentan VŠ VI stepen obrazovanja' (no 'u'; the Serbian text of p. "
    "106 reads 'да је у првом циклусу'); 'mogu se primjeniti' (point VII); the heading 'VIa' has no full stop. IIa st. 4 "
    "ends 'poslovanje zavoda\".\"' on the page: the quotation marks closing the inserted point are dropped, as for the "
    "other amendments, and the entry ends 'poslovanje zavoda.'.",
    NAREDBA_TOC,
]


def fund(path: str) -> str:
    """A file under the Fund's uploads folder, its Cyrillic name percent-encoded as urllib needs."""
    return FUND + urllib.parse.quote(path, safe="/")


def transcribed(act: dict, offline: bool) -> list[str]:
    """The act's lines from its hand transcription in scripts/corpus/transcribed/ (MH-416; format in the file's header),
    for a PDF whose Cyrillic is drawn as outlines or traced from a scan. The PDF is still downloaded to raw/; where it
    has a text layer for digits, Latin letters and punctuation (act["regions"]), the transcription is checked against
    it (check_transcription.py) and the build stops on any difference."""
    lb.source(act, offline)
    path = HERE / "transcribed" / act["transcription"]
    raw = lb.folder(act) / "raw" / "source.pdf"
    notes = act["notes"]
    problems = []
    if act.get("regions"):
        problems += check_transcription.check(path, raw, act["regions"], act.get("drawn", ""))
    checked = []   # notes on the outline cross-checks (MH-455)
    if act.get("outline"):
        found, note = outline_cross_check(path, raw.read_bytes(), act["outline"], act["start"], act["end"],
                                          act["gazette"].split(",")[0].split()[-1])
        problems += found
        checked.append(note)
    for amendment in act.get("amendments", []):   # an amending act transcribed the same way
        if amendment.get("regions"):
            pdf = lb.folder(act) / "raw" / amendment["file"]
            if not offline:
                pdf.write_bytes(lb.fetch(amendment["url"]))
            problems += check_transcription.check(HERE / "transcribed" / amendment["transcription_file"], pdf,
                                                  amendment["regions"])
            if amendment.get("outline"):
                found, note = outline_cross_check(HERE / "transcribed" / amendment["transcription_file"],
                                                  pdf.read_bytes(), amendment["outline"], amendment["start"],
                                                  amendment["end"], amendment["act"])
                problems += found
                checked.append(note)
    if problems:
        raise SystemExit("\n".join(problems))
    lines, uncertain, page = [], [], ""
    for line in path.read_text(encoding="utf8").split("\n"):
        if not line.strip() or line.startswith("#"):
            continue
        if line.startswith("=== str. "):
            page = line.split()[2]
            continue
        for m in re.finditer(r"\[\[(.*?)\]\]", line):
            uncertain.append(f"p. {page}: '{m.group(1)}' in '…{line[max(0, m.start() - 40):m.start()]}[[{m.group(1)}]]…'")
        line = re.sub(r"\[\[(.*?)\]\]", r"\1", line)
        if line.startswith("+CONT+ "):
            lines[-1] += " " + line[len("+CONT+ "):]
        else:
            lines.append(line)
    notes.append(act["transcription_note"] + f" (scripts/corpus/transcribed/{act['transcription']}, one line per paragraph, "
                 "list item or title)." + (" The digits, Latin letters and punctuation of the transcription agree, "
                                           "character by character, with the PDF's text layer (check_transcription.py, "
                                           "run on every build)" + ("; the Cyrillic letters are checked against a "
                                                                    "machine reading of the outlines (below)."
                                                                    if act.get("outline") else
                                                                    "; the Cyrillic letters were read by hand and are "
                                                                    "not machine-checked.") if act.get("regions") else
                                           " The PDF has no text layer: every word of the transcription, digits and "
                                           "punctuation included, is checked against a machine reading of the traced "
                                           "glyphs (below)." if act.get("outline") else
                                           " Nothing of it is machine-checked: the PDF has no text."))
    notes += checked
    if uncertain:
        notes.append("Readings the rendering leaves uncertain (each the only reading that fits the sentence): "
                     + "; ".join(uncertain) + ".")
    return lines


def outline_cross_check(path: Path, raw: bytes, cfg: dict, start: str, end: str, issue: str) -> tuple[list[str], str]:
    """(problems, note): the hand transcription at path against a machine reading of the PDF's outlined glyphs
    (outline_text.py with the glyph table cfg["table"], made for this file, MH-455), word by word from the enacting
    sentence to the 'Број: …' line (check_transcription.cross_check). cfg: "table", "pages" (first, last; from 1),
    "skip_top" / "skip_below" ({page: y}: the running header, other acts and forms on the act's pages; JSON keys are
    strings), "accepted" ([machine words, transcription words, reason]: artefacts of the reader), "made" (how the table
    was made, for the note; default: from the table of 49/23, MH-455)."""
    import outline_text
    table = HERE / "outline_glyphs" / cfg["table"]
    first, last = cfg["pages"]
    pages = {int(k): float(v) for k, v in cfg.get("skip_top", {}).items()}
    below = {int(k): float(v) for k, v in cfg.get("skip_below", {}).items()}
    machine = outline_text.checked_lines(raw, table, range(first, last + 1), pages, None, below)
    words = check_transcription.act_words(machine, start, end)
    unknown = [w for w in words if outline_text.UNKNOWN in w]
    if unknown:
        return [f"{issue}: shapes missing from {table.name}: {unknown[:5]}"], ""
    problems, count = check_transcription.cross_check(path, machine, start, end, cfg.get("accepted", []))
    accepted = cfg.get("accepted", [])
    note = (f"{issue}: the transcription ({path.name}) is checked on every build, word by word from the enacting "
            f"sentence to the line '{end}', against a machine reading of the PDF's outlined glyphs "
            f"(scripts/corpus/outline_text.py with the glyph table scripts/corpus/outline_glyphs/{cfg['table']}, "
            + cfg.get("made", "made for this file from the table of 49/23, its missing shapes labelled from drawings, "
                              "MH-455") + f"): the {count} "
            f"words agree" + (" except " + "; ".join(f"'{m}' read for '{t}' ({why})" for m, t, why in accepted)
                              if accepted else "") + ". "
            + cfg.get("note", ""))
    return problems, note.strip()


def transcription(name: str) -> str:
    """The text of a transcription in scripts/corpus/transcribed/, comment and page lines left out, for an amending act
    (labour_bylaws.apply_amendments looks each inserted text up in it)."""
    lines = [line.removeprefix("+CONT+ ") for line in (HERE / "transcribed" / name).read_text(encoding="utf8").split("\n")
             if line.strip() and not line.startswith("#") and not line.startswith("=== str. ")]
    return "\n".join(re.sub(r"\[\[(.*?)\]\]", r"\1", line) for line in lines)


def rs_act(slug: str, title: str, gazette: str, law: str, path: str, start: str, end: str, notes: list[str],
           **extra) -> dict:
    act = {"jurisdiction": "rs", "slug": slug, "title": title, "gazette": gazette, "law": law, "url": fund(path),
           "start": start, "end": end, "notes": notes[:1] + [RS_SOURCE] + notes[1:]}
    act.update(extra)
    return act


# Službeni glasnik Republike Srpske 49/23, the whole issue as the Fund's old site posted it (files/dokumenti/), a
# 'Microsoft: Print To PDF' copy whose Cyrillic letters are vector outlines (MH-447): read by outline_text.py.
REHAB_49_23_URL = ("https://web.archive.org/web/20240513221433id_/https://www.zdravstvo-srpske.org/files/dokumenti/"
                   "2023-049_Pravilnik-med-reh.pdf")
REHAB_49_23_DRAFT = ("https://web.archive.org/web/20230505233112id_/https://www.zdravstvo-srpske.org/files/dokumenti/"
                     "Pravilnik-o-uslov-i-postup-za-obezbjedj-med-rehabilitacije.pdf")
REHAB_49_23_TABLE = HERE / "outline_glyphs" / "rs-pravilnik-o-medicinskoj-rehabilitaciji-49-23.json"
REHAB_49_23_START = "На основу члана 43. став 7. и члана 101. тачка 3) Закона о обавезном здравственом осигурању"


def rehab_49_23_lines(raw: bytes) -> list[str]:
    """Pages 1-5 of issue 49/23, read glyph by glyph; on page 5 the list of Прилог 1 begins across both columns under
    the signature (y < 350), so the reading stops there (the annexes run on to page 15: rehabilitation_annexes_49_23,
    MH-473). The act's text (from its enacting sentence) must hold no glyph the table does not know."""
    import outline_text
    report: list[str] = []
    lines = outline_text.checked_lines(raw, REHAB_49_23_TABLE, range(1, 6), None, report, {5: 350.0})
    for r in report:
        print(f"  outline_text: {r}", file=sys.stderr)
    lines = [" ".join(line.split()) for line in lines]
    start = next(i for i, line in enumerate(lines) if line.startswith(REHAB_49_23_START))
    unknown = [line for line in lines[start:] if outline_text.UNKNOWN in line]
    if unknown:
        raise SystemExit(f"49/23: shapes missing from {REHAB_49_23_TABLE.name}: {unknown[:3]}")
    return lines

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
            "Прилог 1, the List of medical devices financed from compulsory health insurance (Листа медицинских "
            "средстава која се финансирају из средстава обавезног здравственог осигурања, čl. 6 st. 1), is the entry "
            "'Prilog 1' after the articles, in the version that 28/26 čl. 1 puts in place of the List of 14/25 "
            "('замјењује се новим Прилогом 1 … и чини саставни дио овог правилника'; 28/26 pp. 93–128, MH-456). The "
            "List of 14/25 was not read: under 28/26 čl. 8 it still governs requests on orders issued before 28/26 "
            "entered into force (11. 4. 2026). The other annexes (Прилог 2, the price list; Прилог 3 and 4, the order "
            "form and the declaration of a medical device) are not ingested.",
            "The Исправка (Službeni glasnik Republike Srpske 20/25, 6. 3. 2025, p. 46; posted by the Fund) republishes "
            "Прилог 3 (the order form) only, so it changes nothing ingested.",
            "Amended by the Правилник о измјенама Правилника о условима и поступку за обезбјеђивање медицинских средстава "
            "(Službeni glasnik Republike Srpske 28/26, 3. 4. 2026, pp. 92 ff.; posted by the Fund; in force on the eighth "
            "day after publication, its čl. 9): its čl. 1, 2 (first sentence) and 3 replace Прилог 1–3; the new Прилог 1 "
            "is the entry 'Prilog 1', Прилог 2 and 3 are not ingested; the rest is applied here. Its čl. 6 inserts the new tač. 4 of čl. 49 st. 2 as quoted, "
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
        annex=lambda act: medical_devices_list(act, "28-26.pdf"),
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
            "Прилог 1, the List of diseases, conditions and consequences of injury for which medical rehabilitation is "
            "provided (Листа болести, стања и посљедица повреда за које се обезбјеђује медицинска рехабилитација, čl. 4 "
            "st. 1), and Прилог 2, the proposal form (čl. 7 st. 1), are the entries 'Prilog 1' and 'Prilog 2' after the "
            "articles, in the version 53/26 puts in place of those of 69/24 (its čl. 1: 'Прилог 1 – Листа болести, стања "
            "и посљедица повреда за које се обезбјеђује медицинска рехабилитација замјењује се новим Прилогом 1 … и чини "
            "саставни дио овог правилника'; its čl. 2: 'Прилог 2. замјењује се новим Прилогом 2. и чини саставни дио "
            "овог правилника'; 53/26 pp. 24–36, MH-467). The annexes as first published (69/24 pp. 9–17) follow as the "
            "entries 'Prilog 1 (69/24)' and 'Prilog 2 (69/24)': they are the version in force from 14. 8. 2024 until "
            "53/26 took effect (20. 6. 2026), the one a citation of the rulebook by 'број 69/24' alone may name (čl. 16a, "
            "BIH-0156), and the one under which requests on proposals issued before 53/26 took effect were filed. 53/26 "
            "has no transitional rule of its own for the annexes. An entry whose name carries '(69/24)' is the "
            "first-published annex; the bare names are the annexes in force.",
            "Amended by the Правилник о измјенама и допунама Правилника о условима и поступку за обезбјеђивање "
            "медицинске рехабилитације (Službeni glasnik Republike Srpske 53/26, 12. 6. 2026, pp. 24 ff.; posted by the "
            "Fund; in force on the eighth day after publication, its čl. 6), applied here; its čl. 1 and 2 replace Прилог "
            "1 and 2 (the entries 'Prilog 1' and 'Prilog 2'; the first-published ones are kept as 'Prilog 1 (69/24)' and "
            "'Prilog 2 (69/24)'). The new čl. 16a quotes the gazette title with the marks "
            "'(̔Службени гласник Републике Српске’' in the text layer; written with the quotation marks the rest of the "
            "act uses.",
            RS_LIST.format("53/26 as the only amending act"),
        ],
        corrections=[("11/04- 505-100/24", "11/04-505-100/24", NUMBER)],
        amendments=[{"act": "53/26", "file": "53-26.pdf",
                     "url": fund("2026/06/Правилник-о-измјенама-и-допунама-Правилника-о-условима-и-поступку-за-"
                                 "обезбјеђивање-медицинске-рехабилитације-1.pdf"),
                     "start": "На основу члана 43. став 7. и члана 101. тачка 3)", "end": "Број: 02/002-2163-7/26"}],
        annex=lambda act: rehabilitation_annexes(act),
    ),
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinske-rehabilitacije-49-23",
        "title": "Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације",
        "gazette": "Službeni glasnik Republike Srpske 49/23",
        "published": {"issue": "49/23", "date": "2023-06-05",
                      "source": "table of contents of Službeni glasnik Republike Srpske 49/23 on online.slglasnik.org "
                                "(gazette_toc.py, MH-447: '049/2023 [05. јун 2023.]'); the pages' running header says "
                                "'5.6.2023.'"},
        "law": "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 43 st. 7",
        "url": REHAB_49_23_URL,
        "start": REHAB_49_23_START,
        "end": "Број: 02/002-1883-4/23",
        "reader": rehab_49_23_lines,
        "annex": lambda act: rehabilitation_annexes_49_23(act),
        "consolidated": True,
        "corrections": [("стручномедицинских", "стручно-медицинских",
                         "a compound hyphenated at a line end, which outline_text.py joins as a broken word; the act "
                         "writes it with the hyphen elsewhere"),
                        ("и/ или", "и/или", "a line break after the slash, which outline_text.py joins with a space")],
        "validity": {
            "in_force": {"date": "2023-06-13", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 21",
                         "words": "Овај правилник ступа на снагу осмог дана од дана објављивања у “Службеном гласнику "
                                  "Републике Српске”."},
            "applies_from": {"date": "2023-06-13", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 21",
                             "words": "Овај правилник ступа на снагу"},
            "ends": {"date": "2024-08-14", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 19",
                     "words": "Овај правилник ступа на снагу осмог дана од дана објављивања",
                     "repealed_by": {
                         "act": "rs/pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinske-rehabilitacije",
                         "article": "čl. 18",
                         "words": "Ступањем на снагу овог правилника престаје да важи Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације (“Службени гласник Републике Српске”, број 49/23).",
                         "published": {"issue": "69/24", "date": "2024-08-06",
                                       "source": "table of contents of Službeni glasnik Republike Srpske 69/24 on "
                                                 "online.slglasnik.org (gazette_toc.py, MH-447: '069/2024 [06. август "
                                                 "2024.]')"}}},
            "note": "The rulebook of the same title 69/24 repealed this one on its own entry into force (its čl. 18), the "
                    "eighth day after 6. 8. 2024 (its čl. 19): 14. 8. 2024 is the first day this rulebook no longer "
                    "applies. 69/24 keeps it for two kinds of case after that day (a carry-over, not a later end): čl. 16, "
                    "requests filed with the Fund on proposals issued before 69/24 entered into force are decided under "
                    "49/23; čl. 17, an insured person who began rehabilitation before that day finishes it under 49/23. "
                    "53/26 (čl. 5) inserted in 69/24 a čl. 16a on the same proposals, naming 69/24's procedure "
                    "(BIH-0156).",
            "issue": "MH-447",
        },
        "notes": [
            "Bylaw of the Management Board of the Health Insurance Fund of RS, with the consent of the Minister of Health "
            "and Social Protection (broj 11/04-505-59/23, 17 March 2023), under " + LAW_RS + " čl. 43 st. 7 and čl. 101 "
            "tač. 3 (conditions and procedure for providing medical rehabilitation), adopted at its eighth regular "
            "session on 27 March 2023; in force on the eighth day after publication (čl. 21). Službeni glasnik Republike "
            "Srpske 49/23 (5. 6. 2023), pp. 4 ff. It repealed the Правилник о условима и начину остваривања права на "
            "продужену медицинску рехабилитацију (17/18, 121/18, 12/19, 106/20, 126/20, 9/21; čl. 20) and keeps that "
            "rulebook for requests on proposals issued before it entered into force (čl. 18) and for rehabilitation "
            "begun before then (čl. 19).",
            "**Repealed**: by the rulebook of the same title, 69/24 (corpus/rs/pravilnik-o-uslovima-i-postupku-za-"
            "obezbjedjivanje-medicinske-rehabilitacije, its čl. 18), from 14. 8. 2024. It still governs the requests "
            "69/24 čl. 16 sends to it (filed on proposals issued before 69/24 entered into force) and rehabilitation "
            "begun before that day (69/24 čl. 17): see `validity`. Ingested for BIH-0156 (MH-447).",
            "Text: the Fund's current site no longer posts this rulebook (its page 'Propisi → Pravilnici', " + FUND_LIST +
            ", read through the WordPress API on 2026-12-17, lists 69/24 and 53/26; its media library holds no copy). "
            "The Fund's former site posted issue 49/23 as files/dokumenti/2023-049_Pravilnik-med-reh.pdf; it is read "
            "from the Wayback Machine capture of 13 May 2024 (source_urls; SHA-256 95642fba…). The PDF is the whole issue "
            "(15 pages; the act is on gazette pp. 4–8, the PDF's pages 1–5) printed by the Fund with 'Microsoft: Print To "
            "PDF' (13 June 2023): Latin letters, digits, punctuation and word spaces are text, every Cyrillic letter is a "
            "vector outline.",
            "Read glyph by glyph by scripts/corpus/outline_text.py with the table scripts/corpus/outline_glyphs/"
            "rs-pravilnik-o-medicinskoj-rehabilitaciji-49-23.json: the issue is set in the same font as 71/23, so the "
            "shapes of the 71/23 table (MH-414) are taken over, and the 11 shapes of the act's pages it lacks (the title "
            "letters, the large 'Ђ' and 'Х', the bold 'И' of the signature) were labelled from renderings. On the PDF's "
            "page 5 the list of Прилог 1 starts across both columns under the signature; the act's reading stops there "
            "(below y = 350). "
            "Checks: every Cyrillic word of the act occurs elsewhere in corpus/ or in the Fund's draft of March 2023 "
            "(" + REHAB_49_23_DRAFT + ", a PDF with a text layer, 'ПРИЈЕДЛОГ'); compared word by word with that draft, "
            "the 258 differences are the changes between draft and adopted text (punctuation of the lists, 'Када' → "
            "'Уколико', 'проведене' → 'спроведене', 'рјешење' → 'рјешења' and the like, each recurring consistently and "
            "found in 69/24 too; 'дјечја' checked on a rendering); no reading error was found. The text is not "
            "machine-checked against a text layer. Word spaces follow the geometry where the text layer disagrees "
            "(outline_text.py reports each): a space the text layer puts inside 'здравственој' (čl. 6 st. 3, glyphs "
            "0.12 pt apart) is dropped, and the space it lacks in 'регистровано у' (čl. 8 st. 9, a gap of 4.08 pt) "
            "is added.",
            "Прилог 1, the List of diseases, conditions and consequences of injury for which medical rehabilitation is "
            "provided (Листа болести, стања и посљедица повреда за које се обезбјеђује медицинска рехабилитација, čl. 4 "
            "st. 1), and Прилог 2, the proposal form (čl. 7 st. 1), are the entries 'Prilog 1' and 'Prilog 2' after the "
            "articles (MH-473). They are complete in the Fund's copy: Прилог 1 runs from under the signature on the PDF's "
            "page 5 to page 15 (gazette pp. 8–18), Прилог 2 is on page 15 (gazette p. 18), before the next act of the "
            "issue. As in the act, their ICD codes, Latin names, digits and punctuation are text and every Cyrillic letter "
            "is an outline; they are read glyph by glyph by scripts/corpus/rs_rehabilitation_annexes_49_23.py (below).",
            "Amendments: the act lists of Službeni glasnik Republike Srpske 2023–2024 (gazette_toc.py --gazette rs --match "
            "'MEDICINSKE REHABILITAC', read 2026-12-17, MH-447; 229 issues; 2024/074 and 104, after 69/24, list no act "
            "and were not conclusive) list 49/23 and 69/24 and no act amending 49/23. The act list names "
            "the Влада Републике Српске as the issuing body; the act's preamble and signature name the Fund's "
            "Management Board.",
        ],
    },
    rs_act(
        "uputstvo-o-sadrzaju-medicinske-i-finansijske-dokumentacije-za-povrat-isplacene-naknade-plate-i-novcane-naknade",
        "Упутство о садржају медицинске и финансијске документације за поврат исплаћене накнаде плате и новчане накнаде",
        "Službeni glasnik Republike Srpske 15/26, 82/26", "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 87 st. 6",
        "2026/03/Упутство-о-садржају-медицинске-и-финансијске-документације-за-поврат-исплаћене-накнаде-плате-и-новчане-"
        "накнаде.pdf",
        "На основу члана 87. став 6. и члана 102. тачка 2) Закона о обавезном здравственом осигурању",
        "Број: 01/004-751/26",
        [
            "Bylaw of the acting director of the Health Insurance Fund of RS under " + LAW_RS + " čl. 87 st. 6 and čl. "
            "102 tač. 2 (the medical and financial documents an employer files to recover the wage compensation paid "
            "for temporary inability to work longer than 30 days, and a self-employed insured person files for the "
            "compensation), 4 February 2026; in force on 2 March 2026 (its point 16). Službeni glasnik Republike Srpske "
            "15/26 (23. 2. 2026), from p. 32. It repealed the instruction of the same title, 113/23 and 36/24 (point 15).",
            "The instruction is divided into numbered points (тачка 1.–16.), not articles; each point is stored as the "
            "entry 'čl. N', N being the point's number (the corpus format has no entry for a point of an act). Cite "
            "them as points: 'čl. 6' here is тачка 6.",
            "The forms (Прилог 1–6: Образац Реф – 01, 02, 03, 03а, 04 and the medical forms of point 14) printed after "
            "the signature are not ingested.",
            "Amended by the Упутство о измјенама Упутства … (Službeni glasnik Republike Srpske 82/26, 2. 9. 2026, p. "
            "58; posted by the Fund; acting director, 30 July 2026, broj 01/004-751-1/26; in force on the eighth day after publication, its point "
            "4): its points 1–3 replace Прилог 3 (point 6 subpoint 1), Прилог 5 (point 9) and Прилог 6 (point 14) by "
            "new annexes, which are not ingested; no ingested word changes.",
            RS_LIST.format("82/26 as the only amending act").replace("MH-124;", "MH-124, again MH-395;"),
        ],
        append_to_previous=["2026. године, доноси", "Фонд), на Обрасцу Реф – 01"],
        points_as_articles="Члан",
    ),
    rs_act(
        "pravilnik-o-osnovama-standarda-i-normativa-zdravstvene-zastite-iz-obaveznog-zdravstvenog-osiguranja",
        "Правилник о основама стандарда и норматива здравствене заштите из обавезног здравственог осигурања",
        "Službeni glasnik Republike Srpske 48/24", "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 45 st. 5",
        "2026/11/Pravilnik_o_osnovama_standarda_i_normativa_zdravstvene_zastite_iz_obaveznog_zdravstvenog_osiguranja.pdf",
        "На основу члана 45. став 5. Закона о обавезном здравственом осигурању", "Број: 11/06-020-30/23",
        [
            "Bylaw of the RS Minister of Health and Social Protection under " + LAW_RS + " čl. 45 st. 5 (the bases of "
            "the standards and norms of health care from compulsory health insurance) and the Zakon o republičkoj "
            "upravi čl. 76 st. 2, 30 May 2024; in force on the eighth day after publication (čl. 42). Službeni glasnik "
            "Republike Srpske 48/24 (6. 6. 2024), from p. 6. It repealed the rulebook of the same title, 18/11, 83/11, 76/12 and 14/14 (čl. 41).",
            "The annexes (Прилог 1–20: the tables of standards and norms by level of care and activity, to which the "
            "articles refer) are not ingested.",
            RS_LIST.format("no amending act").replace("MH-124;", "MH-124, again MH-395;"),
        ],
        append_to_previous=["2024. године, доноси"],
        corrections=[("за хирургију специјалистичкоконсултативне", "за хирургију специјалистичко-консултативне",
                      "a compound hyphenated at a line end, which the text layer joins without its hyphen; the act "
                      "writes 'специјалистичко-консултативн…' everywhere else")],
    ),
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-postupku-stavljanja-promjeni-statusa-ili-brisanju-lijekova-sa-liste-lijekova-i-programa-"
                "lijekova",
        "title": "Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма "
                 "лијекова",
        "gazette": "Službeni glasnik Republike Srpske 44/23, 98/26",
        "law": "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 39 st. 4",
        "url": fund("2025/12/2023-044_Pravilnik-lijekovi_liste.pdf"),
        "read": transcribed,
        "transcription": "rs-pravilnik-o-postupku-stavljanja-promjeni-statusa-ili-brisanju-lijekova-sa-liste-lijekova-i-"
                         "programa-lijekova-44-23.txt",
        # pages 39-42 of the issue (PDF pages 0-3), left column then right column; the act starts below the end of
        # the act before it (p. 39) and ends above the form Прилог 1 (p. 42); the running header (y 765) is left out
        "regions": ["0:0,0,303,430", "0:303,0,595,430", "1:0,0,303,760", "1:303,0,595,760", "2:0,0,303,760",
                    "2:303,0,595,760", "3:0,125,303,760", "3:303,160,595,760"],
        # MH-455: the outlines read glyph by glyph (PDF pages 1-4 counted from 1): below the act before it on page 1,
        # above the form Прилог 1 on page 4
        "outline": {"table": "rs-pravilnik-o-listama-lijekova-44-23.json", "pages": [1, 4], "skip_top": {"1": 430},
                    "skip_below": {"4": 160},
                    "accepted": [],
                    "note": "The comparison found no letter read differently: the hand transcription was left unchanged (MH-455)."},
        "transcription_note": "The Fund's PDF (pages 39–43 of the issue) was printed with 'Microsoft: Print To PDF': "
                              "the Cyrillic letters are drawn as vector outlines and are not text, so no text "
                              "extractor reads them (corpus/sources/rs.md, MH-395). The text was transcribed by hand from "
                              "renderings of the pages (scripts/corpus/render_outlines.py --text, which draws the "
                              "outlines and the glyphs of the text layer, MH-416)",
        "start": "На основу члана 39. став 4. и члана 101. тачка 3) Закона о обавезном здравственом осигурању",
        "end": "Број: 02/002-1883-5/23",
        "amendments": [{"act": "98/26", "file": "98-26.pdf",
                        "url": fund("2026/10/Pravilnik-o-izmjeni-Pravilnika-o-postupku-stavljanja-promjeni-statusa-"
                                    "ili-brisanju-lijekova-sa-liste-lijekova-i-programa.pdf"),
                        "start": "На основу члана 39. став 4. и члана 101. тачка 3) Закона о обавезном здравственом "
                                 "осигурању",
                        "end": "Број: 02/002-4828-2/26"}],
        "notes": [
            "Bylaw of the Management Board of the Health Insurance Fund of RS, with the consent of the Minister of Health "
            "and Social Protection, under " + LAW_RS + " čl. 39 st. 4 (the procedure for putting medicines on the lists "
            "of medicines and the Programme of medicines, changing their status or deleting them) and čl. 101 tač. 3, "
            "27 March 2023 (broj 02/002-1883-5/23); in force on the eighth day after publication (čl. 22). Službeni "
            "glasnik Republike Srpske 44/23 (16. 5. 2023), pp. 39–42. It repealed the Правилник о условима и поступку "
            "за стављање лијекова на листе лијекова Фонда здравственог осигурања Републике Српске и на Посебан програм "
            "лијекова који се примјењују у ограничено доступним количинама (87/22; čl. 21).",
            "Text: the gazette pages as posted by the Health Insurance Fund of RS (Fond zdravstvenog osiguranja "
            "Republike Srpske) on its page 'Propisi → Pravilnici' (" + FUND_LIST + ", read through the site's WordPress "
            "API on 2026-12-16). No other copy was found: the Fund's old folder holds only the March 2023 draft "
            "(corpus/sources/rs.md, MH-395), and the National Assembly and the Government do not publish the Fund's "
            "rulebooks.",
            "Not ingested: the form Прилог 1 (ПРИЈЕДЛОГ ЗА СТАВЉАЊЕ ЛИЈЕКА НА ЛИСТУ ЛИЈЕКОВА ИЛИ ПРОГРАМ ЛИЈЕКОВА, pp. "
            "42–43), which čl. 4 st. 1 names; 98/26 prints a new one after its čl. 2 (pp. 18–19, also not ingested).",
            "Amended by the Правилник о измјени Правилника о поступку стављања, промјени статуса или брисању лијекова са "
            "листе лијекова и програма лијекова (Službeni glasnik Republike Srpske 98/26, 20. 10. 2026, p. 18; the "
            "Fund's Management Board, 29 September 2026, broj 02/002-4828-2/26; in force on the eighth day after "
            "publication, its čl. 2), applied here from the Fund's copy (text layer): its čl. 1 replaces čl. 4 (new st. "
            "3 on a new medicine of exceptional importance put on the lists on a reasoned proposal of the Fund's expert "
            "commissions, st. 9 extends the price steps to biosimilar medicines, new st. 10 on proof of the control of "
            "the first batch; the old st. 3–8 become st. 4–9 and the old st. 9–11 become st. 11–13). Read with the law "
            "as amended by 67/26.",
            RS_LIST.format("98/26 as the only amending act"),
            "Kept as printed: čl. 1 'прописује се поступак за стављање, промјену статуса или брисању лијекова' (the "
            "last noun in another case); čl. 3 st. 1 'ревизију листи лијекова'; čl. 11 st. 2 and čl. 19 st. 1 "
            "'прописима којим'; čl. 16 st. 4 'овога члана'; 'Сагласност' capitalised in the enacting sentence; čl. 4 st. "
            "1 'у Прилогу 1. овог правилника' as 98/26 words it (44/23 had 'у Прилогу 1').",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-postupku-utvrdjivanja-svojstva-osiguranog-lica-vodjenju-podataka-u-maticnoj-evidenciji-i-"
                "izgledu-sadrzaju-i-postupku-izdavanja-i-upotrebe-elektronske-zdravstvene-kartice",
        "title": "Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и "
                 "изгледу, садржају и поступку издавања и употребе електронске здравствене картице",
        "gazette": "Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25",
        "law": "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 26 st. 5",
        "url": fund("2025/12/Pravilnik-utvrdjivanje-svojstva-osig-lica.pdf"),
        "read": transcribed,
        "transcription": "rs-pravilnik-o-postupku-utvrdjivanja-svojstva-osiguranog-lica-48-23.txt",
        # pages 20-26 of the issue (PDF pages 0-6; the gazette page is printed scaled on a Letter page, so the columns
        # meet at x 300 on odd pages and 309 on even ones), left column then right column; the act starts below the
        # signature of the decision before it (p. 20) and ends above the form Прилог 1 (p. 26); header at y 720
        "regions": ["0:309,50,560,264", "1:60,50,300,715", "1:300,50,560,715", "2:60,50,309,715", "2:309,50,560,715",
                    "3:60,50,300,715", "3:300,50,560,715", "4:60,50,309,715", "4:309,50,560,715", "5:60,50,300,715",
                    "5:300,50,560,715", "6:60,440,309,715", "6:309,450,560,715"],
        "drawn": "·",
        # MH-455: the outlines read glyph by glyph (PDF pages 1-7 counted from 1; the running header above y 715, the
        # forms below y 440 on page 7); the raised dot of čl. 25 st. 2 is a shape of the table ('·')
        "outline": {"table": "rs-pravilnik-o-svojstvu-osiguranog-lica-48-23.json", "pages": [1, 7],
                    "skip_top": {str(p): 715 for p in range(1, 8)}, "skip_below": {"7": 440},
                    "accepted": [["“ebeba”", "“e-beba”", "'“e-' ends a printed line in čl. 8 st. 3 and the reader joins it "
                                  "to 'beba”' as a hyphenated word; the hyphen is in the text layer, and the "
                                  "transcription keeps it as the name 'e-beba' (the page cannot tell the two "
                                  "apart, and the Fund's draft of March 2023 does not have the sentence)"]],
                    "note": "The comparison found no letter read differently: the hand transcription was left unchanged (MH-455)."},
        "transcription_note": "The Fund's PDF (pages 20–28 of the issue) was printed with 'Microsoft: Print To PDF': "
                              "the Cyrillic letters are drawn as vector outlines and are not text, so no text "
                              "extractor reads them (corpus/sources/rs.md, MH-395). The text was transcribed by hand from "
                              "renderings of the pages (scripts/corpus/render_outlines.py --text, which draws the "
                              "outlines and the glyphs of the text layer, MH-416). The sign between '85,6 mm' and "
                              "'53,98 mm' in čl. 25 st. 2 is drawn as an outline too (a small raised dot, transcribed "
                              "'·'; the Fund's draft of March 2023 has 'x')",
        "start": "На основу члана 26. став 5. и члана 101. тачка 3) Закона о обавезном здравственом осигурању",
        "end": "Број: 02/002-1883-7/23",
        "amendments": [
            {"act": "72/23", "file": "72-23.pdf",
             "url": fund("2025/12/Pravilnik-izmj-pravilnika-postupak-utvrdjivanja-svojstva-osig-lica.pdf"),
             "transcription_file": "rs-pravilnik-o-izmjenama-pravilnika-o-postupku-utvrdjivanja-svojstva-osiguranog-lica-"
                                   "72-23.txt",
             "transcription": transcription("rs-pravilnik-o-izmjenama-pravilnika-o-postupku-utvrdjivanja-svojstva-"
                                            "osiguranog-lica-72-23.txt"),
             "regions": ["0:40,470,297,760", "0:297,470,570,760"],
             "start": "На основу члана 26. став 5. и члана 101. тачка 3) Закона о обавезном здравственом осигурању",
             "end": "Број: 02/002-3054-8/23",
             # MH-455: the outlines read glyph by glyph (PDF page 1, above the form Прилог 1 that starts at y 470)
             "outline": {"table": "rs-pravilnik-o-izmjenama-pravilnika-o-svojstvu-osiguranog-lica-72-23.json",
                         "pages": [1, 1], "skip_below": {"1": 470},
                         "accepted": [["11/06- 505-63-3/23,", "11/06-505-63-3/23,",
                                       "the number breaks after a hyphen at a line end and the reader joins the next "
                                       "line with a space, as it does for any line not going on in lower case"]],
                         "note": "The comparison found no letter read differently: the hand transcription was left unchanged (MH-455)."}},
            {"act": "11/24", "file": "11-24.pdf", "url": fund("2025/12/broj_011-22-24.pdf")},
            {"act": "52/25", "file": "52-25.pdf",
             "url": fund("2025/12/Pravilnik_o_dopuni_Pravilnika_o_utvrdjivanju_svojstva_osig._lica__i_EZK.pdf"),
             "start": "На основу члана 26. став 5. и члана 101. тачка 3) Закона о обавезном здравственом осигурању",
             "end": "Број: 02/002-2332-6/25"},
            {"act": "102/25", "file": "102-25.pdf",
             "url": fund("2026/03/Pravilnik_o_izmjeni_Pravilnika_o_utvrdjivanju_svojstva_osig_lica_-_Prilog_3.pdf")},
        ],
        "notes": [
            "Bylaw of the Management Board of the Health Insurance Fund of RS, with the consent of the Minister of Health "
            "and Social Protection, under " + LAW_RS + " čl. 26 st. 5 (the procedure for establishing the status of an "
            "insured person, keeping the data of the register (matična evidencija), and the look, content, issue and use "
            "of the electronic health card) and čl. 101 tač. 3, 27 March 2023 (broj 02/002-1883-7/23); in force on the "
            "eighth day after publication (čl. 38). Službeni glasnik Republike Srpske 48/23 (1. 6. 2023), pp. 20–26. It "
            "repealed the Правилник о утврђивању својства осигураног лица, матичној евиденцији, здравственој књижици и "
            "електронској здравственој картици (37/22; čl. 37).",
            "Text: the gazette pages as posted by the Health Insurance Fund of RS (Fond zdravstvenog osiguranja "
            "Republike Srpske) on its page 'Propisi → Pravilnici' (" + FUND_LIST + ", read through the site's WordPress "
            "API on 2026-12-16). No other copy was found: the Fund's old folder holds only the March 2023 draft "
            "(corpus/sources/rs.md, MH-395), and the National Assembly and the Government do not publish the Fund's "
            "rulebooks.",
            "Not ingested: the forms Прилог 1 (application for compulsory health insurance, образац ПР-1, čl. 8 st. 2), "
            "Прилог 2 (request for issuing or replacing the card, čl. 27 st. 1), Прилог 3 (confirmation of receipt of "
            "the card, čl. 27 st. 3) and Прилог 4 (confirmation of health insurance, čl. 29 st. 1), pp. 26–28; 72/23 "
            "replaces all four, 11/24 replaces Прилог 4 again and 102/25 Прилог 3 again (not ingested either).",
            "Amended by the Правилник о измјенама Правилника о поступку утврђивања својства осигураног лица, вођењу "
            "података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене "
            "картице (Službeni glasnik Republike Srpske 72/23, 15. 8. 2023, p. 23; the Fund's Management Board, 13 July "
            "2023, broj 02/002-3054-8/23; in force on the eighth day after publication, its čl. 5), applied here from "
            "its transcription: the Fund's PDF of 72/23 is a 'Print To PDF' file like that of 48/23, transcribed the "
            "same way (scripts/corpus/transcribed/rs-pravilnik-o-izmjenama-pravilnika-o-postupku-utvrdjivanja-"
            "svojstva-osiguranog-lica-72-23.txt; its digits, Latin letters and punctuation checked against the text "
            "layer). Its čl. 2 replaces čl. 25 st. 4 (the card's front shows the holder's name, identification number "
            "and date of birth and the card's identification number; the validity date is gone), its čl. 3 replaces čl. "
            "27 st. 6, and its čl. 1, 3 and 4 replace the forms. The inserted paragraphs close with '”.' on the page; "
            "the quotation mark is dropped.",
            "Amended by the Правилник о измјени Правилника … (Službeni glasnik Republike Srpske 11/24, 2. 2. 2024; the "
            "Fund's Management Board, 27 December 2023, broj 02/002-5243-5/23; Fund's copy, text layer): its čl. 1 only "
            "replaces Прилог 4 (not ingested), so it changes no article.",
            "Amended by the Правилник о допуни Правилника … (Službeni glasnik Republike Srpske 52/25, 20. 6. 2025; the "
            "Fund's Management Board, 29 May 2025, broj 02/002-2332-6/25; Fund's copy, text layer; 'ступа на снагу 1. "
            "јула 2025. године', its čl. 2), applied here: its čl. 1 adds čl. 26 st. 4 (10 KM for a new card replacing "
            "a damaged, stolen or lost one or after a change of personal data).",
            "Amended by the Правилник о измјени Правилника … (Službeni glasnik Republike Srpske 102/25, 20. 11. 2025; the "
            "Fund's Management Board, 3 November 2025, broj 02/002-5750-1/25; Fund's copy, text layer): its čl. 1 only "
            "replaces Прилог 3 (not ingested), so it changes no article.",
            RS_LIST.format("72/23, 11/24, 52/25 and 102/25 as the amending acts"),
            "Kept as printed: čl. 31 st. 2 tač. 1 numbers its sub-items 1.–15., čl. 32 tač. 1 numbers them 1., 2., 3., "
            "5.–11. (no 4.); čl. 2 st. 1 'коме је прописом' but čl. 2 st. 2 'којем се'; čl. 11 'т. од 1) до 17)'; "
            "čl. 31 st. 2 tač. 2 item 3 'прописима којим'; the signature 'Бањалука' (72/23 'Бања Лука'); 'Сагласност' "
            "capitalised in the enacting sentence.",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-postupku-odobravanja-lijecenja-izvan-republike-srpske-i-nacinu-ostvarivanja-zdravstvene-"
                "zastite-u-inostranstvu",
        "title": "Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите "
                 "у иностранству",
        "gazette": "Službeni glasnik Republike Srpske 106/23",
        "law": "Zakon o obaveznom zdravstvenom osiguranju (RS) čl. 57 st. 4",
        "url": fund("2025/12/2023-106_Pravilnik.pdf"),
        "read": transcribed,
        "transcription": "rs-pravilnik-o-postupku-odobravanja-lijecenja-izvan-republike-srpske-106-23.txt",
        # no "regions": the PDF is a scan traced to filled vector paths and has no text layer at all
        # MH-461: the traced glyphs read glyph by glyph (PDF pages 1-5 counted from 1; the running header above y 712;
        # Прилог 1, set across both columns under the act's end, below y 255 on page 5)
        "outline": {"table": "rs-pravilnik-o-lijecenju-izvan-rs-106-23.json", "pages": [1, 5],
                    "skip_top": {str(p): 712 for p in range(1, 6)}, "skip_below": {"5": 255},
                    "made": "labelled for this file alone from drawings of its shapes, digits and punctuation "
                            "included, MH-461",
                    "accepted": [["и/ или", "и/или", "'и/' ends a printed line in čl. 8 st. 1 and the reader joins "
                                                     "the next line with a space, as it does after any sign that is "
                                                     "not a hyphen"],
                                 ["и/ или", "и/или", "the same line break after 'и/' in čl. 10 st. 2"]],
                    "note": "The comparison found no letter, digit or punctuation mark read differently: the hand "
                            "transcription was left unchanged, and the spellings kept as printed (below) are the "
                            "machine's reading too (MH-461)."},
        "transcription_note": "The Fund's PDF (pages 15–31 of the issue) is a scan traced to filled vector paths: it "
                              "has no text layer and no images, so no text extractor reads it (corpus/sources/rs.md, "
                              "MH-395, MH-416). The text was transcribed by hand from renderings of the pages "
                              "(scripts/corpus/render_outlines.py, which skips the white page background; column crops "
                              "at scale 3.5, every column proofread a second time at scale 5; MH-425)",
        "start": "На основу члана 57. став 4. Закона о обавезном здравственом осигурању",
        "end": "Број: 11/06-505-186/23",
        "notes": [
            "Bylaw of the Minister of Health and Social Protection, on a proposal of the Management Board of the Health "
            "Insurance Fund of RS (broj 02/002-4611-4/23, 8 November 2023), under " + LAW_RS + " čl. 57 st. 4 (the "
            "procedure for approving treatment outside the Republic and the manner of exercising health care abroad) and "
            "the Zakon o republičkoj upravi čl. 76 st. 2, 30 November 2023 (broj 11/06-505-186/23); in force on the "
            "eighth day after publication (čl. 29). Službeni glasnik Republike Srpske 106/23 (8. 12. 2023), pp. 15–19. "
            "It repealed the rulebook of the same title, 51/23 (9. 6. 2023; čl. 28), under which procedures begun before "
            "it entered into force are completed (čl. 27).",
            "Text: the gazette pages as posted by the Health Insurance Fund of RS (Fond zdravstvenog osiguranja "
            "Republike Srpske) on its page 'Propisi → Pravilnici' (" + FUND_LIST + ", read through the site's WordPress "
            "API on 2026-12-16). No other copy was found (corpus/sources/rs.md, MH-395, MH-416, MH-425): the Fund's old "
            "folder holds the 2017 amending rulebook (58/17), which shares no sentence with this text, and forms; no "
            "copy of 51/23 was found; the National Assembly and the Government do not publish the Ministry's "
            "rulebooks.",
            "Not ingested: Прилог 1 (ЛИСТА СТАЊА, ОБОЉЕЊА И ПОВРЕДА ЗА КОЈЕ СЕ МОЖЕ ОДОБРИТИ ПРУЖАЊЕ УСЛУГЕ ЛИЈЕЧЕЊА "
            "И/ИЛИ ДИЈАГНОСТИЧКОГ ПОСТУПКА ИЗВАН РЕПУБЛИКЕ СРПСКЕ, the List of čl. 4 st. 1: services by code and name, "
            "pp. 19–29), Прилог 2 (the form ПРИЈЕДЛОГ И ЗАХТЈЕВ ЗА ОДОБРАВАЊЕ ЛИЈЕЧЕЊА / ДИЈАГНОСТИЧКОГ ПОСТУПКА ИЗВАН "
            "РЕПУБЛИКЕ СРПСКЕ of čl. 8 st. 2, pp. 30–31) and Прилог 3 (the form ОЦЈЕНА ЗДРАВСТВЕНОГ СТАЊА ОСИГУРАНОГ "
            "ЛИЦА of čl. 21 st. 2, p. 31).",
            RS_LIST.format("no amending act (only 51/23 and 106/23 under this title; searched again in MH-425 with "
                           "'LIJECENJA IZVAN|ODOBRAVANJA LIJECENJA|ZDRAVSTVENE ZASTITE U INOSTRANSTVU')"),
            "Kept as printed: čl. 6 'прописима којим'; čl. 15 st. 3 'из ст 1. и 2.' (no full stop after 'ст'); čl. 21 "
            "st. 5 'из ст. 1, 3. и 4.'; čl. 23 st. 2 'Иноообразац' (three о; 'Инообразац' everywhere else) and čl. 23 "
            "st. 3 'инообрасцима' in lower case; the chapter title 'ПРЕЛАЗНА И ЗАВРШНЕ ОДРЕДБЕ'; 'Брчко Дистрикта' in "
            "čl. 5; the signature 'Бањалука'.",
            "The trace is not the font of 71/23 and 49/23 that the glyph tables of 44/23, 48/23 and 72/23 come from "
            "(MH-455): on the act's pages, 26 435 fills fall into 280 distinct shapes, none of them in the 49/23 table. "
            "But it repeats each letter as one fixed path, so outline_text.py reads the file with a table labelled for "
            "it alone (MH-461); a page with no text layer takes its word spaces from the gaps between the glyphs "
            "alone.",
        ],
    },
    {
        "jurisdiction": "fbih",
        "slug": "pravilnik-o-nacinu-ostvarivanja-prava-iz-obaveznog-zdravstvenog-osiguranja",
        "title": "Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja",
        "gazette": "Službene novine Federacije BiH 31/02, 20/19",
        "law": "Zakon o zdravstvenom osiguranju (FBiH) čl. 35 st. 4, čl. 122",
        "url": ZZH + "5_20251121_1129_pravilnik-o-nacinu-ostvarivanja-prava-iz-obveznog-zdr-osiduranja-31-02.pdf",
        "start": "Na osnovu člana 35 stav 4. i člana 122. Zakona o zdravstvenom osiguranju",
        "end": "Broj 01-37-3365/02",
        "decode": yu_font.decode,
        "line_paragraphs": True,   # paragraphs are not numbered; the page's lines are paragraphs once joined
        "amendments": [{"act": "20/19", "file": "20-19.pdf",
                        "url": ZZH + "5_20251121_1130_pravilnik-o-nacinu-ostvarivanja-prava-iz-obveznog-zdr-osiduranja-"
                                     "20-19.pdf",
                        "start": "Na osnovu člana 35. stav (4) Zakona o zdravstvenom osiguranju",
                        "end": "Ministar Doc. dr. Vjekoslav Mandić"}],
        "notes": [
            "Bylaw of the Federal Minister of Health under the Zakon o zdravstvenom osiguranju (FBiH; corpus/fbih/"
            "zakon-o-zdravstvenom-osiguranju) čl. 35 st. 4 and čl. 122 (the manner of exercising rights from "
            "compulsory health insurance: primary, specialist and hospital care, referral outside the canton and at "
            "the cost of the federal solidarity fund, the two-instance procedure), 28 June 2002; in force on the "
            "eighth day after publication (čl. 42). Službene novine Federacije BiH 31/02 (12. 7. 2002).",
            ZZH_SOURCE,
            "The old gazette font draws č, ž, š, ć, đ, Č, Ž, Š on ASCII code points ('~lan', 'Slu`bene', 'za{tite'); "
            "decoded by yu_font.decode (the page has no w or q of its own, which that table would read as nj and lj). "
            "Font check (MH-407, scripts/corpus/yu_fonts.py): the font is 'CC-TimesRoman' (and Bold), a Latin face (i 274, l 274, f 328 per mille, the "
            "widths of Times), so the page shows Latin letters and the decoded text is in the script printed.",
            "Čl. 28 st. 1 names a consent form 'koji je sastavni dio ovog pravilnika'; the posted pages end at the "
            "signature and print no form, so none is ingested.",
            "Kept as published: čl. 41 is headed 'Članak 41.'; 'pravilniika' (čl. 21), 'pavilnika' (čl. 23), "
            "'stučnog' (čl. 20), 'zdrastvene' (čl. 19), 'Osigurno' (čl. 34), 'slučajevim' (čl. 5), 'preveznog' (čl. "
            "20), 'područna ambulantna' (čl. 34), 'u koju je upuće.' (čl. 22, the end of the article).",
            "Amended by the Pravilnik o dopuni Pravilnika o načinu ostvarivanja prava iz obaveznog zdravstvenog "
            "osiguranja (Službene novine Federacije BiH 20/19, 29. 3. 2019, p. 7; Federal Minister of Health, 25 March "
            "2019; in force on the eighth day after publication, its čl. 2), applied here: it inserts čl. 38a "
            "(co-financing of services, medicines and medical devices the institute does not finance). The page "
            "prints it in Serbian (Cyrillic), Bosnian and Croatian; the Bosnian text is taken.",
            "Amendments: the act lists of Službene novine FBiH 2002–2007 (gazette_toc.py --gazette fbih --match "
            "'OSTVARIVANJA PRAVA IZ OBAVEZNOG', read 2026-12-16, MH-395) list only 31/02 itself, and those of 2008–2026 "
            "(read in MH-124, corpus/sources/several.md 'Health insurance bylaws (MH-124)') list 20/19 as the only act "
            "amending it.",
        ],
        "append_to_previous": ["30/97 i 7/02), federalni ministar zdravstva", "Federalni zavod osiguranja i reosiguranja) "
                               "zaključio", "Zakona o zdravstvenom osiguranju.", "Odluka o utvrđivanju prioriteta u "
                               "zdravstvenoj zaštiti), do", "19. ovog pravilniika osigurano."],
        "corrections_all": [("med i - cine", "medicine", "a word hyphenated at a line end and split with spaces"),
                            ("med i cine", "medicine", "the text layer splits the word with spaces"),
                            ("or gan", "organ", "the text layer splits the word with a space"),
                            ("da tum", "datum", "the text layer splits the word with a space")],
        "corrections": [("or - gan", "organ", "a word hyphenated at a line end and split with a space"),
                        ("pe riod", "period", SPLIT), ("stu pa", "stupa", SPLIT)],
    },
    {
        "jurisdiction": "fbih",
        "slug": "odluka-o-utvrdjivanju-osnovnog-paketa-zdravstvenih-prava",
        "title": "Odluka o utvrđivanju osnovnog paketa zdravstvenih prava",
        "gazette": "Službene novine Federacije BiH 21/09",
        "published": {"issue": "21/09", "date": "2009-04-01",
                      "source": "the gazette page's masthead ('Godina XVI – Broj 21 Srijeda, 1. 4. 2009. godine')"},
        "law": "Zakon o zdravstvenom osiguranju (FBiH) čl. 35 st. 2",
        "url": ZZH + "5_20251121_1132_odluka-o-utvrdjivanju-osnovnog-paketa-zdr-prava-21-09.pdf",
        "start": "Na temelju članka 35. stavak 2. Zakona o zdravstvenom osiguranju",
        "end": "Predsjedatelj Doma naroda Parlamenta Federacije BiH",
        "decode": yu_font.decode,
        "drop": [("Godina XVI – Broj 21", "2. preventivno-promotivne programe;")],
        "line_paragraphs": True,
        "list_item": PACKAGE_ITEM,
        "roman_points_as_articles": "Članak",
        "notes": [
            "Decision of the Parliament of the Federation of BiH, on a proposal of the Government of the Federation, "
            "under the Zakon o zdravstvenom osiguranju (FBiH; corpus/fbih/zakon-o-zdravstvenom-osiguranju) čl. 35 st. "
            "2 (the scope of the rights of compulsory health insurance, 'osnovni paket zdravstvenih prava', with the "
            "priority federal programmes and the most complex forms of specialist care); adopted by the Zastupnički dom "
            "on 18 November 2008 and the Dom naroda on 19 March 2009; in force on the day after publication (point "
            "XX). Službene novine Federacije BiH 21/09 (1. 4. 2009), pp. 1–5 (act no. 259).",
            "Text: the gazette pages of Službene novine Federacije BiH 21/09 as posted by the Uprava za inspekcijske "
            "poslove Županije Zapadnohercegovačke (the inspection authority of West Herzegovina Canton) on its page "
            "'Legislativa → Inspektorat zdravstva i veterinarstva' (https://uip-zzh.com/zakoni-detaljno?id=5, read "
            "2026-12-16). The PDF is pp. 1–13 of the issue: the decision's text on pp. 1–5 (text layer) and its "
            "annexes on pp. 6–13 as scanned images with no text layer.",
            "Language: the posted pages hold the Croatian version only, which is taken as the text (an official "
            "language version as published in the gazette). The Bosnian version was read in the retyped copy the "
            "Ministry of Health of Sarajevo Canton posts (https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
            "Odluka%2520o%2520utvrdjivanju%2520Osnovnog%2520paketa%2520slnFBiH21-09.pdf, a Word document of 20 pages, "
            "not a gazette page) and compared point by point (MH-400): the same points I.–XX., paragraphs, list items, "
            "numbers, dates and gazette citations in every point; the differences are of language only (osigurane "
            "osobe / osigurana lica, točka / tačka, stavak / stav, proračun / budžet, povjerenstvo / komisija, naputak / "
            "uputstvo, kirurgija / hirurgija, obitelj / porodica), among them IV st. 2 tač. 3 'ovlaštenog liječnika' "
            "(Bosnian 'nadležnog liječnika'), XII and XIII 'ovlašteni zavod' and 'ovlaštena ministarstva' (Bosnian "
            "'nadležni'), IX st. 3 'Upravno vijeće' (Bosnian 'Upravni odbor'). The Bosnian copy was not used to change "
            "any word; it confirmed each correction of a split word below.",
            "The decision is divided into points (točka I.–XX.), not articles; each point is stored as the entry "
            "'čl. I' … 'čl. XX' (the corpus format has no entry for a point of an act). Cite them as points: 'čl. IX' "
            "here is točka IX. The paragraphs are not numbered; the decision cites them by position ('stavka 1. ove "
            "točke'), and each is one entry of 'paragraphs'; numbered and lettered items ('1.', 'a.', '4.1.', 'a)', "
            "'–') stay in their paragraph (so točka IX st. 2 holds the items '2. Preventivni programi za odrasle' and "
            "'3. Ostali preventivni programi').",
            "The annexes are not ingested: Prilog 1 (Lista ortopedskih i drugih pomagala koji se mogu propisivati u "
            "okviru obveznog zdravstvenog osiguranja, with each aid's duration and the amount the insurance finances, "
            "named in točka III st. 1 podtočka 4 and X tač. 15 as part of the decision) and Prilog 2 (the cost estimate "
            "of the package and the missing funds by canton, točka XV st. 3) are scanned images (OCR out of scope).",
            "The title 'TEMELJNE ODREDBE' over points I.–IV. is not recorded as their 'part': printed right under the "
            "act's title in capitals, the splitter cannot tell it from the title; the later titles are recorded.",
            "The gazette's masthead ('Godina XVI – Broj 21 Srijeda, 1. 4. 2009. godine', 'S A R A J E V O', 'ISSN "
            "1512-7079'), which the text layer puts inside točka IV, is dropped.",
            "The old gazette font draws č, ž, š, ć, đ, Č, Ž, Š on ASCII code points; decoded by yu_font.decode. The "
            "PDF's fonts are CC-TimesRoman (regular, bold) and TimesNewRoman, not the Cyrillic YU font CirTimes "
            "(MH-407): the page is the Latin edition, as a Croatian text must be.",
            "Kept as published: 'i to kako sijedi' (X), '33. radiodijagnostika' with no semicolon (VIII st. 2), "
            "'insuficijencija/ hemodijaliza' (XI, the space as the text layer has it), and XVII st. 2, which names "
            "'Odlukom iz stavka 2. ove točke' within stavak 2 itself (the Odluka o maksimalnim iznosima neposrednog "
            "sudjelovanja … it names; the Bosnian copy reads the same).",
            AMENDMENTS_21_09,
        ],
        "append_to_previous": ["Zakona o zdravstvenom osiguranju, koriste prava", "26. godine starosti;"],
        "corrections": [c if len(c) == 3 else (*c, SPLIT) for c in [
            # Compounds hyphenated at a line end, which the text layer joins without the hyphen; the act writes them
            # with it elsewhere ('stomatološko- protetske', 'preventivno-promotivnih', 'specijalističko-konsultativn…').
            ("stomatološkoprotetsku pomoć i stomatološko- protetske", "stomatološko-protetsku pomoć i "
             "stomatološko-protetske", COMPOUND),
            ("javno-zdravstvenih i preventivnopromotivnih", "javno-zdravstvenih i preventivno-promotivnih", COMPOUND),
            ("ostalih specijalističkokonsultativnih", "ostalih specijalističko-konsultativnih", COMPOUND),
            ("preventiv - no- promotivnih", "preventivno-promotivnih", HYPHEN),
            # Words hyphenated at a line end, which the text layer gives as 'X - Y'.
            ("provo - đenje", "provođenje", HYPHEN), ("federal - nog", "federalnog", HYPHEN),
            ("prioritet - nim najsloženijim", "prioritetnim najsloženijim", HYPHEN),
            ("prio ritet ni najslo - ženiji", "prioritetni najsloženiji", HYPHEN),
            ("zdrav - stve noj zaštiti", "zdravstvenoj zaštiti", HYPHEN),
            ("derma - tologije", "dermatologije", HYPHEN), ("zdrav - stve ne usluge", "zdravstvene usluge", HYPHEN),
            ("kardio - kirurgije", "kardiokirurgije", HYPHEN), ("obitelj - ske", "obiteljske", HYPHEN),
            ("progra - mima zdravstvene", "programima zdravstvene", HYPHEN),
            ("zdrav stve - noj", "zdravstvenoj", HYPHEN), ("nefro - patija", "nefropatija", HYPHEN),
            ("hemodija - liza", "hemodijaliza", HYPHEN), ("veri fi - cirane", "verificirane", HYPHEN),
            ("koordi - nirano", "koordinirano", HYPHEN), ("neo si - gu ranih", "neosiguranih", HYPHEN),
            # Words the text layer splits with spaces.
            ("z dravstvenom", "zdravstvenom"), ("najslože nije oblike zdra vstvene", "najsloženije oblike zdravstvene"),
            ("terito riju", "teritoriju"), ("obavlja nje", "obavljanje"), ("Federa cije", "Federacije"), ("He rcegovine", "Hercegovine"),
            ("nakna du", "naknadu"), ("Herceg ovine,", "Hercegovine,"),
            ("oblic ima iz određe nih", "oblicima iz određenih"), ("te kstu", "tekstu"),
            ("aktiv nosti", "aktivnosti"), ("rehab ilitacija (ako n ije", "rehabilitacija (ako nije"),
            ("zdravstven a zaštita iz o blasti", "zdravstvena zaštita iz oblasti"), ("djela tnosti", "djelatnosti"),
            ("stomato logije", "stomatologije"), ("ustano va", "ustanova"), ("OR L", "ORL"), ("os tvariti", "ostvariti"),
            ("z aštite određenih spe cijalističkih", "zaštite određenih specijalističkih"),
            ("progra mima zdrav - stvene zaštite i priorite tnim najsloženijim oblic ima zdrav stve ne",
             "programima zdravstvene zaštite i prioritetnim najsloženijim oblicima zdravstvene"),
            ("progra ma zdrav stvene", "programa zdravstvene"), ("Federaci ju Bos ne i Herceg ovine i prior itetnih",
                                                                "Federaciju Bosne i Hercegovine i prioritetnih"),
            ("Federacije Bosn e i Hercego vine (\" Službene novine F ede racije",
             "Federacije Bosne i Hercegovine (\"Službene novine Federacije", SPLIT + "; a space after the opening "
             "quotation mark removed"),
            ("djec e", "djece"), ("kongenital ni", "kongenitalni"),
            ("Pr ograma i munizacija pučans tva", "Programa imunizacija pučanstva"),
            ("preve nirali najčešć i", "prevenirali najčešći"), ("Pi lot", "Pilot"), ("ja vno", "javno"),
            ("reosi guranja Federaci je Bosn e i Her cegovine", "reosiguranja Federacije Bosne i Hercegovine"),
            ("povjerensta va", "povjerenstava"),
            ("na jsloženijim oblicima zdravstvene z aštite iz određe nih specijalističkih dje latnosti",
             "najsloženijim oblicima zdravstvene zaštite iz određenih specijalističkih djelatnosti"),
            ("imunizac ija", "imunizacija"), ("go jaznosti (savjetovan je, tera pije", "gojaznosti (savjetovanje, "
                                                                                   "terapije"),
            ("st omatologije", "stomatologije"), ("drugo b anjsko", "drugo banjsko"), ("ne na laze", "ne nalaze"),
            ("te ret", "teret"), ("pr ebivalištem", "prebivalištem"),
            ("ptič ja", "ptičja"), ("hep a ti tis", "hepatitis"), ("men in gi tis", "meningitis"),
            ("p ertusis, poliomijeli tis", "pertusis, poliomijelitis"), ("tet a nus", "tetanus"),
            ("dij abetes", "dijabetes"), ("kron ična", "kronična"), ("mul ti ple", "multiple"),
            ("Prava i z stavk a 1. ove točk e financi raju s e iz sr edstava", "Prava iz stavka 1. ove točke "
             "financiraju se iz sredstava"), ("zadnje g", "zadnjeg"),
            ("zdra vstvene usluge utvrđene osnovnim paketom zdravstvenih prava za neosigurane", "zdravstvene usluge "
             "utvrđene osnovnim paketom zdravstvenih prava za neosigurane"),
            ("dj elatnosti pri marne zdr avstvene zašti te i mr ežu", "djelatnosti primarne zdravstvene zaštite i "
             "mrežu"), ("krit eriji", "kriteriji"), ("zdravstve ne zaštite", "zdravstvene zaštite"),
            ("za visit će", "zavisit će"), ("nač elima", "načelima"), ("sol idarnosti", "solidarnosti"),
            ("B osne", "Bosne"), ("ra čun", "račun"), ("upla tu", "uplatu"), ("ne dostajućih", "nedostajućih"),
            ("troškovim a", "troškovima"), ("stu pa", "stupa"),
            ("Federacije BiH \", broj 29/97)", "Federacije BiH\", broj 29/97)", "a space before the closing "
                                                                              "quotation mark"),
        ]],
        "corrections_all": [
            ("med i cine", "medicine", "the text layer splits the word with spaces"), ("zdrav - stvene", "zdravstvene", HYPHEN),
            ("Pro gram", "Program", SPLIT), ("pro gram", "program", SPLIT),
        ],
    },
    {
        "jurisdiction": "fbih",
        "slug": "naredba-o-standardima-i-normativima-zdravstvene-zastite-iz-obaveznog-zdravstvenog-osiguranja",
        "title": "Naredba o standardima i normativima zdravstvene zaštite iz obaveznog zdravstvenog osiguranja u "
                 "Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 82/14, 107/14, 58/18, 1/26",
        "published": {"issue": "82/14", "date": "2014-10-08",
                      "source": "the gazette pages' running header ('Srijeda, 8. 10. 2014.')"},
        "law": "Zakon o zdravstvenom osiguranju (FBiH) čl. 35 st. 4",
        "url": MZKS_82_14,
        "start": "Na osnovu člana 35. stav 4. Zakona o zdravstvenom osiguranju",
        "end": "Broj 01-37-6460/14",
        "roman_points_as_articles": "Član",
        "roman_points_arabic": True,
        "first_part": "OSNOVNE ODREDBE",
        "amendments": [{"act": "107/14", "file": "107-14.pdf", "url": ZZJZ_107_14,
                        "start": "Na osnovu člana 35. stav 4. Zakona o zdravstvenom osiguranju",
                        "end": "Ministar Prof. dr. Rusmir Mesihović, s. r."},
                       {"act": "58/18", "file": "58-18.pdf", "url": FMOH_58_18,
                        "start": "Na osnovu člana 35. stav (4) Zakona o zdravstvenom osiguranju",
                        "end": "Ministar Doc. dr. Vjekoslav Mandić, s. r."},
                       {"act": "1/26", "file": "1-26.pdf", "url": DZT_1_26, "transcription": GAZETTE_1_26}],
        "notes": NAREDBA_NOTES,
    },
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
            "čl. 14 st. 2). The state has no health insurance law (corpus/sources/several.md, 'Health insurance laws (MH-123)'): "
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


def rehabilitation_annexes(act: dict) -> None:
    """Appends Прилог 1 and 2 of the RS rulebook on medical rehabilitation: the 53/26 version (saved to raw/ by
    labour_bylaws.apply_amendments) as "Prilog 1", "Prilog 2", then the 69/24 version (raw/source.pdf) as
    "Prilog 1 (69/24)", "Prilog 2 (69/24)" (rs_rehabilitation_annexes.py, MH-467)."""
    import rs_rehabilitation_annexes as annexes  # noqa: PLC0415
    base = lb.folder(act)
    new = annexes.entries((base / "raw" / "53-26.pdf").read_bytes(), "53/26")
    cut_new = list(annexes.CUT)
    old = annexes.entries((base / "raw" / "source.pdf").read_bytes(), "69/24", " (69/24)")
    cut_old = list(annexes.CUT)
    with (base / "articles.jsonl").open("a", encoding="utf8") as f:
        for entry in new + old:
            f.write(json.dumps(entry, ensure_ascii=False) + "\n")

    def counts(entry):
        rows = [p for p in entry["paragraphs"][3:] if " | " in p]
        return len(rows), len(entry["paragraphs"]) - 3 - len(rows)

    (rows_new, titles_new), (rows_old, titles_old) = counts(new[0]), counts(old[0])
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["notes"].append(
        "Prilog 1 and Prilog 1 (69/24) read by scripts/corpus/rs_rehabilitation_annexes.py from the table rules the "
        "gazette PDFs draw (each glyph in the cell its rules enclose; layout as its docstring says): three header lines "
        "(the List's header has three levels: 'Медицинска документација / рокови за коришћење медицинске рехабилитације "
        "/ трајање / начин упућивања' over the eight right-hand columns, 'Прва рехабилитација' and 'Обнова "
        "рехабилитације' over four each, then the column names; the merged cells repeated as the entry's convention "
        f"says), then the group titles and the rows of 11 cells joined by ' | ': {titles_new} titles and {rows_new} rows "
        f"in 53/26, {titles_old} titles and {rows_old} rows in 69/24. The columns: Шифра дијагнозе (МКБ), Назив "
        "дијагнозе болести, стања и повреде, the proposing doctor, and for the first rehabilitation and for its renewal "
        "each: Медицинска документација, Рок за коришћење, Претходно одобрење - Рјешење Фонда, Трајање. Within a cell "
        "its lines are joined by a space and line-end hyphens before a lower-case letter undone (every one of them a "
        "syllable break, listed by 'rs_rehabilitation_annexes.py FILE joins'); a gap of more than 0.1 of the font size "
        "is a word space (the justified cells of 53/26 set some word spaces at 0.15–0.2, which pdf_text's 0.2 misses). "
        "A row a page break cuts (its part on the next page has an empty first cell) is one row: "
        f"{', '.join(cut_new) or 'none'} in 53/26, {', '.join(cut_old) or 'none'} in 69/24. "
        "The titles '1.1. Т У М О Р И' (53/26) and 'П Р И Ј Е Д Л О Г' (69/24, the form's title) are printed "
        "letter-spaced and written without the spaces. Checked in MH-467: every letter, digit and sign inside the "
        "List's table on its pages (hyphens and spaces aside) is in the entry once, the header's merged cells counted "
        "once (69/24: 29,051; 53/26: 30,783); outside the table those pages hold only the List's title and the running "
        "headers.")
    meta["notes"].append(
        "Prilog 2 and Prilog 2 (69/24), the proposal form, read from the text layer line by line, from the line after "
        "'ПРИЛОГ 2' to the first line of the next act of the issue; the form's title lines are the entry's heading, a "
        "label wrapped over two lines is joined, every other printed line is a paragraph as printed (blanks '____' and "
        "boxes '□' kept; the boxes and frames 53/26 draws around its fields are not text). 69/24 prints the second "
        "signature block as '2. Специјализована здравствена установа …' with no '1.' before the first; kept so.")
    meta["notes"].append(
        "Prilog 1 and Prilog 1 (69/24), kept as printed: the heading's 'ЗA' has a Latin 'A' in the text layer (both "
        "issues); 69/24 prints the code 'G 35' with a space (53/26: 'G35'); the codes 'М42', 'Ј44', 'Ј45' and 'Е84' are "
        "written with a Cyrillic first letter in the text layer (both issues; the other codes have Latin letters), so "
        "a search for the Latin code misses them.")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(lb.ROOT)}: Prilog 1 with {rows_new} rows (53/26), {rows_old} rows (69/24); Prilog 2 twice")


def rehabilitation_annexes_49_23(act: dict) -> None:
    """Appends Прилог 1 and 2 of the RS rulebook on medical rehabilitation 49/23, read glyph by glyph from the issue
    saved to raw/source.pdf, as "Prilog 1" and "Prilog 2" (rs_rehabilitation_annexes_49_23.py, MH-473)."""
    import rs_rehabilitation_annexes_49_23 as annexes  # noqa: PLC0415
    base = lb.folder(act)
    raw = (base / "raw" / "source.pdf").read_bytes()
    entries = annexes.entries(raw)
    cyrillic = annexes.check_codes(raw, entries[0]["paragraphs"])
    with (base / "articles.jsonl").open("a", encoding="utf8") as f:
        for entry in entries:
            f.write(json.dumps(entry, ensure_ascii=False) + "\n")
    body = entries[0]["paragraphs"][1:]
    rows = [p for p in body if " | " in p]
    codes = sum(len(p.split(" | ")[0].replace("L 4", "L4").split()) for p in rows)
    flags = "; ".join(f.replace("page ", "p. ") for f in annexes.FLAGS)
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["notes"].append(
        "Prilog 1 read by scripts/corpus/rs_rehabilitation_annexes_49_23.py: the List's cells come from the table rules, "
        "which the PDF strokes ('S'), while the glyphs are filled paths, so only stroked segments count as rules; each "
        "glyph (outline or text) belongs to the cell whose rules enclose its middle, and each cell is read by "
        "outline_text.py with the glyph table of this file (letter case from the height above the baseline; a cell line "
        "with no 'а' or 'е' takes the median x-height of the List's lines). The layout follows the List of 69/24 "
        "(corpus/rs/pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinske-rehabilitacije, 'Prilog 1 (69/24)'): "
        "the header (one level here: Шифра дијагнозе (МКБ), Назив дијагнозе болести, стања и повреде, Медицинску "
        "рехабилитацију предлаже (…), Медицинска документација, Рокови за коришћење медицинске рехабилитације, "
        f"Трајање), then {len(body) - len(rows)} group titles and {len(rows)} rows of 6 cells joined by ' | ' "
        f"({codes} codes). The List of 49/23 has no columns of its own for prior approval and for the renewal: what it "
        "says on them is written in the documentation and time-limit cells ('*прва рехабилитација – …', '*обнова "
        "рехабилитације – …', '… – доношење рјешења Фонда на основу приједлога Комисије стручно-медицинских "
        "консултаната'). Within a cell its lines are joined by a space and line-end hyphens before a lower-case letter "
        f"undone ({len([j for j in annexes.JOINS if not j[2]])}, each a syllable break; listed by "
        "'rs_rehabilitation_annexes_49_23.py FILE joins'), but in 'стручно-медицинских', whose hyphen is kept "
        f"({len([j for j in annexes.JOINS if j[2]])} times, as the act writes it). A row a page break cuts is one row "
        f"({'; '.join(annexes.CUT)}). In the rows {'; '.join(annexes.SPLIT)} the code and name cells span two rule rows "
        "of the right-hand columns (the first rehabilitation, then 'Једна рехабилитација годишње' for 14 days): each is "
        "one row, the cells of the two rule rows joined in order ('Једна рехабилитација након ампутације Једна "
        "рехабилитација годишње | до 28 дана до 14 дана'). In those rows the name cell prints, under the name and at the "
        "height of the second rule row, 'изабрани доктор медицине специјалиста породичне медицине'; kept in the name "
        "cell, where it is printed. The title '1.1. Т У М О Р И' is printed letter-spaced and written without the "
        f"spaces. What the glyph reader reported: {flags} (the spaces added are in a line of the documentation cell of "
        "the row M50.0 … on p. 12, 'цине и рехабилитације са ис-', whose text layer has no word space at all: its spaces come from the gaps, 'медицине и рехабилитације' with the "
        "one-letter word read as a word, outline_text.line_text one_letter_words).")
    meta["notes"].append(
        "Prilog 1 checked (MH-473): every diagnosis code of the text layer on the List's part of the pages (read by "
        "pdf_text.py, independently of the glyph reader) is in the code column once and in the same order; the codes "
        f"{', '.join(cyrillic)} are written with a Cyrillic first letter (an outline, so only their digits are in the "
        "text layer; the List of 69/24 writes them so too); 'L 40' and 'L 41' are printed with a space (the text "
        "layer's; 69/24: 'L40', 'L41'). Every glyph of each cell is in the entry once (hyphens undone and spaces aside). "
        "The Cyrillic words occur elsewhere in corpus/ (the List of 69/24 among them) but for 'цереберална' (G11.1; "
        "69/24 and the draft: 'церебеларна'), 'Псоријазни', 'алкохоличара', 'дијабетичара', 'искључују', "
        "'егзацербације', 'фемура', 'хумеруса' and '(ре)хабилитација', each checked on a rendering "
        "(render_outlines.py --text, scale 6–8), and words with a Latin letter of the same shape in the text layer "
        "(kept as published: 'ЗA' of the title, as in 69/24; '*Oбнова', 'Oстеохондроза', 'aстма', 'данa', "
        "'опструкцијa', 'рехабилитацијe', 'Сљедећe'). Compared word by word with the Fund's draft of March 2023 "
        "(https://web.archive.org/web/20230505id_/https://www.zdravstvo-srpske.org/files/dokumenti/Prilog1-Lista-"
        "bolesti-stanja-i-posljedica-povreda-za-koje-se-obezb-med-rehabilitacija.pdf, a PDF with a text layer): the "
        "differences are changes between draft and adopted text, each consistent ('кориштења' → 'коришћења', "
        "'проведеном' → 'спроведеном', 'Barthel index' → 'BARTEL индекс', the draft's typing errors 'специјалсита', "
        "'сисиема', 'сатусом', 'фунцкионалног' corrected, a few cells in another order); the draft's 'Доплер' is "
        "'доплер' here, checked on a rendering; no reading error was found.")
    meta["notes"].append(
        "Prilog 2, the proposal form, read the same way from page 15, from the line after 'ПРИЛОГ 2' to the next act of "
        "the issue (Правилник о условима и поступку за обезбјеђивање медицинских средстава, whose first line is "
        "checked): its lines are set over the whole page width; the title lines ('П Р И Ј Е Д Л О Г', printed "
        "letter-spaced, and 'ЗА ОБЕЗБЈЕЂИВАЊЕ МЕДИЦИНСКЕ РЕХАБИЛИТАЦИЈЕ') are the heading, every other printed line is "
        "a paragraph as printed (the blanks '____' are text and kept; a label wrapped over two lines joined). It is the "
        "form of 69/24 as first published ('Prilog 2 (69/24)' there) but for the length of the blanks and spacing "
        "around them; compared with the Fund's draft (…/Prilog2-Prijedlog-za-obezbjedjivanje-med-rehabilitacije.pdf, "
        "capture 2023-05-05) it differs only in 'провођење' → 'спровођење' (twice).")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(lb.ROOT)}: Prilog 1 with {len(rows)} rows, Prilog 2")


def medical_devices_list(act: dict, file: str) -> None:
    """Appends Прилог 1 of the RS rulebook on medical devices, read from the amending act that replaced it (saved to
    raw/ by labour_bylaws.apply_amendments), as the entry "Prilog 1" (rs_medical_devices_list.py, MH-456)."""
    import rs_medical_devices_list as devices  # noqa: PLC0415
    base = lb.folder(act)
    entry = devices.annex_entry((base / "raw" / file).read_bytes())
    with (base / "articles.jsonl").open("a", encoding="utf8") as f:
        f.write(json.dumps(entry, ensure_ascii=False) + "\n")
    rows = [p for p in entry["paragraphs"][2:] if " | " in p]
    titles = [p for p in entry["paragraphs"][2:] if " | " not in p and devices.HEADING.match(p)]
    notes = len(entry["paragraphs"]) - 2 - len(rows) - len(titles)
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["notes"].append(
        f"Prilog 1 read by scripts/corpus/rs_medical_devices_list.py from the table rules the gazette PDF draws (each "
        f"glyph in the cell its rules enclose; layout as its docstring says): two header rows, {len(titles)} group and "
        f"subgroup titles, {notes} notes printed over the table's width and "
        f"{len(rows)} device rows of 15 cells joined by ' | ' (Редни бр., Шифра, Назив, the proposer "
        "('Медицинско средство предлаже'), the three columns of 'Надлежност за прописивање или одобравање мед. "
        "средства' (Изабр. др породичне мед./педијатар, Доктор специјалиста, Рјешење Фонда), return, assessment of "
        "functionality, repair, duration/quantity, indications, make, contracted supplier, article of the rulebook). "
        "Within a cell its lines are joined by a space and line-end hyphens before a lower-case letter undone, but in "
        "the compounds " + ", ".join(f"'{a}{b}…'" for a, b in devices.COMPOUNDS) + ", whose hyphen is kept. A note's "
        "lines are joined the same way; the note under 7.2 holds a small table without rules (the set for incontinence: "
        "'Број и назив: … Шифра: … Количина и рок трајања' and four lines of item, code and quantity), so its cells "
        "follow each other line by line. Checked "
        "in MH-456: every letter, digit and sign of the List's pages (hyphens and spaces aside) is in the entry once, "
        "the header's merged cell repeated as the entry's convention says; the 214 device codes of the pages are all "
        "in it.")
    if devices.RESTARTS:
        meta["notes"].append("Prilog 1, kept as printed: after the note under 1.6 (Инвалидска колица) the rows start again "
                             "at 1. with no title of their own (" + "; ".join(devices.RESTARTS[:1]) + " …).")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(lb.ROOT)}: Prilog 1 with {len(rows)} device rows")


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
            print("\n".join(lb.source_lines(act, args.offline)))
            continue
        lb.build(act, args.offline)
        if act.get("annex"):
            act["annex"](act)
        note_mixed_script(act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
