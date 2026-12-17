import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0316: practical training at an employer without a mentor: every pupil training at an employer has a mentor, an employee who has passed the mentor examination (RS Zakon o srednjem obrazovanju i vaspitanju čl. 45 st. 12–13) vs an employer unable to provide a mentor designates another person to work with the pupils (Pravilnik o načinu obrazovanja učenika u dualnom sistemu obrazovanja i praktičnoj nastavi kod poslodavca čl. 15 st. 3)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text; čl. 45 as replaced by 55/23
čl. 11) and the Minister's Правилник о начину образовања ученика у дуалном систему образовања и практичној настави код
послодавца (Službeni glasnik Republike Srpske 5/24, the Ministry's own copy; not amended), adopted under čl. 46 st. 5
of the law as amended by 55/23. Formalized in MH-486.

Law čl. 45 st. 2: 'Praktična nastava u dualnom sistemu obrazovanja odvija se u cijelosti kod poslodavca, uz obezbijeđenu
naknadu i mentorstvo.'
Law čl. 45 st. 12: 'Učenik koji obavlja praktičnu nastavu kod poslodavca ili dio praktične nastave kod poslodavca ima
mentora, kojeg je poslodavac odredio da realizuje praktičnu nastavu.'
Law čl. 45 st. 13: 'Mentor je lice koje je u radnom odnosu kod poslodavca i ima položen ispit za mentora, koji se polaže
u Privrednoj komori.'
Rulebook čl. 15 st. 1: 'Ментор је лице које је у радном односу код послодавца и има положен испит за ментора.'
Rulebook čl. 15 st. 3: 'Уколико није у могућности да обезбиједи ментора, послодавац одређује друго лице за рад са
ученицима током обављања практичне наставе код послодавца.'
Rulebook čl. 15 st. 4–5: the mentor or other person must not have been convicted, or be under criminal proceedings,
for the listed offences, nor be in the register of persons convicted of sexual abuse of children; the employer may not
designate a person who does not meet st. 4.
Rulebook čl. 9 st. 3 tač. 3: the employer 'за рад са ученицима обезбјеђује ментора или друго задужено лице које је у
радном односу код послодавца'.

Modelling choices.
* Situation: a pupil who does practical training, wholly or in part, at an employer (law čl. 45 st. 12; rulebook čl. 1),
  and whether the employer can provide a mentor. Conduct: the person the employer designates to carry out the
  practical training with the pupil: employed by the employer, has passed the mentor examination, meets the
  criminal-record conditions of rulebook čl. 15 st. 4.
* Law čl. 45 st. 12–13 is a duty: the pupil 'ima mentora' designated by the employer, and a mentor is an employee with
  the examination passed. The law gives no alternative and no exception. The criminal-record conditions are the
  rulebook's; leaving them out of the law's duty only widens what the rulebook must allow, and the witness meets them.
* Rulebook čl. 15 st. 3 is read as a permission: where the employer cannot provide a mentor, the practical training may
  go on with 'друго лице', an employee (čl. 9 st. 3 tač. 3) who meets st. 4 but has not passed the mentor examination
  (otherwise he would be a mentor, st. 1). Its condition 'није у могућности да обезбиједи ментора' is taken as a fact
  of the situation, not an open term: the witness is its plainest case, an employer none of whose employees has passed
  the examination when the training starts.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`. Both govern since the rulebook entered into force (2024);
  the law's čl. 45 st. 12–13 is of 55/23.
-/

namespace BihLaw.Findings.Bih0316

/-- A pupil doing practical training, wholly or in part, at an employer. -/
structure Training where
  /-- The employer can provide a mentor (rulebook čl. 15 st. 3 'Уколико није у могућности да обезбиједи ментора'):
  one of its employees has passed the mentor examination and can be designated. -/
  mentorAvailable : Bool
  deriving Repr

/-- The person the employer designates to carry out the practical training with the pupil. -/
structure Designee where
  /-- Employed by the employer ('u radnom odnosu kod poslodavca'). -/
  employed : Bool
  /-- Has passed the mentor examination at the Chamber of Commerce. -/
  mentorExam : Bool
  /-- Meets the criminal-record conditions of rulebook čl. 15 st. 4. -/
  meetsRecordConditions : Bool
  deriving DecidableEq, Repr

def lawSrc : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article := "čl. 45 st. 12" }

def rulebookSrc : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину образовања ученика у дуалном систему образовања и практичној настави код послодавца",
    gazette := "Službeni glasnik Republike Srpske 5/24", article := "čl. 15 st. 3" }

/-- Law čl. 45 st. 12: "Učenik koji obavlja praktičnu nastavu kod poslodavca ili dio praktične nastave kod poslodavca
ima mentora, kojeg je poslodavac odredio da realizuje praktičnu nastavu." St. 13: "Mentor je lice koje je u radnom
odnosu kod poslodavca i ima položen ispit za mentora, koji se polaže u Privrednoj komori."

Conditions encoded: a pupil training wholly or in part at an employer (the situation type). Compliant: the designee
is an employee who has passed the mentor examination. -/
def mentorRequired : Norm Training Designee :=
  { source := lawSrc
    scope := fun _ => True
    deontic := .duty fun _ d => d.employed = true ∧ d.mentorExam = true }

/-- Rulebook čl. 15 st. 3: "Уколико није у могућности да обезбиједи ментора, послодавац одређује друго лице за рад са
ученицима током обављања практичне наставе код послодавца." With čl. 9 st. 3 tač. 3 ('друго задужено лице које је у
радном односу код послодавца') and čl. 15 st. 4–5.

Conditions encoded: the employer cannot provide a mentor. Allows: an employee who meets the criminal-record
conditions, with or without the mentor examination. -/
def otherPersonAllowed : Norm Training Designee :=
  { source := rulebookSrc
    scope := fun t => t.mentorAvailable = false
    deontic := .permission fun _ d => d.employed = true ∧ d.meetsRecordConditions = true }

/-- Witness: a car-repair firm takes third-year pupils of a vocational school for practical training under a contract
with the school; none of its employees has passed the mentor examination. -/
def witness : Training := { mentorAvailable := false }

/-- The conduct: the firm designates its workshop foreman, an employee with a clean record who has not passed the
mentor examination. -/
def foreman : Designee := { employed := true, mentorExam := false, meetsRecordConditions := true }

theorem collide : Collide otherPersonAllowed mentorRequired witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    foreman, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

/-- The witness in words: a car-repair firm takes third-year pupils of a vocational school for part of their practical
training; none of its employees has passed the mentor examination, so it cannot provide a mentor. Rulebook čl. 15 st. 3
lets it designate another person, and it designates its foreman, an employee who meets the criminal-record conditions
of st. 4 but has no mentor examination. Law čl. 45 st. 12–13 requires every pupil training at an employer to have a
mentor, an employee who has passed the mentor examination. The rulebook allows what the law forbids; it is a bylaw of
the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict otherPersonAllowed mentorRequired :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0316
