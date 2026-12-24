import BihLaw.Defeasible

/-!
# BIH-0804, blind cross-check (MH-1138)

Annual leave of a police officer of the Županija Zapadnohercegovačka with exactly five years of working
experience: two rows of the table in čl. 101 st. 2 of the Zakon o policijskim službenicima fix 21 and 22 working
days. Written from the claim and the articles in `corpus/` before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih0804CrossCheck

open BihLaw

/-- A person whose paid annual leave is set. `years` and `daysOver` are the working experience ('Godine radnog
iskustva'): full years and the days beyond the last full year. -/
structure Leave where
  /-- čl. 2 st. 1 and 2: a police officer employed in the canton's police administration -/
  policeOfficer : Bool
  years : Nat
  daysOver : Nat

/-- Working days of paid annual leave granted (čl. 101 st. 3: Saturdays, Sundays, holidays and other non-working
days are not counted). -/
abbrev WorkingDays := Nat

/-- 'Od lo do hi godina': at least `lo` years and at most `hi`, both ends included. 'Do' includes its figure
in this table: the last row is 'Preko 25 godina', so exactly 25 years has a row only if 'Od 20 do 25 godina'
includes 25. 'Od' includes its figure as in ordinary use, and as the first row ('Od 6 mjeseci') does. -/
def InRow (lo hi : Nat) (s : Leave) : Prop :=
  lo ≤ s.years ∧ (s.years < hi ∨ (s.years = hi ∧ s.daysOver = 0))

def source (row : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke"
  gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25"
  article := "čl. 101 st. 2, " ++ row

/-- A row of the table of čl. 101 st. 2: 'Godišnji odmor na koji policijski službenici imaju pravo određen je
kako slijedi u tabeli'. The leave **is set** ('određen je') by the row, so the row fixes one number of days; st. 1
gives only the frame ('najmanje 20 a najviše 30 radnih dana … ovisno od dužine radnog iskustva'). The article
has no other condition, and no clause says which row prevails or that the more favourable one does. Čl. 97 applies
labour law only 'ukoliko nije drugačije određeno ovim Zakonom'. -/
def row (name : String) (lo hi days : Nat) : Norm Leave WorkingDays where
  source := source name
  scope := fun s => s.policeOfficer = true ∧ InRow lo hi s
  deontic := .duty fun _ d => d = days

/-- 'Od 3 do 5 godina | 21' -/
def row3to5 : Norm Leave WorkingDays := row "Od 3 do 5 godina" 3 5 21

/-- 'Od 5 do 7 godina | 22' -/
def row5to7 : Norm Leave WorkingDays := row "Od 5 do 7 godina" 5 7 22

/-- Any two successive rows with different days conflict at the year they share. -/
theorem successive_rows (n m : String) (lo x hi d e : Nat) (h₁ : lo < x) (h₂ : x < hi) (hne : d ≠ e) :
    GenuineConflict (row n lo x d) (row m x hi e) := by
  refine ⟨⟨true, x, 0⟩, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_of_lt h₁, Or.inr ⟨rfl, rfl⟩⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl _, Or.inl h₂⟩
  · intro c hc
    exact hne (hc.1.symm.trans hc.2)
  · -- both `source`s name one act; `lo` years fall only under the first row, `x` years and a day only under the second
    refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, lo, 0⟩) ⟨rfl, Nat.le_refl _, Or.inl h₁⟩ ?_)
      (not_moreSpecific_of (t := ⟨true, x, 1⟩) ⟨rfl, Nat.le_refl _, Or.inl h₂⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      have : x ≤ lo := h.2.1
      omega
    · intro h
      rcases h.2.2 with h | h
      · exact Nat.lt_irrefl _ h
      · exact Nat.one_ne_zero h.2

/-- **BIH-0804.** Witness: a police officer with exactly five years of working experience. 'Od 3 do 5 godina' gives
21 working days, 'Od 5 do 7 godina' 22; no number of days is both. Neither row is the narrower one (three years
fall only under the first, five years and a day only under the second), and both stand in one act. -/
theorem conflict : GenuineConflict row3to5 row5to7 :=
  successive_rows _ _ 3 5 7 21 22 (by decide) (by decide) (by decide)

/-- The same at 7, 10, 12, 15 and 20 years. -/
theorem other_shared_years :
    GenuineConflict (row "Od 5 do 7 godina" 5 7 22) (row "Od 7 do 10 godina" 7 10 23) ∧
    GenuineConflict (row "Od 7 do 10 godina" 7 10 23) (row "Od 10 do 12 godina" 10 12 24) ∧
    GenuineConflict (row "Od 10 do 12 godina" 10 12 24) (row "Od 12 do 15 godina" 12 15 25) ∧
    GenuineConflict (row "Od 12 do 15 godina" 12 15 25) (row "Od 15 do 20 godina" 15 20 27) ∧
    GenuineConflict (row "Od 15 do 20 godina" 15 20 27) (row "Od 20 do 25 godina" 20 25 29) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> exact successive_rows _ _ _ _ _ _ _ (by decide) (by decide) (by decide)

end BihLaw.Findings.Bih0804CrossCheck
