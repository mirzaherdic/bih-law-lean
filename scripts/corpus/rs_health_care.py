#!/usr/bin/env python3
"""Ingests the RS Zakon o zdravstvenoj zaštiti (roadmap phase 4, health insurance sweep, stage 1; MH-342, the RS health
care law left over from MH-123, where it sets insurance rights).

  python3 scripts/corpus/rs_health_care.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the RS Zakon o
obaveznom zdravstvenom osiguranju is (rs_health_insurance.py), by rs_education.build: the National Assembly's adopted Latin
text of 57/22 (narodnaskupstinars.net, DOCX in a ZIP) is split, compared word by word with the gazette page, then with
case and punctuation too ("strict"), and corrected to its wording, and the amending laws 62/25 and 59/26 are applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-zdravstvenoj-zastiti.json, every inserted text looked up in the amending law's
adopted text and gazette page.

The gazette pages are the PDFs the Health Insurance Fund of RS posts under 'Propisi → Zakoni' (zdravstvo-srpske.org), all
with a clean Cyrillic text layer: 57/22 (the issue's first pages), 62/25 (pages 29–37 of the issue; the file is named
'65-25', but its running headers read 'СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 62', 18.7.2025) and 59/26 (pages of the
issue).

  zakon-o-zdravstvenoj-zastiti   Zakon o zdravstvenoj zaštiti 57/22, 62/25, 59/26.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni"
FUND = "http://zdravstvo-srpske.org/wp-content/uploads/"

# (article, adopted text, gazette text[, count]): the Assembly's adopted text of 57/22 differs from the gazette page in
# these words; the text follows the gazette.
RS_GAZETTE_57_22 = [
    ("čl. 16", "izloženosti izazva toksične", "izloženosti izaziva toksične"),
    ("čl. 27", "sufinansiranje provođenja preventivnih", "sufinansiranje sprovođenja preventivnih"),
    # the gazette prints t. 1) without its verb ('1) здравственог стања становништва'); kept as printed
    ("čl. 29", "1) praćenje zdravstvenog stanja", "1) zdravstvenog stanja"),
    ("čl. 29", "4) ostvarivanjem osnivačkih", "4) ostvarivanje osnivačkih"),
    ("čl. 29", "finansijskog gubitaka", "finansijskog gubitka"),
    ("čl. 30", "četiri imenuje iz reda", "četiri imenuju iz reda"),
    ("čl. 42", "bez pristanka roditelja odnosno staratelja", "bez pristanka roditelja odnosno staratelja."),
    ("čl. 48", "od značaja za zdravlja člana", "od značaja za zdravlje člana"),
    ("čl. 52", "poslovne sposobnost dozvoljeno", "poslovne sposobnosti dozvoljeno"),
    ("čl. 70", "lijekova i medicinskim sredstava", "lijekova i medicinskih sredstava"),
    ("čl. 71", "lijekova i medicinskim sredstava", "lijekova i medicinskih sredstava"),
    ("čl. 88", "mjere eadi sprečavanja", "mjere radi sprečavanja"),
    ("čl. 103", "poslovnu jedinicu za djelatnost za koju je osnovan na", "poslovnu jedinicu za djelatnost za koju je osnovana na"),
    ("čl. 107", "matičnih čelija", "matičnih ćelija"),
    ("čl. 113", "integrisane akademski studije", "integrisane akademske studije"),
    ("čl. 116", "izrečena zabrane obavljanja", "izrečena zabrana obavljanja"),
    ("čl. 119", "unutrašnja organizacija", "unutrašnju organizaciju"),
    ("čl. 142", "supspecijlističke", "supspecijalističke"),
    ("čl. 145", "stručnom usavršavanja zdravstvenih", "stručnom usavršavanju zdravstvenih"),
    ("čl. 145", "dodjeli zvanje primarijus", "dodjeli zvanja primarijus"),
    ("čl. 173", "(1) Hova zdravstvena", "(1) Nova zdravstvena"),
    # punctuation and spacing as the gazette prints them (compared with punctuation, MH-342)
    ("čl. 33", "imovno stanje političko", "imovno stanje, političko"),
    ("čl. 63", "1) ambulanta za zdravstvenu njegu i fizioterapiju\n", "1) ambulanta za zdravstvenu njegu i fizioterapiju,\n"),
    ("čl. 79", "8) kontinuiranu edukaciju iz oblasti rijetkih bolesti,", "8) kontinuiranu edukaciju iz oblasti rijetkih bolesti."),
    ("čl. 155", "iz čl. 69 i 85 ovog zakona", "iz čl. 69. i 85. ovog zakona"),
    ("čl. 218", "ne poštuje ličnini profesionalni", "ne poštuje lični ni profesionalni"),
    # capitalisation as the gazette prints it (the word comparison ignores case; read case-sensitively, MH-342)
    ("čl. 76", "u skladu sa Planom mreže", "u skladu sa planom mreže"),
    ("čl. 77", "u skladu sa Planom mreže", "u skladu sa planom mreže"),
    ("čl. 78", "u skladu sa Planom mreže", "u skladu sa planom mreže"),
    ("čl. 79", "organizuje centar za rijetke", "organizuje Centar za rijetke"),
    ("čl. 89", "u institutu za fizikalnu", "u Institutu za fizikalnu"),
    ("čl. 106", "donosi Plan mreže", "donosi plan mreže"),
    ("čl. 107", "Vlada donosi Plan mreže", "Vlada donosi plan mreže"),
    ("čl. 108", "imenuje Komisiju koja", "imenuje komisiju koja"),
    ("čl. 108", "Član Komisije iz reda", "Član komisije iz reda"),
    ("čl. 108", "članovi Komisije iz reda", "članovi komisije iz reda"),
    ("čl. 108", "zapisnika Komisije iz stava 7", "zapisnika komisije iz stava 7"),
    ("čl. 112", "upisuje u registar na osnovu", "upisuje u Registar na osnovu"),
    ("čl. 113", "donosi Program dodatne", "donosi program dodatne"),
    ("čl. 120", "donosi Plan ljudskih", "donosi plan ljudskih"),
    ("čl. 120", "uključuje i Plan potreba", "uključuje i plan potreba"),
    ("čl. 144", "zaposlenih u ministarstvu", "zaposlenih u Ministarstvu"),
    ("čl. 145", "prijedloga Etičkog odbora", "prijedloga etičkog odbora"),
    ("čl. 145", "prijedloga komisije iz stava 3", "prijedloga Komisije iz stava 3"),
    ("čl. 146", "Članovi komisije iz stava 6", "Članovi Komisije iz stava 6"),
    ("čl. 171", "imenuje Komisiju radi", "imenuje komisiju radi"),
    ("čl. 173", "mišljenja Komisije iz člana 171", "mišljenja komisije iz člana 171"),
    ("čl. 178", "imenuje Komisiju za utvrđivanje", "imenuje komisiju za utvrđivanje"),
    ("čl. 190", "sadržaj programa iz stava 3", "sadržaj Programa iz stava 3"),
]

# The legacy .doc of 62/25 keeps the item numbers of the new čl. 63 and čl. 175 st. 1 as Word list numbering, which it does
# not write out: put back as the gazette prints them, with its other wording (as printed, as the gazette prints it).
INSTITUTIONS_63 = ["ambulanta za zdravstvenu njegu,", "ambulanta za fizioterapiju,",
                   "ambulanta za liječenje, zdravstvenu njegu i rehabilitaciju,", "dom za zdravstvenu njegu,", "apoteka,",
                   "stomatološka ambulanta,", "dom zdravlja,", "specijalistička ambulanta,", "specijalistički centar,",
                   "laboratorija,", "radiološko-stomatološka laboratorija,", "bolnica,", "specijalna bolnica,",
                   "klinički centar,", "zavod,", "institut,", "banka.“"]
METHODS_175 = [("1)", "metodi prevencije, dijagnostičke procjene, liječenje i rehabilitacije:"), ("1.", "akupunktura,"),
               ("2.", "metode stimulacije akupunturnih mikrosistema,"), ("3.", "kvantna medicina,"), ("4.", "homeopatija,"),
               ("5.", "tradicionalna kineska medicina,"), ("6.", "ajurveda – tradicionalna indijska medicina,"),
               ("7.", "hiropraksa,"), ("8.", "osteopatija,"), ("2)", "metodi očuvanja i unapređenja zdravlja:"),
               ("1.", "aromaterapija,"), ("2.", "reiki,"), ("3.", "antropozofska medicina,"),
               ("4.", "vježbe u medicinske svrhe: đi gong (chi kung / qigong), dao jin (daoyin); joga; taj či čuan "
                      "(tai chi chuan).")]
GAZETTE_62_25 = [
    ("Vrste zdravstvenih ustanova su:\n" + "\n".join(INSTITUTIONS_63),
     "Vrste zdravstvenih ustanova su:\n" + "\n".join(f"{i}) {t}" for i, t in enumerate(INSTITUTIONS_63, 1))),
    ("Metodi komplementarne medicine su:\n" + "\n".join(t for _, t in METHODS_175),
     "Metodi komplementarne medicine su:\n" + "\n".join(f"{n} {t}" for n, t in METHODS_175)
     .replace("ajurveda – tradicionalna", "ajurveda - tradicionalna")),
    ("„(3) Specijalističi centar", "„(3) Specijalistički centar"),
    ("za koji je namjenjena nova", "za koji je namijenjena nova"),
    ("primjene nove zdravstvne tehnologije", "primjene nove zdravstvene tehnologije"),
    ("(5)Prijedlog Programa", "(5) Prijedlog Programa"),
]

NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o zdravstvenoj zaštiti as published in Službeni glasnik Republike Srpske 57/22 (16 June 2022; adopted by the "
    "National Assembly at its 22nd regular session on 1 June 2022, Vijeće naroda 10 June 2022, ukaz 01-020-2510/22, Broj: "
    "02/1-021-578/22; in force on the eighth day after publication, čl. 229), with the Zakon o izmjenama i dopunama Zakona o "
    "zdravstvenoj zaštiti 62/25 (18 July 2025; adopted 3 July 2025 at the 15th regular session, Vijeće naroda 14 July 2025, "
    "ukaz 01-020-2304/25, Broj: 02/1-021-838/25; 75 articles; in force on the eighth day after publication, its čl. 75) and "
    "the Zakon o izmjeni i dopunama Zakona o zdravstvenoj zaštiti 59/26 (26 June 2026; adopted 17 June 2026 at the 38th "
    "special session, Vijeće naroda 24 June 2026, ukaz 01-020-2146/26, Broj: 02/1-021-802/26; 4 articles; in force on the "
    "eighth day after publication, its čl. 4) applied by hand (MH-342), as recorded edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-zdravstvenoj-zastiti.json and rebuilt by scripts/corpus/rs_health_care.py. 57/22 "
    "čl. 228 repealed the earlier Zakon o zdravstvenoj zaštiti (106/09 i 44/15), which is not ingested.",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2022–2026 (gazette_toc.py --match 'ZDRAVSTVENOJ "
    "ZASTITI', read 2026-12-16, MH-342) list 57/22, 62/25 and 59/26 and no other act amending this law (unchecked issues, no "
    "act listed and PDF not conclusive: 2022/116, 2024/074, 104); 59/26 čl. 1 cites the act as 'бр. 57/22 и 62/25'. The "
    "National Assembly's list of adopted laws ('zdravstvenoj zaštiti') shows the same three laws (and the repealed law's "
    "106/09 and 44/15). No decision of the Constitutional Court of RS on this law was found in the act lists.",
    "Sources. The words are the National Assembly's adopted text of each law (narodnaskupstinars.net: 57/22 as a Latin DOCX, "
    "62/25 as a Latin legacy .doc, 59/26 as a Cyrillic DOCX that the list of adopted laws links from the folder "
    "'javna_rasprava'; each in a ZIP). The DOCX of 57/22 breaks the title of section 1 of GLAVA XIV and čl. 28 t. 8) with "
    "hard line breaks (joined), prints čl. 42 st. 2 as '(2 Pacijent' (read as '(2)'), keeps 16 item numbers as Word list "
    "numbering it does not write out (čl. 19 st. 1, 22 st. 1, 29, 102 st. 2; restored from the gazette page) and numbers "
    "čl. 102 st. 2 t. 5)–11) as 3)–9) (renumbered as the gazette prints them). The .doc of 62/25 likewise drops the item "
    "numbers of the new čl. 63 and čl. 175 st. 1, put back as the gazette prints them.",
    "Checked against the gazette pages that the Health Insurance Fund of RS posts under 'Propisi → Zakoni' "
    "(zdravstvo-srpske.org), all with a clean Cyrillic text layer: 57/22 ('2022-057_Zakon-o-ZdrZastiti.pdf', the issue's "
    "first pages; the masthead, which the text layer puts inside čl. 5, is left out), 62/25 "
    "('Izmjene_i_dopune_Zakona_o_zdravstvenoj_zastiti_65-25_compressed.pdf': the Fund lists it as 062/25 and the file name "
    "says 65-25, but its pages are pages 29–37 of issue 62 of 18 July 2025, as their running headers 'СЛУЖБЕНИ ГЛАСНИК "
    "РЕПУБЛИКЕ СРПСКЕ - Број 62' show; the act lists also put the law in 62/25) and 59/26 (pages of the issue). After "
    "transliteration, ignoring whitespace, hyphens and quotation marks, the adopted text of 57/22 was compared with its "
    "gazette page word for word, then again case-sensitively and with punctuation ('strict' in rs_health_care.py, "
    "rs_education.strict_words; the earlier RS ingests compared words only); every difference is corrected to the gazette's wording (RS_GAZETTE_57_22 in rs_health_care.py: 20 words, 6 "
    "punctuation marks and spacings, 23 capitalisations, among them čl. 79 st. 1 'Centar za rijetke bolesti', which 62/25 "
    "čl. 25 cites with a capital). The gazette prints čl. 29 t. 1) without its verb ('1) здравственог стања "
    "становништва', the adopted text '1) praćenje zdravstvenog stanja'); kept as printed. After the corrections the texts "
    "are the same word for word, every paragraph and item number, title and division title included. The adopted texts of the "
    "amending laws differ from their gazette pages in these places, each written as the gazette prints it: 62/25 "
    "'Specijalističi' for 'Specijalistički' (new čl. 75 st. 3), 'namjenjena' for 'namijenjena' and 'zdravstvne' for "
    "'zdravstvene' (new čl. 171 st. 4 t. 2) and st. 5), 'ajurveda – ' for 'ajurveda - ' (new čl. 175 st. 1); 59/26 'број' for "
    "'бр.' in its čl. 1 and the full stops that close the new čl. 223a st. 2 and čl. 227a, which the adopted text puts after "
    "the closing quotation mark. Every text the amending laws insert was found in both their adopted text and their gazette "
    "page, punctuation included. Compared again keeping case and the marks . , ; : ( ) / (rs_education option 'strict' "
    "for amending laws, MH-372), the amending laws' own wording differs in the gazette's house style, each written as the "
    "gazette prints it (gazette_wording, gazette_wording_all): a comma before 'koji/koja/koje glasi (glase)' after the "
    "number of a new paragraph, point or article (62/25 23 times, 59/26 twice) and no comma after the citation of the act "
    "in 59/26 čl. 1 ('62/25) u članu 134.'). Every inserted text was found in the gazette pages with its case too; no "
    "text of the act changed.",
    "How 62/25 was read: čl. 2 replaces čl. 16 t. 22), which defined 'rijetke bolesti', by a definition of 'medicinske "
    "procedure antiejdžing (engl. antiageing) estetske medicine'; the definition of rare diseases is gone, though čl. 79 still "
    "uses the term (kept as printed). čl. 3 and 7 add t. 27) to čl. 27 and t. 32)–34) to čl. 57 st. 2 after a comma as "
    "quoted, without a closing full stop ('… teritoriji Republike', '4. grupni tretmani'); čl. 32 ends the new čl. 88 st. 2 "
    "t. 22) with a full stop ('i pratu njihovu potrošnju.') in the middle of the list (kept as printed). čl. 25 adds 'ili "
    "centre' after 'Centar' in čl. 79 st. 1 (the gazette's 'organizuje Centar za rijetke bolesti'). čl. 33 replaces the "
    "'i' between 'transfuzijske medicine' and 'forenzičke psihijatrije' in čl. 101 st. 2 by a comma. čl. 35 renames section "
    "2 of GLAVA VII ('Plan mreže zdravstvenih ustanova' → '2. Mreža zdravstvenih ustanova', over čl. 105–107) and čl. 35–37, "
    "39, 44 and 67 change article titles as stated ('U nazivu člana …'); čl. 12 deletes 'i fizioterapiju' from the title of "
    "čl. 64. čl. 41 adds its words after 'farmacije,' in čl. 113 st. 7, before the words 'prvi ciklus akademskog ili "
    "strukovnog studija sa 240 ECTS bodova' already there, so the paragraph names both (kept as printed). čl. 45 replaces "
    "čl. 134 st. 2, inserts st. 3 and renumbers st. 3–7 as 4–8 (the closing quotation mark of its st. 3 stands after the "
    "renumbering sentence). čl. 64–66 insert points into čl. 215 st. 1 (9), 10)), 216 st. 1 (27), 28)) and 217 st. 1 (10)) "
    "and renumber the points after them. čl. 71 deletes čl. 225 ('(brisano)'). čl. 72 deletes čl. 226 st. 1, renumbers "
    "st. 2–6 as 1–5 and in the new st. 2 deletes t. 6) and 7) and renumbers t. 8)–14) as 6)–12). čl. 73 inserts čl. 226a "
    "under the same title as čl. 226 ('Rokovi za donošenje podzakonskih akata'). 62/25 turns the 'plan mreže' into a "
    "'mreža' adopted by 'odluka' but leaves 'plan mreže' in čl. 29 t. 5), 30, 78, 89 and 216 st. 1 t. 25) (kept as printed). "
    "Inserted text keeps 62/25's single quotation marks (‘zlatni standard’, new čl. 171 st. 1).",
    "How 59/26 was read: čl. 1 changes in čl. 134 st. 1 (as renumbered by 62/25) 'šest mjeseci' to 'tri mjeseca' and '12 "
    "mjeseci' to 'šest mjeseci'; čl. 2 and 3 insert čl. 223a and 227a, which have no title. Its Cyrillic text is "
    "transliterated (ijekavian, as the act).",
    "Language as published: ijekavian. Chapter titles 'GLAVA …' are recorded as 'part', the numbered section titles of "
    "GLAVA III, VI, VII, VIII, XII and XIV as 'section', and each article's title, printed above 'Član N.', as 'heading'. "
    "Articles whose paragraphs the source does not number (čl. 1, 4–17, 27, 29, 37, 40, 47, 49, 55, 62, 63, 67, 91–93, 95, "
    "97–99, 122, 125, 129, 148, 149, 158, 162, 164, 172, 174, 204, 206, 208, 210, 212, 218–220, 227, 227a, 228, 229) have "
    "one paragraph each.",
]

ACTS = [
    {
        "slug": "zakon-o-zdravstvenoj-zastiti",
        "title": "Zakon o zdravstvenoj zaštiti",
        "gazette": "Službeni glasnik Republike Srpske 57/22, 62/25, 59/26",
        "published": {"issue": "57/22", "date": "2022-06-16",
                      "source": "the masthead of Službeni glasnik Republike Srpske 57/22 on its gazette page ('Четвртак, "
                                "16. јун 2022. године')"},
        "base": {"act": "57/22", "url": ASSEMBLY + "usvojeni_zakoni/Zakon%20o%20zdravstvenoj.%20zastiti_la.zip",
                 "file": "Zakon_o_zdravstvenoj_zastiti_la.zip"},
        "title_above": True,
        "strict": True,   # compared with the gazette page with case and punctuation too (rs_education.strict_words)
        # the DOCX breaks the title of section 1 of GLAVA XIV and čl. 28 t. 8) with hard line breaks; the gazette prints
        # each as one line
        "join_lines": ["1. Agencija za certifikaciju, akreditaciju i unapređenje",
                       "cistične fibroze, reumatske groznice ili"],
        # The DOCX numbers the items of čl. 102 st. 2 3)–9) where the gazette prints 5)–11) (Word list numbering that
        # restarts after the two unnumbered items 'imunizacije …' and 'sudske medicine'): renumbered as the gazette prints
        # them before the missing numbers are restored.
        "line_fixes": [("(2 Pacijent ima pravo da pismenim putem odredi lice koje će u njegovo ime dati pristanak, odnosno koje će "
                        "umjesto pacijenta biti obaviješteno o pružanju zdravstvene usluge.",   # čl. 42 st. 2: '(2' for '(2)'
                        "(2) Pacijent ima pravo da pismenim putem odredi lice koje će u njegovo ime dati pristanak, odnosno koje "
                        "će umjesto pacijenta biti obaviješteno o pružanju zdravstvene usluge.")] + [
                       (f"{old}) {text}", f"{old + 2}) {text}") for old, text in [
            (3, "socijalne medicine,"), (4, "higijene i zdravstvene ekologije, osim savjetovanja o ishrani,"),
            (5, "epidemiologije,"), (6, "medicinske mikrobiologije, osim uzimanja uzoraka,"), (7, "urgentne medicine,"),
            (8, "obdukcije i utvrđivanja uzroka smrti,"), (9, "forenzičke psihijatrije.")]],
        # the DOCX keeps some item numbers as Word list numbering it does not write out (čl. 19 st. 1, 22 st. 1, 29,
        # 102 st. 2): restored from the gazette page
        "labels_from_gazette": True,
        "label_skip_titles": True,
        "gazette_pages": {
            "57/22": {"url": FUND + "2026/03/2022-057_Zakon-o-ZdrZastiti.pdf",
                      "file": "SG_57-22_Zakon_o_zdravstvenoj_zastiti.pdf",
                      "start": "ЗАКОН\nО ЗДРАВСТВЕНОЈ ЗАШТИТИ", "end": "Број: 02/1-021-578/22",
                      # the issue's masthead, which the text layer puts inside čl. 5
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "552-030-00026976-18")]},
            "62/25": {"url": FUND + "2025/12/Izmjene_i_dopune_Zakona_o_zdravstvenoj_zastiti_65-25_compressed.pdf",
                      "file": "SG_62-25_Zakon_o_izmjenama_i_dopunama.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О\nЗДРАВСТВЕНОЈ ЗАШТИТИ", "end": "Број: 02/1-021-838/25"},
            "59/26": {"url": FUND + "2026/12/Zakon-o-izmjeni-i-dopunama-Zakona-o-zdravstvenoj-zastiti.pdf",
                      "file": "SG_59-26_Zakon_o_izmjeni_i_dopunama.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНИ И ДОПУНАМА ЗАКОНА О\nЗДРАВСТВЕНОЈ ЗАШТИТИ", "end": "Број: 02/1-021-802/26"},
        },
        "amendments": [
            {"act": "62/25", "url": ASSEMBLY + "usvojeni_zakoni/zakon_o_izmj_i_dop_zakona_o_zdravstv_zastiti_0.zip",
             "file": "zakon_o_izmj_i_dop_zakona_o_zdravstv_zastiti_0.zip", "end": "Broj: 02/1-021-838/25",
             "compare": True, "strict": True, "gazette_wording": GAZETTE_62_25,
             # the gazette's house style, found by the strict comparison (MH-372): "novi stav 4, koji glasi:"
             "gazette_wording_all": [(". koji glas", ", koji glas", 18), (") koja glasi", "), koja glasi", 2),
                                     (") koje glase", "), koje glase", 3)]},
            # Cyrillic DOCX, linked from the list of adopted laws but stored under 'javna_rasprava'
            {"act": "59/26", "url": ASSEMBLY + "javna_rasprava/Zak%20o%20izmj%20i%20dop%20Zak%20o%20zdr%20zastiti.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_zdr_zastiti.zip", "end": "Број: 02/1-021-802/26", "compare": True, "strict": True,
             "gazette_wording": [("број 57/22 и 62/25", "бр. 57/22 и 62/25"),
                                 ("са одредбама овог закона“.\nЧлан 3.", "са одредбама овог закона.“\nЧлан 3."),
                                 ("са одредбама овог закона“.\nЧлан 4.", "са одредбама овог закона.“\nЧлан 4."),
                                 ("62/25), у члану", "62/25) у члану")],   # strict comparison (MH-372)
             # the gazette's house style, found by the strict comparison (MH-372): "нови члан 223а, који гласи:"
             "gazette_wording_all": [(". који глас", ", који глас", 2)]},
        ],
        "corrections": [{"op": "replace", "article": c[0], "old": c[1], "new": c[2], "count": (c[3:] or (1,))[0]}
                        for c in RS_GAZETTE_57_22],
        "notes": NOTES,
        "recipe": "rs_health_care.py",
        "other_urls": [LIST + "?combine=zdravstvenoj%20za%C5%A1titi", LIST + "/zakon-o-zdravstvenoj-zastiti-0",
                       LIST + "/zakon-o-izmjenama-i-dopunama-zakona-o-zdravstvenoj-zastiti-0",
                       LIST + "/zakon-o-izmjeni-i-dopunama-zakona-o-zdravstvenoj-zastiti",
                       "http://zdravstvo-srpske.org/propisi-i-dokumenti/propisi/zakoni/"],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
