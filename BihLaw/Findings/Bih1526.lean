import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1526: sick pay of Županija Posavska staff after 42 days for a complication of pregnancy, an occupational disease or the donation of tissue: 80 % (ŽP pay law čl. 32 st. 2) vs 100 % (FBiH Zakon o zdravstvenom osiguranju čl. 47 st. 2)

Formalized in MH-1058.

ŽP Zakon o plaćama i naknadama u tijelima vlasti, čl. 32:
* st. 1: a civil servant or employee has full net pay 'za vrijeme privremene spriječenosti za rad (bolovanje) do 42 kalendarska dana'.
* st. 2: 'Naknada plaće za bolovanje preko 42 dana iz stavka (1) ovog članka isplaćuje se u iznosu od 80% plaće koju je državni službenik i
  namještenik ostvario prije odsutnosti s posla zbog bolovanja, a najduže 12 mjeseci.'
* st. 3: full pay 'ako je do odsutnosti s posla došlo iz razloga povrede na radu'.
* čl. 33: maternity leave has a rule of its own.

FBiH Zakon o zdravstvenom osiguranju:
* čl. 47 st. 2: 'Naknada plaće iznosi 100% od osnovice za naknadu: 1. za vrijeme privremene spriječenosti za rad zbog povrede na radu ili
  odoljenja [so printed] od profesionalne bolesti, 2. … zbog bolesti i komplikacija prouzrokovanih trudnoćom i porođajem, 3. … zbog
  transplantacije živog tkiva i organa u korist druge osobe.'
* čl. 19 tač. 1, 42 st. 1: employed persons have the right while temporarily unfit for work; čl. 42 st. 2: for days for which pay or
  compensation would be due; st. 3: not during unpaid leave; čl. 43 st. 1: as long as the unfitness lasts; čl. 44: at most 30 days after the
  employment ends; čl. 45: the grounds on which the right is lost.
* čl. 46 st. 1: the base is the pay paid for the month before the month in which the case arose.
* čl. 56 st. 3, 58: the employer calculates and pays the compensation also after 42 days.

Modelling choices.
* Situation: a full calendar month of the sick leave. Conduct: the compensation for that month, net, in fening.
* St. 2 is read as fixing the amount ('isplaćuje se u iznosu od 80%') for every sick leave of st. 1; its article names one exception, the
  injury at work, and not the other federal cases. The words of st. 1, 'privremena spriječenost za rad (bolovanje)', are the federal ones.
* The base is one amount for both norms (pay before the absence); the revaluation of čl. 46 st. 3 could only raise the federal amount.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms; neither text gives way to the other.
-/

namespace BihLaw.Findings.Bih1526

/-- Why the person is on sick leave. -/
inductive Cause where
  | otherIllness
  | workInjury
  | occupationalDisease
  /-- 'bolesti i komplikacije prouzrokovane trudnoćom i porođajem' -/
  | pregnancyComplication
  /-- 'transplantacija živog tkiva i organa u korist druge osobe' -/
  | tissueDonation
  deriving DecidableEq, Repr

/-- A full calendar month of a person's absence from work. -/
structure Month where
  /-- 'državni službenik' or 'namještenik' of a civil service body (ŽP pay law čl. 1, 2 tač. 5), employed through the month. -/
  staff : Bool
  /-- Temporarily unfit for work ('bolovanje'). -/
  unfit : Bool
  /-- On maternity leave (čl. 33 of the pay law), not on sick leave. -/
  maternityLeave : Bool
  cause : Cause
  /-- Which day of the uninterrupted sick leave the first day of the month is. -/
  firstDay : Nat
  /-- The month lies within twelve months of the sick leave. -/
  withinTwelveMonths : Bool
  /-- Pay or compensation would be due for the days of the month under the employment rules (čl. 42 st. 2). -/
  payDays : Bool
  /-- One of the grounds of čl. 45 of the health insurance law on which the right is lost. -/
  rightLost : Bool
  /-- On unpaid leave (čl. 42 st. 3). -/
  unpaidLeave : Bool
  /-- The pay before the absence, in fening. -/
  earlierPay : Nat
  deriving Repr

/-- The compensation paid for the month, in fening. -/
structure Payment where
  paid : Nat
  deriving DecidableEq, Repr

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
    gazette := "Narodne novine Županije Posavske 9/23, 2/25", article }

def healthSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- ŽP pay law čl. 32 st. 2 (quoted above).

Conditions encoded: a civil servant or employee; on sick leave, not maternity leave; after the 42nd day; within twelve months. Exception: an
injury at work (st. 3). Compliant: exactly 80 % of the earlier pay. -/
def cantonal : Norm Month Payment :=
  { source := cantonalSource "čl. 32 st. 2"
    enacted := 20230722
    scope := fun m => m.staff = true ∧ m.unfit = true ∧ m.maternityLeave = false ∧ 42 < m.firstDay ∧ m.withinTwelveMonths = true
    exceptions := [{ source := cantonalSource "čl. 32 st. 3", holds := fun m => m.cause = .workInjury }]
    deontic := .duty fun m p => 100 * p.paid = 80 * m.earlierPay }

/-- Health insurance law čl. 47 st. 2 with čl. 19 tač. 1, 42, 43, 45 and 46 st. 1 (quoted above).

Conditions encoded: an employed insured person (here: the canton's staff); temporarily unfit for work, not on maternity leave; for one of the
named causes; days for which pay or compensation would be due. Exceptions: loss of the right (čl. 45), unpaid leave (čl. 42 st. 3).
Compliant: the whole base. -/
def federal : Norm Month Payment :=
  { source := healthSource "čl. 47 st. 2"
    enacted := 19980102
    scope := fun m => m.staff = true ∧ m.unfit = true ∧ m.maternityLeave = false ∧ m.cause ≠ .otherIllness ∧ m.payDays = true
    exceptions :=
      [ { source := healthSource "čl. 45", holds := fun m => m.rightLost = true },
        { source := healthSource "čl. 42 st. 3", holds := fun m => m.unpaidLeave = true } ]
    deontic := .duty fun m p => p.paid = m.earlierPay }

/-- Wherever both govern and there was any earlier pay, they collide. -/
theorem collide_of_pay (m : Month) (ha : cantonal.applies m) (hb : federal.applies m) (hp : 0 < m.earlierPay) :
    Collide cantonal federal m := by
  refine ⟨ha, hb, fun p ⟨h₁, h₂⟩ => ?_⟩
  have h₁ : 100 * p.paid = 80 * m.earlierPay := h₁
  have h₂ : p.paid = m.earlierPay := h₂
  omega

/-- Witness: a civil servant of a ministry of the canton is on sick leave because of a complication of pregnancy, before any maternity leave;
the calendar month begins on the 45th day of the sick leave. Pay before it 2.000 KM. -/
def witness : Month :=
  { staff := true, unfit := true, maternityLeave := false, cause := .pregnancyComplication, firstDay := 45, withinTwelveMonths := true,
    payDays := true, rightLost := false, unpaidLeave := false, earlierPay := 200000 }

theorem cantonal_governs : cantonal.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, by decide, rfl⟩, ?_⟩
  intro e he
  simp only [cantonal, List.mem_singleton] at he
  subst he
  exact Cause.noConfusion

theorem federal_governs : federal.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, by decide, rfl⟩, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion

/-- In the witness the body owes 1.600 KM by the cantonal law and 2.000 KM by the federal one. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of_pay witness cantonal_governs federal_governs (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1526
