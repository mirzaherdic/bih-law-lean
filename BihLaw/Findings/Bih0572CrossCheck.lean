import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0572, cross-check (MH-623)

Second formalization, written without reading `BihLaw.Findings.Bih0572` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-623 and the text in
`corpus/fbih/zakon-o-racunovodstvu-i-reviziji-u-federaciji-bosne-i-hercegovine/` (Službene novine Federacije BiH
15/21).

**The texts** (Zakon o računovodstvu i reviziji u FBiH, 15/21).

* čl. 3 st. 1: the law applies to profit legal persons founded under the Federation's regulations (and others).
* čl. 5 st. 1: legal persons "razvrstavaju se na mikro, mala, srednja i velika", by revenue, average business assets
  and average number of employees. st. 10: average assets = (net book value at the start + at the end) / 2; average
  employees = the sum of employees at the end of each month / the number of months. The model keeps the sums and the
  months, so the limits are compared without division.
* st. 3 (micro): "ne prelaze granične vrijednosti najmanje dva od sljedećih kriterija": assets "do 350.000,00 KM",
  revenue "do 700.000,00 KM", employees "do devet".
* st. 4 (small): the same with "do 4.000.000,00 KM", "do 8.000.000,00 KM", "do 49".
* st. 5 (medium): "prelaze dva kriterija iz stava (4) ovog člana, ali ne prelaze granične vrijednosti najmanje dva od"
  "do 20.000.000,00 KM", "do 40.000.000,00 KM", "do 249".
* st. 6: "U srednja pravna lica razvrstavaju se i ona koja prelaze graničnu vrijednost jednog od kriterija iz stava (7)
  ovog člana." Read narrowly as exactly one (those that exceed two are large under st. 7); the witness exceeds one.
* st. 7 (large): "prelaze granične vrijednosti najmanje dva od": assets "20.000.000,00 KM", revenue
  "40.000.000,00 KM", employees "249".
* st. 8: banks and the other financial organisations listed are large "neovisno od kriterija iz st. (3), (4), (5), (6)
  i (7)". Read as taking them out of the other classes (this only narrows the permission below).
* čl. 57 st. 2: "Obaveznoj reviziji podliježu finansijski izvještaji … pravnih lica razvrstanih u velika i srednja
  pravna lica." A duty: the statements are audited.
* čl. 57 st. 7: "Pravna lica koja se razvrstavaju, u skladu sa članom 5. ovog zakona u mikro i mala, mogu odlučiti da
  se revizija njihovih finansijskih izvještaja vrši u skladu sa odredbama ovog zakona." A permission to choose: such a
  legal person may decide whether its statements are audited, so it may leave them unaudited.

**The collision.** Neither st. 6 nor any other paragraph of čl. 5 takes a legal person that st. 6 puts in the medium
class out of st. 3 or 4: st. 5 requires exceeding two small-class limits, st. 6 does not. A company with average
assets above 20.000.000 KM, revenue up to 700.000 KM and up to nine employees is micro (revenue and employees), small
(the same) and medium (st. 6: one large-class limit exceeded). čl. 57 st. 2 requires the audit, st. 7 lets it decide
against one.

**Reading.** If čl. 5 st. 1 ('razvrstavaju se na mikro, mala, srednja i velika') were read as a partition with st. 6
prevailing over st. 3 and 4, the company would be medium only and there would be no collision; the text gives no
such priority ('izuzetno', 'neovisno od' appear only in st. 2 and 8), which is the defect the claim states.

**Priority.** One act and legal order: posterior cannot apply. The audit duty's conditions (medium or large) and the
permission's (micro or small) cross: a large company is not micro or small, a micro company with small figures is
not medium or large (`unsettled_within_act_of_incomparable`). No paragraph says it prevails.

Amounts are in fening (1 KM = 100 fening).
-/

namespace BihLaw.Findings.Bih0572CrossCheck

open BihLaw

/-- A legal person on the day its financial statements for a business year are made (čl. 5 st. 1, 9). -/
structure Situation where
  /-- a legal person under the law (čl. 3) -/
  underAct : Bool
  /-- a bank or another financial organisation of čl. 5 st. 8 -/
  financial : Bool
  /-- net book value of business assets at the start plus at the end of the period, fening (st. 10) -/
  assetsSum : Nat
  /-- total annual revenue, fening -/
  revenue : Nat
  /-- sum of the employees at the end of each month, including those outside the Federation (st. 10) -/
  employeesSum : Nat
  /-- number of months in the period (st. 10) -/
  months : Nat
  deriving Repr, DecidableEq

/-- Whether the statements are audited. -/
structure Conduct where
  audited : Bool
  deriving Repr, DecidableEq

/-- Average assets "do" `km` KM. -/
def assetsUpTo (s : Situation) (km : Nat) : Bool := decide (s.assetsSum ≤ 2 * (km * 100))

/-- Revenue "do" `km` KM. -/
def revenueUpTo (s : Situation) (km : Nat) : Bool := decide (s.revenue ≤ km * 100)

/-- Average employees "do" `n`. -/
def employeesUpTo (s : Situation) (n : Nat) : Bool := decide (s.employeesSum ≤ n * s.months)

def atLeastTwo (a b c : Bool) : Bool := (a && b) || (a && c) || (b && c)

def exactlyOne (a b c : Bool) : Bool := (a && !b && !c) || (!a && b && !c) || (!a && !b && c)

/-- čl. 5 st. 3. -/
def micro (s : Situation) : Bool :=
  !s.financial && atLeastTwo (assetsUpTo s 350000) (revenueUpTo s 700000) (employeesUpTo s 9)

/-- čl. 5 st. 4. -/
def small (s : Situation) : Bool :=
  !s.financial && atLeastTwo (assetsUpTo s 4000000) (revenueUpTo s 8000000) (employeesUpTo s 49)

/-- The limits of čl. 5 st. 7 exceeded. -/
def exceedsLarge (s : Situation) : Bool × Bool × Bool :=
  (!assetsUpTo s 20000000, !revenueUpTo s 40000000, !employeesUpTo s 249)

/-- čl. 5 st. 5 and st. 6. -/
def medium (s : Situation) : Bool :=
  !s.financial &&
    ((atLeastTwo (!assetsUpTo s 4000000) (!revenueUpTo s 8000000) (!employeesUpTo s 49) &&
        atLeastTwo (assetsUpTo s 20000000) (revenueUpTo s 40000000) (employeesUpTo s 249)) ||
      exactlyOne (exceedsLarge s).1 (exceedsLarge s).2.1 (exceedsLarge s).2.2)

/-- čl. 5 st. 7 and st. 8. -/
def large (s : Situation) : Bool :=
  s.financial || atLeastTwo (exceedsLarge s).1 (exceedsLarge s).2.1 (exceedsLarge s).2.2

def zrr (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 15/21", article }

/-- čl. 57 st. 2. Conditions: a legal person under the law "razvrstan[o] u velika i srednja pravna lica". Duty: its
financial statements "[o]baveznoj reviziji podliježu". -/
def mandatoryAudit : Norm Situation Conduct :=
  { source := zrr "čl. 57 st. 2"
    scope := fun s => s.underAct = true ∧ (large s || medium s) = true
    deontic := .duty fun _ c => c.audited = true }

/-- čl. 57 st. 7. Conditions: a legal person under the law that "se razvrstava[ju] … u mikro i mala". Permission: it
"mo[že] odlučiti" whether its statements are audited, either way. -/
def optionalAudit : Norm Situation Conduct :=
  { source := zrr "čl. 57 st. 7"
    scope := fun s => s.underAct = true ∧ (micro s || small s) = true
    deontic := .permission fun _ _ => True }

/-- The witness: a non-financial company under the law over twelve months, with assets of 25.000.000 KM at the start
and at the end (average 25.000.000 KM), revenue 600.000 KM and five employees each month. -/
def witness : Situation :=
  { underAct := true, financial := false, assetsSum := 2 * 2500000000, revenue := 60000000,
    employeesSum := 60, months := 12 }

theorem witness_classes : micro witness = true ∧ small witness = true ∧ medium witness = true ∧
    large witness = false := by decide

theorem collide : Collide optionalAudit mandatoryAudit witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ⟨false⟩, trivial, ?_⟩
  show ¬ (false = true)
  decide

/-- A large company (assets 30.000.000 KM, revenue 50.000.000 KM, 300 employees): under the duty, not the permission. -/
def largeCo : Situation :=
  { underAct := true, financial := false, assetsSum := 2 * 3000000000, revenue := 5000000000,
    employeesSum := 3600, months := 12 }

/-- A micro company (assets 100.000 KM, revenue 200.000 KM, two employees): under the permission, not the duty. -/
def microCo : Situation :=
  { underAct := true, financial := false, assetsSum := 2 * 10000000, revenue := 20000000,
    employeesSum := 24, months := 12 }

theorem unsettled : ¬ Settled optionalAudit mandatoryAudit ∧ ¬ Settled mandatoryAudit optionalAudit :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := microCo) ⟨rfl, by decide⟩
      (show ¬ (microCo.underAct = true ∧ (large microCo || medium microCo) = true) by decide))
    (not_moreSpecific_of (t := largeCo) ⟨rfl, by decide⟩
      (show ¬ (largeCo.underAct = true ∧ (micro largeCo || small largeCo) = true) by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A non-financial company with average assets of 25.000.000 KM, revenue of 600.000 KM and five employees is micro
(čl. 5 st. 3: revenue and employees within the limits), small (st. 4, likewise) and medium (st. 6: it exceeds one
limit of st. 7, the assets). čl. 57 st. 7 lets it decide against an audit; čl. 57 st. 2 requires one. Same act, the
conditions cross, no priority clause. -/
theorem conflict : GenuineConflict optionalAudit mandatoryAudit :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0572CrossCheck
