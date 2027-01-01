"""Notes in meta.json on the acts of rs_bills_cheques.py (MH-3155)."""

TEXT = ("Text: gazette page{} {} of Službeni glasnik Republike Srpske {}, a scan without a text layer that the Ministry of Finance of "
        "RS posted on its page (vladars.net), read in the Wayback Machine and transcribed by eye "
        "(scripts/corpus/transcribed/{}); the file's hash is checked on every build. The signature and the closing formula are left out.")
LISTS = ("Amendments: the act lists of Službeni glasnik Republike Srpske 1992 to 2026 (gazette_toc.py, MH-3155) and the Assembly's list "
         "of laws (from December 2003) name no act that amends, corrects or repeals {}; the Ministry's page of April 2024 lists it "
         "with 32/01 alone. Issues whose list could not be read: corpus/sources/{}.")
SOURCES = "rs--bills-and-cheques.md"
COMPARED = ("Compared word by word with the FBiH law on the same subject (corpus/fbih/{}), which has the same model: every difference "
            "was looked at on the scan. {}")
ONE_ISSUE = "32/01: one gazette issue, no amendment."
SLIPS = "Slips of the print kept as they stand: "

BILL_NOTES = [
    ONE_ISSUE,
    "Закон о меници, Službeni glasnik Republike Srpske 32/01 (14. 7. 2001, No. 846), in force on the eighth day after publication "
    "(čl. 116). The gazette prints the ekavian title and text; later acts and the Ministry cite it as 'Закон о мјеници'.",
    TEXT.format("s", "720 to 730", "32/01", "rs-zakon-o-mjenici-32-01.txt"),
    LISTS.format("this law", SOURCES),
    COMPARED.format("zakon-o-mjenici", "The articles are numbered alike up to čl. 97 only."),
    "Paragraphs carry no numbers, except in čl. 114, where they are printed '1.' and '2.'; elsewhere '1.', '1)' and '-' are list items.",
    SLIPS + "čl. 15 'идносирати'; čl. 17 st. 1 'ток другог'; čl. 26 st. 1 'прихваћена' without its opening quotation mark; čl. 32 "
    "st. 2 'издржава' (for 'изражава'); čl. 42 st. 2 'трасат може одредити' (the FBiH law: 'trasant'); čl. 47 st. 1 'Трасат' (the sense "
    "needs 'трасант'); čl. 57 'ако ако'; čl. 63 'се о потврдити'; čl. 79 st. 2 'став овог закона' without the paragraph's number; čl. 84 "
    "st. 1 'парничну неспособност' (for 'способност'); čl. 94 'против трасата'; čl. 97 'државне'; čl. 104 'ставу' and 'надележни'; "
    "čl. 108 'чињења које'. A rule that turns on one of these words must say so.",
]

CHEQUE_NOTES = [
    ONE_ISSUE,
    "Закон о чеку, Službeni glasnik Republike Srpske 32/01 (14. 7. 2001, No. 845), in force on the eighth day after publication "
    "(čl. 30). Čl. 26 applies named articles of the Закон о меници (corpus/rs/zakon-o-mjenici) to the cheque.",
    TEXT.format("s", "718 to 720", "32/01", "rs-zakon-o-ceku-32-01.txt"),
    LISTS.format("this law", SOURCES),
    COMPARED.format("zakon-o-ceku", "Čl. 15 st. 1 tač. 3 prints forty days for a cheque issued outside Europe, where the FBiH law has sixty."),
    "Paragraphs carry no numbers; '1.' and '1)' are list items.",
    SLIPS + "čl. 7 st. 2 'Трасат који изда чек' (the sense needs 'трасант'); čl. 8 'реминент'; čl. 22 'утрђује'; čl. 26 tač. 2 'садрже', "
    "tač. 11 'застерелости' with 'чл. 81. до 86.' (limitation is čl. 80 to 86 of the Закон о меници), tač. 16 'о остале одредбе'; čl. 27 "
    "'прописи … који важи'. A rule that turns on one of these words must say so.",
]

RULEBOOK_NOTES = [
    "Правилник о обрасцу менице и накнади за посредовање, Službeni glasnik Republike Srpske 55/01 (2. 11. 2001, No. 1341), of the "
    "Minister of Finance under čl. 115 of the Закон о меници (corpus/rs/zakon-o-mjenici); in force on the eighth day after publication.",
    TEXT.format("s", "1129 and 1130", "55/01", "rs-pravilnik-o-obrascu-mjenice-55-01.txt"),
    "Not an official consolidated text: 87/05 (30. 9. 2005, in force the day after publication), 116/08 (11. 12. 2008) and 33/09 "
    "(28. 4. 2009; both in force on the eighth day after publication) applied by amend.py. Their gazette pages, posted by the same "
    "Ministry, have a text layer in an old YU font, decoded by yu_font.py; the layer lacks the quotation marks, restored here around the "
    "gazettes' names. The 2001 text is ekavian ('меница'), the amended articles ijekavian ('мјеница').",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 1992 to 2026 (gazette_toc.py, MH-3155) name no other act that amends "
    "or repeals this rulebook; the Ministry's page of April 2024 lists the same three. Issues whose list could not be read: "
    "corpus/sources/" + SOURCES + ".",
    "Čl. 2 st. 1: the act of 87/05 replaces the number 90 by 70 (grams). Čl. 5 st. 3 still cites čl. 2 and 3, and čl. 8 the fee, as in 2001. "
    "Dots that mark blanks of the form (čl. 3 tač. 5) are written '...'. Čl. 3 tač. 5 keeps the print's unpaired quotation mark after "
    "'Плаћање'.",
]
