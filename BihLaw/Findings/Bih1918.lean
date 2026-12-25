import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1918: a submission that reached the wrong body by post in Zapadnohercegovački kanton: returned to the sender (Pravilnik o uredskom poslovanju čl. 43 st. 1) vs sent on to the competent body (FBiH Zakon o upravnom postupku čl. 65 st. 4)

ŽZH Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja (1/21):
* čl. 43 st. 1: 'Ako je pošiljka naslovljena na drugog obveznika vođenja uredskog poslovanja ili ako se nakon pregleda sadržaja koverte ustanovi
  da je pismeno upućeno drugoj pravnoj ili fizičkoj osobi, stavit će se na njega zabilješka: "Pogrešno dostavljeno" i vratiti će se
  pošiljatelju ili ako to ne iziskuje značajne troškove, uz naznaku kome se pismeno dostavlja, na prikladan način, dostavit će se onome
  kome je upućeno.'

FBiH Zakon o upravnom postupku (ZUP; it binds cantonal and local bodies in administrative matters, čl. 1 st. 1):
* čl. 65 st. 4: 'Kad organ poštom dobije podnesak za čiji prijem nije nadležan, a poznato mu je koji je organ nadležan za prijem, poslat će
  podnesak bez odgađanja nadležnom organu, odnosno sudu i o tome će obavijestiti stranku.'

Reading.
* The rulebook names two ways, return or sending on, and opens the second only where it does not cost considerably. Where it does, only the
  return is left (`conflict`); whether it does is an open term.
* Where it does not, sending on to a competent addressee honours both (`no_collision_when_cheap`), though the rulebook still leaves the return
  open. Read as leave to choose it, the rulebook collides with ZUP at any cost and without the open term (`choice_conflict`).
* ZUP speaks of a submission the body is not competent to receive, the rulebook of one addressed to someone else. A submission addressed to the
  competent body and delivered to another is both.

Modelling choices.
* Situation: one submission in the post of a body. Conduct: where the item itself goes (one place), whether it is marked and the party told.
* 'Bez odgađanja' is not modelled: it only adds to what ZUP asks.
-/

namespace BihLaw.Findings.Bih1918

open BihLaw

/-- Where an item can be sent. Bodies are numbered. -/
inductive Recipient where
  | sender
  | body (n : Nat)
  deriving DecidableEq, Repr

/-- A submission found in the post of a body that is not its addressee. -/
structure Item where
  /-- It is in an administrative matter, decided under ZUP (čl. 1). -/
  administrativeMatter : Bool
  /-- It came by post. -/
  byPost : Bool
  /-- It is addressed to someone other than the body that got it. -/
  addressedToOther : Bool
  /-- The addressee. -/
  addressee : Nat
  /-- The body that got it is competent to receive it. -/
  receiverCompetent : Bool
  /-- The competent body. -/
  competent : Nat
  /-- The body that got it knows which body is competent. -/
  competentKnown : Bool
  /-- What sending it on would cost, in fening. -/
  costOfSendingOn : Nat
  deriving DecidableEq, Repr

/-- What is done with the item. -/
structure Handling where
  /-- Where the item goes. -/
  sentTo : Recipient
  /-- It is marked 'Pogrešno dostavljeno'. -/
  marked : Bool
  /-- The party is told. -/
  partyInformed : Bool
  deriving DecidableEq, Repr

def rulebookSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21",
    article := "čl. 43 st. 1" }

/-- 'ako to ne iziskuje značajne troškove' (rulebook čl. 43 st. 1): sending the item on requires considerable costs. -/
def considerableCosts : OpenTerm Item :=
  { term := "značajne troškove"
    source := rulebookSource
    decidedBy := "the body that received the item, under the supervision of the cantonal administrative inspection"
    why := "the rulebook gives no amount and no criteria" }

/-- Rulebook čl. 43 st. 1 (quoted above).

Conditions encoded: the item is addressed to someone else. Compliant: it is marked and returned to the sender, or, where that does not
require considerable costs, sent to the addressee. -/
def rulebook : Norm Item Handling :=
  { source := rulebookSource
    scope := fun i => i.addressedToOther = true
    deontic := .duty fun i h => h.marked = true ∧
      (h.sentTo = .sender ∨ (¬ considerableCosts.Holds i ∧ h.sentTo = .body i.addressee)) }

/-- ZUP čl. 65 st. 4 with čl. 1 st. 1 (quoted above).

Conditions encoded: an administrative matter; got by post; the body not competent to receive it; the competent body known. Compliant: the
submission is sent to the competent body and the party is told. -/
def law : Norm Item Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22",
        article := "čl. 65 st. 4" }
    scope := fun i => i.administrativeMatter = true ∧ i.byPost = true ∧ i.receiverCompetent = false ∧ i.competentKnown = true
    deontic := .duty fun i h => h.sentTo = .body i.competent ∧ h.partyInformed = true }

/-- An appeal with several boxes of plans, addressed to the competent cantonal ministry (body 1) and delivered by post to a municipality;
sending it on would cost 150 KM. -/
def appeal : Item := ⟨true, true, true, 1, false, 1, true, 15000⟩

/-- Witness: `appeal`. If the costs of sending it on are considerable, the rulebook leaves only the return to the sender, while ZUP has it
sent to the ministry. Two legal orders, neither norm yielding: nothing settles the pair. -/
theorem conflict (hcosts : Determined [considerableCosts] appeal) : GenuineConflict rulebook law := by
  have hc : considerableCosts.Holds appeal := hcosts _ (List.mem_singleton.2 rfl)
  refine ⟨appeal, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h ⟨⟨_, hr⟩, hl, _⟩
  cases hr with
  | inl hs => exact Recipient.noConfusion (hs.symm.trans hl)
  | inr hs => exact hs.1 hc

/-- Control: where sending on does not cost considerably and the addressee is the competent body, sending on honours both duties. -/
theorem no_collision_when_cheap (i : Item) (hc : ¬ considerableCosts.Holds i) (ha : i.addressee = i.competent) :
    ¬ Collide rulebook law i :=
  fun ⟨_, _, h⟩ => h ⟨.body i.competent, true, true⟩ ⟨⟨rfl, Or.inr ⟨hc, by rw [ha]⟩⟩, rfl, rfl⟩

/-- The rulebook read as leave to choose the return, whatever sending on costs. -/
def rulebookChoice : Norm Item Handling :=
  { rulebook with deontic := .permission fun _ h => h.marked = true ∧ h.sentTo = .sender }

/-- On that reading the rulebook collides with ZUP whatever the costs, so the finding does not hang on the open term alone. -/
theorem choice_conflict (cost : Nat) :
    GenuineConflictAt rulebookChoice law { appeal with costOfSendingOn := cost } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      ⟨.sender, true, true⟩, ⟨rfl, rfl⟩, fun h => Recipient.noConfusion h.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1918
