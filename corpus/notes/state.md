# Notes on single acts: Bosnia and Herzegovina (state)

Notes on single acts (or a few acts) of this legal order, moved here unchanged from `corpus/README.md` by
MH-638. The general rules are in `corpus/README.md`; the conventions for kinds of act in `corpus/conventions/`.
Each section names its acts' directories under `corpus/`.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/notes/state--agriculture.md`: agriculture, animals, plants and veterinary matters.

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

## Travel document bylaws of 2009–2014 (MH-1023)

Acts: `state/pravilnik-o-nacinu-dostavljanja-podataka-i-razmjene-podataka-o-izdatim-putnim-ispravama-izmedju-centralnog-registra-i-nadleznih-organa`, `state/pravilnik-o-nacinu-zastite-podataka-o-izdatim-putnim-ispravama-u-centralnoj-evidenciji`, `state/uputstvo-o-tehnickim-uslovima-za-zastitu-podataka-kod-nadleznih-organa-za-izdavanje-putnih-isprava`, `state/uputstvo-o-nacinu-dostavljanja-podataka-u-centralnu-evidenciju-o-oduzetim-izgubljenim-unistenim-ili-ukradenim-putnim-ispravama-bih`, `state/uputstvo-o-nacinu-elektronske-provjere-podataka`, `state/pravilnik-o-postupku-izdavanja-pasosa-drzavljaninu-kojemu-pasos-nije-izdao-entitet`, `state/pravilnik-o-nacinu-preuzimanja-putnih-isprava`, `state/pravilnik-o-izgledu-i-sadrzaju-putnog-lista`, `state/pravilnik-o-vrsenju-nadzora-nad-provodjenjem-zakona-o-putnim-ispravama-bosne-i-hercegovine`, `state/pravilnik-o-izgledu-zajednickog-pasosa-bosne-i-hercegovine`, `state/uputstvo-o-nacinu-obavjestavanja-organa-nadleznih-za-kontrolu-putnih-isprava`, `state/uputstvo-o-nacinu-utvrdjivanja-ispunjavanja-uvjeta-za-izdavanje-putne-isprave-iz-clana-18-stav-3-zakona-o-putnim-ispravama-bih`, `state/uputstvo-o-nacinu-oduzimanja-i-ponistavanja-putnih-isprava`, `state/pravilnik-o-nadleznosti-i-nacinu-nabavke-obrazaca-putnih-isprava`, `state/pravilnik-o-obliku-sadrzaju-i-minimalnim-zastitnim-elementima-pasosa-diplomatskog-i-sluzbenog-pasosa`, `state/uputstvo-o-preuzimanju-putne-isprave-putem-punomocnika-i-putem-poste`, `state/uputstvo-o-tehnickim-uslovima-i-procedurama-za-upotrebu-mobilne-stanice-na-udaljenim-lokacijama`, `state/uputstvo-o-nacinu-uzimanja-biometrijskih-podataka-u-postupku-izdavanja-putnih-isprava`, `state/uputstvo-o-nacinu-podnosenja-zahtjeva-za-izdavanje-uvjerenja-o-cinjenicama-iz-sluzbene-evidencije-o-putnim-ispravama-elektronskim-putem`, `state/uputstvo-o-postupanju-u-slucajevima-kada-se-privremeno-ne-mogu-uzeti-otisci-prstiju-u-postupku-izdavanja-putnih-isprava`, `state/pravilnik-o-izgledu-i-sadrzaju-obrasca-zahtjeva-za-izdavanje-putne-isprave`

- **Text.** The thirteen acts of 45/09 and 55/09 rest on IDDEEA's copies, not on gazette pages; the later acts were compared with the
  gazette's PDF. Forms are left out. Printing slips are kept; `meta.json` lists them.
- **Amendment that misses its words.** 12/14 deletes the text after 'maloljetnom licu' in čl. 4 of the instruction on čl. 18 st. 3, which says
  'maloljetnoj osobi'; read as those words, so only the second sentence falls.
- **Lists** printed '1.' (mobile station čl. 2, 4) and 'a.' (lost documents čl. 4 st. 2) have no `tač.` form.
- **Leads, not findings** (read at extraction, not searched):
  - collection: 55/09 čl. 3 st. 1 allows a proxy only for applications taken by the mobile station and čl. 2 st. 1 otherwise requires collection in
    person, while 79/13 čl. 2 and 3 let every applicant choose a proxy or the post; 55/09 čl. 3 st. 3 accepts any certified power of attorney,
    79/13 čl. 3 st. 2 only a notary's or a consular office's;
  - instruction on čl. 18 st. 3: čl. 6 awaits an opinion of the social service 'in the cases of čl. 4', which čl. 4 no longer asks for since 12/14; čl. 5
    lets the authority decide without the consent of a parent who refuses it, a case čl. 18 st. 3 of the law does not list;
  - seizure: čl. 4 st. 5 (any seizure bans a new document) against the law's čl. 23; čl. 6 st. 2 (physical destruction) with st. 3 (return to the holder);
  - lost documents: čl. 2 st. 1 has the holder report to the police, the law's čl. 19a st. 1 to the authority issuing travel documents; čl. 4 st. 4
    has a found document destroyed;
  - passport not issued by an entity: čl. 4 names the Žalbeno vijeće, the law's čl. 22 the Council of Ministers;
  - putni list: 9/15 and the law's čl. 12 st. 2 and 4 (two ministries prescribe the same form);
  - passport form: čl. 6 tač. b (page 34) with čl. 8 st. 2 of the law; mobile station čl. 2 cites čl. 15 of the law for entity authorities;
  - biometric data: čl. 5 st. 3 (index finger of low quality) goes beyond čl. 19c st. 2 of the law; čl. 7 st. 2 delays čl. 19c st. 4 of the law.

## Bylaws on the personal number, subsequent entry and special travel documents (MH-1024)

Acts (all `state/`): the rulebooks and instructions on the JMB (39/02 with 2/09, 86/13, 91/13), `uputstvo-o-naknadnom-upisu-…` (30/16),
`pravilnik-o-izdavanju-diplomatskih-pasosa`, `pravilnik-o-izdavanju-sluzbenih-pasosa-i-viza`, `pravilnik-o-putnoj-ispravi-za-izbjeglice`,
`pravilnik-o-putnoj-ispravi-za-lice-bez-drzavljanstva`, `pravilnik-o-putnom-listu-za-stranca` and the two on their application forms

- **Text.** The three rulebooks of 39/02 come only from IDDEEA's Croatian copies; 2/09 amends two of them, the one on supervision keeps the
  ministry's old name. The diplomatic passports text has 28/18 and 36/20 applied; its lists of officials are `Lista A` and `Lista B`.
- **Leads, not findings** (searched by MH-1054, results in `documentation/leads/mh-1054-number-and-special-travel-document-bylaws.md`). Stateless persons, čl. 7 st. 1 tač. c: refusal while proceedings run 'osim ako nema saglasnosti' (except if there is
  *no* consent), the reverse of the Zakon o strancima čl. 44 st. 1 tač. a ('osim ako postoji saglasnost'). Refugees and stateless persons, čl. 5 st. 4
  tač. d: one parent with custody applies alone 'osim u slučaju da … *nije* uvjetovano saglasnošću oba roditelja', again the reverse of what is meant.
- Stateless persons, čl. 7 st. 1 tač. f refuses a request filed 'three months before' the stay expires; the refugees' rulebook (čl. 5 st. 1)
  requires filing at the latest three months before the refugee card expires. The Zakon o strancima čl. 44 has no such ground, nor those of tač. a, e, g
  and st. 2.
- Stateless persons, čl. 13 st. 7 cites the delivery 'iz stava (8)'; it is in st. (6). Refugees, čl. 12 st. 1 tač. c cites 'člana 7. stav (1)'; čl. 7
  numbers no paragraph. Refugees, čl. 13 st. 7: a seizure bans a new document with no end; for stateless persons (čl. 13 st. 8) the ban ends with its reasons.
- Refugees and stateless persons, čl. 8 st. 1: a refusal is reasoned only if the applicant expressly asks, though čl. 8 st. 2 gives an appeal.
- Putni list, čl. 4 st. 1 tač. d: who issues it is said only in the Zakon o strancima čl. 43 st. 4 (DKP BiH, with prior consent).
- Personal number, čl. 3 refers to čl. 14 of the law, which has since been deleted. Official passports, čl. 3 st. 1 cites the travel documents law as
  '99/99' (9/99).

## Rulebooks on the registers of the Agency for identification documents (MH-1720)

Acts: `state/pravilnik-o-nacinu-pristupa-evidencijama-i-razmjeni-podataka` (35/09, 55/15), `state/pravilnik-o-sadrzaju-i-nacinu-vodjenja-evidencija` (55/15)

- **Text.** 35/09 rests on IDDEEA's copy; how 55/15 was read and which references it left behind (čl. 11 st. 5, 13 st. 4) is in `meta.json`.
- **What they say on čl. 9 st. 3 of the Law** (who may get data, on which grounds; read at extraction, not searched). The Law gives data to a source authority, and to a
  receiving authority expressly authorised by law or unable to do its legal duties without them; čl. 9 st. 2 names only these two, čl. 8 st. 1 tač. f also 'pravnim licima'.
  - access čl. 5 tač. b keeps the second ground, but čl. 9 st. 1 is wider: tasks within the authority's competence or 'ostvarivanje njegovih zakonitih interesa';
  - access čl. 5 tač. c and 7a: legal persons with a 'pravni interes' may get permanent access, a ground čl. 9 st. 3 does not have; čl. 8 st. 2: natural persons
    under the laws on access to information and personal data;
  - access čl. 10 st. 1 tests a request by 'uslova iz člana 8. Zakona', not čl. 9; the director refuses with no ground stated and no word of the
    minister of civil affairs, who decides finally under čl. 9 st. 3 tač. g of the Law when a transfer is refused for an evident breach;
  - content čl. 19, 25, 31, 53 (st. 2) and 50 st. 2: fingerprints only on an order of a court or prosecutor or in cases of a law or treaty, with a
    separate decision of the director; čl. 53 st. 1 tač. l still lists them among the data open to any receiving authority;
  - content čl. 48 st. 2: data of the central voters' register go only to the Central Election Commission.
- **Other leads.** Access čl. 17 st. 1: in force from the consent of the Council of Ministers, before publication. Content čl. 27 tač. d, 31 st. 2: fingerprints in the register
  of driving licences. Content čl. 14 tač. b cites the aliens and asylum law since replaced (Zakon o strancima 88/15).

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

## Zakon o državljanstvu BiH and the guarantee rulebook (MH-1405)

Acts: `state/zakon-o-drzavljanstvu-bosne-i-hercegovine`, `state/pravilnik-o-izdavanju-garancije-u-postupku-sticanja-drzavljanstva-bosne-i-hercegovine`

- **Article numbers.** The law is the official consolidated text of 22/16, which renumbers it. Earlier acts (the guarantee rulebook 7/14, 87/13) cite
  the old numbers: 11a = 12, 12 = 13, 12a = 14, 13 = 15, 14 = 16, 30 = 31, 31 = 32, 33 = 34, 33a–33c = 35–37, 35 = 39, 38 = 42, 43a = 48, 43b = 49 (old =
  new); points '1.', '2.' became 'a)', 'b)'. čl. 1–11 and 19–24 keep their numbers. The rulebook's `refs` name the new ones.
- **A number the consolidation left behind.** čl. 9 st. 1 tač. f and čl. 10 tač. b name the bilateral agreement 'iz člana 14.'; it is in čl. 16.
- **Lists.** čl. 28 st. 2 tač. b has items '1)', '2)' and dashes: three norms on tač. b, the item named in `conditions`. čl. 35 st. 1 tač. a and b
  name their items in the action.
- **Two doubts of MH-1056** (for MH-1414). BIH-1936: čl. 28 st. 2 tač. a gives a child of parents with different entity citizenships that of the
  entity of birth; agreement counts only for a birth abroad (tač. b). BIH-1942: the rulebook's čl. 5 st. 1 frees stateless persons, refugees and
  returned emigrants from the guarantee; the law's čl. 12 and 13 st. 1 do not list čl. 9 st. 1 tač. l among the conditions they are freed from.
- **Leads, not findings** (read at extraction, not searched):
  - law: čl. 27 (loss of the entity citizenship ends that of BiH) with čl. 17 (nobody may become stateless); čl. 19 st. 3 (renunciation takes effect
    when the ruling is sent by post) with čl. 24 st. 1 (when it is served); čl. 22 st. 2 (no consent of a child over 14 on the adopter's request) with
    čl. 19 st. 2 (consent in every case); čl. 23 tač. c (withdrawal where čl. 9 and 10 were not met) for persons čl. 12, 13 and 15 free from them;
  - rulebook: čl. 5 st. 2 (the 'competent authority' may exempt from the guarantee) with st. 3 (the Ministry takes the ruling); čl. 5 st. 1 with čl. 9
    st. 1 tač. l of the law (no exemption there for a state with an agreement); čl. 3 st. 1 (guarantee for čl. 10 and 11, which do not ask for one);
    čl. 2 st. 3 refers to the foreigner 'iz člana 2. stav 1.', named only in čl. 3 st. 1.

## Zakon o Visokom sudskom i tužilačkom vijeću BiH (MH-1431)

Acts: `state/zakon-o-visokom-sudskom-i-tuzilackom-vijecu-bosne-i-hercegovine`

- **One Council.** Čl. 91 abolished the councils of BiH, of RS and of the Federation on 1. 6. 2004; čl. 92 ended their laws; the present Council is
  their successor. 'Visoko sudsko i tužilačko vijeće Federacije' in the FBiH Constitution (čl. V.11, VI.7) and in cantonal texts names an abolished body.
- **Relation to other laws.** Čl. 93 ends provisions of the laws of the entities and of Brčko that do not agree with this law. It says nothing of
  constitutions. Check it as an override before recording a collision with an entity or cantonal law.
- **Addressees.** 'Vijeće' is always the Council. The disciplinary bodies are the prvostepena and drugostepena disciplinska komisija, the Ured
  disciplinskog tužioca (čl. 64 and after) and, in the last instance, the Council. 'Odjel' in čl. 86b and after is the department of the Secretariat
  that runs the procedure on property reports.
- **Points of čl. 17** are printed '(1)' to '(31)' and cited here as `čl. 17 tač. 22`.
- **Two versions of the offences.** Čl. 56 and 57 stand in the wording of 63/23, for offences from 23. 12. 2023; earlier ones fall under the wording
  of 25/04, which is not in `articles.jsonl`. Čl. 86 to 86e apply from 28. 2. 2025. See `meta.json`.
- **What it answers for judges in the cantons**: appointment of judges and court presidents čl. 17 tač. 1, 27, 28, 36; retirement at 70 čl. 90; end of
  the mandate čl. 88; cut in pay up to 50% for up to a year as a disciplinary measure čl. 58 st. 1 tač. c; immunity for opinions and decisions
  only čl. 87 (used in BIH-0029, 1562, 1816, 1817, 1818).
- **Leads, not findings** (read at extraction, not searched): čl. 48 st. 2 sends the additional judge to čl. 46 for the solemn declaration, which is in
  čl. 47; čl. 86g tač. d cites čl. 86d st. 7 where the other bodies are in st. 8; čl. 87 (immunity for opinions and decisions) with cantonal
  constitutions that free judges from liability for any act done in office.

## State rulebooks on evidence, records and persons of special benefit (MH-1415)

Acts: `state/pravilnik-o-preciziranju-dokaza-o-ispunjavanju-uvjeta-za-sticanje-drzavljanstva-bosne-i-hercegovine`, `state/pravilnik-o-vodjenju-evidencija-o-sticanju-i-prestanku-drzavljanstva-bosne-i-hercegovine`, `state/pravilnik-o-postupku-prijema-u-drzavljanstvo-bosne-i-hercegovine-lica-od-narocite-koristi`

- **Article numbers.** All three cite the law by the numbers before 22/16 (table in the section above): čl. 9 st. 1 tač. 5 and 7 are now tač. e and g, 11a
  is 12, 13 is 15, 33a to 33c are 35 to 37, 43b is 49.
- **Text of 67/09.** It is a ministry's copy, not compared with the gazette page. A Croatian text on a law firm's site has a bracketed remark after čl. 4
  st. 2 (evidence of no conviction and no proceedings), which reads like an editor's comment. Check čl. 4 in the gazette before a finding relies on its list.
- **čl. 3 of the evidence rulebook** prints an exemption (citizens of Srbija, Hrvatska, Crna Gora) as item d) of a list of proofs; its norm is a `permission`.
- **Leads, not findings** (read at extraction, not searched):
  - evidence: čl. 3 tač. d frees the citizens of three states from the proof, while the law's čl. 9 st. 1 tač. c keeps the condition for every foreigner; čl. 7 st. 2
    (an expulsion before the refugee status does not matter) with the law's čl. 12 st. 1, which does not free refugees from čl. 9 st. 1 tač. d; čl. 4 (evidence from
    the country of origin without exception) with čl. 9 st. 1 tač. g (unless the evidence cannot reasonably be asked for); čl. 7 st. 1 counts the eight
    years 'prije podnošenja zahtjeva', the law's tač. e 'od podnošenja zahtjeva';
  - records: čl. 9 lists no JMB, while the law's čl. 35 st. 3 has the records of čl. 36 hold it if assigned; čl. 8 names two dates for the end of
    citizenship (ruling served, ruling published), to compare with the law's čl. 24;
  - special benefit: čl. 3 st. 4 (no special reasons) and st. 5 (the applicant is only informed) with the law's čl. 34 st. 1 (a refusal gives reasons in writing;
    its first sentence names the bodies of čl. 31 st. 1 and 2, not the Council of Ministers of st. 3); the law's čl. 15 frees only from čl. 9 st. 1 tač. a, b and f, while čl. 4
    asks for no evidence of the others (language, income, taxes, no conviction, guarantee); čl. 6 sends the records to the Uputstvo 27/00 (section below), the
    records rulebook of 2014 (čl. 2 tač. c, 7) sets their content anew.

## Uputstvo on the central record of naturalised citizens (MH-1428)

Acts: `state/uputstvo-o-vodjenju-centralne-evidencije-lica-koja-su-stekla-drzavljanstvo-bih-putem-naturalizacije`

- **Text.** A ministry's copy, not compared with the gazette page. Unnumbered paragraphs cited by position; the list of čl. 3 has dashes, one norm holds its twelve data.
- **A reference that does not fit.** čl. 4 st. 2 names the data 'iz člana 3. stav 2. Uputstva'; čl. 3 has no second paragraph, its list is meant. The linter leaves it
  unresolved ('Uputstva' alone is no anchor).
- **Is it still in force?** No act list shows a repeal. The records rulebook 7/14, issued under other articles of the law (33c and 43b, now 37 and 49), sets the Ministry's
  records on acquisition without naming the Uputstvo; 67/09 čl. 6 relies on it. A finding has to say how it reads this (a later act on the same subject may have replaced it).
- **Leads, not findings** (read at extraction, not searched; for MH-1427):
  - data: čl. 2 st. 3 forbids any datum outside the Uputstvo, and čl. 3 lists one parent and no sex, former name, residence, state of birth, date of acquisition or
    protocol number, all of which 7/14 čl. 7 has in the record of acquisition. They collide only if the central record and the record of 7/14 čl. 2 are the same;
    for persons of special benefit both apply by the text (67/09 čl. 6, 7/14 čl. 2 tač. c);
  - personal number: čl. 3 enters the JMBG without condition, the law's čl. 35 st. 3 and 7/14 čl. 7 only 'ako je određen';
  - end of citizenship: čl. 6 (data of persons whose citizenship ended are no longer kept) with the law's čl. 35 st. 1 tač. b and 7/14 čl. 3 and 8 (a record of them is
    kept). The Uputstvo speaks of the central record only, so both can be obeyed with two records;
  - scope: the title and čl. 1 st. 1 speak of naturalised persons after 6 April 1992, čl. 1 also of 'all citizens of BiH'; the law's čl. 35 st. 1 tač. a item 3 and 7/14
    čl. 2 tač. b stop at 1 January 2006;
  - deputies: čl. 5 needs the authorisation of the minister and 'dva zamjenika ministra', while the state law on ministries
    (`state/zakon-o-ministarstvima-i-drugim-organima-uprave-bosne-i-hercegovine`) čl. 20 st. 3 gives a minister one deputy;
  - access: čl. 5 (only on the authorisation of the minister and two deputies) with čl. 7 st. 1 of the Uputstvo itself (the citizen's right to the data) and the law's čl. 39
    st. 3 (the Ministry issues a certificate on data it holds).

## Zakon o prekršajima BiH (MH-1466)

Acts: `state/zakon-o-prekrsajima`

- **Scope.** Misdemeanours set by laws of BiH and decisions of the Council of Ministers (čl. 1, 4), tried by the courts of the entities and Brčko (čl. 9).
- **Which law the court applies.** Čl. 8 st. 2: the state rules of chapter II (čl. 17–25: sanctions, limits of fines, protective measures, concurrence,
  limitation) come first; general questions they leave open, for example mitigation, follow the entity or Brčko misdemeanour law of the court. Name
  that law in a finding that rests on such a question; only the Federation's is in `corpus/`.
- **Concurrence** (čl. 21) and two fine ranges: `docs/method/conflicts.md`, "Two fine ranges for one act".
- **Misdemeanour order** (čl. 27 st. 2): only for a fixed fine, one a formula gives, or the least fine of a range.
- **Norms** (MH-1475): all 53 articles. Čl. 37 st. 2 and 4 carry the wrong references as printed (čl. 31, 39), with the articles that fit in `conditions`.
- **Differs from the FBiH law** (63/14, 19/25), which governs other misdemeanours, so a difference is not a conflict in itself: identity document held
  72 hours (čl. 6 st. 4; FBiH 24); limitation one and two years, by law up to three in some fields (čl. 22; FBiH two, three and five);
  order left on a parked vehicle still allowed (čl. 29 st. 2).

## Zakon o komunikacijama (MH-1659)

Acts: `state/zakon-o-komunikacijama`

- **Norms**: all 51 articles, every paragraph and list item; unnumbered further lines (čl. 30 st. 2, 40 st. 2, 44 st. 5, 45) are norms on the
  paragraph they follow.
- **Deadlines from 'stupanja na snagu ovog zakona' in inserted text**: čl. 4 st. 4 (one month) and čl. 39 st. 4 (15 days) were inserted by 75/06 and
  98/12; the norms read them as running from the amending law, since 31/03 had long been in force. `deadline_from` says so.
- **Spent provisions**: čl. 49 (Implementation Board, until 31. 12. 2004) and the power to suspend duties for up to three years from entry into force
  (čl. 21 st. 5, čl. 22 st. 2) are extracted with those limits in `conditions` or `values`.
- **'može biti ovlašten(a)'** (čl. 15 st. 6, čl. 35 st. 5): the act does not say who gives the authorisation; the norms keep it as a condition.
- **čl. 46 st. 3 d)**: the fines have a maximum only (150.000 KM; 300.000 KM when breaches are repeated), and the item does not say whom they may be
  imposed on: its norms name `any person`.

## Zakon o državnoj službi u institucijama BiH (MH-1516)

Acts: `state/zakon-o-drzavnoj-sluzbi-u-institucijama-bosne-i-hercegovine`

- **Unofficial, and 18/24 applied by the project**: name that in a finding; check the words in the amending law it rests on.
- **Two ways to cite.** The law cites "člana 4. stav 1." and also "člana 4.1.", "7.1.b)", "čl. 20.3" for article, paragraph, item.
- **Left behind by renumbering, not conflicts by themselves**: čl. 19 cites čl. 32 st. 4 (now st. 3); čl. 29 st. 5 cites čl. 28 st. 3 for the
  reserve list (now st. 5); čl. 63a st. 9 a) cites čl. 28 st. 8 (now čl. 21a). See the notes in `meta.json`.
- **Pay** (čl. 36–44) was deleted by 43/09; the state pay law of the institutions governs it and is not in `corpus/`.
- **Not civil servants**: the persons of čl. 4; only the articles čl. 4a and 5 list apply to the secretaries of the houses and to advisers.
  Employees without the status of a civil servant fall under Zakon o radu u institucijama BiH.
- **Norms** (MH-1521): all 68 articles with text, every paragraph and list item. Conventions: `corpus/conventions/internal-affairs--civil-service.md`. 18/24 is in force from
  23. 3. 2024 (published 15. 3. 2024; its čl. 19: the eighth day after publication); only its changes are marked in `conditions`.
- **Leads, not findings** (read at extraction, not searched; MH-1525 takes them):
  - annulled advertisement: čl. 21a bars advertising the same post for one year from the publication of the advertisement; čl. 63a st. 9 a) fines doing it within one year of the annulment;
  - court review: čl. 63 st. 3 a) makes all decisions of the Board reviewable by a court; čl. 55 st. 6 excludes the administrative dispute for a warning or reprimand; čl. 63 st. 7
    names only the public competition;
  - who appraises: čl. 30 st. 2 (the head of the institution, for managing civil servants), st. 3 (the minister and the deputy, for the secretary and the assistant minister), st. 5 (the direct
    superior, for all); čl. 29 st. 2 (the minister and the deputies, for the probation);
  - appointment of managing civil servants: čl. 28 st. 3 allows a time limit shorter than 30 days by a special regulation, st. 4 has the Agency warn 'u roku od pet dana prije isteka roka';
  - severance pay: čl. 52 (none on losing the status, unless the pay law provides otherwise), čl. 33 st. 3 c) (a surplus civil servant has the right 'u skladu sa zakonom');
  - stricter measure: čl. 55 st. 3 b) has the institution forward the case 'uz prethodno pribavljeno mišljenje institucije', its own opinion;
  - absence: čl. 50 st. 1 m) ends the employment after more than five working days in a row, čl. 54 st. 2 i) makes every unjustified absence a breach of duty with the measures of čl. 56;
  - trainees: čl. 63a st. 10 c) fines employing a trainee contrary to čl. 28a, which does not speak of trainees;
  - register: čl. 62a st. 8 set the time limit at two years from 23. 3. 2024; whether the register was set up was not checked;
  - time limits: the appeal of eight days and the action of 15 days (čl. 63 st. 5) against the Zakon o upravnom postupku and the Zakon o upravnim sporovima;
  - the system law on indirect taxation, čl. 12, keeps čl. 42 of this law applicable to the Authority's staff, but 43/09 deleted čl. 42 (for MH-1517).

## Zakon o Upravi za indirektno oporezivanje (MH-1514)

Acts: `state/zakon-o-upravi-za-indirektno-oporezivanje`

- **Norms** (MH-1514): all 70 articles, every paragraph and list item. Conventions: `corpus/conventions/tax.md`.
- **Which law governs the staff.** Čl. 34 st. 3 and 4: the state laws on the civil service and on labour in the institutions of BiH apply unless this law or the Zakon o
  sistemu indirektnog oporezivanja says otherwise. The Zakon o državnoj službi u institucijama BiH was not in `corpus/` then (ingested in MH-1516, norms in MH-1521), so nothing here was
  compared with it; the labour law is (`state/zakon-o-radu-u-institucijama-bosne-i-hercegovine`). The system law's čl. 12 st. 1 leaves out čl. 19 (2), Chapter V
  (but for čl. 42) and Chapter VIII of the civil service law for the Authority's staff.
- **References that do not fit**, kept as printed, with the paragraph that fits in `conditions` and `refs`: čl. 58 st. 3 ('težih povreda … iz stava (1)'; the serious breaches are in
  st. 2, and čl. 57 st. 4 cites 'člana 58. stav (2)' for them); čl. 32 st. 7 ('disciplinski, prekršajni ili krivični postupak iz stava (4)'; st. 4 is on civil liability, st. 6 on these three).
- **Who imposes a measure**: čl. 59 and 60 name no actor; the addressee of čl. 60 comes from čl. 61 st. 1 and 2, that of čl. 63 st. 2, 3 and 5 from čl. 63 st. 7.
- **Leads, not findings** (read at ingest and extraction, not searched):
  - the two wrong references above;
  - disciplinary rules: čl. 57 st. 4 has the director adopt the rulebook on the disciplinary procedure, with no approval; the system law's čl. 12 st. 5 has the director submit the rules
    on the disciplinary procedure to the Governing Board for approval;
  - discipline: čl. 60 (fines of 5% to 15%, and 15% to 30% for up to six months) and čl. 62 (limitation: 12 months from the breach, two years from learning of it) against the civil service law, once it is in `corpus/`;
  - weapons and powers: čl. 29 st. 2 and čl. 31 st. 5 leave the detailed rules to the Governing Board on the director's proposal, čl. 38, 54 and 57 leave others to the director alone:
    compare with the system law's čl. 8 and 14;
  - force: čl. 31 st. 1 and čl. 29 st. 1 tač. r allow 'opravdanu silu' without grades or means, čl. 32 asks for a report only afterwards;
  - light weapon: čl. 29 st. 1 tač. s gives the right without condition, čl. 31 st. 1 only 'ako je to predviđeno zakonom ili podzakonskim aktom', st. 2 and 3 only with an approval;
  - operational managers: čl. 26 st. 1 refers to the system law, whose čl. 8 st. 8 limits them to two terms of four years and makes them 'odgovorni … samo direktoru'; čl. 27 makes heads of units
    answer also to the head of department and the assistant director;
  - appraisal: čl. 50 st. 7 gives the general rulebook to the Governing Board, čl. 52 st. 9 the one on probation and čl. 50 st. 1 the appraisal forms to the director.

## Zakon o slobodi pristupa informacijama na nivou institucija BiH (MH-1278)

Acts: `state/zakon-o-slobodi-pristupa-informacijama-na-nivou-institucija-bosne-i-hercegovine`

- **Norms**: all 53 articles, every paragraph and list item.
- **References that do not fit**, kept as printed: čl. 26 st. 2 tač. d (čl. 2 st. 3, which does not exist), čl. 49 st. 1 (čl. 28 st. 10; st. 11 fits), čl. 50 st. 2 (čl. 32; čl. 33 fits),
  čl. 17 st. 9 (an annual report of st. 6 and 7, which are on quarterly ones), čl. 28 st. 7 (čl. 19 st. 3).
- **Garbled condition**: čl. 19 st. 5 ('osim ako … i ako bi se … onemogućilo') read literally lifts the restriction where publication does harm.
- **Pairs compared and dropped**: `documentation/leads/mh-1278-freedom-of-information.md`.

## Pravilnik o ulasku i boravku stranaca (MH-1722)

Acts: `state/pravilnik-o-ulasku-i-boravku-stranaca`

- **Norms**: all 102 articles, every paragraph and list item. The forms are not in the corpus.
- **Who receives the potvrda o identitetu**: čl. 34 st. 3 (25/16, not amended): 'Strancu koji ne posjeduje važeću putnu ispravu, a kojem je odobren privremeni boravak iz humanitarnih
  razloga iz člana 58. stava (2) Zakona izdaje se potvrda o identitetu u koju se unosi dozvola boravka. Potvrda o identitetu je numerisana, bijele boje, veličine (125+0,75) mm x
  (88+0,75) mm, sastoji se od osam strana i služi kao identifikacioni dokument na teritoriji BiH i ne može se koristiti za prelazak državne granice.' Form: Obrazac 16 (st. 4).
  The law's own rule is čl. 58 st. 9. Both name only residence under čl. 58 st. 2; residence under st. 3 (criminal proceedings), which čl. 34 st. 1 and st. 2 tač. e also cover, is in neither.
- **References that do not fit**, kept as printed: čl. 20 st. 9 (čl. 17 for the way the visa sticker is entered; čl. 16 fits).
- **Read beside the law at extraction, not searched**: the leads are in MH-1729.

## Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka BiH (MH-1714)

Acts: `state/zakon-o-agenciji-za-identifikacione-dokumente-evidenciju-i-razmjenu-podataka-bosne-i-hercegovine`

- **Norms**: all 26 articles, every paragraph and list item. The text is the Agency's copy, not compared with the gazette.
- **Passive clauses**: čl. 9 st. 3 tač. g (who informs the minister) and čl. 22 st. 1 (who completes the appointment) name no one; the norms say from where the addressee is taken.
- **Leads, not findings** (read at extraction, not searched):
  - access: čl. 9 st. 1 has the Agency allow 'nesmetan pristup, prijenos i razmjenu podataka' between competent authorities, st. 3 transfers data only on a request that meets its rules,
    and lets the director refuse or stop a transfer; st. 3 may simply be the special rule;
  - price of travel documents: čl. 4 st. 3 (the Council of Ministers, on the Agency's proposal) agrees with čl. 28 st. 4 of the Zakon o putnim ispravama, not with its st. 5 (the Ministry of
    Civil Affairs defines the prices by a special act); see also the lead in the notes on that law;
  - standards of the Centre: čl. 5 st. 4 gives them, with 'sva druga pitanja značajna za funkcioniranje Centra', to the Council of Ministers on the director's proposal, čl. 23 st. 3 tač. d to the
    director alone, without consent;
  - rules of data exchange: čl. 21 tač. e (decision of the Council of Ministers), čl. 23 st. 2 tač. b (rulebook of the director with its consent), čl. 9 st. 2 (the Agency's technical and operational rules);
  - content of the registers: čl. 21 tač. b (special decision) and čl. 23 st. 1 tač. b (rulebook), both of the Council of Ministers;
  - rulebook on internal organisation: čl. 19 st. 2 tač. a has the director propose it to the Council of Ministers, čl. 23 st. 2 tač. a has the director adopt it with the Council's consent;
  - inventory of equipment: čl. 23 st. 1 tač. c (on the director's proposal), čl. 24 st. 3 (also with the prior consent of two ministers); čl. 24 st. 1 gives the Agency all property of the
    Directorate, st. 2 gives part of the equipment to the authorities that use it;
  - data protection rules: čl. 11 st. 3 and čl. 23 st. 1 tač. a (the Council of Ministers) against čl. 6 and čl. 40 st. 3 of the Zakon o ličnoj karti (the Agency).
