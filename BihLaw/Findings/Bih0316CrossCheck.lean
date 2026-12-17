import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0316, cross-check (MH-492)

Second formalization, written without reading `BihLaw.Findings.Bih0316` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23, 59/26
applied by hand; čl. 45 as 55/23 replaced it) and
`corpus/rs/pravilnik-o-nacinu-obrazovanja-ucenika-u-dualnom-sistemu-obrazovanja-i-prakticnoj-nastavi-kod-poslodavca/`
(5/24, unamended; adopted under čl. 46 st. 5 of the law as amended by 55/23).

**The law.** Zakon o srednjem obrazovanju i vaspitanju, čl. 45:

* st. 1: dual education "U srednjim stručnim i stručnim tehničkim školama".
* st. 2: "Praktična nastava u dualnom sistemu obrazovanja odvija se u cijelosti kod poslodavca, uz
  obezbijeđenu naknadu i mentorstvo."
* st. 12: "Učenik koji obavlja praktičnu nastavu kod poslodavca ili dio praktične nastave kod
  poslodavca ima mentora, kojeg je poslodavac odredio da realizuje praktičnu nastavu."
* st. 13: "Mentor je lice koje je u radnom odnosu kod poslodavca i ima položen ispit za mentora, koji
  se polaže u Privrednoj komori."
* čl. 44 st. 1–3: practical training in vocational and technical schools, partly "kod poslodavca".
  No provision of the law lets another person stand in for the mentor; no transitional clause defers
  st. 12–13 (čl. 171a–176a read).

**The bylaw.** Правилник о начину образовања ученика у дуалном систему образовања и практичној
настави код послодавца (5/24):

* čl. 9 st. 3 tač. 3: the employer "за рад са ученицима обезбјеђује ментора или друго задужено лице
  које је у радном односу код послодавца".
* čl. 15 st. 1: "Ментор је лице које је у радном односу код послодавца и има положен испит за ментора."
* čl. 15 st. 3: "Уколико није у могућности да обезбиједи ментора, послодавац одређује друго лице за
  рад са ученицима током обављања практичне наставе код послодавца."
* čl. 15 st. 4–5: the mentor or the other person must have no conviction or pending criminal case for
  the listed offences and not be in the register of sex offenders against children; the employer "не
  може одредити лице које не испуњава услове из става 4."

**The collision.** An employer that trains pupils of a vocational school and has no employee who has
passed the mentor examination. The bylaw (čl. 15 st. 3, with čl. 9 st. 3 tač. 3 and st. 4–5) allows it
to designate another employee, without the examination and with a clean record, to work with the
pupils. The law (čl. 45 st. 12 with st. 13) requires every pupil training at an employer to have a
mentor designated by the employer, and a mentor is an employee who has passed the examination. The
designation the bylaw allows is one the law does not make lawful. A bylaw against its law, neither
yielding: genuine (`unsettled_of_rank_ne`).

**Readings.**

* Čl. 45 st. 12 "ima mentora, kojeg je poslodavac odredio" is a duty of the employer: the person it
  designates for the pupil's practical training must be a mentor in the sense of st. 13. It is not
  limited to the dual system (st. 12 says "praktičnu nastavu kod poslodavca ili dio" in general).
* The bylaw's "није у могућности да обезбиједи ментора" is modelled by its plainest case, an employer
  with no employee who has passed the mentor examination; the bylaw may reach other cases too, which
  does not touch the witness. It is a fact, not a term a body determines, so it is not an `OpenTerm`.
* The other person ("друго лице") is someone who need not meet st. 1 (otherwise it would be a mentor);
  the bylaw requires only employment (čl. 9 st. 3 tač. 3) and a clean record (čl. 15 st. 4–5), both
  encoded in what the permission allows.
-/

namespace BihLaw.Findings.Bih0316CrossCheck

open BihLaw

/-- A pupil's practical training. -/
structure Situation where
  /-- the pupil is in a vocational or technical secondary school (law čl. 44 st. 1, čl. 45 st. 1) -/
  vocationalSchool : Bool
  /-- the training (or a part of it) takes place at an employer (law čl. 45 st. 12) -/
  atEmployer : Bool
  /-- employees of the employer who have passed the mentor examination -/
  employeesWithMentorExam : Nat
  deriving Repr, DecidableEq

/-- The person the employer designates to work with the pupil. -/
structure Conduct where
  /-- employed by the employer -/
  employed : Bool
  /-- has passed the mentor examination at the Chamber of Commerce -/
  mentorExam : Bool
  /-- meets the bylaw's čl. 15 st. 4 (no conviction, no pending case for the listed offences, not in
  the register) -/
  cleanRecord : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину образовања ученика у дуалном систему образовања и практичној настави код послодавца",
    gazette := "Službeni glasnik Republike Srpske 5/24", article }

/-- Law čl. 45 st. 12 with st. 13: "Učenik koji obavlja praktičnu nastavu kod poslodavca ili dio
praktične nastave kod poslodavca ima mentora, kojeg je poslodavac odredio …"; "Mentor je lice koje je u
radnom odnosu kod poslodavca i ima položen ispit za mentora …". Condition: a pupil of a vocational or
technical school training at an employer. Duty: the designated person is employed there and has passed
the mentor examination. -/
def mentorRequired : Norm Situation Conduct :=
  { source := lawSrc "čl. 45 st. 12",
    scope := fun s => s.vocationalSchool = true ∧ s.atEmployer = true,
    deontic := .duty fun _ c => c.employed = true ∧ c.mentorExam = true }

/-- Bylaw čl. 15 st. 3 (with čl. 9 st. 3 tač. 3 and čl. 15 st. 4–5): "Уколико није у могућности да
обезбиједи ментора, послодавац одређује друго лице за рад са ученицима …". Condition: a pupil training
at an employer that cannot provide a mentor (here: has no employee with the mentor examination).
Permission: an employee with a clean record, whether or not with the examination. -/
def otherPerson : Norm Situation Conduct :=
  { source := bylawSrc "čl. 15 st. 3",
    scope := fun s => s.vocationalSchool = true ∧ s.atEmployer = true ∧
      s.employeesWithMentorExam = 0,
    deontic := .permission fun _ c => c.employed = true ∧ c.cleanRecord = true }

/-- A vocational-school pupil training at an employer none of whose employees has passed the mentor
examination. -/
def witness : Situation :=
  { vocationalSchool := true, atEmployer := true, employeesWithMentorExam := 0 }

/-- An employee with a clean record and without the mentor examination. -/
def designee : Conduct := { employed := true, mentorExam := false, cleanRecord := true }

theorem collide : Collide otherPerson mentorRequired witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    designee, ⟨rfl, rfl⟩, by simp [designee]⟩

/-- A vocational-school pupil trains at an employer with no employee who has passed the mentor
examination: the bylaw (čl. 15 st. 3) lets the employer designate another employee, without the
examination, to work with the pupil; the law (čl. 45 st. 12–13) requires a mentor, an employee who has
passed it. A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict otherPerson mentorRequired :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails mentorRequired otherPerson witness :=
  (superior_beats_posterior (a := mentorRequired) (b := otherPerson) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

end BihLaw.Findings.Bih0316CrossCheck
