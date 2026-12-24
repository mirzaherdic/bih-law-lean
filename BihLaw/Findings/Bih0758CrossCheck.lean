import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0758, cross-check (MH-1129)

Second formalization, written without reading `BihLaw.Findings.Bih0758` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1129 and the text in
`corpus/canton-srednjobosanski/zakon-o-visokom-obrazovanju/` (Službene novine Srednjobosanskog kantona 4/13).

**The texts.**

* Čl. 132 st. 1: "Uspješnost studenta prati se kontinuirano tokom nastave i izražava u bodovima i postocima."
* Čl. 132 st. 2: "Studijskim programom utvrđuje se odnos bodova stečenih u predispitnim obavezama i na ispitu, s tim da
  predispitne obaveze ne mogu iznositi manje od 30 ni više od 70 obrazovnih bodova."
* Čl. 132 st. 3: "Svaki predmet ukupno nosi 100 obrazovnih bodova: student aktivnostima tokom nastave ostvaruje 70 a na
  završnom ispitu 30 obrazovnih bodova, …"
* Čl. 124 st. 3 tač. h: the study programme contains "način provjere znanja za svaki predmet". Čl. 158 takes theological
  institutions out of the whole law.

**Readings.**

* 'Predispitne obaveze' (st. 2) and 'aktivnosti tokom nastave' (st. 3) are the same part of the mark, and 'ispit' and
  'završni ispit' the other: st. 1 and čl. 126 st. 1 know only following the student during teaching and the exam, and
  both paragraphs count 'obrazovni bodovi' of one subject.
* St. 2 gives the study programme a choice: it *sets* the ratio, between two bounds. Any split of the 100 points with
  30 to 70 before the exam is allowed. St. 3 fixes the split for "svaki predmet". The figures are the most a student can
  earn in each part (they add up to the 100 the subject carries), not what each student must reach.
* Read as a bare limit (a duty to stay within 30–70), st. 2 could be met with st. 3's 70/30 (`bounds_alone_compatible`):
  the collision is with the choice, not with the bounds. But then "utvrđuje se" by the study programme would
  have nothing to set, and the lower bound of 30 no use.
* Neither paragraph says 'izuzetno', 'ako studijskim programom nije drugačije određeno' or the like, and both cover
  every subject of a study programme: no *specialis*, no *posterior* (one act), no express clause.

**The witness.** A study programme gives a subject 50 points for pre-exam obligations and 50 for the exam.
-/

namespace BihLaw.Findings.Bih0758CrossCheck

open BihLaw

/-- A subject whose points are to be split. -/
structure Situation where
  /-- a subject of a study programme ("Svaki predmet"; čl. 124 st. 3 tač. h "za svaki predmet") -/
  subjectOfProgramme : Bool
  /-- at a theological institution, outside the law (čl. 158) -/
  theological : Bool
  deriving DecidableEq, Repr

/-- The split the study programme sets, in 'obrazovni bodovi'. -/
structure Split where
  /-- 'predispitne obaveze' / 'aktivnosti tokom nastave' -/
  beforeExam : Nat
  /-- 'ispit' / 'završni ispit' -/
  finalExam : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Srednjobosanskog kantona 4/13", article }

/-- The conditions of both paragraphs. -/
def Governed (s : Situation) : Prop := s.subjectOfProgramme = true ∧ s.theological = false

/-- The splits st. 2 leaves to the study programme, of the 100 points a subject carries. -/
def WithinBounds (c : Split) : Prop :=
  c.beforeExam + c.finalExam = 100 ∧ 30 ≤ c.beforeExam ∧ c.beforeExam ≤ 70

/-- Čl. 132 st. 2: "Studijskim programom utvrđuje se odnos bodova …, s tim da predispitne obaveze ne mogu iznositi manje
od 30 ni više od 70 obrazovnih bodova." -/
def programmeSetsSplit : Norm Situation Split where
  source := src "čl. 132 st. 2"
  scope := Governed
  deontic := .permission fun _ c => WithinBounds c

/-- Čl. 132 st. 3: "Svaki predmet ukupno nosi 100 obrazovnih bodova: student aktivnostima tokom nastave ostvaruje 70 a na
završnom ispitu 30 obrazovnih bodova". -/
def fixedSplit : Norm Situation Split where
  source := src "čl. 132 st. 3"
  scope := Governed
  deontic := .duty fun _ c => c.beforeExam = 70 ∧ c.finalExam = 30

def witness : Situation := { subjectOfProgramme := true, theological := false }

/-- A study programme may set 50 points before the exam and 50 on it under st. 2; st. 3 gives every subject 70 and 30.
One act, the same conditions, no clause on priority: neither paragraph is settled over the other. -/
theorem conflict : GenuineConflict programmeSetsSplit fixedSplit := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · exact ⟨⟨50, 50⟩, by simp [WithinBounds], by simp⟩

/-- Of all the splits st. 2 allows, st. 3 leaves one: 70 and 30. -/
theorem only_one_split_left (c : Split) (h : WithinBounds c) :
    (c.beforeExam = 70 ∧ c.finalExam = 30) ↔ c.beforeExam = 70 := by
  obtain ⟨h, _, _⟩ := h
  omega

/-- Control: the bounds of st. 2 alone, without the choice it gives, can be kept together with st. 3. -/
theorem bounds_alone_compatible : WithinBounds ⟨70, 30⟩ := by simp [WithinBounds]

end BihLaw.Findings.Bih0758CrossCheck
