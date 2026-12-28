import BihLaw.Defeasible

/-!
# BIH-3175: the nationality of a person who reports discrimination is recorded for each case (state Pravilnik 51/23 čl. 7 tač. 2) vs processing data that reveal ethnic origin is forbidden (state Zakon o zaštiti ličnih podataka čl. 11 st. 1)

Formalized in MH-2696. The result rests on two open terms and on the readings named below.

**The rulebook** (Službeni glasnik BiH 51/23). Čl. 4 st. 1: the competent institutions 'dužni su voditi redovnu evidenciju svih slučajeva prijavljene diskriminacije'. Čl. 7: the record they keep 'sadrže podatke o: … 2) Podnosiocu
tužbe/žalbe/podneska: … f) Nacionalnost.' Čl. 2 tač. b: form 1 is 'obrazac koji se popunjava uz svaki predmet diskriminacije koji se vodi u nadležnoj instituciji'; it has the field 'Nacionalnost: | o ___'. No condition on the ground
of the complaint or on consent. Čl. 10 frees institutions with a database from the forms, not from čl. 7.

**The data law** (Službeni glasnik BiH 12/25). Čl. 11 st. 1: 'Obrada ličnih podataka koji otkrivaju rasno ili etničko porijeklo … je zabranjena.' Čl. 4 tač. a, b: a datum on a person who can be identified, also indirectly; tač. c:
processing includes 'prikupljanje, evidentiranje'. Čl. 5 st. 1: on paper too, if part of a filing system. St. 3: Part Two does not apply to a competent body's processing for the prevention and prosecution of crime.

**Is there a law of čl. 11 st. 2 tač. g or j?** Both ask for more than any law: one 'koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava … i osiguravaju primjerene i posebne mjere za zaštitu osnovnih prava i interesa
nosioca podataka'. The Zakon o zabrani diskriminacije (59/09, 66/16) čl. 8 st. 1 and 4 order the records, and st. 6 has the Ministry adopt a rulebook 'kojim se definira sadržaj i izgled upitnika'. It is a law, so the condition
'na osnovu zakona' is not simply missing; but čl. 8 names no nationality, no special category and no safeguard. Whether that is enough (perhaps with the safeguards of čl. 56 of the data law) is a judgment: an `OpenTerm` for each point.
The theorem supposes the answer is no for the witness.

**Čl. 6 of the rulebook**: 'U slučaju potrebe, u izradi godišnjeg izvještaja … i posebnih izvještaja …, prikupljanje ličnih podataka vrši se u skladu sa Zakonom o zaštiti ličnih podataka ("Službeni glasnik BiH", broj 49/06)'. Read as
written, it covers collection 'u slučaju potrebe' for the Ministry's reports, not the record of čl. 7. Read widely (čl. 3: the data collected under the rulebook serve these reports) it leaves the field empty where the data law
forbids it: `no_collision_if_article_6_covers_records`.

**'Nacionalnost'** is read as belonging to a people. The state civil service law čl. 62a lists 'državljanstvu, spolu, nacionalnosti' side by side, so there the word is not citizenship. The law on asylum čl. 2 tač. ff says that it
'može obuhvatiti i državljanstvo', for its own purposes. Other reading: `no_collision_if_citizenship`.

**Dates.** The rulebook: 60 days from 21. 7. 2023 (čl. 17). The data law: in force on 8. 3. 2025, applied after 210 days (čl. 120), from 5. 10. 2025. Čl. 116 st. 2 gives controllers who 'su započeli obrade' two years from its entry into force: an exception.

**Priority.** A bylaw against a later law of the same legal order: the law is superior, which does not settle the pair.
-/

namespace BihLaw.Findings.Bih3175

open BihLaw

/-- A case of reported discrimination that an institution enters in its record. -/
structure Case where
  /-- the day of the entry, YYYYMMDD -/
  day : Nat
  /-- the institution began this processing before the data law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- the body has a duty under rulebook čl. 4 st. 1 to keep the record, and discrimination was reported to it -/
  reported : Bool
  /-- the submitter is a natural person whose nationality the institution knows from the file -/
  nationalityKnown : Bool
  /-- the institution can tell, also indirectly, whose sheet it is (data law čl. 4 tač. a, b) -/
  identifiable : Bool
  /-- the record is a filing system or part of one (data law čl. 5 st. 1) -/
  inFilingSystem : Bool
  /-- processing by a competent body to prevent or prosecute crime (data law čl. 5 st. 3) -/
  crimePurpose : Bool
  /-- explicit consent to this processing (čl. 11 st. 2 tač. a) -/
  consents : Bool
  /-- necessary for duties or rights in labour or social law, as a law or collective agreement lays down (tač. b) -/
  labourOrSocialLaw : Bool
  /-- necessary for vital interests of a person who cannot consent (tač. c) -/
  vitalInterest : Bool
  /-- a non-profit organisation processes data on its own members (tač. d) -/
  ownMembers : Bool
  /-- the submitter has manifestly made the datum public (tač. e) -/
  madePublic : Bool
  /-- necessary for a legal claim, or a court acts as a court (tač. f) -/
  claimOrCourt : Bool
  /-- necessary for medicine or public health (tač. h, i) -/
  health : Bool
  deriving Repr

/-- Whether the entry on the case states the submitter's nationality. -/
abbrev Records := Bool

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o načinu prikupljanja podataka o predmetima diskriminacije u Bosni i Hercegovini", gazette := "Službeni glasnik BiH 51/23", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- `Holds`: recording the nationality in this case is necessary for a significant public interest, and čl. 8 of the Zakon o zabrani diskriminacije is a law of the quality tač. g asks for. -/
def publicInterestLaw : OpenTerm Case :=
  { term := "neophodna za potrebe značajnog javnog interesa, na osnovu zakona koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava na zaštitu ličnih podataka i osiguravaju primjerene i posebne mjere"
    source := dataLaw "čl. 11 st. 2 tač. g"
    decidedBy := "the Agency for personal data protection, under court review"
    why := "necessity, proportion and the sufficiency of safeguards are weighed case by case; čl. 8 of the Zakon o zabrani diskriminacije orders the records and leaves their content to a rulebook" }

/-- `Holds`: the same for the statistical purpose of tač. j. -/
def statisticsLaw : OpenTerm Case :=
  { term := "neophodna za … statističke potrebe u skladu s članom 56. stav (1) ovog zakona, a na osnovu posebnog zakona, koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava na zaštitu podataka i osiguravaju primjerene i posebne mjere"
    source := dataLaw "čl. 11 st. 2 tač. j"
    decidedBy := "the Agency for personal data protection, under court review"
    why := "as for tač. g; čl. 56 st. 3 adds that statistics do without identification where they can" }

/-- Rulebook čl. 7 tač. 2 f with čl. 4 st. 1, čl. 2 tač. b and form 1 (quoted above). Conditions: a reported case at an institution that keeps the record; a submitter who is a natural person and whose nationality is known (a duty to
record reaches the data there are). -/
def record : Norm Case Records :=
  { source := rulebook "čl. 7 tač. 2; čl. 2 tač. b; Obrazac 1"
    enacted := 20230919
    scope := fun s => s.reported = true ∧ s.nationalityKnown = true
    deontic := .duty fun _ c => c = true }

/-- Data law čl. 116 st. 2 (quoted above). -/
def alignment : Exception Case :=
  { source := dataLaw "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.day < 20270308 }

/-- The exceptions of čl. 11 st. 2, tač. a to j, and čl. 116 st. 2. -/
def exceptions : List (Exception Case) :=
  [ alignment,
    { source := dataLaw "čl. 11 st. 2 tač. a", holds := fun s => s.consents = true },
    { source := dataLaw "čl. 11 st. 2 tač. b", holds := fun s => s.labourOrSocialLaw = true },
    { source := dataLaw "čl. 11 st. 2 tač. c", holds := fun s => s.vitalInterest = true },
    { source := dataLaw "čl. 11 st. 2 tač. d", holds := fun s => s.ownMembers = true },
    { source := dataLaw "čl. 11 st. 2 tač. e", holds := fun s => s.madePublic = true },
    { source := dataLaw "čl. 11 st. 2 tač. f", holds := fun s => s.claimOrCourt = true },
    { source := dataLaw "čl. 11 st. 2 tač. g", holds := publicInterestLaw.Holds },
    { source := dataLaw "čl. 11 st. 2 tač. h, i", holds := fun s => s.health = true },
    { source := dataLaw "čl. 11 st. 2 tač. j", holds := statisticsLaw.Holds } ]

/-- Data law čl. 11 st. 1 (quoted above). Conditions: the law applies on that day, to a personal datum in a filing system, outside čl. 5 st. 3. `ethnic`: whether 'nacionalnost' reveals ethnic origin; only then does the ban reach the entry. -/
def ban (ethnic : Prop) : Norm Case Records :=
  { source := dataLaw "čl. 11 st. 1"
    enacted := 20250308
    scope := fun s => 20251005 ≤ s.day ∧ s.identifiable = true ∧ s.inFilingSystem = true ∧ s.crimePurpose = false
    exceptions := exceptions
    deontic := .duty fun _ c => ethnic → c = false }

/-- An institution that starts its record in June 2026 with a complaint about age. -/
def witness : Case :=
  { day := 20260601, begunBefore := false, reported := true, nationalityKnown := true, identifiable := true, inFilingSystem := true, crimePurpose := false, consents := false, labourOrSocialLaw := false, vitalInterest := false
    ownMembers := false, madePublic := false, claimOrCourt := false, health := false }

theorem unsettled (e : Prop) : ¬ Settled record (ban e) ∧ ¬ Settled (ban e) record :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- Wherever both norms apply, on the reading taken, no entry honours both. -/
theorem genuine_of_applies (s : Case) (hr : record.scope s) (hb : (ban True).applies s) : GenuineConflictAt record (ban True) s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hr, hb, fun _ h => Bool.noConfusion (h.1.symm.trans (h.2 trivial))⟩, unsettled True⟩

theorem ban_applies (hg : ¬ publicInterestLaw.Holds witness) (hj : ¬ statisticsLaw.Holds witness) : (ban True).applies witness := by
  refine ⟨⟨by decide, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [ban, exceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact fun h => Bool.noConfusion h.1
  all_goals first
    | exact hg
    | exact hj
    | exact fun h => Bool.noConfusion h

/-- The witness in words: a municipal service that never had a case before receives, in June 2026, a complaint that it refused a person a place in a course because of their age. The complaint mentions the people the person belongs to.
They do not agree that this is recorded. The service opens its record of discrimination cases; the sheet has the number of the case, so the service knows whose it is. The rulebook wants the nationality entered; the data law forbids
it, if čl. 8 of the Zakon o zabrani diskriminacije is not a law of the quality tač. g and j ask for. -/
theorem conflict (hg : ¬ publicInterestLaw.Holds witness) (hj : ¬ statisticsLaw.Holds witness) : GenuineConflict record (ban True) :=
  ⟨witness, genuine_of_applies witness ⟨rfl, rfl⟩ (ban_applies hg hj)⟩

/-- The data law is the higher norm: it is the one to apply, which does not cure the rulebook. -/
theorem law_superior (e : Prop) : PrevailsBy .superior (ban e) record :=
  ⟨Or.inl ⟨rfl, Nat.lt_succ_self 0⟩, fun h => h⟩

/-! ## Controls -/

/-- If čl. 8 of the Zakon o zabrani diskriminacije is such a law, for the public interest or for statistics, nothing collides. -/
theorem no_collision_if_law_suffices (e : Prop) (s : Case) (h : publicInterestLaw.Holds s ∨ statisticsLaw.Holds s) : ¬ Collide record (ban e) s := by
  refine not_collide_of_defeated_right ?_
  rcases h with h | h
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. g", holds := publicInterestLaw.Holds }, by simp [ban, exceptions], h⟩
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. j", holds := statisticsLaw.Holds }, by simp [ban, exceptions], h⟩

/-- With the submitter's explicit consent nothing collides. -/
theorem no_collision_if_consent (e : Prop) (s : Case) (h : s.consents = true) : ¬ Collide record (ban e) s :=
  not_collide_of_defeated_right ⟨{ source := dataLaw "čl. 11 st. 2 tač. a", holds := fun s => s.consents = true }, by simp [ban, exceptions], h⟩

/-- An institution that kept such records before October 2025 has until 8. 3. 2027. -/
theorem no_collision_while_aligning (e : Prop) (s : Case) (h : alignment.holds s) : ¬ Collide record (ban e) s :=
  not_collide_of_defeated_right ⟨alignment, by simp [ban, exceptions], h⟩

/-- If the sheet cannot be linked to a person, it holds no personal datum and nothing collides. -/
theorem no_collision_if_not_identifiable (e : Prop) (s : Case) (h : s.identifiable = false) : ¬ Collide record (ban e) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

/-- If 'nacionalnost' means citizenship, it reveals no ethnic origin and nothing collides. -/
theorem no_collision_if_citizenship (s : Case) : ¬ Collide record (ban False) s :=
  fun hc => hc.2.2 true ⟨rfl, fun h => h.elim⟩

/-- The wide reading of rulebook čl. 6: the record too is kept in accordance with the data law, so the field stays empty where that law forbids the entry. -/
def recordWithinDataLaw : Norm Case Records :=
  { record with exceptions := [{ source := rulebook "čl. 6", holds := (ban True).applies }] }

/-- On that reading nothing collides. -/
theorem no_collision_if_article_6_covers_records (s : Case) : ¬ Collide recordWithinDataLaw (ban True) s :=
  fun hc => hc.1.2 _ (List.mem_cons_self ..) hc.2.1

end BihLaw.Findings.Bih3175
