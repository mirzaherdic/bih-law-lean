import BihLaw.Defects

/-!
# BIH-0707: the senate of a public college must have students 'predstavnici sva tri studijska ciklusa' (ZDK Zakon o visokom obrazovanju čl. 55 st. 3), where a college is accredited for the first cycle only (čl. 14 st. 4)

Formalized in MH-749.

Zakon o visokom obrazovanju (Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26,
19/26).

**The duty.** Čl. 55 st. 3: 'Najmanje 15% članova senata su studenti, predstavnici sva tri studijska ciklusa, koje bira
studentski predstavnički organ.' Čl. 49 st. 2: 'Organi visoke škole su: a) upravni odbor, b) senat i c) direktor.' Čl. 55
st. 1: the senate consists of representatives of the academic staff 'kao i predstavnici studenata', so of both.

**What the law makes possible.**
* The members are the institution's own students: čl. 110 st. 1 'Studentske predstavnike u organe visokoškolske ustanove
  bira i razrješava predstavnički organ', and čl. 109 st. 3 'Studentski predstavnički organ visoke škole čine predstavnici
  studenata iz svih studijskih programa i svih studijskih godina', while čl. 109 st. 2 speaks of 'sva tri studijska ciklusa'
  for a university only.
* An institution has students of a cycle only where it is accredited for it: čl. 2 st. 1 tač. o defines study as attending a
  programme 'prvog, drugog ili trećeg ciklusa na licenciranoj i akreditovanoj visokoškolskoj ustanovi'; čl. 34 st. 1: an
  accredited and licensed institution alone may award the titles 'navedene u rješenju o akreditaciji'.
* Čl. 14 st. 4: 'Visoka škola je visokoškolska ustanova koja je akreditovana za davanje diploma i stepena prvog ciklusa'.
  Čl. 14 st. 2: a university 'nudi akademske stepene sva tri ciklusa'.

**'Only' the first cycle.** Čl. 14 st. 4 does not print the word. It is the definition of one of two kinds of institution
(st. 1), told apart by the cycles; the framework law it repeats says the term 'ograničen je na visokoškolsku ustanovu koja je
akreditirana za davanje diploma i stepena prvog ciklusa' (Okvirni zakon o visokom obrazovanju u BiH, Službeni glasnik BiH
59/07, 59/09, čl. 10 st. 3). No provision gives a college another cycle. Čl. 133 st. 1 ('Nastavne planove i nastavne
programe svih ciklusa donosi senat univerziteta, … odnosno senat visoke škole') and čl. 56 st. 2 tač. e say which organ adopts
curricula, for both kinds of institution together, not which cycles a college runs.

**The reading** (`Reading`).
* `.literal`, on which the theorem rests: each of the three cycles is represented, by a student of that cycle.
* `.ownCycles`: of the cycles the institution has, as framework čl. 16 st. 4 can be read ('predstavnici studenata iz svakog
  ciklusa'). `ownCycles_meetable` proves the duty can then always be met. It is probably what was meant; the words do not say
  it.

Modelling choices.
* Situation: an institution in the canton constituting its senate: its kind, public or private, theological or not. A
  'visoka škola' here is an institution of its own (čl. 14, 17), not a university's organisational unit (čl. 64 st. 1), whose
  organs are others (čl. 69 st. 1).
* Conduct: the senate's size and, for each student member, the cycle the student attends.
* Exceptions: čl. 50 (a private institution's organs are regulated by its statute) and čl. 154 st. 1 (theological).
-/

namespace BihLaw.Findings.Bih0707

open BihLaw

/-- The two kinds of institution (čl. 14 st. 1). -/
inductive Kind where
  | university
  | college
  deriving Repr, DecidableEq

/-- The three cycles of study (čl. 118 st. 1). -/
inductive Cycle where
  | first
  | second
  | third
  deriving Repr, DecidableEq

/-- The cycles an institution is accredited for, and so has students of: čl. 14 st. 2 (university: all three), čl. 14 st. 4
(college: the first). -/
def Kind.cycles : Kind → List Cycle
  | .university => [.first, .second, .third]
  | .college => [.first]

/-- An institution in Zeničko-dobojski kanton constituting its senate. -/
structure Institution where
  kind : Kind
  /-- Public; otherwise private (čl. 18 st. 3). -/
  isPublic : Bool
  /-- A theological institution, outside the law. -/
  theological : Bool
  deriving Repr

/-- A composition of the senate. -/
structure Senate where
  /-- All members. -/
  total : Nat
  /-- The student members, each by the cycle the student attends. -/
  students : List Cycle
  deriving Repr

/-- Which cycles must be represented. -/
inductive Reading where
  /-- all three, as written -/
  | literal
  /-- those the institution has -/
  | ownCycles
  deriving Repr, DecidableEq

/-- The cycles that must have a representative. -/
def Reading.required : Reading → Kind → List Cycle
  | .literal, _ => [.first, .second, .third]
  | .ownCycles, k => k.cycles

/-- The composition is one the law makes possible: every student member attends a cycle the institution has (čl. 2 st. 1
tač. o, 14, 34, 109, 110), and academic staff sit beside the students (čl. 55 st. 1). -/
def Senate.Possible (x : Senate) (k : Kind) : Prop :=
  (∀ c ∈ x.students, c ∈ k.cycles) ∧ x.students.length < x.total

/-- At least 15 % of the members are students. -/
def Senate.Share (x : Senate) : Prop := 15 * x.total ≤ 100 * x.students.length

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article := article }

/-- Čl. 50: 'Nadležnost, broj, sastav, … organa privatne visokoškolske ustanove, uređuje se statutom'. -/
def privateInstitution : Exception Institution :=
  { source := zdkSource "čl. 50", holds := fun s => s.isPublic = false }

/-- Čl. 154 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalInstitution : Exception Institution :=
  { source := zdkSource "čl. 154 st. 1", holds := fun s => s.theological = true }

/-- Čl. 55 st. 3: 'Najmanje 15% članova senata su studenti, predstavnici sva tri studijska ciklusa, koje bira studentski
predstavnički organ.' Conditions encoded: none beyond an institution with a senate (every university and college, čl. 49 st.
1–2: the situation type). Exceptions: čl. 50, čl. 154 st. 1. Complying: a possible composition with the 15 % share in which
every required cycle has a student. -/
def studentShare (r : Reading) : Norm Institution Senate :=
  { source := zdkSource "čl. 55 st. 3"
    scope := fun _ => True
    exceptions := [privateInstitution, theologicalInstitution]
    deontic := .duty fun s x => x.Possible s.kind ∧ x.Share ∧ ∀ c ∈ r.required s.kind, c ∈ x.students }

/-- Witness: a public college founded by the canton constitutes its senate (a hypothetical case; čl. 18 st. 4 and čl. 58 st. 1
provide for such colleges). -/
def witness : Institution := { kind := .college, isPublic := true, theological := false }

theorem witness_governed (r : Reading) : (studentShare r).applies witness :=
  ⟨trivial, by simp [studentShare, privateInstitution, theologicalInstitution, witness]⟩

/-- No senate of a college has a student of the third cycle: its students attend the first. -/
theorem no_third_cycle_student {x : Senate} (h : x.Possible .college) : Cycle.third ∉ x.students :=
  fun hm => absurd (h.1 _ hm) (by decide)

/-- The duty governs the public college and asks for a student of the third cycle in its senate; a college is accredited for
the first cycle, and its senate's student members are its own students, so no composition complies. -/
theorem defect : ImpossibleDuty (studentShare .literal) := by
  refine (impossibleDuty_iff (n := studentShare .literal) rfl).2 ⟨witness, witness_governed _, ?_⟩
  intro x ⟨hp, _, hr⟩
  exact no_third_cycle_student hp (hr .third (by decide))

/-- Control: at a university the words can be met, by three students, one of each cycle, among twenty members. -/
theorem university_meetable (r : Reading) (s : Institution) (h : s.kind = .university) :
    ∃ x : Senate, x.Possible s.kind ∧ x.Share ∧ ∀ c ∈ r.required s.kind, c ∈ x.students := by
  refine ⟨⟨20, [.first, .second, .third]⟩, ?_⟩
  rw [h]
  refine ⟨⟨fun _ hc => hc, by decide⟩, by unfold Senate.Share; decide, ?_⟩
  cases r <;> exact fun _ hc => hc

/-- Read as asking only for the cycles the institution has, the duty can be met by every institution it governs. -/
theorem ownCycles_meetable : ¬ ImpossibleDuty (studentShare .ownCycles) := by
  refine not_impossibleDuty_of_meetable (n := studentShare .ownCycles) rfl ?_
  intro s _
  cases h : s.kind with
  | university => rw [← h]; exact university_meetable .ownCycles s h
  | college =>
    exact ⟨⟨6, [.first]⟩, ⟨fun _ hc => hc, by decide⟩, by unfold Senate.Share; decide, fun _ hc => hc⟩

end BihLaw.Findings.Bih0707
