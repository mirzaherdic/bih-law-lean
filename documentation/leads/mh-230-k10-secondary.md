# MH-230: Kanton 10 / Hercegbosanska županija, Zakon o srednjem školstvu: what was compared, proposed, dropped and left

Reader's notes for one act of the MH-230 stage. The parent session rereads every candidate and decides; nothing here
is in `findings/findings.json`.

## 1. Read in full

- `corpus/canton-10/zakon-o-srednjem-skolstvu/` (Zakon o srednjem školstvu, Narodne novine Hercegbosanske županije
  12/04, 12/08; no consolidated text). The 12/04 text (adopted 30. 11. 2004, published 31. 12. 2004, in force on
  publication, čl. 118; pupil provisions applied 'od početka školske 2004.12005. godine') with the Zakon o izmjenama i
  dopunama 12/08 (in force 2008-12-16, the norms' conditions) applied by the ingest. All 118 entries read with
  `show.py articles … --from 1 --to 118` (two pages): scope and general provisions (čl. 1–8), the supervision, penal,
  transitional and final articles (čl. 110–118) first, then čl. 9–109 in order. `meta.json` notes and
  `corpus/notes/canton-10.md` read (7/04 is not an act here; 12/08 deleted čl. 15 and renumbered čl. 16–119 as 15–118
  without changing the numbers its text cites; printing slips listed there). The 12/08 edit list in
  `scripts/corpus/amendments/canton-10-zakon-o-srednjem-skolstvu.json` read to know which provisions 12/08 wrote (in
  current numbers): čl. 3, 4 st. 2 (two words), 20, 27, 28, 34, 35 (replaced), 36 st. 2 ('do početka školske godine')
  and st. 3 (inserted), 37 st. 3, 39 st. 1 ('najviše' → 'najmanje'), 44, 46 st. 3 (inserted), **60 st. 1, 4, 5**, 61
  st. 3 ('tri mjeseci'), **63 st. 1–2**, 64 st. 1 (third item, professional exam), 66 st. 1 (second sentence), 67 st. 2,
  69 st. 2, 70 st. 2, 71 ('Aktima'), 76 st. 5, **83 st. 4–5 (inserted)**, 86 st. 4, 88 st. 2, 94 st. 3 ('Aktima'), 96
  st. 3, 99 st. 2 and st. 3 (inserted, so the old st. 3–5 are now st. 4–6), 107. **Not changed by 12/08: čl. 90 (the
  exemption), čl. 93 (pedagogical measures), čl. 79, čl. 42.**
- State framework laws, read in full: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni
  glasnik BiH 18/03, čl. 1–61; binding clause čl. 1 st. 16–17, harmonisation čl. 59 st. 3, interim measures čl. 60)
  and Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08, čl.
  1–25; published 5. 8. 2008, in force on the eighth day, čl. 25; harmonisation within six months, čl. 24). Time order:
  18/03 (2003) < 12/04 (2004) < 63/08 (August 2008) < 12/08 (December 2008); 12/08 did not touch the provisions that
  meet 63/08 in candidate A. Posterior and specialis do not cross legal orders.
- FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22): čl. 1, 2, 3, 222, 223, 227, 236 (candidate C).
- Kanton 10 Zakon o osnovnom školstvu (12/04, 12/08), meeting articles only, found by `show.py search`: čl. 84 (board,
  the same 2 + 2 + 1 composition as secondary čl. 60), čl. 85 st. 2–3 (commission), čl. 82 st. 1 and čl. 83 st. 2 (acting
  director), čl. 54 st. 1 (three days for a re-examination request), čl. 58 st. 4–6 (appeal to the Ministry against
  pedagogical measures, including transfer to another school), čl. 23 st. 3 (30 September).
- Tool output read (section 5 and 7): `definitions.py` (0 definitions, 6 aliases, no circle), `triage.py` (5 groups,
  none eligible; joint-compliance lead čl. 60; definition signals 8), `reading_leads.py --text` (domain čl. 1;
  temporal čl. 50, 113–118; event deadlines čl. 115 st. 1–2; dates čl. 113; exclusive_and čl. 9 st. 2), `coverage.py`.
- Precedent read: `mh-212-zzh-secondary.md` (model, with its parent's decisions), `mh-176-zdk-secondary.md` (skimmed;
  sections 4, 5 and its parent's decisions), `mh-176-zdk-primary.md` (general-success bands), `mh-158-zp-secondary.md`
  (special organisations), `mh-212-zzh-primary.md` (special institutions); findings BIH-0786, BIH-0787 (norms,
  explanations), BIH-0553, BIH-0381, BIH-0827 (norms, explanations), titles of BIH-0259/0260/0296/0297/0343/0351/0353
  (boards), BIH-0555/0784/0789 (religious education), BIH-0559/0700 (exemption), BIH-0728/0782 (disciplinary transfer),
  BIH-0300/0660 (15 April / 30 April difference exams), BIH-0382, BIH-0556; schedule `zdk-ss-97.json`.

## 2. Proposed candidates (3)

Scope as earlier canton stages: cantonal law against a state framework law is `entity_vs_state` (BIH-0786, 0787); a
cantonal law against the FBiH ZUP is `law_vs_law` (BIH-0381, 0827). Strength, as I read it: A strong (twin of the
certified BIH-0559); B moderate (weaker than BIH-0787: one founder seat is open to a reconciling reading); C moderate
(joins a group waiting for one reading; one extra doubt of its own).

**Jurisdiction string (tooling, for the parent).** No finding cites a Kanton 10 act yet. `check_findings.py` maps a
norm's jurisdiction to `corpus/<jurisdiction with ':' → '-'>`, so `canton:10` would find `corpus/canton-10/`, but its
`JURISDICTIONS` regex (`canton:[A-Za-zČĆŽŠĐčćžšđ -]+`) admits no digit: `canton:10` fails the schema check, and a name
(`canton:Hercegbosanski`) would look for `corpus/canton-hercegbosanski/`. Below I write `canton:10` (act title and
gazette exactly as meta.json gives them); the parent has to settle the string (widen the regex, or an alias) before
recording.

### Candidate A. Pupil with excellent success throughout secondary education exempt from the final exam (Kanton 10) vs vocational education ends by taking the final exam/matura (63/08)

- **Title**: Pupils of vocational and art schools who achieved excellent success throughout secondary education are
  exempt from the final exam (Kanton 10 Zakon o srednjem školstvu čl. 90 st. 4, st. 3) vs secondary vocational education
  and training ends by taking the final exam/matura (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 11
  st. 2).
- **Kind**: permission_conflict. **Scope**: entity_vs_state. **Severity**: low (as BIH-0559, BIH-0700, BIH-0786).
- **Norms**:
  1. `canton:10`, law, `Zakon o srednjem školstvu`, `Narodne novine Hercegbosanske županije 12/04, 12/08`, čl. 90
     st. 4: "Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh oslobađa se polaganja
     mature, odnosno završnog ispita."
  2. Same act, čl. 90 st. 3: "Završni ispit polaže učenik strukovne i umjetničke škole."
  3. state, law, `Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini`, `Službeni glasnik BiH
     63/08`, čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature."
  4. Same 63/08, čl. 2 tač. b: "Institucija srednjeg stručnog obrazovanja i obuke je srednja škola organizirana kao
     srednja tehnička i stručna škola, umjetnička škola, škole posebne namjene i druge vrste škola"
  5. Kanton 10 act, čl. 22 st. 3: "Strukovne škole su tehničke, industrijske, obrtničke i druge"
  6. Same 63/08, čl. 24: "Svi zakoni u entitetu Republici Srpskoj, kantonima u Federaciji BiH i Brčko Distriktu BiH"
  7. (context) Kanton 10 act, čl. 26: "Na završetku obrazovanja u srednjim strukovnim školama polaže se završni ispit
     po nastavnom planu i programu za svaki tip strukovnog zanimanja." and čl. 33: "Na završetku obrazovanja u
     umjetničkoj školi polaže se završni ispit po nastavnom planu i programu."
  8. (context) Kanton 10 act, čl. 91 st. 2: "Na završetku srednje škole učeniku se izdaje maturalna svjedodžba ili
     svjedodžba o završnom ispitu."
- **Draft explanation.** Addressees: a Kanton 10 vocational school (strukovna škola: technical, industrial, crafts and
  others, čl. 15, čl. 22 st. 3) or art school (čl. 31) and its pupil. The act makes every pupil take the matura or the
  final exam at the end of secondary education (čl. 90 st. 1), the final exam for vocational and art pupils (st. 3; also
  čl. 26, čl. 33), and exempts the pupil who achieved excellent success throughout secondary education (st. 4): that
  pupil completes without the exam. 63/08 čl. 11 st. 2 has vocational education end by taking the final exam/matura in
  every VET institution of čl. 2 tač. b (technical and vocational schools, art schools, others). Witness: a pupil of a
  four-year technical school in Livno (čl. 22 st. 1: at least three years gives srednja stručna sprema) whose general
  success was 'odličan (5)' (mean at least 4,50 and no failing grade, čl. 85 st. 3) in each of the four grades
  completes in June 2027 without the final exam: the Kanton 10 act permits it, 63/08 has vocational education end by
  taking the exam. Controls: a pupil with one year 'vrlo dobar' takes the exam under both; a gymnasium pupil exempt
  from the matura (čl. 90 st. 2, čl. 19) is outside 63/08 čl. 2 tač. b. Same shape as the certified BIH-0559 (ŽP) and the
  candidates BIH-0700 (ZDK) and BIH-0786 (ŽZH); like ŽZH, the exemption rests on success alone (no final paper as ŽP, no
  behaviour condition as ZDK).
- **Priority.** Different legal orders: neither specialis nor posterior orders them; no clause of either act yields to
  the other. Within the act čl. 90 st. 4 is the express exception to st. 1, st. 3, čl. 26 and čl. 33 (settled there).
  63/08 čl. 11 st. 3 ('Pravila i procedure ocjenjivanja i ispitivanja određuju nadležne obrazovne vlasti') read, as in
  BIH-0559 and its cross-check, as rules on how the exam is taken, not a power to dispense with it. 63/08 binds the
  cantons by its own terms (norm 6, čl. 23 st. 2); whether the State may bind the cantons in education is left open as
  in BIH-0559.
- **Doubts.** (1) 'završavaju se polaganjem' read as a requirement (as BIH-0559, certified). (2) Time: čl. 90 st. 4 is
  2004 text, earlier than 63/08 (2008); 63/08 čl. 24 asked the cantons to harmonise within six months, and 12/08
  (December 2008, after 63/08) amended the act without touching čl. 90; posterior does not cross legal orders in any
  case. Unlike ŽZH (BIH-0786, doubt on the 2025 ŽZH VET law), **no Kanton 10 law on vocational education is in
  `corpus/canton-10/`** (only the three education laws), and the act cites no such law; I found nothing that would
  displace the exemption inside cantonal law, but I did not search outside the corpus. (3) Art schools: 63/08 čl. 2
  tač. b lists 'umjetnička škola'; the witness is a technical school anyway. (4) The minister's rules on the matura and
  final exam (čl. 90 st. 5; čl. 28, čl. 35 Ministry rulebooks) are not in corpus; a bylaw cannot remove the statutory
  exemption. (5) Norm 8 issues a final-exam certificate to every graduate, also the exempt one; it does not reconcile
  the pair. (6) The 1–2-year programmes (niža stručna sprema, čl. 22 st. 2) fall under čl. 26 and 63/08 čl. 6 st. 3; the
  witness does not need them.
- **Nearest existing**: BIH-0559 (certified), BIH-0700, BIH-0786 (candidates).

### Candidate B. Board of a public secondary school: two members from teachers, two chosen by the founder (the cantonal Government), one by parents, so no seat for the local community (Kanton 10) vs members from staff, founder, local community and parents on equal representation (18/03)

- **Title**: Board of a public secondary school: five members, two elected from the teachers and professional
  associates, two chosen by the founder, the cantonal Government, and one by the parents, so no member represents the
  local community (Kanton 10 Zakon o srednjem školstvu čl. 60 st. 1, st. 4–5, čl. 9 st. 1) vs members chosen from
  staff, founder, local community and parents 'po principu ravnopravne zastupljenosti predstavnika navedenih struktura'
  (state Okvirni zakon o osnovnom i srednjem obrazovanju čl. 51 st. 3).
- **Kind**: duty_conflict. **Scope**: entity_vs_state. **Severity**: medium (every board of a public secondary school
  in the canton, every mandate; as BIH-0787), if the parent keeps it.
- **Norms**:
  1. state, law, `Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini`, `Službeni glasnik BiH 18/03`,
     čl. 51 st. 3: "Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i
     roditelja, u skladu sa zakonom propisanom procedurom, a po principu ravnopravne zastupljenosti predstavnika
     navedenih struktura."
  2. `canton:10` act (as in A), čl. 60 st. 1: "Školski odbor broji 5 članova"
  3. Same, čl. 60 st. 4 (12/08): "Dva člana školskog odbora biraju se iz reda učitelja i stručnih suradnika, dva člana
     bira osnivač po proceduri koja je predviđena zakonskim propisima, jednog člana biraju roditelji iz reda roditelja
     učenika"
  4. Same, čl. 60 st. 5 (12/08, first sentence): "Član školskog odbora iz reda osnivača bira se temeljem javnog
     natječaja kojeg raspisuje osnivač."
  5. Same, čl. 9 st. 1: "Srednje škole kao javne ustanove može osnovati Vlada Kantona (u daljem tekstu: Osnivač)"
  6. Same, čl. 114: "Vlada Kantona preuzima prava i obveze osnivača prema postojećim srednjim školama osnovanim po
     ranijim propisima na prostoru Kantona."
  7. Same, čl. 60 st. 6: "Članove školskog odbora imenuje i razrješava osnivač."
  8. 18/03 čl. 1 st. 16: "Organi vlasti nadležni za organiziranje obrazovnog sistema u Brčko Distriktu BiH, Republici
     Srpskoj, Federaciji BiH i kantonima, u skladu sa ustavom (u daljem tekstu: nadležne obrazovne vlasti) … obavezni su
     primjenjivati i poštivati principe i norme utvrđene ovim zakonom"
  9. (context, and the main doubt) Kanton 10 act čl. 60 st. 2: "Članovi Školskog odbora biraju se iz reda nastavnika i
     stručnih suradnika, osnivača i lokalne zajednice i roditelja, sukladno propisanoj proceduri, a po načelu
     ravnopravne zastupljenosti predstavnika navedenih struktura."
- **Draft explanation.** Addressees: the founder of a public secondary school, the Government of the Canton (norms 5,
  6; financing čl. 108 st. 1), which chooses two members after its own public competition and appoints and dismisses
  all members (norms 3, 4, 7), and the teachers' and parents' bodies that elect the others (st. 5). Kanton 10 fixes the
  board at five (norm 2) and since 12/08 assigns the seats: two elected from the teachers and professional associates,
  two chosen by the founder, one by the parents (norm 3). 18/03 čl. 51 st. 3, on the MH-489 reading (BIH-0259 and five
  others: representation as near equal as the size allows, every group represented, none more than one member ahead),
  needs a seat for each of staff, founder, local community and parents. On the plain reading of st. 4 (the founder's
  two members represent the founder), the local community has no seat and the founder and the staff have two each,
  two ahead of the local community: no board the act allows meets the framework. Witness: the board of the public
  secondary school in Tomislavgrad, whose founder is the Government (čl. 114): two teachers, two members the Government
  chose after its competition as its members, one parent; nobody represents the municipality or the local community
  where the school stands. The Government is the cantonal executive, not the local community, so the founder's seats
  cannot double as the local community's (unlike a municipality-founded school in ŽZH, doubt (1) of BIH-0787). Control:
  a private school's board (čl. 59, founder appoints freely) can include a local-community member.
- **Priority.** Different legal orders; čl. 60 does not refer to 18/03 (the act names 18/03 elsewhere, čl. 5 st. 1,
  čl. 7 st. 4, čl. 12 st. 3–5); 18/03 'u skladu sa zakonom propisanom procedurom' leaves the procedure, not the groups,
  to the canton. 18/03 binds by its own terms (norm 8, čl. 59 st. 3). State-competence doubt as BIH-0787.
- **Doubts.** (1) **The reconciling reading (decisive).** St. 4 says the founder 'bira' two members; it does not say
  both are 'iz reda osnivača'. St. 5 gives a procedure for 'Član … iz reda osnivača' in the singular, and plural forms
  for the teachers' and parents' members. If the singular is read literally, only one founder-chosen member is the
  founder's, and the second founder-chosen seat may (and, read with the act's own st. 2, should) go to a
  local-community representative: 2 staff, 1 founder, 1 local community, 1 parent, which meets MH-489. On that reading
  a conduct honours both and there is no duty conflict. Against it: the singular may be generic (the next sentence's
  'Članovi … iz reda roditelja … bira' mixes number too), st. 4's 'dva člana bira osnivač' is the founder's quota, and
  nothing in the act gives the local community any role in naming a member. I lean to the plain reading but the parent
  may well reject on the harmonious one. (2) Intra-act: st. 2 (12/04 text, kept) lists the local community; st. 4 (12/08)
  gives it no seat on the plain reading. Not proposed as a separate intra_act pair: within the act 12/08's st. 4 is later
  and more specific, and st. 2 reads as a principle; but st. 2 supports doubt (1). (3) 'lokalna zajednica' as residents
  or as the local self-government unit: the Government is neither. (4) 63/08 čl. 16 st. 2 names pools, not seats
  (BIH-0353 rejected), and adds nothing. (5) St. 3 (national composition) and 18/03 čl. 51 st. 4 are soft and not tested.
- **Twin (primary reader)**: Kanton 10 Zakon o osnovnom školstvu čl. 84 st. 1–6, the same words (st. 2 'članova
  lokalne zajednice').
- **Nearest existing**: BIH-0787 (ŽZH secondary), BIH-0785 (ŽZH primary), BIH-0825 (KS); rejected BIH-0259/0260/0296/
  0297 (every group had a seat).

### Candidate C. Appeal against a pupil's exclusion: three days from the written notice (Kanton 10) vs 15 days (FBiH ZUP)

- **Title**: Appeal against a pedagogical measure, an exclusion from school being appealed to the Ministry: 'u roku od
  tri dana od dana primitka pismene obavijesti o izricanju pedagoške mjere' (Kanton 10 Zakon o srednjem školstvu čl. 93
  st. 4–5) vs 15 days 'ako zakonom nije drugačije određeno' (FBiH Zakon o upravnom postupku čl. 227 st. 1).
- **Kind**: duty_conflict. **Scope**: law_vs_law. **Severity**: medium (as BIH-0381: only appeals lodged on day 4 to 15,
  but there the right of appeal against an exclusion is lost).
- **Norms**:
  1. fbih, law, `Zakon o upravnom postupku`, `Službene novine Federacije BiH 2/98, 48/99, 61/22`, čl. 227 st. 1: "Žalba
     protiv rješenja se podnosi u roku od 15 dana, ako zakonom nije drugačije određeno."
  2. `canton:10` act, čl. 93 st. 4: "Učenik, njegov roditelj ili staratelj imaju pravo žalbe na izrečenu pedagošku
     mjeru u roku od tri dana od dana primitka pismene obavijesti o izricanju pedagoške mjere."
  3. Same, čl. 93 st. 5: "Na odluku o isključenju učenika iz škole može se izjaviti žalba Ministarstvu. Odluka
     Ministarstva je konačna."
  4. Same, čl. 93 st. 2: "Učenicima se, zbog povrede dužnosti i neispunjenja obveza, mogu izreći pedagoške mjere:
     opomena, ukor, opomena pred isključenje i isključenje iz škole."
  5. ZUP čl. 1 st. 1: "Po ovom zakonu dužni su postupati organi uprave Federacije Bosne i Hercegovine (u daljnjem
     tekstu: Federacija) i organi uprave kantona"
  6. ZUP čl. 1 st. 3: "Po ovom zakonu dužna su postupati i poduzeća (društva), ustanove i druga pravna lica kad u
     obavljanju javnih ovlasti (u daljnjem tekstu: institucije koje imaju javne ovlasti) koje su im povjerene zakonom ili
     propisom gradskog ili općinskog vijeća rješavaju u upravnim stvarima."
  7. ZUP čl. 236 st. 1: "Ako je žalba nedopuštena, nepravovremena ili izjavljena od neovlaštene osobe, a prvostepeni
     organ je propustio da je zbog toga odbaci, odbacit će je rješenjem organ koji je nadležan za rješavanje o žalbi."
  8. ZUP čl. 2: "Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim
     zakonom, urediti drukčije nego što su uređena ovim zakonom"
  9. ZUP čl. 222 st. 2: "Pravo žalbe protiv prvostepenog rješenja kantonalnih organa uprave i ustanova koja se donose
     na osnovu zakona kantona uređuje se zakonom kantona iz odgovarajuće upravne oblasti."
  10. ZUP čl. 1 st. 2: "Nadležna tijela kantona mogu donositi dopunska pravila upravnog postupka, koja moraju biti
      sukladna ovom zakonu."
  11. (context) Kanton 10 act čl. 69 st. 2 (dash item): "razmatra odgojno-disciplinske mjere i donosi odgovarajuće
      odluke"
- **Draft explanation.** Addressee: the Ministry (Ministarstvo znanosti, prosvjete, kulture i športa, an 'organ uprave
  kantona', ZUP čl. 1 st. 1) deciding a pupil's or parent's appeal against the school's decision excluding the pupil
  (čl. 93 st. 5; the teachers' council decides the measures, čl. 69 st. 2; the exclusion is for the current teaching
  year, st. 3, and the pupil loses regular status, čl. 94 st. 1, which since 12/08 he can never regain, čl. 83 st. 5).
  Kanton 10 grants the appeal within three days of receiving the written notice (st. 4); the ZUP gives 15 days 'ako
  zakonom nije drugačije određeno' and has the appeal body dismiss only an untimely, inadmissible or unauthorised appeal
  (čl. 236 st. 1–2). Witness: the notice of exclusion is received on Monday 1 March 2027; the parent appeals to the
  Ministry on Friday 5 March. Kanton 10: the three days ended on 4 March, the appeal is outside the right the act grants
  and the Ministry must dismiss it as late; ZUP: it is in time (to 16 March) and the Ministry must decide it on the
  merits. No decision honours both. Controls: an appeal within three days is timely under both; one after 15 days is
  late under both.
- **Priority.** As BIH-0381 and BIH-0827: different legal orders (Federation, Canton), so neither specialis nor
  posterior; the ZUP period yields 'ako zakonom nije drugačije određeno'. Whether a cantonal law is such a 'zakon' is
  the open question of that group (ZUP čl. 2 'samo izuzetno, posebnim federalnim zakonom' and čl. 1 st. 2 'dopunska
  pravila … sukladna ovom zakonu' against; čl. 222 st. 2, the cantonal law regulates 'pravo žalbe' against first-
  instance decisions of cantonal institutions, for). If 'zakonom' is read with čl. 2 as a federal law, genuine; if any
  law, settled by the express clause. The group waits for one reading.
- **Doubts.** (1) The group's reading, above. (2) **Specific to Kanton 10**: the act calls the exclusion an 'odluka'
  and counts from 'primitka pismene obavijesti', not from 'dostavljanja rješenja' (ZUP čl. 227 st. 2), and has no clause
  applying the ZUP (KS and USK call it a 'rješenje' with an administrative dispute); whether excluding a pupil is an
  'upravna stvar' decided under public powers (ZUP čl. 1 st. 3) is less evident here. The witness uses the
  Ministry's appeal decision, where ZUP čl. 1 st. 1 binds the body itself. (3) For the milder measures (opomena, ukor,
  opomena pred isključenje) the act names no appeal body in čl. 93; the board 'razmatra i rješava žalbe učenika'
  (čl. 62, eighth dash item); whether a reprimand is an administrative matter is doubtful, so the witness avoids them.
  (4) Kanton 10 has no express 'odbacuje kao neblagovremenu' as KS/USK; the late appeal is outside the right of st. 4,
  and the ZUP's own čl. 236 st. 1 would make the Ministry dismiss it if the three days govern.
- **Twin (primary reader)**: Kanton 10 Zakon o osnovnom školstvu čl. 58 st. 4–6 gives an appeal to the Ministry with no
  time limit in the lines read (st. 5 also covers transfer to another school, a BIH-0728/0782 shape for the primary
  reader); čl. 54 st. 1 has three days for a re-examination request (not a ZUP appeal).
- **Nearest existing**: BIH-0827 (KS), BIH-0381 (USK secondary), BIH-0382 (USK primary, 48 hours).

## 3. Earlier leads

There is no earlier leads file for this act (MH-229 was the ingest and extraction; `documentation/leads/` has no
`mh-229-*`). The extraction's conditions on stale references were read and are dispositioned in section 6.

## 4. Considered and dropped

Within the act:
- **čl. 83 st. 5 (12/08: a pupil who loses regular status can never regain it) with čl. 94 st. 1 (status lost by
  'ispisivanjem iz srednje škole', by exclusion, by leaving) vs the transfer rules čl. 79 st. 2–4 and 18/03 čl. 13 st.
  2, 4, 63/08 čl. 7 st. 3, and vs čl. 93 st. 3 (exclusion 'za tekuću nastavnu godinu')** (closest miss). Read literally,
  a pupil who withdraws to move to another school, or one excluded for one year, can never again be a regular pupil.
  Dropped: (a) 18/03 čl. 13 and čl. 79 recognise time and enrol the pupil 'u naredni razred'; neither says 'as a regular
  pupil', and continuing as an izvanredni pupil honours them; (b) čl. 94 st. 1's first item reads 'ispisivanjem iz
  srednje škole, gubljenjem prava na daljnje redovito obrazovanje u toj srednjoj školi', so a transfer need not be read
  as a withdrawal with loss of status; (c) within the act čl. 83 st. 5 is the later (12/08) and more specific rule
  against the 2004 čl. 93 st. 3, and čl. 93 st. 6 (class exam elsewhere for a pupil excluded before 1 April) is
  consistent with status lost. A hard rule, not a defect kind.
- **čl. 96 st. 3 (12/08: a teacher needs the passed professional exam) vs čl. 101 st. 1, 3 (teachers without experience
  start as pripravnici and take the exam within a year after the one-year internship)**: not a dead rule. A person
  without work experience can have passed the exam after unpaid training (čl. 101 st. 2 volunteers; the MH-212
  precedent on ŽZH čl. 89 st. 3); čl. 99 st. 1–2 (no exam) and st. 3 (exam named) show the act does not always ask for
  it; no duty fails (a school can hire such persons only).
- čl. 85 st. 3 general success: 'najmanje 4,50' / 'najmanje 3,50' / 'najmanje 2,5' overlap literally; read as an
  ordered list (highest band reached), as MH-176 (ZDK, primary and secondary) and MH-167 (TK); 'najmanje 2,5' and
  'manja od 2,5' meet at 2,5 without hole. Section 5 group (2).
- čl. 69 st. 2 (teachers' council 'utvrđuje zaključne ocjene'), čl. 70 st. 2 (class council proposes them) vs čl. 81
  st. 2 (the teacher 'utvrđuje … zaključnu ocjenu' publicly): successive steps; one grade can satisfy all.
- čl. 27 / 34 (the school's rulebook on the organisation of entrance and final exams, 12/08) vs čl. 28 / 35 (the
  Ministry's rulebook on content and manner, 12/08) vs čl. 90 st. 5 (the minister: conditions, manner, procedure) and
  čl. 20: cumulative acts at two levels; Ministry/minister one act.
- čl. 84 st. 4 (board sets the cost share of a second repeat) vs st. 5 ('Odluku iz stavka 4.' by the teachers' council
  on a doctor's proposal): st. 5 decides the illness exception, st. 4 the amount. vs 18/03 čl. 17 st. 2 ('besplatno u
  skladu sa zakonom'): defers to law (BIH-0358 rejected).
- A pupil who has repeated twice (čl. 84 st. 2) and fails a third, different grade: cannot repeat, cannot move up (čl. 83
  st. 4, čl. 84 st. 1), and is not among the losses of status of čl. 94 st. 2 ('drugi put isti razred'). Not a gap: čl. 94
  st. 3 leaves 'Postupak i uvjeti isključenja i gubljenja statusa' to the school's acts (a delegated decision is an
  outcome), and čl. 84 st. 7 allows redirection to a simpler programme.
- čl. 107 (12/08: employment of teachers ends 'sukladno Zakonu o radu') vs the act's own grounds (čl. 99 st. 6, čl. 101
  st. 4, čl. 104 st. 4–5, čl. 106 st. 2, 4): special grounds against the general reference; the FBiH Zakon o radu
  yields to other laws (MH-212).
- čl. 99 st. 2 (stručni učitelj: viša sprema) vs st. 3 (12/08: master craftsman for independent practical teaching) and
  čl. 98 st. 2 (stručni učitelji teach practice independently): alternative eligibility routes; cumulative with čl. 96
  st. 3 (exam).
- čl. 99 st. 5 (teacher without ped.-psych. education, one year to acquire it) vs čl. 96 st. 3: express exception.
- čl. 102 (fixed term without competition, three months a year) vs čl. 100 st. 1: express exception ('bez natječaja').
- čl. 63 st. 1 (competition 'tri mjeseca prije isteka mandata') after a dismissal (čl. 66 st. 1): the timing rule speaks
  of the mandate's expiry, not of a dismissal; an acting director covers the gap (čl. 66 st. 2). Not an impossible duty
  (the MH-212 parent dropped the ŽZH analogue E). For directors elected under earlier law (čl. 115 st. 3: mandate 'do
  izbora') no expiry date exists to count from: the board announces without that limit (spent).
- čl. 61 st. 3 (commission at most three months, 12/08) with no rule for a board still not elected: not a gap (the three
  months bound the founder's appointment, čl. 60 st. 6; non-appointment is a failure to act). ŽZH had an express
  'novi nije imenovan' clause; Kanton 10 has none, noted.
- čl. 59 (non-public school: founder appoints the board) vs čl. 60: special rule. čl. 60 st. 6 (founder appoints and
  dismisses) vs st. 5 (councils elect): election then appointment.
- čl. 8 st. 5 (pupils who chose no religious education have ethics) vs 18/03 čl. 9 st. 4 (no disadvantage): an
  alternative subject is not a disadvantage on any reading I can support. čl. 8 st. 2 copies 18/03 čl. 9 st. 2 and has no
  'compulsory until the end' clause: **no twin of BIH-0555/0784/0789**.
- čl. 9 st. 2 admits 'sve druge domaće i strane pravne i fizičke osobe' as founders: **no twin of BIH-0788**.
- No disciplinary transfer in čl. 93 st. 2 and secondary school is not compulsory: **no twin of BIH-0728** (the primary
  law čl. 58 st. 5 has a transfer measure: primary reader).

Against the state framework laws:
- **18/03 čl. 52 st. 1 (the board appoints the director) vs čl. 63 st. 1–2 (12/08: the board appoints with the
  Ministry's expert opinion and the Government's consent; if the Government ('Osnivač') withholds consent, the proposal
  is late, or the director is long prevented, the minister appoints an acting director 'na rok koji ne može biti duži
  od godinu dana', with all the director's powers, st. 3)** (closest miss against 18/03). The consent is procedure; the
  acting appointment is an interim measure (MH-158, MH-212 precedent). BIH-0553 was certified only where the minister
  appoints the director himself. Kanton 10's acting term is long (a year) and the act sets no limit on repeating it after
  a second refusal, so the Government's refusal plus repeated acting appointments could replace the board's choice for
  long periods; that is a practice risk, not a collision of the texts. Same for čl. 66 st. 2 (after dismissal) and čl. 66
  st. 1 second sentence (minister dismisses: 18/03 speaks of appointment only).
- 18/03 čl. 19 st. 1–2 (special institutions only where regular schooling is impossible) vs čl. 42 st. 2 ('Učenici s
  većim teškoćama u razvoju obrazuju se u posebnim organizacijama'): who has 'veće teškoće' is fixed in the Ministry's
  procedure (st. 3), which can apply the framework's test; as MH-176, MH-212 (ŽZH primary čl. 53) decided. Unlike ŽP
  (MH-158) the act has no a contrario sentence that settles it inside the act; the parent may weigh it.
- 18/03 čl. 51 st. 5 'bez naknade' vs čl. 60 st. 8 'dragovoljan i besplatan': copied. 18/03 čl. 51 st. 4 (1991 census,
  'u principu') vs čl. 60 st. 3 (national composition of the community): soft, untestable with seats tied to bodies.
- 18/03 čl. 53 st. 1, st. 3 tač. f vs čl. 72 st. 1–2, st. 4 tač. e and čl. 60 st. 5: the parents' council elects the
  parents' member, as 18/03; 18/03 does not limit the council's membership to parents (čl. 72 st. 2 admits others).
- 18/03 čl. 13 st. 4 vs čl. 79 st. 4: copied, both '15. aprila/travnja tekuće godine'. Read, as the TK and ŽZH
  precedents did, as the current school year; the rule concerns a pupil enrolled 'u naredni razred', i.e. at the start
  of a year, so the deadline can be met (not the BIH-0300 / BIH-0660 shape, where the act lets the transfer happen after
  the deadline).
- 18/03 čl. 12 st. 5 (right to compete for any secondary school) vs čl. 76 st. 2 (17, exceptionally 18) and čl. 17 st. 1,
  čl. 32 st. 1 ('redovito osnovno obrazovanje'), čl. 17 st. 2 and čl. 32 st. 2 (entrance exams): conditions of a
  competition on equal terms (MH-158, MH-167, MH-176, MH-212). 18/03 čl. 26 st. 2 vs čl. 76 st. 6 (private schools set
  their conditions): autonomy within čl. 76 st. 1's equal conditions.
- 18/03 čl. 30 (domestic and foreign founders) = čl. 9 st. 2. 18/03 čl. 31 st. 1–2 vs čl. 14 st. 3–4: consistent.
- 18/03 čl. 41 st. 1 (autonomy in hiring 'u skladu s važećim propisima') vs čl. 62 (competition with the Ministry's
  consent): defers to the regulations.
- 18/03 čl. 17 st. 2 vs čl. 48 (adults pay; čl. 46–49 repealed by 1/17 čl. 41, applied in MH-882): 'u skladu sa zakonom' (MH-176). 18/03 čl. 7 st. 2 vs čl. 7 st. 1: no
  exclusion of the other script.
- 63/08 čl. 8 st. 2 (the competent minister adopts the VET plan) vs čl. 12 st. 3 (the Ministry): one act through the
  minister. 63/08 čl. 8 st. 1, čl. 9 st. 2–3 (school-designed part ≤ 30 %, approved by the minister) vs čl. 13 (common,
  vocational, elective, optional parts; optional part by the school with the Ministry's consent): silence on the school
  part, the consent can hold it to 30 % (MH-212). 63/08 čl. 8 st. 5 (world language with the ministry's approval) vs čl. 7
  st. 1 (languages of the constituent peoples): the MH-212 parent dropped the ŽZH analogue F (the permission depends on
  the cantonal ministry's approval). 63/08 čl. 7 st. 4 (minister's decision on moves between occupations) vs čl. 78 st. 2
  (teachers' council sets the content of difference exams): cumulative. 63/08 čl. 18 (advisory council): silence. 63/08
  čl. 16 st. 2 (labour market among the pools): pools, not seats (BIH-0353). 63/08 čl. 20, 21 st. 2 vs čl. 109 st. 2,
  čl. 48 st. 2: cumulative consents. 63/08 čl. 6 vs čl. 22: 63/08 čl. 6 st. 3 allows shorter programmes.

## 5. Techniques

- **semantic**: every entry read and paired against its neighbours and against both framework laws in full, the
  meeting articles of the Kanton 10 primary law and the ZUP articles listed; results in sections 2 and 4 (candidates A,
  B, C).
- **finite_case**: closed lists read: school types (čl. 15: gymnasiums, vocational, art) against the exam rule (čl. 90
  st. 1–3, čl. 19, 26, 33: consistent; special organisations, čl. 42 st. 3, and adult programmes, čl. 45, delegated to
  the Ministry, not gaps); programmes (čl. 11 st. 1, čl. 45 st. 1) against durations and qualifications (čl. 16 st. 1,
  22 st. 1–2, 31 st. 1, 46 st. 3); pedagogical measures × deciding organ × appeal organ (čl. 93 st. 2–5 with čl. 62
  and čl. 69 st. 2: exclusion to the Ministry, the others to the board); losses of status (čl. 94 st. 1–2); repeats
  by programme (čl. 84 st. 2, 3, 6); board composition (čl. 60 st. 2, 4; čl. 59); director appointment cases (čl. 63
  st. 2: three cases → acting director). Triage reported no finite-case lead. No finite-case candidate beyond A (čl. 90
  st. 4 applies across types, which is what collides with 63/08).
- **threshold_grid**: every count, grade, period, age, percentage and amount read. Triage's five groups (čl. 18/percent,
  čl. 25/percent, čl. 25/period, čl. 64/period, čl. 76/period) are single provisions, none eligible. Groups a discovery
  schedule could take:
  (1) **failing grades at the end of teaching** (not flagged by triage; the shape of `zdk-ss-97`): čl. 83 st. 1
  "Redoviti učenik koji je na kraju nastave ocijenjen iz najviše dva predmeta ocjenom nedovoljan polaže popravni ispit."
  (1–2; 'najviše' inclusive, a pupil with none is not meant) and čl. 83 st. 4 (12/08) "Učenik koji je na kraju nastavne
  godine ocijenjen negativnom ocjenom iz tri ili više predmeta … nema pravo polagati razredni ispit u tekućoj školskoj
  godini u matičnoj kao ni u drugim školama, niti se u narednoj godini može upisati u viši razred." (≥ 3, 'ili više'
  inclusive), with čl. 84 st. 1 "Redoviti učenik stječ pravo upisa u sljedeći razred ako je do roka upisa ocijenjen iz
  svih predmeta prolaznom ocjenom." (0 → next grade, the read point 0). One final grade per subject, so one measure
  (subjects with a failing final grade). Outcomes: make-up exam / no class exam and no higher grade (in effect repeat;
  the act does not say 'ponavlja' here). Expected: contiguous at 2/3, no overlap. 'na kraju nastave' (st. 1) and 'na
  kraju nastavne godine' (st. 4) read as the same moment. The failed make-up exam (second branch of st. 4) is not a count
  (outside, as `zdk-ss-97` st. 2). **Eligible in shape**; note the MH-212 parent found that `run.py` does not read 'iz
  najviše dva nastavna predmeta' (count of subjects, words between count and unit): the same may hold for 'iz najviše
  dva predmeta ocjenom nedovoljan' and 'iz tri ili više predmeta' → then `unsupported`, read by hand: 1–2 and ≥ 3 meet
  without overlap or hole.
  (2) **general success by mean** (not flagged): čl. 85 st. 3 "s ocjenom odličan (5) ako je srednja ocjena najmanje
  4,50; s ocjenom vrlo dobar (4) ako je srednja ocjena najmanje 3,50; s ocjenom dobar (3) ako je srednja ocjena najmanje
  2,5 i s ocjenom dovoljan (2) ako je srednja ocjena manja od 2,5." for a pupil 'koji nema negativnih ocjena' (floor
  2,00). Lower bounds only: literally overlapping; the ordered-list reading (highest band reached) settles it (section
  4). Eligible only if the schedule encodes that reading (as a priority) or as bands [4,50; 5], [3,50; 4,50), [2,5;
  3,50), [2,00; 2,5); on that encoding contiguous. Otherwise not grid-shaped (an ordering, not a threshold).
  (3) **programme duration → qualification**: čl. 22 st. 1 "Strukovna škola izvodi nastavni plan i program u trajanju
  od jedne do četiri godine. Završavanjem strukove škole u najmanje trogodišnjem trajanju učenik stječe srednju stručnu
  spremu." and st. 2 "Završavanjem strukovne škole u trajanju od jedne do dvije godine učenik stječe nižu stručnu
  spremu." (1–2 → NSS, ≥ 3 → SSS, within 1–4); čl. 16 st. 1 and čl. 31 st. 1 ('u najmanje četverogodišnjem trajanju').
  A partition: eligible, expected empty.
  (4) **repeats**: čl. 84 st. 2 "dva puta ponavljati razred", st. 3 "Isti razred može se ponavljati samo jedanput.",
  st. 6 "može ponavljati razred samo jedanput." (NSS programmes), čl. 94 st. 2 "kada i drugi put isti razred ne završi
  sa uspjehom" (loss of status). Count × programme: eligible, expected empty (the third failure of a different grade:
  section 4).
  Not grid-shaped / unsupported: terms in months and years bounding an outcome that is not an amount (čl. 63 st. 2,
  čl. 66 st. 2 'ne može biti duži od godinu dana'; čl. 61 st. 3 'najduže tri mjeseci'; čl. 60 st. 5, čl. 64 st. 2 four
  years; čl. 63 st. 1 'tri mjeseca prije isteka mandata', a date relative to another; the MH-212 parent recorded such
  periods `unsupported`); čl. 83 st. 2 ('najranije 15 dana nakon završetka nastave') and čl. 90 st. 6 ('najranije
  dvadeset i jedan dan od završetka nastave'): different exams, both lower bounds, no clash; single thresholds: čl. 18
  (40 %), čl. 25 st. 1–2 (three to six months or 40 %; two years), čl. 39 st. 1 (35 / 32 weeks), čl. 53 (25 pupils),
  čl. 76 st. 2 (17, exceptionally 18), čl. 82 st. 2 (24 hours), čl. 86 st. 1 (1/3), čl. 89 (half longer), čl. 93 st. 4
  (three days), st. 6 (1 April), čl. 99 st. 3–5 (five years; one year), čl. 101 st. 3 (one year; one year), čl. 102 st. 2
  (three months), čl. 103 st. 1 (40 hours), čl. 104 st. 4, 6 (twice; one year), čl. 106 st. 1 (three years), čl. 112
  st. 1 (500–2 000 KM, one range). No schedule was written or run by this reader.
- **dead_rule**: every condition and internal reference read. Read literally, čl. 99 st. 6 ('uvjet iz stavka 4.' and
  'roka iz stavka 4.': st. 4 has no time limit since 12/08 inserted st. 3) and čl. 101 st. 4 ('roka iz stavka 2.': st. 2
  sets none) could never apply; both are wrong references (section 6), not candidates. čl. 47 ('članka 46. stavka 3.')
  and čl. 115 st. 1, 3 ('članku 61.', 'članku 64.') are renumbering slips with live provisions meant. čl. 88 st. 1,
  čl. 86 st. 1, čl. 89, čl. 90 st. 4: conditions can hold together. `reading_leads.py` flagged čl. 9 st. 2 ('domaće i
  strane'): a list of founders, not a conjunction of conditions.
- **impossible_duty**: every duty with a time limit read: čl. 36 st. 2–3 (start of the school year; 30 September), čl.
  40 st. 3 (calendar 30 days before), čl. 50 st. 2–4 (Ministry's time limit; 60 days), čl. 60 st. 5 / čl. 61 st. 3, čl. 63
  st. 1–2 (three months before; 30 days), čl. 79 st. 4 (15 April, section 4), čl. 83 st. 2, čl. 90 st. 6, čl. 93 st. 4, 6,
  čl. 99 st. 5, čl. 101 st. 3, čl. 104 st. 6, čl. 106 st. 1, čl. 115 st. 1–2, čl. 116. The transitional deadlines (čl.
  115 st. 1–2: six months from entry into force; čl. 116: six months 'nakon njegova donošenja') run from the 12/04 act's
  own dates (31. 12. 2004 and 30. 11. 2004) and are spent, not impossible. **12/08 inserted no provision counted from
  'stupanja na snagu ovog Zakona'** (its inserted texts listed in section 1 hold none; 12/08 čl. 32 is its own final
  article), so the BIH-0556 shape does not occur. Nothing found.
- **definition_defect**: `definitions.py` found 0 definitions and 6 aliases. By hand: 'Kanton' (čl. 1), 'Okvirni zakon'
  (čl. 5 st. 1), 'Dijete' (čl. 5 st. 2, = 18/03 čl. 16 st. 6), 'Ministarstvo' (čl. 7 st. 4), 'Osnivač' (čl. 9 st. 1, =
  Vlada Kantona), 'Standardi', 'Normativi' (čl. 10 st. 1), 'Zavod za školstvo' (čl. 12 st. 3), 'privatna škola s pravom
  javnosti' (čl. 14 st. 1, st. 4: founded under the act / acquires the right by the Ministry's consent and approval: one
  meaning). The alias 'Osnivač' (the Government) is followed by lower-case 'osnivač' for any founder (čl. 10 st. 2
  co-founders, čl. 59, čl. 66 st. 4, čl. 108 st. 2 'osiguravaju osnivači'): the capitalised alias and the ordinary word;
  for public schools both are the Government (čl. 114). A reading question, not two definitions of one term in one
  scope. 'Vlada HBŽ' / 'Vlada Županije' (čl. 63) and 'Vlada Kantona': one body. 'učitelj' (primary term) in čl. 60
  st. 4–5, čl. 97 st. 1: the teachers of čl. 96 st. 2. No defect.
- **gap**: express domain čl. 1: "Ovim Zakonom uređuje se djelatnost srednjeg školstva … a naročito: 1. osnivanje,
  organizacija i financiranje škola, 2. upravne strukture škola i postupci imenovanja nastavnika, stručnih suradnika i
  drugi zaposlenika, 3. status nastavnika … 4. oblici obrazovanja i vrste srednjih škola, 5. status učenika i 6. druga
  pitanja …". Searched: the third failure after two repeats (čl. 94 st. 3 delegation, čl. 84 st. 7); the board after the
  commission's three months (failure to appoint); the appeal body for milder measures (čl. 62, board); the exam for
  special organisations and adults (delegated); a pupil excluded after 1 April (an outcome: no class exam elsewhere);
  the competition timing after a dismissal (acting director, čl. 66 st. 2); general success of a pupil with failing
  grades (čl. 85 st. 3 only for those without; the certificate's content is the Ministry's, čl. 91 st. 5; not status);
  director of a private school (čl. 66 st. 4). None is a gap.
- **temporal_scope**: one version in force: 12/04 with 12/08 applied (12/08 in force 2008-12-16); 7/04 (the High
  Representative's text 'na privremenom temelju') is not in force and not an act here; 12/04 repealed the Zakon o
  srednjem školstvu 3/98 (čl. 117, not in corpus). čl. 118: pupil provisions 'od početka školske 2004.12005. godine', a
  date before the 12/04 act's publication (31. 12. 2004): retroactive on its face, but 7/04 already applied them in that
  year; spent, no defect kind. Spent: čl. 115 st. 1–2 (to 30. 6. 2005), čl. 116 (to 30. 5. 2005); čl. 115 st. 3 (old
  directors until a new election) has no end date. Candidates A–C rest on provisions in force together today (čl. 90 st.
  4 and čl. 93 st. 4–5: 2004 text; čl. 60 st. 4–5: 12/08); against 18/03 (2003), 63/08 (2008) and the ZUP posterior does
  not cross legal orders.
- **joint_compliance**: composition rules read: čl. 60 st. 1, 4 (5 = 2 + 2 + 1), st. 2 (four groups, equal
  representation), st. 3 (national composition of the community, a rule on the whole met by three electing bodies
  separately: the founder's two choices can balance it; soft, as 18/03 čl. 51 st. 4), st. 9 (director, assistant
  director and union leaders excluded); čl. 59 (non-public); čl. 61 st. 2 (three-member commission); čl. 72 st. 2
  (parents' council members); čl. 68 st. 2–4 (councils); with 18/03 čl. 51 st. 3–4 and 63/08 čl. 16 st. 2–3. Within the
  act all can be met together; against 18/03 čl. 51 st. 3 the public board cannot on the plain reading of st. 4
  (candidate B). Triage's joint lead čl. 60 is that article. No tool was run.

## 6. Mechanical, not recorded

`findings/lint.json` has no entry for any `canton-10` act yet (checked); these are for the lint, not findings.
- Renumbering by 12/08 (references kept at 12/04 numbers, as the notes and the norms' conditions say): čl. 47
  'članka 46. stavka 3.' (now čl. 45 st. 3; literally čl. 46 st. 3 is the paragraph 12/08 inserted on one-year
  programmes); čl. 115 st. 1 'članku 61.' (now čl. 60) and st. 3 'članku 64.' (now čl. 63). Note: `corpus/notes/
  canton-10.md` said 'čl. 46 cites …' and 'čl. 114 …' (corrected in MH-882): in current numbering these references stand in čl. 47
  (repealed by 1/17) and čl. 115.
- Paragraph shift by 12/08's insertion of čl. 99 st. 3: čl. 99 st. 6 'uvjet iz stavka 4.' and 'roka iz stavka 4.' (st. 5
  meant; before 12/08 the ped.-psych. paragraph was st. 4).
- čl. 101 st. 4 'roka iz stavka 2.' (st. 3 meant; original slip).
- čl. 112 st. 1 tač. 4 'udžbenici koje je postavilo Ministarstvo' (čl. 37 st. 1 'odobri').
- čl. 60 st. 4–5 and čl. 97 st. 1 'učitelja' / 'Učitelji' (the primary term; the act's teachers are 'nastavnici').
- čl. 60 st. 5 mixed number ('Članovi … iz reda roditelja učenika bira Vijeće roditelja'); 'Vijeće roditelja' (čl. 60
  st. 5) vs 'roditeljsko vijeće' (čl. 72); 'Naputkom Ministarstva'.
- čl. 63 'Vlade HBŽ' / 'Vladi Županije' / 'Osnivač' for the Government the act elsewhere calls 'Vlada Kantona'.
- čl. 61 st. 3 'tri mjeseci' (12/08 as printed); čl. 113 st. 1 'srednja stručna sprema stručne spreme'; čl. 11 st. 2
  (printed twice, the first with 'rada i nastavnik školovanja', meta.json); čl. 15 '- gimazje,'; čl. 22 st. 1 'strukove
  škole'; čl. 50 st. 1 'uvjete ispunjene ovim zakonom'; čl. 84 st. 1 'stječ'; čl. 118 '2004.12005.'; the other slips
  meta.json lists.
- Section heading 'IX.' printed twice (over čl. 110 and over čl. 112).

## 7. Coverage

`python3 scripts/corpus/coverage.py --summary corpus/canton-10/zakon-o-srednjem-skolstvu`: 466 norms; 118/118 articles
with a norm; paragraphs 338: 338 linked / 0 reviewed / 0 unread / 0 ambiguous (100 % read); items 17: 17 / 0 / 0 / 0
(100 % read). Every entry of the act was read in full (118 of 118). Both framework laws were read in full (61 and 25
articles). The Kanton 10 primary law and the FBiH ZUP were read only at the articles listed in section 1. Not read,
because not in `corpus/`: the Kanton 10 Zakon o ustanovama (čl. 9 st. 5), the FBiH Zakon o prekršajima (čl. 112 st. 2
'nadležni Općinski sud za prekršaje': not compared), the Zakon o radu the act names (čl. 50 st. 9, čl. 107; the FBiH
Zakon o radu in corpus was not needed), the repealed 3/98 law (čl. 117), any Kanton 10 law on vocational or adult
education, and the Ministry's and minister's rulebooks and the Naputak (čl. 20, 28, 35, 42 st. 3, 60 st. 5, 81 st. 3, 83
st. 3, 90 st. 5, 101 st. 6, 104 st. 3). None is cited as text. Ambiguous provisions, noted where they matter:
'završavaju se polaganjem' (63/08 čl. 11 st. 2, A); 'dva člana bira osnivač' with the singular 'Član … iz reda
osnivača' and 'lokalne zajednice' (čl. 60 st. 4–5, 18/03 čl. 51 st. 3, B); 'zakonom' in ZUP čl. 227 st. 1 and whether an
exclusion is an administrative matter (C); 'tekuće godine' (čl. 79 st. 4); 'ispisivanjem' in čl. 94 st. 1 with čl. 83 st.
5. Every quote in section 2 and the group quotes of section 5 were copied from `show.py article` / `show.py articles`
output and checked verbatim (whitespace-normalised, pieces joined by ' … ') against `show.py article <dir> "<citation>"`
for the citation given (52 quotes, 0 failures).

## Parent session's decisions (MH-230)

Every proposal reread against `show.py article` output for čl. 60, 83, 84, 90, 93 and the framework and ZUP articles cited.

- **A recorded as BIH-0865** (permission_conflict, entity_vs_state, low), as proposed.
- **B dropped.** Secondary čl. 60 st. 1–6 is word for word the primary law's čl. 84 (only 'nastavnika' for 'učitelja' in
  st. 2). St. 4 says who elects the founder's two members, not from whose ranks; st. 5 speaks of one member 'iz reda
  osnivača'; and the act's own st. 2 lists the local community among the groups. A board of 2 staff, 1 founder's
  representative, 1 local-community member (both chosen by the founder through its competition) and 1 parent meets st. 2,
  st. 4 and framework čl. 51 st. 3 on the MH-489 reading. A conduct honours both, so no duty conflict; consistent with the
  primary reader and with MH-158 on the ŽP text.
- **C recorded as BIH-0866** (duty_conflict, law_vs_law, medium), with the group's open reading of 'zakonom' (ZUP čl. 227
  st. 1) and the Kanton 10 doubt (an 'odluka' counted from a written notice, no ZUP clause) in the explanation.
- **Failing grades**: the parent wrote the schedule `k10-ss-83` (counted unit 'predmet', new in run.py): čl. 83 st. 1 × st.
  4, no overlap (`BihLaw/Discovery/K10Ss83.lean`).
- Mechanical (section 6) left for the lint; the corpus note's 'čl. 46'/'čl. 114' are the 12/04 numbers of what the 12/08
  numbering prints as čl. 47 and čl. 115 (the note says it cites in the 12/04 sense; not changed here).
