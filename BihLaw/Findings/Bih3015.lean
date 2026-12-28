import BihLaw.Defeasible

/-!
# BIH-3015: dismissal of a civil servant of an independent body of the City of Sarajevo: by the head of the body (Zakon o državnoj službi u Kantonu Sarajevo čl. 53 st. 1, 20 st. 1) vs by the mayor of the City (Ustav Kantona Sarajevo čl. 4c st. 7 item 2)

Formalized in MH-2092. Rejected: in the bodies of the City the mayor is the 'rukovodilac organa državne službe' of čl. 53 st. 1 (`not_genuine`).

**Who is the 'rukovodilac organa državne službe' in the City?** The law does not define the term. Read as the mayor, because:
* the FBiH Zakon o organizaciji organa uprave (35/05), under which the City's bodies are founded (Ustav čl. 4c st. 8), has the mayor lead 'svim gradskim
  službama za upravu i gradskim upravnim organizacijama' (čl. 62 st. 1). The director of a city organisation leads its work 'u skladu sa propisom'
  of the council (st. 3);
* the decision on the rights of civil servants is given there to the minister (čl. 56 st. 2) and to the director of an independent federal or
  cantonal body (čl. 60 st. 1, 3). No such power is given to the director of a city organisation, and the mayor issues the rulebook on its internal
  organisation (čl. 52 st. 1 item 4), which for a cantonal organisation its own head issues (item 2);
* the civil service law fits this: where it writes 'Rukovodilac organa državne službe, Gradonačelnik ili načelnik' it goes through the levels of čl. 1
  st. 2 (Canton, City, municipality), as in čl. 74 st. 5 on the rulebooks on internal organisation, which in the City only the mayor issues;
* it uses 'rukovodilac organa državne službe' alone for every body in rules that must reach the City too (čl. 28, 40, 41, 53, 61, 66). If the mayor were not
  meant there, nobody could grade, suspend or dismiss a servant in the City's services for administration, which have no other head.

Against it: čl. 9 st. 2 item b and čl. 20 know a 'rukovodilac samostalne gradske uprave i samostalne gradske upravne organizacije', whom the mayor
appoints, and čl. 34, 39, 43 and 69 name the mayor beside the 'rukovodilac', which can be read as a contrast. On that reading the conflict stands
(`conflict_if_head_of_body`). The law has to be read in line with the Constitution where its words allow it, and here they do.

The mayor's competence is read as exclusive: one dismissal has one deciding office. The rejection does not rest on this point.
-/

namespace BihLaw.Findings.Bih3015

open BihLaw

/-- A body of the civil service in the canton (law čl. 1 st. 2). -/
inductive Body where
  /-- An independent administration or administrative organisation of the canton. -/
  | cantonalIndependent
  /-- A service for administration of the City (35/05 čl. 50 st. 1, 2). -/
  | cityService
  /-- An independent administration or administrative organisation of the City (law čl. 9 st. 2 item b). -/
  | cityIndependent
  deriving Repr, DecidableEq

/-- The office that dismisses a civil servant of the body. -/
inductive Office where
  | director
  | mayor
  deriving Repr, DecidableEq

/-- Čl. 53 st. 1: "Državnog službenika razrješava rukovodilac organa državne službe." It has no condition on the ground of the dismissal, and governs the
bodies of the Canton, the City and the municipalities. `head` says who the 'rukovodilac' of each body is. -/
def civilServiceLaw (head : Body → Office) : Norm Body Office :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o državnoj službi u Kantonu Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 31/16, 45/19, 6/25", article := "čl. 53 st. 1" }
    scope := fun _ => True
    deontic := .duty fun b o => o = head b }

/-- Ustav čl. 4c st. 7 item 2: "Gradonačelnik je nadležan za: … 2. imenovanje i smjenjivanje državnih službenika i namještenika". It governs the civil
servants of the City. -/
def constitution : Norm Body Office :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
                article := "čl. 4c st. 7 tač. 2" }
    scope := fun b => b = .cityService ∨ b = .cityIndependent
    deontic := .duty fun _ o => o = .mayor }

/-- The reading taken (35/05 čl. 62 st. 1): the mayor leads every body of the City. -/
def headUnderOrganisationLaw : Body → Office
  | .cantonalIndependent => .director
  | .cityService => .mayor
  | .cityIndependent => .mayor

/-- The other reading: an independent city body has its own head in the sense of čl. 53 (law čl. 20 st. 1). -/
def headOfEachBody : Body → Office
  | .cantonalIndependent => .director
  | .cityService => .mayor
  | .cityIndependent => .director

/-- On the reading taken a dismissal by the mayor honours both norms in every body of the City. -/
theorem no_collision (b : Body) : ¬ Collide (civilServiceLaw headUnderOrganisationLaw) constitution b := by
  intro ⟨_, hb, hc⟩
  apply hc .mayor
  rcases hb.1 with h | h <;> subst h <;> exact ⟨rfl, rfl⟩

/-- So the two norms do not conflict. -/
theorem not_genuine : ¬ GenuineConflict (civilServiceLaw headUnderOrganisationLaw) constitution :=
  fun ⟨b, hc, _⟩ => no_collision b hc

/-- Control: if the director were the 'rukovodilac' of an independent city body, the law and the Constitution would name two offices for one dismissal. -/
theorem conflict_if_head_of_body : GenuineConflict (civilServiceLaw headOfEachBody) constitution :=
  ⟨.cityIndependent,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (Or.inr rfl),
      fun _ h => Office.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3015
