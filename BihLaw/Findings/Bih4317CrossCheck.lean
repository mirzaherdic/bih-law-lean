import BihLaw.Defeasible

/-!
# BIH-4317, cross-check (MH-3959)

Second formalization, written without reading `BihLaw.Findings.Bih4317` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the articles in `corpus/`.

KZ = Zakon o zaštiti obitelji s djecom (Županija Posavska, 9/26).

* Čl. 37 st. 1: an unemployed mother whose child is stillborn or dies "prije isteka prava na porodiljnu naknadu" has the benefit for the time needed to
  recover, on a doctor's finding.
* Čl. 37 st. 2: the right "ne može trajati kraće od 45 dana od dana poroda, odnosno od dana smrti djeteta, niti dulje od navršene prve godine života
  djeteta".
* Čl. 36 b ends the ordinary right with the child's death; čl. 37 is the special rule for that case and does not contradict it.
* Čl. 35 st. 1: twelve months from the month of the claim, so the ordinary right may still run on the first birthday. St. 4: paid for the whole month in which the right ends.

**"Navršena prva godina života djeteta"** is the day the child would have turned one. Read literally (the child has to live to it) the maximum would have no case,
since čl. 37 speaks only of children who died.

**Both halves are limits** of one right in one sentence, for the same persons, and no word says which goes first when the 45 days pass the year. If the year were meant
to cut the 45 days nothing would collide (`no_collision_if_year_cuts_floor`); "ne može trajati kraće" is as absolute as "niti dulje".
-/

namespace BihLaw.Findings.Bih4317CrossCheck

open BihLaw

/-- Loss of a child by an unemployed mother. Days are counted from the birth (day 0); the first year ends on day 365. -/
structure Loss where
  /-- unemployed and entitled under čl. 32 and 33 -/
  entitled : Bool
  stillborn : Bool
  /-- the day of death; 0 for a stillborn child -/
  deathDay : Nat
  /-- the last day of the ordinary right (čl. 35) -/
  rightEnd : Nat
  /-- days of recovery the doctor finds necessary -/
  recovery : Nat

/-- Čl. 37 st. 1. -/
def Applies (l : Loss) : Prop :=
  l.entitled = true ∧ ((l.stillborn = true ∧ l.deathDay = 0) ∨ (l.stillborn = false ∧ l.deathDay < l.rightEnd))

def canton (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Posavske 9/26", article }

/-- St. 1 and st. 2, first half: the benefit (conduct: its last day) runs as long as the doctor finds, and at least 45 days from the birth
or the death. -/
def floor : Norm Loss Nat :=
  { source := canton "čl. 37 st. 2", enacted := 20260723, scope := Applies,
    deontic := .duty fun l last => l.deathDay + l.recovery ≤ last ∧ l.deathDay + 45 ≤ last }

/-- St. 2, second half: not past the first year. -/
def ceiling : Norm Loss Nat :=
  { source := canton "čl. 37 st. 2", enacted := 20260723, scope := Applies,
    deontic := .duty fun _ last => last ≤ 365 }

/-- A child born on 15 August 2026, the benefit claimed on 10 September and running to 31 August 2027 (day 381). The child dies on 10 August 2027
(day 360): 45 days run to day 405, 24 September 2027. -/
def witness : Loss := ⟨true, false, 360, 381, 30⟩

theorem witness_applies : Applies witness := ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩

/-- No last day is at least day 405 and at most day 365; one sentence, the same conditions, no priority. -/
theorem conflict : GenuineConflict floor ceiling := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_applies, Norm.applies_of_no_exceptions rfl witness_applies, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro last ⟨⟨_, h1⟩, h2⟩
  simp only [witness] at h1
  omega

/-! ## Controls -/

/-- Payment for the whole month in which the right ends (čl. 35 st. 4), here to day 381, does not reach the 45 days. -/
theorem whole_month_does_not_help : ¬ (witness.deathDay + 45 ≤ 381) := by decide

/-- A death with at least 45 days of the first year left, and a recovery that fits: nothing collides. -/
theorem no_collision_if_early (l : Loss) (h : l.deathDay + 45 ≤ 365) (hr : l.deathDay + l.recovery ≤ 365) :
    ¬ Collide floor ceiling l := by
  intro ⟨_, _, hc⟩
  exact hc 365 ⟨⟨hr, h⟩, Nat.le_refl _⟩

/-- If the year cut the 45 days, some last day would always do. -/
theorem no_collision_if_year_cuts_floor (l : Loss) : ∃ last, min (l.deathDay + 45) 365 ≤ last ∧ last ≤ 365 :=
  ⟨365, Nat.min_le_right _ _, Nat.le_refl _⟩

end BihLaw.Findings.Bih4317CrossCheck
