import BihLaw.Defeasible

/-!
# BIH-1920: an item meant for someone else found in the post of a body in Zapadnohercegovački kanton: delivered to its addressee (FBiH Pravilnik o kancelarijskom poslovanju čl. 26 st. 3) vs returned to the sender where sending it on would cost considerably (ŽZH Pravilnik o uredskom poslovanju čl. 43 st. 1)

Formalized in MH-1398. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

Modelling choices.
* Situation: a body of the canton, a city or a municipality opens an envelope and finds in it an act addressed to another body or person. The
  cantonal rule also covers an item whose envelope is addressed to another body; the federal one ('Ako se u kovertu nađe') does not.
* Submissions that ZUP čl. 65 st. 4 sends to the competent body are left out of the situation type: there a federal law decides (BIH-1918).
* Conduct: where the one item goes. It cannot be both returned and sent on.
* 'Ako to ne iziskuje značajne troškove' is an open term. 'To' is the delivery to the addressee, which the clause introduces: the cantonal
  registry may send the item on only if that costs little, and otherwise returns it. Where it costs little, sending on meets both rules
  (`no_collision_if_cheap`), so the conflict lies only in the costly cases.
* Whether the Federation may prescribe the office work of cantonal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends the
  application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1920

open BihLaw

/-- An act meant for someone else that reached a body in the canton; not a submission under ZUP čl. 65 st. 4. -/
structure Item where
  /-- found on opening an envelope the body received as its own -/
  foundInEnvelope : Bool
  /-- the envelope itself is addressed to another body -/
  envelopeForAnother : Bool
  deriving Repr

/-- Where the item goes. -/
inductive Route where
  | toAddressee
  | toSender
  | kept
  deriving Repr, DecidableEq

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Cantonal čl. 43 st. 1: "ako to ne iziskuje značajne troškove". Holds when sending the item to its addressee costs considerably. -/
def considerableCost : OpenTerm Item :=
  { term := "značajne troškove"
    source := canton "čl. 43 st. 1"
    decidedBy := "the body that received the item (its registry), under the supervision of the cantonal administrative inspection"
    why := "the rulebook gives no amount and no criterion" }

/-- Federal čl. 26 st. 3: "Ako se u kovertu nađe akt adresiran na neki drugi organ uprave ili službu za upravu, ili pravnu ili fizičku osobu, na
tom aktu se upisuje zabilješka "pogrešno dostavljen" i na najpogodniji način, kurirom ili putem pošte, dostavlja onom kome je upućen." -/
def fbihSendOn : Norm Item Route :=
  { source := fbih "čl. 26 st. 3"
    enacted := 20191228
    scope := fun i => i.foundInEnvelope = true
    deontic := .duty fun _ c => c = .toAddressee }

/-- Cantonal čl. 43 st. 1: "Ako je pošiljka naslovljena na drugog obveznika vođenja uredskog poslovanja ili ako se nakon pregleda sadržaja koverte
ustanovi da je pismeno upućeno drugoj pravnoj ili fizičkoj osobi, stavit će se na njega zabilješka: “Pogrešno dostavljeno” i vratiti će se
pošiljatelju ili ako to ne iziskuje značajne troškove, uz naznaku kome se pismeno dostavlja, na prikladan način, dostavit će se onome kome
je upućeno." -/
def cantonReturn : Norm Item Route :=
  { source := canton "čl. 43 st. 1"
    enacted := 20210214
    scope := fun i => i.envelopeForAnother = true ∨ i.foundInEnvelope = true
    deontic := .duty fun i c => c = .toSender ∨ (¬ considerableCost.Holds i ∧ c = .toAddressee) }

/-- An act for another person found in an envelope the body opened as its own. -/
def witness : Item := { foundInEnvelope := true, envelopeForAnother := false }

/-- The witness in words: a municipality opens an envelope and finds an act with bulky enclosures meant for a company abroad; sending it there
would cost considerably, as the registry finds. The federal rulebook has it delivered to the company, the cantonal one returned to
the sender. The rulebooks belong to two legal orders and neither yields to the other. -/
theorem conflict (h : Determined [considerableCost] witness) : GenuineConflict fbihSendOn cantonReturn := by
  have hc : considerableCost.Holds witness := h _ (List.mem_singleton.2 rfl)
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inr rfl), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1' : c = .toAddressee := h1
  rcases h2 with h2 | h2
  · exact Route.noConfusion (h1'.symm.trans h2)
  · exact h2.1 hc

/-- Where sending on costs little, it meets both rules. -/
theorem no_collision_if_cheap {i : Item} (h : ¬ considerableCost.Holds i) : ¬ Collide fbihSendOn cantonReturn i :=
  fun hc => hc.2.2 .toAddressee ⟨rfl, Or.inr ⟨h, rfl⟩⟩

end BihLaw.Findings.Bih1920
