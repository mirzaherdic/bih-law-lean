import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0699: Parent's objection to a pupil's disciplinary measure: within seven days of receiving the decision (ZDK Zakon o osnovnoj školi čl. 60 st. 3) vs within eight days of the measure being imposed (čl. 65 st. 5)

Formalized in MH-747.

Zakon o osnovnoj školi (Službene novine Zeničko-dobojskog kantona 3/18):
* čl. 60 st. 2: the measures: a) ukor razrednika, b) ukor odjeljenskog vijeća, c) ukor direktora, d) ukor nastavničkog
  vijeća i premještaj u drugo odjeljenje iste škole, e) premještaj učenika u drugu najbližu osnovnu školu.
* čl. 60 st. 3: 'Roditelj učenika ima pravo prigovora na odgojno-disciplinsku mjeru nastavničkom vijeću, a za mjeru ukor
  nastavničkog vijeća i premještaj u drugo odjeljenje iste škole žalba se upućuje školskom odboru, u roku od sedam dana
  od dana prijema rješenja.'
* čl. 65 st. 5: 'Roditelj, u interesu svoje djece, ima pravo prigovora na odgojno-disciplinsku mjeru u roku od (8) dana,
  od dana izricanja.'

Modelling choices.
* Situation: a disciplinary measure of čl. 60 st. 2, the day it was imposed ('izricanje') and the day the parent received
  the decision ('prijem rješenja'), as running calendar-day numbers. The filer is a parent (čl. 3 st. 1 tač. f).
* Conduct: the remedy the parent files (objection or appeal) and the day of filing.
* A period of n days from a day ends on the n-th day after it (the day of the event is not counted). The two periods
  differ in length and in the event they run from, so counting that day in both would only shift the witness by a day.
* **The reading of čl. 60 st. 3 decides it** (`Reading`). `.wholeSentence` (taken): 'u roku od sedam dana od dana prijema
  rješenja', set off by a comma at the end of the sentence, governs both remedies it names, so an objection filed later is
  late. `.appealOnly`: it governs only the appeal to the school board, the clause it follows; then čl. 65 st. 5 alone
  fixes the period of the objection and nothing collides (`no_collision_appealOnly`).
* čl. 60 st. 3 is a time limit, a duty on a parent who files: file within it. čl. 65 st. 5 is a permission: an objection
  is lawful up to the eighth day from the imposition.
* Priority: one act; on the reading taken both paragraphs reach every measure of čl. 60 st. 2 (equal conditions,
  `unsettled_within_act`), and neither names the other.
-/

namespace BihLaw.Findings.Bih0699

/-- The disciplinary measures of čl. 60 st. 2. -/
inductive Measure where
  /-- a) ukor razrednika -/
  | classTeacher
  /-- b) ukor odjeljenskog vijeća -/
  | classCouncil
  /-- c) ukor direktora -/
  | director
  /-- d) ukor nastavničkog vijeća i premještaj u drugo odjeljenje iste škole -/
  | teachersCouncil
  /-- e) premještaj učenika u drugu najbližu osnovnu školu -/
  | otherSchool
  deriving Repr, DecidableEq

/-- A disciplinary measure imposed on a pupil. -/
structure Case where
  measure : Measure
  /-- The day the measure was imposed ('od dana izricanja'). -/
  imposed : Nat
  /-- The day the parent received the decision ('od dana prijema rješenja'). -/
  received : Nat
  deriving Repr

/-- The remedies čl. 60 st. 3 names. -/
inductive Remedy where
  /-- prigovor -/
  | objection
  /-- žalba školskom odboru -/
  | appeal
  deriving Repr, DecidableEq

/-- What the parent files and when. -/
structure Filing where
  remedy : Remedy
  day : Nat
  deriving Repr

/-- What 'u roku od sedam dana od dana prijema rješenja' governs in čl. 60 st. 3. -/
inductive Reading where
  /-- Both the objection to the teachers' council and the appeal to the school board. -/
  | wholeSentence
  /-- Only the appeal to the school board. -/
  | appealOnly
  deriving Repr, DecidableEq

/-- The remedies the seven days govern on a reading. -/
def Reading.governs : Reading → Remedy → Bool
  | _, .appeal => true
  | .wholeSentence, .objection => true
  | .appealOnly, .objection => false

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18",
    article := article }

/-- čl. 60 st. 3: '… u roku od sedam dana od dana prijema rješenja.'

Conditions encoded: any measure of st. 2. Compliant: a remedy the period governs is filed at the latest on the seventh
day after receipt. -/
def sevenDays (r : Reading) : Norm Case Filing :=
  { source := zdkSource "čl. 60 st. 3"
    scope := fun _ => True
    deontic := .duty fun s f => r.governs f.remedy = true → f.day ≤ s.received + 7 }

/-- čl. 65 st. 5: 'Roditelj, u interesu svoje djece, ima pravo prigovora na odgojno-disciplinsku mjeru u roku od (8) dana,
od dana izricanja.'

Conditions encoded: any disciplinary measure. Allowed: an objection filed from the imposition to the eighth day after
it. -/
def eightDays : Norm Case Filing :=
  { source := zdkSource "čl. 65 st. 5"
    scope := fun _ => True
    deontic := .permission fun s f => f.remedy = .objection ∧ s.imposed ≤ f.day ∧ f.day ≤ s.imposed + 8 }

/-- Witness: a class teacher's reprimand imposed on 1 October by a decision handed to the parent that day. -/
def witness : Case := { measure := .classTeacher, imposed := 1, received := 1 }

/-- The parent objects on 9 October, the eighth day after the imposition: čl. 65 st. 5 gives the right, while the seven
days of čl. 60 st. 3 (read as governing the objection too) ended on 8 October. One act, equal conditions, no clause
between the paragraphs: genuine. -/
theorem conflict : GenuineConflict (sevenDays .wholeSentence) eightDays :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      ⟨⟨.objection, 9⟩, ⟨rfl, by decide, by decide⟩, fun h => absurd (h rfl) (by decide)⟩⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading that the seven days govern only the appeal, the paragraphs collide nowhere. -/
theorem no_collision_appealOnly (s : Case) : ¬ Collide (sevenDays .appealOnly) eightDays s := by
  intro ⟨_, _, f, hp, hn⟩
  refine hn fun h => ?_
  rw [hp.1] at h
  exact Bool.noConfusion h

/-- Control: when the decision is received a day or more after the imposition, every objection čl. 65 st. 5 allows is
within the seven days, so the pair does not collide in this direction; `conflict_received_later` shows the other one. -/
theorem no_collision_received_later (r : Reading) (s : Case) (h : s.imposed + 1 ≤ s.received) :
    ¬ Collide (sevenDays r) eightDays s := by
  intro ⟨_, _, f, hp, hn⟩
  refine hn fun _ => ?_
  have := hp.2.2
  omega

/-! ## The mirror case: the decision is received after the imposition

Each paragraph both grants the right and limits it in time. Here čl. 60 st. 3 is read as the right (an objection is lawful
up to the seventh day after receipt) and čl. 65 st. 5 as the limit. -/

/-- The remedy čl. 60 st. 3 gives against each measure: the appeal to the school board against d), the objection to the
teachers' council against the others. -/
def Measure.remedy : Measure → Remedy
  | .teachersCouncil => .appeal
  | _ => .objection

/-- čl. 60 st. 3 as a right, with the seven days governing the objection: 'Roditelj učenika ima pravo prigovora na
odgojno-disciplinsku mjeru nastavničkom vijeću, … u roku od sedam dana od dana prijema rješenja.'

Conditions encoded: any measure of st. 2; the remedy allowed depends on the measure (`Measure.remedy`), so that is part of
what the paragraph allows, not of its conditions. -/
def sevenDaysRight : Norm Case Filing :=
  { source := zdkSource "čl. 60 st. 3"
    scope := fun _ => True
    deontic := .permission fun s f =>
      f.remedy = s.measure.remedy ∧ s.received ≤ f.day ∧ f.day ≤ s.received + 7 }

/-- čl. 65 st. 5 as a time limit: an objection is filed at the latest on the eighth day after the imposition. -/
def eightDaysLimit : Norm Case Filing :=
  { source := zdkSource "čl. 65 st. 5"
    scope := fun _ => True
    deontic := .duty fun s f => f.remedy = .objection → f.day ≤ s.imposed + 8 }

/-- The reprimand is imposed on 1 October and the decision received on 5 October. The parent objects on 12 October: the
seventh day after receipt, but čl. 65 st. 5 ended on 9 October. -/
theorem conflict_received_later : GenuineConflict sevenDaysRight eightDaysLimit :=
  ⟨{ witness with received := 5 },
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      ⟨⟨.objection, 12⟩, ⟨rfl, by decide, by decide⟩, fun h => absurd (h rfl) (by decide)⟩⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0699
