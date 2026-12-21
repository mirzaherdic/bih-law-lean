# MH-236: Kanton 10 (Hercegbosanska županija), spatial planning and construction — candidate search

Acts:

- **ZPU**: `corpus/canton-10/zakon-o-prostornom-uredjenju` (Zakon o prostornom uređenju, Narodne novine Hercegbosanske
  županije 12/14, in force 2. 8. 2014, as published; 116 articles, coverage complete, MH-235).
- **ZG**: `corpus/canton-10/zakon-o-gradjenju` (Zakon o građenju 3/16, adopted 29. 2. 2016, in force 17. 5. 2016, as
  published; 101 articles, coverage complete, MH-235).

No amending act of either was found (MH-235). ZG is the later act; ZPU čl. 61 st. (2) sends the terms of interventions to
'županijskim Zakonom o građenju', which is now ZG.

Federal and state law read where it binds the canton: FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou
FBiH (2/06 … 72/24; **FBiH**) čl. 1, 6–34, 116a; FBiH Zakon o upravnom postupku (**ZUP**) čl. 1, 2, 11, 12, 14, 158,
260–261; the state Zakon o javnim nabavkama only as ZPU čl. 39 st. (2) and čl. 88 st. (4) cite it. The record is
`documentation/screening/mh-236.json`. The twins of the other cantons' searches (MH-155 to MH-227) were each checked (table
at the end).

## What was read

Every article of both acts, in this session. First the subjects (ZPU čl. 1, ZG čl. 1), the definitions (ZPU čl. 2 items
1–27, ZG čl. 2 items 1–35) and the transitional and final provisions (ZPU čl. 110–116, ZG čl. 94–101); then ZPU čl. 3–109
and ZG čl. 3–93 in order, pairwise within each act, against the other act where they cross-refer (ZPU čl. 59–96 against
ZG čl. 40–56; ZPU čl. 74, 83 against ZG čl. 2 item 5, 41, 51–52; ZPU čl. 101–107 against ZG čl. 76–86), and against the
federal provisions above. The candidates' provisions, the schedules' provisions and every lead below were reread against
the articles.

## Candidates added (6)

- **BIH-0897** (permission_conflict, cross_jurisdiction, medium): ZPU čl. 36 st. (4) with čl. 8 tač. d) (the building
  ban adopted with the decision to make a detailed plan lasts until the plan is adopted, at most three years) vs FBiH
  čl. 23 st. 4 (at most two years). Twin of BIH-0767 (SBK) and BIH-0813 (ŽZH).
- **BIH-0898** (permission_conflict, cross_jurisdiction, medium): ZPU čl. 30 st. (3) (an amendment of a detailed plan may
  be adopted at the earliest three years after the plan) vs FBiH čl. 22 st. 4 (at the earliest five years). New shape:
  the other cantons' acts set a period for the initiative only, which MH-173 to MH-200 found compatible (an initiative is
  not the adoption); ZPU čl. 45 st. (3) (initiative after three years) is the compatible half here too.
- **BIH-0899** (permission_conflict, cross_jurisdiction, medium): ZPU čl. 44 st. (2)–(3) (shortened amendment procedure,
  the proposal straight to the Assembly or council) vs FBiH čl. 23 st. 5 and čl. 29 st. 3. Twin of BIH-0722, 0768, 0849;
  st. (3) does not say it describes the shortened procedure (written as a doubt).
- **BIH-0900** (permission_conflict, cross_jurisdiction, low): the passed exam as a condition of designers, contractors'
  engineers, site managers, supervising engineers, auditors and commission members (ZG čl. 20 st. (9), 21 st. (10)–(11),
  22 st. (2), (7), 23 st. (2), (9), 24 st. (2), 26, 36 st. (4), 63 st. (6), (8); ZPU čl. 14) vs FBiH čl. 30 st. 3. Twin of
  BIH-0550 … 0850. ZG čl. 26 and ZPU čl. 14 say 'propisan posebnim zakonom' (written as a doubt).
- **BIH-0901** (duty_conflict, cross_jurisdiction, low): ZPU čl. 65 st. (1) tač. c), st. (2) and čl. 80 st. (2) tač. a)
  (the cadastral extract with the request for a location permit or information; the body calls for it) vs ZUP čl. 158
  st. 4 and čl. 14. Twin of BIH-0852 (KS). The Kanton 10 acts have no clause by which the body obtains the extract itself.
- **BIH-0902** (permission_conflict, intra_act, low): ZG čl. 20 st. (9) (a natural person building his own individual
  house may design and supervise it himself) vs čl. 20 st. (4) (an investor who is designer and contractor must entrust
  supervision to another). Found by schedule `k10-zg-20`; shape of BIH-0778 (HNK).

## Tool runs

- Schedule `k10-zg-41` (ZG čl. 41 st. 1 tač. k with st. 2, čl. 52 st. 1, čl. 40 st. 1; features 'montažni objekt ili kiosk
  gotove konstrukcije do 20 m²' and 'privremeni objekt iz članka 2. točka 5.'): searched fresh in Lean (`run.py --search
  --only k10-zg-41 k10-zg-20`, after `lake build`). With the exception reading (čl. 40 st. 1 'osim u slučajevima iz članka
  41.' excepts the čl. 41 cases from every building permit, the temporary one included) no collision at any of the 4
  assignments. The `noexc` variant collides at assignment 3 (both features true), and the module proves the pair apart with
  the exception (`apart_c41_1_k_c52_1`). Reread: unlike the ŽZH, TK, BPK and Posavski twins (BIH-0815, 0693, 0750, 0653:
  'mogu se postavljati samo na temelju'), ZG čl. 52 st. (1) says which permit is issued ('izdaje se'), not that the object
  may be set up only on it; no offence (čl. 87 st. 1 tač. 8, čl. 92 st. 1 tač. 9 cite čl. 40) and no inspection measure
  (čl. 81, 82 st. 1 tač. a) reaches a čl. 41 object set up on its location permit. The exception reading holds; no candidate.
  The kiosk examples of čl. 2 item 5 make a kiosk of up to 20 m² a temporary object, which would make čl. 41 tač. k the
  narrower rule for kiosks in any case; montage objects up to 20 m² for fairs are the crossing case the exception decides.
- Schedule `k10-zg-20` (ZG čl. 20 st. 2, 4, 9; features: the investor of st. 9, the investor also designer and contractor;
  set outcome {entrusted, himself}): two raw collisions. čl. 20 st. 2 vs st. 9 at (true, false): settled (st. 9 strictly
  narrower, `settled_c20_2_c20_9`). čl. 20 st. 4 vs st. 9 at (true, true): genuine, crossing conditions
  (`genuine_c20_4_c20_9`). Reread: neither names the other; the purpose reading (st. 9 for an investor who supervises
  another's works) is not in the text: BIH-0902, with the doubt.
- `python3 scripts/corpus/definitions.py` on both acts: 52 definitions (24 ZG, 28 ZPU), 21 aliases, one circle (C1,
  'Ministarstvo' in ZG čl. 2 item 34 names 'ministarstvo graditeljstva …' in its own words: a name, harmless), one
  same-scope pair ('višestambena', ZG čl. 2 items 20 and 21: the tool truncates two terms, 'višestambena (kolektivna)
  zgrada' and the same 's poslovnim sadržajima'; two terms, the second defined through the first).

## Leads weighed and not recorded

Planning (ZPU čl. 1–58, 110–116):

- Plan maker without procurement (BIH-0655, 0695, 0725): ZPU čl. 39 st. (2) chooses the maker 'u postupku provođenja javnog
  natječaja sukladno odredbama Zakona o javnim nabavama', unless the holder of preparation is the Županijski zavod; čl. 12
  excepts a body ('organ') entrusted by its founding act with making plans; čl. 39 st. (3) lets an expert of the
  administration body make the parcellation plan. Bodies, not other legal persons: in-house work, no procurement question
  (as MH-191, MH-200, MH-218 dropped their Zavods). The exception for the Zavod as holder of preparation can hold only by
  agreement under čl. 37 st. (4) (st. (2)–(3) name the Government and the municipal service); an exception with few cases
  is not a dead rule.
- Narrower plan (BIH-0724): ZPU čl. 46 st. (2)–(3) (the cantonal Ministry's consent, the Zavod's opinion) concern the
  canton's own documents (čl. 16), whose wider document the Ministry implements; FBiH čl. 28 st. 2 asks the opinion of
  the ministry implementing the wider plan, the same body. No second body; both obtainable (as MH-218, MH-227).
- Public debate (ZPU čl. 42 st. (4): cantonal documents 30–90 days, municipal spatial and urban plans 30–60, detailed 30)
  vs FBiH čl. 29 st. 3 (at most three months): the duration is fixed in the decision (čl. 36 st. (2) tač. f), čl. 42
  st. (1)), every floor is below any three months, and the cantonal 'ne može trajati … duže od 90 dana' is a ceiling,
  not a permission to last 90 days; days and months are not converted (as MH-173 to MH-218).
- Municipality's plan, urban plan, special-features plans (ZPU čl. 22–28 vs FBiH čl. 14–21): compatible; ZPU čl. 23 st. (1)
  (Ministry consent) and FBiH čl. 16 st. 4 (consent left to the cantonal law). ZPU čl. 21 st. (1), 42 st. (6) vs FBiH
  čl. 16 st. 2, 19 st. 5 (federal opinions): both obtainable.
- ZPU čl. 42 st. (10) (Ministry consent on the draft, deemed given after 30 days) vs čl. 23 st. (1), čl. 28 st. (2)
  (consent before adoption): the consent on the draft serves both (as MH-173).
- ZPU čl. 36 st. (4) vs čl. 8 tač. d): the regime of čl. 8 tač. d) for areas of significance 'određena odlukom' names no
  limit; the finding rests on the ban adopted with a detailed plan (BIH-0897).
- ZPU čl. 30 st. (3) vs čl. 45 st. (3): adoption after three years, initiative after three years from entry into force;
  compatible.
- Mechanical references (not findings, MH-235 notes): ZPU čl. 27 st. (1) ('članka 17. stavak 1. točka e)' for tač. d)),
  čl. 37 st. (5) ('članka 19. stavak 2. točka a)'), čl. 68 st. (3) ('stavka 3.'), čl. 68 st. (6) ('točka 26.' for 24),
  čl. 18 st. (3) ('godišnjih izvješća').

Implementation of plans, land, inspection (ZPU čl. 59–109):

- Location permit or information by the Ministry or the municipal service (BIH-0547, 0817): ZPU čl. 66 st. (2) lists the
  Ministry's cases (two or more municipalities included), st. (3) gives 'sve ostale' to the municipal service; čl. 79
  keeps the Ministry for its cases in areas with detailed plans; čl. 64 st. (1) ('podnosi se Ministarstvu i mjerodavnoj
  općinskoj službi') is read with čl. 66 st. (1) ('svaki u okviru svoje mjerodavnosti'). One body for each case.
- ZPU čl. 87 st. (2) (location permit and information only for building on serviced land) vs čl. 92 and čl. 88 st. (3)
  (also on unserviced land, serviced during building): čl. 92 is the express narrower rule; settled.
- Appeals (BIH-0651, 0652, 0654, 0779): ZPU čl. 69 st. (2)–(3) (none against the Ministry, administrative dispute; 15 days
  to the Ministry against the municipal service), čl. 82 st. (3), čl. 105 st. (3)–(6) (eight days, no suspension;
  municipal inspector → cantonal inspector, cantonal inspector → director of the cantonal Uprava za inspekcijske poslove;
  dispute against the second instance). No appeal against a second-instance decision; eight days and no suspension
  allowed 'zakonom' (ZUP čl. 11 st. 1, 227, 228).
- Annulment 'po pravu nadzora' (ZPU čl. 100, 107; ZG čl. 76, 86 st. (2)–(5): any breach of the act, within one year) vs
  ZUP čl. 260–261 (listed grounds): ZUP čl. 12 admits grounds 'ovim ili drugim zakonom predviđeni' (as MH-218); not
  pursued. ZG čl. 86 st. (3) (abolition of a use permit) names no consent of opposing parties (ZUP čl. 260 st. 2), which
  a use permit rarely has.
- ZPU čl. 77 and 85 (validity two years, extension two years, an extension after the period null) and čl. 113 (applied to
  permits extended against the old law): retroactive nullity is not a defect kind here; the conditions can hold.
- ZPU čl. 74 st. (3) (removal term of a temporary site building at most three years) and ZG čl. 52 st. (3): the same
  limit. ZPU čl. 74 st. (2) (kiosks, advertising panels over 2 m² as temporary purposes on a location permit) vs ZG čl. 41
  st. 1 items k) and l): the location permit is what ZG čl. 41 st. (2) asks; compatible.
- Penal provisions ZPU čl. 108–109: one range per person and act; no incompatible ranges.

Construction (ZG čl. 1–60):

- Kiosk exempt vs the permit for temporary buildings (BIH-0653, 0693, 0750, 0815): schedule `k10-zg-41` above; no
  candidate.
- Self-supervising investor (BIH-0778): BIH-0902 (schedule `k10-zg-20`).
- ZG čl. 20 st. (2) (design, building, supervision entrusted to registered persons) vs st. (9): settled, st. (9) narrower.
- ZG čl. 63 st. (6) (every commission member a graduate engineer with five years and the exam) vs st. (8) ('Izuzetno od
  prethodnog stavka': the commission for individual houses and small agricultural buildings of two graduate engineers with
  five years or engineers with ten years and the exam): st. (8) names its narrower set of buildings and gives that
  commission its own qualifications; read as the special rule for it, though its 'Izuzetno' names st. (7) only; settled.
  Whether st. (8)'s graduate engineers need the exam ('… s pet godina radnoga staža ili da su inženjeri s deset godina
  radnoga staža i položenim stručnim ispitom') is a reading the exam finding BIH-0900 does not rest on.
- Audit (BIH-0694, 0754): ZG čl. 37 st. (7) has its exception in one sentence (both the Ministry's and the municipal
  permits); ZG čl. 44 st. (2) lists the audit report for every building-permit request, while čl. 33 st. (3) tač. k)
  ('ako objekt podliježe kontroli') and čl. 37 st. (7) exempt small houses: read together, and a voluntary audit honours
  both (BIH-0549 logic); not an impossible duty.
- Cadastral extract with the building-permit request (ZG čl. 44 st. (2), čl. 47 st. (4)–(5)): 'izvod iz katastarskog plana,
  odnosno ažurnu geodetsku podlogu mjesta građenja' can be met with a surveyor's base, not a public document; no clash
  with ZUP čl. 158 st. 4. The principled permit (čl. 50 st. (3)) is the BIH-0901 shape, named in that finding. The
  land-register extract (ZG čl. 45 st. (1) item 1; ZPU čl. 65 st. (1) tač. d); ZG čl. 75 st. (3)) is kept by the courts,
  not by administrative bodies.
- Contractor on site with 'rješenje o upisu u registar djelatnosti' (ZG čl. 60 st. (1) tač. a)): a register of activities,
  not the court register; the craftsman's register serves (not the MH-754 shape).
- Two items of one article on the same works (BIH-0720, 0755): every item of ZG čl. 41 st. (1) exempts.
- Removal by a craftsman (BIH-0657), connection of an unlawful building (BIH-0770), solar exemptions (BIH-0766, 0772): no
  such rules.
- ZG čl. 42 st. (3)–(4) (restoration after a disaster without a location permit, building permit after) vs čl. 40: the
  express special rule.
- ZG čl. 10 st. (3) (barriers removed within two years of 17. 5. 2016) and čl. 95 (registration aligned within six months
  of adoption, 29. 2. 2016, so to 29. 8. 2016, after the entry into force): periods that ran forward; not the BIH-0440 shape.
- Mechanical references (MH-235 notes, not findings): ZG čl. 10 st. (6) ('stavka 3.' for st. 2), čl. 74 st. (2)–(3)
  ('51. 40. do 55.', 'članka 40.' for čl. 45), čl. 88 (čl. 20 st. 4 for the builder for an unknown buyer), čl. 69 st. (2).

Use permit, inspection, penal and transitional provisions (ZG čl. 61–101):

- No use permit vs the inspector's ban (BIH-0548, 0723, 0751, 0816): ZG čl. 84 tač. a) excepts 'građevine iz članka 41.',
  which čl. 61 st. (3) lets be used on the completion decision; trial operation is tač. c). No twin.
- ZG čl. 82 st. (1) tač. a) (removal of a building without a building permit only where the location permit or
  information was refused): a building whose investor never asked gets the suspension and closure of čl. 81; an outcome
  exists (no gap); a policy weakness, not a defect kind.
- Heritage consent for removal ('žuran', čl. 82 st. (4)): an open term and a fact.
- Inspector levels (čl. 78 st. (2)–(3)) cover every building (st. (3) residual); ZG čl. 41 works by the municipal service
  (čl. 41 st. (6), čl. 61 st. (3), čl. 63 st. (9)).
- Penal provisions čl. 87–93: overlapping offences of one person carry intersecting ranges.

## Twin shapes

| Shape | Kanton 10 | Where |
|---|---|---|
| Maker entrusted without procurement (BIH-0655, 0695, 0725) | No | ZPU čl. 12, 39: a body |
| Shortened amendment procedure (BIH-0722, 0768, 0849) | **Yes**: BIH-0899 | ZPU čl. 44 st. (2)–(3) |
| Building ban longer than two years (BIH-0767, 0813) | **Yes**: BIH-0897 | ZPU čl. 36 st. (4) |
| Amendment of a detailed plan before five years (new) | **Yes**: BIH-0898 | ZPU čl. 30 st. (3) |
| Narrower plan with another body (BIH-0724) | No | ZPU čl. 46 |
| Municipality may not adopt its plan (BIH-0753) | No | ZPU čl. 17, 23 |
| Prostorni plan BiH 1981–2000 (BIH-0771) | No | no such clause |
| Period from an amending law (BIH-0440, 0569) | No | no amending law |
| Two bodies competent (BIH-0547, 0817, 0847, 0848) | No | ZPU čl. 66; ZG čl. 43 |
| Appeal against a second-instance decision (BIH-0651, 0652, 0654, 0779) | No | ZPU čl. 69, 82, 105; ZG čl. 47, 69, 85 |
| Kiosk exempt vs temporary-building permit (BIH-0653, 0693, 0750, 0815) | No (schedule `k10-zg-41`) | ZG čl. 41, 52, 40 |
| Two items on the same works (BIH-0720, 0755) | No | ZG čl. 41 st. (1) |
| Consent required by one rule, refused by the other (BIH-0766, 0772) | No | no such rule |
| No use permit vs the inspector's ban (BIH-0548, 0723, 0751, 0816) | No | ZG čl. 84 tač. a) |
| Professional exam vs FBiH čl. 30 st. 3 (BIH-0550 … 0850) | **Yes**: BIH-0900 | ZG čl. 21, 22, 23, 24, 26; ZPU čl. 14 |
| Audit required and not required (BIH-0694, 0754) | No | ZG čl. 37 st. (7) |
| Removal by a craftsman (BIH-0657) | No | no such rule |
| Connection of an unlawful building (BIH-0770) | No | no such rule |
| Self-supervising investor (BIH-0778) | **Yes**: BIH-0902 | ZG čl. 20 st. (4), (9) |
| Craftsman and the court register (MH-754) | No | ZG čl. 60 st. (1) tač. a): 'registar djelatnosti' |
| Appeal period from posting (BIH-0818, 0851; MH-811) | No | no notice-board clause |
| Party must supply a public document kept in official records (BIH-0852) | **Yes**: BIH-0901 | ZPU čl. 65, 80 |
| Dead references to deleted paragraphs (BIH-0545, 0546) | No | no amending law |
