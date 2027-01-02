# MH-212: Zapadnohercegovački kanton, Zakon o odgoju i obrazovanju u srednjoj školi: what was compared, proposed, dropped and left

Reader's notes for one act of the MH-212 stage. The parent session rereads every candidate and decides; nothing here
is in `findings/findings.json`.

> **Corrected in MH-3499.** This file reads čl. 88 as 11/24 printed it, a rule on moves inside one school. The correction 13/24 makes that text čl. 88a;
> čl. 88 of 20/17 (moving to another school) stands, so čl. 87 st. 4 and 5 cite a live rule, and "čl. 88" below for moves in one school means čl. 88a.
> Reread with the right text: `mh-3499-zzh-school-laws.md`. No disposition changes.

## 1. Read in full

- `corpus/canton-zapadnohercegovacki/zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli/` (Zakon o odgoju i obrazovanju
  u srednjoj školi, Narodne novine Županije Zapadnohercegovačke 20/17, with the Zakon o izmjenama i dopunama 11/24
  applied by the ingest; no consolidated text). Published 16 November 2017 (meta.json `published`), in force on the
  eighth day after publication (čl. 116), so 24 November 2017; 11/24 in force 2024-06-05 (the norms' conditions).
  All 118 entries (čl. 1–116, 73a, 104a) read with `show.py articles`: scope and general provisions (čl. 1–4), the
  supervision, penal, transitional and final articles (čl. 109–116) first, then čl. 5–108 in order. `meta.json` read
  (printing notes: 'd) d)' in čl. 4; čl. 90 numbers (1), (2), (2); čl. 51 renumbered by 11/24; 11/24 čl. 1 term
  replacements; 11/24 čl. 14 st. 2 cites 'člankom 16.' as printed; **11/24 čl. 22–26, its own transitional and final
  provisions, are not applied and not in corpus**). The 11/24 edit list in
  `scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli.json` read to
  know which paragraphs 11/24 wrote (čl. 2 st. 3, 6 st. 3, 20 st. 4, 21 st. 1 and 8, 31, 40 st. 3, 41 st. 1, 3–5, 51,
  52 st. 4, 6–9, 68 st. 5–9, 73a, 79 st. 1, 86 st. 1, 4 tač. d, 5–11, 88, 94 st. 6–7, 99 st. 3 tač. m, 101 st. 1,
  102 st. 2, 4, 10, 104a, 105).
- State framework laws, read in full: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni
  glasnik BiH 18/03, čl. 1–61) and Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini
  (Službeni glasnik BiH 63/08, čl. 1–25).
- ŽZH Zakon o odgoju i obrazovanju u osnovnoj školi (20/17, 11/24), meeting articles only: čl. 15 (founders), čl. 77
  (hiring), čl. 78 (unassigned staff of all primary and secondary schools), čl. 79 (moves between schools of primary
  **and secondary** school employees), čl. 79a, čl. 80–81 (pripravnici), čl. 91 st. 7, čl. 93 st. 3, čl. 11 st. 2
  (twins noted for the primary reader).
- FBiH Zakon o radu (26/16 … 39/24): čl. 1, čl. 20 st. 1, čl. 32, čl. 33, čl. 34 st. 1; čl. 94 and čl. 171 only as
  search hits. The act cites the labour law and the ZUP only generally (čl. 2 st. 2, čl. 84 st. 1, čl. 86 st. 8,
  čl. 87 st. 5, čl. 110 st. 2), no article; no ZUP article was needed. **The FBiH Zakon o prekršajima is not in
  `corpus/`** (no FBiH act on misdemeanours in `corpus/fbih/`), so čl. 111 st. 3 was not compared (section 3).
- Tool output read: `python3 scripts/corpus/definitions.py <act>` (1 definition: čl. 100 st. 10; 9 aliases; no
  circle); `python3 scripts/bulk/triage.py <act>` (read-only; threshold groups `čl. 41/period` and `čl. 100/period`
  eligible; finite-case and joint-compliance leads listed in section 5).
- Precedent read: `mh-176-zdk-secondary.md` (model), `mh-158-zp-secondary.md`, `mh-158-zp-primary.md` (grade-average
  holes), `mh-167-tk-secondary.md` (63/08 čl. 8 st. 2, čl. 8 st. 5), `mh-211-zzh-education.md`; findings BIH-0259,
  BIH-0260, BIH-0296 (`rejected_reason`: the MH-489 reading of 'ravnopravna zastupljenost'), BIH-0295, BIH-0555,
  BIH-0700 (explanations), BIH-0661, BIH-0729 (norms, explanations), the titles of the 26 findings on 18/03 and of
  BIH-0697…0708, BIH-0729…0732, BIH-0558, BIH-0559.

## 2. Proposed candidates (6)

Scope as earlier canton stages: a cantonal law against a state framework law is `entity_vs_state` (BIH-0697, 0700,
0701–0706, 0708, 0729); two provisions of the act are `intra_act` (BIH-0698, 0699, 0707, 0732). Strength, as I read
it: A and D strong (twins of certified findings), B strong on the MH-489 reading, C and F moderate, E weak.

### Candidate A. Pupil with excellent success throughout secondary education exempt from the final exam (ŽZH) vs vocational education ends by taking the final exam/matura (63/08)

- **Title**: Pupils of vocational and art schools who achieved excellent success throughout secondary education are
  exempt from the final exam (Zapadnohercegovački kanton Zakon o odgoju i obrazovanju u srednjoj školi čl. 73 st. 4,
  st. 3) vs secondary vocational education and training ends by taking the final exam/matura (state Okvirni zakon o
  srednjem stručnom obrazovanju i obuci čl. 11 st. 2).
- **Kind**: permission_conflict. **Scope**: entity_vs_state. **Severity**: low (as BIH-0559 and BIH-0700).
- **Norms**:
  1. ŽZH act `Zakon o odgoju i obrazovanju u srednjoj školi`, gazette `Narodne novine Županije Zapadnohercegovačke
     20/17, 11/24`, čl. 73 st. 4: "Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh
     oslobađa se polaganja mature odnosno završnog ispita."
  2. Same act, čl. 73 st. 3: "Završni ispit polaže učenik strukovne ili umjetničke škole."
  3. Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini, Službeni glasnik BiH 63/08,
     čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature."
  4. Same 63/08, čl. 2 tač. b: "Institucija srednjeg stručnog obrazovanja i obuke je srednja škola organizirana kao
     srednja tehnička i stručna škola, umjetnička škola, škole posebne namjene i druge vrste škola"
  5. ŽZH čl. 18 st. 1: "Strukovne škole su tehničke, industrijske, obrtničke i druge, što se određuje prema vrsti
     nastavnog plana i kurikula o kojem ovisi i dužina njihovog trajanja."
  6. ŽZH čl. 4 tač. d: "djelatnosti odgoja i obrazovanja u srednjoj školi temelji se na autonomiji planiranja i
     organizacije te slobodi pedagoškog i metodičkog rada u skladu s ovim Zakonom, važećim županijskim zakonom o
     srednjem strukovnom obrazovanju i obuci, Okvirnim zakonom o osnovnom i srednjem obrazovanju u Bosni i Hercegovini
     (u daljnjem tekstu: Okvirni zakon), Okvirnim zakonom o srednjem strukovnom obrazovanju i obuci u Bosni i
     Hercegovini"
  7. Same 63/08, čl. 24: "Svi zakoni u entitetu Republici Srpskoj, kantonima u Federaciji BiH i Brčko Distriktu BiH
     kao i drugi odgovarajući propisi kojima se uređuje organizacije srednjeg stručnog obrazovanja i osposobljavanja
     bit će usaglašeni sa odredbama ovog zakona"
  8. (context) ŽZH čl. 106 st. 2: "Na završetku srednje škole učeniku se izdaje i maturalna svjedodžba ili
     svjedodžba o završnom ispitu."
- **Draft explanation.** Addressees: a ŽZH vocational school (strukovna škola: technical, industrial, crafts, čl. 16
  st. 1 tač. b, čl. 18 st. 1) or art school (čl. 20) and its pupil. The act makes every pupil take the matura or the
  final exam at the end of secondary education (čl. 73 st. 1), the final exam for vocational and art pupils (st. 3),
  and exempts the pupil who achieved excellent success throughout secondary education (st. 4): the act lets that pupil
  complete without the exam. 63/08 čl. 11 st. 2 has vocational education end by taking the final exam/matura, in
  every VET institution of čl. 2 tač. b (technical and vocational schools, art schools, others). Witness: a pupil of a
  four-year technical school in Široki Brijeg whose general success was 'odličan (5)' (average at least 4,50 and no
  failing grade, čl. 72 st. 4 tač. a) in each of the four grades completes in June 2027 without the final exam. The
  ŽZH act permits it; 63/08 has vocational education end by taking the exam. Controls: a pupil with one year 'vrlo
  dobar' takes the exam under both; a gymnasium pupil exempt from the matura is outside 63/08 čl. 2 tač. b.
  Same shape as the certified BIH-0559 (ŽP) and the candidate BIH-0700 (ZDK); the ŽZH exemption is wider than both
  (success alone, no final paper as in ŽP, no behaviour condition as in ZDK).
- **Priority.** Different legal orders: neither specialis nor posterior (the ŽZH act of 2017 is later) orders them;
  no clause of either act yields to the other. 63/08 čl. 11 st. 3 (the authorities set the rules of assessment and
  examination) is read, as in BIH-0559 and its cross-check, as rules on how the exam is taken, not a power to
  dispense with it. The ŽZH act itself names 63/08 as a basis of its schools' work (norm 6); 63/08 binds the cantons
  by its own terms (norm 7, čl. 23 st. 2); whether the State may bind the cantons in education is the question left
  open in BIH-0559.
- **Doubts.** (1) 'završavaju se polaganjem' read as a requirement (as BIH-0559, certified). (2) **The ŽZH Zakon o
  srednjem strukovnom obrazovanju i obuci (2025) is not in corpus (MH-794 ingests it).** It is the later and special
  cantonal law for vocational schools (čl. 4 tač. d and čl. 18 st. 2 defer to it); if it regulates the final exam of
  vocational schools and their exemptions, the exemption of čl. 73 st. 4 may be displaced for them inside cantonal
  law, and the pair must be reread after MH-794. This reading claims nothing about that law. (3) Art schools: 63/08
  čl. 2 tač. b lists 'umjetnička škola', so they are within it; the witness is a technical school anyway. (4) Norm 8
  issues a 'svjedodžba o završnom ispitu' to every graduate; its content is the minister's (čl. 106 st. 5), not in
  corpus; it does not reconcile the pair. (5) The minister's rulebook on the matura and final exam (čl. 73 st. 6) is
  not in corpus; a bylaw cannot remove the statutory exemption.
- **Nearest existing**: BIH-0559 (certified), BIH-0700 (candidate).

### Candidate B. Board of a public secondary school without a local-community member (ŽZH) vs members from staff, founder, local community and parents on equal representation (18/03)

- **Title**: Board of a public secondary school: five members, one representing the Government, one the founder, two
  the teachers' council and one the parents, so no member represents the local community (Zapadnohercegovački kanton
  Zakon o odgoju i obrazovanju u srednjoj školi čl. 102 st. 1, st. 3) vs members chosen from staff, founder, local
  community and parents 'po principu ravnopravne zastupljenosti predstavnika navedenih struktura' (state Okvirni
  zakon o osnovnom i srednjem obrazovanju čl. 51 st. 3).
- **Kind**: duty_conflict. **Scope**: entity_vs_state. **Severity**: medium (every board of a canton-founded public
  secondary school, every mandate; BIH-0261 was graded medium).
- **Norms**:
  1. ŽZH act (as above), čl. 102 st. 1: "Školski odbor srednje škole ima pet članova."
  2. ŽZH čl. 102 st. 3 tač. a: "jedan član – predstavnik Vlade"
  3. ŽZH čl. 102 st. 3 tač. b: "jedan član – predstavnik osnivača"
  4. ŽZH čl. 102 st. 3 tač. c: "dva člana – predstavnici nastavničkog vijeća"
  5. ŽZH čl. 102 st. 3 tač. d: "jedan član – predstavnik roditelja učenika škole."
  6. Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 18/03, čl. 51 st. 3:
     "Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i roditelja, u
     skladu sa zakonom propisanom procedurom, a po principu ravnopravne zastupljenosti predstavnika navedenih
     struktura."
  7. ŽZH čl. 21 st. 1: "Srednju školu mogu osnovati Skupština Županije i općinska/gradska vijeća uz prethodnu
     suglasnost Vlade."
  8. ŽZH čl. 102 st. 4 (second sentence, 11/24): "Ako nadležna tijela ne dostave prijedloge za članove školskog odbora
     u roku od 15 dana od dana prijema liste kandidata ili u slučaju kada se prijavio jednak broj kandidata koliko je
     traženo javnim natječajem, koji ispunjavaju sve uvjete natječaja, ministar imenuje članove s navedene liste."
  9. Same 18/03, čl. 1 st. 16: "Organi vlasti nadležni za organiziranje obrazovnog sistema u Brčko Distriktu BiH,
     Republici Srpskoj, Federaciji BiH i kantonima, u skladu sa ustavom (u daljem tekstu: nadležne obrazovne vlasti) …
     obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom"
  10. (VET schools, context) Okvirni zakon o srednjem stručnom obrazovanju i obuci, 63/08, čl. 16 st. 2: "Članovi
      školskog odbora biraju se u skladu sa zakonom propisanim procedurama među uposlenima u školi, osnivačima škole,
      roditeljima, predstavnicima lokalne zajednice i tržišta rada."
- **Draft explanation.** Addressees: the Ministry and the minister, who run the competition and appoint the board of
  a ŽZH public secondary school (čl. 102 st. 2, 4, 5), and the board itself. ŽZH fixes the board at five members
  (norm 1) and assigns every seat: one Government representative, one founder's representative, two teachers'
  council representatives, one parents' representative (norms 2–5). 18/03 čl. 51 st. 3 has members chosen from four
  groups, staff, founder, local community and parents, 'po principu ravnopravne zastupljenosti predstavnika navedenih
  struktura'. MH-489 decided the reading of those words for six findings (BIH-0259, 0260, 0296, 0297, 0343, 0351):
  representation as near equal as the board's size allows, **every group represented**, none more than one member
  ahead. The ŽZH board gives the local community no seat at all; with five seats fixed by law there is no composition
  that meets both. Witness: a public secondary school founded by the Skupština Županije (norm 7; the network of
  čl. 15 st. 1 and the enrolment rule of čl. 52 st. 1 name schools 'kojima je osnivač … Županija'): its board has a
  Government member and a founder's member (both cantonal), two teachers' council members and one parent; no member
  represents the municipality or the local community where the school stands. Control: the private school's board
  (čl. 102 st. 8: 'dva člana imenuje osnivač škole', not tied to the founder's representation) can include a
  local-community member, so no collision there. On the equal-numbers reading MH-489 rejected, the collision is the
  same (zero is unequal on any reading).
- **Priority.** Different legal orders: no specialis or posterior between them; ŽZH čl. 102 does not refer to 18/03,
  18/03 'u skladu sa zakonom propisanom procedurom' leaves the procedure to the canton, not the groups. 18/03 binds the
  cantons by its own terms (norm 9, čl. 59 st. 3); the ŽZH act names it as a basis of the schools' work (čl. 4
  tač. d). Whether the State may bind the cantons in education stays open as in BIH-0555 and BIH-0295.
- **Doubts.** (1) 'lokalna zajednica': if it means the local self-government unit, a school founded by a
  općinsko/gradsko vijeće (norm 7) has its founder's representative from that unit, and the witness is limited to a
  canton-founded school. Whether ŽZH now has canton-founded secondary schools is not in corpus; the act provides for
  them (norm 7, čl. 15 st. 1, čl. 52 st. 1). For a municipality-founded school a weaker second witness remains: the
  Government's member represents none of the four groups of 18/03 ('biraju se iz reda' those groups). (2) Whether the
  minister could appoint as 'predstavnik Vlade' or 'predstavnik osnivača' a person who also stands for the local
  community: 18/03 asks for representatives ('predstavnika navedenih struktura'), and a Government's representative
  is not the local community's; residence alone is not representation. (3) 63/08 čl. 16 st. 2 (norm 10) names pools,
  not seats (BIH-0353, rejected); it adds nothing, but for vocational schools it also lists the local community. (4)
  The State-competence doubt as above.
- **Twin (primary reader)**: ŽZH Zakon o odgoju i obrazovanju u osnovnoj školi čl. 93 st. 3 has the same composition
  ('predstavnici učiteljskog vijeća').
- **Nearest existing**: BIH-0261 (certified, USK preschool board against 'paritetna zastupljenost'); BIH-0259/0260
  (rejected on the MH-489 reading, where every group had a seat).

### Candidate C. Only domestic persons may found a private secondary school (ŽZH) vs private schools may be founded by domestic and foreign natural and legal persons (18/03)

- **Title**: Founding a private secondary school: besides the cantonal Assembly and the municipal/city councils only
  'domaće pravne i fizičke osobe' (Zapadnohercegovački kanton Zakon o odgoju i obrazovanju u srednjoj školi čl. 21
  st. 1–2) vs 'Privatnu školu mogu osnovati domaće i strane fizičke i pravne osobe' (state Okvirni zakon o osnovnom i
  srednjem obrazovanju čl. 30).
- **Kind**: permission_conflict. **Scope**: entity_vs_state. **Severity**: low (foreign founders are few, and a
  foreign person can found a domestic company that founds the school).
- **Norms**:
  1. ŽZH čl. 21 st. 2: "Pored slučajeva iz stavka (1) ovog članka srednju školu mogu osnovati i domaće pravne i
     fizičke osobe uz prethodno pribavljenu suglasnost Ministarstva."
  2. ŽZH čl. 21 st. 1: "Srednju školu mogu osnovati Skupština Županije i općinska/gradska vijeća uz prethodnu
     suglasnost Vlade."
  3. 18/03 čl. 30: "Privatnu školu mogu osnovati domaće i strane fizičke i pravne osobe, u skladu s principima i
     standardima utvrđenim ovim zakonom i ostalim uslovima i kriterijima utvrđenim u propisima u oblasti obrazovanja."
  4. ŽZH čl. 24 st. 1: "Srednja škola u privatnom vlasništvu koja je osnovana i radi u skladu s odredbama ovog Zakona
     je srednja škola s pravom javnosti."
  5. ŽZH čl. 1 st. 4: "Odredbe važećeg županijskog zakona o ustanovama primjenjuju se na djelatnost srednjoškolskog
     odgoja i obrazovanja ako ovim Zakonom nije drugačije određeno."
  6. 18/03 čl. 1 st. 16 (as in B).
- **Draft explanation.** Addressees: a would-be founder of a private secondary school and the Ministry that gives
  the prior consent (norm 1, čl. 21 st. 3, 6). ŽZH names who may found a secondary school: the cantonal Assembly and
  the municipal/city councils (norm 2) and, 'pored slučajeva iz stavka (1)', 'domaće pravne i fizičke osobe' (norm 1).
  The express word 'domaće' in a list of permitted founders excludes foreign ones; private schools exist in the act
  only as founded under it (norm 4). 18/03 čl. 30 lets foreign natural and legal persons found a private school, on
  the conditions of the education regulations. Witness: a company registered in Zagreb asks the Ministry in January
  2027 for consent to found a private secondary school in Ljubuški (čl. 21 st. 3): 18/03 permits a foreign legal
  person to found it; ŽZH admits only domestic persons, so the Ministry cannot consent and the company cannot found the
  school. Control: a d.o.o. registered in Ljubuški (a domestic legal person, whoever owns it) may found it under both.
- **Priority.** Different legal orders, no clause of either yields; 18/03 binds the cantons by its own terms (norm 6).
  ŽZH's institutions law is subsidiary only 'ako ovim Zakonom nije drugačije određeno' (norm 5), so whatever it says
  about foreign founders yields to čl. 21 inside cantonal law.
- **Doubts.** (1) The prohibition is read a contrario from a list of permitted founders with the word 'domaće'; read
  as non-exhaustive, the act is silent on foreign founders and no collision arises. (2) 18/03 permits 'u skladu s …
  ostalim uslovima i kriterijima utvrđenim u propisima u oblasti obrazovanja': whether a canton may make domestic
  status such a 'condition' — a condition that excludes a whole class of founders reads as a denial of the
  permission, not a condition on it, but the point is open. (3) The ŽZH Zakon o ustanovama (in corpus since MH-1199) čl. 5 admits foreign
  founders unless a law provides otherwise: `mh-1199-zzh-institutions.md`; decided in MH-1367: the finding (BIH-0788) is unchanged, `mh-1367-zzh-institutions-law.md` (only
  relevant if (1) is read the other way). (4) The State-competence doubt. (5) The workaround through a domestic company
  is practical, not a reconciliation of the two norms on the foreign person's own founding.
- **Twin (primary reader)**: primary čl. 15 st. 1 admits only the Assembly and the councils (no private founder at
  all); 18/03 čl. 30 then collides there for domestic founders too.
- **Nearest existing**: none of this shape; BIH-0317 (a condition excluding foreigners against a law that admits them,
  RS, law_vs_bylaw) is the closest.

### Candidate D. Leaving religious education only at the start of a school year (ŽZH) vs attendance only if it accords with the pupil's or parents' convictions (18/03)

- **Title**: Leaving religious education during the school year: pupils attend religious classes only if they accord
  with their or their parents' convictions (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 9 st. 2) vs in
  Zapadnohercegovački kanton a chosen religious education is compulsory until the end of secondary education, a
  change or withdrawal only at the start of a school year (Zakon o odgoju i obrazovanju u srednjoj školi čl. 13 st. 2).
- **Kind**: permission_conflict. **Scope**: entity_vs_state. **Severity**: low (as BIH-0555).
- **Norms**:
  1. 18/03 čl. 9 st. 2: "Imajući na umu različitost ubjeđenja/vjerovanja u BiH, učenici će pohađati časove vjeronauke
     samo ako su u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja."
  2. ŽZH čl. 13 st. 2: "Za učenika koji izabere određeni vjeronauk nastava tog vjeronauka postaje obvezan predmet do
     kraja srednjoškolskog obrazovanja, osim ako učenik, odnosno roditelj/ skrbnik na početku školske godine ne
     zatraži prekid pohađanja nastave vjeronauka ili promjenu vrste vjeronauka."
  3. ŽZH čl. 13 st. 1: "Pri upisu učenika u srednju školu, učenik ili roditelj/skrbnik učenika pismeno se izjašnjava o
     pohađanju nastave vjeronauka te bira neku od vrsta vjeronauka koje postoje u BiH."
  4. ŽZH čl. 55 st. 3 tač. a (with its lead-in): "Obveze učenika su: … pohađanje obveznog dijela programa i drugih
     oblika odgojno-obrazovnog rada koje je izabrao"
  5. 18/03 čl. 9 st. 4: "Učenici koji ne žele pohađati vjeronauku neće ni na koji način biti dovedeni u nepovoljan
     položaj u odnosu na druge učenike."
  6. 18/03 čl. 1 st. 16 (as in B).
- **Draft explanation.** Addressees: the secondary school, which organises the subject and records attendance, the
  pupil and the parents. ŽZH: the religious education chosen at enrolment (norm 3) 'postaje obvezan predmet do kraja
  srednjoškolskog obrazovanja', except where the pupil or the parent asks at the start of the school year to stop or
  change (norm 2); attending the compulsory part chosen is a pupil's duty (norm 4). 18/03 čl. 9 st. 2 (with st. 4),
  read as in BIH-0555, permits a pupil not to attend religious classes that do not accord with his or his parents'
  convictions, at any point of the year. Witness: a pupil chose Catholic religious education at enrolment; in
  November of the third grade the pupil and the parents tell the school that attending no longer accords with their
  convictions and ask that the pupil stop. Under ŽZH the subject stays compulsory until the start of the next school
  year (September); under 18/03 the pupil may stop in November. Controls: a request at the start of the year, or classes
  that still accord with the convictions: no collision.
- **Priority.** Different legal orders; no clause defers; 18/03 binds by its own terms (norm 6); the ŽZH act names it
  (čl. 4 tač. d).
- **Doubts.** As BIH-0555: (1) the conviction is an open term determined by the pupil and the parents (their mid-year
  declaration); (2) ŽZH may be read as fixing only when a declared change takes effect, a procedure 18/03 does not
  regulate (then no collision); (3) 18/03 does not say when a change of conviction must be honoured. In secondary
  school the pupil may himself ask (norm 2 'učenik, odnosno roditelj/ skrbnik'); this changes nothing in the shape.
- **Twin (primary reader)**: primary čl. 11 st. 2 ('do kraja osnovnoškolskog obrazovanja, osim ako roditelj/skrbnik na
  početku školske godine …').
- **Nearest existing**: BIH-0555 (certified, ŽP primary, same words).

### Candidate E. The school board must announce the competition three months before the end of an acting director's term the minister may set shorter than three months

- **Title**: School board to announce the competition for director 'najkasnije tri mjeseca prije isteka' the acting
  director's term, a term the minister sets at any length 'koji ne može biti duži od šest mjeseci'
  (Zapadnohercegovački kanton Zakon o odgoju i obrazovanju u srednjoj školi čl. 100 st. 7): for a term shorter than
  three months the deadline falls before the appointment from which the duty arises.
- **Kind**: impossible_duty. **Scope**: intra_act. **Severity**: low (in practice terms are set at six months).
- **Norms**:
  1. ŽZH čl. 100 st. 7: "U slučaju razrješenja ravnatelja ili ako školski odbor ne može dati prijedlog za imenovanje
     ravnatelja, ministar imenuje vršitelja dužnosti ravnatelja na rok koji ne može biti duži od šest mjeseci.
     Školski odbor je dužan raspisati natječaj najkasnije tri mjeseca prije isteka ovog roka."
  2. ŽZH čl. 100 st. 12: "Ako su dvije uzastopne ocjene rada ne zadovoljava, ministar razrješava dužnosti ravnatelja."
  3. ŽZH čl. 100 st. 6: "Ministar može razriješiti ravnatelja i prije roka na koji je imenovan ako utvrdi da ne
     ispunjava ovim Zakonom ili drugim propisima utvrđene obveze."
  4. ŽZH čl. 100 st. 2: "Ravnatelj se bira na temelju javnog natječaja koji raspisuje školski odbor uz prethodno
     pribavljenu suglasnost ministarstva i objavljuje u najmanje jednom dnevnom tisku."
  5. ŽZH čl. 100 st. 13: "Sva prava i obveze ravnatelja, odnosno vršitelja dužnosti ravnatelja, prestaju istekom
     mandata na koji je imenovan."
- **Defect fields (draft)**: `duty_norm` 1; `situation`: the minister dismisses a director on 1 March 2027 after two
  consecutive assessments 'ne zadovoljava' (norm 2) and appoints an acting director for two months, to 30 April 2027
  (norm 1 allows any term up to six months); `why_impossible`: the board's duty to announce the competition arises
  with the acting director's appointment, and its deadline, 'najkasnije tri mjeseca prije isteka ovog roka', is
  31 January 2027, a month before the dismissal; while the director was in office no competition for his post could
  be announced (the post was not vacant and the dismissal was the minister's later act), and every announcement the
  board can make once the duty exists is after the deadline.
- **Draft explanation.** The board announces the director's competition with the Ministry's consent (norm 4). When
  the director is dismissed (by the minister, norms 2–3, or by the board) or the board cannot propose a director, the
  minister appoints an acting director for a term of at most six months, and the board must announce the competition
  at least three months before that term ends (norm 1). The act sets no minimum term; a term below three months puts
  the deadline before the appointment. Control: a term of six months gives the board three months (from appointment
  to the third month), which can be met.
- **Doubts.** (1) 'ovog roka' may be read as the statutory maximum of six months, so the competition is due within
  three months of the appointment whatever term is set; on that reading the duty is always possible. The words name
  the term the minister sets ('na rok koji …'). (2) Whether a term shorter than three months is lawful at all: the
  act states only the maximum. (3) In the case 'ako školski odbor ne može dati prijedlog' after a failed competition,
  an earlier competition may exist; the witness uses the dismissal case, where none does. (4) A court would likely read
  the deadline as 'without delay' for a short term; the finding then records the text's defect, not a practical
  impasse. (5) Weak and narrow; the parent may prefer to leave it in section 4.
- **Twin (primary reader)**: primary čl. 91 st. 7, same words.
- **Nearest existing**: BIH-0425 and BIH-0558 (a deadline that ended before the duty existed), BIH-0776.

### Candidate F. Teaching only in Croatian (ŽZH) vs a part of a vocational programme may be taught in a world language with the competent ministry's approval (63/08)

- **Title**: Language of teaching in vocational schools: 'nastava se izvodi … na hrvatskom jeziku i latiničnom pismu'
  (Zapadnohercegovački kanton Zakon o odgoju i obrazovanju u srednjoj školi čl. 11 st. 1) vs a part of the subjects of
  a vocational school 'može se, osim na jezicima konstitutivnih naroda u BiH, izvoditi i na nekom od svjetskih jezika
  uz odobrenje nadležnog ministarstva' (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 8 st. 5).
- **Kind**: permission_conflict. **Scope**: entity_vs_state. **Severity**: low.
- **Norms**:
  1. 63/08 čl. 8 st. 5: "Dio nastavnih predmeta i sadržaja, utvrđenih nastavnim planom i programom, može se, osim na
     jezicima konstitutivnih naroda u BiH, izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog
     ministarstva."
  2. ŽZH čl. 11 st. 1: "U odgoju i obrazovanju u srednjim školama na području Županije rabe se jezici konstitutivnih
     naroda te se nastava izvodi u skladu s važećim nastavnim planom i kurikulom u Županiji na hrvatskom jeziku i
     latiničnom pismu."
  3. 63/08 čl. 2 tač. b (as in A); ŽZH čl. 18 st. 1 (as in A); 63/08 čl. 24 (as in A).
- **Draft explanation.** Addressees: a ŽZH vocational school and the cantonal Ministry (the 'nadležno ministarstvo').
  63/08 lets a part of the subjects of a VET programme be taught in a world language with the Ministry's approval.
  ŽZH requires teaching in Croatian and the Latin script, with no exception for a world language (čl. 11 st. 2 and
  čl. 12 provide only for the other constituent peoples' mother tongue and national minorities). Witness: a four-year
  technical school in Grude asks the Ministry in 2027 to teach the module on programming of its computing programme
  in English and the Ministry approves: 63/08 permits it; ŽZH čl. 11 st. 1 requires the module to be taught in
  Croatian. Control: teaching every subject in Croatian honours both.
- **Priority.** Different legal orders; no clause yields; binding as in A. Unlike BIH-0661 and BIH-0729 (the canton
  too permissive), this pair does not need the exhaustive reading of 63/08 čl. 8 st. 5: it needs only that the
  permission is a permission and that ŽZH's rule is a duty for all teaching.
- **Doubts.** (1) Whether čl. 11 st. 1 governs every lesson or only states the school's language of instruction, a
  general rule that a curriculum could qualify: it says teaching follows 'važećim nastavnim planom i kurikulom', and
  a curriculum the minister adopts (čl. 31 st. 1) could provide a part in a world language; the sentence still ends
  'na hrvatskom jeziku'. (2) The Ministry is bound by cantonal law, so in ŽZH no approval can be given while čl. 11
  st. 1 stands; that is the collision, not a reconciliation. (3) The ŽZH VET law (2025) is not in corpus and may
  regulate the language of vocational teaching (reread after MH-794). (4) The State-competence doubt.
- **Nearest existing**: BIH-0661, BIH-0729 (same 63/08 norm, opposite direction).

## 3. MH-211 leads ("Zakon o odgoju i obrazovanju u srednjoj školi"), each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 86 st. 4 tač. d cites 'člankom 16.' (as 11/24 wrote it) | mechanical | The item now covers moves between posts in the same school; čl. 88 (as 11/24 replaced it) is meant; čl. 16 (kinds of schools) imposes nothing, so the item's own words can still apply (an approval of the Ministry for such a move). |
| čl. 87 st. 4–5 send moves 'u drugu školu' to čl. 88, now same-school moves: 'moves between schools now have no rule' | dropped (no gap; closest miss as a conflict, section 4) | The primary law čl. 79 (11/24 kept it) governs moves of 'Zaposlenici primljeni na neodređeno vrijeme u osnovnim i srednjim školama Županije' between schools, by the Ministry's decision; unassigned staff move by čl. 87 st. 3 and čl. 86 st. 4 tač. b; any other entry into a secondary school is by public competition (čl. 86 st. 1). Every case has an outcome. The reference to čl. 88 is mechanical (its st. 1 'ukoliko ispunjava uvjete za to radno mjesto' can still be applied). |
| čl. 40 st. 2 (director may extend daily and weekly teaching, minister's consent) vs čl. 41 st. 1 as 11/24 replaced it | dropped (settled) | čl. 40 st. 2 is an express exception to čl. 41 ('dulje vrijeme od propisanog stavkom (1) ovog članka i člankom 41.'); 11/24, which replaced čl. 41 st. 1, kept čl. 40 st. 2 and corrected its st. 3 ('stavka (4)' to '(2)'), so the exception is the legislator's, not a stale rule. Grid in section 5 (group `čl. 41/period`). |
| čl. 21 st. 3, 6, 8: elaborate filed by 31 January, decided within 60 days, after the 31 March deadline (11/24) for the programme request; st. 3 Ministry vs st. 6 minister | dropped | 31 January + 60 days is 1 April, so a founder who files on the last day and gets the decision on the last day misses 31 March and starts a year later (čl. 23 st. 3). The 31 March limit is a time limit for an application, not a duty, and the minister may decide earlier; filing earlier than 31 January avoids it. Not an impossible duty (no duty fails), not a conflict. The Ministry decides through its minister: one decision meets st. 3 and st. 6 (ŽP precedent, MH-158). Unlike the primary law, the secondary čl. 21 cross-references (st. 4, 9, 11, 12) are correct. |
| čl. 24 st. 3 'zajednički dio nastavnog plana i kurikula iz članka 31.'; the čl. 31 of 11/24 has no common part | mechanical | čl. 31 st. 2 (11/24) speaks of 'zajedničkom jezgrom nastavnih planova i programa' of the framework law; the reference reads to it. The private school's own plan must contain the common core, as 18/03 čl. 31 st. 2 and čl. 42 require: no collision. |
| čl. 2 st. 3 (11/24) defines 'Ministarstvo' again (also čl. 15 st. 2) | dropped | Two definitions of one term in one scope with the same words ('Ministarstva obrazovanja, znanosti, kulture i športa Županije Zapadnohercegovačke'): one meaning satisfies both; no definition defect. Mechanical duplication. |
| čl. 52 st. 5 ties the selection criteria to 'stavka (1)' | mechanical | The bases are in st. 3; read with st. 1 (equal conditions) the sentence still makes sense. |
| čl. 114 st. 6 cites 'stavaka (4), (5) i (6)', itself included | mechanical | st. 3–5 meant. Not a dead rule: st. 4 and 5 give criteria, and st. 3 (III–V degree → SSS) applies of its own force to certificates 'prema ranijim propisima'. Spent in practice (certificates before 1992). |
| čl. 81 st. 9 lists st. (6), a permission ('može opravdati'), among the parent's obligations | mechanical | The condition is a list of alternatives (st. 2, 3, 5, 6); the live items keep the rule alive. st. 7 governs unjustified absences. |
| čl. 98 st. 4 (every board decision on the director's proposal) vs the board appointing and dismissing the director (st. 3 tač. j) and deciding objections and appeals (tač. g, h, i) | dropped | No two norms on one conduct exclude each other: the director (or the acting director, čl. 100 st. 8) can always propose; the board then decides. A director who will not propose is a contingency (čl. 100 st. 7 provides for a board that cannot propose a director). Lack of independence is not a defect kind. |
| čl. 113 st. 2 (the school elects the board within six months) vs čl. 102 (Ministry competition, minister appoints) | dropped (spent) | A transitional duty to 24 May 2018; 'u skladu s odredbama članka 102.' sends the election to the čl. 102 procedure, in which the school takes part (director's notice, councils' proposals). Not impossible: completion depended on the Ministry, not excluded (ŽP čl. 90 st. 2 precedent). |
| čl. 111 st. 1–2 tač. f, read literally, fines hiring 'u skladu s člankom 86.' | dropped (section 4) | Read with its closing words, the item fines hiring an employee in the čl. 86 route, or concluding a contract for work with him, 'bez suglasnosti Ministarstva' in a school financed from the cantonal budget; the contract-for-work branch is live whatever the reading, so the item is not dead, and the literal reading (fining lawful hiring) is not the act's. Drafting slip. |
| čl. 83 st. 2 tač. f (no confirmed indictment, any offence) and tač. h (no indictment raised, sexual and child-abuse offences) | dropped | Cumulative conditions of different strength; both can be met (the stricter one for the listed offences). |
| čl. 62 sends pupils with difficulties to čl. 79, which 11/24 rewrote as the >20 % absence rule | dropped | Live: a pupil whom difficulties keep from attending more than 20 % of the hours is sent to the class or subject exam (čl. 79 st. 1), and čl. 63 is the alternative. |
| čl. 111 st. 3 'nadležni općinski sud za prekršaje' (against the FBiH misdemeanour law) | not compared (blocked) | The FBiH Zakon o prekršajima is not in `corpus/`; nothing is claimed. A follow-up ingest would let a later session compare the court and the fine ranges (st. 1 500–5 000 KM, st. 2 1 000–10 000 KM). |
| čl. 112 st. 1–2 and čl. 114 st. 2: deadlines ran from 2017 and have passed | dropped (spent) | They run from the act's own entry into force (24 November 2017): to 24 May 2018 and 24 November 2020; they existed while their periods ran. 11/24 inserted no provision that counts from 'stupanja na snagu ovoga Zakona' (searched: only original articles hold the phrase), so the BIH-0558 pattern does not occur. 11/24's own transitional articles are not in corpus. |

## 4. Considered and dropped

Within the act:
- **Moves between schools: primary čl. 79 st. 1 (permission, for secondary-school employees too) vs secondary čl. 86
  st. 1, 3–4 (employment without a competition only in the listed cases; tač. d now same-school moves)** (closest
  miss as a conflict; scope would be law_vs_law, two ŽZH laws). Primary čl. 79 st. 1: "Zaposlenici primljeni na
  neodređeno vrijeme u osnovnim i srednjim školama Županije mogu prijeći iz jedne škole u drugu na slobodno radno
  mjesto za koje je potreban isti smjer i stupanj stručne spreme na razini Županije." A teacher of a primary school
  moving to a vacancy in a gymnasium: the primary law permits it by the Ministry's decision; the secondary law admits
  employment without competition only under čl. 86 st. 4 tač. a–e, none of which now covers it. Dropped because (1)
  primary čl. 79 is the special rule on moves between schools inside the general rule on establishing employment
  (specialis, both laws amended by 11/24 the same day), (2) čl. 86 st. 1 says 'u pravilu', and (3) secondary čl. 87
  st. 4–5 show the legislator meant such moves to exist. The parent may judge the specialis less clear (each law is
  special in another dimension).
- čl. 41 st. 1 (11/24: at most 7 hours a day) vs st. 3 (11/24: practical teaching at most eight hours a day): on a day
  of eight hours of practical teaching st. 3 permits what st. 1 forbids. Settled by specialis (practical teaching is
  part of the compulsory subjects, čl. 32 st. 4, so st. 3 is the narrower rule; same act, same amending article). As
  ŽP čl. 22 st. 1–2 (MH-158). Grid in section 5.
- čl. 84 st. 2 tač. b (educational work only by a person who has passed the professional exam) vs čl. 89 st. 1 (first
  employment as a pripravnik) and čl. 90 st. 1 (exam after the internship): no express exception as ZDK čl. 114 st. 2
  has. No duty conflict (a school can meet both by not hiring first-timers for teaching posts), and the
  pripravnik-teacher rules have cases (čl. 86 st. 5–6, čl. 89 st. 2); čl. 90's heading ('Osposobljavanje pripravnika
  – nastavnika … za samostalan rad') supports reading tač. b as the condition of independent work. Not a dead rule.
- čl. 86 st. 6 (11/24: a person without the exam, until the end of that teaching year) vs čl. 90 st. 1 (internship
  'ne kraće od nastavne godine'): a hire after the year began ends before a full teaching year of internship; no duty
  fails (the exam duty of čl. 90 st. 2 starts only when the conditions are met). Date against date (section 5).
- A person with work experience in another field who wants to teach: not a pripravnik (čl. 89 st. 1, first
  employment), not a volunteer (st. 2, 'bez radnog iskustva'), and without the exam (čl. 84 st. 2 tač. b) hired only
  under čl. 86 st. 5–6. An outcome (cannot otherwise be hired), not a gap. FBiH Zakon o radu čl. 32 st. 2 defines
  'pripravnik' by first employment 'u tom zanimanju' (another act: a control, and ZOR čl. 1 yields to other laws).
- čl. 89 st. 3 applies čl. 84 (passed exam) to volunteers 'bez radnog iskustva': the conditions can hold together (an
  exam passed after unpaid training elsewhere, ZOR čl. 34 st. 1); a permission is never an impossible duty.
- čl. 87 st. 4: first sentence (fully unassigned who cannot be placed: termination) vs second (those employed before
  24 November 2017 left without weekly obligations: a decision on the remaining time). The second speaks of
  'preostalog radnog vremena', so it governs the partly unassigned; the first the fully unassigned. A post-2017 partly
  unassigned employee falls to the labour law (st. 5 'Postupak se provodi u skladu s važećim zakonom o radu'): a
  residual rule, not a gap.
- čl. 114 st. 1 (existing employees continue 'bez obzira na stupanj stručne spreme') vs st. 2 (those with 180/240 ECTS
  must complete a 300 ECTS study within three years or lose the post): st. 2 is the narrower rule within the article;
  spent on 24 November 2020; the heading 'Zatečeni zaposlenici' limits it to employees at the entry into force, so no
  later hire is caught by a passed deadline. That staff whose posts need no degree are caught too is unfair, not a
  defect kind (no express purpose clause).
- **'Srednja škola' in čl. 1 st. 2 (short form covering 'srednje škole, učenički domovi i druge pravne osobe') vs
  čl. 16 st. 1 ('Srednje škole, ovisno o vrsti obrazovnog programa su:' six types, no pupils' home)** (closest miss as
  a definition defect). Read as two definitions of one term in one scope, a pupils' home is a 'srednja škola' by
  čl. 1 st. 2 and none of the six types by čl. 16 st. 1: unsatisfiable. Dropped: čl. 16 st. 1 classifies by
  educational programme and so sorts the institutions that run programmes (ŽP čl. 15 st. 6 precedent: a
  classification, not a definition); čl. 16 st. 5 treats homes apart. The short form does make čl. 48 (library),
  čl. 95 (secretary) and čl. 102 st. 3 tač. c (two teachers' council members) apply to homes literally; a reading
  question, no defect kind. 'srednja škola' in čl. 19 st. 2 is a name in quotes, not the term.
- čl. 51 st. 1, 4 (ethical code and house rules on the teachers' council's proposal) and čl. 38 st. 4 (annual programme
  proposed by the teachers' council) vs čl. 98 st. 4 and st. 3 tač. l, čl. 99 st. 3 tač. a (on the director's
  proposal): cumulative; the director chairs the council and signs its acts (čl. 104 st. 2).
- čl. 21 st. 2–3 vs čl. 21 st. 6 (Ministry / minister): one decision. čl. 46 st. 2 vs čl. 47 st. 3 (class sizes):
  express exception. čl. 54 st. 2 vs st. 1: express exception. čl. 61 st. 1 (to age 21) vs čl. 52 st. 2 (17/18):
  different pupils. čl. 101 st. 6 vs st. 4 (assistant's mandate tied to a fixed-term contract): specialis. čl. 86
  st. 4 tač. d (Ministry's approval) vs čl. 88 st. 2 (school's Pravilnik o radu) and čl. 99 st. 3 tač. l: cumulative.
  čl. 31 st. 6–7 (elective fixed for the year, one change before a year starts): consistent. čl. 60 st. 3 (a municipal
  body sets conditions for groups in every school): a delegation, no defect kind.
- čl. 94 st. 6–7 and čl. 86 st. 9–11 (11/24: termination on refusing a drug test, suspension at 80 % pay, termination
  on final conviction) vs FBiH Zakon o radu: ZOR čl. 1 yields to other laws. čl. 83 st. 2 tač. b ('starija od 18
  godina') vs ZOR čl. 20 st. 1 (15): stricter, consistent.

Against the state framework laws:
- 18/03 čl. 53 st. 3 tač. f (the parents' council 'kandiduje i bira predstavnike roditelja u školski odbor') vs čl. 102
  st. 2, 4–5 (Ministry competition; the minister appoints from the list if no proposal comes within 15 days, or
  without proposals where the qualified applicants equal the seats) (closest miss against 18/03). Precedent (MH-146,
  MH-167, MH-176) reads appointment on the council's proposal as a procedure čl. 51 st. 3 leaves to law ('u skladu sa
  zakonom propisanom procedurom'). The equal-number case is the hardest for that reading: the parents' member is the
  only qualified applicant, and the council neither nominates nor elects him. Not proposed; the parent may weigh it.
- 18/03 čl. 51 st. 5 ('bez naknade'), 63/08 čl. 16 st. 4 vs čl. 102 st. 12 ('dobrovoljan i besplatan', the Government
  sets 'naknade troškova dolaska na sjednice'): reimbursement of travel costs only, which BIH-0295 left out of both
  norms as the repayment of an expense; no attendance fee.
- 18/03 čl. 51 st. 4 ('u principu prema popisu … 1991') vs čl. 102 st. 13 ('mora odražavati nacionalni sastav
  zajednice'): both soft; five seats tied to bodies cannot be tested against them (as MH-167, MH-176).
- 18/03 čl. 52 st. 1, 63/08 čl. 17 st. 1 (the board appoints the director) vs čl. 100 st. 3 (board, with the
  minister's prior consent: procedure), st. 7 (minister appoints acting directors: an interim measure, ŽP precedent;
  BIH-0553 was certified only where the minister appoints the director himself), st. 6 and 12 (minister dismisses:
  outside čl. 52 st. 1, which speaks of appointment). čl. 100 st. 9 (private schools): 18/03 čl. 52 st. 1 covers public
  schools only.
- 18/03 čl. 17 st. 2 (free 'u skladu sa zakonom') vs čl. 7 st. 1 ('upisnine učenika'), čl. 79 st. 1 (fees for class
  exams, waiver by the teachers' council), čl. 8 st. 3 (private schools): the state rule defers to law (MH-158,
  MH-176).
- 18/03 čl. 12 st. 5 (right to compete for any secondary school) vs čl. 52 st. 2 (17, exceptionally 18): an age rule
  for all applicants (MH-158, MH-167, MH-176). čl. 52 st. 1, 8 copy the equal-conditions rule; čl. 26 st. 2 (private
  schools' equal opportunities) is met by čl. 52 st. 8.
- 18/03 čl. 13 st. 2–4 vs čl. 53 st. 2, 4 and čl. 74: copied ('15. travnja tekuće školske godine' is the same day, TK
  precedent); difference exams are allowed by čl. 13 st. 3 (BIH-0354 rejected).
- 18/03 čl. 19 st. 1–2 vs čl. 60–61: čl. 61 st. 1 adds 'a može se obavljati i u drugim ustanovama', so regular
  schooling is not excluded.
- 18/03 čl. 7 st. 2 (all pupils study both official scripts) vs čl. 11 st. 1 (teaching in the Latin script):
  teaching in one script does not exclude studying the other. čl. 7 st. 1 is copied by čl. 11 st. 1.
- 18/03 čl. 4, čl. 17 st. 1 vs čl. 14 (foreigners' right once a stay over three months is approved): a right granted,
  no prohibition for shorter stays (secondary school is not compulsory).
- 18/03 čl. 11 (free movement) vs čl. 83 st. 2 tač. a (BiH citizenship): citizenship does not restrict movement within
  BiH.
- 18/03 čl. 41 st. 1 (autonomy in hiring 'u skladu s važećim propisima') vs čl. 86 st. 2, čl. 87 st. 3 (Ministry's
  consent, unassigned staff first): the autonomy defers to the regulations.
- 18/03 čl. 57, 58 vs čl. 110: čl. 110 st. 3 copies čl. 58 st. 1; st. 1–2 send the procedure to the inspection law and
  the ZUP (not in corpus / not needed); no exclusion of the 30-day steps.
- 63/08 čl. 8 st. 2 (the competent minister adopts the VET curriculum) vs čl. 32 st. 5–6 (a private VET school adopts
  its own plan with the minister's consent): cumulative acts (TK precedent, MH-167). 63/08 čl. 9 st. 2–3 (school part
  ≤ 30 %, approved by the minister): ŽZH has no school part except the optional plan of čl. 31 st. 9 (with consent):
  silence. 63/08 čl. 7 st. 4 vs čl. 53 st. 2–3: a minister's decision within the law's exam condition meets both.
  63/08 čl. 18 (advisory council in every VET school): silence; the statute can provide it. 63/08 čl. 20 vs čl. 7,
  čl. 45: cumulative consents. 63/08 čl. 21 vs čl. 37: adult education goes to the cantonal adult education law (not
  in corpus). 63/08 čl. 6 vs čl. 18 st. 5–7, čl. 29 st. 1: within st. 3's allowance for shorter programmes.

## 5. Techniques

- **semantic**: every entry read and paired against its neighbours, both framework laws in full, the meeting
  articles of the ŽZH primary law and FBiH Zakon o radu; results in sections 2–4 (candidates A, B, C, D, F).
- **finite_case**: closed lists read: school types (čl. 16 st. 1 tač. a–f) against the exam rule (čl. 73 st. 1–3:
  matura for gymnasiums, final exam for vocational and art schools; religious, special-needs and adult schools: the
  outcome of st. 1 with the choice delegated to the minister, st. 6, not a gap, ŽP precedent); programmes (čl. 29
  st. 1, čl. 30 st. 2) against durations (čl. 17, 18 st. 5–7, 20 st. 1): consistent; pedagogical measures × imposing
  organ × appeal organ (čl. 80 st. 3, 5, 7, 9 with čl. 98 st. 3 tač. h): consistent; loss of status (čl. 64 tač. a–d);
  repeats by programme (čl. 77 st. 1–3); director's assessment grades (čl. 100 st. 11–12); board composition (čl. 102
  st. 3, 8). Triage's finite-case leads read: čl. 13 st. 1–2 (candidate D), čl. 26 st. 3, čl. 41 st. 1, čl. 52 st. 1,
  2, 6, čl. 53 st. 1, 4, čl. 58 st. 2, čl. 72 st. 5, čl. 73a st. 1, čl. 77 st. 1–3, čl. 80 st. 8, čl. 106 st. 1: no
  further lead. Penal items (čl. 111 st. 1–2 tač. a–f) checked against the articles they cite (tač. f, section 3).
  No finite-case candidate beyond A (čl. 73 st. 4 applies across types, which is what collides with 63/08).
- **threshold_grid**: provisions with counts, grades, hours, periods, ages and percentages read. Groups a discovery
  schedule could take:
  (1) **failing final grades at the end of the teaching year** (not flagged by triage; the shape of `zdk-ss-97`):
  čl. 76 st. 1 "Na popravni ispit upućuje se učenik srednje škole koji na kraju nastavne godine ima ocjenu nedovoljan
  (1) iz najviše dva nastavna predmeta." (1–2, 'najviše' inclusive; a pupil with none is not 'upućen') and čl. 76 st. 5
  tač. a "ako ima tri ili više zaključnih ocjena nedovoljan (1)" (≥ 3, 'ili više' inclusive) → 'Učenik ponavlja
  razred'. One final grade per subject, so one measure. Expected: contiguous, no overlap; the point 0 is the pupil who
  has finished the grade (čl. 72 st. 4), a read gap, not a defect. **Eligible.**
  (2) **general success by average** (not flagged): čl. 72 st. 4 tač. a "ako ima srednju ocjenu najmanje 4,50", tač. b
  "od 3,50 do 4,49", tač. c "od 2,50 do 3,49", tač. d "2 do 2,49" (each inclusive at both ends), for a pupil 'koji
  nema zaključnih ocjena nedovoljan (1)'; st. 5 (any failing grade → 'nedovoljan') is a separate feature; st. 6 the
  mean of positive grades, so the floor is 2,00. On a grid of hundredths (200…500) the bands are contiguous; on a
  real-valued mean they leave holes (4,491–4,499 …), the rounding question MH-158 (ZP primary) left as not a candidate.
  **Eligible** on the hundredths reading; the holes are outside the tool.
  (3) **`čl. 41/period`, daily and weekly teaching** (triage group; with the čl. 40 st. 2 lead): čl. 41 st. 1 "a ne
  može iznositi više od 35 sati tjedno, odnosno 7 sati dnevno" (≤ 35 a week, ≤ 7 a day, 'ne više od' inclusive);
  čl. 41 st. 3 "Praktična nastava može trajati najviše osam sati dnevno" (≤ 8, permission); čl. 40 st. 2 "ravnatelj
  škole može odlučiti da trajanje dnevne i tjedne nastave može biti dulje vrijeme od propisanog stavkom (1) ovog
  članka i člankom 41." (above the limits, on 'Ako opravdane okolnosti zahtijevaju' and the minister's consent,
  st. 3). On a day of practical teaching only (one measure, daily hours): at 8 st. 3 permits, st. 1 forbids → a
  collision at one point with a `Settled` verdict (specialis, section 4); čl. 40 st. 2 as an exception feature over
  both (settled by the express reference). **Eligible** for the practical-only day. A mixed day (theory plus practical,
  the limit on their sum) is a computed value: **unsupported**. Units: st. 1 'sati' against the 45-minute lesson
  (st. 2) and the 60-minute practical hour outside school (st. 4); a schedule must state which hour it counts. Weekly:
  st. 3 sets no weekly figure; 5 × 8 = 40 is forbidden by st. 1 and not permitted by st. 3: consistent.
  (4) **`čl. 100/period`, acting director** (triage group): čl. 100 st. 7 "na rok koji ne može biti duži od šest
  mjeseci" (≤ 6), "najkasnije tri mjeseca prije isteka ovog roka" (end − 3 months), "Ako i nakon isteka roka od šest
  mjeseci od imenovanja vršitelja dužnosti ravnatelja" (elapsed ≥ 6), "na još najviše šest mjeseci" (≤ 6 more). A
  schedule could take the term lengths (first ≤ 6, renewal only after six months, renewal ≤ 6): consistent; for a
  first term below six months the renewal clause cannot apply at its end and the first sentence applies again (no
  gap). The competition deadline is relative to a term the minister chooses (measure against measure): **unsupported**
  on the grid; read by hand as candidate E. Triage joined čl. 100 st. 1 tač. b ("najmanje pet godina radnog iskustva",
  the candidate's experience), a different measure; not comparable. Related single thresholds of other bodies:
  čl. 100 st. 2 (four years), čl. 101 st. 4 ("mandat od četiri godine koji ne može biti duži od mandata na koji je
  imenovan ravnatelj"), čl. 102 st. 10 (four years), čl. 103 st. 3 (commission "najduže šest mjeseci").
  (5) **repeats** (čl. 77 st. 1 "dva puta", st. 2 "samo jedanput", st. 3 "samo jedanput", by programme type): a
  count × programme grid would show no collision; a pupil who must repeat beyond the limit loses regular status
  (čl. 64 tač. c). Eligible but empty of conflict.
  Not groups / unsupported: čl. 52 st. 2 (17, exceptionally 18: one provision with its own exception), čl. 61 st. 1
  (21), čl. 83 st. 2 tač. b (18, employees), čl. 14 ('više od tri mjeseca'), čl. 79 st. 1 ('više od 20%'), čl. 91
  st. 2 (26 hours), čl. 101 st. 1 (300 pupils or two shifts), čl. 39 st. 2 (175/35, 160/32, 'u pravilu'), čl. 42
  st. 2 (two failing marks in a subject): single thresholds. čl. 86 st. 4 tač. a, st. 5, st. 6, čl. 87 st. 3 and
  čl. 90 st. 1 (periods tied to the calendar's educational periods and teaching year): dates set by the calendar, not
  constants: unsupported. No schedule was written or run by this reader.
- **dead_rule**: every condition and internal reference read. None dead: čl. 81 st. 9, čl. 114 st. 6 (lists with live
  items), čl. 62 (čl. 79 still applies), čl. 86 st. 4 tač. d and čl. 87 st. 4–5 (mechanical; the words can apply),
  čl. 111 tač. f (live branch), čl. 103 st. 2 ('osim prava na davanje prijedloga …': the board proposes to the minister,
  čl. 100 st. 7).
- **impossible_duty**: every duty with a time limit read: čl. 21 st. 3, 6, 8; čl. 28 st. 1; čl. 38 st. 4–5; čl. 39
  st. 4; čl. 53 st. 4; čl. 68 st. 3; čl. 76 st. 2; čl. 81 st. 3, 5, 7; čl. 84 st. 4; čl. 86 st. 4–6; čl. 87 st. 3, 6;
  čl. 90 st. 1–2; čl. 94 st. 1; čl. 100 st. 7, 10; čl. 102 st. 4, 17; čl. 103 st. 3; čl. 112–114. Found: candidate E
  (čl. 100 st. 7). The transitional deadlines run from the act's own entry into force and are spent, not impossible;
  11/24 inserted none counted from 'stupanja na snagu ovoga Zakona'. čl. 21 (31 January + 60 days vs 31 March) is an
  application limit, not a duty (section 3).
- **definition_defect**: `definitions.py` found only čl. 100 st. 10 ('Ocjena rada ravnatelja … podrazumijeva', defined
  once). By hand: 'Ministarstvo' defined twice with the same words (čl. 2 st. 3, čl. 15 st. 2): harmless; 'ministar'
  (čl. 1 st. 6; 'Ministar' capitalised in čl. 68 st. 5–7 and čl. 73a st. 2, the same office); 'Zakon' (čl. 1 st. 1,
  with the wrong name 'u srednjim školama': mechanical), 'Županija', 'BiH', 'Okvirni zakon', 'Vlada'; 'srednja škola'
  (čl. 1 st. 2 vs čl. 16 st. 1, closest miss, section 4); 'srednja škola s pravom javnosti' (čl. 24 st. 1 and st. 4:
  founded under the act / acquires the right by the minister's consent and approval: one meaning); 'učenici s
  posebnim odgojno-obrazovnim potrebama' (čl. 56 st. 1) and 'učenici s teškoćama' (čl. 59 st. 1; čl. 33 describes who
  follows adapted programmes, a different term); 'zaposlenici srednje škole' (čl. 83 st. 1); 'neraspoređeni
  zaposlenici' (čl. 87 st. 1); 'stručni suradnici' (čl. 85 st. 3); 'pripravnici', 'volonteri' (čl. 89 st. 1–2);
  'nastavničko vijeće', 'razredno vijeće', 'stručni aktivi', 'razrednik' (čl. 104 st. 2, 5, 7, 9) and 'županijski
  stručni aktivi' (čl. 104a st. 1, another term); 'strukovne škole' (čl. 18 st. 1, open list). No defect.
- **gap**: express domain, čl. 1 st. 1: "uređuje se djelatnost srednjoškolskog odgoja i obrazovanja u Županiji
  Zapadnohercegovačkoj …, a osobito sljedeće: a) ciljevi … f) prava i obveze zaposlenika škola g) upravljanje školom
  …". Searched: moves between schools after 11/24 (primary čl. 79, čl. 87 st. 3, čl. 86 st. 1, 4 tač. b: no gap); exam
  type for religious, special-needs and adult schools (čl. 73 st. 1, 6: delegated); a pupil who must repeat beyond
  čl. 77 (čl. 64 tač. c); an acting director after a term under six months (čl. 100 st. 7 first sentence again); the
  board commission after six months (čl. 103 st. 2 again, 'novi nije imenovan'); the time limit to appeal a
  pedagogical measure (ZUP, čl. 2 st. 2); a career-changer who wants to teach (čl. 86 st. 5–6: an outcome); the board
  of a pupils' home (čl. 102 applies through čl. 1 st. 2: an outcome, a reading question). None is a gap.
- **temporal_scope**: two versions. 20/17 in force 24 November 2017 (repealed the Zakon o srednjem školstvu 6/04 …
  17/16, čl. 115, not in corpus; old bylaws apply until new ones unless contrary, čl. 112 st. 3); 11/24 in force
  2024-06-05, its own transitional articles (čl. 22–26) not in corpus, so how pending moves under the old čl. 88 or
  old-law board mandates were carried over cannot be read. Spent: čl. 113 st. 1 (to 23 January 2018), čl. 112 st. 1–2
  and čl. 113 st. 2 (to 24 May 2018), čl. 114 st. 2 (to 24 November 2020). Candidates A–F rest on provisions in force
  together today (čl. 73 st. 4, 102 st. 3, 21 st. 2, 13 st. 2, 100 st. 7, 11 st. 1 are 20/17 text 11/24 did not
  change, except čl. 21 st. 1's 'prethodnu' and čl. 102 st. 4); against 18/03 (2003) and 63/08 (2008) posterior does
  not cross legal orders. Pending: the ŽZH VET law (2025, MH-794), later and special for vocational schools (A, F).
- **joint_compliance**: composition rules read: čl. 102 st. 1, 3 (5 = 1 + 1 + 2 + 1), st. 8 (private: 2 + 1 + 2),
  st. 13 (national composition, gender equality), st. 14–16 (director, relatives to the second degree, assistant
  director excluded; resignation on candidacy), with 18/03 čl. 51 st. 3–4 and 63/08 čl. 16 st. 2–3; čl. 21 st. 5, 10
  and čl. 103 st. 2 (three-member commissions); čl. 85 st. 7 (commission of a teacher and all stručni suradnici but
  the librarian). Within the act all can be met together (the exclusions narrow pools; the director sits on the
  teachers' council, čl. 104 st. 2, but the council can propose others). Against 18/03 čl. 51 st. 3 the public board
  cannot (candidate B). No tool was run.

## 6. Mechanical, not recorded

- čl. 1 st. 1 'Zakonom o odgoju i obrazovanju u srednjim školama' (title '… u srednjoj školi').
- čl. 4 tač. d 'd) d)' (printed so, meta.json); 'djelatnosti … temelji se' (tač. d, f) number agreement.
- čl. 8 st. 1 'srednje škola'; čl. 37 'važećim županijskom zakonom'; čl. 5 st. 1 and passim 'Županijskim pedagoški
  standardom' (as 11/24 printed it); čl. 82 st. 2 tač. b 'roditelja/skrbnika a učenika'; čl. 83 st. 2 tač. g
  'osuđena kazneno djelo' ('za' missing); čl. 85 st. 5 'didaktičko- metodičko'; čl. 88 st. 1 'uvijete'; čl. 100 st. 2
  'ministarstva' lower case; čl. 114 st. 2 'na neodređeno radno vrijeme'; čl. 116 mixed quotation marks.
- čl. 24 st. 3 'zajednički dio … iz članka 31.' (čl. 31 st. 2 as 11/24 wrote it).
- čl. 52 st. 5 'u skladu s odredbom stavka (1)' (bases in st. 3).
- čl. 62 cites čl. 79 (11/24 rewrote it as the absence rule).
- čl. 81 st. 9 lists st. (6), a permission.
- čl. 86 st. 4 tač. d 'u skladu s člankom 16.' (čl. 88; as 11/24 printed it).
- čl. 87 st. 4–5 'u skladu s člankom 88.' (since 11/24 same-school moves; moves between schools: primary čl. 79).
- čl. 90 paragraphs (1), (2), (2) (printed so).
- čl. 111 st. 1–2 tač. f 'u skladu s člankom 86.' (the breach is the missing consent).
- čl. 114 st. 6 'stavaka (4), (5) i (6)' (st. 3–5).
- čl. 2 st. 3 / čl. 15 st. 2 'Ministarstvo' defined twice in the same words.

## 7. Coverage

Every entry of the act was read in full (118 of 118: čl. 1–116, 73a, 104a). Both framework laws were read in full
(61 and 25 articles). The ŽZH primary law and the FBiH Zakon o radu were read only at the articles listed in
section 1 (ZOR čl. 94 and čl. 171 only as search hits). Not read, because not in `corpus/`: the FBiH Zakon o
prekršajima (čl. 111 st. 3 not compared), the ŽZH Zakon o srednjem strukovnom obrazovanju i obuci (2025, MH-794; A and
F to be reread after it), the ŽZH Zakon o ustanovama (čl. 1 st. 4), the ŽZH laws on adult education, on the recognition
of foreign documents and on education inspection (čl. 37, 75, 110), the state Zakon o zaštiti prava pripadnika
nacionalnih manjina (čl. 12 st. 1), 11/24's own transitional articles (čl. 22–26), and the minister's and Government's
bylaws (čl. 112). None is cited as text. Ambiguous provisions, noted where they matter: 'završavaju se polaganjem'
(63/08 čl. 11 st. 2, A); 'lokalne zajednice' and 'predstavnika navedenih struktura' (18/03 čl. 51 st. 3, B); the list
of founders with 'domaće' read a contrario and 'ostalim uslovima i kriterijima' (C); the conviction as an open term
(D); 'ovog roka' (E); whether čl. 11 st. 1 binds every lesson (F); 'srednja škola' (čl. 1 st. 2 / čl. 16 st. 1); 'sati'
in čl. 41 st. 1 against st. 2 and 4. Every quote in section 2 was copied from `show.py articles` / `show.py article`
output of the corpus texts named.

## Parent session's decisions (MH-212)

Every proposed candidate was reread against the articles (show.py) before it was recorded.

| Reader's | Decision | Reason |
|---|---|---|
| A final-exam exemption | **BIH-0786** (permission_conflict, low) | As read, the BIH-0559 shape; reread after MH-794 ingests the 2025 ŽZH VET law. |
| B board without a local-community seat | **BIH-0787** (duty_conflict, medium) | As read; primary twin BIH-0785. |
| C only domestic private founders | **BIH-0788** (permission_conflict, low) | Kept with the a contrario doubt written; quoted st. 1 only in its words 11/24 left unchanged. |
| D religious education | **BIH-0789** (permission_conflict, low) | As read, the BIH-0555 twin. |
| E competition three months before the end of a shorter acting term | **dropped** | The third sentence of čl. 100 st. 7 takes the term as six months, and nothing in the act forbids the board to announce a director's competition before the vacancy: no quoted provision makes compliance impossible. |
| F teaching only in Croatian vs 63/08 čl. 8 st. 5 | **dropped** | The framework's permission arises only 'uz odobrenje nadležnog ministarstva', the cantonal Ministry; a cantonal law that gives that Ministry no room to approve withholds the condition the permission depends on rather than forbidding what the framework makes lawful on its own. Also to reread after MH-794 (the 2025 VET law may regulate the language of vocational teaching). |

Tool groups: čl. 76 st. 1 / st. 5 tač. a (failing grades) are not read by `run.py` ('zaključnih' between count and unit; 'iz najviše dva nastavna predmeta' counts subjects): `unsupported`, read by hand: 1–2 and ≥ 3 meet without overlap or hole. čl. 41 st. 1 / st. 3 (7 and 8 hours a day) and čl. 100 st. 7 (acting terms) bound an outcome in hours or months, which the grid takes only in KM: `unsupported`; čl. 41 st. 3 is the special rule for practical teaching, čl. 40 st. 2 an express exception kept by 11/24.
