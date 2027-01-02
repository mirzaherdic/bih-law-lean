"""The treaties aml_treaties.py ingests: where each is printed, how it numbers, its notes and its word fixes (MH-3138)."""
import re

ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=7&GodinaIzdanja={}"
TREATY = "This is an international treaty: it stands under the legal order that ratified it, with rank 'law' (corpus/README.md, MH-244). "
LISTS = ("Amendments and denunciation: the act lists of Međunarodni ugovori 2001-2026 (gazette_toc.py, title words PRANJ, TERORI, ODUZIMANJ, ZAPLJEN; "
         "read 2027-01-01) name none; issues not checked: 2002: 9; 2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9.")
UN = "medjunarodna-konvencija-o-suzbijanju-finansiranja-terorizma"
COE141 = "konvencija-o-pranju-traganju-privremenom-oduzimanju-i-oduzimanju-prihoda-stecenog-krivicnim-djelom"
COE198 = "konvencija-vijeca-evrope-o-pranju-novca-otkrivanju-privremenom-oduzimanju-i-konfiskaciji-dobiti-stecene-kriminalnim-radnjama-i-o-finansiranju-terorizma"
KEEP_HYPHEN = re.compile(r"(?:\b[Dd]ržav(?:a|e|i|u|ama|om)|\b[Ff]inansijsko)-$")


def published(issue: str, date: str) -> dict:
    return {"issue": f"Međunarodni ugovori {issue}", "date": date, "source": "the header of the issue's pages (sluzbenilist.ba PDF, MH-3138)"}


ACTS = {
    UN: {
        "title": "Međunarodna konvencija o suzbijanju finansiranja terorizma",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 3/03", "url": ISSUE.format(3, 2003), "pages": (13, 22), "articles": 28, "untitled": True, "as_printed": {"čl. 1": [1, 2, 3]},
        "number": re.compile(r"(\d{1,2})\. ?(?=\D)"), "number_indented": True, "first": 1, "item": re.compile(r"\(([a-z]+)\) "),
        "lines": {"Tekst Konvencije u prijevodu glasi :": "Tekst Konvencije u prijevodu glasi:"}, "preamble": "Države-članice ove",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, 26. marta 2003. godine)", "published": published("3/03", "2003-04-14"),
        "notes": [
            TREATY + "It is the United Nations convention of 9 December 1999. Entry 'odluka' is the Presidency's ratification decision (consent of the "
             "Parliamentary Assembly: PS BiH 11/03 of 25 February 2003, in the same issue). (MH-3138)",
            "In force for BiH since 10 July 2003: signed 11 November 2001, ratified 10 June 2003 (UN Treaty Collection, XVIII-11; Dutch treaty database, treaty "
             "009247). The UN Treaty Collection shows no declaration or reservation of BiH, also none under čl. 7 st. 3 (read 2027-01-01).",
            "Čl. 4 to 8 oblige a party to make the acts of čl. 2 offences, to make legal persons liable, to establish jurisdiction and to freeze and confiscate; "
             "čl. 9 to 17 bind its authorities in prosecution, extradition and assistance; čl. 18 lists preventive duties of financial institutions, "
             "several only to be considered ('razmatraju').",
            "Source: Bosnian edition in the free PDF of the whole issue, pp. 13-18 of the file, in the old YU font. The articles have no titles. Entry 'Aneks' is the list "
             "of treaties of čl. 2 st. 1 (a). Left out: the line on adoption under the title and the closing formula. Spaces the print lost are restored in "
             "four places. Slips of the print are kept ('nadležnostu' in čl. 7, 'stavu .2' in čl. 9, 'stav 1.. alineje' in čl. 8).",
            "The print departs from the English text (treaties.un.org, english-18-11.pdf, read 2027-01-02): čl. 1 st. 2 'pravosudni ili sudski organi', "
             "in English 'the legislature or the judiciary'; čl. 5 st. 1 'smatra odgovornim', in English 'can be held liable' ('to enable … to be held "
             "liable'); čl. 16 st. 1 (a) consent 'u pisanoj formi', in English 'informed consent'; čl. 16 st. 3 'uvjerenjima', in English 'convictions' "
             "(sentences); čl. 18 st. 1 'odgovarajućih mjera', in English 'practicable measures'; čl. 18 st. 1 (b) (ii) 'smjernice', in English "
             "'directors'. (MH-3409)",
            LISTS]},
    COE141: {
        "title": "Konvencija o pranju, traganju, privremenom oduzimanju i oduzimanju prihoda stečenog krivičnim djelom",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 4/06", "url": ISSUE.format(4, 2006), "pages": (11, 18), "articles": 44,
        "number": re.compile(r"(\d{1,2})\. "), "number_indented": False, "first": 1, "item": re.compile(r"([a-z]+)\) "),
        "lines": {"P O G L AV L J E I V.": "POGLAVLJE IV."}, "preamble": "Države članice", "as_printed": {"čl. 18": [2, 3, 4, 5, 6, 7, 8]},
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-011-1773-38/05, 28. decembra 2005. godine)", "published": published("4/06", "2006-04-21"),
        "notes": [
            TREATY + "It is the Council of Europe convention of 8 November 1990 (ETS 141). Entry 'odluka' is the Presidency's ratification decision (consent of the "
             "Parliamentary Assembly: PS BiH 237/05 of 28 November 2005, in Međunarodni ugovori 12/05). (MH-3138)",
            "In force for BiH since 1 July 2004: the Dutch treaty database (treaty 004283, read 2027-01-01) gives a signature without reservation of ratification on "
             "30 March 2004, which binds under čl. 36 st. 1 a). The national ratification of 2005/2006 came later. The only declaration it lists for BiH names the "
             "Ministry of Security as central authority (30 November 2004).",
            "Not replaced as a whole by the convention of 2005 (CETS 198, corpus act konvencija-vijeca-evrope-o-pranju-novca-otkrivanju-privremenom-oduzimanju-i-"
             "konfiskaciji-dobiti-stecene-kriminalnim-radnjama-i-o-finansiranju-terorizma): by its čl. 49 st. 6 that one applies between its own parties since it "
             "entered into force (for BiH 1 May 2008), and this one goes on applying with parties to this one only. No denunciation is shown.",
            "Source: Bosnian edition in the free PDF of the whole issue, pp. 11-18 of the file, in the old YU font. The gazette prints no number on the first paragraph "
             "of čl. 18; the next is 2. Left out: the closing formula. Slips of the print are kept: čl. 36 st. 3 cites 'odredbama člana 1.' where the English text "
             "has 'paragraph 1', and čl. 33 st. 3 cites čl. 11 for information given spontaneously, which is čl. 10.",
            "The print departs from the English text (lagen.nu/coe/141, an unofficial copy, read 2027-01-02) in places a finding could rest on: čl. 4 st. "
             "2 'prihvaća takve … mjere' makes special investigative techniques a duty, in English each party 'shall consider adopting' them; čl. 6 st. 1 "
             "the reservation of constitutional principles stands at the end of point b), in English it introduces points c) and d); čl. 18 st. 3 and st. "
             "4 e) name the law and the territory of the requested party ('stranke kojoj je zahtjev upućen'), in English of the requesting party; čl. 6 "
             "st. 4 'krivična djela', in English 'predicate offences'. Only the English and French texts are authentic. (MH-3409)",
            LISTS]},
    COE198: {
        "title": "Konvencija Vijeća Evrope o pranju novca, otkrivanju, privremenom oduzimanju i konfiskaciji dobiti stečene kriminalnim radnjama i o finansiranju terorizma",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 14/07", "url": ISSUE.format(14, 2007), "pages": (58, 69), "articles": 56,
        "number": re.compile(r"(\d{1,2}) (?=\D)"), "number_indented": False, "first": 1, "item": re.compile(r"([a-z]+) "),
        "preamble": "Države članice", "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, 12. novembra 2007. godine)",
        "published": published("14/07", "2007-12-13"), "notes": [
            TREATY + "It is the Council of Europe convention of 16 May 2005 (Warsaw, CETS 198). Entry 'odluka' is the Presidency's ratification decision (consent of the "
             "Parliamentary Assembly: PS BiH 121/07 of 30 October 2007, in Međunarodni ugovori 12/07). (MH-3138)",
            "In force for BiH since 1 May 2008: signed 19 January 2006, ratified 11 January 2008 (Dutch treaty database, treaty 011299, read 2027-01-01). The only "
             "declaration it lists for BiH names the central authority of čl. 33, the Directorate for Coordination of Police Bodies (21 May 2013).",
            "NOT SETTLED: whether BiH made declarations or reservations under čl. 53 (on čl. 3 st. 4, čl. 9 st. 4 and 6, čl. 46 st. 5, čl. 47 and others). The Dutch "
             "database shows none, while search engines' extracts of reports of the Conference of the Parties point to some; those reports could not be opened. "
             "Settle it before a finding rests on one of these provisions.",
            "Relation to the convention of 1990 (ETS 141, corpus act konvencija-o-pranju-traganju-privremenom-oduzimanju-i-oduzimanju-prihoda-stecenog-krivicnim-"
             "djelom): by čl. 49 st. 6 this one applies between its parties, and the older one with states that are parties to the older one only.",
            "The Aneks is OUT OF DATE: this is the text of 2005. The Committee of Ministers amended it on 22 October 2014, in force for all parties on 25 October 2015 "
             "(čl. 54 st. 6 to 9; English text in the Dutch Tractatenblad 2016, 5). The new list adds racketeering (a), bribery (h), 'including in relation to customs "
             "and excise duties and taxes' to smuggling (p) and a new item q, tax crimes (direct and indirect taxes), so the items after it move by one letter. "
             "No Bosnian text of it was found in the act lists.",
            "The translation departs from the English text (read on lagen.nu/coe/198, an unofficial copy) in places a finding could rest on: čl. 9 st. 3 b 'svjestan' is "
             "'ought to have assumed'; čl. 9 st. 5 'za potencijalnu radnju' is 'for the predicate offence'; čl. 12 st. 2 'povremeno pristup' is access 'on a timely "
             "basis'. Only the English and French texts are authentic.",
            "Source: Bosnian edition in the free PDF of the whole issue, pp. 58-69 of the file, in the old YU font; words the text layer splits are joined by a list in the "
             "recipe. Paragraphs and items carry a number or a letter without a stop ('1 Svaka', 'a imovinu'), as printed. In čl. 9 st. 1 the line 'i, prema ustavnim "
             "principima …' stands between items b and c and so introduces c and d; čl. 47 st. 2 b ends without a stop. Left out: the closing formula. Slips of the print are kept "
             "('izvšiti', 'krivnični', 'imože', 'sekretru').",
            "Further departures from the English text (MH-3409, same copy, read 2027-01-02): čl. 9 st. 1 b 'uništenje', in English 'disposition'; čl. 9 "
             "st. 3 a 'osumnjičen', in English 'suspected'; čl. 9 st. 7 the only prerequisite a party may set is 'da su počinjenja na teritoriji vlastite "
             "države', in English that the act would have been a predicate offence had it occurred domestically; čl. 10 st. 1 leaves out 'acting either "
             "individually or as part of an organ'; čl. 10 st. 2 'po njegovom odobrenju', in English 'under its authority'; čl. 11 only a natural person, "
             "in English 'natural or legal'; čl. 13 st. 2 a ii 'pranjem novca koji je pod zaštitom', in English suspicions are reported 'subject to "
             "safeguard'; čl. 25 st. 2 'prioritet odšteti', in English 'priority consideration to returning'; čl. 37 st. 3 a ii 'izvršan', in English "
             "'enforceable'; čl. 38 st. 1 the requesting party may amend, in English the requested party may ask it to; čl. 39 st. 2 and čl. 45 st. 1 'će "
             "se konsultovati', in English 'shall consider consulting'; čl. 45 st. 2 'oštećena strana', in English the party that is sued; čl. 46 st. 6 "
             "information that would 'narušilo' legitimate interests, in English 'clearly disproportionate to' them; čl. 53 st. 4 b 'član 3.', in English "
             "Article 3, paragraph 4.",
            LISTS]},
}
OWN_LINE = {COE198: ("u cilju borbe protiv pranja novca i finansiranja terorizma;", "Strane će razmotriti proširenje ove odredbe i na račune",
                     "i, prema ustavnim principima", "kao i radi uključenja tog", "ukoliko strana primalac ne izjavi", "U ovoj informaciji ona će obavijestiti generalnog sekretara")}
OPENS = {                                   # lines before a list item that do not end as one usually does
    COE141: ("nezakonit prihod, ili će",),
    COE198: ("ovoga člana primjenjuje", "je počinilac", "akata za namirenje duga iz poreza odnosno", "mjeseci; odnosno",
             "b na listu specificiranih predikatnih radnji, odnosno", "njenog pravnog sistema", "će"),
}
SPLIT = (("stu pa", "stupa", 4), ("prob lem", "problem", 1), ("mon i tor ing", "monitoring", 1), ("(Fi nan - cial Ac tion Task Force on Money Laun der ing", "(Financial Action Task Force on Money Laundering", 1),
         ("pro ce dure", "procedure", 1), ("Pro ce dure", "Procedure", 1), ("sta tus", "status", 1), ("trans fer", "transfer", 1), ("in ab sen tia", "in absentia", 1),
         ("in ab sen - tia", "in absentia", 1), ("(In ter na tional Crim i nal Po lice Or gani - sa tion) - Inter pol", "(International Criminal Police Organisation) - Interpol", 1),
         ("da tum", "datum", 1), ("orig i - nal", "original", 1))
FIXES = {
    UN: (("2.Kada država", "2. Kada država", 1), ("52/165od", "52/165 od", 1), ("1997.godine", "1997. godine", 1), ("(INTER- POL)", "(INTERPOL)", 1)),
    COE141: (("POMOĆUISTRAZI", "POMOĆ U ISTRAZI", 3),),
    COE198: ((",\na or gan nije nadležan", ", a organ nije nadležan", 1), ("or gan", "organ", 4), *SPLIT, ("Finansijsko- obavještajni", "Finansijsko-obavještajni", 3), ("3.ovoga", "3. ovoga", 1), ("stav 4.ove", "stav 4. ove", 1),
             ("cijelosti,primjenjivati", "cijelosti, primjenjivati", 1), ("pristupanje,izjaviti", "pristupanje, izjaviti", 1)),
}
