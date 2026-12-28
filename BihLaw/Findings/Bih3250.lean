import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3250: the day the Srednjobosanski kanton decree on police allowances entered into force: the day after its adoption (13/26 čl. 25) vs not before publication in the canton's gazette (Constitution of the canton čl. 34 st. 1)

Formalized in MH-2697, on the reading of BIH-2995.

Modelling choices.
* Situation: an act of a cantonal body with its kind, the day of its adoption and the day of its publication in the canton's gazette. Conduct: the day from which it is held
  to be in force. One act enters into force on one day.
* The Government adopted the decree on 29 October 2026; it was published in 13/26 of 13 November 2026 (`meta.json`: the running header of the issue's pages; the masthead
  prints 13 October, which is before the session that adopted the decree, so it is taken as a misprint).
* **This decree is a 'propis'.** The law it carries out, the canton's police pay law (11/11, 5/14, 6/19, 8/26), calls it one: čl. 31, which orders the Government to adopt it,
  is headed 'Propis o uvjetima i postupku ostvarivanja naknada', and čl. 29 speaks of the 'propisom iz člana 31. ovoga zakona'. The decree has general rules for all police
  officers of the canton and calls the decree it replaces one of the 'ranijih propisa' (heading of its second čl. 24). So no open term is needed, unlike for the decision
  of BIH-2994. Whether a decision of the Government is a 'propis' is not modelled.
* Čl. 34 st. 1 lets a regulation fix its own day ('kao što je u njima utvrđeno') only from publication on ('ali ne prije nego što'), so it does not yield to čl. 25.
* Čl. 34 st. 2 lets regulations be published in the Federation's gazette too ('mogu se objavljivati'); it does not replace the publication st. 1 names.
-/

namespace BihLaw.Findings.Bih3250

open BihLaw

/-- Acts of cantonal bodies. Only the first three are regulations. -/
inductive Kind where
  | law
  /-- 'uredba' of the Government -/
  | decree
  | rulebook
  /-- an act that decides a single case -/
  | individual
  deriving Repr, DecidableEq

/-- An act of a cantonal body. -/
structure Act where
  /-- it is the decree of 2026 on the allowances and supplements of police officers -/
  policeAllowancesDecree : Bool
  kind : Kind
  /-- the day it was adopted -/
  adopted : Date
  /-- the day it was published in the canton's gazette -/
  published : Date
  deriving Repr

/-- Čl. 25: "Ova Uredba stupa na snagu sljedećeg dana od dana donošenja i objavit će se u „Službenim novinama Srednjobosanskog kantona”." The condition is that the act is this
decree; its publication is ordered too, but entry into force does not wait for it. -/
def ownDay : Norm Act Date :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
                act := "Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 13/26", article := "čl. 25" }
    scope := fun a => a.policeAllowancesDecree = true ∧ a.kind = .decree
    deontic := .duty fun a d => d = a.adopted.next }

/-- Constitution of the canton čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni u službenim novinama
Kantona." Every cantonal regulation; no exception is written. -/
def notBeforePublication : Norm Act Date :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .constitution, act := "Ustav Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
                article := "čl. 34 st. 1" }
    scope := fun a => a.kind ≠ .individual
    deontic := .duty fun a d => a.published ≤ d }

/-- The decree as adopted on 29 October 2026 and published on 13 November 2026. -/
def witness : Act := ⟨true, .decree, ⟨2026, 10, 29⟩, ⟨2026, 11, 13⟩⟩

/-- By its own čl. 25 the decree is in force from 30 October 2026. -/
theorem own_day_of_witness : witness.adopted.next = ⟨2026, 10, 30⟩ := by decide

/-- The two collide whenever the decree is published later than the day after its adoption. -/
theorem collide {a : Act} (hr : a.policeAllowancesDecree = true) (hk : a.kind = .decree) (h : a.adopted.next < a.published) :
    Collide ownDay notBeforePublication a := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hk⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · show a.kind ≠ .individual
    rw [hk]; decide
  · intro d ⟨h1, h2⟩
    have h1' : d = a.adopted.next := h1
    have h2' : a.published ≤ d := h2
    rw [h1'] at h2'
    exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h2')

theorem collide_witness : Collide ownDay notBeforePublication witness :=
  collide rfl rfl (by show Date.key _ < Date.key _; decide)

/-- The witness in words: the decree adopted on 29 October 2026 enters into force on 30 October by its own čl. 25, and not before 13 November 2026 by the canton's
Constitution. No day meets both. The ranks differ and neither norm yields. -/
theorem conflict : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide_witness, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the Constitution's. -/
theorem constitution_prevails : Prevails notBeforePublication ownDay witness :=
  (superior_beats_posterior (a := notBeforePublication) (b := ownDay) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    collide_witness.2.1 collide_witness.1).2

/-- Control: published by the day after its adoption, the decree meets both. -/
theorem no_collision_if_published_by_next_day {a : Act} (h : a.published ≤ a.adopted.next) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => hc.2.2 a.adopted.next ⟨rfl, h⟩

end BihLaw.Findings.Bih3250
