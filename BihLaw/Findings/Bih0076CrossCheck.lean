import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0076, cross-check (MH-314)

Second formalization, written without reading `BihLaw.Findings.Bih0076` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-javnim-nabavkama/` (39/14 with 59/22 and 50/24 applied; čl. 17 as replaced by
59/22 čl. 13, čl. 18 st. 3 as added by 59/22 čl. 14).

**The law.** Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24):

* čl. 17 st. 1: "Ugovorni organ započinje postupak javne nabavke ako je nabavka predviđena u planu
  nabavki." St. 2 lists the plan's data (a) to l), among them "c) vrstu postupka" and "h) procijenjenu
  vrijednost nabavke").
* čl. 17 st. 3: "Izuzetno od stava (1) ovog člana, za nabavke koje nisu predviđene u planu nabavki
  ugovorni organ donosi posebnu odluku o pokretanju postupka javne nabavke kojom mijenja plan javnih
  nabavki."
* čl. 17 st. 4: "Posebna odluka o pokretanju postupka javne nabavke iz stava (3) ovog člana sadrži
  podatke iz stava (2) ovog člana." St. 7: "Ugovorni organ objavljuje sve izmjene i dopune plana
  javnih nabavki na portalu javnih nabavki."
* čl. 18 st. 1: the authority "pokreće postupak javne nabavke donošenjem odluke ili rješenja u
  pisanom obliku …"; st. 3: "U postupku direktnog sporazuma ugovorni organ ne donosi odluku ili
  rješenje o pokretanju postupka u pisanoj formi."
* čl. 87 st. 1: "Postupci javne nabavke za dodjelu ugovora male vrijednosti su: a) konkurentski
  zahtjev za dostavu ponuda; i b) direktni sporazum." St. 3: direct agreement for goods, services or
  works worth up to 6 000 KM (yearly total of like procurements up to 10 000 KM).

**The collision.** A contracting authority needs goods worth 3 000 KM, not foreseen in its
procurement plan, and buys them by direct agreement (čl. 87 st. 3). The direct agreement is a public
procurement procedure (čl. 87 st. 1), so čl. 17 st. 1 forbids starting it unless it is in the plan,
and st. 3 says how it may be started all the same: by a special decision "o pokretanju postupka javne
nabavke" that amends the plan and holds the plan's data (st. 4). Čl. 18 st. 3 says that in a direct
agreement the authority does not adopt a decision "o pokretanju postupka" in written form. The
special decision is a written one (below), so the authority must and must not adopt a written
decision opening the procedure. Same act, crossing scopes (st. 3 covers every unplanned procedure,
čl. 18 st. 3 every direct agreement, planned or not), no priority clause: genuine (`conflict`).

**Readings.**

* The special decision of čl. 17 st. 3 is written: it must contain the twelve data of st. 2 (st. 4)
  and amends the plan, whose amendments are published on the procurement portal (st. 7). An oral
  decision could do neither. This is the step that makes the two duties incompatible; read as a
  decision that need not be written, the authority could honour both.
* Čl. 18 st. 3 speaks of "odluku ili rješenje o pokretanju postupka", the same words as čl. 17 st. 3
  ("posebnu odluku o pokretanju postupka javne nabavke"), and is not limited to the decision of
  čl. 18 st. 1. A narrower reading (st. 3 only dispenses with the st. 1 decision, the plan-amending
  decision of čl. 17 st. 3 stays) would reconcile them; the text does not say so.
* "Izuzetno od stava (1)" makes st. 3 an exception to čl. 17 st. 1, not to čl. 18; neither article
  says which of the two prevails.
* Conduct is whether a written decision opening the procedure is adopted. The other routes out (not
  buying, or first amending the plan by some other act so the procurement is planned) are not what
  either article prescribes for a procurement not in the plan: st. 3 names the instrument.
-/

namespace BihLaw.Findings.Bih0076CrossCheck

open BihLaw

/-- A procurement the contracting authority is about to start. -/
structure Situation where
  /-- the procurement is foreseen in the procurement plan (čl. 17 st. 1) -/
  inPlan : Bool
  /-- the procedure is a direct agreement (čl. 87 st. 1 tač. b, st. 3) -/
  directAgreement : Bool
  /-- the estimated value (KM) -/
  value : Nat
  deriving Repr, DecidableEq

/-- What the authority does to start it. -/
structure Conduct where
  /-- adopts a written decision opening the procedure -/
  writtenOpeningDecision : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- čl. 17 st. 3, 4 (with st. 2, 7): "za nabavke koje nisu predviđene u planu nabavki ugovorni organ
donosi posebnu odluku o pokretanju postupka javne nabavke kojom mijenja plan javnih nabavki", holding
the data of st. 2. Condition: a procurement not in the plan. Duty: adopt that (written) decision. -/
def specialDecision : Norm Situation Conduct :=
  { source := src "čl. 17 st. 3",
    scope := fun s => s.inPlan = false,
    deontic := .duty fun _ c => c.writtenOpeningDecision = true }

/-- čl. 18 st. 3: "U postupku direktnog sporazuma ugovorni organ ne donosi odluku ili rješenje o
pokretanju postupka u pisanoj formi." Condition: a direct agreement. Duty: no written decision. -/
def noWrittenDecision : Norm Situation Conduct :=
  { source := src "čl. 18 st. 3",
    scope := fun s => s.directAgreement = true,
    deontic := .duty fun _ c => c.writtenOpeningDecision = false }

/-- The witness: goods for 3 000 KM, not in the plan, bought by direct agreement. -/
def witness : Situation := { inPlan := false, directAgreement := true, value := 3000 }

theorem collide : Collide specialDecision noWrittenDecision witness := by
  refine ⟨⟨rfl, fun e he => by cases he⟩, ⟨rfl, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.writtenOpeningDecision = true := h1
  have h2' : c.writtenOpeningDecision = false := h2
  rw [h1'] at h2'
  cases h2'

/-- Neither norm is narrower: a planned direct agreement is only under čl. 18 st. 3, an unplanned
open procedure only under čl. 17 st. 3. -/
theorem unsettled :
    ¬ Settled specialDecision noWrittenDecision ∧ ¬ Settled noWrittenDecision specialDecision :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { inPlan := false, directAgreement := false, value := 500000 })
      rfl (by simp [noWrittenDecision, specialDecision]))
    (not_moreSpecific_of (t := { inPlan := true, directAgreement := true, value := 3000 })
      rfl (by simp [noWrittenDecision, specialDecision]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Goods for 3 000 KM not foreseen in the procurement plan, bought by direct agreement: čl. 17
st. 3 requires a special (written) decision opening the procedure, čl. 18 st. 3 forbids a written
decision opening a direct agreement. -/
theorem conflict : GenuineConflict specialDecision noWrittenDecision :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0076CrossCheck
