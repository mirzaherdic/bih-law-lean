import BihLaw.Defeasible

/-!
# BIH-4196: bail entrusted to the Agency for confiscated property (RS rulebook 91/20 čl. 121 st. 1, 111 st. 2) and its return (RS criminal procedure law čl. 194 st. 2, 193 st. 4)

Formalized in MH-3675. Result: no collision (`not_genuine`).

* **Procedure law** čl. 194 st. 2: 'Положени новчани износ, драгоцјености, папири од вриједности или друге покретне ствари враћају се … На исти начин ће се поступити и када се кривични поступак правоснажно доврши рјешењем о
  обустави поступка или пресудом.' Čl. 193 st. 4: 'Ако оптужени побјегне, рјешењем ће се одредити да је вриједност дата као јемство, приход буџета Републике Српске.'
* **Rulebook** čl. 121 st. 1: with 'имовином датом на име јемства у кривичном поступку и на име јемства, …, а који су повјерени Агенцији на управљање на основу правоснажних судских одлука' the Agency deals under the
  rules on property permanently confiscated by a final ruling. Čl. 111 st. 2: such money is paid, once taken over, into the account of public revenue.

**The inference** (`Entrusted`): 'на основу правоснажних судских одлука' means the final ruling that the bail is forfeited, not the ruling that sets it.
* The rules čl. 121 sends to begin when the Agency receives 'правоснажно рјешење о трајном одузимању имовине' (čl. 110 st. 1). The other things in the same sentence are all finally taken from their owner.
* The records rulebook of the same minister under the same law (21/19, čl. 10) keeps the two kinds of bail apart: bail 'рјешењем суда повјерена на чување Агенцији', and bail which a ruling makes budget revenue. It says 'правоснажног
  рјешења' only of the second (st. 2 tač. 2), and has a place for the day bail was given back (tač. 10).
* Otherwise all bail entrusted to the Agency would be public revenue on the day it is taken over, and čl. 193 st. 4 would have nothing left to order.

No clause says so. Read of all bail, čl. 121 collides with the law if the deposit itself has to be kept (`conflict_if_all_bail`), and does not if the sum may come back out of the budget (`both_met_if_sum_returned`).
-/

namespace BihLaw.Findings.Bih4196

/-- Money deposited as bail for an accused. -/
structure Bail where
  /-- A court decision entrusts it to the Agency (rulebook čl. 121 st. 1; law 65/18 čl. 8 st. 1 tač. 4). -/
  entrusted : Bool
  /-- The accused fled and a final ruling made the bail revenue of the budget (procedure law čl. 193 st. 4). -/
  forfeited : Bool
  /-- The bail has been lifted or the proceedings have finally ended (čl. 194 st. 1, 2; after a prison sentence, once the convicted person begins to serve it, st. 3). -/
  ended : Bool

/-- What is done with the money. -/
structure Handling where
  toRevenue : Bool
  returned : Bool

/-- Which bail is 'entrusted on the basis of final court decisions'. -/
inductive Entrusted where
  /-- only bail a final ruling has declared forfeited (taken) -/
  | forfeitedOnly
  /-- all bail a court hands to the Agency -/
  | allBail
  deriving Repr, DecidableEq

/-- What has to come back. -/
inductive Return where
  /-- the deposit, kept apart until then: it becomes revenue only by the ruling of čl. 193 st. 4 -/
  | deposit
  /-- the same sum, from wherever -/
  | sum
  deriving Repr, DecidableEq

/-- Procedure law čl. 194 st. 2 with čl. 193 st. 4 (quoted above).

Conditions encoded: the bail has ended; it was not forfeited. -/
def giveBack (r : Return) : Norm Bail Handling :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
        gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article := "čl. 194 st. 2, čl. 193 st. 4" }
    scope := fun s => s.ended = true ∧ s.forfeited = false
    deontic := .duty fun _ c => c.returned = true ∧ (r = .deposit → c.toRevenue = false) }

/-- Rulebook čl. 121 st. 1 with čl. 111 st. 2 (quoted above).

Conditions encoded: bail entrusted to the Agency; on `.forfeitedOnly`, by the final ruling that it is forfeited. -/
def bookAsRevenue (e : Entrusted) : Norm Bail Handling :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom",
        gazette := "Službeni glasnik Republike Srpske 91/20", article := "čl. 121 st. 1, čl. 111 st. 2" }
    scope := fun s => s.entrusted = true ∧ (e = .forfeitedOnly → s.forfeited = true)
    deontic := .duty fun _ c => c.toRevenue = true }

/-- Bail is either forfeited, and then only the rulebook speaks, or not, and then only the law does. This holds on both readings of what has to come back. -/
theorem not_genuine (r : Return) : ¬ GenuineConflict (giveBack r) (bookAsRevenue .forfeitedOnly) := by
  intro ⟨_, hg⟩
  exact Bool.noConfusion (hg.1.1.1.2.symm.trans (hg.1.2.1.1.2 rfl))

/-- The accused was acquitted and never fled; the Agency holds the money. -/
def witness : Bail := { entrusted := true, forfeited := false, ended := true }

/-- Control: if čl. 121 meant all bail, the acquitted person's deposit would have to be kept for them and paid into the budget. -/
theorem conflict_if_all_bail : GenuineConflict (giveBack .deposit) (bookAsRevenue .allBail) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun e => Entrusted.noConfusion e⟩,
    fun _ h => Bool.noConfusion ((h.1.2 rfl).symm.trans h.2)⟩, unsettled_of_rank_ne (by decide) id id⟩

/-- Control: even then one course would meet both if only the sum had to come back: booked as revenue, repaid from the budget. -/
theorem both_met_if_sum_returned (e : Entrusted) (s : Bail) :
    ¬ Deontic.Clash (giveBack .sum).deontic (bookAsRevenue e).deontic s :=
  fun h => h ⟨true, true⟩ ⟨⟨rfl, fun e => Return.noConfusion e⟩, rfl⟩

/-- The rulebook keeps its cases: bail forfeited after flight. -/
theorem keeps_cases : (bookAsRevenue .forfeitedOnly).applies { witness with forfeited := true } :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih4196
