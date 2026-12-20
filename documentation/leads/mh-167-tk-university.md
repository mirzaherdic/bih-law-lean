# MH-167: Tuzlanski kanton, Zakon o Univerzitetu u Tuzli: what was compared, proposed, dropped and left

## 1. Read in full

- `corpus/canton-tuzlanski/zakon-o-univerzitetu-u-tuzli/` (UL; 9/08 with 8/10, 7/11, 13/24 applied by hand, MH-701):
  all 49 entries, čl. 1–47 with 35a, 35b; scope and transitional articles first (čl. 1, 2, 42–47). The edit list
  `scripts/corpus/amendments/canton-tuzlanski-zakon-o-univerzitetu-u-tuzli.json` and `meta.json` were read for what each
  amending law wrote and when.
- The TK Zakon o visokom obrazovanju (ZVO; `corpus/canton-tuzlanski/zakon-o-visokom-obrazovanju/`, 21/21 – prečišćeni
  tekst with 22/21, 5/22, 11/22, 16/22, 5/25, 14/25): čl. 1, 2 (definitions), 3, 8, 13–22, 44–75 (statute, organs,
  rector, vice-rectors, senate, units, councils, dean, titles, selection), 93, 97, 100, 144–148 (financing,
  supervision), 153–175 (all transitional and final articles; the ZVO ends at čl. 175, there is no čl. 176–179);
  its edit list for čl. 16, 48, 51, 52, 54, 62, 63, 70, 71, 173.
- The state Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/`,
  59/07, 59/09): all 66 articles.
- Tool leads: `$TMPDIR/mh167/rl-zakon-o-univerzitetu-u-tuzli.txt`, `triage.jsonl` (UL entry), `definitions.txt` (UL: 0
  definitions). Earlier leads: `documentation/leads/mh-701-tk-university.md` (all items below, section 3);
  `mh-166-tk-education.md`, `mh-697-tk-preschool.md`, `mh-697-tk-adult.md`, `mh-697-tk-research.md` have no section on
  the UL (searched for 'Univerzitetu u Tuzli', 'University law').

### What the amending laws changed (the temporal frame for every pair)

| Act | Published (issue date, `scripts/corpus/tk_education.py` DATES; mastheads in meta) | In force | UL provisions written |
|---|---|---|---|
| 9/08 | 26. 9. 2008 | eighth day after publication (čl. 47): 4. 10. 2008 (reckoned) | the base text |
| 8/10 | 18. 6. 2010 | eighth day: 26. 6. 2010 | čl. 18 st. 1 tač. б (relabelled ц–л), čl. 20 (whole), čl. 27 st. 4–5, čl. 28 st. 2 (renumbering st. 3–4), čl. 33 st. 8, čl. 35 st. 3, čl. 35a, 35b |
| 7/11 | 8. 6. 2011 | eighth day: 16. 6. 2011 | čl. 8 (whole) |
| 13/24 | 12. 9. 2024 | day of publication | **only čl. 8**: new st. 1 tač. 16 'arhitektonske djelatnosti;', items 16–27 renumbered 17–28, st. 2 'od 2) do 28)' |

So the only UL words enacted after the ZVO 7/16 are čl. 8 st. 1 tač. 16 and the range in čl. 8 st. 2 (13/24). Every
other UL provision dates from 2008–2011.

## 2. Proposed candidates

### Candidate 1. Composition of the Senate of the University in Tuzla: elected so as to ensure the representation of the University's 'other employees' (Zakon o Univerzitetu u Tuzli čl. 28 st. 1) vs the senate consists of representatives of the academic staff and students (Zakon o visokom obrazovanju čl. 62 st. 1, as replaced by 16/22)

- kind `duty_conflict`, scope `law_vs_law` (two TK laws), severity guess **medium** (the composition of the body that
  takes every academic decision; whether the statute in fact gives non-academic staff seats is not in corpus).
- Norm 1: act "Zakon o Univerzitetu u Tuzli", gazette "Službene novine Tuzlanskog kantona 9/08, 8/10, 7/11, 13/24",
  "čl. 28 st. 1": "Senat je najviše izborno akademsko tijelo koje se bira u skladu sa statutom, na način kojim se
  osigurava zastupljenost svih naučno-nastavnih jedinica Univerziteta i različitih područja nauke i umjetnosti, kao i
  ostalih zaposlenih na Univerzitetu."
- Norm 2: act "Zakon o visokom obrazovanju", gazette "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst,
  22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25", "čl. 62 st. 1": "Senat visokoškolske ustanove je
  najviši akademski organ odgovoran za akademska pitanja u visokoškolskoj ustanovi, koje čine predstavnici akademskog
  osoblja i studenata"
- Cited for the reading: ZVO "čl. 2 st. 1 tač. a" ("Akademsko osoblje su lica koja učestvuju u nastavnom procesu ili
  su angažovana u naučno-nastavnom, umjetničkom ili umjetničko-nastavnom radu na licenciranoj visokoškolskoj ustanovi i
  koja su izabrana u akademska zvanja"); UL "čl. 29 st. 3" ("Broj članova, sastav, način izbora i razrješenja i način
  rada senata utvrđuje se statutom Univerziteta."); UL "čl. 12 st. 4" (tač. n "Studentski centar." among the units);
  ZVO "čl. 173 st. 2" and "čl. 16 st. 2" (priority, below).
- Quotes checked with `show.py article` (substrings, whitespace aside).
- **Addressee and situation.** The University (its senate, which adopts the statute that fixes the senate's
  composition, UL čl. 29 st. 3, ZVO čl. 62 st. 5) when it constitutes the senate. 'Ostali zaposleni na Univerzitetu' are
  read as the employees outside the scientific-teaching units' academic staff: the article lists them after 'svih
  naučno-nastavnih jedinica', and the one non-teaching unit the law names is the Studentski centar (čl. 12 st. 4 tač. n),
  whose staff (accommodation, food, čl. 8 st. 1 tač. 7–10) hold no academic titles. Witness: a senate election under
  the statute in 2025; the University's non-academic employees (Studentski centar, central administration) are not
  'akademsko osoblje' (ZVO čl. 2 st. 1 tač. a: persons elected to academic titles).
- **Why no conduct honours both.** UL čl. 28 st. 1 requires a senate elected so that the other employees are
  represented, i.e. a member representing them; ZVO čl. 62 st. 1 says the senate consists of representatives of the
  academic staff and students. A seat for the non-academic staff's representative breaks the ZVO composition; a senate
  without one breaks UL čl. 28 st. 1.
- **Why no priority rule settles it (conflicts.md, law_vs_law: "the later one is the more general: lex posterior
  generalis against lex prior specialis").** The composition words of ZVO čl. 62 st. 1 were written by **16/22** (čl. 14,
  'replace_article'; issue of 8. 9. 2022); the ZVO edit list shows the paragraph they replaced began "(1) Senat
  visokoškolske ustanove je najviši akademski organ." (its `expect`). Until 16/22 the ZVO named no members of the senate
  besides the 15% students, so UL čl. 28 st. 1 was not 'u suprotnosti' with the ZVO on the day 7/16 entered into force and
  did not cease under ZVO čl. 173 st. 2. Read as written, that clause works once, on one day ("Danom stupanja na snagu
  Zakona o visokom obrazovanju („Službene novine Tuzlanskog kantona“ broj: 7/16), prestaju se primjenjivati odredbe
  Zakona o Univerzitetu u Tuzli … koje su u suprotnosti sa odredbama navedenog zakona"), and names the UL as 9/08, 8/10 i
  7/11. Against 16/22, posterior points to the ZVO, specialis to the UL (the senate of one university against the senate
  of every higher education institution): `unsettled_specialis_posterior`.
- **Doubts (the parent must weigh them before recording).**
  1. *Dynamic reading of čl. 173 st. 2*: 'navedeni zakon' is the ZVO as amended, so a UL provision ceases to apply on the
     day an amendment makes it contrary. Against: the clause fixes its own day and the UL versions it reaches. If taken,
     the pair is settled (express) and the candidate is rejected.
  2. *ZVO čl. 16 st. 2* ("Posebnim zakonom, u skladu sa ovim zakonom, uređuju se pitanja vezana za visokoškolsku
     ustanovu iz stava (1) ovog člana") read as a priority clause (the special law yields to the ZVO). Read here as a
     directive on the content of the special law, not a rule of application between provisions in force (the Assembly
     used a rule of application, čl. 173 st. 2, when it meant one; čl. 167, from 17/21, still asks the Government to
     propose the new special law). If read as `overrides`/`yields`, the pair is settled.
  3. 16/22's own transitional and final provisions (its čl. 22–27) are **not in corpus** (not applied to the text): read
     them in the issue (source URL in the ZVO meta.json) for a clause on the UL before recording; and confirm that the
     replaced čl. 62 st. 1 of 21/21 ended after "najviši akademski organ." (the edit record checks only the start).
  4. *Joint compliance by reading*: if 'predstavnici akademskog osoblja' means members drawn from the academic staff
     (not representing it), an academic staff member elected by the non-academic employees could represent them and
     honour both. Read here as representatives *of* the academic staff (the framework's and the ZVO's own wording for
     the students: 'predstavnici studenata').
  5. The UL calls the senate 'akademsko tijelo' in the same sentence; the 'ostali zaposleni' might be meant as academic
     staff outside the teaching units (researchers of an institute, čl. 36). The law lists no institute among its units
     (čl. 12 st. 4); on that reading there is no collision.
- Dates: UL čl. 28 st. 1 since 4. 10. 2008 (unchanged by 8/10, which only inserted st. 2); ZVO čl. 62 st. 1 wording from
  16/22 (issue 8. 9. 2022; its entry into force is in its unread final article: `Bound.unknown` until read). Encoding:
  UL norm `enacted` 20081004, ZVO norm `enacted` from 16/22's entry into force; no `overrides`/`yields` on the static
  reading.

### Candidate 2. Composition of the Senate of the University in Tuzla: representation of 'other employees' (Zakon o Univerzitetu u Tuzli čl. 28 st. 1) vs the senate consists of representatives of the academic staff and students (state Okvirni zakon o visokom obrazovanju čl. 16 st. 1)

- kind `duty_conflict`, scope `entity_vs_state`, severity guess **medium**.
- Norm 1: as Candidate 1, UL "čl. 28 st. 1" (same quote).
- Norm 2: act "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini", gazette "Službeni glasnik BiH 59/07, 59/09",
  "čl. 16 st. 1": "Odgovornost za akademska pitanja u visokoškolskoj ustanovi ima senat kao najviše akademsko tijelo koje
  čine predstavnici akademskog osoblja i studenata."
- Binding words: framework "čl. 63 st. 1": "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja
  uskladit će se s odredbama ovog zakona u periodu od šest mjeseci nakon njegovog stupanja na snagu."; "čl. 12 st. 3":
  "Statut svake visokoškolske ustanove mora biti usaglašen s ovim zakonom." (čl. 63 st. 2 leaves to cantonal law only
  what the framework does not regulate; the senate's composition it regulates in čl. 16 st. 1, 4, leaving number and
  structure to the statute, st. 5.) This is the binding argument of the certified BIH-0326; whether the State could bind
  cantonal higher-education law is the question MH-149 left open and is stated as the doubt, as there.
- Situation, addressee and collision as in Candidate 1. Different legal orders: no specialis or posterior, no clause
  yielding (`unsettled_of_order_ne`).
- **Relation to Candidate 1 (temporal).** From 4. 10. 2008 the UL rule governed (enacted after the framework's six
  months had run) and the ZVO did not displace it in 2016 (section 4, reason as in Candidate 1). Today it governs unless
  16/22 displaced it inside the cantonal order: if Candidate 1 is rejected as settled for the ZVO (doubts 1–3), the UL rule
  no longer applies and this candidate is a collision only for 4. 10. 2008 – entry into force of 16/22 (a historical
  window: record it as such or not at all); if Candidate 1 stands, both norms govern today. Record the two together or
  neither. Doubts 4 and 5 of Candidate 1 apply here too.

No other candidate is proposed.

## 3. Earlier leads (`mh-701-tk-university.md`), each dispositioned

The central reading first, then the items.

**ZVO čl. 173 st. 2 and čl. 16 st. 2 (conflicts.md: "a later rule that expressly repeals an earlier one" is not a
conflict).** Every UL provision except čl. 8 dates from 2008–2011, before the ZVO 7/16. Where such a provision collides
with a ZVO provision **as it stood on the day 7/16 entered into force**, čl. 173 st. 2 says in terms that it ceased to
apply that day: an express clause naming the act, plus posterior (7/16 later than 9/08, 8/10, 7/11). Specialis points to
the UL, but an express derogation that names the special law and the condition ('u suprotnosti') is exactly what decides
against specialis. Such pairs are **settled, not candidates**. Note that the clause's condition and the collision are the
same reading: a pair collides only if the UL rule is contrary, and then it no longer applies; so no reading makes such a
pair a live conflict.

*Settled proof: feasible, two encodings.* (a) Preferred: an `Exception` on the UL norm sourced to ZVO čl. 173 st. 2 ("not
applied from the entry into force of 7/16 where contrary to the ZVO"), the witness dated after 7/16's entry into force,
and `not_genuine_of_defeated`; the day 7/16 entered into force is not in corpus (the consolidated text 21/21 does not give
it; the gazette number gives the year 2016), so a 2016-or-later witness rests on that year or on an `OpenTerm` for the day
(`temporal.md`: never invent the day). (b) `overrides := fun src => src.act = <UL>` on the ZVO norm, quoting čl. 173 st. 2
(`PrevailsBy .express`, same order and rank). But `Settled` also needs no rule pointing to the UL; with the ZVO norm
scoped to every public higher education institution and the UL norm to the University in Tuzla, `PrevailsBy .specialis`
holds for the UL and `Settled` fails (the framework has no rule that an express derogation beats specialis). (b) works
only with the situation type restricted to the University in Tuzla (both scopes then coincide), as `formalizing.md`
advises for restrictions kept out of `scope`; otherwise reject by prose and file a tooling note. `posterior` cannot be
used without the 7/16 day.

*Caveat on origin.* The ZVO is in corpus only as the 2021 consolidated text with later amendments; 10/16, 5/17, 15/17,
15/19, 9/20 and 17/21 are not in corpus. For the pairs below whose ZVO side is not known to date from 7/16, "settled"
holds if the ZVO wording goes back to 7/16; if a later amending law wrote it, the pair has the shape of Candidate 1 and is
decided with it (dynamic reading or čl. 16 st. 2). Known later ZVO wording: čl. 62 st. 1 composition, čl. 52 st. 4, čl. 71
st. 8 (16/22); čl. 51 tač. p's foreigners exception (14/25); čl. 162 (15/19) and čl. 161 (5/17) show those laws touched the
rector and vice-rector rules too. A later session can settle the origins by reading the 7/16 issue (not in corpus).

**čl. 8 (the only post-7/16 UL text).** 13/24 is later than the ZVO and more special, and čl. 173 st. 2 cannot reach it
(it names 9/08, 8/10 i 7/11): any collision would be settled for the UL by posterior and specialis, unless ZVO čl. 16
st. 2 is a priority clause. But nothing collides: no ZVO article lists or limits the University's registered activities
(the founding act sets them, ZVO čl. 22 st. 2 tač. c; UL čl. 45 is the founding act); UL čl. 8 st. 2 ties items 2–28 to
'funkciji obrazovanja i naučno-nastavne djelatnosti', which fits ZVO čl. 15 st. 5 (property only for higher education and
research) and čl. 64 st. 2 (units for commercialising research, 'inžinjerski biroi'); catering and accommodation
(items 7–10) match ZVO čl. 13 st. 3. The 14/25 amendments of the ZVO (later than 13/24) touch no activity rule. No
candidate.

Items:

1. **Dean's eligibility** (UL čl. 33 st. 2 docent; ZVO čl. 71 st. 4 'u zvanju redovnog ili vanrednog profesora', full
   time, half the norm on the faculty): collision (UL permits a docent, ZVO excludes him); UL 9/08; **settled** by čl. 173
   st. 2 (origin caveat: 16/22 changed only st. 8, 14/25 only st. 3; st. 4's origin unverified). Framework: no dean rule,
   no entity_vs_state pair.
2. **Dean's appointment** (UL čl. 33 st. 1, 8; ZVO čl. 70 st. 3 tač. d, čl. 71 st. 4–7): the rector's prior consent can be
   obtained under both (UL silent); the senate's fallback appointment (čl. 71 st. 7) collides with the council's sole power
   (UL čl. 33 st. 1, čl. 31 st. 2 tač. d) only after a repeated failed competition: **settled** (origin caveat). UL st. 8
   (the council's decision final) concerns a decision the council took; the fallback concerns none: no overlap.
3. **Vice-rectors** (UL čl. 27 st. 1 public competition, senate elects; ZVO čl. 55 st. 1 senate appoints on the rector's
   proposal, manner set by the statute): **no collision**: the rector can propose from the competition's applicants and
   the statute can provide both. Dropped.
4. **Vice-deans** (UL čl. 31 st. 2 tač. d; ZVO čl. 70 st. 3 tač. e, čl. 71 st. 10–13): the dean's proposal fits the
   council's election; the dean's fallback appointment with the board's consent (st. 13) collides with the council's sole
   power only after two failed proposals: **settled** (origin caveat).
5. **Rector's re-election** (UL čl. 20 st. 4, 8/10, 'још један мандат'; ZVO čl. 54 st. 1 'isti može biti ponovo
   biran'): on the reading of the certified BIH-0326 (no number = unlimited permission) the cap is contrary and
   **settled**; on the other reading no collision. No ZVO limit elsewhere (čl. 57 st. 2 and čl. 71 st. 9 limit other
   offices expressly; the authentic interpretation 22/21 concerns the earlier čl. 68 st. 9, per meta probably the dean).
   *Against the framework* (čl. 18 st. 5, same words): the BIH-0326 shape, but on BIH-0326's reading the cap ceased to apply
   when ZVO čl. 54 st. 1 (if from 7/16) did; on the other reading neither collides. Only a historical window remains
   (26. 6. 2010 – 7/16's entry into force, day not in corpus): not proposed; recordable as historical if the parent wants
   it (origin caveat for čl. 54 st. 1).
6. **Rector's election** (UL čl. 20 st. 3, 8/10): the governing board's prior consent to the list is an added step, not a
   contrary rule (ZVO čl. 51 tač. s lets the board do 'druge poslove u skladu sa zakonom, osnivačkim aktom'; UL čl. 45 is
   the founding act; ZVO čl. 54 and framework čl. 18 st. 1 do not exclude it): **no collision**. The majority 'већином
   гласова укупног броја чланова' against ZVO čl. 63 st. 3–4 (quorum more than half, decision by a majority of those
   present 'ukoliko ovim zakonom nije drugačije određeno'): collision when a candidate wins a majority of those present
   but not of all members: **settled** (origin caveat).
7. **Governing board** (UL čl. 15 st. 2, čl. 16 st. 1; ZVO čl. 48 st. 2 one of the senate's four a student, st. 5 the
   economic director barred): UL silent on both, **jointly satisfiable** (five by the Government, three academic staff and
   one student not on the senate by the senate). Framework čl. 15 st. 1 (7–11, at least a third by the founder): 9 and 5/9
   meet it; čl. 15 st. 2 read as BIH-0365 (rejected, specialis): the founder appoints its share. Dropped.
8. **Pension bar wording** (UL čl. 20 st. 7, čl. 27 st. 4, čl. 33 st. 7 'услове за пензију'; ZVO čl. 52 st. 4, čl. 71 st. 8,
   16/22, 'uslove za starosnu penziju propisane Zakonom o PIO'): two prohibitions; complying with the wider (UL) meets
   both; the ZVO's 'može biti izabran' (čl. 52 st. 2) states a necessary condition, not a guarantee (the ZVO itself uses
   'uslove za penziju' in čl. 57 st. 2). For vice-rectors the ZVO has no bar (čl. 55: statute). **No collision.**
9. **čl. 2, čl. 46 (earlier UL), čl. 44 st. 2 (ZVO 8/08, repealed by ZVO čl. 173 st. 1)**: mechanical, outdated
   references; čl. 44 is spent (section 6).
10. **čl. 15 st. 6 'Ministarstvo obrazovanja, nauke, kulture i sporta'** (now 'Ministarstvo obrazovanja i nauke
    Tuzlanskog kantona', ZVO čl. 2 st. 1 tač. s): stale name, mechanical.
11. **čl. 25 st. 1 'na koji je imenovan', st. 2 'nastavno-naučna'**: wording, one body and one office meant; mechanical.
12. **čl. 33 st. 1 (and st. 8) 'vijeće Univerziteta'**: the unit's council (čl. 30 st. 1, čl. 31 st. 2 tač. d); mechanical.
13. **čl. 8 tač. 16/17, the 8/10 restriction 'осим стручне израде планских докумената' dropped by 7/11**: a later
    legislature's choice, not a collision; no provision in the education acts read forbids the University planning
    work. Dropped.

## 4. Considered and dropped

UL against the ZVO (all UL sides 9/08 or 8/10; "settled" = čl. 173 st. 2 with the origin caveat of section 3):
- čl. 20 st. 2 (full professor 'који испуњава услове за то звање на Универзитету') vs ZVO čl. 52 st. 2 (also 'u stalnom
  radnom odnosu na univerzitetu'): UL permits a full professor employed elsewhere; settled. (UL = framework čl. 18 st. 2.)
- čl. 21 (acting rector chosen by the senate 'iz svojih redova', up to six months) vs ZVO čl. 60 st. 6–9, 11 (proposal by
  any academic senator, the acting rector must meet all conditions for rector, the founder decides where impossible):
  overlap on a vacancy after dismissal; settled.
- čl. 25 st. 1 (grounds, 'Pored slučajeva utvrđenih zakonom', absence 'дужем од три мјесеца' not continuous) and st. 2
  (proposal by at least three councils) vs ZVO čl. 60 st. 2–3 (closed lists: 'u neprekidnom periodu dužem od tri
  mjeseca'; proposers the Government, at least half the board, at least a third of the senate): UL permits dismissal and
  proposals the ZVO does not; settled. Board proposers: 'nadpolovična većina' vs 'najmanje jedna polovina' of nine are
  both five.
- čl. 29 tač. b (statute with the board's prior 'mišljenje') vs ZVO čl. 44 st. 2 ('pozitivno mišljenje'): on a permission
  reading of the UL, settled; otherwise both met. (ZVO vs framework čl. 12 st. 2 'mišljenje' is a lead for the ZVO reader,
  not this act.) The Government's consent (UL and ZVO alike) vs framework čl. 12 st. 2, 16 st. 2: an added step, no rule
  forbids it.
- čl. 31 st. 1 (council: all teachers and associates employed at the University who teach in the unit) vs ZVO čl. 70 st.
  1, 4 (full-time teachers, a number of associates; part-time teachers take part as the statute says): settled.
- čl. 38 st. 5 (senate decides tuition, Government's consent) vs ZVO čl. 51 tač. p (board decides, Government's consent;
  since 14/25 the Government decides for foreign citizens): two competences over one decision; for domestic students
  settled (origin caveat); for foreigners the 14/25 rule is later and the scopes cross (all students of one university vs
  foreigners at every public institution), so posterior settles it for the ZVO. Enrolment quotas (čl. 38 st. 5, čl. 29 tač. n)
  = ZVO čl. 63 tač. n, čl. 100 st. 1; the board's guidelines (ZVO čl. 51 tač. o) fit the senate's policy.
- čl. 28 st. 2 (rector ex officio senator, 8/10) vs ZVO čl. 62 st. 1 (16/22): the rector is himself academic staff (a full
  professor); the composition names categories he belongs to. Until 16/22 the ZVO made him the senate's chair (old čl. 52
  st. 4, per the ZVO meta). No collision.
- čl. 28 st. 4 (bodies by five 'naučne grupacije') vs ZVO čl. 2 st. 1 tač. nn (six 'naučne oblasti' 'u smislu primjene
  ovog zakona'): a definition for the ZVO's own uses; it obliges no senate to follow it. No collision.
- čl. 12 st. 3 (units entered in the court register), čl. 13 (limited powers in legal dealings, separate accounts) vs ZVO
  čl. 64 st. 4 and framework čl. 20 st. 2 (no legal personality independent of the institution): the UL grants no legal
  personality (unlike BIH-0566); registration of a unit and the powers of čl. 13 are those framework čl. 20 st. 3 and ZVO
  čl. 68 foresee. No collision.
- čl. 12 st. 6 (board decides by two-thirds of all members, on the senate's proposal, on an elaborate the Government
  adopted) = ZVO čl. 65 st. 3, 5 (no majority set): stricter, compatible. čl. 18 st. 1 tač. a (board adopts the
  systematisation act) vs ZVO čl. 51 tač. m (with the Government's consent): added consent, compatible. čl. 22 (rector needs
  the board's consent for property deals) vs ZVO čl. 15 st. 3, 6 (founder decides or consents on immovables): both consents
  obtainable. čl. 15 st. 5 (public competition for all members) vs ZVO čl. 48 st. 7 (Zakon o ministarskim, vladinim i
  drugim imenovanjima): both met. čl. 16 st. 2 (further bars): stricter, compatible. čl. 17, 19 = ZVO čl. 50, 49.
  čl. 35b (student centre director: board, four years, one more term) = ZVO čl. 51 tač. r. čl. 26 = ZVO čl. 61. čl. 32 tač.
  b vs ZVO čl. 70 st. 3 tač. h: two proposal powers. čl. 38–41 = ZVO čl. 144, 146–148.
- ZVO čl. 159, 161, 162 (transitional organs of the University, 2016–2019): spent; they replaced UL čl. 42–43 for their
  periods.

UL against the framework (beyond Candidate 2 and item 5): čl. 14 = čl. 13; čl. 18 ≈ čl. 14; čl. 23 = čl. 17 st. 3; čl. 24
st. 2 = čl. 17 st. 2; čl. 28 st. 3 = čl. 16 st. 4 (same ambiguous '15% … iz svakog ciklusa'); čl. 29 = čl. 16 st. 2; čl. 38
st. 2 = čl. 19 st. 2; čl. 38 st. 5 (senate sets tuition) vs čl. 19 st. 1 ('Osim ako zakonom nije drugačije propisano'):
saved; čl. 43 = čl. 60 st. 2. Dean and vice-rector terms, acting rector, dismissal: the framework is silent.

Within the UL: čl. 11 st. 2 (Government 'odnosno' senate establish responsibility) – two addressees by subject; čl. 30
(organs of a 'visoka škola' as unit) – none listed in čl. 12 st. 4, but st. 5 allows more units (not dead); čl. 31 st. 2
tač. d vs čl. 35 st. 2 (statute details vice-deans' election) – compatible; čl. 33 st. 6 vs čl. 35b st. 3 – parallel.

## 5. Techniques

- **semantic**: every UL article read against the ZVO organ, senate, unit and transitional articles and the whole
  framework law (sections 3–4). Found: Candidates 1 and 2; the rest settled by čl. 173 st. 2 or compatible.
- **finite_case**: the closed lists are the dismissal grounds (UL čl. 25 st. 1, čl. 34; ZVO čl. 60 st. 2) and proposers
  (UL čl. 25 st. 2; ZVO čl. 60 st. 3): the UL lists are wider, settled; triage lists no finite-case group.
- **threshold_grid**: provisions with numbers: čl. 6 (50 mm, 25 mm), čl. 12 st. 6 (two-thirds of all board members), čl. 15
  st. 2 (9 = 5 + 4), st. 4 and čl. 20 st. 4, čl. 33 st. 3, čl. 35b st. 1 (four years, one more term), čl. 20 st. 3 (majority
  of all senators), čl. 21 (six months), čl. 25 st. 1 and čl. 34 tač. d ('дужем од три мјесеца'), čl. 25 st. 2 (three
  councils; more than half the board), čl. 28 st. 3 (15%), čl. 34 tač. f (two-thirds), čl. 42 (90 days), čl. 44 (30 days,
  nine months). Within the UL no two provisions sort the same cases by the same measure (triage: the only group,
  'čl. 28/percent', one provision, not eligible). Across acts, one pair sorts the same cases by a vote count: UL čl. 20 st. 3
  ('већином гласова укупног броја чланова') vs ZVO čl. 63 st. 3–4 ('više od polovine od ukupnog broja članova' present;
  'većinom glasova od ukupnog broja prisutnih članova'): differing cases are votes v with present/2 < v ≤ total/2; a grid
  would only enumerate a collision already settled by čl. 173 st. 2 (origin caveat), so not run. Board proposers (five of
  nine under both) and the three-month absence (same value; the ZVO adds 'neprekidnom') give no grid difference.
- **dead_rule**: none; no rule's own conditions exclude each other.
- **impossible_duty**: the UL's periods (čl. 42 st. 1 90 days, čl. 44 st. 1 30 days, both from 4. 10. 2008) were written
  by the base law; 8/10, 7/11 and 13/24 inserted no period 'od dana stupanja na snagu ovog zakona' into the UL (their
  alignment periods, 8/10 čl. 9, 7/11 čl. 2, 13/24 čl. 2, stand in the amending laws). čl. 44 st. 2 (align with the ZVO 8/08
  within nine months of its entry into force) is spent (8/08 repealed 2016). The day 8/08 entered into force is not in
  corpus: the nine months end after 4. 10. 2008 unless 8/08 was in force before about 4. 1. 2008, which its issue
  number (the issue before 9/08 of 26. 9. 2008) makes unlikely but which is unverified (8/08 is not in corpus). Not proposed.
- **definition_defect**: the UL defines no term (definitions.txt: 0); it uses the ZVO's terms; nothing to answer for this
  act.
- **gap**: the UL's express domain, čl. 1: "Ovim Zakonom uređuju se pitanja vezana za status javne ustanove Univerzitet u
  Tuzli (u daljem tekstu: Univerzitet)." Everything left open is left to the statute (čl. 12 st. 2, 27 st. 2, 29 st. 3, 33
  st. 4, 35 st. 2, 35b st. 2, 37) or governed by the ZVO; none.
- **temporal_scope**: table in section 1; ZVO čl. 173 st. 2 read as a one-day displacement of contrary UL provisions
  (static) with the dynamic reading as doubt; Candidates 1–2 rest on the composition words being written by 16/22; the
  ZVO's 7/16 day and 16/22's day of entry into force are not in corpus. Only 13/24's čl. 8 text is later than the ZVO.
- **joint_compliance**: board (UL čl. 15 st. 2–3, čl. 16 st. 1; ZVO čl. 48 st. 2, 3, 5; framework čl. 15 st. 1): satisfiable
  together (item 7). Senate (UL čl. 28 st. 1–4; ZVO čl. 62 st. 1, 4; framework čl. 16 st. 1, 4): the 15% student floor,
  proportional groupings and the rector ex officio fit together; the 'ostali zaposleni' seat does not fit the
  academic-staff-and-students composition (Candidates 1–2). Council (UL čl. 31 st. 1; ZVO čl. 70 st. 1): settled. No tool
  was run.

## 6. Mechanical, not recorded

- čl. 2 and čl. 46 cite the earlier UL (13/99 … 10/06); čl. 44 st. 2 cites the ZVO 8/08, repealed by ZVO čl. 173 st. 1.
- čl. 15 st. 6: stale ministry name ('Ministarstvo obrazovanja, nauke, kulture i sporta').
- čl. 25 st. 1 'na koji je imenovan' (the rector is elected, čl. 20); čl. 25 st. 2 'nastavno-naučna' (elsewhere
  'naučno-nastavno'); printing slips kept as printed: 'namanje', 'u dugim slučajevima' (čl. 25), 'Univeziteta' (čl. 16 st.
  1), 'finasijskim' (čl. 38 st. 2).
- čl. 33 st. 1 and st. 8: 'vijeće Univerziteta' for the unit's council.
- čl. 18 st. 1 tač. ф: 'rektora, odnosno direktora' at a university.
- čl. 42 heading names the abolished 'nadzorni odbor'.
- čl. 8 st. 1 tač. 18 without a semicolon (7/11); 13/24 prints '20,' for '20)'.
- ZVO čl. 173 st. 2 cites the UL as '9/08, 8/10 i 7/11' (13/24 is later; not an error of the ZVO).

## 7. Coverage

All 49 UL entries were read in full (čl. 1–47, 35a, 35b), with the edit list and meta.json. ZVO articles listed in
section 1 were read in full; the whole state framework law (66 articles) was read. Not resolvable from the corpus: the day
the ZVO 7/16 entered into force; the text of 7/16 and of 10/16–17/21 (so which ZVO provisions go back to 7/16, the origin
caveat); the full pre-2022 wording of ZVO čl. 62 st. 1 and 16/22's own final articles (čl. 22–27), both needed for
Candidates 1–2; the University's statute.


## Parent session's decisions (MH-167)

Reread against the articles. Recorded: candidate 1 as **BIH-0670** (law_vs_law, low), with the dynamic reading of ZVO
čl. 173 st. 2 and the unseen rest of the pre-16/22 čl. 62 written as doubts; the framework law's čl. 16 is named in its
explanation. Candidate 2 (against the framework law) is not recorded separately: it is live only if BIH-0670 stands
and repeats it. The collisions with 9/08 and 8/10 provisions are taken as settled by čl. 173 st. 2, as proposed here.
