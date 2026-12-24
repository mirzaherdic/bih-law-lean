"""Notes and ended articles of fbih_social_protection.py (MH-1536)."""


def numbers(first: int, last: int) -> list[str]:
    return [str(n) for n in range(first, last + 1)]


LAW = ("Zakona o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom")
FOSTER = "Danom početka primjene ovog zakona prestaju se primjenjivati odredbe člana 19. stav (1) tačka 3. i čl. od 31. do 40. " + LAW + "."
FAMILIES = ("Danom početka primjene ovoga zakona prestaje primjena odredbi iz čl. 87-96. Zakona o osnovama socijalne zaštite, zaštite "
            "civilnih žrtava rata i zaštite porodica sa djecom (\"Službene novine Federacije BiH\", br. 36/99, 54/04, 39/06, 14/09, "
            "45/16 i 40/18) i člana 53. Zakona o hraniteljstvu …")
VICTIMS = ("Danom stupanja na snagu ovog zakona, prestaje primjena odredbi: član 1. stav (1) tač. 4. i 5., st. (2), (3) i (4), član 7. "
           "(u odnosu na civilne žrtve rata), čl. 54. do 65., član 65a, čl. 66. i 67., čl. 69. do 76., član 76a, čl. 77. do 79., čl. "
           "79a i 79b, član 80., član 80a, čl. 81. do 85. " + LAW + " (\"Službene novine Federacije BiH\", br. 36/99, 54/04, 39/06, "
           "14/09, 45/16 i 40/18).")
DISABLED = ("Danom stupanja na snagu ovog zakona, prestaje primjena odredaba čl. 18a., 18b., 18c.,18d., 18e., 18f., 18g., 18h., 18i., "
            "18j., 18k., 18l., 18lj., 18m., 18n.,18nj., 18o. i 18p. " + LAW + " (\"Službene novine Federacije BiH\", br. 36/99, "
            "54/04, 14/09, 39/06, 45/16, 40/18 i 16/23).")
# (the provision that ended them, its words, the articles)
ENDED = [
    ("39/06 čl. 17", 'Podnaslov: "e) DODATAK NA DJECU" i član 68., brišu se.', ["68"]),
    ("39/06 čl. 29", "Član 86. briše se.", ["86"]),
    ("14/09 čl. 10", "Član 18.lj se briše.", ["18lj"]),
    ("14/09 čl. 18", "Član 70. se briše.", ["70"]),
    ("19/17 čl. 59", FOSTER, numbers(31, 40)),
    ("52/22 čl. 49", FAMILIES, numbers(87, 96)),
    ("60/23 čl. 57", VICTIMS, numbers(54, 65) + ["65a", "66", "67", "69"] + numbers(71, 76) + ["76a", "77", "78", "79", "79a",
                                                                                          "79b", "80", "80a"] + numbers(81, 85)),
    ("13/25 čl. 53", DISABLED, ["18" + x for x in "a b c d e f g h i j k l m n nj o p".split()]),
]

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 36/99 (6. 9. 1999), in force on the eighth day after "
    "publication (čl. 109). Amended by 54/04, 39/06, 14/09, 45/16, 40/18 and 16/23.",
    "WHAT STILL APPLIES (read 2026-12-24, MH-1536). In force: I (čl. 1-10), II (čl. 11-30 and 41-53, without čl. 18a-18p), V (čl. 97), "
    "VI (čl. 98-100) and VII (čl. 101-109). Ended by later federal laws, which say that these provisions 'prestaju se primjenjivati' or "
    "that their application ends: čl. 19 st. 1 item 3 and čl. 31-40, placement in another family (Zakon o hraniteljstvu 19/17 čl. 59, from "
    "the start of its application, twelve months after it entered into force: čl. 61); čl. 87-96, families with children, the whole of IV "
    "(Zakon o materijalnoj podršci porodicama s djecom 52/22 čl. 49, from the start of its application); čl. 54-67, 69, 71-85 with 65a, "
    "76a, 79a, 79b and 80a, civilian victims of war, the rest of III (Zakon o zaštiti civilnih žrtava rata 60/23 čl. 57, from its entry "
    "into force); čl. 18a-18p, persons with disabilities (Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa "
    "invaliditetom 13/25 čl. 53, from its entry into force). Deleted by amending laws: čl. 68 and 86 (39/06), čl. 18lj and 70 (14/09). The "
    "ended articles are empty here and listed in 'repealed' with the words that ended them; their text as amended up to then can be "
    "rebuilt with amend.py from the edit list, without its last edits.",
    "60/23 čl. 57 names 'član 1. stav (1) tač. 4. i 5., st. (2), (3) i (4)'. Čl. 1 has one paragraph; its items 4 and 5 (civilian victims, "
    "families with children) are marked '(ne primjenjuje se)'. The paragraphs (2) to (4) exist in čl. 5, not in čl. 1, and there define the "
    "family of a civilian victim of war; čl. 5 is kept whole, because the clause does not name it. The same clause ends čl. 7 only 'u odnosu na "
    "civilne žrtve rata'; čl. 7 is kept whole.",
    "Provisions that remain but refer to ended ones: čl. 6 st. 2 (child allowance), 26 st. 2 (allowance under čl. 18a ff.), 97 st. 2-5 "
    "(rights of čl. 58), 98 st. 1 (čl. 35), 99 (čl. 95), 100 (čl. 37), 106.",
    "Base text: the Bosnian page of the Government of FBiH's old register of laws (Wayback Machine, snapshot of 1. 5. 2009), its copy of the "
    "law as published, not a gazette page. It prints no diacritics. They were restored (MH-1536) from the frequency of each word in the "
    "corpus and in the student edition of the Faculty of Law of the University of Sarajevo, every ambiguous word by hand, and the result read "
    "as a whole; the script checks that without diacritics it is the page word for word. A retyped Croatian copy of the 1999 law (the PDF "
    "below) was used to check misprints.",
    "54/04, 39/06, 14/09 and 40/18: gazette pages in a PDF on the site of the municipality Centar Sarajevo, byte for byte the file on the site of the "
    "Federal Ministry of Labour and Social Policy (read 2026-12-24). It has 45/16 only in Croatian, so that law is taken from the Government's "
    "Bosnian page. 16/23 is the Parliament's text of the law as adopted (applied from 1. 4. 2023); its gazette page was not read.",
    "Provisions of the amending laws that are not in this text: 39/06 čl. 31-34 and 36 (read in MH-1569, not ingested: costs, transitional "
    "decisions, returnees and bylaws for civilian victims of war, whose rights now rest on 60/23); 14/09 čl. 13 and 20-28, an act of their "
    "own since MH-1569 (fbih/zakon-o-izmjenama-i-dopunama-zakona-o-osnovama-socijalne-zastite-…-14-09): among them čl. 24 (a right lasts while "
    "its conditions do; the beneficiary reports a change within 15 days) and 25 (repayment of amounts not due). The fine of čl. 98a for "
    "breach of 'člana 24. ovog Zakona' fits čl. 24 of 14/09, not čl. 24 of this law, which is about medical commissions.",
    "39/06 čl. 35 (words replaced throughout: 'tjelesno oštećenje' by 'oštećenje organizma', 'invalid' by 'civilna žrtva rata') and 54/04 čl. 2 "
    "('invalidska udruženja' by 'udruženja lica sa invaliditetom') are applied word by word where the text had the word.",
    "Act lists of Službene novine FBiH 1999-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-24): no other amending act. Not "
    "conclusive: 2012/072, 2018/090, 2019/059 and 061, 2022/004 and 005. The Constitutional Court of BiH decided on the former čl. 18d st. 4 "
    "in case U 9/12 (the decision was not read); 40/18 čl. 1 deleted that paragraph.",
    "Kept as published: čl. 14 'lica u fizičkom i psihičkom razvoju' (the Croatian copy has 'ometene'), čl. 16 'bez porodičnog stanja' (čl. 12: "
    "'staranja'), čl. 23 'narad', čl. 29 'radne sposobnosti' (Croatian: 'nesposobnosti'), čl. 43 'odpuštanje' and 'usluge korisnika', čl. 44 'ili rad "
    "primjene', čl. 46 'osvariti' and 'smatra se savjetodavnim rad', čl. 98 'u tom obliku' (Croatian: 'obimu') and 'smjesti lice i drugu porodicu', "
    "čl. 104 'druge oce akte'. One missing space was put in ('novčanihprimanja').",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana').",
]
