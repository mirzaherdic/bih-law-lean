import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1548 (rejected): the budget that pays the municipal attorneys of Županija Posavska: the canton's (attorney's office law čl. 36 st. 1, pay law čl. 3) and the municipality's (FBiH 45/10 čl. 58)

Decided in MH-1074.

Županija Posavska:
* Zakon o pravobraniteljstvu (4/21, 11/25) čl. 36 st. 1: 'Sredstva za rad Županijskog odnosno gradskog/općinskog pravobraniteljstva osiguravaju se
  u proračunu Županije.' Čl. 7 st. 4: the council's founding decision sets, among others, the 'način osiguranja sredstava za rad
  pravobraniteljstva'.
* Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske (9/23, 2/25) čl. 3: the funds for the pay of, among others, the municipal
  attorneys 'planiraju se i osiguravaju u Proračunu Županije'.

FBiH Zakon o plaćama i naknadama u organima vlasti (45/10, 111/12, 20/17) čl. 58: 'Finansijska sredstva za plaće i naknade i druga primanja
zaposlenih u organima vlasti kantona, općine i grada, planiraju se i osiguravaju u budžetu kantona, općine i grada.' Read, in favour of the
candidate, as each in its own budget, and the municipal attorney's office as a municipal body (`BihLaw/Findings/Bih1549.lean`).

Why the two are compatible: no text says that the salary may appear in one budget only, or that the canton must pay the attorney directly. The
canton can plan the whole sum as a transfer to the municipality, and the municipality the same sum as the attorney's pay. FBiH law knows this way:
'transferi i grantovi od viših nivoa vlasti' are income of a municipality (Zakon o principima lokalne samouprave 49/06, 51/09 čl. 37 b)), 'tekući
transferi' an expense and 'transferi' an income of a budget (Zakon o budžetima u Federaciji BiH čl. 11).
-/

namespace BihLaw.Findings.Bih1548

/-- The pay of a municipal attorney for one budget year. -/
structure Pay where
  /-- An attorney's office in Županija Posavska. -/
  inPosavina : Bool
  /-- The office is a body of the municipality or city. -/
  localBody : Bool
  /-- The pay due for the year, in fening. -/
  due : Nat
  deriving Repr

/-- What the two budgets plan for that pay, in fening. -/
structure Budgets where
  /-- The canton's budget: paid by the canton directly to the attorney. -/
  cantonDirect : Nat
  /-- The canton's budget: a transfer to the municipality for the attorney's pay. -/
  cantonTransfer : Nat
  /-- The municipality's budget: the attorney's pay. -/
  localPay : Nat
  deriving DecidableEq, Repr

/-- The salary is paid once, and the municipality spends the transfer on it. Put into both duties, so that a plan that pays twice honours
neither. -/
def PaidOnce (s : Pay) (b : Budgets) : Prop :=
  b.cantonDirect + b.localPay = s.due ∧ b.cantonTransfer ≤ b.localPay

def cantonalSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o pravobraniteljstvu",
    gazette := "Narodne novine Županije Posavske 4/21, 11/25", article := "čl. 36 st. 1" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 58" }

/-- Attorney's office law čl. 36 st. 1 with pay law čl. 3: the funds for the whole pay are in the canton's budget, whether as a direct payment or
as a transfer. -/
def cantonal : Norm Pay Budgets :=
  { source := cantonalSource
    enacted := 20210327
    scope := fun s => s.inPosavina = true
    deontic := .duty fun s b => PaidOnce s b ∧ s.due ≤ b.cantonDirect + b.cantonTransfer }

/-- 45/10 čl. 58, read as each level in its own budget: the whole pay is planned in the municipality's budget. -/
def federal : Norm Pay Budgets :=
  { source := federalSource
    enacted := 20100730
    scope := fun s => s.localBody = true
    deontic := .duty fun s b => PaidOnce s b ∧ s.due ≤ b.localPay }

/-- The candidate's reading: the canton pays the attorney directly out of its own budget. No provision says so. -/
def cantonalLiteral : Norm Pay Budgets :=
  { cantonal with deontic := .duty fun s b => PaidOnce s b ∧ b.cantonDirect = s.due }

/-- The municipal attorney of Odžak; the amount is invented. -/
def witness : Pay := { inPosavina := true, localBody := true, due := 3600000 }

/-- Only on that reading do the two collide. -/
theorem literal_genuine : GenuineConflict cantonalLiteral federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro b ⟨⟨h₁, h₂⟩, ⟨_, h₃⟩⟩
  have h₁ : b.cantonDirect + b.localPay = 3600000 ∧ b.cantonTransfer ≤ b.localPay := h₁
  have h₂ : b.cantonDirect = 3600000 := h₂
  have h₃ : 3600000 ≤ b.localPay := h₃
  omega

/-- Why rejected: whatever the pay is, the canton plans it as a transfer and the municipality as the attorney's pay. Both laws are honoured and the
salary is paid once. -/
theorem compatible (s : Pay) : ¬ Collide cantonal federal s := by
  intro ⟨_, _, h⟩
  refine h ⟨0, s.due, s.due⟩ ⟨⟨⟨?_, Nat.le_refl _⟩, ?_⟩, ⟨⟨?_, Nat.le_refl _⟩, Nat.le_refl _⟩⟩
  · exact Nat.zero_add _
  · exact Nat.le_of_eq (Nat.zero_add _).symm
  · exact Nat.zero_add _

theorem not_genuine : ¬ GenuineConflict cantonal federal :=
  fun ⟨s, h, _⟩ => compatible s h

end BihLaw.Findings.Bih1548
