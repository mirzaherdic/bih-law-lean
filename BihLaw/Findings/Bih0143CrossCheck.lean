import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0143, cross-check (MH-373)

Second formalization, written without reading `BihLaw.Findings.Bih0143` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-373 and the text in
`corpus/brcko/zakon-o-radu-brcko-distrikta-bosne-i-hercegovine/` (the official consolidated text).

**The texts** (Zakon o radu Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH
12/25, prečišćeni tekst: 34/19, 2/21, 6/21, 15/22):

* čl. 65 st. 2: "Poslodavac je dužan pisanom odlukom obavijestiti radnika o trajanju godišnjeg odmora
  i periodu njegovog korištenja najkasnije do 30. maja tekuće godine."
* čl. 2 tač. b: "„radnik” je fizičko lice koje je zaposleno kod poslodavca na osnovu ugovora o radu,
  odnosno drugog ugovora …"; tač. c: "„radni odnos” je odnos između poslodavca i radnika, koji se
  zasniva zaključivanjem ugovora o radu i stupanjem radnika na rad;"
* čl. 61 st. 1: "Za svaku kalendarsku godinu radnik ima pravo na plaćeni godišnji odmor …"; čl. 62
  st. 1: a worker employed for the first time (or after a break of more than 15 working days)
  acquires the right to use annual leave after six months of uninterrupted work; st. 3: "Do trenutka
  dok radnik ne ostvari pravo na godišnji odmor u skladu sa stavom 1 ovog člana, ima pravo na najmanje
  jedan dan godišnjeg odmora za svaki navršeni mjesec dana rada u toj kalendarskoj godini."
* čl. 63 st. 1: "Trajanje godišnjeg odmora uređuje se općim aktom ili ugovorom o radu."
* čl. 173 st. 1 tač. aaa: the employer is fined if it "ne donese pisanu odluku u skladu s članom 65
  stavom 2 ovog zakona".

**The impossible duty.** A person concludes a contract of employment with an employer and starts work
on 1 July of a common year (day 182). From then on the person is the employer's worker (čl. 2 tač. b,
c), and has annual leave for that year: at least one day for each completed month of work in it
(čl. 62 st. 3), six days by the end of December. čl. 65 st. 2 obliges the employer to inform "the
worker" of the leave's length and period by a written decision no later than 30 May of the current
year (day 150). On every day up to 30 May the person was not the employer's worker and had no
contract from which the length of leave follows (čl. 63 st. 1), so no decision can inform the worker
by then; every decision that can inform the worker comes after the deadline (`defect`). The same
holds for every worker whose contract or start of work is after 30 May (`impossible_after`); a
worker employed by 30 May can be informed in time (`possible_by_deadline`).

**Readings.**

* *Whom the duty covers.* "obavijestiti radnika" is unrestricted: the article does not limit itself
  to workers employed on 30 May, and čl. 61 st. 1 and čl. 62 st. 3 give a worker who starts later in
  the year annual leave for that year. The duty is read as covering every worker who has annual leave
  for the current year. Read as covering only workers employed by 30 May, the duty would not be
  impossible: it would simply say nothing about later workers (a silence, not this defect). The
  claim and this module take the first reading, which is the text's.
* *What informing needs.* The decision must reach the person as the employer's worker: before the
  contract and the start of work (čl. 2 tač. c) there is no employment relationship, and before the
  contract no length of leave (čl. 63 st. 1: set by the general act or the contract of employment)
  that a decision could state. The compliance condition so requires the decision day to be no later
  than the deadline **and** on or after both the contract day and the start day (`WorkerOn`). The
  witness has contract and start on the same day, so the result does not depend on which of the two
  is decisive.
* *Days.* Days of the year from 1 January = day 1. 30 May is day 150 in a common year and day 151
  in a leap year (`deadline`).
* *Exceptions.* None in the act; čl. 1 ("ako posebnim zakonom nije drugačije određeno") yields to a
  special law outside this act, not part of this formalization. čl. 65 st. 3 (a general act or the
  contract may regulate the manner of using leave) does not touch the deadline.
-/

namespace BihLaw.Findings.Bih0143CrossCheck

open BihLaw

/-- A person and an employer in one calendar year (the "tekuća godina"). -/
structure Situation where
  /-- the year is a leap year -/
  leap : Bool
  /-- the day of the year (1 January = 1) the contract of employment is concluded -/
  contractDay : Nat
  /-- the day of the year the person starts work ("stupanje na rad") -/
  startDay : Nat
  /-- days of annual leave the worker has for the year (čl. 61, čl. 62 st. 3) -/
  leaveDays : Nat

/-- The last day of the year. -/
def Situation.yearEnd (s : Situation) : Nat := if s.leap then 366 else 365

/-- 30 May of the current year, as a day of the year. -/
def Situation.deadline (s : Situation) : Nat := if s.leap then 151 else 150

/-- On day `d` the person is the employer's worker: the contract is concluded and the person has
started work (čl. 2 tač. b, c). -/
def WorkerOn (s : Situation) (d : Nat) : Prop := s.contractDay ≤ d ∧ s.startDay ≤ d

/-- The employer's written decision on annual leave. -/
structure Decision where
  written : Bool
  /-- states the length of annual leave -/
  statesLength : Bool
  /-- states the period of its use -/
  statesPeriod : Bool
  /-- the day of the year the decision informs the worker -/
  day : Nat

def zor (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)",
    article }

/-- čl. 65 st. 2 complied with: a written decision ("pisanom odlukom") stating the length of leave and
the period of its use ("o trajanju godišnjeg odmora i periodu njegovog korištenja") informs the
worker no later than 30 May ("najkasnije do 30. maja tekuće godine"), on a day the person is the
employer's worker (čl. 2 tač. b, c; čl. 63 st. 1). -/
def Compliant (s : Situation) (c : Decision) : Prop :=
  c.written = true ∧ c.statesLength = true ∧ c.statesPeriod = true ∧
    c.day ≤ s.deadline ∧ WorkerOn s c.day

/-- čl. 65 st. 2: the employer must inform "radnika", a worker of the employer in the current year
(employed and started by the year's end, čl. 2 tač. b, c) who has annual leave for that year
(čl. 61 st. 1, čl. 62 st. 3). -/
def informSt2 : Norm Situation Decision :=
  { source := zor "čl. 65 st. 2"
    scope := fun s => s.contractDay ≤ s.yearEnd ∧ s.startDay ≤ s.yearEnd ∧ 1 ≤ s.leaveDays
    deontic := .duty Compliant }

/-- The witness: a common year, contract and start of work on 1 July (day 182), six days of leave
(čl. 62 st. 3: July to December, six completed months). -/
def witness : Situation := ⟨false, 182, 182, 6⟩

/-- A worker employed from 1 July: čl. 65 st. 2 governs, and no decision can inform the worker by
30 May, when the person was not yet the employer's worker. -/
theorem defect : ImpossibleDuty informSt2 :=
  (impossibleDuty_iff (n := informSt2) rfl).2
    ⟨witness, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, by decide⟩,
      fun c ⟨_, _, _, hd, hw, _⟩ => by
        simp only [witness, Situation.deadline] at hd hw
        simp at hd
        omega⟩

/-- The same for every worker with leave whose contract is concluded after 30 May (in the year). -/
theorem impossible_after (s : Situation) (hin : informSt2.scope s) (hlate : s.deadline < s.contractDay) :
    ImpossibleDutyAt informSt2 s :=
  ⟨Norm.applies_of_no_exceptions rfl hin, fun c ⟨_, _, _, hd, hw, _⟩ => by omega⟩

/-- A worker employed and at work by 30 May can be informed in time: a decision on the later of the
contract and start days complies. -/
theorem possible_by_deadline (s : Situation) (hc : s.contractDay ≤ s.deadline)
    (hs : s.startDay ≤ s.deadline) :
    Compliant s ⟨true, true, true, max s.contractDay s.startDay⟩ :=
  ⟨rfl, rfl, rfl, Nat.max_le.2 ⟨hc, hs⟩, Nat.le_max_left _ _, Nat.le_max_right _ _⟩

end BihLaw.Findings.Bih0143CrossCheck
