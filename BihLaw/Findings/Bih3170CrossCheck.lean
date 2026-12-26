import BihLaw.Defeasible

/-!
# BIH-3170, second formalization (MH-2399)

Written from the claim and the articles alone. Čl. 19 of the state law on the prohibition of discrimination fines a legal
person 2.500 to 6.500 KM if the misdemeanour of st. 1 is committed by not following a recommendation of the Ombudsman (st. 4)
and 3.500 to 10.000 KM if it is committed by not following a court's order (st. 5). A legal person may follow neither.

**One misdemeanour or two.** Both paragraphs grade "prekršaj iz stava (1)": the breach of one rule (čl. 2 st. 2) by one
continued discrimination of one offender. That is one misdemeanour described twice, and one fine has to fit both ranges;
čl. 21 of the state Zakon o prekršajima has nothing to join. If they are two, nothing collides (`no_collision_if_two`).

**The graver takes the case?** Both paragraphs are graver forms of st. 1, and neither grades the other. Reading st. 5 as
taking the case from st. 4 would leave no collision (`no_conflict_if_court_order_absorbs`); the article has no such words.
-/

namespace BihLaw.Findings.Bih3170CrossCheck

/-- A legal person is tried for one misdemeanour of čl. 19 st. 1. -/
structure Situation where
  legalPerson : Bool
  /-- It put a person in a worse position on a ground of čl. 2 st. 1, in a way described in čl. 3 and 4 (st. 1). -/
  discriminated : Bool
  /-- "propuštanjem da se postupi po preporuci Ombudsmena Bosne i Hercegovine" (st. 4). -/
  ignoredRecommendation : Bool
  /-- "propuštanjem da se postupi po nalogu suda" (st. 5). -/
  ignoredCourtOrder : Bool
  deriving Repr, DecidableEq

/-- The fine for that misdemeanour, in KM. -/
structure Fine where
  km : Nat
  deriving Repr, DecidableEq

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16", article }

/-- St. 5: "Ako se prekršaj iz stava (1) ovog člana učini propuštanjem da se postupi po nalogu suda, pravno lice će se
kazniti novčanom kaznom u iznosu od 3.500 KM do 10.000 KM": the court may choose any amount in the range. -/
def courtOrderRange : Norm Situation Fine :=
  { source := source "čl. 19 st. 5"
    enacted := 20090805
    scope := fun s => s.legalPerson = true ∧ s.discriminated = true ∧ s.ignoredCourtOrder = true
    deontic := .permission fun _ f => 3500 ≤ f.km ∧ f.km ≤ 10000 }

/-- St. 4: "Ako se prekršaj iz stava (1) ovog člana učini propuštanjem da se postupi po preporuci Ombudsmena Bosne i
Hercegovine, pravno lice će se kazniti novčanom kaznom u iznosu od 2.500 KM do 6.500 KM": no other amount is lawful. -/
def recommendationRange : Norm Situation Fine :=
  { source := source "čl. 19 st. 4"
    enacted := 20090805
    scope := fun s => s.legalPerson = true ∧ s.discriminated = true ∧ s.ignoredRecommendation = true
    deontic := .duty fun _ f => 2500 ≤ f.km ∧ f.km ≤ 6500 }

/-- A company went on paying a group of workers less, although the Ombudsman recommended to stop and a court then ordered
it to. -/
def witness : Situation :=
  { legalPerson := true, discriminated := true, ignoredRecommendation := true, ignoredCourtOrder := true }

/-- The conditions cross: either the recommendation or the order alone may be ignored. -/
theorem unsettled : ¬ Settled courtOrderRange recommendationRange ∧ ¬ Settled recommendationRange courtOrderRange :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with ignoredRecommendation := false }) ⟨rfl, rfl, rfl⟩
      (fun h => absurd h.2.2 (show ¬ (false = true) by decide)))
    (not_moreSpecific_of (t := { witness with ignoredCourtOrder := false }) ⟨rfl, rfl, rfl⟩
      (fun h => absurd h.2.2 (show ¬ (false = true) by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-3170.** A fine of 8.000 KM is allowed by st. 5 and above the ceiling of st. 4. One act, conditions that cross, no
clause on priority. (Mitigation could only lower a fine, so it does not touch the ceiling.) -/
theorem conflict : GenuineConflict courtOrderRange recommendationRange := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨8000⟩, ⟨by decide, by decide⟩, ?_⟩, unsettled⟩
  intro h; exact absurd h.2 (show ¬ (8000 ≤ 6500) by decide)

/-- Some fines fit both ranges, so this is no conflict of duties. -/
theorem common_fine (n : Nat) (h : 3500 ≤ n) (h' : n ≤ 6500) :
    (3500 ≤ n ∧ n ≤ 10000) ∧ (2500 ≤ n ∧ n ≤ 6500) := by omega

/-- Control: if st. 5 takes the case from st. 4, nothing collides. -/
theorem no_conflict_if_court_order_absorbs :
    ¬ GenuineConflict courtOrderRange
      { recommendationRange with exceptions := [⟨source "čl. 19 st. 5", fun s => s.ignoredCourtOrder = true⟩] } := by
  intro ⟨s, h⟩
  exact h.1.2.1.2 _ (List.Mem.head _) h.1.1.1.2.2

/-- Control: if they are two misdemeanours, each range bounds its own fine, and every fine st. 5 allows for the one goes
together with a lawful fine for the other. -/
theorem no_collision_if_two (order : Nat) (_ : 3500 ≤ order ∧ order ≤ 10000) :
    ∃ recommendation, 2500 ≤ recommendation ∧ recommendation ≤ 6500 := ⟨2500, by decide, by decide⟩

end BihLaw.Findings.Bih3170CrossCheck
