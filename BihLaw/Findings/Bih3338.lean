import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3338: fine for a natural person at a public gathering from 20 KM (HNK Zakon o javnom okupljanju čl. 18 st. 1) vs none below 30 KM (FBiH Zakon o prekršajima čl. 22 st. 4)

Formalized in MH-2366, in the shape of BIH-1776 (there a legal person and 500 KM).

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014.
* čl. 22 st. 4: 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od 30,00 KM, za odgovornu osobu u pravnom licu u iznosu nižem od 50,00 KM, …'
* čl. 12 st. 2: 'Organi ovlašteni za donošenje propisa o prekršajima mogu propisivati samo kazne i zaštitne mjere predviđene ovim zakonom i u granicama koje
  određuje ovaj zakon.' The cantons are among those bodies (st. 1).
* čl. 19: in mitigating circumstances the fine may go below the least one laid down for the offence, 'ali ne ispod najmanje zakonske mjere te vrste kazne.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' St. 4: fines are to be aligned within
  six months of its entry into force.

**The cantonal law** ("HNK"): Zakon o javnom okupljanju, Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08. Čl. 18 st. 1: 'Novčanom kaznom od 20 KM do
100 KM kaznit će se za prekršaj: 1. Redar koji … nosi oružje ili uniformu …, 2. Lice koje je isključeno s javnog okupljanja a ne napusti mjesto javnog okupljanja
(član 9. stav 1.), 3. Ko na javnom okupljanju ili na putu … nosi oružje …, 4. Ko na javnom okupljanju nosi oznake ili druge simbole, čime se podstiče nasilje …'
All four are acts of a natural person who takes part; legal persons have their own fines in čl. 17. 13/08 changed čl. 17 and left čl. 18 as it was in 2000.

**Does čl. 22 st. 4, worded for the legislator, meet the power to fine? Yes**, as decided for BIH-1776 (`docs/method/conflicts.md`): čl. 113 st. 2 tells whoever
applies the laws to apply this one, and čl. 19 holds the court to the least statutory fine even where it mitigates. With čl. 19 alone the mitigated case still
collides (`conflict_with_mitigation_floor`); only if neither bound whoever fines would nothing collide (`no_conflict_if_no_floor`).

Modelling choices.
* Conduct: the amount of a fine that is imposed, by a court or by an order of an authorised body (čl. 16).
* The cantonal norm is a permission: within its range the court fixes the amount (čl. 22 st. 3). From 30 to 100 KM both laws agree (`shared_amounts`).
* The witness is item 2; items 1 and 3 also meet the canton's weapons law (BIH-3353), which is another question.

**Priority.** Two legal orders: neither the later nor the special rule orders them, and no cantonal clause yields. Čl. 113 st. 2 is written as `overrides`, which has
effect only within one order; a cantonal law outside the limits stays a finding.
-/

namespace BihLaw.Findings.Bih3338

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- The four classes of čl. 22 st. 4. -/
inductive Offender where
  | natural
  | responsiblePerson
  | legalPerson
  | craftsman
  deriving DecidableEq, Repr

/-- An offender on whom a fine is imposed. -/
structure Case where
  offender : Offender
  /-- The item of HNK čl. 18 st. 1 the act falls under; 0 = none. -/
  item : Nat
  /-- No graver consequences and mitigating circumstances (ZP čl. 19). -/
  mitigated : Bool
  deriving Repr

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- ZP čl. 22 st. 4 with čl. 12 st. 2, 19 and 113 st. 2 (quoted above). Condition: the offender is a natural person, not one of the other three classes.
Compliant: a fine of at least 30 KM. -/
def floor : Norm Case Fine :=
  { source := federalSource "čl. 22 st. 4"
    enacted := 20140814
    scope := fun c => c.offender = .natural
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => km 30 ≤ f }

/-- HNK čl. 18 st. 1 (quoted above). Conditions: a natural person, an act of items 1 to 4. Allowed: any amount from 20 to 100 KM. In force 1. 8. 2000 (čl. 21). -/
def range : Norm Case Fine :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom okupljanju",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08", article := "čl. 18 st. 1" }
    enacted := 20000801
    scope := fun c => c.offender = .natural ∧ 1 ≤ c.item ∧ c.item ≤ 4
    deontic := .permission fun _ f => km 20 ≤ f ∧ f ≤ km 100 }

theorem km_le {a b : Nat} (h : a ≤ b) : km a ≤ km b := by
  show a * 100 + 0 ≤ b * 100 + 0
  omega

theorem km_not_le {a b : Nat} (h : b < a) : ¬ km a ≤ km b := by
  show ¬ (a * 100 + 0 ≤ b * 100 + 0)
  omega

/-- A person excluded from a gathering who does not leave the place, without mitigating circumstances. -/
def excluded : Case := { offender := .natural, item := 2, mitigated := false }

/-- The witness in words: a person excluded from a gathering for disorder stays and is fined 20 KM. HNK čl. 18 st. 1 item 2 allows that amount; under ZP čl. 22
st. 4 the fine of a natural person is at least 30 KM. -/
theorem conflict : GenuineConflict range floor :=
  ⟨excluded, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
      km 20, ⟨km_le (by decide), km_le (by decide)⟩, km_not_le (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Where the two agree: every fine from 30 to 100 KM, and no other. -/
theorem shared_amounts (f : Fine) : (km 20 ≤ f ∧ f ≤ km 100) ∧ km 30 ≤ f ↔ km 30 ≤ f ∧ f ≤ km 100 := by
  show (20 * 100 + 0 ≤ f.val ∧ f.val ≤ 100 * 100 + 0) ∧ 30 * 100 + 0 ≤ f.val ↔ 30 * 100 + 0 ≤ f.val ∧ f.val ≤ 100 * 100 + 0
  omega

/-- ZP čl. 19 alone, which speaks to the court: a mitigated fine is not under the least statutory one. -/
def mitigationFloor : Norm Case Fine :=
  { floor with
    source := federalSource "čl. 19"
    scope := fun c => c.offender = .natural ∧ c.mitigated = true }

/-- If čl. 22 st. 4 bound the legislator only, čl. 19 would still bind the court where there are mitigating circumstances. -/
theorem conflict_with_mitigation_floor : GenuineConflict range mitigationFloor :=
  ⟨{ excluded with mitigated := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      km 20, ⟨km_le (by decide), km_le (by decide)⟩, km_not_le (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The federal floor if neither article bound whoever fines (`reaches` false). -/
def floorIf (reaches : Bool) : Norm Case Fine :=
  { floor with scope := fun c => c.offender = .natural ∧ reaches = true }

theorem no_conflict_if_no_floor (n : Norm Case Fine) : ¬ GenuineConflict n (floorIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

end BihLaw.Findings.Bih3338
