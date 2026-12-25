import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1446, cross-check (MH-1348)

Second formalization, written without reading `BihLaw.Findings.Bih1446` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1348 and the text in
`corpus/canton-posavski/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-posavskoj/`
(9/13 with 11/13, 2/14 and 6/17 applied by the project; no official consolidated text).

**The texts.**

* čl. 68 st. 5: "U slučaju kada se donese rješenje o prestanku radnog odnosa namješteniku iz razloga utvrđenih u stavku (4)
  ovog članka, rukovoditelj tijela državne službe prima u radni odnos drugog kandidata sa rezervne liste iz članka 66.(4)
  ovog Zakona, …".
* čl. 68 st. 4: "… ako je ocjena nezadovoljavajuća donosi se rješenje o prestanku radnog odnosa tom namješteniku."
* čl. 68 st. 1: "Kada se radi o prvom zapošljavanju u tijelu državne službe, namještenik prolazi period probnog rada. Period
  probnog rada … ukupno traje tri mjeseca."
* čl. 66 st. 3: "Namještenik stupa na posao nakon što rješenje o prijemu u radni odnos postane konačno."
* čl. 66 st. 4: "Kandidati koji nisu primljeni u radni odnos, a ispunjavaju sve uvjete javnog natječaja čine rezervnu listu
  uspješnih kandidata i ta lista se čuva tri mjeseca od dana konačnosti rješenja o prijemu namještenika, a najduže do
  isteka probnog rada za primljenog kandidata."

**Counting.** Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22) čl. 98 st. 2: a period in
months ends with the day whose number is that of the day of the event, or with the last day of a month that lacks it.

**Reading.** Both limits of čl. 66 st. 4 bind: the list is kept three months, and no longer than the probation ('a
najduže' caps, it does not extend). The other limit bites where the probation runs out first. After a full probation the
three months always end first, since the work starts only after the decision is final. Were 'a najduže' read as keeping the
list until the probation ends, an employment on that very last day would comply (`extending_reading_last_day`), and
none after it (`extending_reading_later`).

**What complying means.** Employing a candidate of the reserve list, not before the decision ending the first employment
(čl. 68 st. 5 'kada se donese rješenje') and while the list is still kept (čl. 66 st. 4).
-/

namespace BihLaw.Findings.Bih1446CrossCheck

open BihLaw

/-- ZUP čl. 98 st. 2: the day a period of three months from `d` ends. -/
def threeMonthsAfter (d : Date) : Date :=
  let y := if d.month ≤ 9 then d.year else d.year + 1
  let m := if d.month ≤ 9 then d.month + 3 else d.month - 9
  ⟨y, m, min d.day (Date.daysIn y m)⟩

/-- čl. 68 st. 3: the grade of the probation. -/
inductive Grade where
  | satisfactory
  | unsatisfactory
  deriving DecidableEq

/-- An employee (namještenik, čl. 1 st. 4) taken from a public competition by a body of the civil service (čl. 1 st. 2,
čl. 81), and the head of that body. -/
structure Situation where
  /-- čl. 6 st. 4: the law does not apply to police officers -/
  policeOfficer : Bool
  /-- čl. 68 st. 1: "prvom zapošljavanju u tijelu državne službe" -/
  firstEmployment : Bool
  grade : Grade
  /-- the day the decision on employment became final -/
  decisionFinal : Date
  /-- the day the employee started work, and the probation -/
  start : Date
  /-- the day the decision ending the employment is made, if one is -/
  dismissed : Option Date
  /-- how many candidates met all the conditions and were not employed -/
  reserve : Nat

/-- What the head does: employs a person on a day. -/
structure Conduct where
  employDay : Date
  /-- the person is a candidate of the reserve list -/
  fromReserve : Bool

/-- čl. 68 st. 1: the end of the three months of probation. -/
def probationEnd (s : Situation) : Date := threeMonthsAfter s.start

/-- čl. 66 st. 4: the reserve list exists on `d`: within three months from the finality of the decision, and not after the
end of the probation. -/
def ListKept (s : Situation) (d : Date) : Prop :=
  0 < s.reserve ∧ d ≤ threeMonthsAfter s.decisionFinal ∧ d ≤ probationEnd s

/-- The other reading: the list is kept until the probation ends, even past the three months. -/
def ListKeptExtending (s : Situation) (d : Date) : Prop :=
  0 < s.reserve ∧ d ≤ probationEnd s

/-- čl. 68 st. 5 with a rule on when the list exists: another candidate of that list is employed, once the decision
ending the first employment is made. Conditions: a first employment (st. 1), an unsatisfactory grade (st. 4), the decision
made for that reason (st. 5), work started after the decision on employment was final (čl. 66 st. 3). The law writes no
exception. -/
def employFrom (kept : Situation → Date → Prop) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Posavski", rank := .law
        act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj"
        gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17"
        article := "čl. 68 st. 5" }
    enacted := 20131128
    scope := fun s => s.policeOfficer = false ∧ s.firstEmployment = true ∧ s.grade = .unsatisfactory ∧
      s.decisionFinal < s.start ∧ ∃ d, s.dismissed = some d ∧ s.start ≤ d
    deontic := .duty fun s c =>
      c.fromReserve = true ∧ kept s c.employDay ∧ ∀ d, s.dismissed = some d → d ≤ c.employDay }

def replaceDuty : Norm Situation Conduct := employFrom ListKept

/-- Whenever the decision ending the employment is made after the three months of čl. 66 st. 4, no conduct complies. -/
theorem impossibleAt {s : Situation} {d : Date} (hs : replaceDuty.scope s) (hd : s.dismissed = some d)
    (hlate : threeMonthsAfter s.decisionFinal < d) : ImpossibleDutyAt replaceDuty s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c ⟨_, ⟨_, h1, _⟩, h2⟩
  have h2 := h2 d hd
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hlate
  omega

/-- The decision on employment is final on 1 March 2024, the work starts on 5 March, the probation is served whole and the
decision ending the employment is made on its last day, 5 June; two candidates are on the reserve list. -/
def witness : Situation :=
  { policeOfficer := false, firstEmployment := true, grade := .unsatisfactory
    decisionFinal := ⟨2024, 3, 1⟩, start := ⟨2024, 3, 5⟩, dismissed := some ⟨2024, 6, 5⟩, reserve := 2 }

theorem witness_scope (kept : Situation → Date → Prop) : (employFrom kept).scope witness :=
  ⟨rfl, rfl, rfl, by decide, _, rfl, by decide⟩

theorem witness_dates : threeMonthsAfter witness.decisionFinal = ⟨2024, 6, 1⟩ ∧ probationEnd witness = ⟨2024, 6, 5⟩ := by
  decide

/-- On 5 June the head must employ a candidate from a list that was kept only until 1 June: no conduct complies. -/
theorem defect : ImpossibleDuty replaceDuty :=
  ⟨witness, impossibleAt (witness_scope _) rfl (by decide)⟩

/-- The duty can be met where the employment is ended early in the probation (here on 20 May): the finding is about the
probation served whole, the length čl. 68 st. 1 prescribes. -/
theorem early_dismissal_meetable :
    ¬ ImpossibleDutyAt replaceDuty { witness with dismissed := some ⟨2024, 5, 20⟩ } := by
  intro ⟨_, h⟩
  refine h ⟨⟨2024, 5, 20⟩, true⟩ ⟨rfl, ⟨by decide, by decide, by decide⟩, ?_⟩
  intro d hd
  cases hd
  decide

/-- On the reading not taken, employing the next candidate on the last day of the probation complies. -/
theorem extending_reading_last_day : ¬ ImpossibleDutyAt (employFrom ListKeptExtending) witness := by
  intro ⟨_, h⟩
  refine h ⟨⟨2024, 6, 5⟩, true⟩ ⟨rfl, ⟨by decide, by decide⟩, ?_⟩
  intro d hd
  cases hd
  decide

/-- On that reading too the duty is impossible once the decision is made a day after the probation. -/
theorem extending_reading_later : ImpossibleDuty (employFrom ListKeptExtending) := by
  refine ⟨{ witness with dismissed := some ⟨2024, 6, 6⟩ }, Norm.applies_of_no_exceptions rfl
    ⟨rfl, rfl, rfl, by decide, _, rfl, by decide⟩, ?_⟩
  intro c ⟨_, ⟨_, h1⟩, h2⟩
  have h2 := h2 _ rfl
  have h3 : probationEnd { witness with dismissed := some ⟨2024, 6, 6⟩ } = ⟨2024, 6, 5⟩ := by decide
  rw [h3, Date.le_def] at h1
  rw [Date.le_def] at h2
  simp only [Date.key] at h1 h2
  omega

end BihLaw.Findings.Bih1446CrossCheck
