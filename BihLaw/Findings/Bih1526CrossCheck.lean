import BihLaw.Defeasible

/-!
# BIH-1526, second formalization (cross-check, MH-1410)

Sick pay after the 42nd day of a civil servant or employee of Županija Posavska where the federal health insurance
law gives the full base (occupational disease, complications of pregnancy or childbirth, donation of tissue or an
organ): 80 % under the cantonal pay law. The conduct is the monthly amount (in fening) paid as compensation.

Written from the articles in `corpus/`, without sight of the first module.
-/

namespace BihLaw.Findings.Bih1526CrossCheck

/-- The five cases of čl. 42 st. 1 of the health insurance law: 1. illness or injury, or a stay in a health
institution for treatment or tests; 2. treatment or tests that cannot be done outside working hours;
3. isolation; 4. accompanying a patient; 5. caring for a spouse or child. -/
inductive Case42 where
  | illnessInjuryOrStay | treatmentOrTests | isolation | companion | carer
  deriving DecidableEq

/-- What brought the inability to work about, as far as either law tells causes apart. -/
inductive Cause where
  | ordinaryIllness | injuryOffWork | workInjury | occupationalDisease | pregnancyComplication | donation | other
  deriving DecidableEq

structure Sit where
  /-- Civil servant or employee ('državni službenik i namještenik') in a body of the canton's civil service
  (pay law čl. 1, čl. 2 tač. 5), so also employed in the sense of the health insurance law čl. 19 tač. 1. -/
  cantonalServant : Bool
  /-- Employed elsewhere in the Federation (čl. 19 tač. 1). -/
  otherEmployee : Bool
  /-- The employment has not ended. -/
  inService : Bool
  /-- On maternity leave, for which čl. 33 of the pay law has its own rule. -/
  maternityLeave : Bool
  case42 : Option Case42
  cause : Cause
  /-- Day of the continuous inability to work, counted from 1. -/
  day : Nat
  /-- The last day of the twelve months of čl. 32 st. 2. -/
  lastDayOf12Months : Nat
  /-- The inability still lasts (čl. 43 st. 2). -/
  unable : Bool
  /-- But for the inability, salary would be due for the time (čl. 42 st. 2 and 3: no unpaid leave). -/
  salaryWouldBeDue : Bool
  forfeits : Bool
  /-- Salary earned before the absence (pay law čl. 32 st. 2). -/
  cantonalBase : Nat
  /-- Salary paid for the month before the one in which the case arose (čl. 46 st. 1), adjusted under st. 3 where the
  compensation has run over three months; the cantonal average where there was none (st. 2). -/
  federalBase : Nat
  boardMaximum : Option Nat

/-- Monthly compensation, in fening. -/
abbrev Amount := Nat

/-- The cantonal pay law, 9/23 with 2/25 applied in `corpus/`. -/
def payLaw (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
    gazette := "Narodne novine Županije Posavske 9/23, 2/25", article }

/-- FBiH Zakon o zdravstvenom osiguranju, consolidated from the original and its five amending laws in `corpus/`. -/
def healthLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- Čl. 32 st. 3: "Osobe iz stavka (1) ovog članka imaju pravo na naknadu plaće u punom iznosu … ako je do odsutnosti s
posla došlo iz razloga povrede na radu." It names a work injury only. -/
def workInjuryFullPay : Exception Sit :=
  { source := payLaw "čl. 32 st. 3", holds := fun s => s.cause = .workInjury }

/-- Čl. 33: during maternity leave the compensation follows the canton's law on maternity benefits, topped up to full
pay by the body. -/
def maternityRule : Exception Sit := { source := payLaw "čl. 33", holds := fun s => s.maternityLeave = true }

/-- Čl. 32 st. 2: "Naknada plaće za bolovanje preko 42 dana iz stavka (1) ovog članka isplaćuje se u iznosu od 80%
plaće koju je državni službenik i namještenik ostvario prije odsutnosti s posla zbog bolovanja, a najduže 12 mjeseci."
'Bolovanje' is any "privremena spriječenost za rad" (st. 1), whatever its cause. -/
def cantonal : Norm Sit Amount :=
  { source := payLaw "čl. 32 st. 2"
    scope := fun s => s.cantonalServant = true ∧ s.inService = true ∧ s.case42.isSome = true ∧ s.unable = true ∧
      42 < s.day ∧ s.day ≤ s.lastDayOf12Months
    exceptions := [workInjuryFullPay, maternityRule]
    deontic := .duty fun s c => c * 100 = 80 * s.cantonalBase }

/-- Čl. 45: no right while the insured caused the inability knowingly, prevents recovery on purpose, "prima plaću ili
obavlja drugu djelatnost", ignores a summons or the treatment, or did not report within three days. -/
def forfeited : Exception Sit := { source := healthLaw "čl. 45", holds := fun s => s.forfeits = true }

/-- Čl. 44: after the employment ends the compensation runs 30 days (12 months for a work injury or occupational
disease). Every case of ended employment is left out here, which only narrows the norm. -/
def employmentEnded : Exception Sit := { source := healthLaw "čl. 44", holds := fun s => s.inService = false }

/-- Čl. 47 st. 3: "Visinu naknade plaće i najviši iznos naknade plaće koja se isplaćuje na teret kantonalnog zavoda
osiguranja utvrđuje upravni odbor kantonalnog zavoda osiguranja." Read in favour of harmony: where the board has
set a maximum below the statutory rate, the rate is not claimed. -/
def cappedByBoard : Exception Sit :=
  { source := healthLaw "čl. 47 st. 3", holds := fun s => ∃ k, s.boardMaximum = some k ∧ k * 100 < 100 * s.federalBase }

/-- Čl. 47 st. 2: "Naknada plaće iznosi 100% od osnovice za naknadu: 1. za vrijeme privremene spriječenosti za rad zbog
povrede na radu ili odoljenja od profesionalne bolesti, 2. … zbog bolesti i komplikacija prouzrokovanih trudnoćom i
porođajem, 3. … zbog transplantacije živog tkiva i organa u korist druge osobe." For the insured of čl. 42 st. 1, here
employees (čl. 19 tač. 1), while the inability lasts (čl. 43). The employer pays it: after 42 days at the cost of the
cantonal institute (čl. 56 st. 3), for an occupational disease throughout from its own means (čl. 58). -/
def federal : Norm Sit Amount :=
  { source := healthLaw "čl. 47 st. 2"
    scope := fun s => (s.cantonalServant = true ∨ s.otherEmployee = true) ∧ s.case42.isSome = true ∧ s.unable = true ∧
      s.salaryWouldBeDue = true ∧
      (s.cause = .workInjury ∨ s.cause = .occupationalDisease ∨ s.cause = .pregnancyComplication ∨ s.cause = .donation)
    exceptions := [forfeited, employmentEnded, cappedByBoard]
    deontic := .duty fun s c => c = s.federalBase }

/-- Laws of two legal orders, and neither article gives way to the other. -/
theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both norms apply and take the same positive base, they collide. -/
theorem collide_of_same_base {s : Sit} (ha : cantonal.applies s) (hb : federal.applies s)
    (hbase : s.cantonalBase = s.federalBase) (hpos : 0 < s.federalBase) : Collide cantonal federal s := by
  refine ⟨ha, hb, ?_⟩
  intro (c : Nat) ⟨h1, h2⟩
  have h1' : @Eq Nat (c * 100) (80 * s.cantonalBase) := h1
  have h2' : @Eq Nat c s.federalBase := h2
  omega

/-- An employee on the 60th day of an inability to work with the given cause, not on maternity leave; 2.000 KM earned
and paid for the month before. -/
def situation (cause : Cause) : Sit :=
  { cantonalServant := true, otherEmployee := false, inService := true, maternityLeave := false
    case42 := some .illnessInjuryOrStay, cause, day := 60, lastDayOf12Months := 365, unable := true
    salaryWouldBeDue := true, forfeits := false, cantonalBase := 200000, federalBase := 200000, boardMaximum := none }

/-- The collision in each of the three groups the claim names. -/
theorem collide_each {k : Cause} (h : k = .occupationalDisease ∨ k = .pregnancyComplication ∨ k = .donation) :
    Collide cantonal federal (situation k) := by
  rcases h with rfl | rfl | rfl <;>
    exact collide_of_same_base
      (by simp [Norm.applies, cantonal, workInjuryFullPay, maternityRule, situation])
      (by simp [Norm.applies, federal, forfeited, employmentEnded, cappedByBoard, situation]) rfl (by decide)

/-- A work injury is no case of the conflict: čl. 32 st. 3 gives full pay too. -/
theorem no_collision_work_injury {s : Sit} (h : s.cause = .workInjury) : ¬ Collide cantonal federal s :=
  not_collide_of_defeated_left ⟨workInjuryFullPay, by simp [cantonal], h⟩

/-- Witness: a civil servant unable to work for 60 days because of a complication of pregnancy, before maternity leave.
It is sick leave over 42 days and no work injury, so the pay law gives 1.600 KM; the health insurance law gives
2.000 KM. This witness does not depend on whether an occupational disease could be read as a 'povreda na radu'. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨situation .pregnancyComplication, collide_each (.inr (.inl rfl)), unsettled⟩

end BihLaw.Findings.Bih1526CrossCheck
