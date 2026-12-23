import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0986 (rejected): a sixteen-year-old with finished primary school as participant in adult education (ZDK Zakon o obrazovanju odraslih čl. 23 st. 1 with čl. 2 tač. a vs čl. 23 st. 2)

Formalized in MH-906. Text: 5/14 with 13/18 applied (13/18 touches neither čl. 2 nor čl. 23).

Čl. 2 tač. a: 'odrasli su lica starija od 15 godina koja nisu završila osnovno obrazovanje, odnosno lica starija od 18
godina koja su završila osnovno obrazovanje u redovnom školovanju i druga lica koja se obrazuju, a da pri tom nemaju
status učenika ili studenta'. Čl. 23 st. 1: 'Odrasli koji se upisuju u program obrazovanja za odrasle stjeću status
polaznika obrazovanja.' st. 2: 'Polaznik obrazovanja odraslih u smislu ovog Zakona može biti lice starije od 15 godina
koje nije završilo osnovno obrazovanje, odnosno lice koje je starije od 18 godina, a da pri tom nema status učenika ili
studenta.' Čl. 24 st. 1: 'Status polaznika obrazovanja stiče se upisom u odgovarajući program obrazovanja.'

**Why the finding is rejected.** St. 1 says what enrolment does: the status comes with it (so also čl. 24 st. 1). St. 2 says
who may be a participant. St. 1 gives nobody a right to be enrolled and obliges no institution to enrol; čl. 24 st. 3 and 5
leave the conditions to the programme and the organiser, and čl. 9 st. 2, by which adults may acquire knowledge under a
programme, does so 'u skladu sa ovim Zakonom', so within čl. 23 st. 2. The institution that does not enrol the
sixteen-year-old honours both paragraphs (`no_collision`), and čl. 50 st. 1 tač. a, which fines acting against čl. 23, asks
exactly that of it.

The candidate took the enrolment as made. Then the paragraphs do collide (`collide_if_enrolled`), but the enrolment is the
breach of st. 2, not a fact both paragraphs start from. They collide too if st. 1 is read as permitting the enrolment of every
adult (`collide_if_permission`), which its words do not say.

The rejection takes 'druga lica' at its widest (anyone being educated), the reading most favourable to the finding.
-/

namespace BihLaw.Findings.Bih0986

/-- A person who applies for a programme of adult education. -/
structure Applicant where
  /-- Completed months of life. -/
  ageMonths : Nat
  finishedPrimary : Bool
  /-- 'status učenika ili studenta'. -/
  pupilOrStudent : Bool
  /-- 'druga lica koja se obrazuju'. -/
  beingEducated : Bool

/-- What the institution does with the application. -/
structure Outcome where
  enrolled : Bool
  /-- The person has the status of participant ('status polaznika obrazovanja'). -/
  participant : Bool

def aduSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Zeničko-dobojskog kantona 5/14, 13/18", article := article }

/-- Čl. 23 st. 2 (quoted above): the two groups, without the status of pupil or student. -/
def MayParticipate (p : Applicant) : Prop :=
  ((180 < p.ageMonths ∧ p.finishedPrimary = false) ∨ 216 < p.ageMonths) ∧ p.pupilOrStudent = false

/-- Čl. 2 tač. a (quoted above), the third group read at its widest. -/
def Adult (p : Applicant) : Prop :=
  ((180 < p.ageMonths ∧ p.finishedPrimary = false) ∨ (216 < p.ageMonths ∧ p.finishedPrimary = true) ∨
    p.beingEducated = true) ∧ p.pupilOrStudent = false

/-- Čl. 23 st. 1 with čl. 24 st. 1: an adult who is enrolled has the status. -/
def statusByEnrolment : Norm Applicant Outcome :=
  { source := aduSource "čl. 23 st. 1"
    scope := Adult
    deontic := .duty fun _ c => c.enrolled = true → c.participant = true }

/-- Čl. 23 st. 2: only a person of the two groups may be a participant. -/
def whoMayParticipate : Norm Applicant Outcome :=
  { source := aduSource "čl. 23 st. 2"
    scope := fun _ => True
    deontic := .duty fun p c => c.participant = true → MayParticipate p }

/-- Not enrolling a person st. 2 leaves out honours both paragraphs; so they collide for nobody. -/
theorem no_collision (p : Applicant) : ¬ Collide statusByEnrolment whoMayParticipate p :=
  fun ⟨_, _, h⟩ => h ⟨false, false⟩ ⟨fun e => Bool.noConfusion e, fun e => Bool.noConfusion e⟩

/-- The rejection of BIH-0986. -/
theorem not_genuine : ∀ p, ¬ GenuineConflictAt statusByEnrolment whoMayParticipate p :=
  fun p h => no_collision p h.1

/-- A person of 16 with finished primary school, not a pupil, who signs up for a welding course. -/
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

end BihLaw.Findings.Bih0986
