import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0304: annual exam in art schools: the teachers' council may exempt a music pupil who placed in the top three at a republic or international competition, or gave a public concert (RS Pravilnik o ocjenjivanju 24/19, čl. 44 st. 3) vs art-school pupils take the annual exam at the end of every grade, with no exemption (Zakon o srednjem obrazovanju i vaspitanju čl. 80 st. 8)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text; čl. 80 st. 8 was st. 7 before
35/20 renumbered the article, its words are the 2018 text) and the Minister's Правилник о оцјењивању ученика у настави и
полагању испита у средњој школи (Službeni glasnik Republike Srpske 24/19, the Ministry's own copy; not amended), adopted
under čl. 78 st. 11 of the law ('Ministar donosi pravilnik o ocjenjivanju učenika u nastavi i polaganju ispita u
srednjoj školi'). Formalized in MH-505.

Law čl. 80 st. 1: 'U srednjoj školi učenici polažu sljedeće ispite: … 6) godišnji.' St. 8: 'Godišnji ispit polažu
učenici umjetničkih škola na kraju svakog razreda.' St. 9: 'Ukoliko učenik dobije nedovoljnu ocjenu na godišnjem ispitu
iz glavnog predmeta, upućuje se na ponavljanje razreda.' čl. 31 st. 1 tač. 2: 'umjetnička – muzička, baletska, likovna
škola'. The law writes its exemptions from exams itself: čl. 79 st. 4 ('Učenik koji je tokom cijelog srednjeg
obrazovanja imao odličan uspjeh i primjerno vladanje oslobađa se polaganja maturskog, odnosno završnog ispita').
Rulebook čl. 1: 'Овим правилником прописују се критеријуми и начин оцјењивања ученика у настави, начин и вријеме
полагања испита у средњој школи'. čl. 43 st. 1: 'Годишњи испит на крају наставне године полажу ученици музичке школе, из
главног предмета – инструмента, односно соло пјевања, утврђених наставним програмом.' čl. 44 st. 3: 'Наставничко вијеће
може ослободити ученика полагања контролног и годишњег испита из предмета из кога је те школске године освојио једно од
прва три мјеста на републичком или међународном такмичењу, или ако је одржао јавни концерт у другом полугодишту текуће
школске године.'

Modelling choices.
* Situation: a pupil at the end of a grade, a subject: whether the school is an art school (law čl. 31 st. 1 tač. 2),
  whether the subject is one of his annual exam, whether it is his only annual-exam subject (the main subject of a
  music school, rulebook čl. 43 st. 1; a school for music talents examines all professional subjects, st. 2), whether he
  placed in the top three at a republic or international competition in it this school year, whether he gave a public
  concert in the second half-year. Conduct: whether he takes the annual exam in that subject at the end of the grade.
* Law čl. 80 st. 8 is a duty of the art-school pupil (and the school that examines him): an annual exam at the end of
  every grade. The law does not name the subjects (the curriculum gives 'sadržaj godišnjeg ispita', čl. 34 st. 2), so
  the duty binds the subject only where it is his only annual-exam subject; elsewhere it is met by the others.
* Rulebook čl. 44 st. 3 is a permission: the teachers' council may exempt him from the annual exam in that subject. It
  is read on its own conditions (an annual-exam subject; a placing or a concert).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0304

/-- A secondary-school pupil at the end of a grade, and one subject. -/
structure PupilSubject where
  /-- The school is an art school: music, ballet or fine arts (law čl. 31 st. 1 tač. 2). -/
  artSchool : Bool
  /-- The subject is one in which he takes the annual exam (rulebook čl. 43). -/
  annualExamSubject : Bool
  /-- It is his only annual-exam subject (the main subject of a music school, rulebook čl. 43 st. 1). -/
  onlyAnnualExamSubject : Bool
  /-- This school year he placed first to third at a republic or international competition in the subject. -/
  placedTopThree : Bool
  /-- He gave a public concert in the second half of this school year. -/
  publicConcert : Bool
  deriving Repr

/-- What happens at the end of the grade. -/
structure Exam where
  /-- He takes the annual exam in the subject. -/
  takesAnnualExam : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def rulebookSrc : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 24/19", article := "čl. 44 st. 3" }

/-- Law čl. 80 st. 8: "Godišnji ispit polažu učenici umjetničkih škola na kraju svakog razreda."

Conditions encoded: a pupil of an art school (at the end of a grade). Compliant: he takes the annual exam; in a subject
that is his only annual-exam subject, that means taking it in that subject. -/
def annualExam : Norm PupilSubject Exam :=
  { source := lawSrc "čl. 80 st. 8"
    scope := fun p => p.artSchool = true
    deontic := .duty fun p e => p.onlyAnnualExamSubject = false ∨ e.takesAnnualExam = true }

/-- Rulebook čl. 44 st. 3: "Наставничко вијеће може ослободити ученика полагања контролног и годишњег испита из
предмета из кога је те школске године освојио једно од прва три мјеста на републичком или међународном такмичењу, или
ако је одржао јавни концерт у другом полугодишту текуће школске године."

Conditions encoded: a subject of his annual exam; a top-three placing in it this school year, or a public concert in
the second half-year. Allows: he does not take the annual exam in it. -/
def exemption : Norm PupilSubject Exam :=
  { source := rulebookSrc
    enacted := 20190330
    scope := fun p => p.annualExamSubject = true ∧ (p.placedTopThree = true ∨ p.publicConcert = true)
    deontic := .permission fun _ e => e.takesAnnualExam = false }

/-- Witness: a third-grade piano pupil of a music school wins second place in piano at the republic competition. -/
def witness : PupilSubject :=
  { artSchool := true, annualExamSubject := true, onlyAnnualExamSubject := true, placedTopThree := true,
    publicConcert := false }

theorem collide : Collide exemption annualExam witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨false⟩, rfl, fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)⟩

/-- The witness in words: a third-grade pupil of a music school (an art school, law čl. 31 st. 1 tač. 2), whose annual
exam is in his main subject, piano, alone (rulebook čl. 43 st. 1), wins second place in piano at the republic
competition. The teachers' council exempts him from the annual exam in piano (rulebook čl. 44 st. 3), so at the end of
the third grade he takes no annual exam. The law requires every art-school pupil to take the annual exam at the end of
every grade (čl. 80 st. 8), and ties the outcome of the grade to it (st. 9). The rulebook allows what the law's duty
excludes; it is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict exemption annualExam :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0304
