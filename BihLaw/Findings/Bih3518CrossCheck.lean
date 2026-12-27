import BihLaw.Defeasible

/-!
# BIH-3518, second formalization (MH-2511)

Written from the claim and the articles alone, before the first module was opened. Read: Zakon o plaćama i naknadama u organima vlasti
Bosansko-podrinjskog kantona Goražde čl. 1–18, 39–41, 48–52; Ustav Bosansko-podrinjskog kantona Goražde čl. 20–27.

**Is the flat payment a 'naknada poslanicima'?** Čl. 26 defines no term. The payment is a constant monthly sum for every deputy, due
without proof of cost, and the law puts it in the chapter 'Plaće i naknade izabranih zvaničnika …'; a deputy who does not hold the
office professionally has no salary (čl. 7), so it is the regular money the office brings. It is therefore read as one. If 'naknada'
meant only pay for the work, not a sum for costs, čl. 26 would not reach it: `no_conflict_if_costs_excluded`.

**Is it enough that a law creates the right?** Čl. 26 says the 'naknada' is set by law and is neither raised nor lowered in the term; what
is raised or lowered is an amount, so the amount is what the law must set. A law that leaves the amount wholly to a committee, with no
base, ceiling or criterion, does not set it.
-/

namespace BihLaw.Findings.Bih3518CrossCheck

inductive Payment where
  /-- 'stalno mjesečno novčano primanje (paušal)', čl. 8 st. 1 -/
  | flatPayment
  /-- salary of a deputy who holds the office professionally, čl. 7, 9 -/
  | salary
  /-- repayment of a cost actually incurred, e.g. čl. 17, 18 -/
  | repaidCost
  deriving DecidableEq

structure Situation where
  /-- the recipient is a deputy of the Assembly of Bosansko-podrinjski kanton ('izabrani zvaničnik', čl. 2 tač. a) -/
  deputyBPK : Bool
  payment : Payment
  deriving DecidableEq

/-- The act that sets the amount. -/
inductive Instrument where
  | cantonalLaw
  | committeeDecision
  | governmentDecree
  deriving DecidableEq

/-- How the amount is set and handled. -/
structure Conduct where
  setBy : Instrument
  /-- changed during the term otherwise than to follow the cost of living -/
  changedInTerm : Bool
  deriving DecidableEq

/-- Čl. 8: "(1) Izabrani zvaničnici imaju pravo na stalno mjesečno novčano primanje (paušal) na ime povećanih materijalnih troškova u
obavljanju svoje dužnosti. (2) Visinu paušala iz stava (1) ovog člana utvrđuje odlukom Komisija." 'Komisija' is the Assembly's
Komisija za budžet, finansije i administrativna pitanja (čl. 7 st. 2). In force 1. 1. 2022 (čl. 52). -/
def payLaw : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
        act := "Zakon o plaćama i naknadama u organima vlasti Bosansko-podrinjskog kantona Goražde"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 12/21, 13/23, 5/24"
        article := "čl. 8 st. 2" }
    enacted := 20220101
    scope := fun s => s.deputyBPK = true ∧ s.payment = .flatPayment
    deontic := .duty fun _ c => c.setBy = .committeeDecision }

/-- What counts as 'naknada poslanicima': `costs` says whether a lump sum for costs does. -/
def IsCompensation (costs : Bool) : Payment → Prop
  | .flatPayment => costs = true
  | .salary => True
  | .repaidCost => False

/-- Čl. 26: "Naknada poslanicima Skupštine biće utvrđena Zakonom Kantona i neće se povećavati niti smanjivati tokom izbornog
mandata, osim za prilagođavanje troškova života." -/
def constitution (costs : Bool) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution
        act := "Ustav Bosansko-podrinjskog kantona Goražde"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04"
        article := "čl. 26" }
    scope := fun s => s.deputyBPK = true ∧ IsCompensation costs s.payment
    deontic := .duty fun _ c => c.setBy = .cantonalLaw ∧ c.changedInTerm = false }

def witness : Situation := { deputyBPK := true, payment := .flatPayment }

/-- **BIH-3518.** The monthly flat payment of a deputy: čl. 8 st. 2 has its amount set by a decision of the committee, čl. 26 by a law
of the canton. An amount is set by one or the other. A law against the constitution of its own legal order is never settled. -/
theorem conflict : GenuineConflict payLaw (constitution true) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => absurd (Eq.trans (Eq.symm h.1) h.2.1) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If a lump sum for costs were no 'naknada poslanicima', nothing would collide. -/
theorem no_conflict_if_costs_excluded : ¬ GenuineConflict payLaw (constitution false) := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.payment = .flatPayment := ha.1.2
  have h2 : IsCompensation false s.payment := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3518CrossCheck
