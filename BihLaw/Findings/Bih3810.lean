import BihLaw.Defeasible

/-!
# BIH-3810 (rejected): request for the citizenship of the Federation filed through Brčko and not answered in time: the head of the Brčko department confirms the entry without a separate decision (Brčko law on entity citizenship čl. 5 st. 4) vs the Federal Ministry decides by a decision (FBiH Zakon o državljanstvu čl. 33 tač. b, čl. 37 st. 2)

Formalized in MH-2660.

* Brčko law (32/09) čl. 5 st. 3: 'Nakon što Odjeljenje … primi rješenje nadležnog organa entiteta, … potvrdit će da je državljanstvo upisano u matične knjige.'
* st. 4: 'U slučaju da Odjeljenje … ne primi rješenje u roku od sedam dana od dana kada je rješenje trebalo da bude dostavljeno u skladu sa zakonima entiteta, šef Odjeljenja donosi rješenje kojim potvrđuje da je državljanstvo upisano u
  matične knjige bez posebnog rješenja.'
* st. 5: 'U slučaju da Odjeljenje … utvrdi da državljanstvo nije upisano, o tome je dužno obavijestiti podnosioca zahtjeva.'
* čl. 1 st. 3: 'Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o državljanstvu entiteta.'
* FBiH law (34/16) čl. 33: 'Federalno ministarstvo … rješava i donosi rješenja za zahtjeve … b) za lica iz člana 28. st. (1), (2) i (5) …'. Čl. 37 st. 2: 'O zahtjevu iz člana 34. stav (1) … odlučuje se u roku iz stava (1) ovog člana [60 days] i
  primjerak rješenja u roku 15 dana dostavlja nadležnom organu Brčko Distrikta BiH …'
* FBiH law čl. 39 st. 1: the citizenship is entered 'bez donošenja posebnog rješenja' for čl. 5, 6 and 7 only (birth, adoption). Pravilnik on the entry (85/16, 38/22, 26/25) čl. 67 st. 2, 3: for Brčko the entry is made on the basis of the Ministry's decision.
* RS Zakon o državljanstvu (59/14) čl. 32 st. 5: if the ministry does not decide in 60 days, 'smatra se da lice ispunjava uslove … i državljanstvo se upisuje u matične knjige bez posebnog rješenja'.

**Reading taken: čl. 5 st. 4 confirms an entry, it does not make one.** What is confirmed is 'da je državljanstvo upisano', the same words as in st. 3; and st. 5 says what the department does when it finds that nothing was entered: it tells the
applicant. Whether a citizenship is entered without a decision is a matter of the entity's law (čl. 1 st. 3). Under the RS law it is, and there st. 4 has its use, in the same words. Under the FBiH law it is not, so the department informs the
applicant under st. 5, and the Ministry still owes its decision. The two bodies' duties can all be met (`no_conflict`), even if the FBiH law is read as also forbidding every entry without a decision. This is an inference from st. 3 to 5
read together, not a clause.

**Reading not taken:** st. 4 orders the entry itself, or its confirmation whether or not there is one, for a request to either entity. Then it collides with the FBiH law, and nothing settles a pair of two legal orders (`conflict_if_entry_ordered`). It
leaves st. 5 without a case after a late decision.

The applicant is not left without a remedy, but which one the silence of the Federal Ministry opens is not decided here: nothing in the pair turns on it.
-/

namespace BihLaw.Findings.Bih3810

inductive Entity where
  | federation
  | srpska
  deriving DecidableEq, Repr

/-- A complete request of a resident of Brčko for the choice or change of entity citizenship, sent on by the department. -/
structure Request where
  /-- The entity whose citizenship is asked for. -/
  to : Entity
  /-- The entity's decision reached the department within seven days of the day it was due (čl. 5 st. 4). -/
  decisionArrived : Bool
  deriving DecidableEq, Repr

/-- What the bodies do after that. -/
structure Conduct where
  /-- The citizenship is entered in the registers without a decision. -/
  enteredWithoutDecision : Bool
  /-- The head of the department issues the decision confirming the entry (čl. 5 st. 4). -/
  confirmed : Bool
  /-- The department tells the applicant that nothing was entered (čl. 5 st. 5). -/
  informed : Bool
  /-- The Federal Ministry decides on the request by a decision, late if need be. -/
  ministryDecides : Bool
  deriving DecidableEq, Repr

def brckoSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva",
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09", article := "čl. 5 st. 4" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := "čl. 33 tač. b, čl. 37 st. 2, čl. 39 st. 1" }

/-- Brčko law čl. 5 st. 4 with st. 5 (quoted above). Condition: no decision arrived in time. Compliant: an entry is confirmed; where there is none the applicant is told, and none is confirmed. Dated by the adoption (28. 10. 2009). -/
def confirmEntry : Norm Request Conduct :=
  { source := brckoSource
    enacted := 20091028
    scope := fun r => r.decisionArrived = false
    deontic := .duty fun _ c =>
      (c.enteredWithoutDecision = true → c.confirmed = true) ∧
      (c.enteredWithoutDecision = false → c.informed = true ∧ c.confirmed = false) }

/-- FBiH law čl. 33 tač. b and čl. 37 st. 2, with čl. 39 st. 1 read as closing the entries without a decision (quoted above). Condition: a request for the citizenship of the Federation. Compliant: the Ministry decides, and nothing is entered
without a decision. In force the day after 4. 5. 2016. -/
def decisionOnly : Norm Request Conduct :=
  { source := fbihSource
    enacted := 20160505
    scope := fun r => r.to = .federation
    deontic := .duty fun _ c => c.ministryDecides = true ∧ c.enteredWithoutDecision = false }

/-- One conduct meets both laws: nothing is entered, the department says so, and the Ministry decides. -/
def lawful : Conduct := { enteredWithoutDecision := false, confirmed := false, informed := true, ministryDecides := true }

theorem both_can_be_met (r : Request) : ¬ Collide confirmEntry decisionOnly r :=
  fun ⟨_, _, h⟩ => h lawful ⟨⟨fun h => Bool.noConfusion h, fun _ => ⟨rfl, rfl⟩⟩, rfl, rfl⟩

/-- Nothing collides: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict confirmEntry decisionOnly :=
  fun ⟨r, h, _⟩ => both_can_be_met r h

/-- The paragraph keeps its use: for a request to Republika Srpska, whose law has the entry made after 60 days of silence, st. 4 applies and the entry is confirmed. -/
theorem st4_has_a_case : ∃ r, confirmEntry.applies r ∧ r.to = .srpska ∧ ¬ decisionOnly.applies r :=
  ⟨⟨.srpska, false⟩, Norm.applies_of_no_exceptions rfl rfl, rfl, fun h => Entity.noConfusion h.1⟩

/-- The reading not taken: st. 4 has the citizenship entered and confirmed whatever the entity's law says. -/
def entryOrdered : Norm Request Conduct :=
  { confirmEntry with deontic := .duty fun _ c => c.enteredWithoutDecision = true ∧ c.confirmed = true }

theorem conflict_if_entry_ordered : GenuineConflict entryOrdered decisionOnly :=
  ⟨⟨.federation, false⟩,
   ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Bool.noConfusion (ha.1.symm.trans hb.2)⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3810
