import BihLaw.Defeasible

/-!
# BIH-3270: the day the 2024 budget execution law of Kanton 10 entered into force: its adoption (čl. 45) vs not before publication in the canton's gazette (Constitution of the canton čl. 29)

Formalized in MH-2260; BIH-2510 compares the same čl. 45 with the federal Constitution, BIH-2070 is a federal law of the same kind.

Modelling choices.
* Situation: a regulation of the canton with the day of its adoption and the day of its publication in the canton's gazette. Conduct: the day from which it is held to
  be in force. One act enters into force on one day.
* The law was adopted at the Assembly's session of 14 February 2024 and published in 2/24 of 27 February 2024 (`meta.json`).
* 'Propisi Županije' in čl. 29 covers laws: čl. 26 tač. e speaks of 'zakone i ostale propise', and čl. 29 stands among the rules on the legislature. The reading not
  taken, bylaws only, is `no_collision_if_only_bylaws`.
* Čl. 29 lets a regulation fix its own day ('kao što je u njima određeno'), but only from publication on ('ali ne prije nego što'), so it does not yield to čl. 45.
* The amending laws 8/24 and 1/25 have the same clause; they are other acts and are not modelled.
-/

namespace BihLaw.Findings.Bih3270

open BihLaw

/-- A regulation of the canton. Days are written `YYYYMMDD`. -/
structure Law where
  /-- it is the budget execution law for 2024 -/
  budgetLaw2024 : Bool
  /-- it is a law of the Assembly, not a bylaw -/
  isLaw : Bool
  /-- the day it was adopted -/
  adopted : Nat
  /-- the day it was published in the canton's gazette -/
  published : Nat
  deriving Repr

/-- Čl. 45: "Ovaj Zakon stupa na snagu danom donošenja a objavit će se u „Narodnim novinama Hercegbosanske županije, i primjenjivat će se za fiskalnu 2024.
godinu." The conduct is the day from which the law is held to be in force. -/
def ownDay : Norm Law Nat :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o izvršavanju Proračuna Hercegbosanske županije za 2024. godinu",
                gazette := "Narodne novine Hercegbosanske županije 2/24, 8/24, 1/25", article := "čl. 45" }
    scope := fun l => l.budgetLaw2024 = true
    deontic := .duty fun l d => d = l.adopted }

/-- Constitution of the canton čl. 29: "Propisi Županije stupaju na snagu kao što je u njima određeno, ali ne prije nego što budu objavljeni u službenom glasilu
Županije." Every regulation of the canton. -/
def notBeforePublication : Norm Law Nat :=
  { source := { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
                gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
                article := "čl. 29" }
    scope := fun _ => True
    deontic := .duty fun l d => l.published ≤ d }

/-- The law as adopted on 14 February 2024 and published on 27 February 2024. -/
def witness : Law := ⟨true, true, 20240214, 20240227⟩

/-- The two collide whenever the law is published after the day of its adoption. -/
theorem collide {l : Law} (hb : l.budgetLaw2024 = true) (h : l.adopted < l.published) : Collide ownDay notBeforePublication l := by
  refine ⟨Norm.applies_of_no_exceptions rfl hb, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = l.adopted := h1
  have h2' : l.published ≤ d := h2
  omega

/-- The witness in words: the law adopted on 14 February 2024 enters into force that day by its own čl. 45, and not before 27 February 2024 by the canton's
Constitution. No day meets both. The ranks differ and neither norm yields. -/
theorem conflict : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide rfl (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the Constitution's. -/
theorem constitution_prevails : Prevails notBeforePublication ownDay witness :=
  (superior_beats_posterior (a := notBeforePublication) (b := ownDay) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl rfl)).2

/-- The reading not taken: 'propisi' means bylaws only. -/
def bylawsOnly : Norm Law Nat :=
  { notBeforePublication with scope := fun l => l.isLaw = false }

theorem no_collision_if_only_bylaws {l : Law} (h : l.isLaw = true) : ¬ Collide ownDay bylawsOnly l :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih3270
