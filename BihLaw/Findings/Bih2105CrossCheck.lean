import BihLaw.Defects

/-!
# BIH-2105, cross-check (MH-1852)

Second, independent formalization, written from the claim and the Programme's text in `corpus/` only.
-/

namespace BihLaw.Findings.Bih2105CrossCheck

/-- A day of a child's stay in a private kindergarten for which co-financing is considered. -/
structure Day where
  year : Nat
  month : Nat
  day : Nat
  /-- The child, the family, the kindergarten and the contract meet the Programme's other conditions (age, citizenship,
  permanent address, registered kindergarten with a contract, price limits, enrolment through EMIS, parents' payments). -/
  otherConditions : Bool

/-- The date as `YYYYMMDD`. -/
def Day.date (d : Day) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- A date of the calendar as far as needed here: no month has more than 31 days. -/
def Day.Valid (d : Day) : Prop := 1 ≤ d.month ∧ d.month ≤ 12 ∧ 1 ≤ d.day ∧ d.day ≤ 31

/-- 'Sufinansiranje boravka djece u privatnim predškolskim ustanovama vrši se za period od 01. septembra 2026.
godine, do 30. augusta 2027. godine.' -/
def CoFinanced (d : Day) : Prop :=
  d.Valid ∧ d.otherConditions = true ∧ 20260901 ≤ d.date ∧ d.date ≤ 20270830

/-- The monthly amount as a percentage of the ordinary one. -/
abbrev Percent := Nat

/-- The halving rule for August of year `y`: 'U mjesecu augustu 2026. godine sufinansiranje po djetetu umanjuje se za
50% u odnosu na ostale mjesece u godini.' Two joined conditions: the month, and that there is 'sufinansiranje po
djetetu' to reduce, which in this Programme (for 'školskoj 2026/27. godini') is the co-financing of the sentence
before it. The sentence does not mention co-financing under an earlier programme. -/
def halvedInAugust (y : Nat) : Norm Day Percent where
  source :=
    { jurisdiction := .canton "Sarajevo"
      rank := .bylaw
      act := "Program sufinansiranja boravka djece predškolske dobi u privatnim predškolskim ustanovama na području Kantona Sarajevo u školskoj 2026/27. godini"
      gazette := "Službene novine Kantona Sarajevo 16/26"
      article := "Program" }
  scope d := d.year = y ∧ d.month = 8 ∧ CoFinanced d
  deontic := .duty fun _ c => c = 50

/-- **The defect.** No day of August 2026 lies in the period from 1 September 2026 to 30 August 2027. -/
theorem defect : DeadRule (halvedInAugust 2026) := by
  rintro d ⟨hy, hm, hv, _, hfrom, _⟩
  have := hv.2.2.2
  simp only [Day.date, hy, hm] at hfrom
  omega

/-- Control: with 'augustu 2027. godine', which the period suggests was meant, the rule is live. -/
theorem live_with_2027 : ¬ DeadRule (halvedInAugust 2027) :=
  not_deadRule_of_scope (s := ⟨2027, 8, 2, true⟩)
    (by simp [halvedInAugust, CoFinanced, Day.Valid, Day.date])

end BihLaw.Findings.Bih2105CrossCheck
