import BihLaw.Defeasible

/-!
# BIH-4446: the day the decision on the amount of the child allowance of Kanton 10 entered into force: its adoption (3/18 čl. 3) vs not before publication in the canton's gazette (Constitution of the canton čl. 29)

Formalized in MH-3765; the shape of BIH-3270 and BIH-2995.

Modelling choices.
* Situation: an act of the canton with the day of its adoption and of its publication in the canton's gazette. Conduct: the day from which it is held to be in
  force. One act enters into force on one day.
* The Government adopted the decision 'na sjednici održanoj dana 21. veljače 2018. godine' (preamble and signature, page 151 of the gazette); the issue, 3/18, is
  of 28 March 2018 (running header of the page).
* 'Propisi Županije': the decision fixes a monthly amount for every child and decides on nobody's own right, so it is a general act; the Constitution speaks of
  'zakona i drugih propisa' (čl. 41 a) and calls an act of the Government a 'propis' too (čl. 42 st. 2, decrees with the force of law). It does not define the
  word. The reading not taken, that a decision on an amount is none, is `no_collision_if_no_regulation`.
* Čl. 29 lets a regulation fix its own day ('kao što je u njima određeno'), but only from publication on ('ali ne prije nego što'), so it does not yield to čl. 3.
* The amending decision 4/24 (adopted 20 March 2024, published 3 May 2024, applied from 1 March 2024) has a like clause; it is another act and is not modelled.
-/

namespace BihLaw.Findings.Bih4446

open BihLaw

/-- An act of the canton's bodies. Days are written `YYYYMMDD`. -/
structure Act where
  /-- it is the decision 3/18 on the amount of the child allowance -/
  amountDecision : Bool
  /-- it lays down a rule for everyone it concerns, and does not decide a single case -/
  general : Bool
  /-- the day it was adopted -/
  adopted : Nat
  /-- the day it was published in the canton's gazette -/
  published : Nat
  deriving Repr

/-- Decision 3/18 čl. 3: 'Ova Odluka stupa na snagu danom donošenja, a objavit će se u „Narodnim novinama Hercegbosanske županije”.' -/
def ownDay : Norm Act Nat :=
  { source := { jurisdiction := .canton "10", rank := .bylaw, act := "Odluka o visini iznosa doplatka za djecu",
                gazette := "Narodne novine Hercegbosanske županije 3/18, 4/24", article := "čl. 3" }
    scope := fun a => a.amountDecision = true
    deontic := .duty fun a d => d = a.adopted }

/-- Constitution of the canton čl. 29: 'Propisi Županije stupaju na snagu kao što je u njima određeno, ali ne prije nego što budu objavljeni u službenom glasilu
Županije.' Condition: the act is a regulation, a general act. -/
def notBeforePublication : Norm Act Nat :=
  { source := { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
                gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
                article := "čl. 29" }
    scope := fun a => a.general = true
    deontic := .duty fun a d => a.published ≤ d }

/-- The decision as adopted on 21 February 2018 and published on 28 March 2018. -/
def witness : Act := ⟨true, true, 20180221, 20180328⟩

/-- The two collide whenever the decision is published after the day of its adoption. -/
theorem collide {a : Act} (hd : a.amountDecision = true) (hg : a.general = true) (h : a.adopted < a.published) :
    Collide ownDay notBeforePublication a := by
  refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hg, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = a.adopted := h1
  have h2' : a.published ≤ d := h2
  omega

/-- The witness in words: on 1 March 2018 the health insurance institute asks whether the amount is set. By its own čl. 3 the decision is in force since
21 February, by the canton's Constitution not before 28 March 2018. No day meets both. The ranks differ and neither norm yields. -/
theorem conflict : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide rfl rfl (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the Constitution's. -/
theorem constitution_prevails : Prevails notBeforePublication ownDay witness :=
  (superior_beats_posterior (a := notBeforePublication) (b := ownDay) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl rfl) (Norm.applies_of_no_exceptions rfl rfl)).2

/-! ## Controls -/

/-- The reading not taken: a decision that only fixes an amount is no 'propis'. -/
def amountsLeftOut : Norm Act Nat :=
  { notBeforePublication with scope := fun a => a.general = true ∧ a.amountDecision = false }

theorem no_collision_if_no_regulation (a : Act) : ¬ Collide ownDay amountsLeftOut a :=
  fun hc => Bool.noConfusion (hc.1.1.symm.trans hc.2.1.1.2)

/-- Published on the day of its adoption, the decision would honour both. -/
theorem no_collision_if_published_at_once {a : Act} (h : a.published = a.adopted) : ¬ Collide ownDay notBeforePublication a :=
  fun hc => hc.2.2 a.adopted ⟨rfl, Nat.le_of_eq h⟩

end BihLaw.Findings.Bih4446
