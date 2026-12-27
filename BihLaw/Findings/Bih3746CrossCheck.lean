import BihLaw.Defeasible

/-!
# BIH-3746, second formalization (cross-check, MH-2558)

The conduct is the term, in months, for which the Presidency appoints a person to the Governing Board of the Central Bank.

* Constitution of BiH, čl. VII st. 3 (tač. 3): "Nakon tog perioda, Upravni odbor Centralne banke Bosne i Hercegovine će se sastojati od
  pet lica koja imenuje Predsjedništvo na period od 6 godina." 'Tog perioda' is the six years of the first board (tač. 2).
* Law on the Central Bank, čl. 13: "Svako slobodno mjesto u Upravnom vijeću se popunjava imenovanjem novog člana Upravnog vijeća u
  skladu s članom 8. s tim da njegov mandat traje do isteka mandata člana na čije je mjesto došao."

The 'Upravni odbor' of the Constitution is the 'Upravno vijeće' of the law: the same five persons, appointed by the Presidency after
the first six years (čl. 8 st. 2 a). Čl. 8 st. 4 repeats the six years, and čl. 13 departs from it for a vacancy.
A term says for how long the person is appointed. That a member may resign (čl. 12) or be removed (čl. 11) earlier does not change it.

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation.
-/

namespace BihLaw.Findings.Bih3746CrossCheck

open BihLaw

/-- One appointment to the Governing Board. -/
structure Situation where
  /-- the Presidency appoints -/
  byPresidency : Bool
  /-- the six years of the first board are over -/
  afterFirstSixYears : Bool
  /-- the new member takes the seat of one whose term had not run out -/
  fillsVacancy : Bool
  /-- months left of the predecessor's term -/
  monthsLeft : Nat
  deriving DecidableEq, Repr

/-- The term, in months. -/
abbrev Conduct := Nat

def sixYears : Nat := 6 * 12

def ustav : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. VII st. 3" }

def zakon : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07"
    article := "čl. 13" }

/-- Čl. VII st. 3. Conditions: "Nakon tog perioda", a person "koja imenuje Predsjedništvo". Duty: "na period od 6 godina". The text
has no rule of its own for a vacancy. -/
def constitution : Norm Situation Conduct where
  source := ustav
  enacted := 19951214
  scope s := s.byPresidency = true ∧ s.afterFirstSixYears = true
  deontic := .duty fun _ c => c = sixYears

/-- Čl. 13. Conditions: "slobodno mjesto", filled "u skladu s članom 8." (so by the Presidency, or in the first six years also by the
Fund), while the predecessor's term still runs: otherwise there is no "istek mandata" left to wait for. Duty: the term ends with the
predecessor's. -/
def vacancy : Norm Situation Conduct where
  source := zakon
  enacted := 19970620
  scope s := s.fillsVacancy = true ∧ 0 < s.monthsLeft
  deontic := .duty fun s c => c = s.monthsLeft

/-- A law against the Constitution of the same legal order: later and special do not reach across ranks. -/
theorem unsettled : ¬ Settled constitution vacancy ∧ ¬ Settled vacancy constitution :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Witness: after the first six years a member resigns with 24 months of the term left, and the Presidency appoints a successor. The
Constitution gives the successor six years, the law two. -/
theorem conflict : GenuineConflict constitution vacancy := by
  refine ⟨⟨true, true, true, 24⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩, unsettled⟩
  intro c ⟨h₁, h₂⟩
  exact absurd (h₁.symm.trans h₂) (by decide)

/-- It is so for every vacancy with less than six years left. -/
theorem conflict_whenever (s : Situation) (hp : s.byPresidency = true) (ha : s.afterFirstSixYears = true)
    (hv : s.fillsVacancy = true) (h0 : 0 < s.monthsLeft) (h : s.monthsLeft < sixYears) :
    GenuineConflictAt constitution vacancy s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hp, ha⟩, Norm.applies_of_no_exceptions rfl ⟨hv, h0⟩,
    fun _ ⟨h₁, h₂⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_eq h (h₁.symm.trans h₂))⟩, unsettled⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : PrevailsBy .superior constitution vacancy :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- The reading not taken: the six years are only the longest term, so that a shorter one is allowed. The Constitution says 'na
period od 6 godina', with no 'najviše' or 'do'. -/
def constitutionAsMaximum : Norm Situation Conduct :=
  { constitution with deontic := .duty fun _ c => 0 < c ∧ c ≤ sixYears }

/-- Control: on that reading nothing collides while at most six years are left. -/
theorem no_conflict_if_maximum (s : Situation) (h : s.monthsLeft ≤ sixYears) :
    ¬ GenuineConflictAt constitutionAsMaximum vacancy s :=
  fun hc => hc.1.2.2 s.monthsLeft ⟨⟨hc.1.2.1.1.2, h⟩, rfl⟩

end BihLaw.Findings.Bih3746CrossCheck
