import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1038 (rejected): a sixteen-year-old with finished primary school as participant in adult education (Bosansko-podrinjski kanton Goražde, Zakon o obrazovanju odraslih čl. 42 st. 1 with čl. 4 tač. b vs čl. 42 st. 2)

Formalized in MH-916; the encoding and the decision of its twin BIH-0986 (Zeničko-dobojski kanton). Text: 5/15 with 12/19 and
7/26 applied; čl. 42 and čl. 4 tač. b are as published in 5/15.

Čl. 4 tač. b: ''Одрасли' су лица старија од 15 година која нису завршила основно образовање, односно лица старија од 18 година
која су завршила основно образовање у редовном школовању и друга лица која се образују, а да при том немају статус ученика или
студента'. Čl. 42 st. 1: 'Одрасли који се уписују у програм образовања за одрасле стичу статус полазника образовања, а статус
кандидата укључивањем у поступак признавања претходног учења.' st. 2: 'Полазник образовања одраслих у смислу овог Закона може
бити лице старије од 15 година које није завршило основно образовање, односно лице које је старије од 18 година, а да при том
нема статус ученика или студента.'

**Why the finding is rejected.** St. 1 says what enrolment does: the status comes with it. St. 2 says who may be a participant.
St. 1 gives nobody a right to be enrolled and obliges no organiser to enrol; čl. 44 st. 2 and 6 leave the conditions to the
programme and, for non-formal programmes, to the organiser, and čl. 12 st. 2 lets adults learn under a programme 'у складу са
овим Законом', so within čl. 42 st. 2. The organiser that does not enrol the sixteen-year-old honours both (`no_collision`).
Čl. 4 st. 2 (7/26) opens primary education to those of 15 to 18 who have not finished it; it does not reach this person and gives
no right to other programmes.

The candidate took the enrolment as made. Then the paragraphs do collide (`collide_if_enrolled`), but the enrolment is the
breach of st. 2, not a fact both start from. They collide too if st. 1 is read as permitting the enrolment of every adult
(`collide_if_permission`), which its words do not say. 'Друга лица' is taken at its widest (anyone being educated), the reading
most favourable to the finding.

This law has neither the second statement of the rule on enrolment (ZDK čl. 24 st. 1) nor the fine for breaching it (ZDK čl. 50
st. 1 tač. a; čl. 77 here does not name čl. 42) that supported the rejection of BIH-0986. The proof uses neither.
-/

namespace BihLaw.Findings.Bih1038

/-- A person who applies for a programme of adult education. -/
structure Applicant where
  /-- Completed months of life. -/
  ageMonths : Nat
  finishedPrimary : Bool
  /-- 'статус ученика или студента'. -/
  pupilOrStudent : Bool
  /-- 'друга лица која се образују'. -/
  beingEducated : Bool

/-- What the organiser does with the application. -/
structure Outcome where
  enrolled : Bool
  /-- The person has the status of participant ('статус полазника образовања'). -/
  participant : Bool

def aduSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о образовању одраслих Босанско-подрињског кантона Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26", article := article }

/-- Čl. 42 st. 2 (quoted above): the two groups, without the status of pupil or student. -/
def MayParticipate (p : Applicant) : Prop :=
  ((180 < p.ageMonths ∧ p.finishedPrimary = false) ∨ 216 < p.ageMonths) ∧ p.pupilOrStudent = false

/-- Čl. 4 tač. b (quoted above), the third group read at its widest. -/
def Adult (p : Applicant) : Prop :=
  ((180 < p.ageMonths ∧ p.finishedPrimary = false) ∨ (216 < p.ageMonths ∧ p.finishedPrimary = true) ∨
    p.beingEducated = true) ∧ p.pupilOrStudent = false

/-- Čl. 42 st. 1: an adult who is enrolled has the status. -/
def statusByEnrolment : Norm Applicant Outcome :=
  { source := aduSource "čl. 42 st. 1"
    scope := Adult
    deontic := .duty fun _ c => c.enrolled = true → c.participant = true }

/-- Čl. 42 st. 2: only a person of the two groups may be a participant. -/
def whoMayParticipate : Norm Applicant Outcome :=
  { source := aduSource "čl. 42 st. 2"
    scope := fun _ => True
    deontic := .duty fun p c => c.participant = true → MayParticipate p }

/-- Not enrolling a person st. 2 leaves out honours both paragraphs; so they collide for nobody. -/
theorem no_collision (p : Applicant) : ¬ Collide statusByEnrolment whoMayParticipate p :=
  fun ⟨_, _, h⟩ => h ⟨false, false⟩ ⟨fun e => Bool.noConfusion e, fun e => Bool.noConfusion e⟩

/-- The rejection of BIH-1038. -/
theorem not_genuine : ∀ p, ¬ GenuineConflictAt statusByEnrolment whoMayParticipate p :=
  fun p h => no_collision p h.1

/-- A person of 16 with finished primary school, not a pupil, who signs up for a computer course. -/
def witness : Applicant :=
  { ageMonths := 195, finishedPrimary := true, pupilOrStudent := false, beingEducated := true }

theorem witness_excluded : ¬ MayParticipate witness := by
  intro ⟨h, _⟩
  rcases h with ⟨_, h⟩ | h
  · exact Bool.noConfusion h
  · exact absurd h (by decide)

/-- Both paragraphs govern the witness (the theorem above is not vacuous). -/
theorem both_apply : statusByEnrolment.applies witness ∧ whoMayParticipate.applies witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr rfl), rfl⟩, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's reading, not taken: the enrolment is a fact that cannot change. -/
def statusOfEnrolled : Norm Applicant Outcome :=
  { statusByEnrolment with
    deontic := .duty fun _ c => c.enrolled = true ∧ (c.enrolled = true → c.participant = true) }

theorem collide_if_enrolled : Collide statusOfEnrolled whoMayParticipate witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr rfl), rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨⟨he, hs⟩, hm⟩ => witness_excluded (hm (hs he))⟩

/-- Another reading not taken: st. 1 permits every adult to be enrolled as a participant. -/
def permissionToEnrol : Norm Applicant Outcome :=
  { statusByEnrolment with deontic := .permission fun _ c => c.enrolled = true ∧ c.participant = true }

theorem collide_if_permission : Collide permissionToEnrol whoMayParticipate witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr rfl), rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨true, true⟩, ⟨rfl, rfl⟩, fun h => witness_excluded (h rfl)⟩

end BihLaw.Findings.Bih1038
