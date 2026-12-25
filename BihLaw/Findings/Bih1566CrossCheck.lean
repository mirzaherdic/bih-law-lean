import BihLaw.Defeasible

/-!
# BIH-1566, second formalization (cross-check, MH-1432)

The conduct is the number of deputies the Assembly is composed of.

* Canton, čl. 19: "Skupština se sastoji od 23 zastupnika." (31 until Amendment XVII, 17/00.)
* Election law, čl. 13.3: "Broj članova kantonalne skupštine je sljedeći: 1) između dvadeset (20) i dvadeset pet (25) članova, za
  kantone sa brojem registriranih birača manjim od sedamdeset pet hiljada (75.000); 2) između dvadeset pet (25) i trideset (30)
  članova, za kantone sa brojem registriranih birača između sedamdeset pet hiljada (75.000) i dvjesta hiljada (200.000); …"

The number of registered voters is a fact of the situation. The conflict exists while the canton has at least 75,000 of them;
below that 23 is within item 1. The corpus has no figure for the canton, so the theorem is stated for every number.

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation. The two norms are of
different legal orders, so no date is given: *lex posterior* does not reach across them.
-/

namespace BihLaw.Findings.Bih1566CrossCheck

open BihLaw

/-- The Assembly of the canton at an election. -/
structure Situation where
  registeredVoters : Nat
  deriving DecidableEq, Repr

/-- The number of deputies. -/
abbrev Conduct := Nat

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution, act := "Ustav Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
    article }

def izborni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article }

/-- Čl. 19. No condition. Duty: 23 deputies. -/
def twentyThree : Norm Situation Conduct where
  source := zzh "čl. 19"
  scope _ := True
  deontic := .duty fun _ n => n = 23

/-- Čl. 13.3 tač. 1. Condition: fewer than 75,000 registered voters. Duty: 20 to 25 members. -/
def smallCanton : Norm Situation Conduct where
  source := izborni "čl. 13.3 tač. 1"
  scope s := s.registeredVoters < 75000
  deontic := .duty fun _ n => 20 ≤ n ∧ n ≤ 25

/-- Čl. 13.3 tač. 2. Condition: between 75,000 and 200,000 registered voters (75,000 belongs here, since item 1 says 'manjim
od'; 200,000 too, since item 3 says 'većim od'). Duty: 25 to 30 members, the ends included, the reading most favourable to
compatibility. -/
def middleCanton : Norm Situation Conduct where
  source := izborni "čl. 13.3 tač. 2"
  scope s := 75000 ≤ s.registeredVoters ∧ s.registeredVoters ≤ 200000
  deontic := .duty fun _ n => 25 ≤ n ∧ n ≤ 30

theorem unsettled : ¬ Settled twentyThree middleCanton ∧ ¬ Settled middleCanton twentyThree :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The two collide exactly when the canton has 75,000 to 200,000 registered voters. -/
theorem conflict_iff (s : Situation) :
    GenuineConflictAt twentyThree middleCanton s ↔ 75000 ≤ s.registeredVoters ∧ s.registeredVoters ≤ 200000 := by
  constructor
  · intro h
    exact h.1.2.1.1
  · intro h
    refine ⟨⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl h, ?_⟩, unsettled⟩
    intro (n : Nat) hn
    have h1 : n = 23 := hn.1
    have h2 : 25 ≤ n := hn.2.1
    omega

/-- Witness: 80,000 registered voters. Čl. 19 gives the Assembly 23 deputies, čl. 13.3 tač. 2 at least 25. -/
theorem conflict : GenuineConflict twentyThree middleCanton :=
  ⟨⟨80000⟩, (conflict_iff _).2 (by decide)⟩

/-- Control: below 75,000 registered voters 23 deputies honour both. -/
theorem no_conflict_small (s : Situation) : ¬ GenuineConflictAt twentyThree smallCanton s :=
  fun h => h.1.2.2 23 ⟨rfl, show 20 ≤ 23 ∧ 23 ≤ 25 by decide⟩

end BihLaw.Findings.Bih1566CrossCheck
