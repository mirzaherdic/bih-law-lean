"""Notes for meta.json of the acts built by brcko_elections.py (MH-2869)."""

REGISTER = ("the Assembly's register of laws (skupstinabd.ba), Bosnian edition, read 2026-12-29; its Croatian and Serbian folders name no later act. "
            "The District's gazette has no free act lists, so an act the register lacks cannot be excluded.")
UNREAD = " The gazette pages were not read: the gazette numbers are those of the register's file names and of the citations in the amending acts."

NOTES = {
    "elections": [
        "Election law of the Brčko District of BiH: Aneks II of the Supervisor's order of 6 May 2008, Službeni glasnik Brčko distrikta BiH 17/08 of 13 May 2008. The heading of the annex says "
        "'koji stupa na snagu 6. maja 2008. godine'; no article sets the day of entry into force. It repealed the election law 20/03 (čl. 10.1).",
        "Not an official consolidated text: 17/08 with 43/08 (Aneks I of the Supervisor's order of 24 October 2008) and 49/18 (30 October 2018, 01-02-463/18, gazette of 1 November 2018, in force on the "
        "next day). Text: " + REGISTER,
        "Checked against the gazette: scans of 17/08 (pages 561-565) and 49/18 on izbori.ba, read as images; the izbori.ba copy of 43/08 is a scan of the annex and has the same five articles as the register's. "
        "43/08 has no article on its entry into force, and the day of its publication is not known.",
        "How 43/08 was read: čl. 3 replaces words 'u članu 2.2, stavu 2' that stand only in st. 1 (the Croatian edition names the same paragraph); the change is made in st. 1, where the words are. Its new words "
        "'Centralne izborne komisija BiH' are kept as printed. In čl. 2.4 the items after the deleted item 3 are renumbered 3 to 11.",
        "Articles are numbered per chapter ('Član 1.1') and keep these numbers. The file's fonts name no encoding for č, ć, đ and Č; these letters were read in context and against the gazette page. Lines the file "
        "breaks inside a paragraph are joined as the gazette prints them (čl. 1.1, 4.1, 5.1, 6.1, 6.2, 8.3).",
        "Printed as in the source: 'Distikta' (čl. 6.1 st. 1), 'moraju biti upisan' (čl. 4.3 st. 1 tač. a), 'BiH; i:' (čl. 2.4), 'trideset jednog (31) zastupnika' (čl. 8.1 st. 1), 'članovima 6.4 i 6.6. Izbornog zakona BiH' (čl. 6.1 st. 2).",
        "Not searched: decisions of the Constitutional Court of BiH on this law.",
    ],
    "organisations": [
        "Law of the Assembly of the Brčko District of BiH of 29 August 2002 (0-02-022-213/02), Službeni glasnik Brčko distrikta BiH 12/02, in force on the eighth day after publication (čl. 34): 3 October 2002 according to "
        "the Assembly's unofficial consolidated version. Founding, registration, prohibition and dissolution of political organisations with their seat in the District.",
        "Not an official consolidated text: 12/02 with 19/07 and 2/08, in force on 17 July 2007 and 20 February 2008 according to the same version. Text: " + REGISTER + UNREAD,
        "Compared by reading with the Assembly's unofficial consolidated version in the same folder: the amendments are made at the same places. That version prints čl. 26 as one paragraph; 19/07 čl. 5 prints two, kept here.",
        "Paragraphs have no numbers and are cited by position ('stavova 1. i 2. ovog člana'); each is one entry. The sentence after the colon in čl. 18 is an entry of its own.",
        "The file draws č, ć, đ, š, ž as outlines; they were read by scripts/corpus/win2pdf.py, and the whole text was read against the page images.",
        "Printed as in the source: 'člana 23. stav 1.' (čl. 31), though čl. 23 has one paragraph and sets no duty; 'odredbama od 24. do 26. ovog zakona' (čl. 32 st. 3).",
        "Not searched: decisions of the Constitutional Court of BiH on this law; the rules of the Judicial Commission on the register (čl. 16 st. 3).",
    ],
    "financing": [
        "Law of the Assembly of the Brčko District of BiH of 28 July 2004, Službeni glasnik Brčko distrikta BiH 29/04, in force on the eighth day after publication; čl. 8 and 9 applied from 1 January 2005 (čl. 14). "
        "Money for political parties from the District's budget.",
        "Not an official consolidated text: 29/04 with 14/07 (5 May 2007, 0-02-022-53/07, in force on the day it was adopted) and 19/07 (in force on the eighth day after publication). Text: " + REGISTER + UNREAD,
        "How 14/07 was read: čl. 2 ('U članu 4, stavu 1, tačka 2, 8, 10 i 13') cannot mean items 8, 10 and 13 of čl. 4, which has two items; its words are added after 'redovan rad političkih stranaka' in čl. 4 tač. 2 and in "
        "čl. 8, 10 and 13, each of which has these words once. čl. 11 has them too and is not named, so it stays. 'zastupnički klubova' is printed so.",
        "19/07 names only 29/04 as the text it amends, not 14/07; its one change is to čl. 12, which 14/07 left alone.",
        "čl. 1 st. 2 and 13 cite the state law on financing political parties 22/00 and the state election law with its amendments up to 20/04, as printed.",
        "The file draws č, ć, đ, š, ž as outlines; they were read by scripts/corpus/win2pdf.py, and the whole text was read through.",
        "Not searched: decisions of the Constitutional Court of BiH on this law.",
    ],
    "immunity": [
        "Law of the Assembly of the Brčko District of BiH of 13 December 2002 (0-02-022-326/02), Službeni glasnik Brčko distrikta BiH 2/03. Immunity of the deputies (criminal and civil) and of the mayor (civil) for acts within their duties, decided by the Appellate Court.",
        "Text: the Assembly's register, whose folder for this law holds this one file, so no amendment is known. It is " + REGISTER + UNREAD,
        "čl. 9 lets the law enter into force on the eighth day after publication 'u Službenom glasniku Bosne i Hercegovine', as printed, not the District's gazette. Whether it was published there was not checked.",
        "Paragraphs have no numbers and are cited by position ('iz stava 1 član 3'); each is one entry. The title page's name is 'Zakon o imunitetu Brčko distrikta Bosne i Hercegovine', the act's own title 'Zakon o imunitetu'.",
        "Printed as in the source: the title of čl. 3 with one closing parenthesis too few. The heading 'član 1' is printed in lower case.",
        "The file draws č, ć, đ, š, ž as outlines; they were read by scripts/corpus/win2pdf.py ('građanske' in the title of čl. 3 set right by hand), and the whole text was read through.",
        "Not searched: decisions of the Constitutional Court of BiH on this law; the procedural rules of the Judicial Commission (čl. 6 and 7).",
    ],
    "deputies": [
        "Law on the deputies of the Assembly of the Brčko District of BiH. Base text: the consolidated text the Assembly's Legislative Commission established on 21 February 2018 (01.3.-05-229/18), Službeni glasnik Brčko distrikta BiH 6/18, "
        "of 29/04 with 19/07, 2/08, 17/08, 1/09, 27/14 and 52/17. The law has been in force since 7 September 2004 (čl. 18).",
        "Applied here, so this text as a whole is not official: 8/19 (18 March 2019, 01-02-566/19) and 10/19 (24 April 2019, 01-02-601/19), both applied from 1 July 2019, and 21/22 (22 June 2022, 01-02-2948/22). They entered into "
        "force on 4 April 2019, 8 May 2019 and 1 July 2022 according to the Assembly's unofficial consolidated version. Text: " + REGISTER + UNREAD,
        "21/22 names the amendment of April 2019 as '9/19'; the register's file name and the unofficial version have 10/19, used here.",
        "Compared by reading with the unofficial version: the amendments are made at the same places. It also adds the days of entry into force of 8/19, 10/19 and 21/22 to čl. 18; no amending act does, so they are left out.",
        "8/19 čl. 2 replaced the transitional allowance of čl. 15 by a supplement for years of service, and čl. 3 deleted čl. 18 (transitional rule) and renumbered čl. 19 as 18.",
        "The amending acts call the law 'Zakon o zastupnicima' (8/19 čl. 1) and 'Zakon o poslanicima'; the register's folder is named after the first, the act after the second.",
        "Printed as in the source: 'ostvaruju prvo' (čl. 16a st. 1), 'oragnima' and 'izvrsenje' (čl. 6 st. 3). The letterhead the file prints inside čl. 3 is left out.",
        "Not searched: decisions of the Constitutional Court of BiH on this law.",
    ],
}
