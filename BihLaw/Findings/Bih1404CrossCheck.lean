import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1404, cross-check (MH-1340)

Second formalization, written without reading `BihLaw.Findings.Bih1404` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1340 and the text in
`corpus/canton-tuzlanski/zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu/`.

**The texts** (Закон о државној служби у Тузланском кантону, Službene novine Tuzlanskog kantona 11/24,
consolidated text):

* čl. 80 st. 5: "У случају доношења рјешења о престанку радног односа намјештенику из разлога утврђених у
  ставу (4) овог члана, руководилац органа државне службе прима у радни однос кандидата са листе из члана
  78. став (5) овог закона, с тим да кандидат примљен на то радно мјесто подлијеже обавези пробног рада из
  става (1) овог члана."
* čl. 80 st. 4: "… ако је оцјена незадовољавајућа доноси рјешење о престанку радног односа том намјештенику."
* čl. 80 st. 1: "Када се ради о првом запошљавању у органима државне службе намјештеник пролази раздобље
  пробног рада, које … укупно траје три мјесеца, осим ако овим законом није другачије утврђено."
* čl. 80 st. 6: trainees, persons in training (čl. 84) and persons employed for a fixed term (čl. 81) serve no
  probation.
* čl. 78 st. 3: "Примљени кандидат се обавјештава о датуму ступања на посао након што рјешење о пријему у радни
  однос постане коначно." (čl. 79 st. 2: an appeal delays the execution of the decision.)
* čl. 78 st. 5: "Кандидати који нису примљени у радни однос, а испуњавају све услове јавног огласа, представљају
  резервну листу успјешних кандидата и та листа се чува три мјесеца од дана коначности рјешења о пријему
  намјештеника, а најдуже до истека пробног рада."
* čl. 85 st. 1 applies the provisions on civil servants (čl. 42 st. 6: the list is kept until the probation
  expires) to employees only "ако овим законом за намјештенике није другачије прописано"; čl. 78 st. 5 does
  prescribe otherwise, so čl. 42 st. 6 is not used.

**The reading.** The end of čl. 78 st. 5 can be read two ways (`KeepingRule`):

* `capped`: three months, and never beyond the end of the probation: the earlier of the two days. The claim
  rests on it (`defect`).
* `untilProbationEnds`: three months, or longer where the probation still runs, at the longest to its end. Then
  the claim's own situation has complying conduct (`claimed_situation_meetable`): the head employs the next
  candidate on 5 June, the last day of the probation.

Since a probation starts at the earliest on the day of finality and lasts three months, a full probation never
ends before the three months do (`cap_idle`): read as a cap, "а најдуже до истека пробног рада" changes
nothing for any probation served in full.

**After the comparison** with `BihLaw.Findings.Bih1404` (made once this module was committed): both prove the
defect under the same conditions and for the same witness, on the reading `capped`. The first module does not
consider `untilProbationEnds`; it names a third reading, on which the period binds the body only to keep the
document and a candidate may be called later (its `meetable_if_list_usable_later`). The text leaves the choice open, so
the finding stays a candidate. `later_impossible_if_extended` was added in the comparison.
-/

namespace BihLaw.Findings.Bih1404CrossCheck

open BihLaw

/-- A date as a number that orders real dates and in which a month is always 32, so that "three months
after" a day is the day of the same number three months later. -/
def ord (d : Date) : Nat := (d.year * 12 + d.month) * 32 + d.day

/-- "три мјесеца" from a day. -/
def threeMonthsAfter (n : Nat) : Nat := n + 3 * 32

theorem threeMonths_example :
    threeMonthsAfter (ord ⟨2025, 3, 1⟩) = ord ⟨2025, 6, 1⟩ ∧
    threeMonthsAfter (ord ⟨2025, 3, 5⟩) = ord ⟨2025, 6, 5⟩ := by decide

/-- The two readings of "три мјесеца од дана коначности …, а најдуже до истека пробног рада". -/
inductive KeepingRule where
  | capped
  | untilProbationEnds

structure Situation where
  /-- an organ of the state service (čl. 2 st. 1; not the cantonal police, čl. 9 st. 4) -/
  stateServiceBody : Bool
  /-- the person is a namještenik (čl. 2 st. 3) -/
  employee : Bool
  /-- received after a public advertisement, the only procedure with the list of čl. 78 st. 5 -/
  publicAdvertisement : Bool
  /-- "Када се ради о првом запошљавању у органима државне службе" (čl. 80 st. 1) -/
  firstEmployment : Bool
  /-- a trainee, a person in training or a fixed-term employee (čl. 80 st. 6) -/
  traineeOrFixedTerm : Bool
  /-- the reserve list had at least one candidate when it was drawn up -/
  reserveCandidate : Bool
  /-- the day the decision on employment became final (čl. 78 st. 3 and 5) -/
  finalDay : Nat
  /-- the day the employee started, and with it the probation -/
  startDay : Nat
  /-- the grade of the probation is "незадовољавајућа" (čl. 80 st. 3 and 4) -/
  unsatisfactory : Bool
  /-- the day of the decision ending the employment for that reason (čl. 80 st. 4) -/
  dismissalDay : Nat

/-- "укупно траје три мјесеца" (čl. 80 st. 1). -/
def Situation.probationEnd (s : Situation) : Nat := threeMonthsAfter s.startDay

/-- The last day the list of čl. 78 st. 5 is kept. -/
def listEnd : KeepingRule → Situation → Nat
  | .capped, s => min (threeMonthsAfter s.finalDay) s.probationEnd
  | .untilProbationEnds, s => max (threeMonthsAfter s.finalDay) s.probationEnd

/-- What the head of the body does after the dismissal. -/
structure Conduct where
  employs : Bool
  /-- the person employed is taken from the list of čl. 78 st. 5 -/
  fromReserveList : Bool
  /-- with the probation of čl. 80 st. 1 -/
  withProbation : Bool
  day : Nat

def zds (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst",
    article }

/-- Complying with čl. 80 st. 5: a candidate from the list is employed, on probation, once the decision ending
the employment is made; and one can be taken from the list only while it is kept (čl. 78 st. 5). -/
def Compliant (r : KeepingRule) (s : Situation) (c : Conduct) : Prop :=
  c.employs = true ∧ c.fromReserveList = true ∧ c.withProbation = true ∧
  s.reserveCandidate = true ∧ s.dismissalDay ≤ c.day ∧ c.day ≤ listEnd r s

/-- čl. 80 st. 6. -/
def noProbation : Exception Situation :=
  { source := zds "čl. 80 st. 6", holds := fun s => s.traineeOrFixedTerm = true }

/-- čl. 80 st. 5. Conditions: an employee of a state service body received by public advertisement, in the first
employment, who started no earlier than the decision became final (čl. 78 st. 3), served the probation of three
months (st. 1) and was dismissed for an unsatisfactory grade (st. 4). -/
def replaceDuty (r : KeepingRule) : Norm Situation Conduct :=
  { source := zds "čl. 80 st. 5"
    scope := fun s =>
      s.stateServiceBody = true ∧ s.employee = true ∧ s.publicAdvertisement = true ∧
      s.firstEmployment = true ∧ s.finalDay ≤ s.startDay ∧ s.unsatisfactory = true ∧
      s.probationEnd ≤ s.dismissalDay
    exceptions := [noProbation]
    deontic := .duty (Compliant r) }

/-- The claim's situation: final on 1 March, started on 5 March, dismissed on 5 June, with a candidate on the
reserve list. -/
def witness : Situation :=
  { stateServiceBody := true, employee := true, publicAdvertisement := true, firstEmployment := true,
    traineeOrFixedTerm := false, reserveCandidate := true,
    finalDay := ord ⟨2025, 3, 1⟩, startDay := ord ⟨2025, 3, 5⟩, unsatisfactory := true,
    dismissalDay := ord ⟨2025, 6, 5⟩ }

theorem witness_applies (r : KeepingRule) : (replaceDuty r).applies witness := by
  refine ⟨by simp only [replaceDuty]; decide, ?_⟩
  intro e he
  simp only [replaceDuty, List.mem_singleton] at he
  subst he
  simp [noProbation, witness]

/-- Read as a cap: whoever started after the day of finality and served the whole probation is dismissed when
the list is no longer kept. -/
theorem capped_impossibleAt (s : Situation) (ha : (replaceDuty .capped).applies s)
    (hlate : s.finalDay < s.startDay) : ImpossibleDutyAt (replaceDuty .capped) s := by
  refine ⟨ha, ?_⟩
  intro c hc
  obtain ⟨_, _, _, _, _, _, hserved⟩ := ha.1
  obtain ⟨_, _, _, _, h1, h2⟩ := hc
  simp only [listEnd, Situation.probationEnd, threeMonthsAfter] at *
  omega

/-- The claim, on the reading of čl. 78 st. 5 as a cap. -/
theorem defect : ImpossibleDuty (replaceDuty .capped) :=
  ⟨witness, capped_impossibleAt witness (witness_applies _) (by decide)⟩

/-- On the other reading the claim's own situation has complying conduct: employing the next candidate on
5 June, the last day of the probation. -/
theorem claimed_situation_meetable : ¬ ImpossibleDutyAt (replaceDuty .untilProbationEnds) witness := by
  intro ⟨_, h⟩
  exact h ⟨true, true, true, ord ⟨2025, 6, 5⟩⟩ (by simp only [Compliant]; decide)

/-- Kept to the end of the probation, the list is still gone for a dismissal decided later than its last day: the
extending reading saves the duty only for a head who decides in time. -/
theorem later_impossible_if_extended (s : Situation) (ha : (replaceDuty .untilProbationEnds).applies s)
    (hlate : s.probationEnd < s.dismissalDay) : ImpossibleDutyAt (replaceDuty .untilProbationEnds) s := by
  refine ⟨ha, ?_⟩
  intro c hc
  obtain ⟨_, _, _, _, hstart, _, _⟩ := ha.1
  obtain ⟨_, _, _, _, h1, h2⟩ := hc
  simp only [listEnd, Situation.probationEnd, threeMonthsAfter] at *
  omega

/-- Read as a cap, the words "а најдуже до истека пробног рада" shorten the three months for no probation
served in full. -/
theorem cap_idle (s : Situation) (h : s.finalDay ≤ s.startDay) :
    listEnd .capped s = threeMonthsAfter s.finalDay := by
  simp only [listEnd, Situation.probationEnd, threeMonthsAfter]
  omega

end BihLaw.Findings.Bih1404CrossCheck
