import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2443 (rejected): floor of a Bosansko-podrinjski police officer's basic salary: 50 % of the average net salary (KU čl. 32 st. 2–3) vs 70 %, with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 6 st. 3–4)

Formalized in MH-1838. The canton's decree has the same floor (BIH-2421). The agreement has what the decree has not: a clause that gives way to the better right.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"):
* čl. 32 st. 1: 'Osnovna plaća utvrđuje se množenjem osnovice za plaću iz člana 31. ovog Kolektivnog ugovora i boda za obračun plaće sa utvrđenim koeficijentom
  platnog razreda.'
* čl. 32 st. 3: 'U slučaju da množenjem utvrđene osnovice za obračun plaće i pripadajućeg koeficijenta platnog razreda osnovna plaća iznosi manje od 50% prosječne
  plaće iz stava (2) ovog člana, uposleniku se isplaćuje plaća u skladu sa osnovnom plaćom utvrđenom u navedenom postotku.'
* čl. 3 st. 2: 'Ako je neko pravo iz radnog odnosa različito uređeno drugim propisima i drugim aktima koji regulišu radno-pravne odnose za uposlenike se
  primjenjuje najpovoljnije pravo.'
* čl. 71 st. 1 and 3, 73: applied from 1. 2. 2026 to 31. 12. 2026 and, without a new agreement, at most 90 days more.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: the pay of cantonal police officers 'utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog zakona i biti usklađen sa
  članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 6 st. 4: 'U slučaju da množenjem utvrđene osnovice i pripadajućeg koeficijenta osnovna plaća iznosi manje od 70 % od prosječne plaće, policijskom službeniku
  će se isplatiti plaća u navedenom postotku.'

**Why nothing is left.** The federal rule can only collide where it gives the officer 70 %, and there it always gives more than the agreement (the 50 %, or a product below
70 %). For that case the agreement's own čl. 3 st. 2 says that the better right of the other act is applied. So the agreement does not order the smaller sum
(`not_genuine_floor`, `not_genuine_product`). This is the rule of `docs/method/conflicts.md`, "A collective agreement against a law": where the law gives more than the
agreement, nothing collides. The clause fails only in the other direction, where it would put the agreement before a law that gives less (BIH-2441, 2442, 2444, 2450).

**What the rejection rests on.** Čl. 3 st. 2 speaks of a right 'uređeno drugim propisima … koji regulišu radno-pravne odnose'. If the federal čl. 6 is no such right of a cantonal
officer, only an order to the canton on what to write, the clause may not reach it; but then the officer is owed no 70 % either, and the payment, the conduct modelled here, is
under one order only. Without the clause the two would collide, if both open terms are determined so (`collide_without_clause`); that is the decree's case.

Modelling choices: as in BIH-2421. Amounts in 1/10 000 KM: base (KM) x point (hundredths) x coefficient (hundredths). Conduct: the basic salary paid.
-/

namespace BihLaw.Findings.Bih2443

open BihLaw

/-- One month's pay data of a full-time officer on a post of the own rank, for a month in which the agreement applies. -/
structure Month where
  /-- the latest published average net salary in the Federation, in KM -/
  average : Nat
  /-- 'osnovica', in KM -/
  base : Nat
  /-- 'bod za obračun plaće', in hundredths -/
  point : Nat
  /-- the coefficient of the rank, in hundredths (KU čl. 34) -/
  coefficient : Nat
  deriving Repr

/-- Base times point times coefficient, in 1/10 000 KM. -/
def product (m : Month) : Nat := m.base * m.point * m.coefficient

/-- `p` % of the average net salary, in 1/10 000 KM. -/
def percent (p : Nat) (m : Month) : Nat := p * 100 * m.average

def agreementAct : String := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw, act := agreementAct,
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def federalAct : String := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := federalAct, gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 31 st. 1. Held to be met when the agreement is a 'kantonalni propis' that sets the officers' pay. -/
def cantonalRule : OpenTerm Month :=
  { term := "utvrdit će se kantonalnim propisom"
    source := federalSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a collective agreement the cantonal Government concludes as employer is a cantonal regulation" }

/-- FBiH čl. 31 st. 1. Held to be met when the alignment covers the figure (the floor of 70 %), not only the elements. -/
def alignedInFigures : OpenTerm Month :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := federalSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only with the same figures, or also with the same elements and other figures" }

/-- FBiH čl. 6 st. 4 with čl. 31 st. 1 (quoted above): the 70 % is paid.

Conditions encoded: the agreement is a cantonal rule and 'usklađen' covers the figure (open terms); the product is below 70 % of the average. -/
def federalFloorPaid : Norm Month Nat :=
  { source := federalSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun m => cantonalRule.Holds m ∧ alignedInFigures.Holds m ∧ product m < percent 70 m
    deontic := .duty fun m c => c = percent 70 m }

/-- KU čl. 3 st. 2 (quoted above): the federal rule gives the officer the 70 %, which is more than the agreement gives in the same case. -/
def betterRight : Exception Month :=
  { source := agreementSource "čl. 3 st. 2"
    holds := fun m => federalFloorPaid.applies m ∧ (percent 50 m < percent 70 m ∨ product m < percent 70 m) }

/-- KU čl. 32 st. 3 (quoted above): the 50 % is paid. Condition: the product is below 50 % of the average; čl. 3 st. 2 as an exception. -/
def agreementFloorPaid : Norm Month Nat :=
  { source := agreementSource "čl. 32 st. 3"
    enacted := 20260204
    scope := fun m => product m < percent 50 m
    exceptions := [betterRight]
    deontic := .duty fun m c => c = percent 50 m }

/-- KU čl. 32 st. 1 (quoted above): the basic salary is the product. St. 3 and čl. 3 st. 2 are its exceptions. -/
def agreementProduct : Norm Month Nat :=
  { source := agreementSource "čl. 32 st. 1"
    enacted := 20260204
    scope := fun _ => True
    exceptions := [betterRight, { source := agreementSource "čl. 32 st. 3", holds := fun m => product m < percent 50 m }]
    deontic := .duty fun m c => c = product m }

/-- The federal rule never applies without giving more than the agreement. -/
theorem better_of_federal (m : Month) (h : federalFloorPaid.applies m) : betterRight.holds m :=
  ⟨h, Or.inr h.1.2.2⟩

/-- **The rejection**, below 50 %: wherever the federal 70 % is owed, the agreement's own clause leaves the 50 % unapplied. -/
theorem not_genuine_floor : ¬ GenuineConflict agreementFloorPaid federalFloorPaid :=
  fun ⟨m, hc, _⟩ => hc.1.2 betterRight (List.mem_singleton.2 rfl) (better_of_federal m hc.2.1)

/-- **The rejection**, between 50 % and 70 %: the same for the product. -/
theorem not_genuine_product : ¬ GenuineConflict agreementProduct federalFloorPaid :=
  fun ⟨m, hc, _⟩ => hc.1.2 betterRight (by simp [agreementProduct]) (better_of_federal m hc.2.1)

/-- The agreement's floor without its čl. 3 st. 2. -/
def floorWithoutClause : Norm Month Nat := { agreementFloorPaid with exceptions := [] }

/-- Control: without the clause the two orders to pay collide whenever the product is below 50 % of the average, as in BIH-2421. -/
theorem collide_without_clause (m : Month) (h : Determined [cantonalRule, alignedInFigures] m) (hp : product m < percent 50 m) :
    Collide floorWithoutClause federalFloorPaid m := by
  have hlt : percent 50 m < percent 70 m := by
    unfold percent at hp ⊢
    omega
  refine ⟨Norm.applies_of_no_exceptions rfl hp,
    Norm.applies_of_no_exceptions rfl ⟨h cantonalRule (by simp), h alignedInFigures (by simp), Nat.lt_trans hp hlt⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  have e₁ : c = percent 50 m := h₁
  have e₂ : c = percent 70 m := h₂
  omega

/-- The lowest rank in 2026: policajac (2,70), base 450 KM, point 1,03 (budget law 13/25, 1/26 čl. 35), with the highest monthly average published to October, 1.757 KM
(Federal Institute for Statistics, as `documentation/leads/mh-1836-federal-police-pay-base.md` reports it; not in `corpus/`). -/
def month2026 : Month := { average := 1757, base := 450, point := 103, coefficient := 270 }

/-- In that month the product (1.251,45 KM) is above 70 % of the average (1.229,90 KM): neither floor is reached. -/
theorem no_case_2026 : percent 70 month2026 ≤ product month2026 := by decide

end BihLaw.Findings.Bih2443
