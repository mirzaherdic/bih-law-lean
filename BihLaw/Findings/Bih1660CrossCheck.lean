import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1660, cross-check (MH-1499)

Second formalization, written without reading `BihLaw.Findings.Bih1660` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1499 and the articles in `corpus/`.

**One grade.** The law has the work of teachers graded once in two years (čl. 90 st. 1) and expert supervision, which covers
"praćenje i ocjenjivanje rada nastavnika", at least once in two years (čl. 97). On the report of the supervision the teachers'
council "donosi ocjenu rada" (čl. 98 st. 2). The rulebook has the director give the grade of the same work by a decision, the
supervisor's report being one element (čl. 11 st. 1 tač. f, čl. 16 st. 3).

**The law's other articles.** Čl. 103 lets the director assess all employees ("vrši njihovo ocjenjivanje") and čl. 108 has the
council 'propose' the grade. They look like the rulebook's model, so they have to be answered here. Čl. 98 st. 2 is the
narrower rule: teaching staff, once a supervision report exists. Within the law it prevails over čl. 103 (`council_over_director`),
and čl. 103 and 108 keep the cases without a report. The rulebook makes no difference between the two cases, so with a
report it collides with čl. 98 st. 2. `no_collision_if_council_only_proposes` proves the other reading, on which 'donosi
ocjenu' in čl. 98 means the proposal of čl. 108: then nothing collides. It leaves the words 'donosi ocjenu' without effect;
where the law means a proposal it says 'predlaže'.
-/

namespace BihLaw.Findings.Bih1660CrossCheck

open BihLaw

inductive School where
  | primary
  | secondary
  deriving DecidableEq, Repr

inductive Role where
  | teacher
  | professionalAssociate
  /-- saradnik: in the law, not in the rulebook -/
  | associate
  /-- an employee of the school outside teaching -/
  | otherEmployee
  deriving DecidableEq, Repr

/-- An employee whose work is to be graded. -/
structure Assessment where
  school : School
  role : Role
  /-- a report on expert supervision was submitted to the teachers' council (law čl. 98 st. 1) -/
  supervisionReport : Bool
  /-- employed for an indefinite time, or for a fixed time of more than six months in a school year (rulebook čl. 4 st. 1 tač. a) -/
  lastingEmployment : Bool
  /-- the prescribed profile and qualification (čl. 4 st. 1 tač. b) -/
  qualified : Bool
  /-- the professional exam is passed (čl. 4 st. 1 tač. c) -/
  examPassed : Bool
  /-- worked less than six months in a teaching year (čl. 4 st. 2) -/
  underSixMonths : Bool
  deriving DecidableEq, Repr

inductive Body where
  | teachersCouncil
  | director
  deriving DecidableEq, Repr

structure Grading where
  /-- who gives the grade -/
  gradedBy : Body
  /-- the assessment commission proposed it -/
  commissionProposed : Bool
  /-- the teachers' council proposed or accepted the proposed grade -/
  councilProposed : Bool
  deriving DecidableEq, Repr

def schoolLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o srednjoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- The rulebook of the Ministry of education, adopted under čl. 64 of the primary-school law and čl. 90 of the
secondary-school law. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw
    act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu"
    gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article }

def TeachingStaff (a : Assessment) : Prop :=
  a.role = .teacher ∨ a.role = .professionalAssociate ∨ a.role = .associate

/-- Law čl. 98 st. 2: "Na osnovu izvještaja o stručnom nadzoru, nastavničko vijeće srednje škole donosi ocjenu rada i
napredovanja nastavnika, stručnog saradnika i saradnika." -/
def councilGrades : Norm Assessment Grading :=
  { source := schoolLaw "čl. 98 st. 2"
    scope := fun a => a.school = .secondary ∧ TeachingStaff a ∧ a.supervisionReport = true
    deontic := .duty fun _ g => g.gradedBy = .teachersCouncil }

/-- Rulebook čl. 4 st. 2: such work "ne ocjenjuje se u smislu stava (1) člana 3. ovoga pravilnika". -/
def notAssessed : Exception Assessment :=
  { source := rulebook "čl. 4 st. 2", holds := fun a => a.underSixMonths = true }

/-- Rulebook čl. 16 st. 2: "Ocjenu rada nastavnika i stručnih saradnika u odgojno-obrazovnim ustanovama, prema elementima iz
članova 11. i 12. ovoga pravilnika, donosi rješenjem direktor odgojno-obrazovne ustanove na prijedlog komisije." St. 1: the
proposal "mora biti prethodno utvrđen i prihvaćen na sjednici nastavničkog vijeća". The institutions are primary and secondary
schools (čl. 1); who can be assessed: čl. 4 st. 1. -/
def directorGrades : Norm Assessment Grading :=
  { source := rulebook "čl. 16 st. 2"
    scope := fun a => (a.role = .teacher ∨ a.role = .professionalAssociate) ∧ a.lastingEmployment = true ∧
      a.qualified = true ∧ a.examPassed = true
    exceptions := [notAssessed]
    deontic := .duty fun _ g => g.gradedBy = .director ∧ g.commissionProposed = true ∧ g.councilProposed = true }

/-- A permanently employed, qualified teacher of a secondary school who worked the whole period; the supervision report on
their work is before the teachers' council. -/
def witness : Assessment :=
  { school := .secondary, role := .teacher, supervisionReport := true, lastingEmployment := true, qualified := true
    examPassed := true, underSixMonths := false }

theorem rulebook_applies : directorGrades.applies witness :=
  ⟨⟨Or.inl rfl, rfl, rfl, rfl⟩, by simp [directorGrades, notAssessed, witness]⟩

/-- **The conflict.** For the witness the law has the council give the grade of the work, the rulebook the director. The council's
acceptance of the commission's proposal (čl. 16 st. 1) is not the grade, which the director's decision gives. -/
theorem conflict : GenuineConflict councilGrades directorGrades :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩, rulebook_applies,
      fun _ ⟨h, h'⟩ => Body.noConfusion (h.symm.trans h'.1)⟩,
    unsettled_of_rank_ne (by simp [councilGrades, directorGrades, schoolLaw, rulebook]) id id⟩

/-- Law čl. 103: the director "odlučuje o raspoređivanju nastavnika i radnika srednje škole … i vrši njihovo ocjenjivanje u skladu
s rezultatima njihovoga rada". -/
def directorAssessesAll : Norm Assessment Grading :=
  { source := schoolLaw "čl. 103"
    scope := fun a => a.school = .secondary
    deontic := .duty fun _ g => g.gradedBy = .director }

/-- Within the law, čl. 98 st. 2 is the special rule and prevails over čl. 103: čl. 103 does not carry the rulebook's
solution where a supervision report exists. -/
theorem council_over_director : Settled councilGrades directorAssessesAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with supervisionReport := false }, rfl, fun h => Bool.noConfusion h.2.2⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

/-- Čl. 98 st. 2 read as čl. 108 words the council's task: "predlaže ocjenu o njihovom radu". -/
def councilOnlyProposes : Norm Assessment Grading :=
  { councilGrades with deontic := .duty fun _ g => g.councilProposed = true }

/-- Control: on that reading the rulebook, whose proposal the council must accept, honours the law. -/
theorem no_collision_if_council_only_proposes (a : Assessment) : ¬ Collide councilOnlyProposes directorGrades a :=
  fun hc => hc.2.2 ⟨.director, true, true⟩ ⟨rfl, rfl, rfl, rfl⟩

/-- Control: without a supervision report čl. 98 st. 2 does not apply. -/
theorem no_collision_without_report {a : Assessment} (h : a.supervisionReport = false) :
    ¬ Collide councilGrades directorGrades a :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2)

end BihLaw.Findings.Bih1660CrossCheck
