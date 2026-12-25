import BihLaw.Defeasible

/-!
# BIH-1527, second formalization (cross-check, MH-1410)

How long a civil servant or employee of Županija Posavska is paid during one continuous inability to work: at most
12 months under the cantonal pay law; while it lasts, to 14 months, under the federal health insurance law. The
conduct is whether compensation is paid for the day in question.

Written from the articles in `corpus/`, without sight of the first module.
-/

namespace BihLaw.Findings.Bih1527CrossCheck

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
  /-- Last day of the twelve months of čl. 32 st. 2 counted from the first day of the absence. -/
  last12FromStart : Nat
  /-- Last day of the twelve months counted from the 43rd day, the other way to read the limit. -/
  last12From43rd : Nat
  /-- Last day of the fourteen months of čl. 60 st. 2 of the health insurance law. -/
  last14 : Nat
  /-- The inability still lasts (čl. 43 st. 2: neither work ability restored nor disability finally found). -/
  unable : Bool
  /-- The pension authority has not given its assessment in time (čl. 60 st. 3). -/
  assessmentLate : Bool
  /-- But for the inability, salary would be due for the day (čl. 42 st. 2 and 3). -/
  salaryWouldBeDue : Bool
  forfeits : Bool

/-- Whether compensation is paid for the day. -/
abbrev Paid := Bool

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

/-- Čl. 32 st. 2: "Naknada plaće za bolovanje preko 42 dana … isplaćuje se u iznosu od 80% plaće …, a najduže 12
mjeseci." Past the twelve months nothing is paid. The text does not say whether they run from the first day or from the
43rd; the norm is claimed only for days past both. -/
def cantonal : Norm Sit Paid :=
  { source := payLaw "čl. 32 st. 2"
    scope := fun s => s.cantonalServant = true ∧ s.inService = true ∧ s.case42.isSome = true ∧ s.unable = true ∧
      42 < s.day ∧ s.last12FromStart < s.day ∧ s.last12From43rd < s.day
    exceptions := [workInjuryFullPay, maternityRule]
    deontic := .duty fun _ c => c = false }

/-- Čl. 45: no right while the insured caused the inability knowingly, prevents recovery on purpose, "prima plaću ili
obavlja drugu djelatnost", ignores a summons or the treatment, or did not report within three days. -/
def forfeited : Exception Sit := { source := healthLaw "čl. 45", holds := fun s => s.forfeits = true }

/-- Čl. 44: after the employment ends the compensation runs 30 days (12 months for a work injury or occupational
disease). Every case of ended employment is left out here, which only narrows the norm. -/
def employmentEnded : Exception Sit := { source := healthLaw "čl. 44", holds := fun s => s.inService = false }

/-- Čl. 60 st. 2 ends the payment with 14 months of continuous inability; st. 3 continues it where the pension authority
is late with its assessment. -/
def afterFourteenMonths : Exception Sit :=
  { source := healthLaw "čl. 60 st. 2 i 3", holds := fun s => s.last14 < s.day ∧ s.assessmentLate = false }

/-- Čl. 43 st. 1: "Naknada plaće u slučajevima iz člana 42. ovog zakona pripada osiguraniku od prvog dana privremene
spriječenosti za rad i dok ta spriječenost traje." Čl. 60 st. 2: "Osiguranik ima pravo na naknadu plaće … do
navršenih 14 mjeseci neprekidnog trajanja privremene spriječenosti za rad." After 42 days the employer pays it at the
cost of the cantonal institute (čl. 56 st. 3).

Čl. 42 st. 2 gives it "samo za dane za koje bi mu pripadala plata ili naknada plaće u smislu propisa o radnim odnosima".
The conditional ('bi mu pripadala') asks what would be due without the inability (no unpaid leave, st. 3), not whether
another law pays sick leave: otherwise the length fixed in čl. 43 and 60 would fix nothing. The other reading is
`no_collision_if_labour_rules_limit`. -/
def federal : Norm Sit Paid :=
  { source := healthLaw "čl. 43 st. 1, čl. 60 st. 2"
    scope := fun s => (s.cantonalServant = true ∨ s.otherEmployee = true) ∧ s.case42.isSome = true ∧ s.unable = true ∧
      s.salaryWouldBeDue = true
    exceptions := [forfeited, employmentEnded, afterFourteenMonths]
    deontic := .duty fun _ c => c = true }

/-- Laws of two legal orders, and neither article gives way to the other. -/
theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- On every day both norms govern they collide. -/
theorem collide_of {s : Sit} (ha : cantonal.applies s) (hb : federal.applies s) : Collide cantonal federal s :=
  ⟨ha, hb, fun c ⟨h1, h2⟩ => by
    have h1' : c = false := h1
    have h2' : c = true := h2
    rw [h1'] at h2'
    cases h2'⟩

/-- Control: were čl. 42 st. 2 read as importing the limit of the canton's pay law, nothing would collide. -/
theorem no_collision_if_labour_rules_limit (s : Sit) :
    ¬ Collide cantonal
      { federal with exceptions :=
          { source := healthLaw "čl. 42 st. 2", holds := fun s => cantonal.applies s } :: federal.exceptions } s :=
  fun h => not_collide_of_defeated_right (a := cantonal) ⟨_, List.Mem.head _, h.1⟩ h

/-- Witness: a civil servant ill without a break since 1 January 2025, on 19 February 2026 (day 415). Twelve months end
on 31 December 2025 (day 365), or counted from the 43rd day (12 February 2025) on 11 February 2026 (day 407); fourteen
months end on 28 February 2026 (day 424). -/
def witness : Sit :=
  { cantonalServant := true, otherEmployee := false, inService := true, maternityLeave := false
    case42 := some .illnessInjuryOrStay, cause := .ordinaryIllness, day := 415, last12FromStart := 365
    last12From43rd := 407, last14 := 424, unable := true, assessmentLate := false, salaryWouldBeDue := true
    forfeits := false }

theorem cantonal_applies : cantonal.applies witness := by
  simp [Norm.applies, cantonal, workInjuryFullPay, maternityRule, witness]

theorem federal_applies : federal.applies witness := by
  simp [Norm.applies, federal, forfeited, employmentEnded, afterFourteenMonths, witness]

/-- On the witness day the twelve months of the pay law are over on either count, so it pays nothing; the inability lasts
and fourteen months are not complete, so the health insurance law has the compensation paid. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of cantonal_applies federal_applies, unsettled⟩

end BihLaw.Findings.Bih1527CrossCheck
