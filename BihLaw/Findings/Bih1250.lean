import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1250 (rejected): a sixteen-year-old with finished primary school as participant in adult education (Kanton 10, Zakon o obrazovanju odraslih čl. 19 st. 1 with čl. 2 st. 2 tač. a vs čl. 19 st. 2)

Formalized in MH-965; the encoding and the decision of its twins BIH-0986 (Zeničko-dobojski kanton) and BIH-1038
(Bosansko-podrinjski kanton). Text: 1/17, as published.

Čl. 2 st. 2 tač. a: 'odrasli su osobe starije od 15 godina koje nisu završile osnovno obrazovanje, odnosno osobe starije od 18
godina koje su završile osnovno obrazovanje u redovnom školovanju i druge osobe koje se obrazuju, a da pri tom nemaju status
učenika'. Čl. 19 st. 1: 'Odrasli koji se upisuju u program obrazovanja za odrasle stječu status polaznika obrazovanja.' st. 2:
'Polaznik obrazovanja odraslih u smislu ovog Zakona može biti osoba starija od 15 godina koja nije završila osnovno obrazovanje,
odnosno osoba koja je starija od 18 godina, a da pri tom nema status učenika.'

**Why the finding is rejected.** St. 1 says what enrolment does: the status comes with it (so also čl. 20 st. 1, 'Status polaznika
obrazovanja stječe se upisom u odgovarajući program obrazovanja'). St. 2 says who may be a participant. St. 1 gives nobody a right
to be enrolled and obliges no organiser to enrol; čl. 20 st. 3 leaves the conditions to the programme, and čl. 8 st. 2 lets adults
learn under a programme 'u skladu s ovim Zakonom', so within čl. 19 st. 2. The organiser that does not enrol the sixteen-year-old
honours both (`no_collision`), and that is what čl. 39 st. 1 tač. a, which fines acting against čl. 19, asks of it.

The candidate took the enrolment as made. Then the paragraphs do collide (`collide_if_enrolled`), but the enrolment is the breach
of st. 2, not a fact both start from. They collide too if st. 1 is read as permitting the enrolment of every adult
(`collide_if_permission`), which its words do not say. 'Druge osobe' is taken at its widest (anyone being educated), the reading
most favourable to the finding.
-/

namespace BihLaw.Findings.Bih1250

/-- A person who applies for a programme of adult education. -/
structure Applicant where
  /-- Completed months of life. -/
  ageMonths : Nat
  finishedPrimary : Bool
  /-- 'status učenika'. -/
  pupil : Bool
  /-- 'druge osobe koje se obrazuju'. -/
  beingEducated : Bool

/-- What the organiser does with the application. -/
structure Outcome where
  enrolled : Bool
  /-- The person has the status of participant ('status polaznika obrazovanja'). -/
  participant : Bool

def aduSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Hercegbosanske županije 1/17", article := article }

/-- Čl. 19 st. 2 (quoted above): the two groups, without the status of pupil. -/
def MayParticipate (p : Applicant) : Prop :=
  ((180 < p.ageMonths ∧ p.finishedPrimary = false) ∨ 216 < p.ageMonths) ∧ p.pupil = false

/-- Čl. 2 st. 2 tač. a (quoted above), the third group read at its widest. -/
def Adult (p : Applicant) : Prop :=
  ((180 < p.ageMonths ∧ p.finishedPrimary = false) ∨ (216 < p.ageMonths ∧ p.finishedPrimary = true) ∨
    p.beingEducated = true) ∧ p.pupil = false

/-- Čl. 19 st. 1: an adult who is enrolled has the status. -/
def statusByEnrolment : Norm Applicant Outcome :=
  { source := aduSource "čl. 19 st. 1"
    scope := Adult
    deontic := .duty fun _ c => c.enrolled = true → c.participant = true }

/-- Čl. 19 st. 2: only a person of the two groups may be a participant. -/
def whoMayParticipate : Norm Applicant Outcome :=
  { source := aduSource "čl. 19 st. 2"
    scope := fun _ => True
    deontic := .duty fun p c => c.participant = true → MayParticipate p }

/-- Not enrolling a person st. 2 leaves out honours both paragraphs; so they collide for nobody. -/
theorem no_collision (p : Applicant) : ¬ Collide statusByEnrolment whoMayParticipate p :=
  fun ⟨_, _, h⟩ => h ⟨false, false⟩ ⟨fun e => Bool.noConfusion e, fun e => Bool.noConfusion e⟩

/-- The rejection of BIH-1250. -/
theorem not_genuine : ∀ p, ¬ GenuineConflictAt statusByEnrolment whoMayParticipate p :=
  fun p h => no_collision p h.1

/-- A person of 16 with finished primary school, not a pupil, who signs up for a computer course. -/
def witness : Applicant :=
  { ageMonths := 195, finishedPrimary := true, pupil := false, beingEducated := true }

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

end BihLaw.Findings.Bih1250
