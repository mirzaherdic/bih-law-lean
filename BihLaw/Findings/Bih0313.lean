import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0313: final and matura examination committees in vocational and technical schools: the director appoints the committees before which examinations outside regular assessment are taken (RS Zakon o srednjem obrazovanju i vaspitanju čl. 80 st. 10) vs the teachers' council appoints the examination committee (Pravilnik o sadržaju i načinu polaganja završnog i maturskog ispita u srednjim stručnim i tehničkim školama čl. 7)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text) and the Minister's Правилник
о садржају и начину полагања завршног и матурског испита у средњим стручним и техничким школама (Službeni glasnik
Republike Srpske 34/25, the Ministry's own copy; not amended), adopted under čl. 80 st. 12 of the law. Formalized in
MH-493, the twin of BIH-0311 (gymnasium) and BIH-0312 (music schools).

Law čl. 80 st. 1: 'U srednjoj školi učenici polažu sljedeće ispite: 1) razredni, 2) završni, 3) maturski, 4) popravni,
5) dopunski, 6) godišnji.' St. 4: 'Završni ispit polažu učenici koji su uspješno završili treći razred srednje stručne
škole.' St. 5: 'Maturski ispit polažu učenici koji su uspješno završili četvrti razred srednje tehničke škole i
gimnazije.'
Law čl. 80 st. 10: 'Direktor škole imenuje komisije pred kojima se polažu popravni ispiti, razredni ispiti i drugi
ispiti u srednjem obrazovanju i vaspitanju, koji ne spadaju u redovno ocjenjivanje učenika.'
Law čl. 80 st. 12: the minister adopts 'pravilnik o sadržaju i načinu polaganja završnog i maturskog ispita u srednjim
stručnim i tehničkim školama'.
Rulebook čl. 1: it prescribes the content and conduct of the final examination of three-year vocational education and
of the matura of four-year vocational education 'за одређену струку и занимање'.
Rulebook čl. 7: 'Наставничко вијеће именује чланове испитног одбора и испитну комисију за спровођење и полагање
завршних и матурских испита у школи.'
Rulebook čl. 12 st. 2: 'Испитну комисију из члана 7. овог правилника чине три члана: …'; st. 7: 'Директор школе може
да именује већи број испитних комисија за исти предмет.'

Modelling choices.
* Situation: an examination of čl. 80 st. 1 to be held in an RS secondary school, with the kind of examination and of
  school, and whether the committee in question is an additional committee for a subject that already has one (rulebook
  čl. 12 st. 7). Conduct: the body that appoints the committee.
* Reading: the final and the matura examination are 'drugi ispiti … koji ne spadaju u redovno ocjenjivanje učenika' of
  čl. 80 st. 10 (as in BIH-0311/0312): both are listed in čl. 80 st. 1 beside the make-up and class examinations that
  st. 10 names, and are taken before a committee after the final grade is completed (rulebook čl. 2), not as the
  grading of teaching.
* 'imenuje' in both: the body named appoints, and no other. The rulebook keeps a part for the director in čl. 12 st. 7
  (more committees for one subject); that is a permission for additional committees, so the witness is the first
  committee for a subject, which only čl. 7 governs within the rulebook. The rulebook's two provisions are compatible
  with each other (the council appoints the committee, the director additional ones): no pair inside the rulebook.
* No priority clause: čl. 80 st. 12 delegates 'sadržaj i način polaganja' to the rulebook but does not let it move the
  appointment to another body. Bylaw against law: specialis and posterior do not reach across ranks
  (`unsettled_of_rank_ne`); *lex superior* names the law but does not settle.
-/

namespace BihLaw.Findings.Bih0313

/-- The examinations of law čl. 80 st. 1. -/
inductive Exam where
  | razredni
  | zavrsni
  | maturski
  | popravni
  | dopunski
  | godisnji
  deriving DecidableEq, Repr

/-- Kinds of RS secondary school (law čl. 80 st. 12 names the vocational and technical schools, the gymnasium and the
music schools). -/
inductive School where
  | vocationalTechnical
  | gymnasium
  | music
  | other
  deriving DecidableEq, Repr

/-- An examination committee to be appointed in an RS secondary school. -/
structure Sitting where
  exam : Exam
  school : School
  /-- The committee is an additional committee for a subject that already has one (rulebook čl. 12 st. 7). -/
  additional : Bool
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
    act := "Правилник о садржају и начину полагања завршног и матурског испита у средњим стручним и техничким школама",
    gazette := "Službeni glasnik Republike Srpske 34/25", article := "čl. 7" }

/-- Law čl. 80 st. 10: "Direktor škole imenuje komisije pred kojima se polažu popravni ispiti, razredni ispiti i drugi
ispiti u srednjem obrazovanju i vaspitanju, koji ne spadaju u redovno ocjenjivanje učenika."

Conditions encoded: an examination of čl. 80 st. 1 in a secondary school (all of them are examinations outside regular
assessment, the reading in the module doc), any committee. Compliant: the director appoints the committee. -/
def directorAppoints : Norm Sitting Appointer :=
  { source := law
    scope := fun _ => True
    deontic := .duty fun _ a => a = .director }

/-- Rulebook čl. 7: "Наставничко вијеће именује чланове испитног одбора и испитну комисију за спровођење и полагање
завршних и матурских испита у школи."

Conditions encoded: the final or the matura examination (law čl. 80 st. 1 tač. 2 and 3) in a vocational or technical
school (rulebook čl. 1), and the committee is not one of the additional committees of čl. 12 st. 7. Compliant: the
teachers' council appoints the committee. -/
def councilAppoints : Norm Sitting Appointer :=
  { source := rulebook
    scope := fun s => (s.exam = .zavrsni ∨ s.exam = .maturski) ∧ s.school = .vocationalTechnical ∧
      s.additional = false
    deontic := .duty fun _ a => a = .teachersCouncil }

/-- Witness: the June final examination of a three-year vocational school (occupation car mechanic); the committee for
the practical work, the only committee for that subject, must be appointed. -/
def witness : Sitting := { exam := .zavrsni, school := .vocationalTechnical, additional := false }

/-- No body honours both: the law requires the director, the rulebook the teachers' council. -/
theorem collide : Collide directorAppoints councilAppoints witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, ?_⟩
  intro a ⟨h1, h2⟩
  exact Appointer.noConfusion (h1.symm.trans h2)

/-- The witness in words: a three-year vocational school sets up the committee for the practical work of its June
final examination (car mechanic). The final examination is an examination of čl. 80 st. 1 (tač. 2) outside regular
assessment, so čl. 80 st. 10 of the law has the director appoint the committee before which it is taken; rulebook čl. 7
has the teachers' council appoint it (čl. 12 st. 7 gives the director only additional committees). Whichever body
appoints, one provision is breached. The rulebook is a bylaw of the law and neither text yields to the other, so no
reconciling rule decides (*lex superior* names the law: the rulebook is unlawful where it collides). -/
theorem conflict : GenuineConflict directorAppoints councilAppoints :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The matura of a four-year technical school collides the same way. -/
theorem collide_matura : Collide directorAppoints councilAppoints
    { exam := .maturski, school := .vocationalTechnical, additional := false } := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl⟩, ?_⟩
  intro a ⟨h1, h2⟩
  exact Appointer.noConfusion (h1.symm.trans h2)

/-- *Lex superior* names the law wherever both govern; it does not reconcile them. -/
theorem law_prevails (s : Sitting) (ha : directorAppoints.applies s) (hb : councilAppoints.applies s) :
    Prevails directorAppoints councilAppoints s :=
  (superior_beats_posterior (a := directorAppoints) (b := councilAppoints) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

end BihLaw.Findings.Bih0313
