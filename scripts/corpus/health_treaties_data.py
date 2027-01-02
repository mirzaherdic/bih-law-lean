"""The treaties health_treaties.py ingests: where each is printed, its notes and its word fixes (MH-3088)."""
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=7&GodinaIzdanja={}"
TREATY = "This is an international treaty: it stands under the legal order that ratified it, with rank 'law' (corpus/README.md, MH-244). "
LISTS = ("Amendments and denunciation: none in the act lists of Međunarodni ugovori 2001-2026 (read 2026-12-29); issues not checked: 2002: 9; "
         "2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9.")

BIOMED = "konvencija-o-ljudskim-pravima-i-biomedicini"
RESEARCH = "dodatni-protokol-uz-konvenciju-o-ljudskim-pravima-i-biomedicini-koji-se-odnosi-na-biomedicinska-istrazivanja"
CLONING = "dodatni-protokol-uz-konvenciju-o-ljudskim-pravima-i-biomedicini-o-zabrani-kloniranja-ljudskih-bica"
MEDICRIME = "konvencija-vijeca-evrope-o-krivotvorenju-medicinskih-proizvoda-i-slicnim-krivicnim-djelima"
TOBACCO = "okvirna-konvencija-svjetske-zdravstvene-organizacije-o-kontroli-duhana"
ILLICIT = "protokol-o-uklanjanju-nezakonite-trgovine-duhanskim-proizvodima"
WATER = "protokol-o-vodi-i-zdravlju"
IHR = "medjunarodni-zdravstveni-propisi-2005"


def published(issue: str, date: str, read_in: str = "MH-3088") -> dict:
    return {"issue": f"Međunarodni ugovori {issue}", "date": date, "source": f"the header of the issue's pages (sluzbenilist.ba PDF, {read_in})"}


ACTS = {
    BIOMED: {
        "title": "Konvencija o zaštiti ljudskih prava i dostojanstva ljudskog bića po pitanju primjene biologije i medicine: Konvencija o ljudskim pravima i biomedicini",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 11/07", "url": ISSUE.format(11, 2007), "file": "issue.pdf", "pages": (70, 79), "yu": True, "hung": True, "lead": 9.0,
        "start": "Na osnovu člana V", "consent": "49/07", "stop": "Broj 01-", "preamble": "Države članice", "closing": "U potvrdu navedenog",
        "part": r"Poglavlje [IVX]+",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-011-1105-17/07, 11. aprila 2007. godine)", "articles": 38,
        "published": published("11/07", "2007-10-29"),
        "notes": [
            TREATY + "It is the Council of Europe's Oviedo Convention of 4 April 1997 (ETS 164). Entry 'odluka' is the Presidency's ratification "
             "decision, item 132 of the issue (consent of the Parliamentary Assembly: Odluka PS BiH 49/07 of 30 March 2007, in Međunarodni "
             "ugovori 2/07); it also ratifies the Dodatni protokol, which the issue prints after the Convention: corpus act "
             "dodatni-protokol-uz-konvenciju-o-ljudskim-pravima-i-biomedicini-koji-se-odnosi-na-biomedicinska-istrazivanja. (MH-3088)",
            "In force for BiH since 1 September 2007: signed 16 December 2005, ratified 11 May 2007 (charts of the Council of Europe on "
             "rm.coe.int; their dates were read in a search engine's extract, since the treaty office refuses automated requests).",
            "Čl. 23-25 oblige the parties to provide judicial protection, compensation and sanctions; čl. 26 lists the restrictions allowed; "
             "čl. 27 lets a party give wider protection; čl. 36 allows reservations (none by BiH was found or searched for in the treaty "
             "office's own list).",
            "Source: Bosnian edition in the free PDF of the whole issue, pp. 70-79, in the old YU font; words the text layer splits are "
             "joined by a list in the recipe. Left out: the closing formula and the translator's note (NAPOMENA) after it. Slips of the print "
             "are kept ('Zabranje je' in čl. 11): the authentic texts are the English and French ones.",
            LISTS]},
    RESEARCH: {
        "title": "Dodatni protokol uz Konvenciju o ljudskim pravima i biomedicini koji se odnosi na biomedicinska istraživanja",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 11/07", "url": ISSUE.format(11, 2007), "file": "issue.pdf", "pages": (70, 79), "yu": True, "hung": True, "lead": 9.0,
        "start": "Evropski sporazumi - br. 195", "stop": r"Član 3\.$", "preamble": "Države članice", "closing": "Potvrđujući ovo",
        "part": r"[IVX]+\. POGLAVLJE", "appendix": "DODATAK DOPUNSKOM",
        "lines": {"Član 16. - Zaštita osoba koje nisu sposobne pristanu na": "Član 15. - Zaštita osoba koje nisu sposobne pristanu na"}, "groups": ("Opis projekta", "Sudionici, pristanak i informacije", "Ostale informacije"),
        "articles": 40,
        "published": published("11/07", "2007-10-29"),
        "notes": [
            TREATY + "It is the protocol of 25 January 2005 on biomedical research (CETS 195) to the Oviedo Convention. It is ratified by the same "
             "decision as the Convention (entry 'odluka' of corpus act konvencija-o-ljudskim-pravima-i-biomedicini), which calls it only "
             "'Dodatni protokol'; the issue prints it after the Convention, before čl. 3 of the decision. The inventory of MH-2792 called it "
             "the protocol on transplantation (CETS 186): that one is not in the issue. (MH-3088)",
            "BiH is a party (Council of Europe Action Plan for BiH 2026-2029, read in a search engine's extract); the day it entered into "
             "force for BiH was not found. The protocol entered into force generally on 1 September 2007. Settle the day before a finding "
             "rests on it.",
            "Entry 'Dodatak' is the appendix on the information given to the ethics committee. Source: Bosnian edition in the free PDF of the"
             " whole issue, pp. 70-79, in the old YU font. The gazette prints the number 16 twice: the first ('Zaštita osoba koje nisu "
             "sposobne pristanu na istraživanje') is čl. 15 here, as the other articles cite it. Poglavlje VIII is printed without a title. "
             "Other slips of the print are kept ('istukstvo', 'STRAŽIVANJIMA', 'razultate'): the authentic texts are the English and French "
             "ones.",
            LISTS]},
    CLONING: {
        "title": "Dodatni protokol uz Konvenciju Vijeća Evrope o zaštiti ljudskih prava i dostojanstva ljudskog bića u pogledu primjene biologije i medicine o zabrani kloniranja ljudskih bića",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 2/15", "url": ISSUE.format(2, 2015), "file": "issue.pdf", "pages": (264, 265), "untitled": True,
        "start": "Na osnovu člana V", "consent": "1223/14", "stop": "Broj 01-", "preamble": "Države", "closing": "Kao potvrdu toga",
        "part": "@@",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-749-39/15, 26. marta 2015. godine)", "articles": 8,
        "published": published("2/15", "2015-04-09"),
        "notes": [
            TREATY + "It is the protocol of 12 January 1998 (ETS 168) to the Oviedo Convention. Entry 'odluka' is the Presidency's ratification "
             "decision (consent of the Parliamentary Assembly 01,02-05-2-1223/14 of 5 March 2015, in Međunarodni ugovori 1/15). (MH-3088)",
            "In force for BiH since 1 October 2015 by reckoning: signed 31 July 2014, ratification deposited 4 June 2015 (seventh national "
             "report of BiH, rm.coe.int/168075a485), and čl. 5 st. 2 gives the first day of the month after three months. No source was read "
             "that names the day itself.",
            "Source: Bosnian edition in the free PDF of the whole issue, pp. 264-265. The articles have no titles. The closing formula is left out.",
            LISTS]},
    MEDICRIME: {
        "title": "Konvencija Vijeća Evrope o krivotvorenju medicinskih proizvoda i sličnim krivičnim djelima koja predstavljaju prijetnju za javno zdravlje",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 12/20", "url": ISSUE.format(12, 2020), "file": "issue.pdf", "pages": (10, 16), "hung": True, "romans": True, "indent": 19.9,
        "as_printed": {"čl. 21": [2, 3, 4]},
        "start": "Na osnovu člana V", "stop": "Broj 01-", "preamble": "Države članice", "closing": "U potvrdu čega",
        "part": r"Poglavlje [IVX]+",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-1430-33/20, 13. maja 2020. godine)", "articles": 33,
        "published": published("12/20", "2020-08-24"),
        "notes": [
            TREATY + "It is the MEDICRIME Convention of 28 October 2011 (CETS 211). Entry 'odluka' is the Presidency's ratification decision (consent "
             "of the Parliamentary Assembly 01,02-21-1-1768/19 of 23 January 2020, in Međunarodni ugovori 1/20). (MH-3088)",
            "In force for BiH since 1 January 2021: signed 4 December 2015, ratified 18 September 2020 (the Council of Europe's MEDICRIME "
             "page; Dutch treaty database, treaty 012602).",
            "Čl. 5-13 oblige the parties to make acts criminal offences and to set sanctions, čl. 10 to establish jurisdiction; čl. 15-22 "
             "bind the authorities that prosecute, supervise and cooperate.",
            "Source: Bosnian edition in the free PDF of the whole issue, pp. 10-16. The gazette numbers the paragraphs of čl. 21 from 2 to 4,"
             " without a 1: compare the English text before a finding rests on it. Slips of the print are kept (čl. 33 tačka f cites 'član "
             "46.'; the Convention has 33 articles). Spaces lost between two words are restored by a list in the recipe. The closing formula "
             "is left out.",
            "The print departs from the English text (read in an unofficial copy, en.wikisource.org; the Council of Europe's site refused "
             "automated requests): in čl. 5-10 each party 'treba da razmotri usvajanje' (should consider adopting) measures, in English it "
             "'shall take the necessary legislative and other measures'; čl. 5 st. 2 extends the offence to 'istekli rok' (expired term), "
             "in English to 'any adulteration'; čl. 17 st. 2 'će osigurati', in English 'shall endeavour to ensure'; čl. 20 st. 1 a "
             "'mogućih naknada', in English 'the possible charges'; čl. 20 st. 3 on legal aid; čl. 21 is complete, its paragraphs printed 2 "
             "to 4 are 1 to 3 in English. (MH-3316)",
            LISTS]},
    TOBACCO: {
        "title": "Okvirna konvencija Svjetske zdravstvene organizacije o kontroli duhana",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 4/09", "url": ISSUE.format(4, 2009), "file": "issue.pdf", "pages": (34, 45), "yu": True, "plain_titles": True, "plain_parts": True, "indent": 14.2,
        "start": "Na osnovu člana V", "stop": "Broj 01-", "preamble": "Potpisnice", "closing": "KAO POTVRDU",
        "part": r"DIO [A-ZČĆŽŠĐ]+:",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-011-839-35/09, 17. marta 2009. godine)", "articles": 38,
        "published": published("4/09", "2009-05-08"),
        "notes": [
            TREATY + "It is the WHO Framework Convention on Tobacco Control of 21 May 2003. Entry 'odluka' is the Presidency's ratification decision, "
             "item 49 of the issue (consent of the Parliamentary Assembly 312/09 of 26 February 2009, in Međunarodni ugovori 2/09). (MH-3088)",
            "In force for BiH since 8 October 2009, 90 days after its deposit on 10 July 2009 (United Nations Treaty Collection, IX-4; Dutch "
             "treaty database, treaty 010032). The time limits that run from entry into force for a party end for BiH on: čl. 11 st. 1 "
             "(packaging, three years) 8 October 2012; čl. 13 st. 2 and 3 (advertising, five years) 8 October 2014.",
            "Čl. 5, 6, 8-16, 19 and 21 bind a legislator or an authority; many of them only 'po potrebi' or within national law. Its "
             "protocol: corpus act protokol-o-uklanjanju-nezakonite-trgovine-duhanskim-proizvodima.",
            "Source: Bosnian edition in the free PDF of the whole issue, pp. 34-45, in the old YU font; words the text layer splits are "
             "joined by a list in the recipe. Left out, as not part of the treaty: the foreword, Aneks 1 (resolution SZS 56.1), Aneks 2 "
             "(history) and the closing formula. Slips of the print are kept.",
            "The print departs from the English text (treaties.un.org, FCTC_en.pdf): čl. 5 leaves out the English paragraph 4, so its st. "
             "4 and 5 are 5 and 6 in English; čl. 7 names 'članovima 8. i 13', in English Articles 8 to 13; čl. 13 st. 3 has the time limit "
             "of five years, which the English paragraph does not have; čl. 16 st. 1 'na granici punoljetnosti', in English 'or eighteen'; "
             "čl. 16 st. 7 forbids sales to minors ('licima'), in English sales by them; čl. 21 st. 1 e leaves out 13.3. (MH-3316)",
            LISTS]},
    ILLICIT: {
        "title": "Protokol o uklanjanju nezakonite trgovine duhanskim proizvodima",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 10/26", "url": ISSUE.format(10, 2026), "file": "issue.pdf", "pages": (1, 18), "plain_titles": True, "plain_parts": True, "indent": 19.8, "smallest": 8,
        "as_printed": {"čl. 8": [1, 2, 3, 4, 4, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]},
        "start": "Na osnovu člana V", "stop": "Broj 01-", "preamble": "Strane ovog protokola", "closing": "Prilog 1", "skip": 200,
        "part": r"DIO [IVX]+",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-2342-32/26, 3. septembra 2026. godine)", "articles": 47,
        "published": published("10/26", "2026-10-05"),
        "notes": [
            TREATY + "It is the protocol of 12 November 2012 to the WHO Framework Convention on Tobacco Control (corpus act "
             "okvirna-konvencija-svjetske-zdravstvene-organizacije-o-kontroli-duhana). Entry 'odluka' is the Presidency's ratification "
             "decision (consent of the Parliamentary Assembly 01,02-21-1-1299/26 of 30 June 2026, in Međunarodni ugovori 5/26). (MH-3088)",
            "NOT YET IN FORCE for BiH on 2026-12-29: accession deposited 5 November 2026, in force from 3 February 2027 (United Nations "
             "Treaty Collection, IX-4-a; Dutch treaty database, treaty 012149). A finding on a conflict with it may be made only for the time "
             "from 3 February 2027. Time limits run from entry into force for the party (čl. 8 st. 3: five and ten years; čl. 12 st. 1: three "
             "years).",
            "Čl. 4-19 and 26-31 bind a legislator or an authority: licences (6), customer checks (7), tracking (8), records (9), free zones "
             "(12), offences and sanctions (14-16), jurisdiction (26), legal assistance (29), extradition (30).",
            "Source: Bosnian edition in the free PDF of the whole issue, pp. 1-18. The gazette numbers paragraph 4 of čl. 8 as 4.1, 4.2 and "
             "4.3: each stands as a paragraph. Footnotes stand in the text in brackets, '[fusnota 1: …]'. Left out: the WHO's front matter, "
             "foreword and contents, the closing formula and Prilog 1-4 (the decision of the Conference of the Parties, history, articles of "
             "the Framework Convention), which are not part of the protocol, and a stray title line printed before čl. 14 st. 4. 'Okvirne "
             "ncije' in čl. 3 is the print's slip.",
            "Compared with the English text (Official Journal of the EU L 268, 1 October 2016, p. 10; čl. 1-31 and 36) the print agrees "
             "except: čl. 6 st. 3 b the application's information 'uključuju' the points, in English it 'should include' them; čl. 8 st. 8 "
             "'prema stavu 9', in English 'subject to paragraph 9'; čl. 21 st. 1 a 'dozvola' for licences and e 'broju predmeta' for 'case "
             "reference information'; čl. 29 st. 14 b leaves out 'security' among the grounds of refusal; čl. 36 st. 7 'mogu zatražiti', in "
             "English 'may require'. (MH-3318)",
            LISTS]},
    WATER: {
        "title": "Protokol o vodi i zdravlju uz Konvenciju o zaštiti i korištenju prekograničnih vodotokova i međunarodnih jezera iz 1992.",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 7/10", "url": "https://aarhus.ba/sarajevo/images/docs/Protokol_voda_i_zdravlje.pdf", "file": "protokol.pdf", "pages": (1, 23),
        "lead": 13.8, "flush": True, "start": "PROTOKOL O VODI", "stop": "@@", "preamble": "Strane ovog", "closing": "U POVODU NAVEDENOG",
        "part": "@@", "articles": 26,
        "published": {"issue": "Međunarodni ugovori 7/10", "date": "2010-07-29",
                      "source": "the act list of the issue on sluzbenilist.ba (MH-3088); the issue itself is not free"},
        "notes": [
            TREATY + "It is the protocol of London, 17 June 1999, to the Helsinki water convention of 1992. Ratified by the Presidency's decision "
             "01-05-1-2019-31/10 of 7 July 2010 in Međunarodni ugovori 7/10 (act page sluzbenilist.ba/page/akt/GnipcUK3BrU=, which has the "
             "decision and not the protocol, so there is no entry 'odluka'); the consent of the Parliamentary Assembly is in 9/10. (MH-3088)",
            "In force for BiH since 11 January 2012, 90 days after its deposit on 13 October 2011 (United Nations Treaty Collection, "
             "XXVII-5-a; Dutch treaty database, treaty 009183). The time limits end for BiH on: čl. 6 st. 3 (targets, two years) 11 January "
             "2014; čl. 8 st. 3 (surveillance and early warning, three years) 11 January 2015.",
            "The text is NOT the gazette's: the PDF of 7/10 is not free. It is a Bosnian translation on the site of the Aarhus Centre in "
             "Sarajevo, which names no gazette; the ministry's copy of the same title (mvteo.gov.ba) could not be reached. Compare the wording"
             " with the English text, or with the gazette if it becomes readable, before a finding is certified on it.",
            "Čl. 4-10 bind a legislator or an authority: measures (4), targets and dates (6), data and reports (7), surveillance and plans "
             "(8), public information (10). Slips of the copy are kept ('koncenzusom', 'ditektno'); the closing formula is left out.",
            "Compared with the English text (UNECE, MP.WAT/2000/1 of 18 October 1999; čl. 1-15) the copy departs from it: čl. 2 st. 1 'tom "
             "bolešću', in English 'by the condition … of any waters'; čl. 4 st. 1 'odgovarajuće mjere' and st. 2 'sve potrebne mjere', "
             "both in English 'all appropriate measures'; čl. 4 st. 2 d 'odgovarajućih' for 'sufficient' safeguards; čl. 5 'moraju "
             "poštivati', in English 'shall be guided by'; čl. 5 g 'najpovoljnija' for 'most acceptable and sustainable'; čl. 8 st. 1 'na "
             "prikladan način' for 'as appropriate'; čl. 8 st. 2 other emergencies, in English 'other matters'; čl. 13 st. 2 leaves out "
             "'which are transboundary impacts'. (MH-3318)",
            LISTS]},
    IHR: {
        "title": "Međunarodni zdravstveni propisi (2005)",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 8/09", "url": ISSUE.format(8, 2009), "file": "issue.pdf", "pages": (110, 145), "yu": True, "hung": True, "lead": 9.0,
        "titled": True, "plain_parts": True, "indent": 14.2, "no_preamble": True, "annexes": "state-medjunarodni-zdravstveni-propisi-aneksi-8-09.txt",
        "start": "Na osnovu člana V", "consent": "372/09", "stop": "Broj 01-", "preamble": "DIO I. -",
        "part": r"DIO [IVX]+\. -|Poglavlje [IVX]+\. -", "chapter": "Poglavlje",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-011-1970-22/09, 27. jula 2009. godine)", "articles": 66,
        "published": published("8/09", "2009-09-03", "MH-3320"), "as_printed": {"Aneks 1": [1, 2, 3, 4, 5, 6, 1, 2], "Aneks 4": [1, 2, 1, 2]},
        "notes": [
            TREATY + "It is the International Health Regulations (2005), adopted by the World Health Assembly on 23 May 2005 (WHA58.3). Entry 'odluka' is "
             "the Presidency's ratification decision (consent of the Parliamentary Assembly 372/09 of 18 June 2009, in Međunarodni ugovori 6/09). (MH-3320)",
            "In force for BiH since 15 June 2007, before the ratification was decided and printed: the Regulations bind a member of the WHO that does not "
             "reject them in time (čl. 59). Source: WHO, IHR (2005) as amended in 2014, 2022 and 2024, Appendix 1, as at 19 June 2026. Time limits by "
             "reckoning from that day: Aneks 1 dio A st. 2 (assessment, two years) 15 June 2009; čl. 5 st. 1 and čl. 13 st. 1 (core capacities, "
             "five years) 15 June 2012, extensions apart.",
            "THIS IS THE 2005 TEXT, NO LONGER THE ONE IN FORCE. By the same Appendix 1 the amendments are in force for BiH: Aneks 7 (WHA67.13) since "
             "11 July 2016; čl. 55, 59, 61, 62, 63 (WHA75.12) since 31 May 2024; čl. 1-6, 8, 10-13, 15-21, 23, 24, 27, 28, 35, 37, 43-45, 48, 49, 54, "
             "new Articles 44 bis and 54 bis, and Aneksi 1-4, 6, 8 (WHA77.17) since 19 September 2025. Unchanged: čl. 7, 9, 14, 22, 25, 26, 29-34, 36, 38-42, "
             "46, 47, 50-53, 56-58, 60, 64-66, Aneks 5. In Aneks 9 the WHO's edition has the newer form of the "
             "International Civil Aviation Organization, in force since 15 July 2007. No amendment is printed in the act lists of Međunarodni ugovori to 2026, and no official "
             "Bosnian translation was found. Read the changed provisions in the WHO's English text "
             "(apps.who.int/gb/bd/pdf_files/IHR_2014-2022-2024-en.pdf) before a norm or a finding rests on them; main changes: corpus/notes/state--health.md.",
            "Source: Bosnian edition in the free PDF of the whole issue, pp. 110-145, in the old YU font. Aneksi 1-9 (pp. 125-144) are printed as "
             "images and were transcribed by hand (scripts/corpus/transcribed/state-medjunarodni-zdravstveni-propisi-aneksi-8-09.txt): ___ is a "
             "blank to fill in, ' | ' parts the cells of a table, '-' is an empty cell, [a] or [1] a footnote mark. The authentic texts are Arabic, "
             "Chinese, English, French, Russian and Spanish (čl. 66), not the Bosnian one.",
            "The print departs from the English text (WHA58.3), kept as printed: čl. 39 st. 6 lets the authority issue the exemption certificate 'ako nije "
             "zadovoljan' that the ship is free of infection, in English 'if it is satisfied'; čl. 62 st. 5 deems a reservation accepted if a third of the "
             "states object, in English unless they do; čl. 45 st. 2 d 'ne budu duži', in English 'not kept longer'; čl. 43 st. 3 leaves out conveyances; "
             "Aneks 1 B st. 2 b leaves out laboratories and the analysis of samples; Aneks 5 st. 1 'dezinfekcija', in English disinsection; Aneks 7 st. 2 c "
             "'moraju se primjenjivati', in English 'may be applied'. Other slips ('aerodrome', 'reackije', 'Propipsa', 'navedebug') are kept.",
            LISTS.replace("Amendments and denunciation: none in", "Amendments and denunciation: none printed in").replace("2001-2026 (read 2026-12-29)", "2005-2026 (read 2027-01-02)").replace("2002: 9; 2003: 6; ", "")]},
}

FIXES: dict[str, list[tuple[str, str, int]]] = {
    BIOMED: [
        ("med i - cine", "medicine", 1),
        ("med i cine", "medicine", 9),
        ("MED I CINE", "MEDICINE", 1),
        ("stu pa ", "stupa ", 9),
        ("in stru ment", "instrument", 1),
        ("in vi tro", "in vitro", 2)],
    RESEARCH: [
        ("med i cine", "medicine", 2),
        ("in vi tro", "in vitro", 1),
        ("mon i tor ing", "monitoring", 1),
        ("min i - mum", "minimum", 1),
        ("min i mum", "minimum", 1),
        ("pro ce - dure", "procedure", 1)],
    CLONING: [],
    MEDICRIME: [
        ("odnosnečlanice ,", "odnosne članice,", 1),
        ("zamoljenečlanice ,", "zamoljene članice,", 1),
        ("svogdomaćeg", "svog domaćeg", 1),
        ("preduzetineophodne", "preduzeti neophodne", 1),
        ("kažnjivaefikasnim", "kažnjiva efikasnim", 1)],
    TOBACCO: [
        ("stu pa ", "stupa ", 5),
        ("prob lem", "problem", 1),
        ("pe riod", "period", 3),
        ("stan - dard", "standard", 1),
        ("stan dard", "standard", 1),
        ("sta tus", "status", 2),
        ("među - narodnim", "međunarodnim", 1),
        ("tekstu - alne", "tekstualne", 1),
        ("ogla ša - vanja", "oglašavanja", 1),
        ("zakono - davne", "zakonodavne", 1),
        ("for - malnog", "formalnog", 1),
        ("al ter na tive", "alternative", 1),
        ("min i mum", "minimum", 1),
        ("Orig i nal", "Original", 1),
        ("au tom ata", "automata", 2),
        ("\"Regionalna organizacija za ekonomsku integraciju\"\noznačava", "\"Regionalna organizacija za ekonomsku integraciju\" označava", 1)],
    ILLICIT: [
        ("proizvodnog procesa\ue0001\ue001.", "proizvodnog procesa [fusnota 1: Strane mogu u tu svrhu uključiti upućivanje na Harmonizirani sistem terminologije i brojčanog označavanja robe Svjetske carinske organizacije, gdje je to primjenjivo.].", 1),
        ("tim pitanjima\ue0002\ue001.", "tim pitanjima [fusnota 2: Prema potrebi, nacionalni ili domaći, odnosi se jednako na organizacije za regionalnu ekonomsku integraciju.].", 1),
        ("u sigurnoj\ue0001\ue001 razmjeni", "u sigurnoj [fusnota 1: Sigurna razmjena informacija između dviju strana otporna je na presretanje i neovlašteno mijenjanje (krivotvorenje). Drugim riječima, informacije razmijenjene između dviju strana ne može pročitati ili izmijeniti treća strana.] razmjeni", 1),
        ("učestvovalа", "učestvovala", 1),
        ("\nProtokol o uklanjanju nezakonite trgovine duhanskim proizvodima 4. Kako", "\n4. Kako", 1)],
    IHR: [
        ('države-potpisnice; "lični podaci"', 'države-potpisnice;\n"lični podaci"', 1),
        ("iz potparagrafa (b); te (b) u slučaju broda", "iz potparagrafa (b); te\n(b) u slučaju broda", 1),
        ("akoganabroduima", "ako ga na brodu ima", 1), ("državepotpisnice", "države-potpisnice", 1), ("obaveznuu odnosu", "obaveznu u odnosu", 1),
        ("SvakadržavakojaniječlanicaSZOakojajepostala", "Svaka država koja nije članica SZO a koja je postala", 1)],
    WATER: [
        ("SАRADNJA", "SARADNJA", 1),
        ("te n) Pri", "te\nn) Pri", 1),
        ("ili c) Ako", "ili\nc) Ako", 1),
        ("budućih generacija ;", "budućih generacija;", 1)],
}

BREAKS = {
    TOBACCO: ["3. Potpisnice obezbjeđuju stope"],
    ILLICIT: ["4.1 Kako bi", "4.2 Informacije iz", "4.3 Ako informacije", "4. Kako bi se poboljšala"],
    WATER: ["Primajući na znanje Konvenciju o procjeni"],
}
