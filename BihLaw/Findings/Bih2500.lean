import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2500 (rejected): when the Bosansko-podrinjski kanton must repay short-term debt for a cash-flow deficit

Formalized in MH-1866.

"E": Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu (13/25, 1/26), in force 29. 12. 2025:
* čl. 54 st. 2: 'Краткорочни дуг настао задужењем ради привременог финансирања дефицита насталог из готовинског тока отплатиће се у периоду
  од једне године …'
* čl. 53 st. 1: 'Кантон се може задужити … у сврхе, на начин, под условима и у обиму прописаном Законом о дугу, задуживању и гаранцијама у
  Федерацији Босне и Херцеговине.' St. 3: debt not incurred so is not the canton's debt. Čl. 54 st. 1: short-term borrowing for the purposes of that law.

"D": Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (45/25), in force 26. 6. 2025, binding cantons (čl. 1 st. 1):
* čl. 10 st. 1: 'Kratkoročni dug nastao radi finansiranja budžetskog deficita proizašlog iz gotovinskog toka mora se otplatiti u fiskalnoj godini u
  kojoj je zaduženje i nastalo …'
The FBiH budgets law says the same since 6/26 (čl. 69 st. 2, for cantons through čl. 71).

**Nothing collides.** Both are duties to repay, each with a last day. A debt repaid by 31 December of the year in which it arose meets both
(`meets_both`, `not_genuine`). Čl. 54 st. 2 does not say that the debt may stay out for a year whatever other law says, and čl. 53 st. 1 and 3 send to the
conditions of D. MH-1860 read the same words of the Federation's law for 2025 (7/25 čl. 46 st. 1) so: its finding BIH-2481 rests on another
provision, čl. 44 st. 7, which allows treasury bills due 's dospijećem u narednoj fiskalnoj godini'. E has no such provision.

**The reading not taken**: st. 2 also allows repayment at any time within the year. Then the two would conflict (`genuine_if_permission`), but only if that
permission were free of the conditions of čl. 53 st. 1 (`apart_if_federal_conditions`).

The ceilings (5% in E, 15% in D) are separate duties and both can be kept.

Situation: one short-term borrowing of the canton. Conduct: the day on which it is repaid.
-/

namespace BihLaw.Findings.Bih2500

open BihLaw

/-- A short-term borrowing of the canton. -/
structure Borrowing where
  /-- the day on which the debt arose -/
  day : Date
  valid : day.Valid
  /-- for a deficit from the cash flow -/
  cashFlowDeficit : Bool

def eSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26", article := "čl. 54 st. 2" }

/-- Repaid on a day from the borrowing on, not later than one year after it. -/
def WithinOneYear (b : Borrowing) (d : Date) : Prop := d.Valid ∧ b.day ≤ d ∧ d.key ≤ b.day.key + 10000

/-- E čl. 54 st. 2 (quoted above). Conditions: short-term debt of the canton for the cash-flow deficit, arisen in the fiscal year 2026 (čl. 4).
Compliant: repaid within one year. -/
def withinOneYear : Norm Borrowing Date :=
  { source := eSource
    enacted := 20251229
    scope := fun b => b.cashFlowDeficit = true ∧ b.day.year = 2026
    overrides := fun src => src.act ≠ "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu"
    deontic := .duty WithinOneYear }

/-- D čl. 10 st. 1 (quoted above). Conditions: short-term debt for the cash-flow deficit, arisen since D is in force. Compliant: repaid in the
fiscal year in which it arose. -/
def sameYear : Norm Borrowing Date :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/25", article := "čl. 10 st. 1" }
    enacted := 20250626
    scope := fun b => b.cashFlowDeficit = true ∧ (⟨2025, 6, 26⟩ : Date) ≤ b.day
    deontic := .duty fun b d => d.year = b.day.year }

/-- Repayment on 31 December of the year in which the debt arose meets both time limits. -/
theorem meets_both (b : Borrowing) :
    WithinOneYear b ⟨b.day.year, 12, 31⟩ ∧ (⟨b.day.year, 12, 31⟩ : Date).year = b.day.year := by
  obtain ⟨_, h2, _, h4⟩ := b.valid
  have h5 := Date.daysIn_le b.day.year b.day.month
  refine ⟨⟨⟨(by decide : 1 ≤ 12), Nat.le_refl 12, (by decide : 1 ≤ 31), Nat.le_refl 31⟩, ?_, ?_⟩, rfl⟩
  · show b.day.year * 10000 + b.day.month * 100 + b.day.day ≤ b.day.year * 10000 + 12 * 100 + 31
    omega
  · show b.day.year * 10000 + 12 * 100 + 31 ≤ b.day.year * 10000 + b.day.month * 100 + b.day.day + 10000
    omega

theorem no_collision (b : Borrowing) : ¬ Collide withinOneYear sameYear b :=
  fun h => h.2.2 _ (meets_both b)

/-- The two duties are in no genuine conflict: every such debt can be repaid in time for both. -/
theorem not_genuine : ¬ GenuineConflict withinOneYear sameYear := fun ⟨b, h⟩ => no_collision b h.1

/-- A loan of September 2026. -/
def loan : Borrowing := { day := ⟨2026, 9, 15⟩, valid := by decide, cashFlowDeficit := true }

/-- The reading not taken: st. 2 allows repayment on any day of the year after the borrowing. A loan of September 2026 repaid in May 2027 would
then be allowed by the canton and forbidden by D. -/
theorem genuine_if_permission : GenuineConflict { withinOneYear with deontic := .permission WithinOneYear } sameYear :=
  ⟨loan,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      ⟨⟨2027, 5, 15⟩, ⟨by decide, by decide, by decide⟩, show ¬ (2027 = 2026) by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Even so, a permission under the conditions of D, as čl. 53 st. 1 has it, collides with nothing. -/
theorem apart_if_federal_conditions (b : Borrowing) :
    ¬ Collide { withinOneYear with deontic := .permission fun b d => WithinOneYear b d ∧ d.year = b.day.year } sameYear b :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp.2

end BihLaw.Findings.Bih2500
