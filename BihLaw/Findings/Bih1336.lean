import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1336 (rejected): the conditions of election to a scientific title in the Kanton Sarajevo research law (čl. 31) and the points of the state instruction (čl. 6 and 9) are cumulative

Formalized in MH-998; decided as its twin BIH-1264 (Tuzlanski kanton).

Zakon o naučnoistraživačkoj djelatnosti (Službene novine Kantona Sarajevo 26/16):
* čl. 31 st. 1: 'Minimalni uslovi za izbor u naučna i istraživačka zvanja su: … d) naučni saradnik: naučno zvanje doktora …
  ili stepen trećeg ciklusa studija … sa prosječnom ocjenom … najmanje 8 ili 3,5; najmanje tri naučna rada iz oblasti za koju
  se bira objavljena u priznatim publikacijama; pokazane naučnoistraživačke sposobnosti'; tač. e and f for the higher titles;
* čl. 29 st. 1 (higher education institutions) and čl. 30 st. 1 (institutes): the election is made 'u svim slučajevima javnim
  konkursom, u skladu sa kriterijima utvrđenim ovim zakonom, statutom i pravilnikom kojim se utvrđuju općeprihvaćeni
  standardi u datoj oblasti koji donosi ministar';
* čl. 36 st. 1 tač. c fines an institute that elects staff 'koje ne ispunjava uslove za izbor propisane ovim zakonom i
  provedbenim propisima'.

Uputstvo o metodološkom okviru i principima za izradu pravilnika o minimalnim uvjetima za izbor u naučna zvanja (Službeni
glasnik BiH 47/12): čl. 6 'Minimalni uslovi za sticanje naučnih zvanja su: a) Za naučnog saradnika može biti biran
kandidat koji: … 2) ima minimum kvantitativih uslova predviđenih članom 9. …'; čl. 11: 'Na osnovu ovog Uputstva nadležna
ministarstva u Bosni i Hercegovini donijet će ili uskladiti postojeće pravilnike …'.

Modelling choices.
* Situation: a candidate for one of the three scientific titles. Conduct: the electing body (senate, čl. 29; council of the
  institute with the Ministry's consent, čl. 30) elects or does not.
* **What čl. 31 says.** It lists 'minimalni uslovi', and čl. 29 and 30 add the statute's and the rulebook's criteria. So the law
  does not let a body elect on čl. 31 alone: both norms limit whom it may elect, and neither obliges it to elect.
* The instruction is given its widest reach here, as if it bound the electing body directly. Its addressees are the ministries
  that make the rulebooks (čl. 1, 11; framework law 43/09 čl. 12 st. 2). If it reaches only them, there is less to collide.
* Points are counted in thousandths, after the share by number of authors (čl. 9 st. 2, 3) and the cap at the end of čl. 9
  st. 1 tač. c, so that every value of čl. 7 is whole.
-/

namespace BihLaw.Findings.Bih1336

/-- The scientific titles (research law čl. 31 st. 1 tač. d–f; instruction čl. 2). -/
inductive Title where
  | saradnik
  | visiSaradnik
  | savjetnik
  deriving Repr, DecidableEq

/-- The three groups of sciences of instruction čl. 5. -/
inductive Group where
  /-- Natural, medical and health sciences. -/
  | one
  /-- Engineering, technology and agricultural sciences. -/
  | two
  /-- Social sciences and humanities. -/
  | three
  deriving Repr, DecidableEq

structure Candidate where
  title : Title
  group : Group
  /-- A doctorate or the third cycle in the field. -/
  doctorate : Bool
  /-- 'sa prosječnom ocjenom na prvom, drugom i trećem ciklusu studija najmanje 8 ili 3,5' (tač. d). -/
  averageMet : Bool
  /-- Papers in the field in 'priznatim publikacijama', for the higher titles those since the previous title. -/
  papers : Nat
  /-- Published scientific books since the previous title. -/
  books : Nat
  /-- 'originalni naučni uspjeh kao što je naučni projekt, patent ili originalni metod' since the previous title. -/
  success : Bool
  /-- At least one election period in the previous title. -/
  periodServed : Bool
  /-- The candidate meets the criteria of the statute and of the minister's rulebook (čl. 29 st. 1, 30 st. 1). -/
  criteriaMet : Bool
  /-- Total points, in thousandths (instruction čl. 7 and 9). -/
  points : Nat
  /-- Points from the categories of row 1 of the table for the title and group. -/
  row1 : Nat
  /-- Points from the categories of row 2. -/
  row2 : Nat
  /-- One paper of the listed national categories in a language of the constituent peoples (čl. 9 st. 1). -/
  nationalPaper : Bool
  deriving Repr

inductive Decision where
  | elect
  | notElect
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Kantona Sarajevo 26/16",
    article := "čl. 29 st. 1, 30 st. 1, 31 st. 1 tač. d, e, f" }

def stateSource : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o metodološkom okviru i principima za izradu pravilnika o minimalnim uvjetima za izbor u naučna zvanja",
    gazette := "Službeni glasnik BiH 47/12",
    article := "čl. 6, 9 st. 1" }

/-- 'pokazane naučnoistraživačke sposobnosti' (čl. 31 st. 1 tač. d): the law gives no measure. -/
def ability : OpenTerm Candidate :=
  { term := "pokazane naučnoistraživačke sposobnosti"
    source := { cantonSource with article := "čl. 31 st. 1 tač. d" }
    decidedBy := "the body that elects, on the commission's report (čl. 29, 30), under court review"
    why := "the law does not say how the ability is shown or measured" }

/-- The law's own conditions, čl. 31 st. 1 tač. d (doctorate, average, three papers, ability), tač. e (one period, five
papers, a book, an original success) and tač. f (one period, eight papers, two books, an original success). -/
def LawConditions (k : Candidate) : Prop :=
  match k.title with
  | .saradnik => k.doctorate = true ∧ k.averageMet = true ∧ 3 ≤ k.papers ∧ ability.Holds k
  | .visiSaradnik => k.periodServed = true ∧ 5 ≤ k.papers ∧ 1 ≤ k.books ∧ k.success = true
  | .savjetnik => k.periodServed = true ∧ 8 ≤ k.papers ∧ 2 ≤ k.books ∧ k.success = true

/-- The minima of instruction čl. 9 st. 1 in thousandths: total, row 1, row 2. -/
def minima : Title → Group → Nat × Nat × Nat
  | .saradnik, .one => (16000, 10000, 5000)
  | .saradnik, .two => (16000, 9000, 4000)
  | .saradnik, .three => (16000, 10000, 7000)
  | .visiSaradnik, .one => (38000, 30000, 18000)
  | .visiSaradnik, .two => (38000, 30000, 12000)
  | .visiSaradnik, .three => (38000, 30000, 20000)
  | .savjetnik, .one => (55000, 45000, 32000)
  | .savjetnik, .two => (55000, 45000, 26000)
  | .savjetnik, .three => (55000, 45000, 34000)

/-- Instruction čl. 6 with čl. 9: the doctorate for naučni saradnik, one period in the previous title for the others, and the
minima; for naučni savjetnik in groups one and two also the paper in a language of the constituent peoples. -/
def StateConditions (k : Candidate) : Prop :=
  (if k.title = .saradnik then k.doctorate = true else k.periodServed = true) ∧
  (minima k.title k.group).1 ≤ k.points ∧
  (minima k.title k.group).2.1 ≤ k.row1 ∧
  (minima k.title k.group).2.2 ≤ k.row2 ∧
  (k.title = .savjetnik → k.group ≠ .three → k.nationalPaper = true)

/-- Čl. 31 with čl. 29 st. 1 and 30 st. 1: only a person who meets the law's conditions **and** the criteria of the statute and
the rulebook may be elected. -/
def cantonElection : Norm Candidate Decision :=
  { source := cantonSource
    scope := fun _ => True
    deontic := .duty fun k d => d = .elect → LawConditions k ∧ k.criteriaMet = true }

/-- Instruction čl. 6 and 9, read as binding the electing body directly: only a candidate with the minima may be elected. -/
def stateMinimum : Norm Candidate Decision :=
  { source := stateSource
    scope := fun _ => True
    deontic := .duty fun k d => d = .elect → StateConditions k }

/-- The two sets of conditions add up: not electing a candidate who misses either honours both norms. -/
theorem no_collision (k : Candidate) : ¬ Collide cantonElection stateMinimum k := by
  rintro ⟨_, _, h⟩
  exact h .notElect ⟨(nomatch ·), (nomatch ·)⟩

/-- No genuine conflict in any situation: the rejection of BIH-1336. -/
theorem not_genuine : ¬ GenuineConflict cantonElection stateMinimum := by
  rintro ⟨k, hk, _⟩
  exact no_collision k hk

/-- The law read as a permission to elect whoever meets its conditions and the criteria. -/
def cantonPermission : Norm Candidate Decision :=
  { cantonElection with
    scope := fun k => LawConditions k ∧ k.criteriaMet = true
    deontic := .permission fun _ _ => True }

/-- Also as a permission the law collides with nothing where the criteria ask for the instruction's minima, as framework law
čl. 12 st. 2 and instruction čl. 11 require of the canton's rulebook. Criteria that ask for less would be a defect of the
rulebook that sets them, not of the law. -/
theorem no_collision_as_permission (k : Candidate) (h : k.criteriaMet = true → StateConditions k) :
    ¬ Collide cantonPermission stateMinimum k := by
  rintro ⟨hc, _, d, _, hn⟩
  exact hn fun _ => h hc.1.2

/-- The candidate's reading, not taken: čl. 31 alone allows the election, whatever the criteria of čl. 29 and 30. -/
def cantonAlone : Norm Candidate Decision :=
  { cantonElection with
    scope := LawConditions
    deontic := .permission fun _ _ => True }

/-- A doctor of science in the natural sciences with three single-author papers in a recognised 'naučni časopis' (R53, 1 point
each) and the dissertation (R71, 6 points): 9 points of 16, none in the two rows. -/
def witness : Candidate :=
  { title := .saradnik, group := .one, doctorate := true, averageMet := true, papers := 3, books := 0, success := false,
    periodServed := false, criteriaMet := false, points := 9000, row1 := 0, row2 := 0, nationalPaper := false }

/-- What the rejection rests on: only if the criteria of čl. 29 st. 1 and 30 st. 1 are left out do the norms collide (for a
candidate whose ability the electing body finds shown). -/
theorem collide_if_criteria_ignored (ha : ability.Holds witness) : Collide cantonAlone stateMinimum witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Nat.le_refl 3, ha⟩,
    Norm.applies_of_no_exceptions rfl trivial, .elect, trivial, ?_⟩
  intro h
  have hp : 16000 ≤ 9000 := (h rfl).2.1
  omega

end BihLaw.Findings.Bih1336
