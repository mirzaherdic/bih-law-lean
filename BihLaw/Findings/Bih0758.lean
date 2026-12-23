import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0758: the study programme sets the split of a subject's points, pre-exam obligations 30 to 70 (Srednjobosanski kanton Zakon o visokom obrazovanju čl. 132 st. 2) vs every subject carries 70 points during teaching and 30 on the final exam (čl. 132 st. 3)

Formalized in MH-774.

Zakon o visokom obrazovanju (Službene novine Srednjobosanskog kantona 4/13), čl. 132:
* st. 1: 'Uspješnost studenta prati se kontinuirano tokom nastave i izražava u bodovima i postocima.'
* st. 2: 'Studijskim programom utvrđuje se odnos bodova stečenih u predispitnim obavezama i na ispitu, s tim da predispitne
  obaveze ne mogu iznositi manje od 30 ni više od 70 obrazovnih bodova.'
* st. 3: 'Svaki predmet ukupno nosi 100 obrazovnih bodova: student aktivnostima tokom nastave ostvaruje 70 a na završnom
  ispitu 30 obrazovnih bodova, koji se pretvaraju u postotak …'

Modelling choices.
* Situation: the senate adopts a study programme with a subject in it (čl. 124 st. 3 tač. h, čl. 135 st. 1); the only fact
  that matters is whether the institution is theological (čl. 158, an `Exception` of both norms).
* Conduct: the split the programme gives the subject: points for pre-exam obligations and for the exam.
* The 'aktivnosti tokom nastave' of st. 3 are the 'predispitne obaveze' of st. 2, and its 'završni ispit' is the 'ispit' of
  st. 2: both paragraphs divide one subject's points into what is earned before the exam and on it.
* St. 2 is a permission: the programme chooses the ratio, within the bounds (30 and 70 included). Read as bounds alone, a
  duty, it collides with nothing (`seventy_thirty_meets_both`), but then the programme would have nothing to set. The
  permission is limited to splits of 100 points in all, as st. 3 (and st. 4: one point is 1%) requires, so the theorem does
  not rest on the total.
* St. 3 speaks of 'Svaki predmet'. It cannot be saved as a pair of ceilings: with a total of 100, at most 70 and at most 30
  give exactly 70 and 30 (`ceilings_fix_the_split`). It could be saved only as a default for programmes that set no split,
  of which it says nothing; `Reading.defaultOnly` and `no_collision_defaultOnly` show what that would give.
* Priority: one act and one version, the same conditions, and no clause by which either paragraph gives way.
-/

namespace BihLaw.Findings.Bih0758

/-- A subject of a study programme that a higher education institution in the canton adopts and whose split it sets. -/
structure Subject where
  /-- The institution is a theological faculty, school or academy, outside the law (čl. 158). -/
  theological : Bool
  deriving Repr

/-- The split of the subject's points. -/
structure Split where
  /-- Points for pre-exam obligations, the activities during teaching. -/
  preExam : Nat
  /-- Points for the (final) exam. -/
  exam : Nat
  deriving Repr

/-- How čl. 132 st. 3 is read. -/
inductive Reading where
  /-- As written: the split of every subject. -/
  | everySubject
  /-- A default, for subjects whose programme sets no split. -/
  | defaultOnly
  deriving Repr, DecidableEq

def sbkSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 4/13",
    article := article }

/-- Čl. 158: 'Odredbe ovoga zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalException : Exception Subject :=
  { source := sbkSource "čl. 158", holds := fun s => s.theological = true }

/-- Čl. 132 st. 2: 'Studijskim programom utvrđuje se odnos bodova stečenih u predispitnim obavezama i na ispitu, s tim da
predispitne obaveze ne mogu iznositi manje od 30 ni više od 70 obrazovnih bodova.' No condition beyond the situation type.
Exception: čl. 158. Allowed: any split of 100 points with 30 to 70 for pre-exam obligations. -/
def programmeSets : Norm Subject Split :=
  { source := sbkSource "čl. 132 st. 2"
    scope := fun _ => True
    exceptions := [theologicalException]
    deontic := .permission fun _ c => 30 ≤ c.preExam ∧ c.preExam ≤ 70 ∧ c.preExam + c.exam = 100 }

/-- Čl. 132 st. 3: 'Svaki predmet ukupno nosi 100 obrazovnih bodova: student aktivnostima tokom nastave ostvaruje 70 a na
završnom ispitu 30 obrazovnih bodova'. No condition on the `.everySubject` reading; on `.defaultOnly` it governs no subject
whose programme sets the split, which is every subject of the situation type. Exception: čl. 158. -/
def fixedSplit (r : Reading) : Norm Subject Split :=
  { source := sbkSource "čl. 132 st. 3"
    scope := fun _ => r = .everySubject
    exceptions := [theologicalException]
    deontic := .duty fun _ c => c.preExam = 70 ∧ c.exam = 30 }

/-- Witness: the senate of a university in the canton adopts a programme with a subject. -/
def witness : Subject := { theological := false }

/-- The programme gives the subject 40 points for pre-exam obligations and 60 for the exam. -/
def fortySixty : Split := { preExam := 40, exam := 60 }

theorem programmeSets_applies : programmeSets.applies witness :=
  ⟨trivial, by simp [programmeSets, theologicalException, witness]⟩

theorem fixedSplit_applies : (fixedSplit .everySubject).applies witness :=
  ⟨rfl, by simp [fixedSplit, theologicalException, witness]⟩

/-- A programme gives a subject 40 points for pre-exam obligations and 60 for the exam: st. 2 leaves the ratio to the
programme and 40 lies within 30 to 70; st. 3 gives every subject 70 and 30. One act, equal conditions, no clause on
priority: genuine. -/
theorem conflict : GenuineConflict programmeSets (fixedSplit .everySubject) :=
  ⟨witness, ⟨programmeSets_applies, fixedSplit_applies,
    ⟨fortySixty, ⟨by decide, by decide, by decide⟩, fun h => absurd (show (40 : Nat) = 70 from h.1) (by decide)⟩⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun _ => rfl, fun _ => trivial⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 3 read as two ceilings is no wider: with 100 points in all they leave only 70 and 30. -/
theorem ceilings_fix_the_split (c : Split) (h₁ : c.preExam ≤ 70) (h₂ : c.exam ≤ 30)
    (h : c.preExam + c.exam = 100) : c.preExam = 70 ∧ c.exam = 30 := by
  omega

/-- 70 and 30 is within the bounds of st. 2 and is the split of st. 3: as two duties the paragraphs do not collide. -/
theorem seventy_thirty_meets_both :
    ∃ c : Split, (30 ≤ c.preExam ∧ c.preExam ≤ 70) ∧ c.preExam = 70 ∧ c.exam = 30 :=
  ⟨⟨70, 30⟩, by decide⟩

/-- On the reading of st. 3 as a default nothing collides where the programme sets the split. -/
theorem no_collision_defaultOnly (s : Subject) : ¬ Collide programmeSets (fixedSplit .defaultOnly) s :=
  fun ⟨_, ⟨h, _⟩, _⟩ => Reading.noConfusion (show Reading.defaultOnly = Reading.everySubject from h)

end BihLaw.Findings.Bih0758
