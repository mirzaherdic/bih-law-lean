import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1240: who appoints the director of a private preschool institution in Kanton 10: the governing board with the founder's prior consent (Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji čl. 52 st. 2) vs the founder (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37 st. 4)

Formalized in MH-963, in the shape of the certified BIH-0563 (the same words in Županija Posavska).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07):
* čl. 37 st. 1: 'Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje zakonima ili propisima
  Republike Srpske, kantona …'; st. 4: 'Direktora privatne predškolske ustanove imenuje osnivač.'
* čl. 53 st. 2: 'Odredbe ovog zakona odnose se i na privatne predškolske ustanove.' čl. 3 and čl. 51 bind the cantons.

Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji (Narodne novine Hercegbosanske županije 8/09; paragraphs
counted by position):
* čl. 52 st. 2: 'Ravnatelja predškolske ustanove imenuje i razrješava Upravno vijeće uz prethodnu suglasnost osnivača.'
  čl. 50 tač. e: the board 'imenuje ravnatelja predškolske ustanove'. čl. 47 st. 1: 'Predškolskom ustanovom upravlja Upravno
  vijeće kojeg imenuje osnivač.'
* čl. 54 st. 1: 'ako osnivač odbije dati suglasnost za predloženog kandidata, natječaj se mora ponoviti'.
* čl. 10 st. 3: 'Predškolsku ustanovu mogu osnovati i druga domaća i strana pravne i fizičke osobe te vjerske zajednice (u
  daljnjem tekstu: privatne predškolske ustanove) …'.

Modelling choices.
* Situation: a preschool institution of the canton whose director is to be appointed. `isPrivate` is the only feature either
  article distinguishes.
* The cantonal rule covers private institutions too: čl. 47, 50 and 52 say 'predškolska ustanova' without distinction, and
  where the act has another rule for private ones it says so (čl. 38 st. 5, the choice of educators). čl. 2 st. 3
  ('Predškolske ustanove su javne ustanove …') describes the service; čl. 6 st. 1, 10 st. 3, 11 st. 3, 21 and 35 st. 1 all
  count private institutions among those the act governs.
* Conduct: the organ that issues the act of appointment. The founder's consent is not an appointment: a founder who refuses
  it can only have the competition repeated (čl. 54 st. 1), not name a director.
* čl. 12 tač. d has the founding act contain provisions 'o imenovanju ravnatelja, odnosno vršitelja dužnosti'. A founding act
  cannot set the law aside, so this is no exception; the witness is a later appointment, after a four-year term (čl. 52
  st. 3), so that nothing turns on what the founding act may say of the first director.
* Two legal orders, no clause of either yields (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1240

/-- A preschool institution in Kanton 10 whose director is to be appointed. -/
structure Institution where
  /-- A private preschool institution (canton čl. 10 st. 3; framework čl. 18 st. 3, čl. 37 st. 4). -/
  isPrivate : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | governingBoard
  | founder
  deriving Repr, DecidableEq

/-- Framework čl. 37 st. 4: 'Direktora privatne predškolske ustanove imenuje osnivač.'

Condition encoded: a private preschool institution. Compliant: the founder appoints. -/
def framework : Norm Institution Appointer :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 88/07",
      article := "čl. 37 st. 4" }
    (fun s => s.isPrivate = true) Appointer.founder).toNorm

/-- Canton čl. 52 st. 2: 'Ravnatelja predškolske ustanove imenuje i razrješava Upravno vijeće uz prethodnu suglasnost
osnivača.'

Conditions encoded: a preschool institution, public or private. Compliant: the governing board appoints. -/
def cantonLaw : Norm Institution Appointer :=
  (fixes
    { jurisdiction := .canton "10", rank := .law,
      act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji",
      gazette := "Narodne novine Hercegbosanske županije 8/09",
      article := "čl. 52 st. 2" }
    (fun _ => True) Appointer.governingBoard).toNorm

/-- Witness: a private kindergarten founded by a company in Livno; the four-year term of its director has run out and a
director is to be appointed. -/
def witness : Institution := { isPrivate := true }

/-- Both norms govern the private kindergarten. The framework law has the founder appoint, the cantonal law the governing
board, the founder only consenting. An appointment is one act of one organ: no conduct honours both. -/
theorem conflict : GenuineConflict framework cantonLaw := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Appointer.noConfusion (h1.symm.trans h2)

/-- Control: for a public institution framework čl. 37 st. 4 does not govern (st. 1 has the board appoint, as the canton). -/
theorem no_collision_public : ¬ Collide framework cantonLaw { isPrivate := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih1240
