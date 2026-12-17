import BihLaw.Defects

/-!
# BIH-0300: transfer after the parents move: a pupil who transfers to another school under RS Zakon o srednjem obrazovanju i vaspitanju čl. 84 st. 7 must pass the subject difference by 30 April of the current school year or lose regular status (čl. 84 st. 11), which a pupil who transfers after 30 April cannot do

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text). čl. 48, 80 st. 7 and 84 are
the 2018 text (no amending act changed them); čl. 80 st. 11 as numbered after 35/20. Formalized in MH-505.

The duty. čl. 84 st. 11: 'Učenici iz st. 3, 4, 6. i 7. ovog člana obavezni su da polože razliku predmeta najkasnije do
30. aprila tekuće školske godine, a ako razliku predmeta ne polože do tog roka, gube status redovnih učenika.'
Who it binds here. St. 7: 'Škola će omogućiti prelazak učenika iz škole i nastavak školovanja u drugoj školi ako je
mjesto u kojem se nalazi škola postalo mjesto prebivališta roditelja učenika, što se dokazuje uvjerenjem o prebivalištu
učenika i roditelja.' St. 9: 'Učeniku iz stava 7. ovog člana dozvoliće se nastavak školovanja u drugoj školi, ako u
mjestu u koje učenik prelazi ne postoji škola koju je prethodno pohađao, uz obavezu da položi ispite iz predmeta koji
nisu bili zastupljeni u školi iz koje dolazi.' St. 1: the request may be made 'u toku školovanja' (no date). čl. 85
st. 1: the pupil transfers on the ispisnica within eight days of its issue.
What makes it impossible. čl. 48 st. 1: 'Školska godina traje od 1. septembra do 31. avgusta naredne kalendarske
godine.' St. 2 of čl. 84: the transferring pupil sits the exams 'u rokovima i na način utvrđen odlukom nastavničkog
vijeća' of the school he moves to; the difference is the subjects of that school 'koji nisu bili zastupljeni u školi iz
koje dolazi' (st. 9). Both exist only once the place of the new school has become the parents' residence (st. 7).

Modelling choices.
* Situation: a pupil who transfers under čl. 84 st. 7 (the place of the new school has become the parents' residence,
  proved by the certificate), whether there is a subject difference (st. 9), the day the parents' residence moved, and
  whether the minister has issued an order under čl. 80 st. 11 setting other dates for the exam. Days are `YYYYMMDD`
  keys; comparing two such keys compares the days (`Date.lt_iff_lex`).
* 'tekuće školske godine' is the school year in progress on the day of the move (čl. 48 st. 1): 30 April of the
  following calendar year for a move from 1 September, of the same year for a move up to 31 August (`deadlineOf`).
* Conduct: the day the pupil passes the difference. Compliance is what st. 11 asks and what the act makes possible: the
  difference is passed no later than 30 April of the current school year, and not before the move that makes him a
  pupil of st. 7 and fixes the difference (st. 2, 7, 9).
* Exception: čl. 80 st. 11 ('U slučaju proglašenja vanredne situacije … i u drugim opravdanim slučajevima, ministar, uz
  saglasnost Vlade, donosi naredbu kojom određuje rokove za polaganje ispita iz stava 1. ovog člana'), since the
  difference exams are dopunski exams (čl. 80 st. 1 tač. 5, st. 7: 'Dopunski ispit polaže se iz određenih predmeta u
  slučajevima promjene i daljeg nastavka školovanja'). Whether an order exists is a fact; whether the case is
  'opravdan' is the minister's to decide, and the witness has no order.
-/

namespace BihLaw.Findings.Bih0300

open BihLaw

/-- A secondary-school pupil who changes school during the school year. -/
structure Transfer where
  /-- He transfers under čl. 84 st. 7: the place of the new school has become his parents' residence, proved by the
  certificate of residence. -/
  underSt7 : Bool
  /-- The new school teaches subjects his old school did not (st. 9): there is a subject difference. -/
  difference : Bool
  /-- The day the place of the new school became the parents' residence (`YYYYMMDD`). -/
  moved : Nat
  /-- The minister has issued an order under čl. 80 st. 11 setting other dates for this exam. -/
  examOrder : Bool
  deriving Repr

/-- What the pupil does. -/
structure Conduct where
  /-- The day he passes the subject difference (`YYYYMMDD`). -/
  passed : Nat
  deriving DecidableEq, Repr

/-- 30 April of the school year in progress on day `d` (čl. 48 st. 1: 1 September to 31 August). -/
def deadlineOf (d : Nat) : Nat :=
  if 901 ≤ d % 10000 then (d / 10000 + 1) * 10000 + 430 else (d / 10000) * 10000 + 430

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

/-- čl. 84 st. 11: "Učenici iz st. 3, 4, 6. i 7. ovog člana obavezni su da polože razliku predmeta najkasnije do 30.
aprila tekuće školske godine, a ako razliku predmeta ne polože do tog roka, gube status redovnih učenika."

Conditions encoded: a pupil of st. 7 with a subject difference (st. 9). Exception: an order of čl. 80 st. 11.
Compliant: the difference is passed no later than 30 April of the current school year (čl. 48 st. 1), and not before
the move that makes him a pupil of st. 7 and fixes the difference (st. 2, 7, 9). -/
def passDifference : Norm Transfer Conduct :=
  { source := src "čl. 84 st. 11"
    scope := fun t => t.underSt7 = true ∧ t.difference = true
    exceptions := [{ source := src "čl. 80 st. 11", holds := fun t => t.examOrder = true }]
    deontic := .duty fun t c => c.passed ≤ deadlineOf t.moved ∧ t.moved ≤ c.passed }

/-- Witness: a second-grade pupil of an agricultural school; on 10 May 2027 his parents register their residence in
a town with no agricultural school, and he transfers to its technical school. -/
def witness : Transfer := { underSt7 := true, difference := true, moved := 20270510, examOrder := false }

theorem deadline_witness : deadlineOf witness.moved = 20270430 := by decide

/-- The witness in words: a pupil in the second grade of an agricultural school in town A. On 10 May 2027 his parents
register their permanent residence in town B, which has no agricultural school, only a technical school with other
subjects. On the parents' request (čl. 84 st. 1) he transfers to the technical school in B in the second half of May
(čl. 85 st. 1); the school must enable it (st. 7), and he must pass exams in the subjects his old school did not teach
(st. 9). He is a pupil of st. 7 with a subject difference, so st. 11 binds him: the difference by 30 April 2027, the
school year being 1 September 2026 to 31 August 2027 (čl. 48 st. 1). The difference exists only from 10 May, when the
move made him a pupil of st. 7 and fixed which subjects he lacks; the minister has issued no order under čl. 80
st. 11. No day of passing is both on or after 10 May and on or before 30 April 2027. -/
theorem defect : ImpossibleDuty passDifference := by
  refine (impossibleDuty_iff (n := passDifference) rfl).2 ⟨witness, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [passDifference, List.mem_cons, List.mem_nil_iff, or_false] at he
    subst he
    exact fun h => Bool.noConfusion h
  · intro c ⟨h1, h2⟩
    rw [deadline_witness] at h1
    have : witness.moved = 20270510 := rfl
    omega

/-- Control: had the parents moved on 10 March 2027, passing the difference on 20 April would comply. -/
theorem meetable_before_deadline :
    deadlineOf 20270310 = 20270430 ∧ (20270420 ≤ deadlineOf 20270310 ∧ 20270310 ≤ 20270420) := by decide

/-- Control: a move in the autumn gives until 30 April of the next calendar year. -/
theorem autumn_move_deadline : deadlineOf 20261015 = 20270430 := by decide

/-- Wherever the duty cannot be met, the move came after 30 April of its school year: for an earlier move the day of
the move itself complies. -/
theorem impossible_only_after_deadline (t : Transfer) (hno : ∀ c : Conduct, ¬ (c.passed ≤ deadlineOf t.moved ∧
    t.moved ≤ c.passed)) : deadlineOf t.moved < t.moved := by
  apply Classical.byContradiction
  intro h
  exact hno ⟨t.moved⟩ ⟨Nat.le_of_not_lt h, Nat.le_refl _⟩

end BihLaw.Findings.Bih0300
