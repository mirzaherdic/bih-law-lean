import BihLaw.Findings.Bih4204

/-!
# BIH-4205 (rejected): withdrawn benefits do not take the monthly stay with the spouse or partner (RS house rules of the correctional home 31/12 čl. 103 tač. e, čl. 110; RS juvenile law čl. 151 st. 1 tač. k, čl. 155 st. 1)

Decided in MH-3677, in line with BIH-4213 (MH-3678), which reads the same čl. 110.

* **The house rules**: čl. 103 'Погодности унутар Одјељења су: … е) боравак са брачним или ванбрачним другом у намјенској просторији.' Čl. 110 'Малољетник којем је изречена дисциплинска мјера одузимања погодности – погодности не може користити у
  периоду који је изречен одлуком дисциплинске комисије, …'. Čl. 93 st. 1: for discipline 'могу се примјењивати само мјере предвиђене Законом'. Čl. 102: the head 'може … одобравати' benefits (st. 1), used 'у складу са Законом' (st. 2).
* **The law** čl. 151 st. 1: 'права на: … к) боравак са брачним другом или лицем са којим је засновао ванбрачну заједницу једном мјесечно до три часа насамо у за ту сврху одређеној просторији у оквиру установе'. Čl. 155 st. 1: discipline is a warning
  and 'одузимања додијељених погодности'. Čl. 152 st. 3: the head may grant other benefits.

**Why nothing collides.** Čl. 110 says what follows from a measure already imposed. The measure is the law's, and takes only granted benefits; the month's first stay is a right, not a granted benefit. So čl. 110 does not bar it (`not_genuine`). Čl. 103 tač. e
and 110 keep their field: stays beyond the monthly one (`still_bars`). Without discipline the head's power to approve benefits stops at the right in the same way (`not_genuine_approval`). These are inferences, no clauses: with the stay itself a benefit in
every case, both pairs collide (`conflict_if_stay_itself`, `conflict_approval_if_stay_itself`). For that reading speaks that tač. e has no word like 'чешће' (tač. d) or 'проширено' (tač. đ).
-/

namespace BihLaw.Findings.Bih4205

open Bih4204 (houseRules juvenileLaw)

/-- A juvenile (or a person who has come of age in the home) asks for a stay with the spouse or partner. -/
structure Request where
  /-- the other person is the spouse or the person with whom the juvenile has founded a common-law union -/
  partner : Bool
  /-- stays already had this month -/
  staysThisMonth : Nat
  /-- hours asked for -/
  hours : Nat
  /-- the disciplinary measure of withdrawal of benefits has been imposed and its period is running -/
  benefitsWithdrawn : Bool
  deriving Repr

/-- Whether the stay takes place. -/
abbrev Stay := Bool

/-- What the law gives: the first stay of the month with the partner, up to three hours. -/
def lawGives (s : Request) : Prop := s.partner = true ∧ s.staysThisMonth = 0 ∧ s.hours ≤ 3

/-- Which stays are benefits that can be approved and withdrawn. -/
inductive Item where
  /-- those beyond the right of the law (taken) -/
  | beyondRight
  /-- every stay -/
  | stayItself
  deriving Repr, DecidableEq

def Item.covers : Item → Request → Prop
  | .beyondRight, s => ¬ lawGives s
  | .stayItself, _ => True

/-- Law čl. 151 st. 1 tač. k (quoted above). Complying: the stay takes place. -/
def monthlyStay : Norm Request Stay :=
  { source := juvenileLaw "čl. 151 st. 1 tač. k"
    scope := lawGives
    deontic := .duty fun _ c => c = true }

/-- House rules čl. 103 tač. e with čl. 110 and 93 st. 1 (quoted above). Conditions: the stay is a benefit; the measure is running. Complying: no stay. -/
def noBenefits (i : Item) : Norm Request Stay :=
  { source := houseRules "čl. 103 st. 1 tač. e, čl. 110, čl. 93 st. 1"
    scope := fun s => s.partner = true ∧ i.covers s ∧ s.benefitsWithdrawn = true
    deontic := .duty fun _ c => c = false }

/-- House rules čl. 103 tač. e with čl. 102: without the measure, the head may approve the benefit or not. -/
def mayApprove (i : Item) : Norm Request Stay :=
  { source := houseRules "čl. 102, čl. 103 st. 1 tač. e"
    scope := fun s => s.partner = true ∧ i.covers s ∧ s.benefitsWithdrawn = false
    deontic := .permission fun _ _ => True }

/-- The withdrawal never reaches the stay the law gives, so no situation falls under both. -/
theorem not_genuine : ¬ GenuineConflict monthlyStay (noBenefits .beyondRight) :=
  fun ⟨_, hc, _⟩ => hc.2.1.1.2.1 hc.1.1

/-- Nor does the head's choice whether to approve. -/
theorem not_genuine_approval : ¬ GenuineConflict (mayApprove .beyondRight) monthlyStay :=
  fun ⟨_, hc, _⟩ => hc.1.1.2.1 hc.2.1.1

/-- Čl. 110 keeps a field: a second stay in the month is barred. -/
theorem still_bars : ∃ s, (noBenefits .beyondRight).applies s :=
  ⟨⟨true, 1, 3, true⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => absurd h.2.1 (by decide), rfl⟩⟩

/-! ## Controls: the reading not taken -/

/-- If every stay were a benefit: a juvenile whose benefits were withdrawn for three months asks for this month's first stay, which the law gives and the house rules bar. -/
theorem conflict_if_stay_itself : GenuineConflict monthlyStay (noBenefits .stayItself) :=
  ⟨⟨true, 0, 3, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial, rfl⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩, unsettled_of_rank_ne (by decide) id id⟩

/-- And without discipline, a stay the head may leave unapproved. -/
theorem conflict_approval_if_stay_itself : GenuineConflict (mayApprove .stayItself) monthlyStay :=
  ⟨⟨true, 0, 3, false⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, trivial, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    false, trivial, fun h => Bool.noConfusion h⟩, unsettled_of_rank_ne (by decide) id id⟩

end BihLaw.Findings.Bih4205
