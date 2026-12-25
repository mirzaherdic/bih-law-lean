import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2072: the fund's money may not pass into private ownership (HNK Zakon o prostornom uređenju čl. 66 st. 3) vs it pays the compensation of former owners (FBiH Zakon o građevinskom zemljištu čl. 63 st. 3): no conflict

Hercegovačko-neretvanski kanton: Zakon o prostornom uređenju (ZPU; Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25). Federation:
Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (ZGZ; Službene novine Federacije BiH 67/05, 94/18). Decided in MH-1493.

* ZPU čl. 66 st. 2: "Sredstva fonda iz stavka 1. ovoga članka koriste s namjenski za uređenje zemljišta za gradnju i izradu dokumenata prostornog
  uređenja."
* ZPU čl. 66 st. 3: "Sredstva fonda se ne mogu prenositi u privatno vlasništvo niti po kojemu osnovu."
* ZPU čl. 62 st. 1: "Pod uređenim građevnim zemljištem podrazumijeva se zemljište na kome su učinjeni radovi pripreme zemljišta za gradnju i opremanje
  zemljišta." Čl. 63 st. 1 (first indent): "Priprema zemljišta za gradnju obuhvaća: - uređenje imovinskopravnih odnosa i drugih stvarno pravnih
  odnosa s vlasnicima nekretnina".
* ZGZ čl. 63 st. 3: the money of the fees is used "za troškove naknade ranijim vlasnicima, za troškove uređenja zemljišta i troškove izrade
  prostorno-planske dokumentacije". Čl. 69 st. 3: "Naknadu za preuzeto zemljište plaća općina na čijem se području nalazi zemljište."

**The three readings of st. 3** (`Reading`).
* `.everyPayment`: no money of the fund may ever become private property. The words 'niti po kojemu osnovu' allow it. Then the builder who prepares the
  land, the planner who draws the plan and the former owner all go unpaid, and st. 2 orders a use of the money that st. 3 forbids
  (`literal_reading_empties_st2`). The federal rule would collide too (`collision_if_literal`), but so would the cantonal article with itself.
* `.outsidePurposes`: the money may not pass to private persons except as payment for the uses of st. 2. St. 2 keeps its effect.
* `.withoutReturn`: only giving the money (or the fund) away is barred, on whatever legal ground; paying what is due for land or work is no such transfer.

A reading that leaves the paragraph before it nothing to order is not taken where others are open. On each of the other two the compensation stays allowed:
settling the property relations with owners is, by čl. 63 of the same law, part of preparing the land, so of the use st. 2 orders; and it is paid for land
taken over. No reading was found that bars the former owner's compensation and spares the builder's payment: `general` proves that every reading which leaves
st. 2 its effect permits the compensation.
-/

namespace BihLaw.Findings.Bih2072

/-- What a payment out of the fund is for. -/
inductive Purpose where
  /-- Compensation to a former owner for building land taken over (ZGZ čl. 63 st. 3, 69; ZPU čl. 63 st. 1, first indent). -/
  | formerOwner
  /-- Works of preparing and equipping the land (ZPU čl. 63, 64). -/
  | works
  /-- Making spatial planning documents. -/
  | planning
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- A payment out of the fund of the fees. -/
structure Payment where
  purpose : Purpose
  /-- The payee is a private person, so the money becomes private property. -/
  toPrivate : Bool
  /-- Something is given for it: land taken over, works, a plan. -/
  forReturn : Bool
  deriving DecidableEq, Repr

/-- The case the money is to be used in: a sum is due from the municipality to a private person. -/
structure Case where
  due : Payment
  /-- The money comes from the fees that make up the fund. -/
  fromFees : Bool
  deriving Repr

inductive Act where
  | pay
  | refuse
  deriving DecidableEq, Repr

inductive Reading where
  | everyPayment
  | outsidePurposes
  | withoutReturn
  deriving DecidableEq, Repr

/-- The uses of ZPU čl. 66 st. 2, read with čl. 62 and 63: preparing the land includes settling with its owners. -/
def CantonalUse (p : Purpose) : Prop := p ≠ .other

/-- The payments st. 3 forbids, on each reading. -/
def Barred : Reading → Payment → Prop
  | .everyPayment, p => p.toPrivate = true
  | .outsidePurposes, p => p.toPrivate = true ∧ ¬ CantonalUse p.purpose
  | .withoutReturn, p => p.toPrivate = true ∧ p.forReturn = false

def hnkSrc (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

def zgzSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

/-- ZPU čl. 66 st. 3 for any set `B` of barred payments. In force since 16 June 2004. -/
def cantonalOf (B : Payment → Prop) : Norm Case Act :=
  { source := hnkSrc "čl. 66 st. 3"
    enacted := 20040616
    scope := fun s => s.fromFees = true
    deontic := .duty fun s a => a = .pay → ¬ B s.due }

/-- ZPU čl. 66 st. 3, quoted above. -/
def cantonal (r : Reading) : Norm Case Act := cantonalOf (Barred r)

/-- ZGZ čl. 63 st. 3 with 69 st. 1, 3: the money of the fees is used to pay the compensation of former owners. The strongest reading is encoded: where the
compensation is due and the money is there, it is paid. It is due for land taken over, so for a return. -/
def federal : Norm Case Act :=
  { source := zgzSrc "čl. 63 st. 3"
    enacted := 20030516
    scope := fun s => s.fromFees = true ∧ s.due.purpose = .formerOwner ∧ s.due.forReturn = true
    deontic := .duty fun _ a => a = .pay }

/-- Whatever st. 3 bars, if it leaves payable what is due for the uses of st. 2 (as it must if st. 2 is to order anything), paying the former owner
meets both laws. -/
theorem general (B : Payment → Prop) (hst2 : ∀ p : Payment, CantonalUse p.purpose → p.forReturn = true → ¬ B p) (s : Case) :
    ¬ Collide (cantonalOf B) federal s := by
  intro ⟨_, hf, h⟩
  refine h .pay ⟨fun _ => hst2 s.due ?_ hf.1.2.2, rfl⟩
  rw [hf.1.2.1]
  exact Purpose.noConfusion

/-- The two readings that leave st. 2 its effect. -/
theorem effective_readings (r : Reading) (hr : r ≠ .everyPayment) (p : Payment) (hu : CantonalUse p.purpose)
    (ht : p.forReturn = true) : ¬ Barred r p := by
  cases r with
  | everyPayment => exact absurd rfl hr
  | outsidePurposes => exact fun h => h.2 hu
  | withoutReturn =>
    intro h
    have := h.2
    rw [ht] at this
    exact Bool.noConfusion this

theorem no_collision (r : Reading) (hr : r ≠ .everyPayment) (s : Case) : ¬ Collide (cantonal r) federal s :=
  general (Barred r) (effective_readings r hr) s

/-- No genuine conflict on any reading of st. 3 but the one that empties st. 2. -/
theorem not_genuine (r : Reading) (hr : r ≠ .everyPayment) : ¬ GenuineConflict (cantonal r) federal :=
  fun ⟨s, h⟩ => no_collision r hr s h.1

/-- The literal reading bars every payment to a private person for works and plans too, the uses st. 2 orders. -/
theorem literal_reading_empties_st2 (p : Payment) (h : p.toPrivate = true) : Barred .everyPayment p := h

/-- On the literal reading the federal rule collides: compensation due to a former owner who is a natural person. -/
theorem collision_if_literal : ∃ s, Collide (cantonal .everyPayment) federal s :=
  ⟨{ due := { purpose := .formerOwner, toPrivate := true, forReturn := true }, fromFees := true },
    Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => h1 h2 rfl⟩

end BihLaw.Findings.Bih2072
