import BihLaw.Defeasible

/-!
# BIH-2428, second formalization (MH-2271)

Written from the claim and the articles alone. The police officers law gives a payment 'u slučaju teže bolesti policijskog
službenika ili člana uže obitelji' (čl. 101 st. 1 tač. e); the Government's bylaw sets its criteria, conditions and amount
(čl. 102). The decree gives one average net salary, if the budget provides the money and the Government consents (čl. 12 st. 1);
the collective agreement two, without these conditions (čl. 46 st. 3 for the officer, st. 4 for the family).

All situations lie after 28. 12. 2025, when the law entered into force, and within the 36 months of the agreement (čl. 74), and
are illnesses on the list of decree čl. 12 st. 2. The agreement does not define 'teška bolest'; that it covers a heart attack,
which the list names, needs no body's determination. Illnesses off the list and 'teška invalidnost' are left out of the
situation type, so neither norm looks narrower for them.
-/

namespace BihLaw.Findings.Bih2428CrossCheck

/-- Who fell ill. A child is one within the ages both acts name (decree čl. 14 tač. b, agreement čl. 47). Siblings and
grandchildren without parents are in both definitions too and add nothing. -/
inductive Patient where
  | officer
  | spouse
  | child
  | parent
  deriving Repr, DecidableEq

/-- Someone contracts an illness that decree čl. 12 st. 2 lists. -/
structure Situation where
  /-- The employee is an officer of the Uprava policije with police powers (law čl. 2; agreement čl. 1, 6 tač. b). -/
  policeOfficer : Bool
  patient : Patient
  /-- The family member lives in one household with the officer. -/
  household : Bool
  /-- "ukoliko su sredstva predviđena Proračunom Županije Posavske" -/
  budgeted : Bool
  /-- "uz prethodnu suglasnost Vlade" -/
  governmentConsents : Bool
  /-- The officer has received this payment before (decree čl. 12 st. 3, once in the whole service). -/
  receivedBefore : Bool
  /-- The average net salary in the Federation last published, in fening. -/
  averageNet : Nat
  deriving Repr, DecidableEq

/-! Conduct is a number: the payment made to the officer, in fening. -/

def decreePays (s : Situation) : Bool := s.budgeted && s.governmentConsents && !s.receivedBefore

def decreeAmount (s : Situation) : Nat := if decreePays s then s.averageNet else 0

def decreeSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw
    act := "Uredba o plaćama, dodacima i naknadama policijskih službenika Županije Posavske"
    gazette := "Narodne novine Županije Posavske 11/14, 7/15, 8/15, 16/19, 4/22, 8/23"
    article := "čl. 12 (under Zakon o policijskim službenicima 17/25 čl. 101 st. 1 tač. e, 102)" }

def agreementSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske"
    gazette := "Narodne novine Županije Posavske 7/25"
    article := "čl. 46 st. 3, 4" }

/-- Čl. 12 st. 1: "U slučaju nastanka teške bolesti policijskog službenika ili člana njegove uže obitelji, policijski službenik,
ukoliko su sredstva predviđena Proračunom Županije Posavske, može, uz prethodnu suglasnost Vlade, ostvariti pravo na jednokratnu
novčanu pomoć u visini jedne prosječne neto plaće …"; st. 3: "jedanput za vrijeme provedeno na radu". Budget, consent and the
earlier payment are conditions of the payment and stand in the amount. Family members are those of čl. 14, each only 'u
zajedničkom domaćinstvu'. In force 1. 1. 2015 (čl. 21).

`outranks`: FBiH Zakon o radu čl. 141 st. 1 lets a collective agreement regulate rights "u skladu sa zakonom i drugim
propisima", and the decree is such a 'propis'. An inference: the agreement was not issued under the decree. -/
def decree : Norm Situation Nat :=
  { source := decreeSource
    enacted := 20150101
    scope := fun s => s.policeOfficer = true ∧ (s.patient = .officer ∨ s.household = true)
    outranks := fun src => src.act = agreementSource.act
    deontic := .duty fun s c => c = decreeAmount s }

/-- Čl. 46 st. 3: "U slučaju nastanka teške invalidnosti ili teške bolesti uposlenika, isplaćuje se jednokratna novčana pomoć u
visini od dvije prosječne neto plaće isplaćene u Federaciji …"; st. 4 the same for "člana uže obitelji uposlenika", of whom
čl. 47 wants only the spouse in the household. `overrides`: čl. 2 st. 1, "… drugim pravnim propisima ne mogu se utvrditi manja
prava", and st. 2, "primjenjuje se za uposlenike najpovoljnije pravo". In force on signing, 30. 5. 2025 (čl. 78). -/
def agreement : Norm Situation Nat :=
  { source := agreementSource
    enacted := 20250530
    scope := fun s => s.policeOfficer = true ∧ (s.patient = .spouse → s.household = true)
    overrides := fun _ => True
    deontic := .duty fun s c => c = 2 * s.averageNet }

/-- An officer has a heart attack ('infarkt'); the money is in the budget, the Government consents, nothing was received before.
The average net salary is taken as 1.600,00 KM. -/
def witness : Situation :=
  { policeOfficer := true, patient := .officer, household := false, budgeted := true, governmentConsents := true
    receivedBefore := false, averageNet := 160000 }

/-- The agreement is later and claims priority; the decree stands above it. Nothing settles the pair, whichever is narrower. -/
theorem unsettled : ¬ Settled agreement decree ∧ ¬ Settled decree agreement :=
  ⟨fun h => h.2 .superior ⟨Or.inr (Or.inr rfl), fun h => h⟩,
   fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Every illness both acts cover collides: one average salary or nothing against two. -/
theorem genuine_at (s : Situation) (ha : agreement.scope s) (hd : decree.scope s) (hn : 0 < s.averageNet) :
    GenuineConflictAt agreement decree s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hd, ?_⟩, unsettled⟩
  intro c h
  have h1 : c = 2 * s.averageNet := h.1
  have h2 : c = if decreePays s then s.averageNet else 0 := h.2
  split at h2 <;> omega

/-- **BIH-2428.** The decree gives the ill officer 1.600,00 KM, the agreement 3.200,00 KM. -/
theorem conflict : GenuineConflict agreement decree :=
  ⟨witness, genuine_at witness ⟨rfl, fun h => by cases h⟩ ⟨rfl, Or.inl rfl⟩ (by decide)⟩

/-- Without the Government's consent the decree pays nothing and the agreement still 3.200,00 KM. -/
theorem conflict_without_consent : GenuineConflictAt agreement decree { witness with governmentConsents := false } :=
  genuine_at _ ⟨rfl, fun h => by cases h⟩ ⟨rfl, Or.inl rfl⟩ (by decide)

/-- Control: were the two acts of equal standing and the household left aside (the officer's own illness, where the conditions
are the same), the later agreement with its clause would prevail. -/
theorem settled_if_equal_standing :
    Settled { agreement with scope := fun s => s.policeOfficer = true ∧ s.patient = .officer }
      { decree with scope := fun s => s.policeOfficer = true ∧ s.patient = .officer, outranks := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨hb, ha⟩ => ha hb
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: if the decree only set a minimum, two average salaries would honour both. Its words are 'u visini jedne prosječne
neto plaće', and law čl. 102 has the bylaw set the amounts. -/
theorem no_conflict_if_minimum :
    ¬ Collide agreement { decree with deontic := .duty fun s c => decreeAmount s ≤ c } witness :=
  fun h => h.2.2 (2 * witness.averageNet) ⟨rfl, (by decide : decreeAmount witness ≤ 2 * witness.averageNet)⟩

end BihLaw.Findings.Bih2428CrossCheck
