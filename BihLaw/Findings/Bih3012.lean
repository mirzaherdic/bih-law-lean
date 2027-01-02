import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3012: how long a sick official of Srednjobosanski kanton is paid: at most 12 months (pay law čl. 10 st. 2) vs as long as the unfitness lasts, to 14 months at least (FBiH Zakon o zdravstvenom osiguranju čl. 43 st. 1, 60 st. 2)

Formalized in MH-2090, on the shape of its twin BIH-1527.

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (12/25, in force 4. 12. 2025), čl. 10:
* st. 2: 'Lice iz stava (1) ovog člana ima pravo na naknadu plate u iznosu od 70 % plate … za odsutnost s posla duže od 42 dana, a najduže 12
  mjeseci, odnosno do kraja mandata.' The persons of st. 1: elected officials, members of the Government, advisers, the cantonal Attorney and
  the deputy.
* st. 3: an injury at work has full pay, with no such limit.
* čl. 7 st. 4: an adviser has the right to pay 'danom postavljenja na radno mjesto' (read as an employment, čl. 19 tač. 1 below).
* čl. 29 st. 2, for civil servants: compensation after 42 days 'prema propisu Kantona kojim se uređuje naknada za to bolovanje', the body paying
  the difference to full pay. Čl. 10 has no such words.

FBiH Zakon o zdravstvenom osiguranju:
* čl. 43 st. 1: 'Naknada plaće u slučajevima iz člana 42. ovog zakona pripada osiguraniku od prvog dana privremene spriječenosti za rad i dok
  ta spriječenost traje.' St. 2: until a doctor or commission finds the person fit or a final decision finds invalidity.
* čl. 60 st. 2: 'Osiguranik ima pravo na naknadu plaće na teret sredstava kantonalnog zavoda osiguranja … do navršenih 14 mjeseci neprekidnog
  trajanja privremene spriječenosti za rad.' St. 3: if the pension body is late, the institute goes on paying.
* čl. 56 st. 3: the employer calculates and pays it also after 42 days, at the charge of the cantonal institute.
* čl. 19 tač. 1, 3, 42 st. 1: persons insured (employees; holders of a permanent paid duty); čl. 42 st. 2 (days for which pay or compensation
  would be due), st. 3 (unpaid leave), 44 (after the employment ends), 45 (loss of the right).

Modelling choices.
* Situation: one day of an uninterrupted sick leave. Conduct: whether the body pays compensation for that day, and at whose charge.
* 'A najduže 12 mjeseci' is read as a limit on the compensation as a whole: the article names no second one, and where the law wants
  the institute's payment beside the body's it says so (čl. 29 st. 2). That it limits only what the pay law
  itself gives, and leaves the payment at the institute's charge alone, is the control `no_collision_if_own_pay_only`.
* The text does not say whether the 12 months count from the first day or from the 43rd. The conflict is proved for both (`conflict_either`);
  `conflict` uses the later end.
* The cantonal law is read as governing each day from 4. 12. 2025 on, with the whole illness counted. `conflict_new_illness` does without
  that: the illness begins under the law.
* Čl. 42 st. 2 asks what would be due without the unfitness. Were the canton's 12 months one of the 'propisi o radnim odnosima' it means,
  nothing would collide (`no_collision_if_labour_rules_limit`); then čl. 43 st. 1 and 60 st. 2 would fix no length at all.
* Months are counted as days from an actual calendar, given in the situation. Only čl. 60 st. 2 is used for the length, not st. 3.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms; neither text gives way to the other.
-/

namespace BihLaw.Findings.Bih3012

/-- One day of an uninterrupted sick leave; days are numbered from its first day. -/
structure Day where
  /-- One of the persons of pay law čl. 10 st. 1, the mandate still running. -/
  official : Bool
  /-- In an employment relationship (health insurance law čl. 19 tač. 1). -/
  employed : Bool
  /-- Elected or appointed to a permanent duty in a body named in čl. 19 tač. 3, paid for it and still holding it. -/
  permanentPaidDuty : Bool
  /-- Still unfit for work through illness or injury: nobody has found the person fit, no final decision has found invalidity (čl. 43 st. 2). -/
  unfit : Bool
  /-- The sick leave comes from an injury at work. -/
  workInjury : Bool
  /-- Pay or compensation would be due for the day under the employment rules, but for the unfitness (čl. 42 st. 2). -/
  payDay : Bool
  /-- One of the grounds of čl. 45 on which the right is lost. -/
  rightLost : Bool
  /-- On unpaid leave (čl. 42 st. 3). -/
  unpaidLeave : Bool
  /-- The number of the day. -/
  number : Nat
  /-- The last day of twelve months counted from the first day. -/
  twelveFromFirst : Nat
  /-- The last day of twelve months counted from the 43rd day. -/
  twelveFrom43rd : Nat
  /-- The last day of fourteen months counted from the first day. -/
  fourteenFromFirst : Nat
  deriving Repr

/-- Whether the body pays compensation for the day. -/
structure Payment where
  /-- From its own funds, under the pay law. -/
  own : Bool
  /-- At the charge of the cantonal institute. -/
  fund : Bool
  deriving DecidableEq, Repr

/-- From when the twelve months of čl. 10 st. 2 count. -/
inductive Count where
  | fromFirstDay
  | from43rdDay

def Count.lastDay : Count → Day → Nat
  | .fromFirstDay, d => d.twelveFromFirst
  | .from43rdDay, d => d.twelveFrom43rd

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 12/25", article }

def healthSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- Pay law čl. 10 st. 2, the limit (quoted above).

Conditions encoded: one of the officials, in office; absent for illness or injury; over 42 days; the twelve months have run out. Exception: an
injury at work (st. 3). Compliant: no compensation. -/
def cantonal (c : Count) : Norm Day Payment :=
  { source := cantonalSource "čl. 10 st. 2"
    enacted := 20251204
    scope := fun d => d.official = true ∧ d.unfit = true ∧ 42 < d.number ∧ c.lastDay d < d.number
    exceptions := [{ source := cantonalSource "čl. 10 st. 3", holds := fun d => d.workInjury = true }]
    deontic := .duty fun _ p => p.own = false ∧ p.fund = false }

/-- Health insurance law čl. 43 st. 1 and 60 st. 2 with čl. 19 tač. 1 and 3, 42, 45 and 56 st. 3 (quoted above).

Conditions encoded: insured as an employee or as the holder of a permanent paid duty; still unfit for work; within fourteen months without
interruption; a day for which pay or compensation would be due. Exceptions: loss of the right (čl. 45), unpaid leave (čl. 42 st. 3).
Compliant: compensation is paid. -/
def federal : Norm Day Payment :=
  { source := healthSource "čl. 43 st. 1, čl. 60 st. 2"
    enacted := 19980102
    scope := fun d => (d.employed = true ∨ d.permanentPaidDuty = true) ∧ d.unfit = true ∧ d.number ≤ d.fourteenFromFirst ∧ d.payDay = true
    exceptions :=
      [ { source := healthSource "čl. 45", holds := fun d => d.rightLost = true },
        { source := healthSource "čl. 42 st. 3", holds := fun d => d.unpaidLeave = true } ]
    deontic := .duty fun _ p => p.own = true ∨ p.fund = true }

/-- On every day both norms govern, they collide. -/
theorem collide_of (c : Count) (d : Day) (ha : (cantonal c).applies d) (hb : federal.applies d) : Collide (cantonal c) federal d := by
  refine ⟨ha, hb, fun p ⟨h₁, h₂⟩ => ?_⟩
  have h₁ : p.own = false ∧ p.fund = false := h₁
  have h₂ : p.own = true ∨ p.fund = true := h₂
  rw [h₁.1, h₁.2] at h₂
  rcases h₂ with h | h <;> exact Bool.noConfusion h

/-- Witness: an adviser to the premier, appointed to the post, in office throughout, ill without interruption since 1 October 2025 (no injury at work), the
fitness not decided, on 19 November 2026, the 415th day. Twelve months from the first day ended on 30 September 2026 (day 365), twelve months
from the 43rd day (12 November 2025) on 11 November 2026 (day 407); fourteen months end on 30 November 2026 (day 426). -/
def witness : Day :=
  { official := true, employed := true, permanentPaidDuty := false, unfit := true, workInjury := false, payDay := true, rightLost := false,
    unpaidLeave := false, number := 415, twelveFromFirst := 365, twelveFrom43rd := 407, fourteenFromFirst := 426 }

/-- The same person, ill since 1 January 2026, when the cantonal law was in force, on 19 February 2027, the 415th day. The periods end on
31 December 2026 (day 365), 11 February 2027 (day 407) and 28 February 2027 (day 424). -/
def newIllness : Day := { witness with fourteenFromFirst := 424 }

theorem cantonal_governs (c : Count) : (cantonal c).applies witness ∧ (cantonal c).applies newIllness := by
  constructor <;>
  · refine ⟨⟨rfl, rfl, by decide, by cases c <;> decide⟩, ?_⟩
    intro e he
    simp only [cantonal, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion

theorem federal_governs : federal.applies witness ∧ federal.applies newIllness := by
  constructor <;>
  · refine ⟨⟨Or.inl rfl, rfl, by decide, rfl⟩, ?_⟩
    intro e he
    simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> exact Bool.noConfusion

theorem unsettled (c : Count) : ¬ Settled (cantonal c) federal ∧ ¬ Settled federal (cantonal c) :=
  unsettled_of_order_ne (by cases c <;> decide) (fun h => h) (fun h => h)

/-- However the twelve months are counted, on the witness day the cantonal law stops the compensation and the federal law orders it. -/
theorem conflict_either (c : Count) : GenuineConflict (cantonal c) federal :=
  ⟨witness, collide_of c witness (cantonal_governs c).1 federal_governs.1, unsettled c⟩

/-- The same for an illness that begins under the cantonal law. -/
theorem conflict_new_illness (c : Count) : GenuineConflictAt (cantonal c) federal newIllness :=
  ⟨collide_of c newIllness (cantonal_governs c).2 federal_governs.2, unsettled c⟩

/-- The conflict on the count that leaves the cantonal limit the longest: twelve months from the 43rd day. -/
theorem conflict : GenuineConflict (cantonal .from43rdDay) federal := conflict_either _

/-! ## Controls: the readings not taken -/

/-- Control: the twelve months limit only what the pay law itself gives, from the body's own funds. -/
def cantonalOwnPay (c : Count) : Norm Day Payment :=
  { cantonal c with deontic := .duty fun _ p => p.own = false }

theorem no_collision_if_own_pay_only (c : Count) (d : Day) : ¬ Collide (cantonalOwnPay c) federal d :=
  fun hc => hc.2.2 ⟨false, true⟩ ⟨rfl, Or.inr rfl⟩

/-- Control: the cantonal limit is itself one of the employment rules of čl. 42 st. 2, so that no compensation would be due after it. -/
theorem no_collision_if_labour_rules_limit (c : Count) (d : Day) (h : c.lastDay d < d.number → d.payDay = false) :
    ¬ Collide (cantonal c) federal d := by
  intro hc
  have h₁ : d.payDay = false := h hc.1.1.2.2.2
  have h₂ : d.payDay = true := hc.2.1.1.2.2.2
  rw [h₁] at h₂
  exact Bool.noConfusion h₂

end BihLaw.Findings.Bih3012
