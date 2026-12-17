import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0341: who appoints the director of a public preschool institution in Brčko District: the governing board (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37 st. 1) vs the Mayor on a proposal of the Odbor za zapošljavanje u obrazovnim institucijama (Brčko Zakon o predškolskom vaspitanju i obrazovanju čl. 38 st. 2)

Formalized in MH-512.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 1:
'Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje zakonima ili propisima Republike
Srpske, kantona u Federaciji Bosne i Hercegovine i Brčko Distrikta i općim aktima predškolske ustanove.' čl. 37 st. 4:
'Direktora privatne predškolske ustanove imenuje osnivač.' čl. 36 st. 1: 'Organ upravljanja u javnoj predškolskoj
ustanovi je upravni odbor.' Text: 88/07 as published (no amending law known).

Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta
BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25), čl. 38 st. 2: 'Direktora i pomoćnika
direktora javne predškolske ustanove imenuje gradonačelnik na prijedlog Odbora za zapošljavanje u obrazovnim
institucijama, na period od četiri godine, …'. Text: čl. 38 as replaced by 39/08 and amended by 24/20 and 13/22,
applied by hand; not an official consolidated text.

Modelling choices.
* Situation: a preschool institution in Brčko District whose director is to be appointed; `isPublic` is the only
  feature either article distinguishes (Brčko 'javne predškolske ustanove'; framework čl. 37 st. 4 'privatne').
* Framework čl. 37 st. 1 as written covers every preschool institution; its st. 4 takes private institutions out (an
  `Exception`, sourced to st. 4).
* Conduct: the organ that issues the act appointing the director (`Appointer`). The Brčko governing board only
  proposes a dismissal (čl. 38 st. 2); its tasks (čl. 36 st. 1) do not include appointing the director. An
  appointment is one act of one organ.
* Reading: 'po postupku koji se određuje zakonima … Brčko Distrikta' leaves the procedure to the District, not the
  choice of the appointing organ, which čl. 37 st. 1 names itself. Framework čl. 35 st. 1–2 (the laws of the
  competent authorities regulate the 'nadležnosti tijela' and the 'organa rukovođenja') is the general clause;
  čl. 37 st. 1 the specific one for the director.
* Binding force: 88/07 čl. 3 (the education authorities of Brčko District 'obavezni su primjenjivati i poštivati
  principe i norme utvrđene ovim zakonom') and čl. 51. Whether the State could bind the District in preschool
  education is a constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0341

/-- A preschool institution in Brčko District whose director is to be appointed. -/
structure Institution where
  /-- A public institution ('javne predškolske ustanove'), not a private one. -/
  isPublic : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | governingBoard
  | mayor
  deriving Repr, DecidableEq

/-- 88/07 čl. 37 st. 1: 'Direktora predškolske ustanove imenuje upravni odbor …'.

Conditions encoded: a preschool institution (the article has no other condition). Exception: čl. 37 st. 4, the
founder appoints the director of a private institution. Compliant: the governing board appoints. -/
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

/-- Brčko čl. 38 st. 2: 'Direktora … javne predškolske ustanove imenuje gradonačelnik na prijedlog Odbora za
zapošljavanje u obrazovnim institucijama'.

Conditions encoded: a public preschool institution. Compliant: the Mayor appoints. -/
def brckoLaw : Norm Institution Appointer :=
  (fixes
    { jurisdiction := .brcko, rank := .law,
      act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
      gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25",
      article := "čl. 38 st. 2" }
    (fun s => s.isPublic = true) Appointer.mayor).toNorm

/-- Witness: the four-year term of the director of a public preschool institution of the District (such as the JU
'Naša djeca' Brčko, čl. 52) ends and the Odbor za zapošljavanje proposes a candidate. -/
def witness : Institution := { isPublic := true }

/-- In the witness both norms govern: the institution is public (Brčko čl. 38 st. 2) and not private (framework
čl. 37 st. 4 does not apply). The framework law makes the governing board the appointing organ; the Brčko law the
Mayor. One appointment, one appointing organ: no conduct honours both. Different legal orders and no deferring
clause: genuine. -/
theorem conflict : GenuineConflict framework brckoLaw := by
  refine ⟨witness, ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp [framework] at he
    subst he
    simp [witness]
  · intro c ⟨h1, h2⟩
    exact Appointer.noConfusion (h1.symm.trans h2)

end BihLaw.Findings.Bih0341
