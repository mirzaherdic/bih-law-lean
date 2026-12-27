import BihLaw.Defeasible

/-!
# BIH-3336, blind cross-check (MH-2495)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o mirnom okupljanju (Kanton 10, 5/24) čl. 16 st. 5: 'Protiv rješenja iz stavka 4. ovog članka može se pokrenuti upravni spor pred nadležnim općinskim
  sudom.' St. 4 is the minister's decision on the organiser's appeal (st. 1, 2) against the decision of the police that bans the assembly (čl. 15 st. 1).
* FBiH Zakon o upravnim sporovima (9/05) čl. 5: 'Upravne sporove rješava kantonalni sud i to prema sjedištu prvostepenog organa odnosno njegove organizacione jedinice.'
  Čl. 4: 'organ' covers 'organi uprave i upravne ustanove Federacije i kantona', mayors, municipal services and institutions with public powers. Čl. 8: a dispute is led only
  against an 'upravni akt', by which such an organ decides 'o izvjesnom pravu ili obavezi pojedinca ili pravnog lica u nekoj upravnoj stvari'. Čl. 9: against an act of the
  second instance, or of the first where a law allows no appeal. Čl. 11 st. 1: no dispute where judicial protection is secured outside it, where a law expressly
  excludes it, or where parliaments and presidents decide directly under the constitution; st. 2 brings the last two back where the organ exceeded its competence.
* FBiH Zakon o sudovima (38/05 to 85/21) čl. 28 tač. 1 podtač. d: the cantonal court is competent 'da odlučuje u svim upravnim sporovima'. Čl. 80 st. 2: 'U slučaju da je
  ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj Zakon.'

Readings.
* 'Može' leaves the organiser free to sue or not. It leaves no choice of court: the paragraph names one. So, once a dispute is brought, each law names the
  court that decides it. `conflict_if_permission` is the reading on which čl. 16 st. 5 only allows the organiser to go to the municipal court.
* The minister's decision is an administrative act: a cantonal organ of administration decides whether one organiser may hold one assembly (čl. 3 st. 1, 15, 18 st. 1).
* Čl. 11 st. 1, first item, does not take the case out: čl. 16 st. 5 itself calls the proceeding 'upravni spor'. If one read it as protection outside the administrative
  dispute, čl. 5 would not apply (`no_collision_if_outside_dispute`); then the law's own words would be set aside.
* Čl. 27 tač. 5 podtač. h of the law on courts gives a municipal court 'druge poslove određene zakonom'. Čl. 28 says 'u svim upravnim sporovima', with no words such as 'ako
  zakonom nije određena nadležnost drugog suda', which stand in podtač. a of the same item. An inference; the other reading is `no_collision_if_other_tasks`.

Priority: the acts belong to two legal orders, so neither specialis, posterior nor the clause of čl. 80 st. 2 settles the pair. The clause names the norm to apply
(the federal one). The law on administrative disputes gives way to no other law on the court.
-/

namespace BihLaw.Findings.Bih3336CrossCheck

open BihLaw

/-- Who made the decision (law on administrative disputes čl. 4). -/
inductive Organ where
  | federalAdministration
  | cantonalAdministration
  | localAdministration
  | institutionWithPublicPowers
  /-- anyone else -/
  | other
  deriving DecidableEq

/-- A dispute brought against a decision. -/
structure Dispute where
  organ : Organ
  /-- it decides on a right or duty of a person in an administrative matter (čl. 8 st. 2) -/
  decidesRightInAdministrativeMatter : Bool
  /-- made on an appeal (čl. 9 st. 1) -/
  secondInstance : Bool
  /-- a law allows an appeal against it (čl. 9 st. 2) -/
  appealAllowed : Bool
  /-- čl. 11 st. 1, first item -/
  protectionOutsideDispute : Bool
  /-- čl. 11 st. 1, second item -/
  excludedByLaw : Bool
  /-- čl. 11 st. 1, third item -/
  directlyUnderConstitution : Bool
  /-- čl. 11 st. 2 -/
  competenceExceeded : Bool
  /-- the decision is that of the minister of Kanton 10 (assembly law čl. 16 st. 2, 4) -/
  byMinisterOfKanton10 : Bool
  /-- on an appeal against the ban of a peaceful assembly (čl. 15 st. 1, 16 st. 1) -/
  onBanOfAssembly : Bool

/-- The court that decides the dispute. -/
inductive Court where
  /-- a municipal court, `competent` by territory or not -/
  | municipal (competent : Bool)
  /-- a cantonal court, at the seat of the first-instance organ or not -/
  | cantonal (atSeatOfFirstInstance : Bool)
  | supreme
  deriving DecidableEq

def assemblySource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o mirnom okupljanju"
    gazette := "Narodne novine Hercegbosanske županije 5/24", article := "čl. 16 st. 5" }

def disputesSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnim sporovima"
    gazette := "Službene novine Federacije BiH 9/05", article }

def courtsSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article }

/-- Assembly law čl. 16 st. 5: 'Protiv rješenja iz stavka 4. ovog članka može se pokrenuti upravni spor pred nadležnim općinskim sudom.' In force since 17. 7. 2024. -/
def municipalCourt : Norm Dispute Court :=
  { source := assemblySource
    enacted := 20240717
    scope := fun s => s.byMinisterOfKanton10 = true ∧ s.onBanOfAssembly = true
    deontic := .duty fun _ c => c = .municipal true }

/-- An administrative dispute may be led against the decision (čl. 4, 8, 9). -/
def IsAdministrativeDispute (s : Dispute) : Prop :=
  s.organ ≠ .other ∧ s.decidesRightInAdministrativeMatter = true ∧
    (s.secondInstance = true ∨ s.appealAllowed = false)

/-- Čl. 11: cases in which no administrative dispute may be led. -/
def noDispute : Exception Dispute :=
  { source := disputesSource "čl. 11"
    holds := fun s => s.protectionOutsideDispute = true ∨
      ((s.excludedByLaw = true ∨ s.directlyUnderConstitution = true) ∧ s.competenceExceeded = false) }

/-- Law on administrative disputes čl. 5: 'Upravne sporove rješava kantonalni sud i to prema sjedištu prvostepenog organa odnosno njegove organizacione jedinice.' In force
since 24. 2. 2005. -/
def cantonalCourt : Norm Dispute Court :=
  { source := disputesSource "čl. 5 st. 1"
    enacted := 20050224
    scope := IsAdministrativeDispute
    exceptions := [noDispute]
    deontic := .duty fun _ c => c = .cantonal true }

/-- Law on courts čl. 28 tač. 1 podtač. d: 'da odlučuje u svim upravnim sporovima'. It names the kind of court, not the seat. What an administrative dispute is, the law
on those disputes says. Čl. 80 st. 2 is its clause against other laws in the Federation. In force since 12. 7. 2005. -/
def allDisputesCantonal : Norm Dispute Court :=
  { source := courtsSource "čl. 28 tač. 1 podtač. d; čl. 80 st. 2"
    enacted := 20050712
    scope := IsAdministrativeDispute
    exceptions := [noDispute]
    overrides := fun src => src.rank = .law
    deontic := .duty fun _ c => ∃ seat, c = .cantonal seat }

/-- The police of Kanton 10 banned a protest, the minister refused the organiser's appeal, and the organiser brings an administrative dispute. -/
def witness : Dispute :=
  { organ := .cantonalAdministration, decidesRightInAdministrativeMatter := true
    secondInstance := true, appealAllowed := false
    protectionOutsideDispute := false, excludedByLaw := false
    directlyUnderConstitution := false, competenceExceeded := false
    byMinisterOfKanton10 := true, onBanOfAssembly := true }

theorem witness_municipal : municipalCourt.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem witness_not_excepted : ¬ noDispute.holds witness := by
  simp [noDispute, witness]

theorem witness_dispute : IsAdministrativeDispute witness :=
  ⟨by decide, rfl, Or.inl rfl⟩

theorem witness_cantonal : cantonalCourt.applies witness :=
  ⟨witness_dispute, by
    intro e he
    cases List.mem_singleton.mp he
    exact witness_not_excepted⟩

theorem witness_all : allDisputesCantonal.applies witness :=
  ⟨witness_dispute, by
    intro e he
    cases List.mem_singleton.mp he
    exact witness_not_excepted⟩

/-- Witness: the minister of Kanton 10 has refused the organiser's appeal against the ban of a protest, and the organiser sues. The decision is one of čl. 16 st. 4, so
the assembly law sends the dispute to the municipal court. It is also a second-instance act of a cantonal organ on the organiser's right in an administrative matter, and
nothing in čl. 11 excludes it, so the cantonal court decides it. No court is both. -/
theorem conflict : GenuineConflict municipalCourt cantonalCourt := by
  refine ⟨witness, ⟨witness_municipal, witness_cantonal, ?_⟩, ?_⟩
  · intro c ⟨h, h'⟩
    have h : c = .municipal true := h
    have h' : c = .cantonal true := h'
    rw [h] at h'
    cases h'
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The same witness against the law on courts, whose priority clause does not reconcile two legal orders. -/
theorem conflict_with_law_on_courts : GenuineConflict municipalCourt allDisputesCantonal := by
  refine ⟨witness, ⟨witness_municipal, witness_all, ?_⟩, ?_⟩
  · intro c ⟨h, h'⟩
    have h : c = .municipal true := h
    obtain ⟨seat, h'⟩ : ∃ seat, c = .cantonal seat := h'
    rw [h] at h'
    cases h'
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Not only the witness: every dispute both laws govern collides. -/
theorem collides_wherever_both_apply (s : Dispute) (ha : municipalCourt.applies s) (hb : cantonalCourt.applies s) :
    Collide municipalCourt cantonalCourt s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨h, h'⟩
  have h : c = .municipal true := h
  have h' : c = .cantonal true := h'
  rw [h] at h'
  cases h'

/-- Čl. 16 st. 5 read only as leave to go to the municipal court. -/
def municipalCourtAllowed : Norm Dispute Court :=
  { municipalCourt with deontic := .permission fun _ c => c = .municipal true }

/-- Control: on that reading too the laws collide, one allowing the court the other excludes. -/
theorem conflict_if_permission : GenuineConflict municipalCourtAllowed cantonalCourt := by
  refine ⟨witness, ⟨witness_municipal, witness_cantonal, .municipal true, rfl, ?_⟩, ?_⟩
  · intro h
    have h : Court.municipal true = .cantonal true := h
    cases h
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control, reading not taken: were the proceeding of čl. 16 st. 5 judicial protection outside the administrative dispute (čl. 11 st. 1, first item), nothing would
collide. -/
theorem no_collision_if_outside_dispute (s : Dispute) (h : s.protectionOutsideDispute = true) :
    ¬ Collide municipalCourt cantonalCourt s :=
  not_collide_of_defeated_right ⟨noDispute, List.mem_singleton.mpr rfl, Or.inl h⟩

/-- The reading not taken of čl. 27 tač. 5 podtač. h of the law on courts ('druge poslove određene zakonom'): a cantonal law may give the municipal court a dispute. -/
def otherTasks : Exception Dispute :=
  { source := courtsSource "čl. 27 tač. 5 podtač. h"
    holds := fun s => s.byMinisterOfKanton10 = true ∧ s.onBanOfAssembly = true }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_other_tasks (s : Dispute) :
    ¬ Collide municipalCourt { cantonalCourt with exceptions := [noDispute, otherTasks] } s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 otherTasks (List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl)) ha.1

end BihLaw.Findings.Bih3336CrossCheck
