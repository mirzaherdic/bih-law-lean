import BihLaw.Patterns.Numeric

/-!
# BIH-3874, cross-check (MH-2598)

Second formalization, written without reading `BihLaw.Findings.Bih3874` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and `corpus/rs/zakon-o-prekrsajima-republike-srpske/`.

* čl. 99 st. 1: "Prekršajni postupak ne može se pokrenuti ni voditi: 1) za prekršaje za koje je propisana novčana kazna do 3.000 KM ili
  kazna zatvora u trajanju do 15 dana, kada protekne godinu dana od dana kada je prekršaj izvršen i 2) za prekršaje za koje je
  propisana novčana kazna veća od 3.000 KM ili kazna zatvora u trajanju dužem od 15 dana, kada proteknu dvije godine …".
* čl. 39 st. 1: "Za prekršaj se može propisati kazna zatvora ili novčana kazna, koje se mogu izreći i zajedno." So a law may lay down
  both for one misdemeanour; čl. 42 st. 1 (10 to 60 days) and čl. 43 st. 2, 3 (30 to 10.000 KM) let the fine stay up to 3.000 KM
  with prison over 15 days.
* čl. 99 st. 2: another law may set longer periods for tax, customs and financial misdemeanours. čl. 99 st. 3: the responsible person
  follows the legal person's period. Both are exceptions of both points.

**Readings.** Both points are bans, and two bans never collide: whoever stops after a year honours both (`bans_do_not_collide`). The
conflict is with what point 2 implies, that the proceedings may run until its two years end. Nor does čl. 99 say that the heavier
penalty decides; if it did, the longer period alone would apply (`no_conflict_if_heavier_decides`).
-/

namespace BihLaw.Findings.Bih3874CrossCheck

open BihLaw

/-- A misdemeanour as the law lays it down. -/
structure Misdemeanour where
  /-- the highest fine laid down, in KM, if one is -/
  fine : Option Nat
  /-- the longest prison laid down, in days, if any is -/
  prison : Option Nat
  /-- a law sets a longer period for it as a tax, customs or financial misdemeanour (čl. 99 st. 2) -/
  longerPeriodSet : Bool
  /-- the accused is the responsible person of a legal person punished for it too (čl. 99 st. 3) -/
  followsLegalPerson : Bool

/-- "novčana kazna do 3.000 KM ili kazna zatvora u trajanju do 15 dana" -/
def Lighter (m : Misdemeanour) : Prop := (∃ f, m.fine = some f ∧ f ≤ 3000) ∨ (∃ d, m.prison = some d ∧ d ≤ 15)

/-- "novčana kazna veća od 3.000 KM ili kazna zatvora u trajanju dužem od 15 dana" -/
def Heavier (m : Misdemeanour) : Prop := (∃ f, m.fine = some f ∧ 3000 < f) ∨ (∃ d, m.prison = some d ∧ 15 < d)

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

def otherPeriods : List (Exception Misdemeanour) :=
  [{ source := law "čl. 99 st. 2", holds := fun m => m.longerPeriodSet = true },
   { source := law "čl. 99 st. 3", holds := fun m => m.followsLegalPerson = true }]

/-- The conduct is a day on which the proceedings are started or conducted, counted in full months since the misdemeanour.
Point 1: none once a year has passed. -/
def oneYear : Norm Misdemeanour Nat :=
  { source := law "čl. 99 st. 1 tač. 1", scope := Lighter, exceptions := otherPeriods, deontic := .duty fun _ c => c < 12 }

/-- What point 2 implies: until two years have passed the proceedings may be started and conducted. -/
def withinTwoYears : Norm Misdemeanour Nat :=
  { source := law "čl. 99 st. 1 tač. 2", scope := Heavier, exceptions := otherPeriods, deontic := .permission fun _ c => c < 24 }

/-- A natural person's misdemeanour with a fine of up to 1.000 KM or prison of up to 30 days. -/
def witness : Misdemeanour := ⟨some 1000, some 30, false, false⟩

theorem no_other_period : ∀ e ∈ otherPeriods, ¬ e.holds witness := by
  intro e he
  simp only [otherPeriods, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.false_ne_true

theorem collide : Collide withinTwoYears oneYear witness :=
  ⟨⟨Or.inr ⟨30, rfl, by decide⟩, no_other_period⟩, ⟨Or.inl ⟨1000, rfl, by decide⟩, no_other_period⟩, 18, by
    show 18 < 24 ∧ ¬ 18 < 12
    decide⟩

theorem fine_only_not_heavier : ¬ Heavier ⟨some 1000, none, false, false⟩ := by
  intro h
  rcases h with ⟨f, hf, h⟩ | ⟨d, hd, _⟩
  · cases hf; exact absurd h (by decide)
  · cases hd

theorem big_fine_not_lighter : ¬ Lighter ⟨some 5000, none, false, false⟩ := by
  intro h
  rcases h with ⟨f, hf, h⟩ | ⟨d, hd, _⟩
  · cases hf; exact absurd h (by decide)
  · cases hd

/-- A misdemeanour with a fine of up to 1.000 KM or prison of up to 30 days, eighteen months after it was committed: by its fine it
falls under point 1, and the proceedings are barred; by its prison under point 2, and they may still run. The conditions cross
and both points stand in one act, so no rule of priority decides. -/
theorem conflict : GenuineConflict withinTwoYears oneYear :=
  Patterns.genuine_of_one_act collide rfl (t₁ := ⟨some 5000, none, false, false⟩) (t₂ := ⟨some 1000, none, false, false⟩)
    (Or.inl ⟨5000, rfl, by decide⟩) big_fine_not_lighter (Or.inl ⟨1000, rfl, by decide⟩) fine_only_not_heavier
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- Point 2 as the ban it is worded as. -/
def twoYearBan : Norm Misdemeanour Nat := { withinTwoYears with deontic := .duty fun _ c => c < 24 }

theorem bans_do_not_collide : ¬ GenuineConflict twoYearBan oneYear :=
  Patterns.not_genuine_of_no_clash fun _ h => h 0 ⟨Nat.zero_lt_succ 23, Nat.zero_lt_succ 11⟩

/-- Point 1 if the heavier of the penalties laid down decided: it would leave every misdemeanour of point 2 out. -/
def oneYearIfNotHeavier : Norm Misdemeanour Nat := { oneYear with scope := fun m => Lighter m ∧ ¬ Heavier m }

theorem no_conflict_if_heavier_decides : ¬ GenuineConflict withinTwoYears oneYearIfNotHeavier :=
  Patterns.not_genuine_of_no_collide fun _ h => h.2.1.1.2 h.1.1

end BihLaw.Findings.Bih3874CrossCheck
