import BihLaw.Defects

/-!
# BIH-1980, cross-check (MH-1763)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A person with one month of work experience is posted as registrar without the special exam. The rulebook gives six
months from the posting to pass it, and has the minister refuse a candidate with less than a year of experience.
-/

namespace BihLaw.Findings.Bih1980CrossCheck

/-- A person's posting as registrar. Times are whole months, counted from the day of the posting. -/
structure Situation where
  /-- does a registrar's work directly in a municipal or city registry service (čl. 2 st. 1) -/
  doesRegistrarsWork : Bool
  /-- secondary, higher or university education of a kind named in čl. 2 st. 2 -/
  education : Bool
  /-- passed the exam before the posting (the first way of čl. 2 st. 3) -/
  passedBefore : Bool
  /-- months of work experience on the day of the posting -/
  experienceAtPosting : Nat
  /-- how many months the person stays in the post -/
  monthsInPost : Nat
  /-- was doing a registrar's work on the day the law on registers entered into force (čl. 2 st. 4) -/
  inPostWhenLawEntered : Bool

/-- What the registrar does about the exam. -/
structure Conduct where
  /-- the month in which the minister decides on the application -/
  decisionMonth : Nat
  /-- the month in which the exam is passed -/
  passMonth : Nat

def source (article : String) : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara"
  gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17"
  article := article

/-- Work experience `t` months after the posting: a person in work gains a month of it each month. -/
def experienceAt (s : Situation) (t : Nat) : Nat := s.experienceAtPosting + t

/-- Čl. 2 st. 2: 'Obavezi polaganja posebnog ispita podliježu sva lica srednje, više i visoke stručne spreme, … koja
obavljaju poslove iz stava 1. ovog člana i koja imaju najmanje jednu godinu radnog iskustva.' -/
def MeetsConditions (s : Situation) (t : Nat) : Prop := s.education = true ∧ 12 ≤ experienceAt s t

/-- Čl. 6 st. 4: 'Federalni ministar donosi rješenje kojim odobrava polaganje ispita za matičara kandidatu koji ispunjava
uvjete za polaganje ispita iz člana 2. ovog pravilnika, odnosno rješenje kojim odbija zahtjev za polaganje ispita
kandidatu koji ne ispunjava propisane uvjete.' No power to let in a candidate who does not meet them; the proof of
experience goes with the application (čl. 6 st. 3 tač. 2). -/
def Admitted (s : Situation) (t : Nat) : Prop := MeetsConditions s t

/-- Čl. 2 st. 4: those found in the post when the law entered into force have two years from that day. -/
def foundInPost : Exception Situation where
  source := source "čl. 2 st. 4"
  holds s := s.inPostWhenLawEntered = true

/-- Čl. 2 st. 3: 'Poseban ispit se može polagati prije zasnivanja radnog odnosa za poslove matičara ili nakon zasnivanja
radnog odnosa i raspoređivanja i postavljenja na radno mjesto matičara, s tim što se u ovom slučaju ispit mora položiti u
roku od šest mjeseci od dana postavljenja na radno mjesto matičara.'

Whom it binds: čl. 2 st. 1 ('Obavezu polaganja posebnog ispita imaju sva lica koja neposredno obavljaju poslove
matičara') and st. 2, which speaks of persons with a year of experience. On its words st. 2 could keep a person out of
the duty until the year is full. So the scope asks that the year is full while the person is still in the post: then
st. 2 binds the person on either reading, and st. 3 still counts the time limit from the posting.

Complying: the exam is passed no later than six months from the posting, after a decision that admits the candidate
(čl. 6 st. 4 and 5: the decision sets the day of the exam). -/
def passWithinSixMonths : Norm Situation Conduct where
  source := source "čl. 2 st. 3"
  enacted := 20141018
  scope s := s.doesRegistrarsWork = true ∧ s.education = true ∧ s.passedBefore = false ∧
    12 ≤ experienceAt s s.monthsInPost
  exceptions := [foundInPost]
  deontic := .duty fun s c =>
    c.passMonth ≤ 6 ∧ c.decisionMonth ≤ c.passMonth ∧ Admitted s c.decisionMonth

/-- Posted with one month of experience, without the exam, and in the post for a year. -/
def beginner : Situation where
  doesRegistrarsWork := true
  education := true
  passedBefore := false
  experienceAtPosting := 1
  monthsInPost := 12
  inPostWhenLawEntered := false

theorem beginner_governed : passWithinSixMonths.applies beginner := by
  refine ⟨⟨rfl, rfl, rfl, by decide⟩, ?_⟩
  intro e he
  cases he with
  | head => intro h; exact absurd (show beginner.inPostWhenLawEntered = true from h) (by decide)
  | tail _ h => cases h

/-- With one month of experience at the posting (`beginner`) the year is full after eleven months. Any decision taken
within the six months finds at most seven months of experience and must refuse; when the year is full the time limit
has run out. -/
theorem defect : ImpossibleDuty passWithinSixMonths := by
  refine ⟨beginner, beginner_governed, ?_⟩
  intro c ⟨h₁, h₂, _, h₃⟩
  have h₃' : 12 ≤ 1 + c.decisionMonth := h₃
  omega

/-- How far it reaches: every registrar the duty governs who had less than six months of experience at the posting. -/
theorem impossible_under_six_months (s : Situation) (h : passWithinSixMonths.applies s)
    (hs : s.experienceAtPosting < 6) : ImpossibleDutyAt passWithinSixMonths s := by
  refine ⟨h, ?_⟩
  intro c ⟨h₁, h₂, _, h₃⟩
  have h₃' : 12 ≤ s.experienceAtPosting + c.decisionMonth := h₃
  omega

/-- Control: with six months or more the duty can be met. -/
theorem meetable_from_six_months (s : Situation) (h : passWithinSixMonths.applies s)
    (hs : 6 ≤ s.experienceAtPosting) : ¬ ImpossibleDutyAt passWithinSixMonths s := by
  intro ⟨_, hno⟩
  refine hno ⟨6, 6⟩ ⟨Nat.le_refl _, Nat.le_refl _, h.1.2.1, ?_⟩
  show 12 ≤ s.experienceAtPosting + 6
  omega

end BihLaw.Findings.Bih1980CrossCheck
