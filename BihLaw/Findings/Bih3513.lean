import BihLaw.Defeasible

/-!
# BIH-3513: requests of the premier of Bosansko-podrinjski kanton to the Constitutional Court of BiH (Constitution of the canton čl. 33a tač. c) vs the closed list of those who may start a dispute (BiH Constitution čl. VI st. 3 tač. a)

Formalized in MH-2428.

Modelling choices.
* Situation: a submission of the premier to the Constitutional Court of BiH, by the kind of proceeding it is to start. Conduct: whether it is made.
* **'Zahtjev'** (čl. 33a tač. c) is read as reaching a request that starts a dispute under čl. VI st. 3 a). The item says it once for both
  constitutional courts, and before the Court of the Federation it means the review of regulations (FBiH Constitution čl. IV.C.10 st. 2: 'na zahtjev
  Premijera, kantona …'). The rules of the Court of BiH call 'zahtjev' what starts a proceeding under čl. VI st. 3 a) and c) (čl. 19, 21 st. 1, 4) and
  'apelacija' what starts one under st. 3 b) (čl. 21 st. 2). They are later than the item (5/03), so they show usage only. The other reading, that the item
  means only appeals, is `no_collision_if_only_appeals`.
* **The list of čl. VI st. 3 a) is read as closed**: it names persons and shares of members, and the rules reject a request of a 'neovlašteno lice' (čl. 19
  tač. c). It has no word 'samo'. Read as not forbidding others, nothing collides (`no_collision_if_list_open`).
* The premier of a canton is on no line of that list, nor is any other body of a canton.
* Two legal orders, neither text yields (`unsettled_of_order_ne`). The BiH Constitution is the norm to apply (`state_constitution_prevails`).
-/

namespace BihLaw.Findings.Bih3513

open BihLaw

/-- The proceeding the premier's submission is to start before the Constitutional Court of BiH. -/
inductive Proceeding where
  /-- a dispute under čl. VI st. 3 a), such as whether a law of an entity accords with the BiH Constitution -/
  | dispute
  /-- an appeal against a judgment, čl. VI st. 3 b) -/
  | appeal
  deriving Repr, DecidableEq

/-- What the premier does. -/
inductive Step where
  | submits
  | refrains
  deriving Repr, DecidableEq

/-- Constitution of the canton čl. 33a: "Premijer Bosansko-podrinjskog kantona Goražde nadležan je za: … c) podnošenje zahtjeva Ustavnom sudu
Federacije i Ustavnom sudu Bosne i Hercegovine". No condition: the item names no kind of proceeding. -/
def premierRequests : Norm Proceeding Step :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution, act := "Ustav Bosansko-podrinjskog kantona Goražde",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04",
                article := "čl. 33a tač. c" }
    scope := fun _ => True
    deontic := .permission fun _ c => c = .submits }

/-- BiH Constitution čl. VI st. 3 a): "Sporove može pokrenuti član Predsjedništva, predsjedavajući Vijeća ministara, predsjedavajući, ili njegov
zamjenik, bilo kojeg doma Parlamentarne skupštine; jedna četvrtina članova/ delegata bilo kojeg doma Parlamentarne skupštine, ili jedna četvrtina članova
bilo kojeg doma zakonodavnog organa jednog entiteta." Condition: a dispute of that item. A premier of a canton, not on the list, does not start it. -/
def closedList : Norm Proceeding Step :=
  { source := { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
                gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09",
                article := "čl. VI st. 3 tač. a" }
    scope := fun p => p = .dispute
    deontic := .duty fun _ c => c = .refrains }

/-- The witness in words: the premier asks the Constitutional Court of BiH whether a law of the Federation accords with the BiH Constitution. The
canton's Constitution gives the premier the power to submit requests to that Court; the BiH Constitution does not name the premier among those who may
start such a dispute. -/
theorem conflict : GenuineConflict premierRequests closedList :=
  ⟨.dispute,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ⟨.submits, rfl, fun h => Step.noConfusion h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The BiH Constitution is the norm to apply. -/
theorem state_constitution_prevails : Prevails closedList premierRequests .dispute := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨.superior, Or.inr (Or.inl ⟨rfl, rfl, Or.inr (Or.inr ⟨_, rfl⟩)⟩), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

/-- Control: nothing collides over an appeal. -/
theorem no_collision_on_appeal : ¬ Collide premierRequests closedList .appeal :=
  fun h => Proceeding.noConfusion h.2.1.1

/-- The reading not taken: the item means only appeals under čl. VI st. 3 b). -/
def premierAppealsOnly : Norm Proceeding Step :=
  { premierRequests with scope := fun p => p = .appeal }

/-- Control: on that reading no situation falls under both texts. -/
theorem no_collision_if_only_appeals (p : Proceeding) : ¬ Collide premierAppealsOnly closedList p :=
  fun h => Proceeding.noConfusion (h.1.1.symm.trans h.2.1.1)

/-- The second reading not taken: the list says who may start a dispute and forbids nobody else to try. -/
def openList : Norm Proceeding Step :=
  { closedList with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_list_open (p : Proceeding) : ¬ Collide premierRequests openList p :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih3513
