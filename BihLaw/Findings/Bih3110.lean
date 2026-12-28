import BihLaw.Defeasible

/-!
# BIH-3110: the day the Srednjobosanski kanton rulebook on descriptive grades entered into force: its adoption (7/16 čl. 2) vs not before publication in the canton's gazette (Constitution of the canton čl. 34 st. 1)

Formalized in MH-2160, on the reading of BIH-2995.

Modelling choices.
* Situation: an act of a cantonal body with its kind, the day of its adoption and the day of its publication in the canton's gazette. The rulebook was adopted by the minister
  on 3 June 2016 and published in 7/16 of 27 June 2016 (`meta.json`).
* **Entry into force and application are kept apart.** Conduct: the day from which the act is held to be in force, and the day from which its new rules on grades are applied.
  Čl. 1 of the rulebook (its second paragraph) applies those rules 'od početka školske godine 2016./2017.', which is 1 September 2016 (Zakon o osnovnoj školi čl. 20 st. 1), after publication.
* **The later day of application does not remove the clash.** Čl. 2 and čl. 34 st. 1 use the same words, 'stupa na snagu' and 'stupaju na snagu', and čl. 34 has no exception for a
  regulation applied later. The third paragraph of čl. 1 (the old st. 3 of čl. 14 becomes st. 4) has no later day at all. That čl. 34 does not mean application is an
  inference from its words; `no_collision_if_only_application` proves the other reading.
* **A minister's rulebook is a 'propis'.** The Constitution čl. 56 tač. d) has ministers 'donošenje propisa u cilju omogućavanja izvršavanja zakona'. The FBiH Zakon o
  organizaciji organa uprave (35/05), which covers cantonal bodies too, says the same in čl. 66 st. 2 ('pravilnik kao provedbeni propis'), and its čl. 68 st. 6 has
  regulations under a cantonal law published in the canton's gazette. An amending rulebook is a rulebook. So no open term is needed.
* Čl. 34 st. 1 lets a regulation fix its own day ('kao što je u njima utvrđeno') only from publication on ('ali ne prije nego što'), so it does not yield to čl. 2.
* Čl. 34 st. 2 lets regulations be published in the Federation's gazette too ('mogu se objavljivati'); it does not replace the publication st. 1 names.
-/

namespace BihLaw.Findings.Bih3110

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
  /-- it is the amending rulebook 7/16 on descriptive grades in primary schools -/
  descriptiveGradesRulebook : Bool
  kind : Kind
  /-- the day it was adopted -/
  adopted : Nat
  /-- the day it was published in the canton's gazette -/
  published : Nat
  deriving Repr

/-- From when an act is treated as law. -/
structure Days where
  /-- the day from which it is held to be in force ('stupa na snagu') -/
  inForce : Nat
  /-- the day from which its new rules are applied ('primjenjivat će se od') -/
  appliedFrom : Nat
  deriving Repr

/-- Čl. 2: "Ovaj Pravilnik stupa na snagu danom donošenja i bit će objavljen u Službenim novinama Kantona Središnja Bosna." The condition is that the act is this rulebook;
its publication is ordered too, but entry into force does not wait for it. The article says nothing about application. -/
def ownDay : Norm Act Days :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
                act := "Pravilnik o dopunama Pravilnika o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi",
                gazette := "Službene novine Srednjobosanskog kantona 7/16", article := "čl. 2" }
    scope := fun a => a.descriptiveGradesRulebook = true ∧ a.kind = .rulebook
    deontic := .duty fun a d => d.inForce = a.adopted }

/-- Constitution of the canton čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni u službenim novinama
Kantona." Every cantonal regulation; no exception is written, also none for one applied later. -/
def notBeforePublication : Norm Act Days :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .constitution, act := "Ustav Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
                article := "čl. 34 st. 1" }
    scope := fun a => a.kind ≠ .individual
    deontic := .duty fun a d => a.published ≤ d.inForce }

/-- The rulebook as adopted on 3 June 2016 and published on 27 June 2016. -/
def witness : Act := ⟨true, .rulebook, 20160603, 20160627⟩

/-- The two collide whenever the rulebook is published after the day of its adoption. -/
theorem collide {a : Act} (hr : a.descriptiveGradesRulebook = true) (hk : a.kind = .rulebook) (h : a.adopted < a.published) :
    Collide ownDay notBeforePublication a := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hk⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · show a.kind ≠ .individual
    rw [hk]; decide
  · intro d ⟨h1, h2⟩
    have h1' : d.inForce = a.adopted := h1
    have h2' : a.published ≤ d.inForce := h2
    omega

/-- The witness in words: the rulebook adopted on 3 June 2016 enters into force that day by its own čl. 2, and not before 27 June 2016 by the canton's Constitution. No day
of entry into force meets both, whatever the day of application. The ranks differ and neither norm yields. -/
theorem conflict : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide rfl rfl (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the Constitution's. -/
theorem constitution_prevails : Prevails notBeforePublication ownDay witness :=
  (superior_beats_posterior (a := notBeforePublication) (b := ownDay) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (collide (a := witness) rfl rfl (by decide)).2.1 (collide (a := witness) rfl rfl (by decide)).1).2

/-- Control: published by the day of its adoption, the rulebook meets both. -/
theorem no_collision_if_published_by_adoption {a : Act} (h : a.published ≤ a.adopted) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => hc.2.2 ⟨a.adopted, a.adopted⟩ ⟨rfl, h⟩

/-- The reading not taken: čl. 34 st. 1 only keeps the rules of a regulation from being applied before publication. -/
def notAppliedBeforePublication : Norm Act Days :=
  { notBeforePublication with deontic := .duty fun a d => a.published ≤ d.appliedFrom }

/-- Control: on that reading nothing collides. In force on 3 June and applied from 1 September 2016, as čl. 1 has it, the rulebook meets both. -/
theorem no_collision_if_only_application : ¬ Collide ownDay notAppliedBeforePublication witness :=
  fun hc => hc.2.2 ⟨20160603, 20160901⟩ ⟨rfl, (by decide : (20160627 : Nat) ≤ 20160901)⟩

end BihLaw.Findings.Bih3110
