import BihLaw.Defeasible

/-!
# BIH-2496, cross-check (MH-2295)

Second formalization, written from the claim and the articles in `corpus/` without the first module.

Zeničko-dobojski kanton: the budget execution law for 2026 lets the Government set the holiday allowance (regres)
for every budget user; the police pay law fixes it at half of the average net pay in the Federation.
-/

namespace BihLaw.Findings.Bih2496CrossCheck

/-- Where the person works. The police administration is a budget user of its own (budget execution law čl. 29:
'razdjel 15, budžetska organizacija 02 … Uprava policije'). -/
inductive Employer where
  | policeAdministration
  | otherBudgetUser
  | outsideBudget
  deriving DecidableEq

def Employer.BudgetUser (e : Employer) : Prop := e ≠ .outsideBudget

/-- One person's holiday allowance in one calendar year. Amounts in fening. -/
structure Case where
  year : Nat
  employer : Employer
  /-- Police pay law čl. 2 tač. a: 'policijski službenik zaposlen u Upravi policije Ministarstva'. -/
  policeOfficer : Bool
  /-- Police pay law čl. 25 st. 2: 'u toku tekuće kalendarske godine ima pravo na godišnji odmor'. -/
  annualLeaveRight : Bool
  /-- 'prosječn[a] net[o] plać[a] isplaćen[a] u Federaciji prema posljednjem objavljenom statističkom podatku' -/
  averageNetPay : Nat
  /-- what the budget plans for this person's allowance -/
  planned : Nat

/-- The amount at which the allowance is set and paid. -/
abbrev Amount := Nat

def order : Jurisdiction := .canton "Zeničko-dobojski"

def budgetSource : Source :=
  { jurisdiction := order, rank := .law
    act := "Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2026. godinu"
    gazette := "Službene novine Zeničko-dobojskog kantona 24/25, 19/26"
    article := "čl. 18, peti stav po redu (označen kao st. (2))" }

def policeSource : Source :=
  { jurisdiction := order, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona"
    gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25"
    article := "čl. 25 st. 1" }

/-- Čl. 18: 'Visinu regresa za sve korisnike Budžeta, utvrđuje Vlada Kantona.' The power names no figure and no
other law; the next paragraph limits payment to 'visin[a] planiranih sredstava u Budžetu za te namjene'. The law is
for the year 2026 (čl. 1), in force on 1. 1. 2026 (čl. 67): the year is a date of validity, so an exception
(`docs/method/temporal.md`). The act has no clause on priority. -/
def governmentSets : Norm Case Amount :=
  { source := budgetSource
    enacted := 20260101
    scope := fun s => s.employer.BudgetUser
    exceptions := [⟨{ budgetSource with article := "čl. 1, čl. 67" }, fun s => s.year ≠ 2026⟩]
    deontic := .permission fun s c => c ≤ s.planned }

/-- Čl. 25 st. 1: 'Policijski službenik ima pravo na naknadu na ime regresa za korištenje godišnjeg odmora u visini od
50% prosječne neto plaće isplaćene u Federaciji prema posljednjem objavljenom statističkom podatku'; st. 2: who has a
right to annual leave in the year. Čl. 4 tač. c (payment 'samo do visine planiranih sredstava u budžetu') is an
exception where the plan is smaller. 13/17 of 30. 11. 2017, in force on the eighth day (8. 12. 2017), applied from
1. 1. 2018 (čl. 38); no amendment touched čl. 25. -/
def halfOfAverage : Norm Case Amount :=
  { source := policeSource
    enacted := 20171208
    scope := fun s => s.employer = .policeAdministration ∧ s.policeOfficer = true ∧ s.annualLeaveRight = true
    exceptions :=
      [⟨{ policeSource with article := "čl. 4 tač. c" }, fun s => 2 * s.planned < s.averageNetPay⟩,
       ⟨{ policeSource with article := "čl. 38" }, fun s => s.year < 2018⟩]
    deontic := .duty fun s c => 2 * c = s.averageNetPay }

/-- A police officer with a right to annual leave in 2026; the average net pay is taken as 1.600,00 KM and the plan
covers half of it (figures chosen for the example). -/
def witness : Case :=
  { year := 2026, employer := .policeAdministration, policeOfficer := true, annualLeaveRight := true
    averageNetPay := 160000, planned := 80000 }

theorem collide : Collide governmentSets halfOfAverage witness := by
  refine ⟨⟨by simp [governmentSets, witness, Employer.BudgetUser], ?_⟩,
    ⟨by simp [halfOfAverage, witness], ?_⟩, 50000, ?_, ?_⟩
  · simp [governmentSets, witness]
  · simp [halfOfAverage, witness]
  · simp [governmentSets, witness]
  · simp [halfOfAverage, witness]

/-- The police rule is the narrower one: officers only, among the staff of all budget users. -/
theorem police_special : PrevailsBy .specialis halfOfAverage governmentSets := by
  refine ⟨rfl, rfl, ?_, { witness with employer := .otherBudgetUser }, ?_, ?_⟩
  · intro t h
    simp only [halfOfAverage] at h
    simp [governmentSets, Employer.BudgetUser, h.1]
  · simp [governmentSets, witness, Employer.BudgetUser]
  · simp [halfOfAverage, witness]

/-- The budget execution law is the later one. -/
theorem budget_later : PrevailsBy .posterior governmentSets halfOfAverage := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [governmentSets, halfOfAverage, budgetSource, policeSource]

/-- **The conflict.** For an officer with a right to annual leave in 2026 the Government may set the allowance at, say,
500 KM under čl. 18 of the budget execution law, while čl. 25 of the police pay law gives 800 KM (half of an average
of 1.600 KM). The officer works for a budget user, so both rules apply.
The earlier law is the special one and the later law the general one: no rule decides. -/
theorem conflict : GenuineConflict governmentSets halfOfAverage :=
  ⟨witness, collide, (unsettled_specialis_posterior police_special budget_later).2,
    (unsettled_specialis_posterior police_special budget_later).1⟩

/-! ## Controls: the other readings -/

/-- The power read as leaving alone the allowances another law fixes. -/
def governmentSetsTheRest : Norm Case Amount :=
  { governmentSets with
    exceptions := ⟨policeSource, fun s => halfOfAverage.scope s⟩ :: governmentSets.exceptions }

/-- Read so, nothing collides. No words of čl. 18 say it, and 'za sve korisnike Budžeta' speaks against it. -/
theorem no_conflict_if_fixed_allowances_left_out :
    ¬ GenuineConflict governmentSetsTheRest halfOfAverage := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self _ _, hg.1.2.1.1⟩) hg

/-- The budget year read as a condition of čl. 18, not as its period of validity. -/
def governmentSets2026 : Norm Case Amount :=
  { governmentSets with scope := fun s => s.employer.BudgetUser ∧ s.year = 2026 }

/-- Then the conditions cross and the later law prevails. The year is the period in which the law applies, and dates
of validity do not enter the comparison of two rules, so this is not the reading taken. -/
theorem settled_if_year_is_condition : Settled governmentSets2026 halfOfAverage := by
  refine ⟨⟨.posterior, rfl, budget_later⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have := h.2.2.1 { witness with year := 2027 } (by simp [halfOfAverage, witness])
    simp [governmentSets2026, witness] at this
  | posterior =>
    have := h.2.2.2.2
    simp [governmentSets2026, governmentSets, halfOfAverage] at this
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · simp [halfOfAverage, policeSource, order] at h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2496CrossCheck
