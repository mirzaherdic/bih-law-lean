import BihLaw.Defeasible

/-!
# BIH-3088: the day the Srednjobosanski kanton decree on allowances and the supplement to pay entered into force: its adoption (2/26 čl. 18) vs not before publication in the canton's gazette (Constitution of the canton čl. 34 st. 1)

Formalized in MH-2693.

Modelling choices.
* Situation: an act of a cantonal body with its kind, the day of its adoption and the day of its publication in the canton's gazette. Conduct: the day from which it is held
  to be in force. One act enters into force on one day.
* The Government adopted the decree on 19 January 2026; it was published in 2/26 of 29 January 2026 (`meta.json`).
* **The decree is a 'propis'.** It has general rules for all civil servants and employees of the cantonal administration (čl. 1) and was made under the pay law (12/25) čl. 39
  ('utvrđuju se uredbom Vlade Kantona'); čl. 40 st. 1 of that law calls it 'propis iz člana 39. ovog Zakona'. So no open term is needed here.
* Čl. 34 st. 1 lets a regulation fix its own day ('kao što je u njima utvrđeno') only from publication on ('ali ne prije nego što'), so it does not yield to čl. 18.
* Čl. 34 st. 2 lets regulations be published in the Federation's gazette too ('mogu se objavljivati'); it does not replace the publication st. 1 names.
-/

namespace BihLaw.Findings.Bih3088

open BihLaw

/-- Acts of cantonal bodies. An act that decides a single case is no regulation. -/
inductive Kind where
  | law
  /-- 'uredba' of the Government -/
  | decree
  /-- 'pravilnik' of a minister -/
  | rulebook
  /-- an act that decides a single case -/
  | individual
  deriving Repr, DecidableEq

/-- An act of a cantonal body. Days are written `YYYYMMDD`. -/
structure Act where
  /-- it is the decree of 2026 on allowances and the supplement to pay -/
  allowancesDecree : Bool
  kind : Kind
  /-- the day it was adopted -/
  adopted : Nat
  /-- the day it was published in the canton's gazette -/
  published : Nat
  deriving Repr

/-- Čl. 18: "Ova Uredba stupa na snagu danom donošenja i objavit će se u „Službenim novinama Srednjobosanskog kantona“." The condition is that the act is this decree; its
publication is ordered too, but entry into force does not wait for it. -/
def ownDay : Norm Act Nat :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
                act := "Uredba o naknadama koje nemaju karakter plate i dodatku na platu",
                gazette := "Službene novine Srednjobosanskog kantona 2/26", article := "čl. 18" }
    scope := fun a => a.allowancesDecree = true ∧ a.kind = .decree
    deontic := .duty fun a d => d = a.adopted }

/-- Constitution of the canton čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni u službenim novinama
Kantona." Every cantonal regulation; no exception is written. -/
def notBeforePublication : Norm Act Nat :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .constitution, act := "Ustav Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
                article := "čl. 34 st. 1" }
    scope := fun a => a.kind ≠ .individual
    deontic := .duty fun a d => a.published ≤ d }

/-- The decree as adopted on 19 January 2026 and published on 29 January 2026. -/
def witness : Act := ⟨true, .decree, 20260119, 20260129⟩

/-- The two collide whenever the decree is published after the day of its adoption. -/
theorem collide {a : Act} (hr : a.allowancesDecree = true) (hk : a.kind = .decree) (h : a.adopted < a.published) :
    Collide ownDay notBeforePublication a := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hk⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · show a.kind ≠ .individual
    rw [hk]; decide
  · intro d ⟨h1, h2⟩
    have h1' : d = a.adopted := h1
    have h2' : a.published ≤ d := h2
    omega

/-- The witness in words: the decree adopted on 19 January 2026 enters into force that day by its own čl. 18, and not before 29 January 2026 by the canton's Constitution. It
is the act čl. 18 speaks of and a cantonal regulation. No day meets both. The ranks differ and neither norm yields. -/
theorem conflict : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide rfl rfl (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the Constitution's. -/
theorem constitution_prevails : Prevails notBeforePublication ownDay witness :=
  (superior_beats_posterior (a := notBeforePublication) (b := ownDay) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (collide (a := witness) rfl rfl (by decide)).2.1 (collide (a := witness) rfl rfl (by decide)).1).2

/-- Control: published by the day of its adoption, the decree meets both. -/
theorem no_collision_if_published_by_adoption {a : Act} (h : a.published ≤ a.adopted) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => hc.2.2 a.adopted ⟨rfl, h⟩

end BihLaw.Findings.Bih3088
