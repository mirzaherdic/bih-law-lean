import BihLaw.Defeasible

/-!
# BIH-2753 (rejected): a trainee lawyer who may sit the bar exam and has not yet passed it: deleted when the traineeship runs out (FBiH Zakon o advokaturi čl. 79 tač. l with čl. 76 st. 3) vs two years to pass (čl. 86 st. 2 and 3)

Formalized in MH-1978 from the Parliament's text of the law as adopted (1/25; the gazette page was not read).

* Čl. 79 tač. l: trainees are deleted 'polaganjem pravosudnog ispita ili protekom vremena pripravničkog staža u skladu sa članom 76. st. (3) i (5) ovog zakona.'
* Čl. 76 st. 3: 'Pripravnički staž traje do sticanja uvjeta za polaganje pravosudnog ispita, a najduže četiri godine …' St. 5: 'Izuzetno, … može produžiti vrijeme trajanja statusa advokatskog pripravnika za još jednu godinu.'
* Čl. 86 st. 2: 'Advokatskom pripravniku prestaje status pripravnika ako ne položi pravosudni ispit ni poslije dvije godine od sticanja prava na polaganje ili iz člana 76. stav (5).' St. 3: after that period 'Advokatska komora donosi rješenje o
  brisanju'.

**The reading taken** (`not_genuine`): čl. 86 st. 2 is the rule for the time after the conditions for the exam are met and is an exception from čl. 79 tač. l. An inference: no clause says it. For it: the traineeship ends on the very day the right to sit the exam is
acquired (čl. 76 st. 3), so without the exception every trainee who has no extension would be deleted two years before the period of čl. 86 st. 2 ends, and its rule on them would never apply (`two_years_idle_without_exception`). With it, čl. 79 tač. l
keeps its cases: the exam passed, and four years run out without the conditions being met (`deletion_keeps_cases`).

**The other readings:**
* The two years are only the last possible end and give no right to stay: nothing collides either (`no_collision_if_last_end`).
* For a trainee without an extension (čl. 76 st. 5), both rules read for such trainees alone: čl. 86 st. 2 is the narrower rule and prevails (`settled_without_extension`).
* Side by side, with the extended trainees of čl. 86 counted in, the conditions cross and the conflict would be genuine (`conflict_side_by_side`). Not taken, since čl. 86 st. 2 would be left without effect for the unextended trainee.

Taken as facts: when the conditions for the bar exam are met (a law outside this one). Other grounds of čl. 79 (the contract ended, own request and others) are not touched by čl. 86 and not modelled.
-/

namespace BihLaw.Findings.Bih2753

open BihLaw

/-- The extension of čl. 76 st. 5. -/
inductive Extension where
  | none
  | running
  | expired
  deriving DecidableEq, Repr

/-- A trainee in the register, with no other ground for deletion. -/
structure Trainee where
  examPassed : Bool
  /-- the conditions for the bar exam are met -/
  mayTakeExam : Bool
  /-- four years of traineeship have passed -/
  fourYears : Bool
  extension : Extension
  /-- full months since the right to take the exam was acquired, or under čl. 76 st. 5 -/
  months : Nat
  deriving DecidableEq, Repr

/-- Čl. 76 st. 3 and 5: the time of the traineeship has run out. -/
def RunOut (s : Trainee) : Prop :=
  s.extension = .expired ∨ (s.extension = .none ∧ (s.mayTakeExam = true ∨ s.fourYears = true))

/-- The persons of čl. 86 st. 2, before the two years have passed. -/
def Waiting (s : Trainee) : Prop :=
  s.examPassed = false ∧ (s.mayTakeExam = true ∨ s.extension ≠ .none) ∧ s.months < 24

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- Čl. 79 tač. l (quoted above), its words alone. The conduct is whether the trainee is deleted now. -/
def deletion : Norm Trainee Bool :=
  { source := src "čl. 79 tač. l"
    scope := fun s => s.examPassed = true ∨ RunOut s
    deontic := .duty fun _ deleted => deleted = true }

/-- Čl. 86 st. 2 and 3 a contrario: not for want of the exam before the two years have passed. -/
def stays : Norm Trainee Bool :=
  { source := src "čl. 86 st. 2"
    scope := Waiting
    deontic := .duty fun _ deleted => deleted = false }

/-- Čl. 86 st. 2 as an exception from čl. 79 tač. l. -/
def twoYears : Exception Trainee :=
  { source := src "čl. 86 st. 2", holds := Waiting }

/-- Čl. 79 tač. l read with čl. 86 st. 2. -/
def deletionRead : Norm Trainee Bool := { deletion with exceptions := [twoYears] }

/-- The rejection: where čl. 86 st. 2 gives time, čl. 79 tač. l does not yet order the deletion. -/
theorem not_genuine : ¬ GenuineConflict deletionRead stays :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨twoYears, List.Mem.head _, h.1.2.1.1⟩) h

/-- Four years have run out and the conditions for the exam are not met. -/
def neverQualified : Trainee :=
  { examPassed := false, mayTakeExam := false, fourYears := true, extension := .none, months := 0 }

/-- The exception leaves čl. 79 tač. l its own cases. -/
theorem deletion_keeps_cases : deletionRead.applies neverQualified := by
  refine ⟨.inr (.inr ⟨rfl, .inr rfl⟩), fun e he h => ?_⟩
  cases he with
  | head => exact h.2.1.elim (fun h => Bool.noConfusion h) (fun h => h rfl)
  | tail _ h' => cases h'

/-- Without the exception, every trainee who may take the exam and has no extension is to be deleted at once, whatever the months: none is left for the two years of čl. 86 st. 2. -/
theorem two_years_idle_without_exception (s : Trainee) (hr : s.mayTakeExam = true) (he : s.extension = .none) :
    deletion.applies s :=
  Norm.applies_of_no_exceptions rfl (.inr (.inr ⟨he, .inl hr⟩))

/-! ## The other readings -/

/-- Čl. 86 st. 2 and 3 as the last possible end: once the two years have passed, the trainee is deleted. -/
def lastEnd : Norm Trainee Bool :=
  { source := src "čl. 86 st. 2"
    scope := fun s => s.examPassed = false ∧ (s.mayTakeExam = true ∨ s.extension ≠ .none) ∧ 24 ≤ s.months
    deontic := .duty fun _ deleted => deleted = true }

/-- Control: as a last end čl. 86 orders the same as čl. 79, and nothing collides. -/
theorem no_collision_if_last_end (s : Trainee) : ¬ Collide deletion lastEnd s :=
  fun ⟨_, _, h⟩ => h true ⟨rfl, rfl⟩

/-- The right to take the exam was acquired three months ago; not yet passed, no extension. -/
def witness : Trainee :=
  { examPassed := false, mayTakeExam := true, fourYears := false, extension := .none, months := 3 }

/-- A norm read for trainees without an extension alone. -/
def unextended (n : Norm Trainee Bool) : Norm Trainee Bool :=
  { n with scope := fun s => n.scope s ∧ s.extension = .none }

/-- Control: for trainees without an extension (both rules restricted alike) čl. 86 st. 2 is strictly narrower and prevails. -/
theorem settled_without_extension :
    Collide (unextended stays) (unextended deletion) witness ∧ Settled (unextended stays) (unextended deletion) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, .inl rfl, by decide⟩, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨.inr (.inr ⟨rfl, .inl rfl⟩), rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    settled_specialis_within_act rfl rfl rfl
      ⟨fun _ ⟨⟨_, h, _⟩, he⟩ => ⟨.inr (.inr ⟨he, .inl (h.resolve_right (fun n => n he))⟩), he⟩,
        { witness with examPassed := true }, ⟨.inl rfl, rfl⟩, fun h => Bool.noConfusion h.1.1⟩
      (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control, the reading not taken: the two articles side by side, neither limiting the other. Three months after the right was acquired čl. 79 orders the deletion and čl. 86 forbids it; the conditions cross (exam passed; extension running). -/
theorem conflict_side_by_side : GenuineConflict deletion stays :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (.inr (.inr ⟨rfl, .inl rfl⟩)),
      Norm.applies_of_no_exceptions rfl ⟨rfl, .inl rfl, by decide⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with examPassed := true }) (.inl rfl) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with extension := .running }) ⟨rfl, .inl rfl, by decide⟩
        (fun h => h.elim (fun h => Bool.noConfusion h)
          (fun h => h.elim (fun h => Extension.noConfusion h) (fun h => Extension.noConfusion h.1))))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2753
