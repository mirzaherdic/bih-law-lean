import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0563: who appoints the director of a private preschool institution in Županija Posavska: the founder (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37 st. 4, with čl. 53 st. 2) vs the governing board after a public competition, with the founder's prior consent (Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj čl. 66 st. 1–2, čl. 64 tač. e)

Formalized in MH-602.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 1:
'Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje zakonima ili propisima Republike
Srpske, kantona u Federaciji Bosne i Hercegovine i Brčko Distrikta i općim aktima predškolske ustanove.' čl. 37 st. 4:
'Direktora privatne predškolske ustanove imenuje osnivač.' čl. 53 st. 2: 'Odredbe ovog zakona odnose se i na privatne
predškolske ustanove.' čl. 3 binds the cantons' education authorities and the registered institutions; čl. 51 obliged
the cantons to harmonise their laws within six months. Text: 88/07 as published (no amending law known).

Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije Posavske 8/08, 10/16, 11/22,
6/26; amending laws applied by hand, MH-528; 6/26 čl. 16 replaced 'Upravni odbor' by 'Upravno vijeće' in čl. 61 to 66),
čl. 66 st. 1: 'Ravnatelj predškolske ustanove bira se na temelju javnog natječaja koji raspisuje Upravno vijeće
predškolske ustanove sukladno važećim propisima, a sprovodi ga tročlano natječajno povjerenstvo koje imenuje Upravno
vijeće.' st. 2: 'Ravnatelja predškolske ustanove imenuje i razrješava Upravno vijeće uz prethodnu suglasnost
osnivača.' čl. 64 tač. e: the board 'imenuje ravnatelja predškolske ustanove'. čl. 61 st. 1: 'Predškolskom ustanovom
upravlja Upravno vijeće kojeg imenuje osnivač.' čl. 16 st. 4: 'Predškolsku ustanovu mogu osnovati i druga domaća i
strana pravna i fizička lica te vjerske zajednice (u daljnjem tekstu: privatne predškolske ustanove) uz prethodno
pribavljenu suglasnost Općinskog/Gradskog vijeća …'.

Modelling choices.
* Situation: a preschool institution in Županija Posavska whose director is to be appointed; `isPrivate` is the only
  feature either article distinguishes (framework čl. 37 st. 4; ŽP čl. 16 st. 4).
* The ŽP rule covers every preschool institution: čl. 61, 64 and 66 say 'predškolske ustanove' without distinction,
  and where the act meant a separate rule for private institutions it wrote one (čl. 48 st. 5, the selection of
  educators 'u privatnoj predškolskoj ustanovi' left to its founding act and Statute). ŽP čl. 18 tač. d has the
  founding act contain provisions 'o imenovanju ravnatelja'; it does not displace čl. 66 (a founding act cannot set
  aside a law), so it is not encoded as an exception. That reading decides the finding: were čl. 66 read as for public
  institutions only, it would not govern the witness.
* Conduct: the organ that issues the act appointing the director (`Appointer`). The founder's prior consent (ŽP čl. 66
  st. 2) is not an appointment: the act names the board as the organ that 'imenuje', and the founder as the one that
  consents. An appointment is one act of one organ.
* Binding force: framework čl. 3, čl. 51, čl. 53 st. 2. No provision in corpus ranks the framework law above cantonal
  law; whether the State could bind the cantons in preschool education is a constitutional question this module does
  not decide. No clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0563

/-- A preschool institution in Županija Posavska whose director is to be appointed. -/
structure Institution where
  /-- A private preschool institution (ŽP čl. 16 st. 4; framework čl. 37 st. 4). -/
  isPrivate : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | governingBoard
  | founder
  deriving Repr, DecidableEq

/-- 88/07 čl. 37 st. 4: 'Direktora privatne predškolske ustanove imenuje osnivač.' (with čl. 53 st. 2).

Conditions encoded: a private preschool institution. Compliant: the founder appoints. -/
def framework : Norm Institution Appointer :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 88/07",
      article := "čl. 37 st. 4" }
    (fun s => s.isPrivate = true) Appointer.founder).toNorm

/-- ŽP čl. 66 st. 2: 'Ravnatelja predškolske ustanove imenuje i razrješava Upravno vijeće uz prethodnu suglasnost
osnivača.' (also čl. 64 tač. e; after the public competition of st. 1).

Conditions encoded: a preschool institution, public or private. Compliant: the governing board appoints. -/
def cantonLaw : Norm Institution Appointer :=
  (fixes
    { jurisdiction := .canton "Posavski", rank := .law,
      act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
      gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26",
      article := "čl. 66 st. 2" }
    (fun _ => True) Appointer.governingBoard).toNorm

/-- Witness: a company in Orašje founds a private kindergarten with the municipal council's consent (ŽP čl. 16 st. 4)
and in 2026 its director is to be appointed. -/
def witness : Institution := { isPrivate := true }

/-- In the witness both norms govern: the institution is private (framework čl. 37 st. 4) and a preschool institution
of the canton (ŽP čl. 66 st. 2). The framework law makes the founder the appointing organ; the cantonal law the
governing board, the founder only consenting. One appointment, one appointing organ: no conduct honours both.
Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict framework cantonLaw := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Appointer.noConfusion (h1.symm.trans h2)

/-- Control: for a public institution the framework's st. 4 does not govern, so nothing collides with it (st. 1, which
names the board, agrees with the cantonal law). -/
theorem no_collision_public : ¬ Collide framework cantonLaw { isPrivate := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0563
