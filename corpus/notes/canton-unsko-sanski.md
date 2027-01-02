# Notes on single acts: Unsko-sanski kanton

Notes on single acts (or a few acts) of this legal order, moved here unchanged from `corpus/README.md` by
MH-638. The general rules are in `corpus/README.md`; the conventions for kinds of act in `corpus/conventions/`.
Each section names its acts' directories under `corpus/`.

## Pravilnik o uvjetima za rad Kantonalne bolnice (MH-477)

Acts: `canton-unsko-sanski/pravilnik-o-uvjetima-za-rad-kantonalne-bolnice`

- The USK Pravilnik o uvjetima za rad Kantonalne bolnice (MH-477; space, equipment and staff of the cantonal hospital)
  numbers no paragraph, so `st. P` is the P-th printed line that is not a list item (`line_paragraphs`), as the act's
  own 'stava 1. ovog člana' counts. Addressees: `health care institution (bolnica: Kantonalna bolnica)`, a department or
  service after a semicolon (`…; Odjel za urologiju`), `minister (cantonal minister of health; ministar)`, `expert
  commission (stručna komisija)`. Its general building and space conditions (čl. 4, 20, 22, 23, 37, 44, 51) have one norm
  per bullet, as do čl. 61 and 89; a department's inventory of rooms or equipment (čl. 3, 34, 35, 40, 41, 46, 49, 50, 52–55, 69–88) is one norm
  on the paragraph whose `action` names every item in order, with a `covered` record. Areas are `area_m2_min`, lighting
  `lux_min` / `lux_max`. Its references to bullet lists by letter or number ('tačke c) i d) člana 22') and to articles
  that name no equipment ('opremom utvrđenom u članu 38.') are quoted as printed with a condition "reference as
  printed: …" giving the reading taken, or saying that the provision meant is not clear.

## Pedagoški standardi i normativi za osnovno obrazovanje (MH-444)

Acts: `canton-unsko-sanski/pedagoski-standardi-i-normativi-za-osnovno-obrazovanje`

- The USK Pedagoški standardi i normativi za osnovno obrazovanje (MH-444, 20/24) number their articles ("Član 1." …
  "Član 83.") and are cited so (`čl. 30 st. 4 tač. h`); the sentence printed under chapter IV's title outside any article
  is the entry `"Poglavlje IV"` (no norm). They use the MH-148 and MH-435 addressees and add `school (primary; osnovna
  škola)` with its posts `school (secretary-cashier; sekretar-blagajnik)`, `(bookkeeper; knjigovođa)`, `school employee
  (caretaker; domar)`, `(stoker; ložač)`, `(driver; vozač)`, `(cleaner; radnik na održavanju higijene)`, `teacher
  (extended stay; nastavnik u produženom boravku)`, `teaching assistant (pomoćnik u nastavi / asistent)`, `coordinator of
  satellite schools (koordinator područnih škola)`, `centre for the development of inclusive practices (Centar za razvoj
  inkluzivnih praksi)` with `(head; koordinator / voditelj Centra)` and its therapists (`(speech therapist; logoped)`,
  `(occupational therapist; radni terapeut)`, `(sensory therapist; senzorni terapeut)`, …), `mobile professional team
  (mobilni stručni tim)` and `… member`, `expert body (Stručno tijelo za procjenu, praćenje i upućivanje djece s
  teškoćama ili invaliditetom; …)`. Tables follow MH-435 (staffing one norm per row, `<post>_count`; group sizes
  `count_min` / `count_opt` / `count_max`; weekly hours one norm on the paragraph with `hours_per_week_<task>` and a
  condition where the printed hours do not add up to 40); an equipment list is one norm per paragraph or lettered
  sub-list, the main items in `action` and a single standing-out count in `values` (`computers_count`,
  `laptops_count`, …), with a `covered` record where the list has no `tač.` form; area tables use
  `area_m2_per_pupil_min` / `_opt`. Sub-lists numbered "(1)" … again inside a paragraph (čl. 69 st. 2) sit on the
  article with a condition naming the printed number. Lists of a cabinet's equipment in čl. 57–65 carry the condition
  "class teaching (razredna nastava)", in čl. 67–81 "subject teaching (predmetna nastava)". Oddities of the printed
  text (hours that do not add up in čl. 15 st. 4 and čl. 48, the words out of order in čl. 35 st. 2, the mislabelled
  tables of čl. 30) are conditions of the norms concerned.

## Pedagoški standardi i normativi za srednje obrazovanje (MH-452)

Acts: `canton-unsko-sanski/pedagoski-standardi-i-normativi-za-srednje-obrazovanje`

- The USK Pedagoški standardi i normativi za srednje obrazovanje (MH-452, 2/23 with 23/23 and 28/24) follow the MH-444
  forms with `school (secondary; srednja škola)`, `school centre (školski centar)`, `pupils' residence (dom učenika /
  đački dom)`, the associates `professional associate (pedagogue-psychologist; pedagog-psiholog)`, `(psychologist;
  psiholog)`, `(librarian; bibliotekar)`, `(teaching aids operator; rukovalac nastavnom tehnikom)` and the class teacher
  `class teacher (razrednik)`. Class-number tables use `classes_min` / `_opt` / `_max` (and `art_classes_…` for the art
  schools' 'klase'; a range printed '12-16' is `_min_low` / `_min_high`), group sizes `count_min` / `count_opt` /
  `count_max` (ranges `count_min_low` / `_high`), a share of a post per class `<post>_count_per_class`, pupil bands
  `pupils_below` / `pupils_min` / `pupils_max` / `pupils_above`. Provisions an amending act changed carry "inserted by"
  / "as amended by" / "as replaced by" with the gazette number and the day of entry into force (23/23: 27. 10. 2023, on
  publication; 28/24: 2. 9. 2024, on adoption); the paragraphs 28/24 adds without a printed number (čl. 15 st. 7, čl. 16
  st. 4) say so in a condition. Empty table cells (čl. 4 st. 1 tač. a, čl. 10 st. 2), hours that do not add up (čl. 13 st.
  8 against st. 2 and 9; čl. 19 st. 3 and čl. 20 st. 5 rows without hours) and the crossed phrases of čl. 19 st. 2–3 are
  conditions of the norms concerned. Leads: `documentation/leads/mh-452-usk-secondary-standards.md`.

## Zakon o državnoj službi u Unsko-sanskom kantonu (MH-933)

Acts: `canton-unsko-sanski/zakon-o-drzavnoj-sluzbi-u-unsko-sanskom-kantonu`

- The USK Zakon o državnoj službi u Unsko-sanskom kantonu (MH-933; 14/17, 15/20, 27/25) covers civil servants and, in its third part
  (čl. 67–84), employees (namještenici); čl. 84 extends the rules on civil servants to employees where the law has none of its own.
  It also applies in cities and municipalities (čl. 93), not to police officers (čl. 10 tač. c). The amending law 16/17 (čl. 14a on
  the dismissal of managing civil servants) is not in the text: found unconstitutional by U-58/17. Printed inconsistencies a
  comparison should know, none of them settled here: čl. 60 st. 7 still cites 'stava (4) i (5)' after 15/20 renumbered the paragraphs
  (meant: 5 and 6); čl. 41 st. 4 cites the reserve list 'iz člana 40. stav (2)' (it is in st. 4); čl. 46 st. 3 tač. a sends a surplus
  civil servant to another authority 'na način predviđen u članu 31.', which is on transfer inside one authority; čl. 42 st. 1 cites
  'člana 11. stav 1) podtačka 1), 2), i 3)' without tač. a; čl. 42 st. 4 forbids fixed-term contracts for basic-activity work that
  st. 1 and 2 allow by admission; čl. 62 st. 1 tač. e speaks of the 'disciplinska mjera' of the end of employment, a 'disciplinska
  kazna' in čl. 59. Time limits for appeals differ by matter: 8 days in general (čl. 28 st. 4), 15 for the end of employment, serious
  breaches and damage (čl. 53, 60, 65), 5 and 3 in the competition (čl. 39, 37), 3 for suspension (čl. 62).
- Candidate search MH-984: BIH-1420 to 1426; every lead above has a disposition in `documentation/leads/mh-984-usk-civil-service.md`.

## Zakon o lokalnoj samoupravi Unsko-sanskog kantona (MH-1375)

Acts: `canton-unsko-sanski/zakon-o-lokalnoj-samoupravi-unsko-sanskog-kantona`

- **Model.** Addressees, value keys and wording follow the framework law 49/06 (`corpus/notes/fbih.md`, "Zakon o principima lokalne samouprave (MH-1354)"), so
  that the norms of the two laws compare one by one. Added keys: `one_people_share_over_percent` (čl. 20 st. 2), `local_communities_share_min` (čl. 52 st. 3),
  `temporary_financing_months_max` (čl. 58 st. 3). The voter is `voter (birač)`.
- **Citing.** Lists lettered with č), ć), dž), đ), lj), nj), š) (čl. 12 st. 3, 21 st. 1, 27 st. 1, 43, 46 st. 1, 89 st. 2) and čl. 64, whose letters start again under
  'Drugi prihodi', have no `tač.` form: one norm per item on the paragraph, `(item č)` in `action`. Čl. 85 and 86 are cited by `tač.`
- **Suspended provisions.** Čl. 99 st. 2 suspends čl. 12 st. 3 items i) and j) (preschool and primary education) until the laws amending three named laws enter into
  force (public revenue; primary and general secondary education; preschool education); both norms carry this as a condition. The education laws in the corpus
  are later new laws (19/23 and 5/26), not such amendments; whether the condition was ever met was not established.
- **No addressee or legislature named**: said in the norm's `conditions`, as in MH-1354. Periods without a starting event: čl. 33 st. 1 and 2, 34 st. 2 and 3.
  Appeals without a time limit: čl. 41 st. 2 and 77.
- **Text.** Čl. 52 st. 3 prints no comma or 'ili' between 'nositelja izvršne vlasti' and 'na prijedlog jedne petine mjesnih zajednica': read as separate proposers.
  Čl. 34 st. 1 joins 'neustavnim, nezakonitim i štetnim'.
- **Leads, not findings** (for MH-1380): čl. 34 against 49/06 čl. 20 and 21 (there unlawful and harmful decisions are two separate reviews, the second after 15 days; here one,
  with all the grounds joined); čl. 58 st. 2 and 3 (budget before the year starts, temporary financing for at most three months, only due obligations paid) against čl. 32 st.
  2 and 3 (90 days, financing up to the previous year's execution, then the mayor proclaims the budget) and 49/06 čl. 18; čl. 56 st. 2 without the 5% ceiling of 49/06
  čl. 45 st. 3; čl. 41 st. 1 (legal person by entry in the Register) against 49/06 čl. 27; čl. 50 st. 3 and 27 st. 1 item đ) (the mayor alone adopts the rulebook) against
  35/05 as in MH-1354; čl. 27 st. 1 item e) and 76 against the cantonal civil service law (14/17); čl. 12 st. 3 item j) against the primary education law.
- **Candidate search** done in MH-1380: `documentation/leads/mh-1380-local-self-government.md` says what became of each lead.

## Zakon o oružju i municiji Unsko-sanskog kantona (MH-1643)

Acts: `canton-unsko-sanski/zakon-o-oruzju-i-municiji-unsko-sanskog-kantona`

- **Conventions**: `corpus/conventions/weapons.md`. All 93 articles are extracted; there is no review record.
- **Amended provisions** (16/22, in force 31. 5. 2022) say so in `conditions`: čl. 24 st. 1 and 8, 32 st. 6, 52 st. 2, 74 to 76, 78 st. 2, 81 st. 3 and 10. The fines of čl. 74 to 76 name the earlier range there.
- **Citing.** Čl. 77 st. 1 runs past 'z)': items aa), bb), cc) are norms `#cl-77-1`, `.2`, `.3`, the item named in `action`. The definition of 'ručno borbeno oružje', printed without a number, is `#cl-2-ta.22`,
  so the norm numbers after `.17` do not follow the printed sub-item numbers (18) was deleted.
- **Wrong references kept as printed**: čl. 30 st. 4 ('člana 8. stav (7) ovog člana'), 44 st. 5 ('iz člana (7) ovog zakona'), 78 st. 2 (deleted item e)), 81 st. 4 (request 'iz stava (1)', it is in st. 3),
  82 tač. j (čl. 52 st. 4, deleted by 16/22). The norms say so where it matters to the reading.
- **Readings.** Čl. 55 st. 4 joins its two grounds of refusal by 'i'. Čl. 73 st. 1 tač. g and h: 'bez odobrenja' is read with both conducts before it. Čl. 24 st. 3 'u roku od 15 dana prije datuma isteka' is read as
  the 15 days before expiry; whether an earlier request is allowed is open.
- **Leads**: `documentation/leads/mh-1643-weapons-usk.md` (for MH-1650).

## Police pay decision and police collective agreement (MH-1817)

Acts: `canton-unsko-sanski/odluka-o-utvrdjivanju-platnih-razreda-i-koeficijenata-cinova-za-policijske-sluzbenike`, `canton-unsko-sanski/kolektivni-ugovor-izmedju-vlade-unsko-sanskog-kantona-i-sindikata-policije`

- **Conventions**: `corpus/conventions/internal-affairs.md`, the Kanton Sarajevo police agreement (MH-1053).
- **Which prevails**: čl. 97 st. 2 of the canton's police officials law gives the officer the most favourable right among that law, a collective agreement and the Zakon o radu. It settles differences in a right, not
  who decides, and not a clash with the federal pay law. The Sarajevo law has no such clause.
- **Citing.** Čl. 14 of the agreement prints '(2)' twice: the second (45 minutes in 12-hour shifts) is norm `#cl-14`, coverage unit `čl. 14 ¶3`. Čl. 1 and 38 list with dashes: one norm per dash on the article.
- **'Sindikat'** means both unions together (čl. 1).
- **Leads**: `documentation/leads/mh-1817-usk-police-pay-acts.md`.

## Rulebook on the permanent police supplement and agreements on the police pay base (MH-1827)

Acts: `canton-unsko-sanski/pravilnik-o-radnim-mjestima-za-koja-se-dodjeljuje-trajni-dodatak-na-placu-policijskih-sluzbenika`, `canton-unsko-sanski/sporazum-o-visini-osnovice-za-obracun-place-policijskih-sluzbenika-2024`, `canton-unsko-sanski/sporazum-o-visini-osnovice-za-obracun-place-policijskih-sluzbenika-2025`, `canton-unsko-sanski/sporazum-o-visini-osnovice-za-obracun-place-policijskih-sluzbenika-2026`, `canton-unsko-sanski/sporazum-o-visini-osnovice-za-obracun-place-policijskih-sluzbenika-2026-avgust`

- **Which agreement governs**: 15/24 from 1. 4. to 31. 12. 2024, 10/25 from 1. 3. to 31. 12. 2025, 31/25 from 1. 1. to 31. 7. 2026, 21/26 from 1. 8. to 31. 12. 2026. Three of them have one title; tell them apart by gazette.
- **The base is not the salary**: base × coefficient (decision 13/24); where that is under 70% of the average net salary, čl. 27 st. 4 of the collective agreement has the 70% paid.
- **The rulebook was not aligned with 8/24**: its čl. 5 has 30%, the law 35% (BIH-2440); its čl. 6 cites čl. 87 st. 4 of the law, now st. 5, and names the 'policijski komesar', now the director.
- **Citing.** The rulebook numbers no paragraph: čl. 5 has st. 1 and 2 by position; the posts of čl. 6 ('1.' … '7.') are one norm each on the article.
- **Leads**: `documentation/leads/mh-1827-usk-police-supplement-and-base.md`.

## Zakon o arhivskoj djelatnosti (MH-2133)

Act: `canton-unsko-sanski/zakon-o-arhivskoj-djelatnosti` (6/99 with 10/03 applied; 171 norms)

- Its own text, older than the FBiH law 45/02. It says 'stvaraoci i posjednici' in the duties and 'stvaralac i imalac' in the fines: `creator or possessor …` and `creator or holder …` keep the difference. `Archive of the
  Canton (Arhiv; Kantonalni arhiv)` is the canton's own archive; `Archive (Arhiv)` without it (čl. 40) is any archive.
- Paragraphs are cited by position; items with a dash are further norms on their paragraph, the items '1)' of čl. 47 are `tač.`.
- **Value keys** of čl. 20 and 21: `period_years_min` (the material opens after that time) and `period_years_from_birth_min`, as in the Kanton Sarajevo law.
- **Čl. 42 st. 4** is extracted as printed: the director appoints the management board. The gazette's page (6/99 p. 250) prints 'Direktor'; the sense may be 'Direktora' (the board appoints the director). Čl. 44 st. 2 gives
  the board to the Government: BIH-3096.
- **Read through a misprint**, said in the norm: čl. 2 st. 3 ('popisi'), 27 ('predsjednika'), 31 st. 4 (the words on other conditions), 36 ('propisuje').
- **Not in the act**: 10/03 čl. 3 (the programme of the examination is set by the minister) is a provision of the amending law (`meta.json`) and has no norm here.

## Ustav Unsko-sanskog kantona (MH-2311)

Act: `canton-unsko-sanski/ustav-unsko-sanskog-kantona` (official consolidated text 1/04 with Amendments I to VIII of 11/04; 265 norms)

- **Citation**: articles start again in each chapter and, in chapter V, in each power: `čl. V.A.11`, `čl. VI.5`. The gazette also puts the number of the subtitle between them ('V A 2. 11.'); the ids leave it out.
  Paragraphs print '(1)'; an article without a number is cited whole, with a condition that says which paragraph is meant.
- **Norms** use the words of the constitutions of the Srednjobosanski and Posavski cantons and of Kanton 10 wherever the texts agree.
- **Čl. V.A.16 st. (4) and (5)** give the same case two results: the Court finds a vital interest, and the act fails (4) or is adopted (5). Printed so in 3/03 and in 1/04; the norms keep both.
- **Gaps in the text**: čl. VI.6 has no lead-in to its list; chapter X still names the president of the canton (abolished in 2003) and refers to a čl. V.B.9 that no longer exists. Misprints kept: `meta.json`.
- **Candidate search** done in MH-2338: `documentation/leads/mh-2338-usk-tk-constitutions.md` says what became of each lead.

## Law and decree on the register of officials' property (MH-2922)

Acts: `canton-unsko-sanski/zakon-o-prijavljivanju-i-postupku-provjere-podataka-o-imovini-nosioca-javnih-funkcija-u-unsko-sanskom-kantonu` (in force), `canton-unsko-sanski/zakon-o-prijavljivanju-i-postupku-provjere-podataka-o-imovini-nosioca-javnih-funkcija-u-unsko-sanskom-kantonu-17-22`, `canton-unsko-sanski/zakon-o-prijavljivanju-i-postupku-provjere-podataka-o-imovini-nosioca-javnih-funkcija-u-unsko-sanskom-kantonu-7-21`, `canton-unsko-sanski/uredba-o-uspostavljanju-i-vodjenju-registra-licnih-podataka-o-imovini-nosioca-javnih-funkcija-u-unsko-sanskom-kantonu` (in force), `canton-unsko-sanski/uredba-o-uspostavljanju-i-vodjenju-registra-licnih-podataka-o-imovini-nosioca-javnih-funkcija-u-unsko-sanskom-kantonu-20-22`

- **Which version governs**: law 7/21 from 5. 3. 2021, 1/22 from 19. 1. 2022, 10/23 from 13. 6. 2023, 20/24 from 3. 8. 2024; decree 20/22 from 23. 6. 2022, 15/24 from 4. 6. 2024. From 13. 6. 2023
  to 2. 8. 2024 the law is the version 17/22 with čl. 5 st. (3) of the text in force. Norms: MH-2975 (in force), MH-2976 (earlier versions).
- **Citing.** Čl. 22a has no st. (4): 20/24 numbers the paragraphs (1), (2), (3), (5), (6), (7). Čl. 28 of the text in force is the transitional article of 20/24; čl. 29 and 30 are the consolidated text's own.
  Čl. 10 has a first paragraph without a number and a '(2)'. Čl. 4 has no numbered paragraph, though other provisions cite its 'stav (1)'.
- **Who is a 'nosilac javne funkcije'**: čl. 4 n) says items a) to d); d) meant advisers in 7/21 and means the 'ostali nosioci' since 1/22. Čl. 1 st. (1) also counts the 'ostala imenovana lica' (item g).
- **The decree follows the law before 20/24**: its čl. 8 st. (1) calls the form a part of the law, its čl. 6 and 17 cite the gifts in čl. 14 and 15.
- **Leads, not findings**: čl. 1 st. (3) against čl. 11a st. (4) (relatives of the same household, or all); čl. 28 st. (3) against čl. 22a st. (1) b) to e) (fine for no declaration); the law's čl. 9 and 10 against
  the decree's čl. 26 before 15/24; čl. 19 st. (4) (consent presumed by law) and čl. 20 (publication) against the state law on personal data; the deletion of data after five years (čl. 6 st. (2)) against the check of
  property 'pet godina nakon završetka funkcije' (čl. 18 st. (5)).
- **Norms of the texts in force** (MH-2975): law 174, decree 109; candidate search: MH-2998; conventions in `corpus/conventions/data-protection.md`; source `scripts/corpus/usk_officials_property_norms.txt`. Čl. 5 st. (3), čl. 7 st. (5) and čl. 29 print dashes: one norm per
  item on the paragraph. The first paragraph of čl. 10 is `čl. 10`. Čl. 28 st. (2) names no day the 15 days run from.
- **More leads, not findings** (MH-2975): shares from 1% (law čl. 8 st. (1) d)) against all shares (decree čl. 6 st. (1) d)); data within 15 days (law čl. 19 st. (3)) against the time the Office sets (decree čl. 19 st. (2)); the act on an
  appointment within 15 days of its adoption (law čl. 6 st. (7)) against 15 days from the appointment (decree čl. 9 st. (1)); the web form (law čl. 16 st. (2)) against two forms signed by hand (decree čl. 8 st. (5)); all gifts entered in
  the Register (čl. 15 st. (1)) against gifts up to 200 KM not declared (čl. 13 st. (2)); čl. 4 o) defines delay for čl. 11a too, but čl. 22a st. (1) a) has no fine for it; a repeated delay (čl. 22a st. (5), to 6.000 KM) is fined higher
  than no declaration (to 5.000 KM); the Office's content of the statement (law čl. 17 st. (1)) against the Government's (decree čl. 8 st. (4)).
- **Searched** (MH-2998, the texts in force): BIH-4012 to 4016; what became of each lead above: `documentation/leads/mh-2998-usk-officials-property.md`.
- **Norms of the earlier versions** (MH-2976): law 17/22 145, law 7/21 116, decree 20/22 115; candidate search: MH-3162. Source `scripts/corpus/usk_officials_property_earlier_norms.txt`: '=' takes over the norms of the later version where
  the provision is word for word the same (the script checks it), '~' where only spelling or a register's name differs, and the other lines are the provisions that differ. The norms of čl. 5 st. (3) in 17/22 say what 10/23 changed from 13. 6. 2023.
- **Leads in the earlier versions, not findings** (MH-2976): 17/22 čl. 21 (proceedings within 30 days of learning, at the latest five years) against the limitation periods of the FBiH misdemeanour law, and its fines to 10.000 KM (čl. 22a) against
  that law's limits; čl. 22a st. (1) f) fines a close relative for refusing data, while čl. 11a st. (1) to (3) names only the holder and the managing civil servant; čl. 22a fines a late yearly declaration but not a missing one, and no other delay;
  the decree's čl. 26 names no order for false data or a close relative (čl. 22a st. (1) e), f)). Decree 20/22: no erasure or correction in the Register (čl. 12 st. (1)) against the right to both (law čl. 12) and its own erasure after five years
  (čl. 3 st. (5)); delivery by post deemed made after five working days (čl. 29 st. (3)) against the misdemeanour law. 7/21: čl. 4 h) and j) use 'bliski srodnik' without a definition; items l) and m) leave out item e), the 'ostali nosioci'; the Office starts
  misdemeanour proceedings (čl. 6 st. (1)) though the law lays down no misdemeanour.

## Zakon o pružanju besplatne pravne pomoći (MH-2947)

Act: `canton-unsko-sanski/zakon-o-pruzanju-besplatne-pravne-pomoci` (22/12 with 3/16, 7/24; 168 norms). Conventions: `corpus/conventions/legal-profession.md`; candidate search: MH-2948.

- **Citing.** The fourth paragraph of čl. 6 is printed '4)' and has no `st.` form: its norm sits on `čl. 6`. Čl. 26 numbers no paragraph: `st. 1` is the list, `st. 2` the paragraph on defence counsel.
- **Application.** The law applies from the day the Institute began to work (čl. 48), a date not found; norms carry the amending act and its day only where 3/16 or 7/24 changed them.
- **Two names for one person.** Čl. 4 f) and 14 st. (1) say 'loše', čl. 2 and 14 st. (2) to (4) 'slabo imovinsko stanje': read as one test.
- **Leads, not findings**, beside those in MH-2948: čl. 16 st. (3) and (4) (refusal, final, no appeal) against čl. 19 st. (1) and (2) (decision on the request, appeal in eight days); čl. 16 st. (1) a) (refusal when
  čl. 13 is not met) against čl. 14 (poor means as a ground of its own); čl. 14 st. (3) (an adult family member of means) against st. (2) and (4); čl. 27 st. (2) (the beneficiary pays when
  the criteria were not met) beside čl. 22; čl. 26 a) (the bar exam and three years, for employees of associations too) against the procedure laws; čl. 36 st. (1) (grounds to refuse a defence) against the
  criminal procedure law; čl. 37 st. (2) (as printed, the 30 days fall away when the party has **not** appointed another representative) beside čl. 38 st. (2) (counsel stays until relieved); čl. 41 b) (no
  membership of a political party) against the civil service law.

## Social protection; supplementary rights of veterans (MH-3275)

Acts: `canton-unsko-sanski/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom` (317 norms), `canton-unsko-sanski/zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica` (291 norms).
Conventions: `corpus/conventions/social-protection.md`; candidate search: MH-3276. Read each `meta.json` `notes` for the versions.

- **Citing, social protection.** `st. N` is the N-th printed paragraph. Čl. 41, 42 and 43 occur twice: the norms at the end of the file (ids `#cl-41-1.2`, `#cl-41-2.2`, `#cl-41-3`, `#cl-42.2`, `#cl-43.2`) are of the independent articles of 7/01, and a condition says so.
- **Citing, veterans.** Čl. 3 has an unnumbered first paragraph: its norm sits on `čl. 3`. The items of čl. 7 st. (1) (a to z with š) have no `tač.` form: 23 norms on the paragraph. Points 1) and 2) at the end of čl. 40 st. (10) are `tač. 1` and `tač. 2`.
- **Two dates.** Norms written by 13/26 in the social protection law carry 'applies from 1 September 2026'. The transitional articles 130 to 136 are of 2000, and the norms with a day or a period say so.
- **Candidate search** done in MH-3276: `documentation/leads/mh-3276-usk-social-and-veterans.md` says what became of each lead.
- **Leads, not findings, social protection:** čl. 102 st. 2 (aid for a newborn claimed within 3 months of birth) against čl. 107 st. 1 (60 days, for čl. 93 and 100 to 103) and its st. 2 (a late request still counts from its month); čl. 102 st. 2 asks for the conditions of the child allowance, which
  čl. 90 does not list among the rights; čl. 107 st. 1, whose range 100 to 103 now takes in čl. 101a to 101d; čl. 25 and 115, which name a commission of čl. 9 that is gone; čl. 127 item 5, which cites čl. 99 (half-time pay) for records; čl. 98, which makes the employer pay before childbirth, where čl. 94 refunds what it pays under the
  centre's decision; čl. 43 and 75, the same duty twice; čl. 7 and 125, two names for the Ministry; čl. 3 st. 4 and 10 st. 4 (any motor vehicle excludes) against the federal law.
- **Leads, not findings, veterans:** čl. 22 st. (9) and 52 st. (7), which cite the wrong paragraph; čl. 31 st. (2) (business premises up to 150 m2) against čl. 33 st. (1) (100 m2); čl. 22 st. (2) e) and f), where the 0.6 % per month seems to count twice, and h), whose cap of 2 % is reached after five months of service; čl. 9 st. (1), whose last
  condition reads as its opposite; čl. 40 st. (2) (income **below** 50 % of the minimum pension) against st. (10) b) and čl. 40a (not **above** 50 %), so that exactly 50 % bars a veteran but not a widow; čl. 47 b) (no status or right for a person who already obtained 'a certain right' on any ground) against rights used more than once;
  čl. 28 st. (5), which dates the signing of the Dayton agreement to 14. 11. 1995; čl. 2 st. (1), (2), (5) and (7), with three different ends of the war period.

## Zakon o studentskom standardu and Pravilnik o radu doma učenika (MH-3563)

Acts: `canton-unsko-sanski/zakon-o-studentskom-standardu` (453 norms), `canton-unsko-sanski/pravilnik-o-radu-doma-ucenika` (53 norms)

- **Amendments.** 19/25 (in force 6. 8. 2025) changed only čl. 6 st. 6 and čl. 7 st. 1, 4 and 5; those norms say so. Čl. 6 st. 4 and 5 are of 8/18.
- **Printed slips, in conditions.** Čl. 13 st. 4 ('prekršaja iz stava (2) ovog Zakona'), 17 st. 4, 35 st. 6 ('društveni status' for health data), 56 f ('primjena' for promjena), 62 st. 4 (an incomplete sentence), 65 st. 3
  (a record the article does not order), 77 st. 1 b and c (a founder's consent that čl. 17 to 20 do not contain).
- **Two names.** The law says 'Unija studenata Univerziteta u Bihaću' and, in čl. 43 st. 3 and 69 st. 5, 'Unija studenata Unsko-sanskog kantona'; each norm keeps the name printed.
- **Rulebook.** Its closing part has no article number and so no norm: in force on adoption (27. 12. 2017), repeals 21/13 and the rulebook of 14. 6. 2017. Whether it still applies after 29/25 is open (`meta.json`).

## Rulebooks on surplus staff and hiring in schools (MH-3564)

Acts: `canton-unsko-sanski/pravilnik-o-kriterijima-za-prestanak-potrebe-za-radom-uposlenika` (13/19, 16/20, 15/24; 218 norms), `canton-unsko-sanski/pravilnik-za-prijem-u-radni-odnos-u-osnovnim-i-srednjim-skolama` (29/21; 103), `canton-unsko-sanski/pravilnik-za-prijem-u-radni-odnos-u-predskolskim-ustanovama`
(22/20; 68). Every paragraph and item is read; the forms (Obrasci) are not in the corpus.

- **Basis repealed.** The laws they were adopted under are gone (29/25 čl. 197 st. 1; 5/26). 29/25 čl. 194 st. 3 and 5/26 čl. 91 st. 4 keep earlier rules for procedures already begun, where not contrary to the law; whether the rulebooks apply
  to new ones is open, and every norm says so in its last condition.
- **Surplus rulebook after 15/24.** Čl. 29 st. 1 no longer orders a dismissal but a decision on assignment for the school year, with the contract unchanged for up to three years; st. 2 to 5, čl. 31 and čl. 33 still speak of termination. Čl. 23 st. 2 e)
  no longer sends the lists to the schools.
- **Citations.** Čl. 10 and 21 print no '(1)' on their first paragraph: cited `čl. 10 tač. a` and `čl. 21`. Printed slips in references are kept in the quote; a condition names the provision meant.

## Rulebooks on promotion and the professional exam of school staff (MH-3565)

Acts in `corpus/canton-unsko-sanski/`: `pravilnik-o-ocjenjivanju-i-napredovanju-u-predskolskim-ustanovama-i-osnovnim-skolama` (18/25, 193 norms), `pravilnik-o-ocjenjivanju-i-napredovanju-u-srednjim-skolama` (6/26, 194),
`pravilnik-o-polaganju-strucnog-ispita-nastavnika-i-strucnih-saradnika` (30/12, 102). Leads, not findings: `documentation/leads/mh-3565-usk-staff-promotion-exam.md`; candidate search: MH-3870.

- **18/25 and 6/26** have nearly the same text. The table of points is part of čl. 7: its rows are norms `#cl-7.4` and following, in the order of the table, in both acts.
- **6/26** calls the highest title of associates 'stručni saradnik savjetnik' in čl. 5 and 'stručni savjetnik saradnik' in čl. 6. Both are read as one title.
- **30/12**: every norm has a condition that its base law was repealed and that its application after 1 January 2026 is open (29/25 čl. 194 st. 3). In it 'nastavnik' covers professional associates and associates too (čl. 1 st. 1).
- The printed forms of the three acts are not in the corpus text.
