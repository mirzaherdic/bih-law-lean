import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0565, cross-check (MH-607)

Second formalization, written without reading `BihLaw.Findings.Bih0565` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-607 and the text in
`corpus/canton-posavski/zakon-o-visokom-obrazovanju/` (1/10 with 4/11 applied by the project; 4/11 does not touch
čl. 132, see `meta.json`).

**The texts** (Zakon o visokom obrazovanju, Narodne novine Županije Posavske 1/10, 4/11), čl. 132:

* st. 2: "Studijskim programom ispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova."
* st. 7: "Studijskim programom utvrđuje se odnos bodova stečenih u pred ispitnim obvezama i na ispitu, s tim da predi
  ispitne obveze ne mogu iznosit manje od 30 ni više od 70 bodova." The study programme sets the split; the only
  limit on it is the band 30 to 70 for the pre-exam part (and, by st. 2, for the exam part).
* st. 8: "Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz aktivnost tijekom nastave ostvaruje 70,
  a na završnom ispitu 30 obrazovnih bodova …". Every subject: 70 points earned during teaching, 30 on the final
  exam; no study programme may set anything else.
* st. 9: "Jedan obrazovni bod predstavlja 1.0% usvojenog znanja, vještina i kompetencija." The points of st. 2, 7
  and 8 are on the one 100-point scale, so the permission is read with a total of 100 (this only narrows it).
* st. 10: "… na obvezni završni ispit izlazi student koji je tijekom nastave ostvario od 40.0 do 70.0%." It fits
  st. 8 (up to 70 during teaching) and does not decide between st. 7 and st. 8: under a programme with 50 pre-exam
  points a student can still earn 40 to 50 during teaching and sit the exam, so the witness below is not removed.
  (Under a programme with fewer than 40 pre-exam points, which st. 7 allows, no student could reach the exam; that
  is a further strain on st. 7, not used here.)

**Scope.** čl. 1 and čl. 2 st. 1: higher education in the Županija and in institutions whose founder or co-founder
is the Županija. Both paragraphs speak of the same thing, the points of one subject of a study programme, with no
other condition; so their scopes are equal, *lex specialis* does not decide, *posterior* cannot (one act), and
neither paragraph says it prevails (`unsettled_within_act`).

**The collision.** A study programme of an institution under the act sets 50 pre-exam points and 50 exam points for
a subject. St. 7 (with st. 2) allows it; st. 8 requires 70 and 30.
-/

namespace BihLaw.Findings.Bih0565CrossCheck

open BihLaw

/-- One subject of a study programme. -/
structure Situation where
  /-- higher education in the Županija or at an institution the Županija founded or co-founded (čl. 1, 2 st. 1) -/
  underAct : Bool
  /-- the points are set by a "studijski program" -/
  studyProgramme : Bool
  /-- for a "predmet" of it -/
  subject : Bool
  deriving Repr, DecidableEq

/-- The split the study programme sets for the subject. -/
structure Conduct where
  /-- points earned in pre-exam obligations, during teaching -/
  preExam : Nat
  /-- points earned on the (final) exam -/
  exam : Nat
  deriving Repr, DecidableEq

def zvo (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Županije Posavske 1/10, 4/11", article }

/-- Both paragraphs' conditions: a subject of a study programme under the act. -/
def subjectOfProgramme (s : Situation) : Prop :=
  s.underAct = true ∧ s.studyProgramme = true ∧ s.subject = true

/-- čl. 132 st. 7 (with st. 2 and st. 9). Condition: a study programme ("Studijskim programom utvrđuje se odnos
bodova stečenih u pred ispitnim obvezama i na ispitu") for a subject. Permission: any split with the pre-exam part
"ne … manje od 30 ni više od 70 bodova", the exam part likewise (st. 2), on the 100-point scale (st. 9). -/
def programmeSets : Norm Situation Conduct :=
  { source := zvo "čl. 132 st. 7"
    scope := subjectOfProgramme
    deontic := .permission fun _ c =>
      30 ≤ c.preExam ∧ c.preExam ≤ 70 ∧ 30 ≤ c.exam ∧ c.exam ≤ 70 ∧ c.preExam + c.exam = 100 }

/-- čl. 132 st. 8. Condition: "Svaki predmet". Duty: of its 100 points the student earns "kroz aktivnost tijekom
nastave … 70, a na završnom ispitu 30". -/
def fixedSplit : Norm Situation Conduct :=
  { source := zvo "čl. 132 st. 8"
    scope := subjectOfProgramme
    deontic := .duty fun _ c => c.preExam = 70 ∧ c.exam = 30 }

/-- The witness: a subject of a study programme of an institution under the act. -/
def witness : Situation := { underAct := true, studyProgramme := true, subject := true }

theorem collide : Collide programmeSets fixedSplit witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨50, 50⟩, ?_, ?_⟩
  · show 30 ≤ 50 ∧ 50 ≤ 70 ∧ 30 ≤ 50 ∧ 50 ≤ 70 ∧ 50 + 50 = 100
    decide
  · show ¬ ((50 : Nat) = 70 ∧ (50 : Nat) = 30)
    decide

theorem unsettled : ¬ Settled programmeSets fixedSplit ∧ ¬ Settled fixedSplit programmeSets :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A study programme sets 50 pre-exam and 50 exam points for a subject: čl. 132 st. 7 allows it (the pre-exam part
is between 30 and 70), čl. 132 st. 8 requires 70 and 30 for every subject. Same act, same conditions, no priority
clause. -/
theorem conflict : GenuineConflict programmeSets fixedSplit :=
  ⟨witness, collide, unsettled⟩

/-- A programme can honour both by choosing 70 and 30: the defect is a permission st. 8 takes away, not two duties
that cannot both be met. -/
theorem seventy_thirty_meets_both :
    (30 ≤ 70 ∧ 70 ≤ 70 ∧ 30 ≤ 30 ∧ 30 ≤ 70 ∧ 70 + 30 = 100) ∧ ((70 : Nat) = 70 ∧ (30 : Nat) = 30) := by
  decide

end BihLaw.Findings.Bih0565CrossCheck
