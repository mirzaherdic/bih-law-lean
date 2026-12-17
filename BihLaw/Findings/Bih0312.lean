import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0312: matura examination committees in music schools: the director appoints the committees before which examinations outside regular assessment are taken (RS Zakon o srednjem obrazovanju i vaspitanju čl. 80 st. 10) vs the teachers' council appoints the matura examination committees (Pravilnik o sadržaju i načinu polaganja maturskog ispita u muzičkim školama čl. 7 st. 1)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text; čl. 80 st. 10 is st. 9 of
41/18 renumbered by 35/20 čl. 8, wording unchanged) and the Minister's Правилник о садржају и начину полагања
матурског испита у музичким школама (Službeni glasnik Republike Srpske 34/25, the Ministry's own copy; not amended),
adopted under čl. 80 st. 12 of the law. Formalized in MH-486.

Law čl. 80 st. 1: 'U srednjoj školi učenici polažu sljedeće ispite: 1) razredni, 2) završni, 3) maturski, 4) popravni,
5) dopunski, 6) godišnji.'
Law čl. 80 st. 10: 'Direktor škole imenuje komisije pred kojima se polažu popravni ispiti, razredni ispiti i drugi
ispiti u srednjem obrazovanju i vaspitanju, koji ne spadaju u redovno ocjenjivanje učenika.'
Law čl. 80 st. 12: the minister adopts 'pravilnik o sadržaju i načinu polaganja maturskog ispita u muzičkim školama'.
Rulebook čl. 1: it prescribes 'садржај и начин полагања матурског испита у музичким школама' for pupils educated under
the curriculum for art schools, occupations music associate – theorist and music performer.
Rulebook čl. 7 st. 1: 'Наставничко вијеће именује чланове испитног одбора и испитне комисије за спровођење и полагање
матурског испита, за сваки предмет који се полаже на матурском испиту.' (st. 2: more committees for one subject where needed,
also by the teachers' council; st. 3: it may engage teachers of other schools.)
Rulebook čl. 24 st. 1: 'Усмени испити се полажу пред одговарајућим испитним комисијама.'

Modelling choices.
* Situation: an examination of čl. 80 st. 1 to be held in an RS secondary school, with the kind of examination and of
  school. Conduct: the body that appoints the examination committee.
* Reading: the matura is one of the 'drugi ispiti … koji ne spadaju u redovno ocjenjivanje učenika' of čl. 80 st. 10.
  It is listed in čl. 80 st. 1 beside the make-up and class examinations that st. 10 names, and is taken before a
  committee after the end of teaching (rulebook čl. 3, čl. 15 st. 4), not as the grading of teaching. So the law's
  scope is every examination of čl. 80 st. 1, the matura included.
* 'imenuje' in both: the body named appoints, and no other. The rulebook gives the director no part in appointing the
  committees (he proposes the timetable, čl. 4, and the board's secretary, čl. 9 st. 3, and chairs the board ex
  officio, čl. 9 st. 2); the law gives the teachers' council none. A joint act (council decides, director signs) is
  not what either text says.
* No priority clause: čl. 80 st. 12 delegates the content and conduct of the matura to the rulebook but does not let
  it depart from the law ('ako pravilnikom nije drugačije određeno' or the like is absent). Bylaw against law:
  specialis and posterior do not reach across ranks (`unsettled_of_rank_ne`); *lex superior* names the law (the
  rulebook is unlawful where it collides) but does not settle.
-/

namespace BihLaw.Findings.Bih0312

/-- The examinations of law čl. 80 st. 1. -/
inductive Exam where
  | razredni
  | zavrsni
  | maturski
  | popravni
  | dopunski
  | godisnji
  deriving DecidableEq, Repr

/-- Kinds of RS secondary school (law čl. 80 st. 12 names the gymnasium, the music schools and the vocational and
technical schools for the final and matura examinations). -/
inductive School where
  | gymnasium
  | music
  | vocational
  | other
  deriving DecidableEq, Repr

/-- An examination of law čl. 80 st. 1 to be held in an RS secondary school. -/
structure Sitting where
  exam : Exam
  school : School
  deriving Repr

/-- The body that appoints the examination committee. -/
inductive Appointer where
  | director
  | teachersCouncil
  | other
  deriving DecidableEq, Repr

def law : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article := "čl. 80 st. 10" }

def rulebook : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о садржају и начину полагања матурског испита у музичким школама",
    gazette := "Službeni glasnik Republike Srpske 34/25", article := "čl. 7 st. 1" }

/-- Law čl. 80 st. 10: "Direktor škole imenuje komisije pred kojima se polažu popravni ispiti, razredni ispiti i drugi
ispiti u srednjem obrazovanju i vaspitanju, koji ne spadaju u redovno ocjenjivanje učenika."

Conditions encoded: an examination of čl. 80 st. 1 in a secondary school (all of them are examinations outside
regular assessment, the reading in the module doc). Compliant: the director appoints the committee. -/
def directorAppoints : Norm Sitting Appointer :=
  { source := law
    scope := fun _ => True
    deontic := .duty fun _ a => a = .director }

/-- Rulebook čl. 7 st. 1: "Наставничко вијеће именује чланове испитног одбора и испитне комисије за спровођење и
полагање матурског испита, за сваки предмет који се полаже на матурском испиту."

Conditions encoded: the matura examination (čl. 80 st. 1 tač. 3) in a music school (rulebook čl. 1). Compliant: the
teachers' council appoints the committee. -/
def councilAppoints : Norm Sitting Appointer :=
  { source := rulebook
    scope := fun s => s.exam = .maturski ∧ s.school = .music
    deontic := .duty fun _ a => a = .teachersCouncil }

/-- Witness: the June matura of a public music school (music performer, piano); the committees for Serbian, the main
subject (recital) and the elective subject must be appointed. -/
def witness : Sitting := { exam := .maturski, school := .music }

/-- No body honours both: the law requires the director, the rulebook the teachers' council. -/
theorem collide : Collide directorAppoints councilAppoints witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro a ⟨h1, h2⟩
  exact Appointer.noConfusion (h1.symm.trans h2)

/-- The witness in words: a public music school sets up the committees for its June matura. The matura is an examination
of čl. 80 st. 1 (tač. 3) outside regular assessment, so čl. 80 st. 10 of the law has the director appoint the
committees before which it is taken; rulebook čl. 7 st. 1 has the teachers' council appoint them. Whichever body
appoints, one provision is breached. The rulebook is a bylaw of the law and neither text yields to the other, so no
reconciling rule decides (*lex superior* names the law: the rulebook is unlawful where it collides). -/
theorem conflict : GenuineConflict directorAppoints councilAppoints :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law wherever both govern; it does not reconcile them. -/
theorem law_prevails (s : Sitting) (ha : directorAppoints.applies s) (hb : councilAppoints.applies s) :
    Prevails directorAppoints councilAppoints s :=
  (superior_beats_posterior (a := directorAppoints) (b := councilAppoints) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

end BihLaw.Findings.Bih0312
