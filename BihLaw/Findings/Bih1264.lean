import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1264 (rejected): the conditions of election to a scientific title in the Tuzlanski kanton research law (čl. 70–72) and the points of the state instruction (čl. 6 and 9) are cumulative

Formalized in MH-969.

Zakon o naučnoistraživačkom radu (Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25):
* čl. 70: 'U zvanje naučni saradnik može biti izabrano lice koje ima: a) naučni stepen doktora nauka iz oblasti za koju se
  bira i b) da ima objavljena najmanje tri naučna rada …'; čl. 71 and 72 likewise for the higher titles;
* čl. 75: 'Naučno i istraživačko zvanje može se steći, u skladu sa ovim zakonom i mjerilima za sticanje naučnih i
  istraživačkih zvanja, u: …';
* čl. 76 st. 1: 'Svako lice koje ispunjava uslove propisane ovim zakonom može … da pokrene postupak za izbor …';
* čl. 107 st. 1 tač. b fines an organisation that elects staff 'koje ne ispunjava uslove za izbor propisan ovim zakonom i
  provedbenim propisom'.

Uputstvo o metodološkom okviru i principima za izradu pravilnika o minimalnim uvjetima za izbor u naučna zvanja (Službeni
glasnik BiH 47/12): čl. 6 'Minimalni uslovi za sticanje naučnih zvanja su: a) Za naučnog saradnika može biti biran
kandidat koji: … 2) ima minimum kvantitativih uslova predviđenih članom 9. …'; čl. 11: 'Na osnovu ovog Uputstva nadležna
ministarstva u Bosni i Hercegovini donijet će ili uskladiti postojeće pravilnike …'.

Modelling choices.
* Situation: a candidate for one of the three scientific titles. Conduct: the scientific council elects or does not.
* **What čl. 70–72 say.** 'Može biti izabrano lice koje ima …' states who is eligible. Čl. 75 adds the criteria
  ('mjerilima') to the law's own conditions, and čl. 107 fines an election that meets the law but not the implementing rule.
  So the law does not let a council elect on čl. 70–72 alone: both norms limit whom it may elect, and neither obliges it to
  elect. What čl. 76 st. 1 gives a person who meets the law's conditions is the start of the procedure.
* The instruction is given its widest reach here, as if it bound the council directly. Its addressees are the ministries that
  make the rulebooks (čl. 1, 11; framework law 43/09 čl. 12 st. 2). If it reaches only them, there is still less to collide.
* Points are counted in thousandths, after the share by number of authors (čl. 9 st. 2, 3) and the cap at the end of čl. 9
  st. 1 tač. c, so that every value of čl. 7 is whole.
-/

namespace BihLaw.Findings.Bih1264

/-- The scientific titles (research law čl. 70–72; instruction čl. 2). -/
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
  /-- 'naučni stepen doktora nauka' in the field. -/
  doctorate : Bool
  /-- Reviewed papers in the field, for the higher titles those since the previous title. -/
  papers : Nat
  /-- Books or monographs since the previous title. -/
  books : Nat
  /-- A patent, original method, new variety or similar protected property since the previous title. -/
  patent : Bool
  /-- 'uspješno ostvarenu međunarodnu saradnju' (čl. 72 tač. d). -/
  cooperation : Bool
  /-- At least one election period in the previous title. -/
  periodServed : Bool
  /-- The candidate meets the canton's criteria ('mjerila', čl. 75). -/
  criteriaMet : Bool
  /-- Total points, in thousandths (instruction čl. 7 and 9). -/
  points : Nat
  /-- Points from the categories of row 1 of the table for the title and group. -/
  row1 : Nat
  /-- Points from the categories of row 2. -/
  row2 : Nat
  /-- One paper of the listed national categories in a language of the constituent peoples (čl. 9 st. 1 tač. a, b). -/
  nationalPaper : Bool
  deriving Repr

inductive Decision where
  | elect
  | notElect
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o naučnoistraživačkom radu",
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25",
    article := "čl. 70, 71, 72, 75" }

def stateSource : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o metodološkom okviru i principima za izradu pravilnika o minimalnim uvjetima za izbor u naučna zvanja",
    gazette := "Službeni glasnik BiH 47/12",
    article := "čl. 6, 9 st. 1" }

/-- The law's own conditions: čl. 70 (doctorate, three papers), čl. 71 (doctorate, a book or patent, five papers, one
period), čl. 72 (doctorate, two books or a patent, eight papers, international cooperation, one period). -/
def LawConditions (k : Candidate) : Prop :=
  k.doctorate = true ∧
  match k.title with
  | .saradnik => 3 ≤ k.papers
  | .visiSaradnik => (1 ≤ k.books ∨ k.patent = true) ∧ 5 ≤ k.papers ∧ k.periodServed = true
  | .savjetnik => (2 ≤ k.books ∨ k.patent = true) ∧ 8 ≤ k.papers ∧ k.cooperation = true ∧ k.periodServed = true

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

/-- Čl. 70–72 with čl. 75: a council may elect only a person who meets the law's conditions **and** the criteria. -/
def cantonElection : Norm Candidate Decision :=
  { source := cantonSource
    scope := fun _ => True
    deontic := .duty fun k d => d = .elect → LawConditions k ∧ k.criteriaMet = true }

/-- Instruction čl. 6 and 9, read as binding the council directly: only a candidate with the minima may be elected. -/
def stateMinimum : Norm Candidate Decision :=
  { source := stateSource
    scope := fun _ => True
    deontic := .duty fun k d => d = .elect → StateConditions k }

/-- The two sets of conditions add up: not electing a candidate who misses either honours both norms. -/
theorem no_collision (k : Candidate) : ¬ Collide cantonElection stateMinimum k := by
  rintro ⟨_, _, h⟩
  exact h .notElect ⟨(nomatch ·), (nomatch ·)⟩

/-- No genuine conflict in any situation. -/
theorem not_genuine : ¬ GenuineConflict cantonElection stateMinimum := by
  rintro ⟨k, hk, _⟩
  exact no_collision k hk

/-- Čl. 70–72 with čl. 75 read as a permission to elect whoever meets the law's conditions and the criteria. -/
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

/-- The candidate's reading: čl. 70–72 alone allow the election, whatever the criteria of čl. 75. -/
def cantonAlone : Norm Candidate Decision :=
  { cantonElection with
    scope := LawConditions
    deontic := .permission fun _ _ => True }

/-- A doctor of science in the natural sciences with three single-author papers in a 'naučni časopis' (R53, 1 point each)
and the dissertation (R71, 6 points): 9 points of 16, none in the two rows. -/
def witness : Candidate :=
  { title := .saradnik, group := .one, doctorate := true, papers := 3, books := 0, patent := false,
    cooperation := false, periodServed := false, criteriaMet := false,
    points := 9000, row1 := 0, row2 := 0, nationalPaper := false }

/-- What the rejection rests on: only if čl. 75 is left out do the norms collide. -/
theorem collide_if_criteria_ignored : Collide cantonAlone stateMinimum witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 3⟩,
    Norm.applies_of_no_exceptions rfl trivial, .elect, trivial, ?_⟩
  intro h
  have hp : 16000 ≤ 9000 := (h rfl).2.1
  omega

end BihLaw.Findings.Bih1264
