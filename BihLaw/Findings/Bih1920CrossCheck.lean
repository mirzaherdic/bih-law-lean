import BihLaw.Defeasible

/-!
# BIH-1920, second formalization (MH-1742): where does an item meant for someone else go?

Written without sight of the first module. Read in `corpus/`: Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i
Hercegovine (96/19, 91/23), čl. 1–4, 11, 12, 17, 21, 24–26, 97–100; Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u
Županiji Zapadnohercegovačkoj (1/21), čl. 1–5, 27–30, 32–34, 38–43, 82, 105–109; Zakon o organizaciji organa uprave u Federaciji
Bosne i Hercegovine (35/05), čl. 1, 2, 145, 153, 154; Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj
(9/06, 6/20), čl. 1, 2, 131.

* **FBiH čl. 26 st. 3**: "Ako se u kovertu nađe akt adresiran na neki drugi organ uprave ili službu za upravu, ili pravnu ili
  fizičku osobu, na tom aktu se upisuje zabilješka "pogrešno dostavljen" i na najpogodniji način, kurirom ili putem pošte, dostavlja
  onom kome je upućen."
* **ŽZH čl. 43 st. 1**: "Ako je pošiljka naslovljena na drugog obveznika vođenja uredskog poslovanja ili ako se nakon pregleda
  sadržaja koverte ustanovi da je pismeno upućeno drugoj pravnoj ili fizičkoj osobi, stavit će se na njega zabilješka: "Pogrešno
  dostavljeno" i vratiti će se pošiljatelju ili ako to ne iziskuje značajne troškove, uz naznaku kome se pismeno dostavlja, na
  prikladan način, dostavit će se onome kome je upućeno."

**Both bind the canton's bodies**: FBiH čl. 1 ('kantonalnim organima uprave', under čl. 153 st. 1 of 35/05) and ŽZH čl. 1.
Whether the Federation may regulate this for a canton is not decided here.

**The two ways of ŽZH čl. 43.** The condition 'ako to ne iziskuje značajne troškove' belongs to the delivery to the addressee.
Where the cost is considerable only the return is left. Where it is not, the text can be read as a choice (`returnOrDeliver`) or as
a duty to deliver (`deliverUnlessCostly`); on both nothing collides there, and both collide with FBiH čl. 26 where the cost is
considerable.

**'Na najpogodniji način, kurirom ili putem pošte'** (FBiH) chooses how the act travels, not to whom. The FBiH rule has no word on cost;
the principle of economy (čl. 3 e) guides how an act is done and does not release from it.

**'Značajni troškovi'** has no figure in the rulebook: an open term, and the theorem is conditional on it.

**The act.** 'Akt' in FBiH čl. 4 a) is any writing that starts, supplements, changes or ends an official action; 'pismeno' in ŽZH
čl. 5 c) is a submission or an act. A situation is one such writing, the only original, whose sender is known and is not its addressee.
Post for a named employee has its own rule in both (FBiH čl. 24, ŽZH čl. 39 st. 3), so it is outside both.

Added after the comparison with the first module: a submission in an administrative matter that a body not competent for it gets by
post goes by the FBiH Zakon o upravnom postupku čl. 65 st. 4, a law above both rulebooks (BIH-1918). The witness is a decision, not a
submission, so the theorem does not touch that case.
-/

namespace BihLaw.Findings.Bih1920CrossCheck

/-- Who received the post, as FBiH čl. 1 and ŽZH čl. 1 and 2 list the bodies. -/
inductive Body where
  /-- federalni organ uprave -/
  | federal
  /-- tijelo uprave ili upravna organizacija županije -/
  | cantonal
  /-- gradska ili općinska služba za upravu -/
  | municipal
  /-- tijelo zakonodavne ili izvršne vlasti u županiji -/
  | legislativeOrExecutive
  /-- pravna osoba s javnim ovlastima, javno poduzeće, institucija osnovana županijskim propisom -/
  | publicLegalPerson
  /-- anyone else -/
  | other
  deriving DecidableEq

/-- To whom an envelope or a writing is addressed. -/
inductive Addressee where
  /-- the body that received it -/
  | receiver
  /-- an employee of that body, by name -/
  | employee
  /-- another body bound by the canton's rulebook ('drugi obveznik') -/
  | otherCantonBody
  /-- another administrative body or service, outside the canton's rulebook -/
  | otherAuthority
  /-- another legal person -/
  | legalPerson
  /-- another natural person -/
  | naturalPerson
  deriving DecidableEq

/-- Someone other than the receiving body and its employees. -/
def Addressee.Foreign (a : Addressee) : Prop := a ≠ .receiver ∧ a ≠ .employee

/-- One writing in the post of a body. -/
structure Item where
  receivedBy : Body
  envelopeTo : Addressee
  /-- the envelope was opened and its contents looked at -/
  opened : Bool
  writingTo : Addressee

/-- Where the original is sent. It goes to one place. -/
inductive Destination where
  | addressee
  | sender
  /-- it stays with the body that received it -/
  | kept
  deriving DecidableEq

/-- What the body does with the writing. -/
structure Handling where
  /-- 'pogrešno dostavljen(o)' is written on it -/
  noted : Bool
  sentTo : Destination

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/19, 91/23"
    article := "čl. 26 st. 3" }

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := "čl. 43 st. 1" }

/-- 'Značajne troškove' of the delivery to the addressee. -/
def considerableCost : OpenTerm Item :=
  { term := "značajne troškove"
    source := cantonSource
    decidedBy := "obveznik vođenja uredskog poslovanja koji je primio pošiljku (rukovoditelj ili ovlašteni uposlenik)"
    why := "Pravilnik ne daje iznos ni mjerilo po kojem su troškovi dostave primatelju značajni." }

/-- FBiH čl. 26 st. 3: found in an opened envelope, addressed to another body, legal or natural person. In force 28. 12. 2019. -/
def deliver : Norm Item Handling :=
  { source := fbihSource
    enacted := 20191228
    scope := fun s => s.receivedBy ≠ .other ∧ s.opened = true ∧ s.writingTo.Foreign
    deontic := .duty fun _ c => c.noted = true ∧ c.sentTo = .addressee }

/-- The conditions of ŽZH čl. 43 st. 1: the item itself is addressed to another body bound by the rulebook, or the look at the
contents shows that the writing is meant for another legal or natural person (another authority counted as one). -/
def Misdelivered (s : Item) : Prop :=
  (s.receivedBy ≠ .other ∧ s.receivedBy ≠ .federal) ∧
    (s.envelopeTo = .otherCantonBody ∨ (s.opened = true ∧ s.writingTo.Foreign))

/-- ŽZH čl. 43 st. 1 read as a choice: return it, or deliver it where that does not cost considerably. In force 14. 2. 2021. -/
def returnOrDeliver : Norm Item Handling :=
  { source := cantonSource
    enacted := 20210214
    scope := Misdelivered
    deontic := .duty fun s c => c.noted = true ∧
      (c.sentTo = .sender ∨ (c.sentTo = .addressee ∧ ¬ considerableCost.Holds s)) }

/-- ŽZH čl. 43 st. 1 read strictly: deliver it where that does not cost considerably, otherwise return it. -/
def deliverUnlessCostly : Norm Item Handling :=
  { returnOrDeliver with
    deontic := .duty fun s c => c.noted = true ∧
      (considerableCost.Holds s → c.sentTo = .sender) ∧ (¬ considerableCost.Holds s → c.sentTo = .addressee) }

/-- Two legal orders, neither norm yielding to the other. -/
theorem unsettled : ¬ Settled deliver returnOrDeliver ∧ ¬ Settled returnOrDeliver deliver :=
  unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)

/-- In an envelope addressed to it, a ministry of the canton finds a decision meant for a company (a bulky one, for a company
overseas). -/
def witness : Item :=
  { receivedBy := .cantonal, envelopeTo := .receiver, opened := true, writingTo := .legalPerson }

theorem witness_foreign : witness.writingTo.Foreign := ⟨by decide, by decide⟩

theorem fbih_applies : deliver.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, witness_foreign⟩

theorem canton_applies : returnOrDeliver.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide⟩, Or.inr ⟨rfl, witness_foreign⟩⟩

/-- **FBiH čl. 26 st. 3 against ŽZH čl. 43 st. 1**, where sending the witness's decision on costs considerably: the first has it
delivered to the company, the second leaves only the return to the sender. -/
theorem conflict (h : Determined [considerableCost] witness) : GenuineConflict deliver returnOrDeliver := by
  refine ⟨witness, ⟨fbih_applies, canton_applies, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  rcases h2.2 with hs | hs
  · exact Destination.noConfusion (h1.2.symm.trans hs)
  · exact hs.2 (h considerableCost (List.Mem.head _))

/-- The strict reading of čl. 43 gives the same conflict. -/
theorem conflict_strict (h : Determined [considerableCost] witness) :
    GenuineConflict deliver deliverUnlessCostly := by
  refine ⟨witness, ⟨fbih_applies, canton_applies, ?_⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Destination.noConfusion (h1.2.symm.trans (h2.2.1 (h considerableCost (List.Mem.head _))))

/-! ## Controls -/

/-- Where the delivery does not cost considerably, delivering honours both, on either reading. -/
theorem no_collision_if_cheap (s : Item) (h : ¬ considerableCost.Holds s) :
    ¬ Collide deliver returnOrDeliver s ∧ ¬ Collide deliver deliverUnlessCostly s :=
  ⟨fun hc => hc.2.2 ⟨true, .addressee⟩ ⟨⟨rfl, rfl⟩, rfl, Or.inr ⟨rfl, h⟩⟩,
   fun hc => hc.2.2 ⟨true, .addressee⟩ ⟨⟨rfl, rfl⟩, rfl, fun h' => absurd h' h, fun _ => rfl⟩⟩

/-- An item recognised by its envelope and never opened falls outside the FBiH rule. -/
theorem no_collision_if_unopened (s : Item) (h : s.opened = false) : ¬ Collide deliver returnOrDeliver s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.1)

end BihLaw.Findings.Bih1920CrossCheck
