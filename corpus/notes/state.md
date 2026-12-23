# Notes on single acts: Bosnia and Herzegovina (state)

Notes on single acts (or a few acts) of this legal order, moved here unchanged from `corpus/README.md` by
MH-638. The general rules are in `corpus/README.md`; the conventions for kinds of act in `corpus/conventions/`.
Each section names its acts' directories under `corpus/`.

## Izborni zakon BiH (MH-243)

Acts: `state/izborni-zakon-bosne-i-hercegovine`

The Izborni zakon BiH numbers its articles per chapter and is cited so ("član 1.5 stav (2)"): its ids are `čl. 1.5`, `čl. 1.2b`,
`čl. 9.12a` (suffix letters in Latin lower case), norms ids `#cl-1.5-2`, `#cl-1.1a-t9`; `part` joins the chapter and sub-chapter
titles (`POGLAVLJE 9 - … / Potpoglavlje A - …`), and `scripts/corpus/election_law.py` builds it (MH-243).

## Zakon o ministarstvima i drugim organima uprave BiH (MH-479)

Acts: `state/zakon-o-ministarstvima-i-drugim-organima-uprave-bosne-i-hercegovine`

- The state Zakon o ministarstvima i drugim organima uprave BiH (MH-479, extracted in part: čl. 12, the Ministry for Human
  Rights and Refugees, for BIH-0164) gives each item of a ministry's list of competences ('nadležno je za: - …', dashes,
  no `tač.` form) one `competence` norm on the paragraph (`čl. 12 st. 1`, ids `#cl-12-1`, `#cl-12-1.2` … in the list's
  order), the action 'is competent for (item N) …', the quote the lead-in and the item joined by ' … '; the addressee is
  `ministry (Ministarstvo za ljudska prava i izbjeglice BiH)` as in the Zakon o azilu. Its paragraphs are not numbered
  but cited by position ('u članu 12. stav 1.'), so `st. P` is the P-th paragraph.

## Zakon o osnovama sigurnosti saobraćaja na putevima u BiH (MH-870)

Acts: `state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini`

- **Text.** The Assembly's unofficial consolidation of July 2026 without the words it prints struck through. A copy that shows
  čl. 199, 200, 202 or 221 as law has not left them out.
- **Lists.** Added items '9a)', '78a)' have no `tač.` form: their norms sit on the paragraph and the action starts '(tač. 9a) …'.
  The '1.' items of čl. 184 and 195 have none either.
- **Fines.** One norm per item of the penal articles (čl. 232–239). In force since 35/26 (May 2026): reckless driving (čl. 42a, 234b, 235a).
- **References the amendments left behind** (kept as printed, not reported by the linter where the target exists): čl. 227 to
  čl. 45, 222, 223 and 225; čl. 186 st. 11 to st. (9); čl. 235 st. 3 to tač. 27); čl. 246 st. 1 to čl. 235 tač. 33); čl. 236 tač. 25
  to čl. 172 st. 3 (st. 5 is meant); čl. 252 tač. 18 to the deleted čl. 202. `meta.json` explains each.

## Zakon o ličnoj karti državljana BiH (MH-870)

Acts: `state/zakon-o-licnoj-karti-drzavljana-bosne-i-hercegovine`

- Unnumbered paragraphs cited by position; items '1.' in čl. 5, 6, 13, 36 and 37 have no `tač.` form.
- čl. 19a applied only until 30. 6. 2008 (čl. 41a); each of its norms says so in `conditions`.
- čl. 7 st. 3: the authority that issues the card also decides on the appeal 'as second-instance body'; st. 4 adds an appeal to the
  Ministry of Civil Affairs. čl. 17 st. 1 (over 18: ten years) and st. 3 (over 60: permanent) overlap; st. 3 is the special rule.

## Zakon o putnim ispravama BiH (MH-890)

Acts: `state/zakon-o-putnim-ispravama-bosne-i-hercegovine`

- **Text.** Consolidated here from 4/97 and its amending acts, as no consolidated text is published. 19/01 has two laws: no. 122 enacts
  27/00 as the Assembly's law, no. 123 is a temporary rule. An amendment to a provision later replaced as a whole is not applied.
- Unnumbered paragraphs cited by position; items '1.' in čl. 6, 7, 7a, 7b, 13, 21, 25a and 25b have no `tač.` form.
- čl. 24a was in force only until 30. 6. 2008 (čl. 33a); each of its norms says so in `conditions`.
- **Leads, not findings.** čl. 28 st. 4 (Council of Ministers sets the price) and st. 5 (Ministry of Civil Affairs defines the prices by a
  special act), after 60/13 čl. 12 replaced the wrong paragraph; čl. 12 st. 2 and 4 (two ministries prescribe the same form); čl. 9 st. 1
  cites elements that čl. 8 no longer lists.

## Zakon o jedinstvenom matičnom broju (MH-890)

Acts: `state/zakon-o-jedinstvenom-maticnom-broju`

- **Text.** The Assembly's unofficial consolidation without the words it prints struck through, plus 84/15, which it lacks. Two
  departures from 103/11 and one lost item (čl. 15 item 3) are put right; `meta.json` lists them.
- Unnumbered paragraphs cited by position; items '1.' in čl. 5, 15 and 30 have no `tač.` form.
- The transitional time limits (čl. 37, 40–50) ran from the entry into force of the 2001 law; the norms keep them.
- **Leads, not findings.** čl. 3 st. 3: the authority that decided at first instance also decides the appeal 'as second-instance body', and
  st. 4 adds an appeal to the Ministry of Civil Affairs (as in the identity card law, čl. 7). čl. 8 gives the number to the authority of the
  place of birth 'in which the person is entered in the birth register', while the FBiH register law since 80/14 enters the birth by the
  mother's residence (čl. 13).

## Travel document price and shorter time limit (MH-972)

Acts: `state/pravilnik-o-cijeni-putnih-isprava`, `state/uputstvo-o-postupku-cijeni-i-nadleznosti-organa-za-izdavanje-putnih-isprava-u-roku-kracem-od-propisanog`

- **Text.** Both in 86/14, in force 12. 11. 2014. The Uputstvo does not say what becomes of the earlier instruction with the same title (55/09,
  103/13); the later act regulates the whole subject.
- čl. 5 of the Pravilnik keeps the prices of 56/14 (not in `corpus/`) for old forms of official and diplomatic passports while the stock lasts.

## Zakon o graničnoj kontroli, Zakon o Graničnoj policiji, Zakon o prebivalištu i boravištu, Zakon o strancima (MH-878)

Acts: `state/zakon-o-granicnoj-kontroli`, `state/zakon-o-granicnoj-policiji-bosne-i-hercegovine`,
`state/zakon-o-prebivalistu-i-boravistu-drzavljana-bosne-i-hercegovine`, `state/zakon-o-strancima`

- **Which law is in force.** Border control is the law of 2025 (7/25), not 53/09. An act that cites 'Zakon o graničnoj kontroli' with
  53/09, or the 'Zakon o nadzoru i kontroli prelaska državne granice' or the 'Zakon o kretanju i boravku stranaca i azilu', cites a
  replaced law; the Border Police law itself does (čl. 7, 15).
- **Penal items** of the border control law (čl. 80, 81) name the breached provision in brackets: it is in `refs`. Items 'aa)' to 'gg)'
  of čl. 80 st. 2 have no `tač.` form: their norms sit on the paragraph and the action starts '(tač. aa) …'.
- **Border zone.** The Border Police law (čl. 8) and the border control law (čl. 5 tač. h) both set 10 km from the border line.
- **References that do not fit** (kept as printed, explained in each `meta.json`): border control čl. 79 st. 2, 80 st. 2 tač. a, 81
  st. 1 tač. o, 82 st. 4 tač. a; Border Police čl. 9 st. 3, 16 st. 2, 22 st. 3; residence čl. 4 st. 2, 7a st. 2, 8 st. 10.
- **Transitional provisions of amending laws**: Border Police čl. 22a and 23a are 59/09's own; residence čl. 8a counts from 58/15.
- **Lists '1.'** in the Border Police law (čl. 6, 7, 10) and the residence law (čl. 3, 6, 30, 31, 32) have no `tač.` form.
- **Aliens law, norms (MH-966).** Items 'aa)', 'bb)' of čl. 6 have norms on the article whose action starts '(tač. aa) …'; the records
  of čl. 128 st. 1 (a to z, aa to ii) are one norm that lists them all.
- **Aliens law, references that do not fit** (quoted as printed, explained in `conditions`): čl. 34 st. 7 (st. 5 for st. 6), 50 st. 2 ('ovog
  zakona' for 'ovog člana'), 74 st. 4 (čl. 72 'stav (1) ovog člana'), 103 st. 4 (st. 3 names no foreigner), 125 (čl. 62 to 79 as Sections C and
  D; čl. 79 is in Section E), 129 st. 2 (čl. 128 st. 3 for st. 4), 137 st. 1 (the ruling of čl. 115 st. 4 as the Ministry's; it is the Service's).
- **Aliens law, leads for a candidate search** (read at extraction, not searched): Visa D bylaw with the Service's and the Ministry's consent
  (čl. 40 st. 4) or opinion (čl. 143 st. 2); identity certificate bylaw after the opinion of the Service (čl. 104 st. 1) or also of the
  Ministry of Civil Affairs (čl. 142 st. 1 tač. b); čl. 103 st. 2 lets the Border Police inspect the book of foreigners, čl. 134 st. 1 tač. c
  fines refusal only toward the Service and the police; čl. 5 st. 1 (administrative dispute against final acts) and čl. 110 st. 7.

## Zakon o zaštiti tajnih podataka (MH-899)

Acts: `state/zakon-o-zastiti-tajnih-podataka`

- **Police.** SIPA, not OSABiH, does the basic vetting of police officers and of civil servants and employees of police and security
  bodies in BiH (čl. 33 st. 2); they are vetted for the level POVJERLJIVO (st. 4). The Minister of Security issues the clearance (čl. 36).
- **The commission on appeals** is the one the Council of Ministers appoints (čl. 31 st. 2, 45 st. 1). čl. 15e, 87b and 87c call it 'iz člana
  14.' and 'člana 21. ovog zakona': articles of the amending law 12/09, not of this law. Not a defect found by the linter, since both exist.
- **'organi iz člana 30. stav (5)'** (čl. 30 st. 4, 36, 59 st. 2) are the authority's own structures, in st. 7 since 12/09.
- **čl. 39 st. 3** has two subjects after 12/09 čl. 20 ('generalni direktor OSABiH rukovodilac organa … obavijestit će'); do not build a
  finding on who informs without saying so.
- **Transitional provisions of 12/09**: čl. 83a, 87a, 87b, 87c; 'ovaj zakon' there is 12/09.
- **Overlap**: for persons employed in international organisations or foreign firms čl. 30a gives the clearance to the State Security
  Authority, čl. 37 to the Ministry of Security. Which body is the Authority is set by a decision of the Council of Ministers (38/06, not read).
- **Later law**: čl. 87 st. 2 lets this law prevail over rules not yet brought into line with it.
