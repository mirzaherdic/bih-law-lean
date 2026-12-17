import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0292: who appoints the director of a public primary school in Republika Srpska: the school board (state Okvirni zakon o osnovnom i srednjem obrazovanju čl. 52 st. 1) vs the RS Government on the minister's proposal (RS Zakon o osnovnom vaspitanju i obrazovanju čl. 150 st. 4)

Formalized in MH-512.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 52 st. 1:
'Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima entiteta, kantona, Brčko
Distrikta BiH i općim aktima škole.' Text: 18/03 as published (APOSO copy, no amending law).

Zakon o osnovnom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 81/22, 59/26), čl. 150 st. 4:
'Na prijedlog ministra Vlada imenuje za direktora jednog kandidata sa spiska iz člana 149. stav 1. tačka 8) ovog
zakona.' čl. 151: 'Školski odbor privatne škole imenuje direktora privatne škole, …'. Text: 81/22 with 59/26 applied
by hand (59/26 does not touch čl. 149–153).

Modelling choices.
* Situation: a primary school in Republika Srpska whose director is to be appointed; `isPublic` is the only feature
  either article distinguishes (framework 'javne škole'; RS čl. 151 'privatne škole').
* Conduct: the organ that issues the act appointing the director (`Appointer`). An appointment is one act of one
  organ: the RS law gives the board of a public school the competition, the review of applications and the list of
  eligible candidates (čl. 149 st. 1 tač. 6–8, čl. 150 st. 3), not the appointment, which it gives to the board only
  in a private school (čl. 151); the Government appoints 'jednog kandidata sa spiska'.
* RS čl. 150 st. 4 as written covers every school the law governs; čl. 151 takes private schools out (an `Exception`).
* Reading: the framework's 'po proceduri koja se bliže uređuje zakonima entiteta' leaves the procedure to the entity,
  not the choice of the appointing organ, which čl. 52 st. 1 names itself. Its čl. 50 st. 1 (entity laws regulate 'u
  detalje' the 'nadležnosti organa … za upravljanje obrazovnim sistemom') is the general clause; čl. 52 st. 1 is the
  specific one for the director of a public school.
* Binding force: the framework law obliges the RS education authorities and schools to apply its norms (čl. 1 st. 16)
  and RS laws to be harmonised with it (čl. 59 st. 3). Whether the State could bind the entities in education at all
  is a constitutional question this module does not decide (see the finding's explanation); no clause of either act
  orders the two norms, so no reconciling priority rule applies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0292

/-- A primary school in Republika Srpska whose director is to be appointed. -/
structure School where
  /-- A public school ('javne škole'), not a private one ('privatne škole', RS čl. 151). -/
  isPublic : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | schoolBoard
  | government
  deriving Repr, DecidableEq

/-- Framework čl. 52 st. 1: 'Direktora javne škole imenuje školski odbor'.

Conditions encoded: a public school. Compliant: the school board appoints. -/
def framework : Norm School Appointer :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 18/03",
      article := "čl. 52 st. 1" }
    (fun s => s.isPublic = true) Appointer.schoolBoard).toNorm

/-- RS čl. 150 st. 4: 'Na prijedlog ministra Vlada imenuje za direktora jednog kandidata sa spiska …'.

Conditions encoded: a school under the RS law (every school; the article has no other condition). Exception:
čl. 151, the board of a private school appoints its director. Compliant: the Government appoints. -/
def rsLaw : Norm School Appointer :=
  { (fixes
      { jurisdiction := .rs, rank := .law,
        act := "Zakon o osnovnom vaspitanju i obrazovanju",
        gazette := "Službeni glasnik Republike Srpske 81/22, 59/26",
        article := "čl. 150 st. 4" }
      (fun _ => True) Appointer.government).toNorm with
    exceptions :=
      [{ source :=
          { jurisdiction := .rs, rank := .law,
            act := "Zakon o osnovnom vaspitanju i obrazovanju",
            gazette := "Službeni glasnik Republike Srpske 81/22, 59/26",
            article := "čl. 151" },
         holds := fun s => s.isPublic = false }] }

/-- Witness: a public primary school in Republika Srpska (say in Prijedor) whose director's term ends. The board runs
the competition and sends the minister the list of eligible candidates (čl. 149 st. 1 tač. 6–8, čl. 150 st. 3). -/
def witness : School := { isPublic := true }

/-- In the witness both norms govern: the school is public (framework čl. 52 st. 1) and not private (RS čl. 151 does
not apply). The framework law makes the board the appointing organ; the RS law makes it the Government. One
appointment, one appointing organ: no conduct honours both. Different legal orders and no clause of either act
deferring to the other: specialis, posterior and express do not apply, so the collision is genuine. -/
theorem conflict : GenuineConflict framework rsLaw := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨trivial, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp [rsLaw] at he
    subst he
    simp [witness]
  · intro c ⟨h1, h2⟩
    exact Appointer.noConfusion (h1.symm.trans h2)

end BihLaw.Findings.Bih0292
