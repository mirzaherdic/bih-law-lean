import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0871: the study programme sets the split of a subject's points, pre-exam obligations 30 to 70 (Kanton 10 Zakon o visokom obrazovanju čl. 138 st. 4) vs every subject carries 70 points during teaching and 30 on the final exam (čl. 138 st. 5)

Formalized in MH-3029.

Zakon o visokom obrazovanju (Narodne novine Hercegbosanske županije 9/09, no amendment found), čl. 138:
* st. 3: 'Uspješnost studenata prati se kontinuirano tijekom nastave i izražava u bodovima i postotcima.'
* st. 4: 'Studij skim programom utvrđuje se odnos bodova stečenih u predispitnim obvezama i na ispitu, s tim da
  predispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova.' ('Studij skim' is a slip of the gazette file's text layer.)
* st. 5: 'Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz aktivnost tijekom nastave ostvaruje 70, a na
  završnom ispitu 30 obrazovnih bodova koji se pretvaraju u % usvojenog znanja …'
* st. 7: '… na obvezni završni ispit izlazi student koji je tijekom nastave ostvario od 40.0 do 70.0 % .'

Modelling choices.
* Situation: a study programme sets the split of one of its subjects (čl. 130 st. 1 tač. h: the programme contains the
  'način provjere znanja za svaki predmet'). The one fact that matters is whether the institution is theological
  (čl. 163, an `Exception` of both norms).
* Conduct: the split, points for pre-exam obligations and for the exam.
* The 'aktivnost tijekom nastave' of st. 5 is the 'predispitne obveze' of st. 4, and its 'završni ispit' the 'ispit':
  both paragraphs divide one subject's points into those earned before the exam and on it (st. 3).
* St. 4 is a permission: the programme chooses within the bounds, both included. It is limited to splits of 100 points in
  all, as st. 5 requires, so the theorem does not rest on the total. As bounds alone, a duty, it is compatible with st. 5
  (`seventy_thirty_meets_both`), but then the programme would have nothing to set.
* St. 5 speaks of 'Svaki predmet', with no words that make it a model or a default. If it only described a model split it
  would govern no programme that sets its own, and nothing would collide (`Reading.modelOnly`, `no_collision_modelOnly`).
* Priority: one act and one version, the same conditions, no clause by which either paragraph gives way.
-/

namespace BihLaw.Findings.Bih0871

/-- A subject of a study programme that sets the subject's split of points. -/
structure Subject where
  /-- The institution is a theological faculty, school or academy, outside the law (čl. 163). -/
  theological : Bool
  deriving Repr

/-- The split of the subject's points. -/
structure Split where
  /-- Points for pre-exam obligations, the activity during teaching. -/
  preExam : Nat
  /-- Points for the (final) exam. -/
  exam : Nat
  deriving Repr

/-- How čl. 138 st. 5 is read. -/
inductive Reading where
  /-- As written: the split of every subject. -/
  | everySubject
  /-- A model, for subjects whose programme sets no split of its own. -/
  | modelOnly
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Hercegbosanske županije 9/09", article }

/-- Čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def theologicalException : Exception Subject :=
  { source := src "čl. 163", holds := fun s => s.theological = true }

/-- Čl. 138 st. 4: 'Studij skim programom utvrđuje se odnos bodova stečenih u predispitnim obvezama i na
ispitu, s tim da predispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova.'

Conditions encoded: none beyond the situation type. Exception: čl. 163. Allowed: any split of 100 points with 30 to 70 for
pre-exam obligations. -/
def programmeSets : Norm Subject Split :=
  { source := src "čl. 138 st. 4"
    enacted := 20091128
    scope := fun _ => True
    exceptions := [theologicalException]
    deontic := .permission fun _ c => 30 ≤ c.preExam ∧ c.preExam ≤ 70 ∧ c.preExam + c.exam = 100 }

/-- Čl. 138 st. 5: 'Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz aktivnost tijekom nastave
ostvaruje 70, a na završnom ispitu 30 obrazovnih bodova'.

Conditions encoded: none on `.everySubject`; on `.modelOnly` it governs no subject of the situation type. Exception:
čl. 163. Compliant: 70 and 30. -/
def fixedSplit (r : Reading) : Norm Subject Split :=
  { source := src "čl. 138 st. 5"
    enacted := 20091128
    scope := fun _ => r = .everySubject
    exceptions := [theologicalException]
    deontic := .duty fun _ c => c.preExam = 70 ∧ c.exam = 30 }

/-- Witness: a faculty council adopts a study programme with a subject; the institution is not theological. -/
def witness : Subject := { theological := false }

/-- 50 points for pre-exam obligations and 50 for the exam. -/
def fiftyFifty : Split := { preExam := 50, exam := 50 }

theorem programmeSets_applies : programmeSets.applies witness :=
  ⟨trivial, by simp [programmeSets, theologicalException, witness]⟩

theorem fixedSplit_applies : (fixedSplit .everySubject).applies witness :=
  ⟨rfl, by simp [fixedSplit, theologicalException, witness]⟩

/-- A programme gives a subject 50 points for pre-exam obligations and 50 for the final exam. St. 4 leaves the ratio to
the programme and 50 lies within 30 to 70; st. 5 gives every subject 70 and 30. One act, equal conditions, no clause on
priority: genuine. -/
theorem conflict : GenuineConflict programmeSets (fixedSplit .everySubject) :=
  ⟨witness, ⟨programmeSets_applies, fixedSplit_applies,
    ⟨fiftyFifty, ⟨by decide, by decide, by decide⟩, fun h => absurd (show (50 : Nat) = 70 from h.1) (by decide)⟩⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun _ => rfl, fun _ => trivial⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- 70 and 30 is within the bounds of st. 4 and is the split of st. 5: as two duties the paragraphs do not collide. -/
theorem seventy_thirty_meets_both :
    ∃ c : Split, (30 ≤ c.preExam ∧ c.preExam ≤ 70) ∧ c.preExam = 70 ∧ c.exam = 30 :=
  ⟨⟨70, 30⟩, by decide⟩

/-- Control: if st. 5 is only a model, nothing collides where the programme sets the split. -/
theorem no_collision_modelOnly (s : Subject) : ¬ Collide programmeSets (fixedSplit .modelOnly) s :=
  fun ⟨_, ⟨h, _⟩, _⟩ => Reading.noConfusion (show Reading.modelOnly = Reading.everySubject from h)

/-- Čl. 138 st. 7 works with the split of st. 5: with fewer than 40 pre-exam points, which st. 4 allows, no student reaches
the 40.0 % during teaching that opens the compulsory final exam (one point is 1.0 %, st. 6). -/
theorem exam_unreachable_below_forty (preExam earned : Nat) (h : preExam < 40) (he : earned ≤ preExam) : ¬ 40 ≤ earned := by
  omega

end BihLaw.Findings.Bih0871
