import BihLaw.Defeasible

/-!
# BIH-3089: the day the Srednjobosanski kanton decision on the flat payment and other fees of the members of the Assembly entered into force: its adoption (2/26 čl. 4) vs not before publication in the canton's gazette (Constitution of the canton čl. 34 st. 1)

Formalized in MH-2693.

Modelling choices.
* Situation: an act of a cantonal body with the day of its adoption and the day of its publication in the canton's gazette. Conduct: the day from which it is held to be in
  force. One act enters into force on one day.
* The Assembly's Administrative Commission adopted the decision on 21 January 2026; it was published in 2/26 of 29 January 2026 (`meta.json`).
* **'Propis' is an open term here.** The Constitution does not define it and names 'zakon, drugi propis ili akt' side by side (čl. 38 st. 2 to 4, 39), so not every act of a
  cantonal body is one. For the decision: a law orders it (pay law 12/25 čl. 8 st. 2, 17 st. 2), it sets amounts for every member for an indefinite time (čl. 1, 2) and it ends
  earlier acts (čl. 3); the same law calls what the Commission decides on one person's request a 'pojedinačna odluka' (čl. 13 st. 5). Against: a working body of the Assembly
  made it, while čl. 41 tač. c) has the Assembly itself adopt 'zakon i ostale propise', and it concerns only the Assembly's members and the outside members of its commissions.
  The conflict holds if the decision is a 'propis'; if not, nothing collides (`no_collision_if_not_regulation`).
* Čl. 34 st. 1 lets a regulation fix its own day only from publication on, so it does not yield to čl. 4. St. 2 lets regulations be published in the Federation's gazette
  too; it does not replace the publication st. 1 names.
-/

namespace BihLaw.Findings.Bih3089

open BihLaw

/-- An act of a cantonal body. Days are written `YYYYMMDD`. -/
structure Act where
  /-- it is the decision of 2026 of the Assembly's Administrative Commission on the flat payment and other fees -/
  feesDecision : Bool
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

/-- Čl. 4: "Ova Odluka slupa na snagu danom donošenja i objavit će se u „Službenim novinama Srednjobosanskog kantona“." ('slupa' is printed for 'stupa'). The condition is
that the act is this decision; its publication is ordered too, but entry into force does not wait for it. -/
def ownDay : Norm Act Nat :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Odluka o visini paušala i drugih naknada",
                gazette := "Službene novine Srednjobosanskog kantona 2/26", article := "čl. 4" }
    scope := fun a => a.feesDecision = true
    deontic := .duty fun a d => d = a.adopted }

/-- Constitution of the canton čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni u službenim novinama
Kantona." Every cantonal regulation; no exception is written. -/
def notBeforePublication : Norm Act Nat :=
  { source := constitution
    scope := fun a => regulation.Holds a
    deontic := .duty fun a d => a.published ≤ d }

/-- The decision as adopted on 21 January 2026 and published on 29 January 2026. -/
def witness : Act := ⟨true, 20260121, 20260129⟩

/-- The two collide whenever the decision is a regulation and is published after the day of its adoption. -/
theorem collide {a : Act} (hd : a.feesDecision = true) (hp : regulation.Holds a) (h : a.adopted < a.published) :
    Collide ownDay notBeforePublication a := by
  refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hp, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = a.adopted := h1
  have h2' : a.published ≤ d := h2
  omega

/-- The witness in words: the decision adopted on 21 January 2026 enters into force that day by its own čl. 4 and, if it is a 'propis', not before 29 January 2026 by the
canton's Constitution. No day meets both. The ranks differ and neither norm yields. -/
theorem conflict (h : Determined [regulation] witness) : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide rfl (h regulation (by simp)) (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the decision is no 'propis', čl. 34 st. 1 does not govern it. -/
theorem no_collision_if_not_regulation {a : Act} (h : ¬ regulation.Holds a) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => h hc.2.1.1

/-- Control: published by the day of its adoption, the decision meets both. -/
theorem no_collision_if_published_by_adoption {a : Act} (h : a.published ≤ a.adopted) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => hc.2.2 a.adopted ⟨rfl, h⟩

end BihLaw.Findings.Bih3089
