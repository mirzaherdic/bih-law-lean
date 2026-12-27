import BihLaw.Defeasible

/-!
# BIH-3846, blind cross-check (MH-2586)

Independent second formalization, from the claim and the corpus text only. Enforcement runs in one court's area, the leased premises
lie in another's, and a claim for the rent arises in the course and on the occasion of the enforcement. Two articles of one act each give
the exclusive territorial jurisdiction, to different courts. The person bound is the Basic Court of the Brčko District, before which
the claim is brought: it keeps the case or declares itself without jurisdiction and passes it on.
-/

namespace BihLaw.Findings.Bih3846CrossCheck

/-- The Brčko Zakon o parničnom postupku, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 28/18, 6/21"
    article }

/-- The area of a first-instance court. -/
inductive Area where
  | brcko | bijeljina | other (n : Nat)
  deriving DecidableEq

/-- What the dispute is about (čl. 34 st. 1 lists the first four, on immovable property). -/
inductive Subject where
  | ownershipOrRealRight | possession | lease | useOfFlatOrPremises | somethingElse
  deriving DecidableEq

/-- The proceedings in and on the occasion of which the dispute arose (čl. 37). -/
inductive Origin where
  | courtEnforcement | administrativeEnforcement | bankruptcy | none
  deriving DecidableEq

structure Situation where
  /-- the case was begun after the law entered into force (čl. 458) -/
  underThisLaw : Bool
  /-- the claim is before the Basic Court, a civil matter within the jurisdiction of courts (čl. 15, 16) -/
  beforeBasicCourt : Bool
  /-- the answer to the claim has not been filed: until then the court may decline of its own motion (čl. 18 st. 2) -/
  beforeAnswer : Bool
  subject : Subject
  immovable : Bool
  /-- the areas in which the property lies (čl. 34 st. 2: any of them, if several) -/
  propertyAreas : List Area
  origin : Origin
  /-- the dispute arose while those proceedings were running ('u toku') -/
  aroseDuring : Bool
  /-- and because of them ('i povodom') -/
  aroseOnOccasion : Bool
  /-- the area of the enforcing or bankruptcy court, or in which the administrative enforcement is carried out -/
  proceedingsArea : Area
  /-- the dispute is about the enforcement itself, such as whether it is allowed (only for the control `no_collision_if_narrow`) -/
  aboutEnforcementItself : Bool

/-- Common to both: the Basic Court has to settle its territorial jurisdiction (čl. 15 st. 1, čl. 18 st. 2, čl. 190 st. 2). -/
def seised (s : Situation) : Prop := s.underThisLaw = true ∧ s.beforeBasicCourt = true ∧ s.beforeAnswer = true

/-- Čl. 34: 'Za suđenje … u sporu iz zakupnog ili najamnog odnosa na nepokretnosti ili iz ugovora o korištenju stana ili poslovne
prostorije, isključivo je nadležan sud na čijem se području nalazi nepokretnost.' St. 2: with several areas, each of those courts.
The conduct is the area of the court that tries the case: the Basic Court's own if it keeps it, another if it declares itself without
jurisdiction and passes it on (čl. 190 st. 2). 'Može' in čl. 18 st. 2 is read as the power to act without an objection, and čl. 190
st. 2 ('donosi rješenje kojim se oglašava nenadležnim') as the duty to use it. -/
def whereProperty : Norm Situation Area where
  source := law "čl. 34 st. 1, čl. 34 st. 2, čl. 18 st. 2, čl. 190 st. 2"
  scope s := seised s ∧ s.immovable = true ∧ s.subject ≠ .somethingElse
  deontic := .duty fun s c => c ∈ s.propertyAreas

/-- Čl. 37: 'Za suđenje u sporu koji nastane u toku i povodom sudskog ili administrativnog izvršnog postupka, odnosno u toku i povodom
stečajnog postupka, mjesno je isključivo nadležan sud na čijem se području nalazi sud koji sprovodi izvršni, odnosno stečajni postupak,
odnosno sud na čijem se području sprovodi administrativno izvršenje.' It names no subject of the dispute. -/
def whereEnforced : Norm Situation Area where
  source := law "čl. 37, čl. 18 st. 2, čl. 190 st. 2"
  scope s := seised s ∧ s.origin ≠ .none ∧ s.aroseDuring = true ∧ s.aroseOnOccasion = true
  deontic := .duty fun s c => c = s.proceedingsArea

/-- A creditor enforces a money claim against a debtor who lives in Brčko, so before the Basic Court. The debtor lets business premises in
Bijeljina; the rent is seized and transferred to the creditor for collection. The tenant does not pay, and the creditor sues for the
rent before the Basic Court while the enforcement runs. The enforcement law (29/26, čl. 173, 176) knows such a claim ('tužbu radi naplate prenesenog
potraživanja'). -/
def witness : Situation :=
  { underThisLaw := true, beforeBasicCourt := true, beforeAnswer := true, subject := .lease, immovable := true
    propertyAreas := [.bijeljina], origin := .courtEnforcement, aroseDuring := true, aroseOnOccasion := true
    proceedingsArea := .brcko, aboutEnforcementItself := false }

/-- A rent dispute with no enforcement. -/
def ordinaryRent : Situation := { witness with origin := .none, aroseDuring := false, aroseOnOccasion := false }

/-- A dispute about seized movables. -/
def movables : Situation := { witness with subject := .somethingElse, immovable := false, propertyAreas := [] }

/-- The conditions cross, both articles stand in one act, and no clause orders them. -/
theorem unsettled : ¬ Settled whereProperty whereEnforced ∧ ¬ Settled whereEnforced whereProperty :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ordinaryRent) (by simp [whereProperty, seised, ordinaryRent, witness])
      (by simp [whereEnforced, ordinaryRent, witness]))
    (not_moreSpecific_of (t := movables) (by simp [whereEnforced, seised, movables, witness])
      (by simp [whereProperty, movables, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Wherever the proceedings run outside every area in which the property lies, no court satisfies both. -/
theorem clash_of_areas (s : Situation) (h : s.proceedingsArea ∉ s.propertyAreas) :
    Deontic.Clash whereProperty.deontic whereEnforced.deontic s := by
  intro c ⟨h1, h2⟩
  have h2' : c = s.proceedingsArea := h2
  exact h (h2' ▸ h1)

/-- The rent claim of the witness is a dispute from a lease of immovable property, so only the court in Bijeljina may try it; it arose in
the course and on the occasion of the enforcement in Brčko, so only the court there may. -/
theorem conflict : GenuineConflict whereProperty whereEnforced :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [whereProperty, seised, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [whereEnforced, seised, witness]),
    clash_of_areas witness (by decide)⟩, unsettled⟩

/-- Control: where the proceedings run in an area in which the property lies, its court meets both. -/
theorem no_clash_if_same_area (s : Situation) (h : s.proceedingsArea ∈ s.propertyAreas) :
    ¬ Deontic.Clash whereProperty.deontic whereEnforced.deontic s :=
  fun hc => hc s.proceedingsArea ⟨h, rfl⟩

/-- The other reading of čl. 37: only disputes about the enforcement itself. -/
def whereEnforcedNarrow : Norm Situation Area :=
  { whereEnforced with scope := fun s => whereEnforced.scope s ∧ s.aboutEnforcementItself = true }

/-- Control: on that reading the witness falls under čl. 34 alone. The words 'u toku i povodom' have no such limit. -/
theorem no_collision_if_narrow : ¬ Collide whereProperty whereEnforcedNarrow witness := by
  intro h
  have := h.2.1.1.2
  simp [witness] at this

/-- And even then a third person's suit over a right on the property, against enforcement led elsewhere, stands under both. -/
theorem narrow_still_conflicts : ∃ s, Collide whereProperty whereEnforcedNarrow s :=
  ⟨{ witness with subject := .ownershipOrRealRight, aboutEnforcementItself := true },
    Norm.applies_of_no_exceptions rfl (by simp [whereProperty, seised, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [whereEnforcedNarrow, whereEnforced, seised, witness]),
    clash_of_areas _ (by decide)⟩

end BihLaw.Findings.Bih3846CrossCheck
