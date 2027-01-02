import BihLaw.Defeasible

/-!
# BIH-4422: the day the Kanton 10 decision on the base of the maintenance aid entered into force: its adoption (8/25 točka IV) vs not before publication in the canton's gazette (Constitution of the canton čl. 29)

Formalized in MH-3760. The same clause of the Constitution against a law: BIH-3270. A decision of a Government under the same words in another canton: BIH-2994.

Modelling choices.
* Situation: an act of a cantonal body with the day of its adoption and the day of its publication in the canton's gazette. Conduct: the day from which it is held to be
  in force. One act enters into force on one day.
* The Government adopted the decision on 21 July 2025; it was published in 8/25 of 26 September 2025 (`meta.json`).
* **'Propisi' is an open term here.** The Constitution does not define it, and the decision only sets an amount. For a 'propis': the Zakon o socijalnoj skrbi has the
  Government set the base by a decision (čl. 20), and the aid of every claimant is worked out from it; čl. 42 of the Constitution calls an act the Government makes in
  place of the Assembly a 'propis'. Against: the Constitution also speaks of 'odluke' (čl. 15, 24, 28) and does not say which of them are 'propisi'. In BIH-3270 the act is a law, which
  čl. 26 tač. e names among the 'propisi', so no open term was needed there. If the decision is none, nothing collides (`no_collision_if_not_regulation`).
* Čl. 29 stands among the rules on the legislature. Read as binding only the Assembly's acts it would not reach the decision (`no_collision_if_assembly_only`); its words
  are 'Propisi Županije', without that limit.
* Čl. 29 lets a regulation fix its own day ('kao što je u njima određeno'), but only from publication on ('ali ne prije nego što'), so it does not yield to točka IV.
-/

namespace BihLaw.Findings.Bih4422

open BihLaw

/-- An act of a cantonal body. Days are written `YYYYMMDD`. -/
structure Act where
  /-- it is the Government's decision of 2025 on the base of the maintenance aid -/
  baseDecision : Bool
  /-- it was adopted by the Assembly (the decision was adopted by the Government) -/
  byAssembly : Bool
  /-- the day it was adopted -/
  adopted : Nat
  /-- the day it was published in the canton's gazette -/
  published : Nat
  deriving Repr

def constitution : Source :=
  { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
    article := "čl. 29" }

/-- Whether the act is one of the 'Propisi Županije' of čl. 29. -/
def regulation : OpenTerm Act :=
  { term := "Propisi Županije"
    source := constitution
    decidedBy := "the body or court that has to say whether the decision was in force before its publication, in the end the Constitutional Court of the Federation"
    why := "the Constitution does not define 'propisi' and does not say whether a decision of the Government that only sets an amount is one" }

/-- Točka IV: "Ova Odluka stupa na snagu danom donošenja, a objavit će se u «Narodnim novinama Hercegbosanske županije»." The condition is that the act is this decision;
its publication is ordered too, but entry into force does not wait for it. -/
def ownDay : Norm Act Nat :=
  { source := { jurisdiction := .canton "10", rank := .bylaw, act := "Odluka o visini osnovice pomoći za uzdržavanje",
                gazette := "Narodne novine Hercegbosanske županije 8/25", article := "čl. IV" }
    scope := fun a => a.baseDecision = true
    deontic := .duty fun a d => d = a.adopted }

/-- Constitution of the canton čl. 29: "Propisi Županije stupaju na snagu kao što je u njima određeno, ali ne prije nego što budu objavljeni u službenom glasilu
Županije." Every regulation of the canton; no exception is written. -/
def notBeforePublication : Norm Act Nat :=
  { source := constitution
    scope := fun a => regulation.Holds a
    deontic := .duty fun a d => a.published ≤ d }

/-- The Government's decision as adopted on 21 July 2025 and published on 26 September 2025. -/
def witness : Act := ⟨true, false, 20250721, 20250926⟩

/-- The two collide whenever the decision is a regulation and is published after the day of its adoption. -/
theorem collide {a : Act} (hd : a.baseDecision = true) (hp : regulation.Holds a) (h : a.adopted < a.published) :
    Collide ownDay notBeforePublication a := by
  refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hp, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = a.adopted := h1
  have h2' : a.published ≤ d := h2
  omega

/-- The witness in words: the decision adopted on 21 July 2025 enters into force that day by its own točka IV and, if it is a 'propis', not before 26 September 2025 by
the canton's Constitution. No day meets both. The ranks differ and neither norm yields. -/
theorem conflict (h : Determined [regulation] witness) : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide rfl (h regulation (by simp)) (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the Constitution's, if the decision is a 'propis'. -/
theorem constitution_prevails (h : Determined [regulation] witness) : Prevails notBeforePublication ownDay witness :=
  (superior_beats_posterior (a := notBeforePublication) (b := ownDay) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl (h regulation (by simp))) (Norm.applies_of_no_exceptions rfl rfl)).2

/-- Control: if the decision is no 'propis', čl. 29 does not govern it. -/
theorem no_collision_if_not_regulation {a : Act} (h : ¬ regulation.Holds a) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => h hc.2.1.1

/-- Control: published by the day of its adoption, the decision meets both. -/
theorem no_collision_if_published_by_adoption {a : Act} (h : a.published ≤ a.adopted) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => hc.2.2 a.adopted ⟨rfl, h⟩

/-- The reading not taken: čl. 29 binds only the regulations of the Assembly. -/
def assemblyOnly : Norm Act Nat :=
  { notBeforePublication with scope := fun a => a.byAssembly = true ∧ regulation.Holds a }

theorem no_collision_if_assembly_only {a : Act} (h : a.byAssembly = false) : ¬ Collide ownDay assemblyOnly a :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

end BihLaw.Findings.Bih4422
