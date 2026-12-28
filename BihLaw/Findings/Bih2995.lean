import BihLaw.Defeasible

/-!
# BIH-2995: the day the Srednjobosanski kanton rulebook on assessing teachers entered into force: its adoption (7/21 čl. 41) vs not before publication in the canton's gazette (Constitution of the canton čl. 34 st. 1)

Formalized in MH-2081.

Modelling choices.
* Situation: an act of a cantonal body with its kind, the day of its adoption and the day of its publication in the canton's gazette. Conduct: the day from which it is held
  to be in force. One act enters into force on one day.
* The rulebook was adopted by the minister on 10 June 2021 and published in 7/21 of 29 July 2021 (`meta.json`).
* **A minister's rulebook is a 'propis'.** The Constitution čl. 56 tač. d) has ministers 'donošenje propisa u cilju omogućavanja izvršavanja zakona'. The FBiH Zakon o
  organizaciji organa uprave (35/05), which binds cantonal bodies too, says the same in čl. 66 st. 2 ('pravilnik kao provedbeni propis'), and its čl. 68 st. 6 has rulebooks
  under a cantonal law published in the canton's gazette. So no open term is needed here.
* Čl. 34 st. 1 lets a regulation fix its own day ('kao što je u njima utvrđeno') only from publication on ('ali ne prije nego što'), so it does not yield to čl. 41.
* Čl. 34 st. 2 lets regulations be published in the Federation's gazette too ('mogu se objavljivati'); it does not replace the publication st. 1 names.
* The amending rulebooks 4/22, 6/23 and 2/25 are other acts and are not modelled.
-/

namespace BihLaw.Findings.Bih2995

open BihLaw

/-- Acts of cantonal bodies. Only the first three are regulations. -/
inductive Kind where
  | law
  | decree
  /-- 'pravilnik' of a minister -/
  | rulebook
  /-- an act that decides a single case -/
  | individual
  deriving Repr, DecidableEq

/-- An act of a cantonal body. Days are written `YYYYMMDD`. -/
structure Act where
  /-- it is the rulebook on assessing teachers of 2021 -/
  teacherRulebook : Bool
  kind : Kind
  /-- the day it was adopted -/
  adopted : Nat
  /-- the day it was published in the canton's gazette -/
  published : Nat
  deriving Repr

/-- Čl. 41: "Ovaj pravilnik stupa na snagu danom donošenja i objavit će se u „Službenim novinama Srednjobosanskog kantona“." The condition is that the act is this rulebook;
its publication is ordered too, but entry into force does not wait for it. -/
def ownDay : Norm Act Nat :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
                act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu",
                gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article := "čl. 41" }
    scope := fun a => a.teacherRulebook = true ∧ a.kind = .rulebook
    deontic := .duty fun a d => d = a.adopted }

/-- Constitution of the canton čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni u službenim novinama
Kantona." Every cantonal regulation; no exception is written. -/
def notBeforePublication : Norm Act Nat :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .constitution, act := "Ustav Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
                article := "čl. 34 st. 1" }
    scope := fun a => a.kind ≠ .individual
    deontic := .duty fun a d => a.published ≤ d }

/-- The rulebook as adopted on 10 June 2021 and published on 29 July 2021. -/
def witness : Act := ⟨true, .rulebook, 20210610, 20210729⟩

/-- The two collide whenever the rulebook is published after the day of its adoption. -/
theorem collide {a : Act} (hr : a.teacherRulebook = true) (hk : a.kind = .rulebook) (h : a.adopted < a.published) :
    Collide ownDay notBeforePublication a := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hk⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · show a.kind ≠ .individual
    rw [hk]; decide
  · intro d ⟨h1, h2⟩
    have h1' : d = a.adopted := h1
    have h2' : a.published ≤ d := h2
    omega

/-- The witness in words: the rulebook adopted on 10 June 2021 enters into force that day by its own čl. 41, and not before 29 July 2021 by the canton's Constitution. No
day meets both. The ranks differ and neither norm yields. -/
theorem conflict : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide rfl rfl (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the Constitution's. -/
theorem constitution_prevails : Prevails notBeforePublication ownDay witness :=
  (superior_beats_posterior (a := notBeforePublication) (b := ownDay) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (collide (a := witness) rfl rfl (by decide)).2.1 (collide (a := witness) rfl rfl (by decide)).1).2

/-- Control: published by the day of its adoption, the rulebook meets both. -/
theorem no_collision_if_published_by_adoption {a : Act} (h : a.published ≤ a.adopted) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => hc.2.2 a.adopted ⟨rfl, h⟩

end BihLaw.Findings.Bih2995
