import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-3842, cross-check (MH-2585)

Second formalization, written from the claim in MH-2585 and the articles alone, without reading
`BihLaw.Findings.Bih3842` or the finding's explanation (`docs/method/cross-check.md`).

**The duty** (Zakon o porezu na dobit, Republika Srpska), čl. 61 tač. 2: 'Ministar će u roku od 90 dana od dana
stupanja na snagu ovog zakona donijeti: … 2) Pravilnik o amortizaciji stalnih sredstava u poreske svrhe (član 12a.
stav 8)'. 'Ministar' is the minister of finance (čl. 11 st. 6).

**Why it cannot be met.**

* Čl. 64: 'Ovaj zakon … stupa na snagu 1. januara 2016. godine.' The 90 days end on 31 March 2016.
* Čl. 12a, with the power to adopt this rulebook ('Ministar donosi pravilnik kojim se detaljnije propisuje poreski
  tretman amortizacije stalnih sredstava', st. 8, now st. 9), was inserted by čl. 6 of the amending law 1/17, and tač. 2
  was rewritten by its čl. 20. Čl. 22 of 1/17: 'stupa na snagu 1. januara 2017. godine.'
* 1/17 sets no time of its own for the rulebook (its čl. 20 to 22 read whole).
* Ustav Republike Srpske čl. 108 st. 2 (bylaws must accord with the law) and čl. 110 st. 1 ('Zakoni, drugi propisi i
  opšti akti ne mogu imati povratno dejstvo'): a rulebook under čl. 12a needs that article in force.

**Readings.** 'Ovog zakona' in čl. 61 is the law whose entry into force čl. 64 dates; 1/17 calls itself 'ovaj zakon' only
in its own čl. 22 and puts its words for tač. 2 into the older sentence. That the 90 days could run from 1/17 for the
rewritten point is not what the text says; `counted_from_amendment_meetable` shows the finding rests on this.
The number 'stav 8' (st. 9 since 58/19) plays no part here.
-/

namespace BihLaw.Findings.Bih3842CrossCheck

open BihLaw

set_option maxRecDepth 4000

/-- Čl. 64. -/
def lawInForce : Date := ⟨2016, 1, 1⟩

/-- Čl. 22 of 1/17: čl. 12a and the present tač. 2 exist from this day. -/
def amendmentInForce : Date := ⟨2017, 1, 1⟩

/-- The last of the 90 days, the day of entry into force not counted. -/
theorem time_ends : lawInForce.addDays 90 = ⟨2016, 3, 31⟩ := by decide

structure Situation where
  /-- the person is the minister of finance -/
  minister : Bool
  /-- the day on which the duty is looked at -/
  today : Date
  /-- a rulebook under čl. 12a has already been adopted -/
  adopted : Bool

/-- The adoption of a rulebook on tax depreciation. -/
structure Adoption where
  /-- adopted under the power of čl. 12a, as tač. 2 asks -/
  under12a : Bool
  day : Date

/-- What the legal order makes possible: a rulebook under čl. 12a only once čl. 12a is in force. -/
def MayAdopt (c : Adoption) : Prop := c.under12a = true → amendmentInForce ≤ c.day

/-- Čl. 61 tač. 2, with the day the 90 days run from left as a parameter. It governs the minister from the day the
point has its present words, while the rulebook has not been adopted. -/
def adoptRulebookFrom (start : Date) : Norm Situation Adoption :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
                gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25",
                article := "čl. 61 tač. 2" },
    scope := fun s => s.minister = true ∧ amendmentInForce ≤ s.today ∧ s.adopted = false,
    deontic := .duty fun _ c => c.under12a = true ∧ c.day ≤ start.addDays 90 ∧ MayAdopt c }

/-- Čl. 61 tač. 2 with čl. 64: 'od dana stupanja na snagu ovog zakona' is 1 January 2016. -/
def adoptRulebook : Norm Situation Adoption := adoptRulebookFrom lawInForce

/-- The duty is impossible in every situation it governs. -/
theorem impossible_everywhere (s : Situation) (h : adoptRulebook.applies s) : ImpossibleDutyAt adoptRulebook s := by
  refine ⟨h, fun c hc => ?_⟩
  have h1 : c.day.key ≤ (lawInForce.addDays 90).key := hc.2.1
  have h2 : amendmentInForce.key ≤ c.day.key := hc.2.2 hc.1
  exact absurd (Nat.le_trans h2 h1) (by decide)

/-- The minister on 1 January 2017, no rulebook under čl. 12a adopted. -/
def witness : Situation := ⟨true, amendmentInForce, false⟩

/-- On 1 January 2017 the point begins to ask the minister for a rulebook under čl. 12a within 90 days of 1 January
2016. That time ended on 31 March 2016, and before 1 January 2017 there was no čl. 12a to adopt it under. -/
theorem defect : ImpossibleDuty adoptRulebook :=
  ⟨witness, impossible_everywhere witness
    (Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl _, rfl⟩)⟩

/-! ## Control -/

/-- If the 90 days ran from the entry into force of 1/17, the duty could be met, on its first day already. -/
theorem counted_from_amendment_meetable : ¬ ImpossibleDuty (adoptRulebookFrom amendmentInForce) :=
  not_impossibleDuty_of_meetable
    (compliant := fun _ c => c.under12a = true ∧ c.day ≤ amendmentInForce.addDays 90 ∧ MayAdopt c) rfl
    fun _ _ => ⟨⟨true, amendmentInForce⟩, rfl, by decide, fun _ => Nat.le_refl _⟩

end BihLaw.Findings.Bih3842CrossCheck
