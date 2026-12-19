import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0565: the study programme sets a subject's split between pre-exam obligations and the exam within 30–70 points (Zakon o visokom obrazovanju Županije Posavske čl. 132 st. 7) vs every subject carries 70 points during teaching and 30 at the final exam (čl. 132 st. 8)

Županija Posavska, Zakon o visokom obrazovanju (Narodne novine Županije Posavske 1/10, 4/11; 4/11 applied in `corpus/`,
it does not touch čl. 132; no consolidated text), čl. 132:

* st. 2: "Studijskim programom ispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova."
* st. 7: "Studijskim programom utvrđuje se odnos bodova stečenih u pred ispitnim obvezama i na ispitu, s tim da predi
  ispitne obveze ne mogu iznosit manje od 30 ni više od 70 bodova."
* st. 8: "Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz aktivnost tijekom nastave ostvaruje 70, a na
  završnom ispitu 30 obrazovnih bodova koji se pretvaraju u % usvojenog znanja … radi utvrđivanja uspjeha studenta u
  predmetu."
* st. 10: "Minimalno potrebno usvojeno znanje, vještine i kompetencije studenta za prolaz na predmetu iznosi 40%, a na
  obvezni završni ispit izlazi student koji je tijekom nastave ostvario od 40.0 do 70.0%."

**The reading of st. 7.** The study programme (adopted by the faculty or art-teaching council with the senate's prior
consent, čl. 125 st. 1, and fixing "način provjere znanja za svaki predmet", tač. h) "utvrđuje" the split, "s tim da" the
pre-exam obligations are no less than 30 and no more than 70 points: a choice within the bounds, both endpoints
included. The bounds would have no use if the split were fixed, so st. 7 allows every split from 30/70 to 70/30
(`allowed`; st. 2 bounds the exam alike, and with 100 points in all, st. 8, the two bounds are the same condition).

**The reading of st. 8 (`Reading.duty`, the one the finding rests on).** St. 8 is read as a rule, not a description:
it is worded in the present indicative the act uses for its rules (st. 7 "utvrđuje se", st. 10 "iznosi"), for "Svaki
predmet" without a qualifier ("u pravilu", "ako studijskim programom nije drukčije određeno"), and st. 10 is built on it:
the compulsory final exam is open to a student who earned "od 40.0 do 70.0%" during teaching, 70 being st. 8's share of
teaching. Read so, every subject carries 70 points during teaching and 30 at the final exam. On the other reading
(`Reading.description`) st. 8 describes the model split a programme may depart from under st. 7, states no duty, and
nothing collides (`description_no_collision`).

**The conflict.** A study programme giving a subject 50 points for pre-exam obligations and 50 for the final exam is
allowed by st. 7 and breaks st. 8 (`collide`). One act and one article, so *posterior* does not apply; no express
clause; both paragraphs govern every subject of every study programme, so neither is the more special, and the
collision is genuine (`conflict`). The two can be met together (70/30, `jointly_met`), so it is a permission conflict,
not a duty conflict: st. 8 empties the choice st. 7 gives.

Modelling choices. Situation: a subject of a study programme of a higher education institution under the act (čl. 2
st. 1). Conduct: the points the programme gives the subject's pre-exam obligations (activity during teaching), the
rest of the 100 going to the exam. 'pred ispitne obveze' (st. 7) and 'aktivnost tijekom nastave' (st. 8) are read as the
same points: st. 6, "Uspješnost studenta prati se kontinuirano tijekom nastave i izražava u bodovima i postocima".
-/

namespace BihLaw.Findings.Bih0565

/-- A subject of a study programme. -/
structure Subject where
  /-- a subject of a study programme of a higher education institution the act governs (čl. 2 st. 1, čl. 125) -/
  inProgramme : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Županije Posavske 1/10, 4/11",
    article }

/-- čl. 132 st. 7 (with st. 2), quoted above.

Conditions encoded: a subject of a study programme. Allowed: a split whose pre-exam points are from 30 to 70 and whose
exam points (the rest of the 100) are from 30 to 70 ('ne … manje od 30 ni više od 70', both endpoints included). -/
def chooseSplit : Norm Subject Nat :=
  { source := src "čl. 132 st. 7",
    enacted := 20100226,
    scope := fun s => s.inProgramme = true,
    deontic := .permission fun _ pre => 30 ≤ pre ∧ pre ≤ 70 ∧ 30 ≤ 100 - pre ∧ 100 - pre ≤ 70 }

/-- How čl. 132 st. 8 is read. -/
inductive Reading where
  /-- a rule: every subject carries 70 points during teaching and 30 at the final exam -/
  | duty
  /-- a description of the model split, which the study programme may depart from under st. 7 -/
  | description
  deriving DecidableEq

/-- čl. 132 st. 8, quoted above.

Conditions encoded: a subject of a study programme ('Svaki predmet'). Compliant (`Reading.duty`): 70 of the 100 points
during teaching, so 30 at the final exam. On `Reading.description` the paragraph asks nothing. -/
def fixedSplitAt (r : Reading) : Norm Subject Nat :=
  { source := src "čl. 132 st. 8",
    enacted := 20100226,
    scope := fun s => s.inProgramme = true,
    deontic := .duty fun _ pre => r = .duty → pre = 70 }

/-- The paragraph on the reading the finding rests on. -/
def fixedSplit : Norm Subject Nat := fixedSplitAt .duty

/-- The witness: a subject of a study programme. -/
def witness : Subject := { inProgramme := true }

/-- A programme giving the subject 50 points for pre-exam obligations and 50 for the exam: allowed by st. 7, a breach
of st. 8. -/
theorem collide : Collide chooseSplit fixedSplit witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    50, by decide, fun h => absurd (h rfl) (by decide)⟩

/-- No reconciling rule decides: one act and article, the same conditions, no clause on priority. -/
theorem unsettled : ¬ Settled chooseSplit fixedSplit ∧ ¬ Settled fixedSplit chooseSplit :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem conflict : GenuineConflict chooseSplit fixedSplit :=
  ⟨witness, collide, unsettled⟩

/-- The two can be honoured together: the split 70/30 is allowed by st. 7 and is the one st. 8 fixes. The defect is
that st. 7's choice is empty, not that the programme cannot comply. -/
theorem jointly_met : ∃ pre, (30 ≤ pre ∧ pre ≤ 70 ∧ 30 ≤ 100 - pre ∧ 100 - pre ≤ 70) ∧ pre = 70 :=
  ⟨70, by decide, rfl⟩

/-- Control: if st. 8 only describes the model split, nothing collides. -/
theorem description_no_collision : ∀ s, ¬ Collide chooseSplit (fixedSplitAt .description) s := by
  intro _ ⟨_, _, _, _, h⟩
  exact h (fun hr => Reading.noConfusion hr)

/-- St. 10 against the lower part of st. 7's range: with fewer than 40 pre-exam points no student reaches the 40.0%
during teaching st. 10 asks for the compulsory final exam (one point is 1.0%, st. 9). -/
theorem st10_unreachable (pre earned : Nat) (hpre : pre < 40) (he : earned ≤ pre) : ¬ 40 ≤ earned := by
  omega

end BihLaw.Findings.Bih0565
