import BihLaw.Defeasible

/-!
# BIH-2445, cross-check (MH-2274)

Second formalization, written without reading `BihLaw.Findings.Bih2445` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2274 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 24 st. 1: "Policijski službenik ima pravo plaćeno odsustvo u trajanju do sedam radnih dana u jednoj kalendarskoj godini u
  sljedećim slučajevima: a) smrt člana uže porodice - do sedam radnih dana, …" St. 2: "Odsustva iz stava (1) ovog člana kao i broj radnih
  dana odobrava policijski komesar u skladu sa ovim Kolektivnim ugovorom i posebnim propisom kojim je regulisana ova oblast." St. 3: in
  all at most seven days a year. St. 5: "U slučaju da je policijski službenik iskoristio plaćeno odsustvo u trajanju od sedam dana može mu
  se odobriti dodatnih sedam dana plaćenog odsustva u slučaju smrti člana uže porodice."
* Law čl. 113 st. 1: "Policijski službenik ima pravo na plaćeno odsustvo do pet radnih dana u jednoj kalendarskoj godini u sljedećim
  slučajevima: smrt člana uže porodice: do pet radna dana …" St. 3: the commissioner approves it.

**Reading.** The law's 'do pet radnih dana' is a maximum, for the year and for this ground. The law has separate words for a minimum
('najmanje 20, a najviše 36', čl. 112 st. 1). The other reading, a right the employer may exceed, is the control `no_conflict_if_floor`.
The member of the immediate family is one under both texts (law čl. 105 st. 4; the agreement leaves the definition to the same special
regulation).

**Conduct.** The number of working days of paid leave approved for this death.

**Priority.**
* Law čl. 108: "Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori … primjenjuju se na policijskog službenika
  ukoliko nije drugačije određeno ovim Zakonom." The law does not give way to the agreement; where it speaks, it is the norm to apply.
  The agreement is made for these very officers, so the clause does not make its rule lawful (`docs/method/conflicts--pay-and-collective-agreements.md`).
* Agreement čl. 3 st. 2 (the most favourable right) points to the agreement here, but it stands in the lower act. FBiH Zakon o radu čl. 19
  lets an agreement give more than that law only.
* Agreement čl. 24 st. 2 has the days of st. 1 approved 'u skladu sa … posebnim propisom'. If that is the police law and its limit, st. 1
  gives way to it. That does not reach st. 5: `conflict_with_reference` proves the conflict on st. 5 alone.

-/

namespace BihLaw.Findings.Bih2445CrossCheck

open BihLaw

/-- The collective agreement of the ministry and the police of Bosansko-podrinjski kanton Goražde. It is to be 'u skladu sa zakonom i
drugim propisima' (FBiH Zakon o radu čl. 141 st. 1), so it stands below a law: rank `bylaw`, the lowest the schema has. In force from
4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days longer (čl. 71, 73). -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26"
    article := article }

/-- The police officers' law of the canton. -/
def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article := article }

structure Situation where
  /-- a police officer employed in the Uprava policije of the canton (law čl. 2; agreement čl. 1, 24) -/
  officer : Bool
  /-- the leave is taken while the agreement is applied (čl. 71, 73) -/
  agreementApplied : Bool
  /-- a member of the officer's immediate family has died -/
  familyDeath : Bool
  /-- working days of paid leave on the listed grounds already used in this calendar year -/
  used : Nat
  deriving DecidableEq, Repr

/-- Days the agreement lets the commissioner approve: up to seven in the year (st. 1, 3), and seven more when seven are used (st. 5). -/
def agreementAllows (s : Situation) (days : Nat) : Prop :=
  s.used + days ≤ 7 ∨ (s.used = 7 ∧ days ≤ 7)

/-- Agreement čl. 24 st. 1 tač. a, st. 3 and 5. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 24 st. 1 tač. a, st. 3, 5"
  scope s := s.officer = true ∧ s.agreementApplied = true ∧ s.familyDeath = true
  deontic := .permission agreementAllows

/-- Law čl. 113 st. 1: at most five working days for the death, and five in the calendar year. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 113 st. 1"
  scope s := s.officer = true ∧ s.familyDeath = true
  deontic := .duty fun s days => days ≤ 5 ∧ s.used + days ≤ 5

/-- An officer who has used no leave this year loses a parent of the same household. The agreement allows seven working days, the law at
most five. Different ranks, and neither text gives way to the other. -/
theorem conflict : GenuineConflict agreement law := by
  refine ⟨⟨true, true, true, 0⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 7, Or.inl (by decide), ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro h
  exact absurd h.1 (by decide)

/-- The agreement with st. 2 read as taking over the law's limit for the leave of st. 1. St. 5 is untouched: st. 2 names st. 1 only. -/
def agreementWithReference : Norm Situation Nat :=
  { agreement with
    deontic := .permission fun s days => (s.used + days ≤ 7 ∧ days ≤ 5 ∧ s.used + days ≤ 5) ∨ (s.used = 7 ∧ days ≤ 7) }

/-- Also then the two collide: an officer with seven days used may be given seven more, where the law's five for the year are spent. -/
theorem conflict_with_reference : GenuineConflict agreementWithReference law := by
  refine ⟨⟨true, true, true, 7⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 7, Or.inr ⟨rfl, by decide⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro h
  exact absurd h.1 (by decide)

/-- Control: the law read as a guarantee the employer may exceed, which limits no approval. -/
def lawAsFloor : Norm Situation Nat := { law with deontic := .duty fun _ _ => True }

theorem no_conflict_if_floor : ¬ GenuineConflict agreement lawAsFloor := by
  intro ⟨_, ⟨_, _, _, _, h⟩, _⟩
  exact h trivial

end BihLaw.Findings.Bih2445CrossCheck
