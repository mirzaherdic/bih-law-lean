import BihLaw.Defects

/-!
# BIH-1426, cross-check (MH-1346)

Written from the claim and the text in `corpus/` alone. Zakon o državnoj službi u Unsko-sanskom kantonu (Službeni
glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25): when a namještenik is dismissed for an unsatisfactory grade on
probation, čl. 78 st. 5 has the head of the body admit the next candidate from the reserve list of čl. 77 st. 4.

What the act makes possible, and where it says so:

* The probation 'traje tri mjeseca' (čl. 78 st. 1) and the employee 'stupa na posao nakon što rješenje o prijemu u
  radni odnos postane konačno' (čl. 77 st. 3): it cannot begin before the decision is final.
* The reserve list 'se čuva tri mjeseca od dana konačnosti rješenja o prijemu namještenika, a najduže do isteka
  probnog rada' (čl. 77 st. 4). 'A najduže' is read as a cap: the list ends at the earlier of the two days. The other
  reading, that the keeping may stretch to the end of the probation, is proved to give the same result
  (`defect_longerKeeping`).
* The duty arises 'u slučaju kada se donese rješenje o prestanku radnog odnosa': no admission before that decision.

Readings, stated:

* A list no longer kept is no list to admit from: čl. 78 st. 5 sends to the list 'iz člana 77. stav (4)', which has
  the time limit in the same sentence that makes it.
* The scope of the duty does not require that the probation was served to its end; čl. 78 st. 4 does not say when the
  grade is given. A dismissal while the list is still kept can be followed by an admission (`early_meetable`); the
  duty is impossible in the ordinary case, a probation of the length čl. 78 st. 1 fixes.

Days are numbers that keep the calendar's order: `date y m d = 372 y + 31 (m - 1) + (d - 1)`. A period of three months
ends on the same day of the month three months later, so it adds 93. Where that month lacks the day, the number falls
between its last day and the first of the next month, so the order stays right.
-/

namespace BihLaw.Findings.Bih1426CrossCheck

open BihLaw

/-- A calendar date as an order-preserving number. -/
def date (y m d : Nat) : Nat := 372 * y + 31 * (m - 1) + (d - 1)

/-- 'tri mjeseca' -/
def threeMonths : Nat := 93

theorem threeMonths_example : date 2026 3 1 + threeMonths = date 2026 6 1 := by decide

/-- An admission of a namještenik and what became of the probation. The two proof fields are what čl. 77 st. 3 and
the order of events impose on every such case. -/
structure Case where
  /-- the body is an 'organ državne službe' (čl. 1, 93) -/
  governedBody : Bool
  /-- 'Namještenici koji se primaju u radni odnos putem javnog oglasa' (čl. 78 st. 1) -/
  admittedByPublicNotice : Bool
  /-- the day the decision on admission became final -/
  finalDay : Nat
  /-- the day the employee started work and the probation -/
  startDay : Nat
  /-- čl. 77 st. 3: 'stupa na posao nakon što rješenje … postane konačno' -/
  startsAfterFinal : finalDay ≤ startDay
  /-- the grade is 'ne zadovoljava' (čl. 78 st. 3, 4) -/
  unsatisfactory : Bool
  /-- a decision ending the employment for that grade was made (čl. 78 st. 4) -/
  dismissed : Bool
  /-- the day of that decision -/
  dismissalDay : Nat
  /-- it follows the start of the probation -/
  dismissedAfterStart : startDay ≤ dismissalDay
  /-- candidates of the notice who met every condition and were not admitted -/
  reserveCandidates : Nat

/-- čl. 78 st. 1: 'probnog rada koji traje tri mjeseca' -/
def Case.probationEnd (s : Case) : Nat := s.startDay + threeMonths

/-- čl. 77 st. 4: 'ta lista se čuva tri mjeseca od dana konačnosti rješenja o prijemu namještenika, a najduže do isteka
probnog rada' -/
def Case.listEnd (s : Case) : Nat := min (s.finalDay + threeMonths) s.probationEnd

/-- The other reading of 'a najduže do isteka probnog rada': the list may be kept until the probation ends. -/
def Case.listEndLonger (s : Case) : Nat := max (s.finalDay + threeMonths) s.probationEnd

/-- What the head of the body does about the post. -/
structure Conduct where
  /-- admits somebody to the post -/
  admits : Bool
  /-- the day of the admission -/
  day : Nat
  /-- place of the person admitted on the reserve list, from 1; 0 = not on it -/
  reservePlace : Nat

/-- Complying when the list is kept until `keptTo s`: an admission, not before the dismissal ('u slučaju kada se donese
rješenje'), of the first ('sljedećeg najuspješnijeg') candidate on the list, while there is a list. -/
def Compliant (keptTo : Case → Nat) (s : Case) (c : Conduct) : Prop :=
  c.admits = true ∧ s.dismissalDay ≤ c.day ∧ c.reservePlace = 1 ∧ 1 ≤ s.reserveCandidates ∧ c.day ≤ keptTo s

/-- Čl. 78 st. 5: 'U slučaju kada se donese rješenje o prestanku radnog odnosa namješteniku iz razloga utvrđenih u
stavu (4) ovog člana, rukovodilac organa državne službe prima u radni odnos sljedećeg najuspješnijeg kandidata sa
rezervne liste iz člana 77. stav (4) ovog Zakona, s tim da kandidat postavljen na to radno mjesto, podliježe obavezi
probnog rada iz stava (1) ovog člana.' No exception is written. In force 16. 8. 2017. -/
def dutyWith (keptTo : Case → Nat) : Norm Case Conduct :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .law
        act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
        gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25"
        article := "čl. 78 st. 5" }
    enacted := 20170816
    scope := fun s => s.governedBody = true ∧ s.admittedByPublicNotice = true ∧ s.unsatisfactory = true ∧
      s.dismissed = true
    deontic := .duty (Compliant keptTo) }

/-- The duty, with the list kept as čl. 77 st. 4 is read here. -/
def admitNext : Norm Case Conduct := dutyWith Case.listEnd

/-- Whatever the dates: once the probation has run its three months, the list is gone and no conduct complies. -/
theorem impossible_after_probation (s : Case) (hs : admitNext.scope s) (hserved : s.probationEnd < s.dismissalDay) :
    ImpossibleDutyAt admitNext s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c ⟨_, h1, _, _, h2⟩
  have := Nat.min_le_right (s.finalDay + threeMonths) s.probationEnd
  unfold Case.listEnd at h2
  omega

/-- Final on 1 March 2026, work from 5 March, the probation served to 5 June, dismissal for an unsatisfactory grade on
8 June; two candidates on the reserve list. -/
def witness : Case :=
  { governedBody := true, admittedByPublicNotice := true
    finalDay := date 2026 3 1, startDay := date 2026 3 5, startsAfterFinal := by decide
    unsatisfactory := true, dismissed := true, dismissalDay := date 2026 6 8, dismissedAfterStart := by decide
    reserveCandidates := 2 }

theorem witness_dates : witness.listEnd = date 2026 6 1 ∧ witness.probationEnd = date 2026 6 5 := by decide

/-- **Witness** `witness`: on 8 June čl. 78 st. 5 asks for the next candidate from a list that čl. 77 st. 4 kept only
to 1 June, so there is nobody to admit from it, although two candidates stood on it. -/
theorem defect : ImpossibleDuty admitNext :=
  ⟨witness, impossible_after_probation witness ⟨rfl, rfl, rfl, rfl⟩ (by decide)⟩

/-- The result does not rest on reading 'a najduže' as a cap: kept to the end of the probation, the list is still gone
on 8 June. -/
theorem defect_longerKeeping : ImpossibleDuty (dutyWith Case.listEndLonger) := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨_, h1, _, _, h2⟩
  have e1 : witness.dismissalDay = date 2026 6 8 := rfl
  have e2 : witness.listEndLonger = date 2026 6 5 := by decide
  rw [e1] at h1
  rw [e2] at h2
  exact absurd (Nat.le_trans h1 h2) (by decide)

/-- Control: a dismissal while the list is kept and has a candidate can be followed by the admission asked for. The
compliance condition is not false by fiat. -/
theorem early_meetable (s : Case) (hc : 1 ≤ s.reserveCandidates) (hd : s.dismissalDay ≤ s.listEnd) :
    ¬ ImpossibleDutyAt admitNext s :=
  fun h => h.2 ⟨true, s.dismissalDay, 1⟩ ⟨rfl, Nat.le_refl _, rfl, hc, hd⟩

end BihLaw.Findings.Bih1426CrossCheck
