import BihLaw.Defeasible

/-!
# BIH-1583, cross-check (MH-1447)

Written from the claim and the corpus text, before the first module was opened.

* Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu (Narodne novine Županije Zapadnohercegovačke
  28/25, 14/26) čl. 14 st. 2: 'Proračun će se izvršavati prema sljedećim prioritetima: a) plaćanje obveza po kreditima i
  dr., b) plaće i naknade troškova uposlenih, c) socijalna davanja, d) tekući prijenosi, e) poticaji za poljoprivredu, f)
  kapitalna ulaganja, g) ostalo'; st. 3: 'U izuzetnim okolnostima Vlada može operativnim planovima i odlukama o plaćanjima
  utvrditi drugačiju listu prioriteta.'
* Zakon o proračunima u Županiji Zapadnohercegovačkoj (30/20, 41/23, 12/25, 8/26) čl. 50 st. 2: 'Plaćanje obveza temeljem
  duga prioritetna je obveza Županije, grada, općine i izvanproračunskog korisnika'; st. 3: 'Ostali prioriteti plaćanja
  utvrđuju se zakonom odnosno odlukama o izvršavanju proračuna/financijskog plana.' Only the other priorities are left to
  the execution law.
* FBiH Zakon o dugu, zaduživanju i garancijama (Službene novine Federacije BiH 45/25) čl. 30 st. 3: 'Dospjele obaveze za
  servisiranje duga Federacije u izvršavanju budžeta imaju prioritet plaćanja u odnosu na sve druge rashode i izdatke';
  st. 4: the rule applies 'na odgovarajući način' to cantons.

**Priority between the two cantonal laws.** Each claims it: čl. 102 of the budget law ('U slučaju da su odredbe drugih
zakona i propisa u suprotnosti s ovim Zakonom, primjenjivat će se ovaj Zakon') and čl. 63 st. 1 of the execution law ('U
slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Proračuna … koje su u suprotnosti s ovim Zakonom,
primjenjivat će se odredbe ovog Zakona'). The clauses cancel out, so nothing is settled, whatever the dates (čl. 50 st. 2
is in the wording of 8/26, in force 17. 4. 2026; the execution law is in force since 23. 12. 2025). The debt law is of another legal order.

**The reading.** St. 3 allows a list different from that of st. 2, whose first place is the debt, without keeping that
place. A Government that keeps the debt first and reorders the rest breaches nothing (`no_clash_if_debt_stays_first`).
-/

namespace BihLaw.Findings.Bih1583CrossCheck

open BihLaw

/-- The items of čl. 14 st. 2 a) to g). -/
inductive Item where
  | debt | wages | social | transfers | farming | capital | other
  deriving DecidableEq, Repr

/-- The place of each in the list of st. 2. -/
def Item.place : Item → Nat
  | .debt => 0 | .wages => 1 | .social => 2 | .transfers => 3 | .farming => 4 | .capital => 5 | .other => 6

/-- The canton's payments while the 2026 budget is executed. -/
structure Case where
  /-- Obligations under the canton's debt are due. -/
  debtDue : Bool
  deriving DecidableEq, Repr

/-- The list of priorities the Government sets in operational plans and payment decisions: the place of each item. -/
abbrev PriorityList := Item → Nat

/-- The debt is paid before everything else. -/
def DebtFirst (l : PriorityList) : Prop := ∀ i, i ≠ .debt → l .debt < l i

def executionLaw : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
    gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 14 st. 3" }

def budgetLaw : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 50 st. 2" }

/-- 'U izuzetnim okolnostima': nothing in the law says which. -/
def exceptional : OpenTerm Case :=
  { term := "U izuzetnim okolnostima", source := executionLaw
    decidedBy := "Vlada Županije Zapadnohercegovačke"
    why := "The law names no circumstances and no criteria." }

/-- Execution law čl. 14 st. 3, with its priority clause čl. 63 st. 1 (over 'drugi zakoni i propisi' on the execution of
the budget). Allowed: any list that puts some two items in another order than st. 2. -/
def otherList : Norm Case PriorityList :=
  { source := executionLaw
    enacted := 20251223
    scope := fun c => exceptional.Holds c
    overrides := fun src => src.act ≠ executionLaw.act
    deontic := .permission fun _ l => ∃ i j : Item, i.place < j.place ∧ l j < l i }

/-- Budget law čl. 50 st. 2, with its priority clause čl. 102. Condition: debt obligations are due for payment. -/
def debtPriority : Norm Case PriorityList :=
  { source := budgetLaw
    enacted := 20260417
    scope := fun c => c.debtDue = true
    overrides := fun src => src.act ≠ budgetLaw.act
    deontic := .duty fun _ l => DebtFirst l }

/-- FBiH debt law čl. 30 st. 3, applied to cantons by st. 4. Condition: 'dospjele obaveze'. -/
def federalDebtPriority : Norm Case PriorityList :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 45/25", article := "čl. 30 st. 3, 4" }
    enacted := 20250626
    scope := fun c => c.debtDue = true
    deontic := .duty fun _ l => DebtFirst l }

/-- Debt due, in circumstances the Government holds exceptional. -/
def witness : Case := ⟨true⟩

/-- Wages before the debt, the rest as in st. 2. -/
def wagesFirst : PriorityList
  | .debt => 1
  | .wages => 0
  | i => i.place

theorem wagesFirst_allowed : ∃ i j : Item, i.place < j.place ∧ wagesFirst j < wagesFirst i :=
  ⟨.debt, .wages, by decide, by decide⟩

theorem wagesFirst_unlawful : ¬ DebtFirst wagesFirst :=
  fun h => absurd (h .wages (by decide)) (by decide)

/-- Neither cantonal law is settled over the other: each says it is the one to apply. -/
theorem unsettled : ¬ Settled otherList debtPriority ∧ ¬ Settled debtPriority otherList :=
  ⟨fun h => h.2 .express (Or.inr ⟨by simp [debtPriority, otherList, executionLaw, budgetLaw], rfl, rfl⟩),
   fun h => h.2 .express (Or.inr ⟨by simp [debtPriority, otherList, executionLaw, budgetLaw], rfl, rfl⟩)⟩

/-- In circumstances the Government holds exceptional and with debt due, the execution law lets it put wages before the
debt; čl. 50 st. 2 of the budget law keeps the debt first. -/
theorem conflict (h : Determined [exceptional] witness) : GenuineConflict otherList debtPriority :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (h exceptional (by simp)), Norm.applies_of_no_exceptions rfl rfl,
      wagesFirst, wagesFirst_allowed, wagesFirst_unlawful⟩,
    unsettled⟩

/-- The same list against the federal debt law. No clause of the debt law gives way, and čl. 63 st. 1 cannot reach
another legal order. -/
theorem conflict_federal (h : Determined [exceptional] witness) :
    GenuineConflict otherList federalDebtPriority :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (h exceptional (by simp)), Norm.applies_of_no_exceptions rfl rfl,
      wagesFirst, wagesFirst_allowed, wagesFirst_unlawful⟩,
    unsettled_of_order_ne (by simp [otherList, federalDebtPriority, executionLaw]) (fun h => h) (fun h => h)⟩

/-- Control: if st. 3 is read to allow only another order of the items after the debt, nothing collides. -/
def otherListAfterDebt : Norm Case PriorityList :=
  { otherList with
    deontic := .permission fun _ l => DebtFirst l ∧ ∃ i j : Item, i.place < j.place ∧ l j < l i }

theorem no_clash_if_debt_stays_first :
    ¬ GenuineConflict otherListAfterDebt debtPriority ∧ ¬ GenuineConflict otherListAfterDebt federalDebtPriority :=
  ⟨fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha.1, fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha.1⟩

end BihLaw.Findings.Bih1583CrossCheck
