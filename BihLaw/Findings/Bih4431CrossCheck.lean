import BihLaw.Defeasible

/-!
# BIH-4431, cross-check (MH-3956)

Second formalization, written without reading `BihLaw.Findings.Bih4431` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3956 and the texts in `corpus/`.

**Kanton 10, čl. 29 st. 1.** "Novčana naknada iz članka 28. ovog Zakona isplaćuje se neuposlenoj osobi: 1. tri mjeseca-ako je
provela na radu od osam mjeseci do 5 godina; 2. šest mjeseci-ako je provela na radu od 5 do 10 godina; 3. devet mjeseci-ako
je provela na radu od 10 do 15 godina; 4. 12 mjeseci-ako je provela na radu od 15 do 25 godina; 5. 15 mjeseci-ako je provela
na radu od 25 do 30 godina; 6. 18 mjeseci-ako je provela na radu od 30 do 35 godina; 7. 24 mjeseca-ako je provela na radu
više 35 godina."

**Both ends belong to a class.** The act shows it at the two outer ends. The first class starts "od osam mjeseci" and čl. 27
st. 1 gives the right from "najmanje osam mjeseci", so "od" takes its figure in. The last class is "više 35 godina", so 35
years exactly are in "od 30 do 35", and "do" takes its figure in. The other reading of "do" is a control.

**Time.** A year is 12 months (čl. 27 st. 2). Time at work is a number of full months and the days beyond them.
-/

namespace BihLaw.Findings.Bih4431CrossCheck

open BihLaw

/-- An unemployed person who claims the benefit in Kanton 10. -/
structure Situation where
  /-- has the right to the benefit: čl. 3, 27 st. 1, 32, and no ground of čl. 35 -/
  hasRight : Bool
  /-- full months "provela na radu" (čl. 27 st. 2 and 3, čl. 29 st. 2) -/
  months : Nat
  /-- days beyond the full months -/
  days : Nat

/-- "od m": at least `m` months. -/
def From (m : Nat) (s : Situation) : Prop := m ≤ s.months

/-- "do m": at most `m` months, `m` included. -/
def UpTo (m : Nat) (s : Situation) : Prop := s.months < m ∨ (s.months = m ∧ s.days = 0)

/-- A point of čl. 29 st. 1: with time at work from `lo` to `hi` months the benefit is paid for `pays` months. The conduct is
the number of months for which the service grants it. -/
def point (article : String) (lo hi pays : Nat) : Norm Situation Nat :=
  { source :=
      { jurisdiction := .canton "10", rank := .law,
        act := "Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije",
        gazette := "Narodne novine Hercegbosanske županije 1/13", article := article },
    scope := fun s => s.hasRight = true ∧ From lo s ∧ UpTo hi s,
    deontic := .duty fun _ n => n = pays }

/-- T. 1: "tri mjeseca-ako je provela na radu od osam mjeseci do 5 godina". -/
def threeMonths := point "čl. 29 st. 1 tač. 1" 8 60 3

/-- T. 2: "šest mjeseci-ako je provela na radu od 5 do 10 godina". -/
def sixMonths := point "čl. 29 st. 1 tač. 2" 60 120 6

/-- Two neighbouring points with different periods collide at the figure they share, and nothing orders them: each has cases
of its own, and they stand in one act. -/
theorem genuine_at_shared_end {x y : String} {lo mid hi p q : Nat} (h1 : lo < mid) (h2 : mid < hi) (hpq : p ≠ q) :
    GenuineConflictAt (point x lo mid p) (point y mid hi q) ⟨true, mid, 0⟩ := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_of_lt h1, Or.inr ⟨rfl, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl _, Or.inl h2⟩,
    fun n h => hpq (Eq.trans (Eq.symm h.1) h.2)⟩, ?_⟩
  refine unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, lo, 0⟩) ⟨rfl, Nat.le_refl _, Or.inl h1⟩ ?_)
    (not_moreSpecific_of (t := ⟨true, hi, 0⟩) ⟨rfl, Nat.le_of_lt h2, Or.inr ⟨rfl, rfl⟩⟩ ?_)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    exact Nat.not_le.mpr h1 h.2.1
  · intro h
    rcases h.2.2 with h | h
    · exact Nat.lt_asymm h2 h
    · exact Nat.ne_of_gt h2 h.1

/-- A person with the right to the benefit has spent exactly five years (60 months) at work: "od osam mjeseci do 5 godina"
gives three months, "od 5 do 10 godina" gives six. -/
theorem conflict : GenuineConflict threeMonths sixMonths :=
  ⟨⟨true, 60, 0⟩, genuine_at_shared_end (by decide) (by decide) (by decide)⟩

/-- The same at 10, 15, 25 and 30 years. -/
theorem conflict_at_other_ends :
    GenuineConflict sixMonths (point "čl. 29 st. 1 tač. 3" 120 180 9) ∧
    GenuineConflict (point "čl. 29 st. 1 tač. 3" 120 180 9) (point "čl. 29 st. 1 tač. 4" 180 300 12) ∧
    GenuineConflict (point "čl. 29 st. 1 tač. 4" 180 300 12) (point "čl. 29 st. 1 tač. 5" 300 360 15) ∧
    GenuineConflict (point "čl. 29 st. 1 tač. 5" 300 360 15) (point "čl. 29 st. 1 tač. 6" 360 420 18) :=
  ⟨⟨_, genuine_at_shared_end (by decide) (by decide) (by decide)⟩,
    ⟨_, genuine_at_shared_end (by decide) (by decide) (by decide)⟩,
    ⟨_, genuine_at_shared_end (by decide) (by decide) (by decide)⟩,
    ⟨_, genuine_at_shared_end (by decide) (by decide) (by decide)⟩⟩

/-! ## Controls -/

/-- The two points meet only at exactly five years. -/
theorem only_at_five_years (s : Situation) (h : GenuineConflictAt threeMonths sixMonths s) :
    s.months = 60 ∧ s.days = 0 := by
  have h1 : UpTo 60 s := h.1.1.1.2.2
  have h2 : From 60 s := h.1.2.1.1.2.1
  rcases h1 with h1 | h1
  · exact absurd h1 (Nat.not_lt.mpr h2)
  · exact h1

/-- A reading not taken: "do 5 godina" stops short of five years. Then nothing collides. But "do 35" would stop short too,
and 35 years exactly would be in no class, for the last one is "više 35 godina". -/
theorem none_if_end_left_out :
    ¬ GenuineConflict { threeMonths with scope := fun s => s.hasRight = true ∧ From 8 s ∧ s.months < 60 } sixMonths := by
  intro ⟨s, h⟩
  have h1 : s.months < 60 := h.1.1.1.2.2
  have h2 : From 60 s := h.1.2.1.1.2.1
  exact Nat.not_lt.mpr h2 h1

end BihLaw.Findings.Bih4431CrossCheck
