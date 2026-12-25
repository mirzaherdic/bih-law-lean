import BihLaw.Defeasible

/-!
# BIH-1926: one registry for several bodies in Zapadnohercegovački kanton: formed by the government of the canton or the mayor (FBiH Pravilnik o kancelarijskom poslovanju čl. 10) vs by written agreement of the heads (ŽZH Pravilnik o uredskom poslovanju čl. 7 st. 4)

Formalized in MH-1399. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

Modelling choices.
* Situation: an administrative body of the canton, a city or a municipality, and another body of the same level and unit whose registry could do its office work.
  Public enterprises and institutions, and bodies of different units, are left out: the federal joint registry is only for administrative bodies of one unit.
* Conduct: which registry does the office work, and on what basis.
* Federal čl. 10 st. 1 knows two places for a body's office work: its own registry ('kao njegovoj organizacijskoj jedinici ili radnom mjestu') or a joint one. A
  registry of another body that works for this one is not its own. If it is a joint registry, st. 2 requires the decision; if it is not, st. 1 does not allow it
  at all. So the doubt whether such a registry is a 'zajednička pisarnica' does not remove the conflict.
* The cantonal rule states its own condition: 'može … ako se rukovoditelji u pisanom obliku o tome dogovore'. Were the decision of the government still needed
  beside it, nothing would collide (`no_collision_if_decision_still_needed`), but the text names one condition only.
* Whether the Federation may prescribe the office work of cantonal and municipal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends
  the application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1926

open BihLaw

/-- Whose administrative body it is, and so who decides on a joint registry (federal čl. 10 st. 2 tač. b, c). -/
inductive Level where
  /-- 'vlada kantona' -/
  | canton
  /-- 'gradonačelnik' -/
  | city
  /-- 'općinski načelnik' -/
  | municipality
  deriving DecidableEq, Repr

/-- An administrative body and another one of the same unit. -/
structure Body where
  level : Level
  deriving Repr

structure Arrangement where
  /-- the body's office work is done in its own registry -/
  ownRegistry : Bool
  /-- who decided to form a joint registry: the government or mayor of that level, if anyone -/
  decidedBy : Option Level
  /-- the heads agreed in writing -/
  writtenAgreement : Bool
  deriving Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 10 st. 1: "Kancelarijsko poslovanje iz nadležnosti organa iz člana 1. ovog pravilnika, vrši se u pisarnici, kao njegovoj organizacijskoj jedinici ili
radnom mjestu ili u okviru zajedničke pisarnice za … sve ili pojedine kantonalne organe uprave …, a u gradu odnosno općini - za sve ili pojedine gradske,
odnosno općinske službe za upravu." St. 2: "O formiranju zajedničke pisarnice … odlučuje: … b) za kantonalne organe uprave … - vlada kantona,
c) za gradske, odnosno općinske službe za upravu - gradonačelnik, odnosno općinski načelnik." -/
def fbihRegistry : Norm Body Arrangement :=
  { source := fbih "čl. 10 st. 1, 2"
    enacted := 20191228
    scope := fun _ => True
    deontic := .duty fun b c => c.ownRegistry = true ∨ c.decidedBy = some b.level }

/-- Cantonal čl. 7 st. 4: "Pisarnica jednog obveznika vođenja uredskog poslovanja može obavljati uredske poslove i za jednog ili više drugih obveznika vođenja uredskog
poslovanja, ako se rukovoditelji u pisanom obliku o tome dogovore." -/
def cantonAgreement : Norm Body Arrangement :=
  { source := canton "čl. 7 st. 4"
    enacted := 20210214
    scope := fun _ => True
    deontic := .permission fun _ c => c.ownRegistry = false ∧ c.writtenAgreement = true }

/-- The registry of another body, on a written agreement of the heads alone. -/
def onAgreement : Arrangement := { ownRegistry := false, decidedBy := none, writtenAgreement := true }

theorem collide (b : Body) : Collide fbihRegistry cantonAgreement b := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, onAgreement, ⟨rfl, rfl⟩, ?_⟩
  intro h
  rcases h with h | h
  · exact Bool.false_ne_true h
  · exact Option.noConfusion h

/-- The witness in words: a ministry of the canton and a cantonal administration agree in writing that the ministry's registry does the office work of both. The
government has decided nothing. The cantonal rulebook allows it; under the federal one the administration's office work is done neither in its own
registry nor in one the government formed. The rulebooks belong to two legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict fbihRegistry cantonAgreement :=
  ⟨⟨.canton⟩, collide _, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: the agreement is a condition beside the decision. -/
def cantonAgreementAndDecision : Norm Body Arrangement :=
  { cantonAgreement with
    deontic := .permission fun b c => c.ownRegistry = false ∧ c.writtenAgreement = true ∧ c.decidedBy = some b.level }

theorem no_collision_if_decision_still_needed (b : Body) : ¬ Collide fbihRegistry cantonAgreementAndDecision b :=
  fun ⟨_, _, _, hp, hn⟩ => hn (Or.inr hp.2.2)

end BihLaw.Findings.Bih1926
