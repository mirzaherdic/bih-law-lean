import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0699, cross-check (MH-1105)

Second formalization, written without reading `BihLaw.Findings.Bih0699` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1105 and the Zakon o osnovnoj školi of Zeničko-dobojski
kanton (3/18) in `corpus/`.

**The text.** Čl. 60 st. 3: "Roditelj učenika ima pravo prigovora na odgojno-disciplinsku mjeru nastavničkom vijeću, a
za mjeru ukor nastavničkog vijeća i premještaj u drugo odjeljenje iste škole žalba se upućuje školskom odboru, u roku
od sedam dana od dana prijema rješenja." Čl. 65 st. 5: "Roditelj, u interesu svoje djece, ima pravo prigovora na
odgojno-disciplinsku mjeru u roku od (8) dana, od dana izricanja."

**One remedy.** Both give the parent the 'prigovor' against the same 'odgojno-disciplinska mjera' (defined once, čl. 3
st. 1 tač. ae). Čl. 65 names no other body and no other object. 'U interesu svoje djece' is the purpose of the right,
not a condition. The witness is a measure for which čl. 60 also says 'prigovor'.

**A right with a time limit** holds two things: the objection may be lodged within the limit, and not after it. A
collision is a day on which one article still allows what the other bars. The limits differ in length and in the day
they run from, so each is the longer one in some case: both directions are proved.

**Days** are calendar days; the day of the imposition or of the receipt is not counted.
-/

namespace BihLaw.Findings.Bih0699CrossCheck

open BihLaw

/-- Čl. 60 st. 2. -/
inductive Measure where
  /-- "ukor razrednika" -/
  | classTeacherReprimand
  /-- "ukor odjeljenskog vijeća" -/
  | classCouncilReprimand
  /-- "ukor direktora" -/
  | principalReprimand
  /-- "ukor nastavničkog vijeća i premještaj u drugo odjeljenje iste škole" -/
  | teachersCouncilReprimand
  /-- "premještaj učenika u drugu najbližu osnovnu školu" -/
  | transferToOtherSchool
  deriving DecidableEq, Repr

/-- A measure imposed on a pupil, and the parent who received the decision on it. -/
structure Situation where
  measure : Measure
  /-- the day the measure was imposed -/
  imposed : Nat
  /-- days from the imposition to the parent's receipt of the decision -/
  serviceDelay : Nat
  deriving DecidableEq, Repr

inductive Conduct where
  | lodgedOn (day : Nat)
  | notLodged
  deriving DecidableEq, Repr

/-- The day the parent received the decision. -/
def received (s : Situation) : Nat := s.imposed + s.serviceDelay

def zos (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o osnovnoj školi"
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18", article }

/-- The objection is lodged from the imposition on, at most `n` days after `start`. -/
def LodgedWithin (n start : Nat) (s : Situation) : Conduct → Prop
  | .lodgedOn d => s.imposed ≤ d ∧ d ≤ start + n
  | .notLodged => False

/-- An objection, if lodged at all, is lodged at most `n` days after `start`. -/
def NotAfter (n start : Nat) : Conduct → Prop
  | .lodgedOn d => d ≤ start + n
  | .notLodged => True

/-- Čl. 65 st. 5 as a right: eight days from the imposition. Every measure, no further condition. -/
def mayObject65 : Norm Situation Conduct :=
  { source := zos "čl. 65 st. 5"
    enacted := 20180310
    scope := fun _ => True
    deontic := .permission fun s c => LodgedWithin 8 s.imposed s c }

/-- Čl. 60 st. 3 as a limit: seven days from the receipt. The limit stands after both remedies of the sentence, so it
governs every measure. The service of the decision is the start of the limit, not a condition that would make this
paragraph the narrower: the act knows no measure without a decision. -/
def limit60 : Norm Situation Conduct :=
  { source := zos "čl. 60 st. 3"
    enacted := 20180310
    scope := fun _ => True
    deontic := .duty fun s c => NotAfter 7 (received s) c }

/-- Čl. 60 st. 3 as a right. -/
def mayObject60 : Norm Situation Conduct :=
  { limit60 with deontic := .permission fun s c => LodgedWithin 7 (received s) s c }

/-- Čl. 65 st. 5 as a limit. -/
def limit65 : Norm Situation Conduct :=
  { mayObject65 with deontic := .duty fun s c => NotAfter 8 s.imposed c }

/-- A class teacher's reprimand, handed to the parent the day it was imposed. -/
def witness : Situation := { measure := .classTeacherReprimand, imposed := 100, serviceDelay := 0 }

/-- On the eighth day čl. 65 st. 5 still allows the objection and čl. 60 st. 3 bars it. One act, the same conditions,
no clause that orders them: genuine. -/
theorem conflict : GenuineConflict mayObject65 limit60 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      .lodgedOn 108, ⟨by decide, by decide⟩, (by decide : ¬ 108 ≤ 107)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other way round: a decision received five days after the imposition may be objected to until the twelfth day
under čl. 60 st. 3, only until the eighth under čl. 65 st. 5. -/
theorem conflict_reverse : GenuineConflict mayObject60 limit65 :=
  ⟨{ witness with serviceDelay := 5 },
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      .lodgedOn 110, ⟨by decide, by decide⟩, (by decide : ¬ 110 ≤ 108)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: the two limits end on the same day only when the decision is received the day after the imposition. -/
theorem same_last_day_iff (s : Situation) : received s + 7 = s.imposed + 8 ↔ s.serviceDelay = 1 := by
  simp only [received]
  omega

/-! ## Added after the comparison with the first module

The finding's explanation asks whether the objection clause of čl. 60 st. 3, taken without the measure of tač. d (against
which the sentence gives a 'žalba'), would be the narrower norm and so prevail. It would only if čl. 65 st. 5 were still
read as reaching tač. d. But both articles say 'pravo prigovora na odgojno-disciplinsku mjeru': if 'prigovor' leaves tač.
d out of the one, it leaves it out of the other. The conditions stay equal and the conflict stands. -/

/-- The measures against which the act gives a 'prigovor', when tač. d is left to the 'žalba'. -/
def ObjectionMeasure (s : Situation) : Prop := s.measure ≠ .teachersCouncilReprimand

theorem conflict_objection_measures :
    GenuineConflict { mayObject65 with scope := ObjectionMeasure } { limit60 with scope := ObjectionMeasure } :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by decide : witness.measure ≠ .teachersCouncilReprimand),
      Norm.applies_of_no_exceptions rfl (by decide : witness.measure ≠ .teachersCouncilReprimand),
      .lodgedOn 108, ⟨by decide, by decide⟩, (by decide : ¬ 108 ≤ 107)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0699CrossCheck
