#!/usr/bin/env python3
"""Ingests the banking and AML laws (roadmap phase 4, banking and AML sweep, stage 1; MH-117).

  python3 scripts/corpus/banking.py [--offline] [--only KEY]

  state-aml       Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (state, 13/24): the act page
                  of Službeni glasnik BiH on sluzbenilist.ba; no amending act.
  fbih-banks      Zakon o bankama (FBiH, 27/17): the Government of FBiH's old register of laws (fbih_register.py), with
                  the Zakon o izmjenama i dopunama Zakona o bankama 22/25 and the Zakon o dopuni Zakona o bankama 59/26 (the
                  Government's new register, /bs/…) applied by amend.py.
  fbih-agency     Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (75/17): the Government's old register;
                  no amending act.
  brcko-banks     Zakon o bankama u Brčko distriktu Bosne i Hercegovine (5/03): the Assembly's PDF from its register,
                  with 19/07 and 3/22 (same folder) applied by amend.py.
  state-cbbh      Zakon o Centralnoj banci Bosne i Hercegovine (state, 1/97; MH-319): the Central Bank's ten chapter PDFs
                  (cbbh.ba, 'Zakonska regulativa'), the original text, with 29/02, 8/03, 13/03 and its correction 14/03,
                  9/05 and 76/06 (PDFs of the same page) applied by amend.py.

Not ingested here (corpus/sources/, 'Banking and AML laws (MH-117)', and the follow-up issues): the RS Zakon o bankama
Republike Srpske and Zakon o Agenciji za bankarstvo Republike Srpske (rs_banking.py, MH-318: Assembly texts checked against
gazette pages, as the RS tax laws are) and the Brčko Zakon o sprečavanju pranja novca 14/03 (repealed by the state law 29/04
čl. 43; MH-320).

The build is procurement.py's (build_act): the page is cut between "start" and "end", split into articles, and each
amending act's edits (scripts/corpus/amendments/<jurisdiction>-<slug>.json) are applied, every inserted text looked up
in the amending act's page. --offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
FBIH_REGISTER = fbih_register.BASE
FBIH_NEW = "https://fbihvlada.gov.ba/bs/"
BRCKO_BANKS = "Zakon o bankama Brc--ko Distrikta BiH"
TOC = "act list of the issue on sluzbenilist.ba (gazette_toc.py, MH-117)"

CYRILLIC_J = ("'lј' and 'nј' are written with the Cyrillic 'ј' (U+0458) in many words of the page ('upravlјanje', "
              "'dalјem', 'slјedeće'), as published; kept, as in the Zakon o javnim nabavkama (59/22).")

STATE_AML_NOTES = [
    "Law of the Parliamentary Assembly of BiH (House of Representatives 21 December 2023, House of Peoples 16 February "
    "2024, broj 01,02-02-1-2665/23), Službeni glasnik BiH 13/24; in force on the eighth day after publication (čl. 105). "
    "It repealed the Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti 47/14, 46/16 (čl. 104). "
    "A state law: it binds the obliged entities of the whole country (čl. 5); the entities and Brčko District have no AML "
    "law of their own in force: the first state Zakon o sprečavanju pranja novca 29/04 ended the FBiH law 8/00, the RS law "
    "52/01 and the Brčko law 14/03 on its entry into force (čl. 43, read in MH-320); the Brčko law is still in the Brčko "
    "Assembly's register (not ingested, see corpus/sources/brcko.md).",
    "Text: the act page of Službeni glasnik BiH 13/24 on sluzbenilist.ba (free HTML, Bosnian edition). The page's "
    "hidden note 'Ovaj akt nije unešen na bosanskom jeziku.' is part of the page template (display: none), not of the "
    "act.",
    "Amendments: the act lists of Službeni glasnik BiH 2024–2026 (gazette_toc.py --match PRANJ, read 2026-12-15, MH-117) "
    "list no act amending this law; they list its implementing Pravilnik 8/26 (a bylaw, MH-118) and a decision of the "
    "Council of Ministers setting up a working group to draft amendments (82/26). Issues whose page lists no act and "
    "whose PDF was not conclusive are not covered: 2024/001, 030, 045, 076; 2025/019, 027, 055, 061, 080; 2026/001, 005.",
]

FBIH_BANKS_NOTES = [
    "Law of the Parliament of FBiH, Službene novine Federacije BiH 27/17; in force on the eighth day after publication "
    "(čl. 254).",
    "Text: the Government of FBiH's register of laws (fbihvlada.gov.ba, 'Hronološki registar zakona' 2017, "
    "/bosanski/zakoni/2017/zakoni/12b.html, Bosnian; Croatian 12hr.html), the Government's copy of the text as "
    "published, not a gazette page. " + CYRILLIC_J,
    "Not an official consolidated text: 27/17 with the Zakon o izmjenama i dopunama Zakona o bankama, Službene novine "
    "Federacije BiH 22/25 (Parliament of FBiH: House of Representatives 26 February 2025, House of Peoples 20 March "
    "2025; ukaz of 25 March 2025; in force on the eighth day after publication, čl. 23; čl. 22 gives banks six months to "
    "comply) and the Zakon o dopuni Zakona o bankama, Službene novine Federacije BiH 59/26 (5 August 2026; House of "
    "Representatives 11 and 12 March 2026, House of Peoples 19 May 2026; ukaz of 31 July 2026; in force the day after "
    "publication, čl. 2) applied by scripts/corpus/banking.py (amend.py). Both are taken from the Government's new "
    "register (fbihvlada.gov.ba/bs/, 'Hronološki registar zakona' 2025 item 18 and 2026 item 19, the latter without "
    "its gazette number); the issue "
    "numbers and dates are from the act lists of Službene novine FBiH (gazette_toc.py: 22/25 of 26 March 2025, 59/26 of "
    "5 August 2026, both with the ukaz). 59/26 itself cites the law as '27/17 i 22/25'.",
    "22/25 čl. 2 (partial transposition of Directive 2019/878, and how directives are cited), čl. 22 and čl. 23 are "
    "provisions of the amending act itself, not edits of the law, and are not in the text.",
    "Readings of 22/25: the paragraphs and points it renumbers ('Dosadašnji st. (5) do (9) postaju st. (6) do (10)', čl. "
    "27; čl. 70, 81, 144; points of čl. 81 st. 1 and čl. 138 st. 1) are relabelled; references to them that it does not "
    "change are kept as printed, so they now point one paragraph short: čl. 27 st. (3) and (6) cite 'stava (9)' (now "
    "st. (10)), st. (8) 'stava (6)' (now (7)), st. (9) 'st. (1), (2), (4) i (5)' (the old (5) is now (6)); the penal "
    "provision čl. 240 cites 'članom 27. stav (5)', 'stav (6)' and 'članom 70. stav (8)' (now (6), (7) and (9)). Whether "
    "these mean the old or the renumbered paragraphs is a reading for the norm extraction. čl. 10 prints the new "
    "paragraph of čl. 81 as '13) Okolišni …'; written '(13)' as the article numbers its paragraphs. čl. 12 replaces "
    "'priznatog' in čl. 90 st. (3) points b), c) and d): four words (d has two). čl. 1: 'U podtački 3)' is read as "
    "sub-point 3) of point z), which the sentence before amends (point k) "
    "also ends at a sub-point 3)); the new sub-point '4) roditelji tog lica' continues z)'s list of close family "
    "members.",
    "Readings of 59/26: čl. 1 inserts point s) 'izdavanje elektronskog novca,' in čl. 74 st. (1) and relabels "
    "the old s) as t).",
    "Amendments: the Government's registers (old register 2017–2018, new register 2019–2026, read 2026-12-15) list no "
    "other law amending this act; nor do the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py --match "
    "'O BANKAMA', MH-117; issues 2022/004–005 unchecked: no act listed, PDF not conclusive).",
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "the opinion U-15/25 of 21. 10. 2025 (pid=990) says that the statements of a bank are audited under this law "
    "(27/17, 22/25) and the Zakon o računovodstvu i reviziji (15/21) as special laws; no provision changed.",
    "Kept as published: 27/17 čl. 2 point z) cited point u) for 'povezana lica' although the persons in a special "
    "relationship are point v); 22/25 čl. 1 corrected that to 'iz tačke v)'.",
]

FBIH_AGENCY_NOTES = [
    "Law of the Parliament of FBiH, Službene novine Federacije BiH 75/17; in force on the eighth day after publication "
    "(čl. 54). It repealed the earlier Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (čl. 53).",
    "Text: the Government of FBiH's register of laws (fbihvlada.gov.ba, 'Hronološki registar zakona' 2017, "
    "/bosanski/zakoni/2017/zakoni/18.html, Bosnian; Croatian 18h.html), not a gazette page. Some article titles are "
    "typed with Cyrillic letters that look like Latin ones ('(Prеdmеt Zаkоnа)', čl. 1 and others), as published; kept.",
    "Amendments: the Government's registers 2017–2026 (old register to 2018, new register 2019–2026, read 2026-12-15) "
    "and the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py --match 'AGENCIJI ZA BANKARSTVO', MH-117; "
    "2022/004–005 unchecked) list no law amending this act.",
]

BRCKO_BANKS_NOTES = [
    "Law of the Assembly of Brčko District (60th session, 11 March 2003), Službeni glasnik Brčko distrikta BiH 5/03. It "
    "governs banks doing business in the District; licensing and supervision are left to the entity banking agencies and "
    "the entity laws on banks apply in the cases it names (čl. 1, 2).",
    "Text: the Assembly's register (skupstinabd.ba, folder 'Zakon o bankama Brčko Distrikta BiH'), the PDF of 5/03 (text "
    "layer); not an official consolidated text: the Zakon o izmjenama Zakona o bankama u Brčko distriktu Bosne i "
    "Hercegovine 19/07 and the Zakon o izmjeni Zakona o bankama u Brčko distriktu Bosne i Hercegovine 3/22 (26 January "
    "2022), PDFs of the same folder, applied by scripts/corpus/banking.py (amend.py). The folder holds no other act.",
    "Reading of 19/07: čl. 1 replaces 'Uprava prihoda' 'u različitim padežima' with 'Direkcija za finansije' 'u "
    "odgovarajućim padežima' in čl. 14 st. 3, 5, 6, 7, 8 and 9 (paragraphs counted by position): 'na Upravu prihoda' "
    "became 'na Direkciju za finansije', 'Upravi prihoda' 'Direkciji za finansije'; čl. 2 does the same for 'Porezna "
    "uprava' in čl. 15 st. 5 and 6 ('Poreznu upravu', 'Porezne uprave', 'Porezna uprava'). 3/22 then replaced čl. 14 as "
    "a whole ('član 14 mijenja se i glasi'), so of 19/07 čl. 1 nothing remains.",
    "Paragraphs are not numbered; each line of the PDF that is not a list item is one paragraph, as the law cites them by "
    "position ('stava 1 ovog člana').",
]

CBBH = "https://www.cbbh.ba/content/DownloadAttachment/?id={}&langTag=bs"
CBBH_PAGE = "https://www.cbbh.ba/Content/Read/14?lang=bs"
CBBH_INDEX = "245d2787-f56e-4ad7-8e2a-bedb14e5e298"
CBBH_CHAPTERS = [   # 'Poglavlje I' … 'Poglavlje X' on the Central Bank's page, in order
    "6fd90820-4d04-4f05-8fd4-c547b4c6e739", "29b362d0-7bc4-415b-a226-47c996162e0f", "09ce87ff-cc59-478f-9062-ab2319de8b3d",
    "401b9ee3-2c37-44db-b89f-4db44949bdc9", "d58d36cb-8725-42a9-812e-7830da3954db", "7148eb1e-88fd-4c29-bcd6-db24184463c5",
    "169cb5fa-dfdc-4c7d-b4e0-28b91d8ac86e", "65b9f1f2-15ea-486b-a313-d4caaf3d0de8", "acea8ae7-af51-46bc-aa36-bfa364da7202",
    "894c4384-330f-49f0-97eb-e6948c0eb186",
]
CHAPTER_LINE = re.compile(r"POGLAVLJE [IVX]+")
# Lines of one paragraph the chapter PDFs break (pdf_text.py keeps them apart): joined to the line above with a space.
CBBH_JOINS = [
    "“Centralna banka Bosne i Hercegovine”. Svaka glavna jedinica",     # čl. 1 st. 4, after 'riječima:'
    "“Centralna banka Bosne i Hercegovine”, te nazivom",                # čl. 1 st. 4
    "revizora;",                                                        # čl. 64 st. 1 tač. a
    "uključujući dionice bilo koje finansijske institucije",            # čl. 67 st. 1 tač. c
    "vlasništva u finansijskom, trgovačkom",                            # čl. 67 st. 1 tač. c
    "službenika, odnosno za slične potrebe",                            # čl. 67 st. 1 tač. d
]
# List items the PDFs print on the line of the item before: put on a line of their own.
CBBH_SPLITS = ["(b) Ostali osnovni zadaci", "(c) osoba predložena da bude udaljena", "(F) sve terminske kupovine"]


def cbbh_read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The law's text from the Central Bank's chapter PDFs, chapter titles taken out (cbbh_fix puts them in "part")."""
    raw_dir = procurement.folder(act) / "raw"
    raw_dir.mkdir(parents=True, exist_ok=True)

    def get(name: str, guid: str) -> bytes:
        path = raw_dir / name
        if not offline:
            path.write_bytes(labour_bylaws.fetch(CBBH.format(guid)))
        return path.read_bytes()

    index = labour_bylaws.text_lines(act, get("index.pdf", CBBH_INDEX))
    lines: list[str] = []
    for n, guid in enumerate(CBBH_CHAPTERS, 1):
        lines += labour_bylaws.text_lines(act, get(f"chapter-{n:02d}.pdf", guid))
    chapters, out, i = {}, [], 0
    while i < len(lines):
        if CHAPTER_LINE.fullmatch(lines[i]):
            number = re.fullmatch(r"Član (\d+)\.", lines[i + 2])
            if not number:
                raise SystemExit(f"cbbh: no article under {lines[i]!r}")
            chapters[f"čl. {number.group(1)}"] = f"{lines[i]} - {lines[i + 1]}"
            i += 2
            continue
        out.append(lines[i])
        i += 1
    for first in CBBH_JOINS:
        hits = [k for k, line in enumerate(out) if k and line.startswith(first)]
        if len(hits) != 1:
            raise SystemExit(f"cbbh: join {first!r} matches {len(hits)} lines")
        out[hits[0] - 1:hits[0] + 1] = [out[hits[0] - 1] + " " + out[hits[0]]]
    for item in CBBH_SPLITS:
        hits = [k for k, line in enumerate(out) if " " + item in line]
        if len(hits) != 1:
            raise SystemExit(f"cbbh: split {item!r} matches {len(hits)} lines")
        out[hits[0]:hits[0] + 1] = out[hits[0]].split(" " + item, 1)
        out[hits[0] + 1] = item + out[hits[0] + 1]
    act["_chapters"], act["_index"] = chapters, index
    notes = [
        "Lines of one paragraph that the chapter PDFs break joined with a space (" + str(len(CBBH_JOINS)) + "×): "
        + "; ".join(repr(first[:40]) for first in CBBH_JOINS) + ".",
        "List items printed on the line of the item before them put on a line of their own: "
        + "; ".join(repr(item) for item in CBBH_SPLITS) + " (čl. 2 st. 4, čl. 11 st. 2, čl. 31 st. 2).",
    ]
    return out, notes


def cbbh_fix(act: dict, articles: list[dict]) -> list[str]:
    """Chapter titles into "part"; the article titles compared with the index PDF."""
    part = None
    for a in articles:
        part = act["_chapters"].get(a["article"], part)
        if part is None:
            raise SystemExit(f"cbbh: {a['article']} is in no chapter")
        a["part"] = part
    index = " ".join(act["_index"])
    titles = dict(re.findall(r"Član (\d+)\. (.+?)(?= Član \d+\.| Poglavlje | ?$)", index))
    if len(titles) != len(articles):
        raise SystemExit(f"cbbh: index lists {len(titles)} articles, the chapters {len(articles)}")
    differ = [f"{a['article']} {a['heading']!r} (index: {titles[a['article'][4:]]!r})" for a in articles
              if a["heading"] != titles[a["article"][4:]]]
    return ["The article titles were compared with the index PDF ('INDEX', headed 'OBJAVLJEN: («Službeni glasnik BiH», "
            "1/97)'); the chapter PDFs' titles are kept where they differ: " + "; ".join(differ) + "."
            if differ else "The article titles agree with the index PDF."]


CBBH_NOTES = [
    "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 1/97; it set up the Central Bank as a currency board "
    "(čl. 1, 31). The Central Bank's note under the text: published in 1/97, in force on 20 June 1997 (čl. 76: the eighth "
    "day after its adoption by the Parliamentary Assembly).",
    "Text: the Central Bank of BiH's page 'Zakonska regulativa' (cbbh.ba, /Content/Read/14?lang=bs), which posts the law as "
    "ten chapter PDFs (text layer, Bosnian) and an index PDF headed 'Zakon o Centralnoj banci Bosne i Hercegovine OBJAVLJEN: "
    "(«Službeni glasnik BiH», 1/97)'; the Central Bank's copy, not a gazette page (Službeni glasnik BiH before 2009 has no "
    "free act text, and its PDF editions need a subscription). Not compared with the gazette page of 1/97.",
    "The chapter text is the original 1/97, with no amendment worked in: čl. 2 st. 3 tač. a still has 'po kursu 1 prema 1 u "
    "odnosu na njemačku marku' (29/02 čl. 1), čl. 10 'Državnog savjeta' (29/02 čl. 2), čl. 20 the old st. 4 and 'Glavni "
    "kontrolor' (29/02 čl. 3, 9/05 čl. 3), čl. 25 st. 1 the Deutsche Mark equivalent (29/02 čl. 4), čl. 32 one KM for one "
    "Deutsche Mark (29/02 čl. 6), čl. 36 st. 1 'između 10 i 15%' (29/02 čl. 9), čl. 38 st. 3–6 and čl. 74 tač. j (deleted "
    "by 29/02 čl. 10, 11), čl. 3 'određeno zakonom' (14/03), čl. 64 st. 2 'deset radnih dana' (76/06 čl. 3).",
    "Not an official consolidated text (none was found on the Central Bank's or another official site): 1/97 with these "
    "amending acts applied by scripts/corpus/banking.py (amend.py), each from its PDF on the same page of the Central Bank: "
    "Zakon o izmjenama i dopunama Zakona o Centralnoj banci Bosne i Hercegovine 29/02 (Parliamentary Assembly, 1 August and "
    "5 September 2002; in force 20 October 2002 by the Central Bank's note); Zakon o dodatnim izmjenama i dopunama 8/03 "
    "(enacted by the High Representative's Decision 118/03 of 7 March 2003, in force at once, 'na privremenoj osnovi dok ga "
    "Parlament Bosne i Hercegovine ne usvoji u istom obliku'); Zakon o izmjenama i dopunama 13/03 (22 and 23 April 2003) with "
    "its Ispravka 14/03 (27 May 2003); Zakon o izmjenama i dopunama 9/05 (18 and 22 February 2005); Zakon o izmjenama 76/06.",
    "32/07: the act list of Službeni glasnik BiH 32/07 (30. 4. 2007; gazette_toc.py --match 'CENTRALNOJ BANCI', MH-319) "
    "lists 'ZAKON O USVAJANJU ZAKONA O DODATNIM IZMJENAMA I DOPUNAMA ZAKONA O CENTRALNOJ BANCI BOSNE I HERCEGOVINE "
    "(\"SLUŽBENI GLASNIK BIH\", BR. 1/97 I 29/02)' of the Parliamentary Assembly: the adoption of the High Representative's "
    "8/03 law, which his decision kept in force until the Parliament adopted it 'u istom obliku, bez izmjena i dopuna i bez "
    "dodatnih uslova'. Its text was not found on a free official site (the issue has no free act text; the Central Bank does "
    "not post it), so it is not read: the text here assumes it adopted 8/03 unchanged, as that decision requires.",
    "76/06: the Central Bank's PDF is the proposal's wording followed by its 'Obrazloženje' (no date, number or signatures); "
    "only the text from 'ZAKON O IZMJENAMA' to its čl. 4 is used, and that wording was not compared with the gazette.",
    "Readings: 29/02 čl. 4 deletes 'ekvivalentno iznosu 25 miliona njemačkih maraka' from čl. 25 st. 1, which reads 'što je "
    "ekvivalentno iznosu od dvadeset pet miliona njemačkih maraka': that clause is deleted (9/05 čl. 4 later replaced the "
    "whole paragraph). 29/02 čl. 9 quotes the sentence of čl. 36 st. 5 it replaces as '… za još jednu sedmicu Centralna "
    "banka …'; the chapter PDF prints '… za još jednu semicu, Centralna banka …'; that sentence is replaced. 29/02 čl. 6 "
    "prints the new text of čl. 32 without a closing full stop ('… 1,955830 konvertibilnih maraka”.') and with 'eura,odnosno'; "
    "kept as printed. 8/03 čl. 1 adds point 'g (i)' after point g of čl. 2 st. 3 (its quotation is not closed in the PDF; the "
    "point is read to its end, '… u navedenim zakonima.'); 8/03 čl. 2 adds st. 6–8 to čl. 36, which then had five. 14/03 "
    "puts a new čl. 1 before 13/03 čl. 1 (čl. 3: 'ovim' after 'određeno') and renumbers the rest; 13/03 čl. 1 (now čl. 2) "
    "replaces 'između 10 i' with 'do' in čl. 36 st. 1, which by then read 'između 10 i 20%' (29/02). 9/05 čl. 2 replaces "
    "'Glavnog kontrolora' in čl. 7 tač. h with 'Glavni interni revizor', in the nominative, as printed (the sentence then reads "
    "'imenovanje Viceguvernera i Glavni interni revizor Centralne banke'); 9/05 čl. 3 replaces 'Glavni kontrolor' 'u "
    "odgovarajućem padežu' in čl. 20 and the whole text: 'Glavni kontrolor' (also the title of čl. 20), 'Glavnog "
    "kontrolora', and the lower-case 'glavnog kontrolora', 'glavnom kontroloru' that 29/02 čl. 3 wrote into čl. 20 st. 4, "
    "which became 'glavnog internog revizora', 'glavnom internom revizoru'. 9/05 čl. 4 replaces the whole of čl. 25 st. 1, "
    "so its second sentence on the authorised capital ('Odobreni kapital …') is gone. 76/06 čl. 3 replaces čl. 64 st. 2: "
    "the first of two paragraphs that 1/97 numbers '2.' (the second, on publication, is kept with its printed number).",
    "Provisions of the amending acts that are not edits of the law, and so not in the text: 29/02 čl. 13, 8/03 čl. 3, 13/03 "
    "čl. 3 (as renumbered), 9/05 čl. 10 and 76/06 čl. 4 (entry into force); 9/05 čl. 9 (the 2004 profit to be distributed "
    "under the new čl. 27 by 28 February 2005; it cites 'član 17. Zakona', which has to be read as čl. 27).",
    "Amendments: the act lists of Službeni glasnik BiH (gazette_toc.py --match 'CENTRALNOJ BANCI', 2000–2026 in MH-117, "
    "2007–2026 again in MH-319, read 2026-12-15) list no act amending this law after 32/07, only decisions of the Council of "
    "Ministers on escrow accounts at the Central Bank (2007–2008); the Central Bank's page lists none after 76/06. Issues "
    "whose page lists no act and whose PDF was not conclusive are not covered: 2007/017, 025, 093; 2011/003; 2013/016; "
    "2014/088, 091; 2015/015, 047, 049, 064, 066; 2016/027, 050, 073; 2017/031, 061, 063, 065; 2018/073; 2019/018, 031, 047, "
    "049, 051, 057, 058, 067, 071; 2020/003, 005, 009, 011, 019, 037, 042, 050; 2021/037, 055, 072; 2022/002, 007, 009, 020, "
    "032, 034, 036, 048, 052, 058, 061, 063, 083, 088; 2023/033, 067, 069, 073, 089; 2024/001, 030, 045, 076; 2025/019, 027, "
    "055, 061, 080; 2026/001, 005.",
    "Kept as published: typing slips of the Central Bank's copy ('Predsjednišvo' čl. 11, 'člnova' in the title of čl. 12, "
    "'monetatrnu' čl. 2, 'Centrana' čl. 74, 'semicu' replaced as above) and of the amending acts ('paodrazumijevaju', "
    "'naiconalne' in čl. 75a, 'ukupog' čl. 27, 'pozajmljena sredstava' čl. 36); the references 'u članu 2. stav a. tačka "
    "3.' (čl. 2, 7) for čl. 2 st. 3 tač. a. The title of chapter X is 'Različiti propisi' in its PDF, 'RAZLIČITE ODREDBE' in "
    "the index and 'Razne odredbe' on the Central Bank's page; the chapter PDF's is kept.",
]

ACTS = {
    "state-aml": {
        "jurisdiction": "state",
        "slug": "zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
        "title": "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
        "gazette": "Službeni glasnik BiH 13/24",
        "published": {"issue": "13/24", "date": "2024-02-19", "source": TOC},
        "url": SL + "2ekHY3XoeXY=",
        "start": "O SPREČAVANJU PRANJA NOVCA I FINANSIRANJA TERORISTIČKIH AKTIVNOSTI",
        "end": "Broj 01,02-02-1-2665/23",
        "heading_from_paragraph": ["čl. 79"],
        "amendments": [],
        "notes": STATE_AML_NOTES,
    },
    "fbih-banks": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-bankama",
        "title": "Zakon o bankama",
        "gazette": "Službene novine Federacije BiH 27/17, 22/25, 59/26",
        "published": {"issue": "27/17", "date": "2017-04-12", "source": TOC},
        "url": FBIH_REGISTER + "2017/zakoni/12b.html",
        "reader": "fbih_register",
        "start": "ZAKON O BANKAMA",
        "end_line": "Predsjedavajuća",
        "amendments": [
            {"act": "22/25", "file": "22-25.html", "url": FBIH_NEW + "18-zakon-o-izmjenma-i-dopunama-zakona-o-bankama"},
            {"act": "59/26", "file": "59-26.html", "url": FBIH_NEW + "19-zakon-o-dopuni-zakona-o-bankama"},
        ],
        "also": [FBIH_REGISTER + "2017/zakoni/12hr.html"],
        "notes": FBIH_BANKS_NOTES,
    },
    "fbih-agency": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine",
        "title": "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 75/17",
        "published": {"issue": "75/17", "date": "2017-10-04", "source": TOC},
        "url": FBIH_REGISTER + "2017/zakoni/18.html",
        "reader": "fbih_register",
        "start": "ZAKON",
        "end_line": "Predsjedavajući",
        "amendments": [],
        "also": [FBIH_REGISTER + "2017/zakoni/18h.html"],
        "notes": FBIH_AGENCY_NOTES,
    },
    "brcko-banks": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-bankama-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o bankama u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 5/03, 19/07, 3/22",
        "url": brcko_url(BRCKO_BANKS, "000 05-03 Zakon o bankama u Brc--ko Distriktu.pdf"),
        "start": "U skladu s članom 23 Statuta",
        "end": "Б о с н а",
        "layout": {"line_paragraphs": True},
        "amendments": [
            {"act": "19/07", "file": "19-07.pdf",
             "url": brcko_url(BRCKO_BANKS, "000 19-07 Zakon o izmjenama zakona o bankama.pdf")},
            {"act": "3/22", "file": "3-22.pdf",
             "url": brcko_url(BRCKO_BANKS, "001 B 03-22 Zakon o izmjeni Zakona o bankama u Brc--ko distriktu Bosne i "
                                           "Hercegovine BOS.pdf")},
        ],
        "also": [brcko_page(BRCKO_BANKS)],
        "notes": BRCKO_BANKS_NOTES,
    },
    "state-cbbh": {
        "jurisdiction": "state",
        "slug": "zakon-o-centralnoj-banci-bosne-i-hercegovine",
        "title": "Zakon o Centralnoj banci Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07",
        "url": CBBH.format(CBBH_CHAPTERS[0]),
        "urls": [CBBH.format(guid) for guid in CBBH_CHAPTERS],
        "read": cbbh_read,
        "fix": cbbh_fix,
        "start": "Član 1.",
        "end": "Predsjedavajući",
        "layout": {"numbered_paragraphs": True, "title_below": True},
        "amendments": [
            {"act": "29/02", "file": "29-02.pdf", "url": CBBH.format("9d6a5351-7963-4046-b9af-a3578fb82e1f")},
            {"act": "8/03", "file": "8-03.pdf", "url": CBBH.format("5cb5e8dc-5bdc-4bca-8fb7-7e18301b79ec")},
            {"act": "14/03", "file": "14-03.pdf", "url": CBBH.format("df10aaf0-dab4-4d15-98ea-b5acf3d58911")},
            {"act": "13/03", "file": "13-03.pdf", "url": CBBH.format("573a4823-4b1b-45ba-a318-b19c8ffa24fa")},
            {"act": "9/05", "file": "9-05.pdf", "url": CBBH.format("e759c990-50b9-4e79-9d48-15c3051ef20a")},
            {"act": "76/06", "file": "76-06.pdf", "url": CBBH.format("0143eb30-61cf-4dbb-be0e-96dd2450ab18"),
             "start": "ZAKON O IZMJENAMA", "end": "Ovaj zakon stupa na snagu"},
        ],
        "also": [CBBH.format(CBBH_INDEX), CBBH_PAGE],
        "notes": CBBH_NOTES,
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
