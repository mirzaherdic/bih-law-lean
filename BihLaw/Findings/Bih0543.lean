import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0543: Annual exam in music schools: a pupil who did not take part in the school's musical activities at least twice a year may not take the annual exam in his instrument or solo singing (RS Pravilnik o ocjenjivanju 24/19, čl. 44 st. 1-2) vs art-school pupils take the annual exam at the end of every grade (Zakon o srednjem obrazovanju i vaspitanju čl. 80 st. 8)

Found and formalized in MH-581 (lead of MH-505; BIH-0304, certified, is the same law provision against st. 3 of the
same rulebook article).

Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26; the
amending acts applied by hand, MH-249; 35/20 renumbered čl. 80 st. 3-10 to 4-11 and changed no word of this one),
čl. 80 (GLAVA VI - UČENICI) st. 1: the exams of secondary school, among them '6) godišnji'. st. 8: 'Godišnji ispit
polažu učenici umjetničkih škola na kraju svakog razreda.' st. 9: 'Ukoliko učenik dobije nedovoljnu ocjenu na
godišnjem ispitu iz glavnog predmeta, upućuje se na ponavljanje razreda.' čl. 31 st. 1 tač. 2: an art school is a
'umjetnička – muzička, baletska, likovna škola'. čl. 78 st. 11: 'Ministar donosi pravilnik o ocjenjivanju učenika u
nastavi i polaganju ispita u srednjoj školi.'

Правилник о оцјењивању ученика у настави и полагању испита у средњој школи (Službeni glasnik Republike Srpske 24/19, in
force on the eighth day after publication on 22. 3. 2019, čl. 48; the Ministry's copy), adopted under law čl. 78
st. 11, čl. 1: it prescribes 'критеријуми и начин оцјењивања ученика у настави, начин и вријеме полагања испита'.
čl. 43 st. 1: 'Годишњи испит на крају наставне године полажу ученици музичке школе, из главног предмета –
инструмента, односно соло пјевања, утврђених наставним програмом.' čl. 44 st. 1: 'Да би ученик полагао испит из члана
43. став 1. овог правилника треба да: најмање два пута годишње учествује у музичким смотрама, интерним или јавним
музичким часовима, колоквијумима, концертима, интерним такмичењима и другим активностима које школа организује.'
st. 2: 'Ако ученик није учествовао у активностима из става 1. овог члана, не може полагати годишњи испит из
инструмента, односно соло пјевања.'

Modelling choices.
* Situation: a pupil of a secondary school at the end of a grade: the kind of school (music school, another art
  school, another school), and how many times this school year he took part in the activities of rulebook čl. 44
  st. 1. Conduct: whether he takes the annual exam in his main subject (instrument or solo singing), the only subject
  of a music school's annual exam (rulebook čl. 43 st. 1).
* Law čl. 80 st. 8 is read as a duty, as BIH-0304 reads it (certified in MH-511): every art-school pupil takes the
  annual exam at the end of every grade. Its words name no condition but the school and the end of the grade; st. 4
  and 5 word the završni and maturski exams the same way and state their conditions in the law itself ('koji su
  uspješno završili …'). The law leaves the exam's content to the curriculum (čl. 34 st. 2, 'sadržaj godišnjeg
  ispita'); for a music school the subject is the main one (rulebook čl. 43 st. 1, law čl. 80 st. 9 'iz glavnog
  predmeta'), which is the conduct here.
* Rulebook čl. 44 st. 2 is a prohibition: 'не може полагати'. 'није учествовао у активностима из става 1.' is read
  as not having met st. 1 (fewer than two participations); the witness took part in none, so it falls under the
  literal reading (no participation at all) as well.
* The rulebook's mandate (law čl. 78 st. 11, 'polaganju ispita') and its own scope (čl. 1, 'начин и вријеме полагања
  испита') concern how and when exams are taken; reading them as letting the minister bar a pupil from an exam the
  law gives him is the doubt below, not taken. The curriculum fixes 'uslovi za upis u narednu godinu' (law čl. 34
  st. 2), not conditions for taking the annual exam, and is not in corpus.
* Priority: a bylaw against its law, one legal order; neither yields: `unsettled_of_rank_ne` (*lex superior* names the
  law, which does not settle).
-/

namespace BihLaw.Findings.Bih0543

/-- The kind of secondary school (law čl. 31 st. 1). -/
inductive School where
  | music
  | otherArt
  | other
  deriving DecidableEq, Repr

/-- A secondary-school pupil at the end of a grade. -/
structure Pupil where
  school : School
  /-- He is at the end of a grade (the end of the school year's teaching, rulebook čl. 43 st. 1). -/
  endOfGrade : Bool
  /-- How many times this school year he took part in the activities of rulebook čl. 44 st. 1 (music reviews, internal
  or public music lessons, colloquia, concerts, internal competitions and other activities the school organises). -/
  participations : Nat
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Law čl. 80 st. 8: 'Godišnji ispit polažu učenici umjetničkih škola na kraju svakog razreda.'

Conditions encoded: a pupil of an art school (music, ballet or fine arts, čl. 31 st. 1 tač. 2) at the end of a grade.
Compliant: he takes the annual exam (for a music school, in his main subject). -/
def lawAnnualExam : Norm Pupil Bool :=
  { source := lawSrc "čl. 80 st. 8"
    scope := fun p => p.school ≠ .other ∧ p.endOfGrade = true
    deontic := .duty fun _ takes => takes = true }

/-- Rulebook čl. 44 st. 2 with st. 1: 'Ако ученик није учествовао у активностима из става 1. овог члана, не може
полагати годишњи испит из инструмента, односно соло пјевања.'; st. 1: 'најмање два пута годишње учествује …'.

Conditions encoded: a music-school pupil at the end of a grade (čl. 43 st. 1) who took part in the activities of st. 1
fewer than two times this school year. Compliant: he does not take the annual exam in his instrument or solo
singing. -/
def rulebookBar : Norm Pupil Bool :=
  { source := rulebookSrc "čl. 44 st. 2"
    enacted := 20190330
    scope := fun p => p.school = .music ∧ p.endOfGrade = true ∧ p.participations < 2
    deontic := .duty fun _ takes => takes = false }

/-- Witness: a second-grade violin pupil of an RS music school, ill at home in the autumn and then preparing for the
exam, takes part in no review, public lesson, concert or school competition during the 2025/26 school year. At the end
of the grade, in June 2026, both norms govern him. -/
def witness : Pupil :=
  { school := .music, endOfGrade := true, participations := 0 }

theorem collide : Collide lawAnnualExam rulebookBar witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    fun c ⟨h1, h2⟩ => by
      change c = true at h1
      change c = false at h2
      rw [h1] at h2
      exact Bool.noConfusion h2⟩

/-- The witness in words: a music-school pupil (an art school, law čl. 31 st. 1 tač. 2) at the end of the second grade
took part in none of the school's musical activities that year. The law requires every art-school pupil to take the
annual exam at the end of every grade (čl. 80 st. 8), and ties the outcome of the grade to it (st. 9); the rulebook
says he may not take the annual exam in his instrument (čl. 44 st. 2). No conduct honours both. The rulebook is a
bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict lawAnnualExam rulebookBar :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a pupil who took part twice, as rulebook čl. 44 st. 1 asks, falls outside the bar; nothing collides. -/
theorem no_collision_twice : ¬ Collide lawAnnualExam rulebookBar { witness with participations := 2 } :=
  fun ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩ => by simp at h

/-- Control: if the law's sentence is read only as naming which pupils have an annual exam, leaving the conditions of
taking it to the rulebook (the doubt not taken), the law imposes nothing on the conduct and nothing collides. -/
def lawDescriptive : Norm Pupil Bool :=
  { lawAnnualExam with deontic := .duty fun _ _ => True }

theorem no_collision_descriptive : ∀ p, ¬ Collide lawDescriptive rulebookBar p :=
  fun _ ⟨_, _, h⟩ => h false ⟨trivial, rfl⟩

end BihLaw.Findings.Bih0543
