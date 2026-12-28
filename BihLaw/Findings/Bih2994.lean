import BihLaw.Defeasible

/-!
# BIH-2994: the day the Srednjobosanski kanton decision on the commission for appeals entered into force: its adoption (7/26 čl. 11) vs not before publication in the canton's gazette (Constitution of the canton čl. 34 st. 1)

Formalized in MH-2081.

Modelling choices.
* Situation: an act of a cantonal body with the day of its adoption and the day of its publication in the canton's gazette. Conduct: the day from which it is held to be in
  force. One act enters into force on one day.
* The Government adopted the decision on 21 May 2026; it was published in 7/26 of 9 June 2026 (`meta.json`).
* **'Propis' is an open term here.** The Constitution does not define it and names 'zakon, drugi propis ili akt' side by side (čl. 38 st. 2 to 4, 39), so not every act of a
  cantonal body is one. For the decision: it sets up a body that decides parties' appeals for an indefinite number of cases (čl. 1), lays down who may sit on it (čl. 2) and
  ends earlier decisions (čl. 10). Against: it can be seen as an act by which the Government organises its own expert body ('stručni organ Vlade', čl. 1). Čl. 56 tač. d)
  speaks of what ministers adopt, not of the Government. The conflict holds if the decision is a 'propis'; if not, nothing collides (`no_collision_if_not_regulation`).
* Čl. 34 st. 1 lets a regulation fix its own day only from publication on, so it does not yield to čl. 11. St. 2 lets regulations be published in the Federation's
  gazette too; it does not replace the publication st. 1 names.
-/

namespace BihLaw.Findings.Bih2994

open BihLaw

/-- An act of a cantonal body. Days are written `YYYYMMDD`. -/
structure Act where
  /-- it is the Government's decision of 2026 on the commission for second-instance administrative decisions -/
  commissionDecision : Bool
  /-- the day it was adopted -/
  adopted : Nat
  /-- the day it was published in the canton's gazette -/
  published : Nat
  deriving Repr

def constitution : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .constitution, act := "Ustav Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
    article := "čl. 34 st. 1" }

/-- Whether the act is one of the 'Kantonalni propisi' of čl. 34 st. 1. -/
def regulation : OpenTerm Act :=
  { term := "Kantonalni propisi"
    source := constitution
    decidedBy := "the body or court that has to say whether the decision was in force before its publication, in the end the Constitutional Court of the Federation"
    why := "the Constitution does not define 'propis' and names 'zakon, drugi propis ili akt' side by side (čl. 38, 39)" }

/-- Čl. 11: "Ova Odluka stupa na snagu danom donošenja i bit će objavljena u „Službenim novinama Srednjobosanskog kantona”." The condition is that the act is this decision;
its publication is ordered too, but entry into force does not wait for it. -/
def ownDay : Norm Act Nat :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Odluka o osnivanju Komisije za drugostepeno upravno rješavanje",
                gazette := "Službene novine Srednjobosanskog kantona 7/26", article := "čl. 11" }
    scope := fun a => a.commissionDecision = true
    deontic := .duty fun a d => d = a.adopted }

/-- Constitution of the canton čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni u službenim novinama
Kantona." Every cantonal regulation; no exception is written. -/
def notBeforePublication : Norm Act Nat :=
  { source := constitution
    scope := fun a => regulation.Holds a
    deontic := .duty fun a d => a.published ≤ d }

/-- The decision as adopted on 21 May 2026 and published on 9 June 2026. -/
def witness : Act := ⟨true, 20260521, 20260609⟩

/-- The two collide whenever the decision is a regulation and is published after the day of its adoption. -/
theorem collide {a : Act} (hd : a.commissionDecision = true) (hp : regulation.Holds a) (h : a.adopted < a.published) :
    Collide ownDay notBeforePublication a := by
  refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hp, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = a.adopted := h1
  have h2' : a.published ≤ d := h2
  omega

/-- The witness in words: the decision adopted on 21 May 2026 enters into force that day by its own čl. 11 and, if it is a 'propis', not before 9 June 2026 by the canton's
Constitution. No day meets both. The ranks differ and neither norm yields. -/
theorem conflict (h : Determined [regulation] witness) : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide rfl (h regulation (by simp)) (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the decision is no 'propis', čl. 34 st. 1 does not govern it. -/
theorem no_collision_if_not_regulation {a : Act} (h : ¬ regulation.Holds a) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => h hc.2.1.1

/-- Control: published by the day of its adoption, the decision meets both. -/
theorem no_collision_if_published_by_adoption {a : Act} (h : a.published ≤ a.adopted) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => hc.2.2 a.adopted ⟨rfl, h⟩

end BihLaw.Findings.Bih2994
