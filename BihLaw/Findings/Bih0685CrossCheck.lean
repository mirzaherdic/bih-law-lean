import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0685, cross-check (MH-1106)

Second formalization, written without reading `BihLaw.Findings.Bih0685` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-tuzlanski/zakon-o-policijskim-sluzbenicima-tuzlanskog-kantona/` (consolidated text 7/22 with 17/23 and
10/26 applied; čl. 107 st. 2 as replaced by 10/26 čl. 18).

**The law.** Zakon o policijskim službenicima Tuzlanskog kantona:

* čl. 107 st. 1: "Policijski službenici imaju pravo na najmanje 22, a najviše 36 radnih dana plaćenog godišnjeg
  odmora, ovisno od dužine radnog iskustva."
* čl. 107 st. 2: "Годишњи одмор на који полицијски службеници имају право одређује се на сљедећи начин: Године радног
  искуства / Радни дани: од 6 мјесеци до 2 године 22; од 2 до 5 година 24; од 5 до 8 година 26; од 8 до 11 година 28;
  од 11 до 14 година 30; од 14 до 17 година 32; од 17 до 20 година 33; од 20 до 23 година 34; од 23 до 26 година 35;
  преко 26 година 36".
* čl. 2 st. 1, 2: the law applies to police officers, the authorised members of the Uprava policije of the canton.

**Readings.**

* "до 5 година" includes five years. The last rows show it: "од 23 до 26 година" is followed by "преко 26 година", so
  only an inclusive "до" gives an officer with exactly 26 years any row (`strict_reading_leaves_26_out`), and st. 1
  gives every officer a leave. "од 5" includes five years in ordinary usage.
* Each row fixes the number of days: the leave "одређује се" so, and st. 1 makes it depend on the length of
  experience. It is not only a minimum: read as minimums, granting 26 days would honour both rows.
* Experience is counted in full years and days beyond them, so "exactly five years" is a single day here. If only
  full years counted, the shared value would last a whole year and the collision would be wider.
* The day on which the experience is measured is not written in čl. 107; `godine`/`dani` are the experience on
  whichever day the decision takes. The collision needs only that this can be exactly five years.
* Zakon o radu FBiH čl. 19 st. 3 (the most favourable right) compares a law, a collective agreement, a rulebook and a
  contract; it does not choose between two rows of one table, and applies only subsidiarily (čl. 103).
* St. 3 to 8 (which days count, splitting, scheduling, interruption) do not change the number of days.
-/

namespace BihLaw.Findings.Bih0685CrossCheck

open BihLaw

/-- An officer whose annual leave is being determined. -/
structure Situation where
  /-- a police officer of the canton's Uprava policije (čl. 2 st. 1, 2) -/
  policijskiSluzbenik : Bool
  /-- full years of work experience -/
  godine : Nat
  /-- days of work experience beyond the full years -/
  dani : Nat
  deriving Repr, DecidableEq

/-- The working days of paid annual leave determined for the officer. -/
abbrev Conduct := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o policijskim službenicima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26", article }

/-- "од n … година": at least `n` years. -/
def Od (n : Nat) (s : Situation) : Prop := n ≤ s.godine

/-- "до m година": at most `m` years, `m` itself included. -/
def Do (m : Nat) (s : Situation) : Prop := s.godine < m ∨ (s.godine = m ∧ s.dani = 0)

/-- A row of čl. 107 st. 2, "од n до m година d": a police officer with that experience has exactly `d` working
days ("Годишњи одмор … одређује се на сљедећи начин"). -/
def row (n m d : Nat) : Norm Situation Conduct :=
  { source := src "čl. 107 st. 2",
    scope := fun s => s.policijskiSluzbenik = true ∧ Od n s ∧ Do m s,
    deontic := .duty fun _ c => c = d }

/-- "од 2 до 5 година 24". -/
def row2to5 : Norm Situation Conduct := row 2 5 24

/-- "од 5 до 8 година 26". -/
def row5to8 : Norm Situation Conduct := row 5 8 26

/-- Two consecutive rows that share the year `m` and give different days collide for an officer with exactly `m`
years, and neither is narrower, so nothing in the act settles them. -/
theorem consecutive {n m k d e : Nat} (hnm : n < m) (hmk : m < k) (hde : d ≠ e) :
    GenuineConflict (row n m d) (row m k e) := by
  refine ⟨⟨true, m, 0⟩, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_of_lt hnm, Or.inr ⟨rfl, rfl⟩⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl m, Or.inl hmk⟩
  · intro c ⟨h1, h2⟩
    exact hde (Eq.trans (Eq.symm h1) h2)
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, n, 0⟩) ⟨rfl, Nat.le_refl n, Or.inl hnm⟩ ?_)
      (not_moreSpecific_of (t := ⟨true, k, 0⟩) ⟨rfl, Nat.le_of_lt hmk, Or.inr ⟨rfl, rfl⟩⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      exact Nat.not_le_of_lt hnm h.2.1
    · intro h
      cases h.2.2 with
      | inl h => exact Nat.lt_asymm hmk h
      | inr h => exact Nat.ne_of_gt hmk h.1

/-- An officer with exactly five years of work experience: the row "од 2 до 5 година" gives 24 working days, the row
"од 5 до 8 година" 26, and no number of days is both. -/
theorem conflict : GenuineConflict row2to5 row5to8 :=
  consecutive (by decide) (by decide) (by decide)

/-- The same at 8, 11, 14, 17, 20 and 23 years. The first row ("од 6 мјесеци до 2 године") begins in months;
`shared_two` treats it. -/
theorem shared_others :
    GenuineConflict (row 5 8 26) (row 8 11 28) ∧ GenuineConflict (row 8 11 28) (row 11 14 30) ∧
    GenuineConflict (row 11 14 30) (row 14 17 32) ∧ GenuineConflict (row 14 17 32) (row 17 20 33) ∧
    GenuineConflict (row 17 20 33) (row 20 23 34) ∧ GenuineConflict (row 20 23 34) (row 23 26 35) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> exact consecutive (by decide) (by decide) (by decide)

/-- At exactly two years: "до 2 године" (22 days) and "од 2" (24 days) both take the officer, whatever the lower
bound of six months. -/
theorem shared_two : Do 2 ⟨true, 2, 0⟩ ∧ Od 2 ⟨true, 2, 0⟩ ∧ (22 : Nat) ≠ 24 :=
  ⟨Or.inr ⟨rfl, rfl⟩, Nat.le_refl 2, by decide⟩

/-- Were "до" exclusive, an officer with exactly 26 years would have neither the row "од 23 до 26" nor the row
"преко 26 година" (more than 26 years): the table itself needs the inclusive reading. -/
theorem strict_reading_leaves_26_out :
    let s : Situation := ⟨true, 26, 0⟩
    ¬ s.godine < 26 ∧ ¬ (26 < s.godine ∨ (s.godine = 26 ∧ 0 < s.dani)) := by
  decide

end BihLaw.Findings.Bih0685CrossCheck
