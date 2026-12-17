import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0344: who appoints the director of a public preschool institution in Republika Srpska: the governing board (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37 st. 1) vs the founder after a public competition (RS Zakon o predškolskom vaspitanju i obrazovanju čl. 86 st. 2, čl. 87 st. 8)

Formalized in MH-512.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 1:
'Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje zakonima ili propisima Republike
Srpske, kantona u Federaciji Bosne i Hercegovine i Brčko Distrikta i općim aktima predškolske ustanove.' čl. 37 st. 4:
'Direktora privatne predškolske ustanove imenuje osnivač.' Text: 88/07 as published (no amending law known).

Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26), čl. 86 st. 2:
'Direktora javne predškolske ustanove imenuje i razrješava osnivač na period od četiri godine i uz prethodno sproveden
postupak javne konkurencije.' čl. 87 st. 8: 'Osnivač javne predškolske ustanove imenuje direktora.' Text: 100/25 with
59/26 applied by hand (59/26 does not touch these articles).

Modelling choices.
* Situation: a preschool institution in Republika Srpska whose director is to be appointed; `isPublic` is the only
  feature either article distinguishes (RS 'javne predškolske ustanove', čl. 12 st. 1; framework čl. 37 st. 4).
* Framework čl. 37 st. 1 as written covers every preschool institution; its st. 4 takes private institutions out (an
  `Exception`).
* Conduct: the organ that issues the act appointing the director (`Appointer`). A public RS institution founded by the
  Republic or a local self-government unit has a governing board (čl. 94 st. 1), which the founder appoints (st. 2);
  its tasks (čl. 95) do not include appointing the director. The founder (the Republic or the local self-government
  unit, čl. 12 st. 3) is a different organ from the institution's board. An appointment is one act of one organ.
* Reading: 'po postupku koji se određuje zakonima ili propisima Republike Srpske' leaves the procedure to the entity,
  not the choice of the appointing organ, which čl. 37 st. 1 names itself; čl. 35 st. 1–2 is the general clause.
* Binding force: 88/07 čl. 3 and čl. 51. Whether the State could bind the entity in preschool education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0344

/-- A preschool institution in Republika Srpska whose director is to be appointed. -/
structure Institution where
  /-- A public institution ('javne predškolske ustanove'), not a private one. -/
  isPublic : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | governingBoard
  | founder
  deriving Repr, DecidableEq

/-- 88/07 čl. 37 st. 1: 'Direktora predškolske ustanove imenuje upravni odbor …'.

Conditions encoded: a preschool institution. Exception: čl. 37 st. 4 (private institution). Compliant: the governing
board appoints. -/
def framework : Norm Institution Appointer :=
  { (fixes
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07",
        article := "čl. 37 st. 1" }
      (fun _ => True) Appointer.governingBoard).toNorm with
    exceptions :=
      [{ source :=
          { jurisdiction := .state, rank := .law,
            act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
            gazette := "Službeni glasnik BiH 88/07",
            article := "čl. 37 st. 4" },
         holds := fun s => s.isPublic = false }] }

/-- RS čl. 86 st. 2: 'Direktora javne predškolske ustanove imenuje i razrješava osnivač …' (also čl. 87 st. 8).

Conditions encoded: a public preschool institution. Compliant: the founder appoints. -/
def rsLaw : Norm Institution Appointer :=
  (fixes
    { jurisdiction := .rs, rank := .law,
      act := "Zakon o predškolskom vaspitanju i obrazovanju",
      gazette := "Službeni glasnik Republike Srpske 100/25, 59/26",
      article := "čl. 86 st. 2" }
    (fun s => s.isPublic = true) Appointer.founder).toNorm

/-- Witness: the term of the director of a public kindergarten founded by a municipality ends; the founder announces
the competition (čl. 87 st. 6) and must appoint the director (čl. 87 st. 8). -/
def witness : Institution := { isPublic := true }

/-- In the witness both norms govern: the institution is public (RS čl. 86 st. 2) and not private (framework čl. 37
st. 4 does not apply). The framework law makes the governing board the appointing organ; the RS law the founder. One
appointment, one appointing organ: no conduct honours both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict framework rsLaw := by
  refine ⟨witness, ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp [framework] at he
    subst he
    simp [witness]
  · intro c ⟨h1, h2⟩
    exact Appointer.noConfusion (h1.symm.trans h2)

end BihLaw.Findings.Bih0344
