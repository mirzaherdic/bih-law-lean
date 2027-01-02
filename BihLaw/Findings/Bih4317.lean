import BihLaw.Defeasible

/-!
# BIH-4317: maternity benefit of an unemployed mother in Posavina Canton after the death of the child

KP: Županija Posavska, Zakon o zaštiti obitelji s djecom (9/26) čl. 37. St. 1: 'Nezaposlena majka koja rodi mrtvo dijete ili kojoj dijete umre prije isteka prava na
porodiljnu naknadu, ima pravo na porodiljnu naknadu u trajanju potrebnom za fizički i psihički oporavak, prema nalazu liječnika.' St. 2: 'Pravo iz stavka (1) ovoga članka
ne može trajati kraće od 45 dana od dana poroda, odnosno od dana smrti djeteta, niti dulje od navršene prve godine života djeteta.'

**Neither limit is given priority.** Both stand in one sentence, joined by 'niti', and govern the same cases, so no rule orders them. One could still read one as the exception
of the other: `no_collision_if_cap_yields`, `no_collision_if_floor_yields`. The words choose neither.

**'Navršena prva godina života djeteta'** of a child who died is read as the day on which it would have been completed. If only a year really lived counted, the cap would have no
case where the child dies in its first year, which is nearly every case of the article (`no_collision_if_year_must_be_lived`). A clash would stay: the benefit of a mother who
claimed in a later month runs past the first birthday (čl. 35 st. 1), and a child may die then (`conflict_after_first_year`).

**Čl. 36 b** (the right ends with the death of the child) is the general rule, čl. 37 the special one: it gives the right for the time after the death.

**Whole months.** Čl. 35 st. 4 pays the month in which the right ends. Counted so, the witness still collides (`collide_in_whole_months`).
-/

namespace BihLaw.Findings.Bih4317

open BihLaw

/-- An unemployed mother with the benefit whose child was born alive and died. Days are counted from the birth (day 0). -/
structure Loss where
  /-- The day of the child's death. -/
  deathDay : Nat
  /-- The day on which her benefit would have ended had the child lived (čl. 35). -/
  benefitEnd : Nat
  /-- The child's first birthday. -/
  firstBirthday : Nat
  /-- The last day of the month of the first birthday. -/
  monthEnd : Nat

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Posavske 9/26", article := article }

/-- Čl. 37 st. 2, first half (quoted above), with the condition of st. 1: the child died before the right ran out. The conduct is the day until which the
centre recognises the benefit. -/
def floor : Norm Loss Nat :=
  { source := cantonal "čl. 37 st. 2"
    enacted := 20260723
    scope := fun s => s.deathDay < s.benefitEnd
    deontic := .duty fun s u => s.deathDay + 45 ≤ u }

/-- Čl. 37 st. 2, second half, under the same condition. -/
def cap : Norm Loss Nat :=
  { floor with deontic := .duty fun s u => u ≤ s.firstBirthday }

/-- A child born on 20 January 2027 dies on 10 January 2028, day 355. The mother claimed in January, so her benefit runs to the first birthday. 31 January 2028 is
day 376. -/
def witness : Loss := { deathDay := 355, benefitEnd := 365, firstBirthday := 365, monthEnd := 376 }

theorem unsettled : ¬ Settled floor cap ∧ ¬ Settled cap floor :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The benefit must last to day 400, 45 days after the death, and may not last beyond day 365. -/
theorem conflict : GenuineConflict floor cap := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show 355 < 365 by decide), Norm.applies_of_no_exceptions rfl (show 355 < 365 by decide), ?_⟩, unsettled⟩
  intro u ⟨h1, h2⟩
  have h1 : 355 + 45 ≤ u := h1
  have h2 : u ≤ 365 := h2
  omega

/-- The limits collide exactly when the child dies in the last 45 days of its first year or later. -/
theorem collide_iff (s : Loss) : Collide floor cap s ↔ s.deathDay < s.benefitEnd ∧ s.firstBirthday < s.deathDay + 45 := by
  constructor
  · intro ⟨ha, _, hc⟩
    refine ⟨ha.1, Nat.lt_of_not_le fun h => hc (s.deathDay + 45) ⟨Nat.le_refl _, h⟩⟩
  · intro ⟨hd, h⟩
    refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hd, ?_⟩
    intro u ⟨h1, h2⟩
    have h1 : s.deathDay + 45 ≤ u := h1
    have h2 : u ≤ s.firstBirthday := h2
    omega

/-! ## Other readings and controls -/

/-- The cap counted to the end of the month of the first birthday (čl. 35 st. 4). -/
def capInMonths : Norm Loss Nat :=
  { floor with deontic := .duty fun s u => u ≤ s.monthEnd }

theorem collide_in_whole_months : Collide floor capInMonths witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (show 355 < 365 by decide), Norm.applies_of_no_exceptions rfl (show 355 < 365 by decide), ?_⟩
  intro u ⟨h1, h2⟩
  have h1 : 355 + 45 ≤ u := h1
  have h2 : u ≤ 376 := h2
  omega

/-- The cap read as giving way to the 45 days. -/
def cappedAfterFloor : Norm Loss Nat :=
  { floor with deontic := .duty fun s u => u ≤ s.firstBirthday ∨ u ≤ s.deathDay + 45 }

theorem no_collision_if_cap_yields (s : Loss) : ¬ Collide floor cappedAfterFloor s :=
  fun ⟨_, _, hc⟩ => hc (s.deathDay + 45) ⟨Nat.le_refl _, Or.inr (Nat.le_refl _)⟩

/-- The 45 days read as giving way to the cap. -/
def flooredWithinCap : Norm Loss Nat :=
  { floor with deontic := .duty fun s u => s.deathDay + 45 ≤ u ∨ s.firstBirthday ≤ u }

theorem no_collision_if_floor_yields (s : Loss) : ¬ Collide flooredWithinCap cap s :=
  fun ⟨_, _, hc⟩ => hc s.firstBirthday ⟨Or.inr (Nat.le_refl _), Nat.le_refl _⟩

/-- The cap read as one that needs a first year really lived. -/
def capIfYearLived : Norm Loss Nat :=
  { floor with scope := fun s => s.deathDay < s.benefitEnd ∧ s.firstBirthday ≤ s.deathDay, deontic := .duty fun s u => u ≤ s.firstBirthday }

/-- On that reading nothing collides for a child who died in its first year. -/
theorem no_collision_if_year_must_be_lived (s : Loss) (h : s.deathDay < s.firstBirthday) : ¬ Collide floor capIfYearLived s :=
  fun ⟨_, hb, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hb.1.2)

/-- The mother claimed in March, so her benefit runs to day 406; the child dies on day 370, after its first birthday. The 45 days end on day 415, the cap passed on day
365: the year was lived, so the cap holds on that reading too. -/
theorem conflict_after_first_year : Collide floor capIfYearLived { witness with deathDay := 370, benefitEnd := 406 } := by
  refine ⟨Norm.applies_of_no_exceptions rfl (show 370 < 406 by decide),
    Norm.applies_of_no_exceptions rfl (show 370 < 406 ∧ 365 ≤ 370 by decide), ?_⟩
  intro u ⟨h1, h2⟩
  have h1 : 370 + 45 ≤ u := h1
  have h2 : u ≤ 365 := h2
  omega

end BihLaw.Findings.Bih4317
