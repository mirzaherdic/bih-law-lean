import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-3827, cross-check (MH-3700)

Second formalization, written without reading `BihLaw.Findings.Bih3827` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3700 and the text in `corpus/brcko/zakon-o-zastiti-lica-s-mentalnim-poremecajima/`.

**The articles read** (Zakon o zaštiti lica s mentalnim poremećajima):

* čl. 3 tač. o: 'Prisilni smještaj je smještaj lica s težim mentalnim poremećajima u zdravstvenoj ustanovi bez njegovog
  pristanka … uz uslove i po postupku iz poglavlja IV ovog zakona'.
* čl. 23 st. 12: the court rules whether the person 'može i dalje zadržavati'.
* čl. 24 st. 1: 'Ako sud odluči da se zadržano lice smjesti u zdravstvenu ustanovu odredit će i vrijeme trajanja
  prisilnog smještaja koje ne može biti duže od šest mjeseci.'
* čl. 25: the duty; an extension too 'ne može biti duži od šest mjeseci', so the same happens with a short extension.
* čl. 29 st. 3: the person is released 'odmah nakon isteka vremena', so without a ruling the stay cannot go on.
* No article sets a shortest time or another limit for short placements. Zakon o vanparničnom postupku Brčko
  distrikta čl. 52 has the same duty with 30 days, so it gives no way out.

**What complying means.** The proposal is an act done on a day. It asks to prolong the time 'određenog u rješenju
suda', so it cannot be made before the ruling that sets that time, nor before the institution has found that the
person must stay (the condition of the duty). And it must fall where the words '7 dana prije isteka' put it.

**The reading.** Those words can be taken in three ways (`Reading`), and the act has no clause that says which:

* `onThatDay`: on the 7th day before the end;
* `atLatest`: on that day or earlier, the usual sense of a time limit that leaves the court time to rule before the
  end (čl. 26 st. 2: the court must rule 'najkasnije do isteka prethodno određenog trajanja');
* `withinLast`: at some time in the last 7 days. The act's own fine for a breach of this article speaks so, with the same
  number: 'u roku od 7 dana prije isteka trajanja prisilnog smještaja ne zatraži od suda donošenje rješenja o
  produženom prisilnom smještaju lica, suprotno članu 25 ovog zakona' (čl. 41 tač. i).

**Result.** On `onThatDay` and `atLatest` the duty is impossible whenever the time set ends less than 7 days after
the ruling (`impossible_of_short`), whatever day the institution makes its finding. On `withinLast` every case can
be met (`within_last_meetable`, `not_impossible_within_last`), the witness included. So the defect rests on the
reading.
-/

namespace BihLaw.Findings.Bih3827CrossCheck

open BihLaw

/-- Where '7 dana prije isteka toga vremena' puts the proposal. -/
inductive Reading where
  | onThatDay | atLatest | withinLast
  deriving Repr, DecidableEq

/-- An involuntary placement. Days are counted on one calendar. -/
structure Placement where
  /-- The person has severe mental disturbances (the definition of 'prisilni smještaj'). -/
  severeDisturbance : Bool
  /-- Placed without the consent of the person (or of the legal representative). -/
  withoutConsent : Bool
  /-- A court ruled that the person stays, and set the time. -/
  orderedByCourt : Bool
  /-- The day of the ruling. -/
  rulingDay : Nat
  /-- The day from which the time set runs; the act does not say which. -/
  startDay : Nat
  /-- The time set, in days. -/
  length : Nat
  /-- How many days six months from `startDay` have (181 to 184). -/
  sixMonths : Nat
  /-- The day on which the institution finds that the person must stay after the end. -/
  findingDay : Nat
  deriving Repr, DecidableEq

/-- The day on which the time set ends. -/
def Placement.endDay (s : Placement) : Nat := s.startDay + s.length

/-- The proposal to the court, by the day it is made. -/
structure Proposal where
  day : Nat
  deriving Repr, DecidableEq

/-- čl. 24 st. 1: the court sets the time, 'koje ne može biti duže od šest mjeseci'. An upper limit only: the act sets no
shortest time. -/
def CourtMaySet (s : Placement) : Prop :=
  0 < s.length ∧ s.length ≤ s.sixMonths ∧ 181 ≤ s.sixMonths ∧ s.sixMonths ≤ 184

/-- The time limit of čl. 25 on each reading. -/
def InTime (r : Reading) (s : Placement) (p : Proposal) : Prop :=
  match r with
  | .onThatDay => p.day + 7 = s.endDay
  | .atLatest => p.day + 7 ≤ s.endDay
  | .withinLast => s.endDay ≤ p.day + 7 ∧ p.day < s.endDay

/-- A proposal to prolong this placement: made after (or on the day of) the ruling and the finding, and in time. -/
def Compliant (r : Reading) (s : Placement) (p : Proposal) : Prop :=
  s.rulingDay ≤ p.day ∧ s.findingDay ≤ p.day ∧ InTime r s p

def src : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o zaštiti lica s mentalnim poremećajima"
    gazette := "Službeni glasnik Brčko distrikta BiH 12/06"
    article := "čl. 25" }

/-- čl. 25: 'Ako zdravstvena ustanova utvrdi da prisilno smješteno lice treba ostati smješteno i nakon isteka trajanja
prisilnog smještaja određenog u rješenju suda, dužna je da 7 dana prije isteka toga vremena predloži sudu donošenje
rješenja o produženju prisilnog smještaja koji ne može biti duži od šest mjeseci.'

Conditions: an involuntary placement (without consent, by the court's ruling, of a person with severe disturbances)
for a time the court may set; the institution has found, while that time runs, that the person must stay after its
end. No article of the act makes an exception. -/
def duty (r : Reading) : Norm Placement Proposal :=
  { source := src
    scope := fun s => s.severeDisturbance = true ∧ s.withoutConsent = true ∧ s.orderedByCourt = true ∧
      CourtMaySet s ∧ s.rulingDay ≤ s.findingDay ∧ s.findingDay < s.endDay
    deontic := .duty (Compliant r) }

/-- Every placement that ends less than 7 days after its ruling is a case, whatever day the finding is made. -/
theorem impossible_of_short (r : Reading) (hr : r ≠ .withinLast) (s : Placement) (ha : (duty r).applies s)
    (hs : s.endDay < s.rulingDay + 7) : ImpossibleDutyAt (duty r) s := by
  refine ⟨ha, ?_⟩
  intro p ⟨h1, _, h3⟩
  cases r with
  | withinLast => exact hr rfl
  | onThatDay => simp only [InTime] at h3; omega
  | atLatest => simp only [InTime] at h3; omega

/-- The court orders placement for 5 days on day 100; after three days the institution finds that the person must
stay longer. The 7th day before the end is day 98, before the ruling. -/
def witness : Placement :=
  { severeDisturbance := true, withoutConsent := true, orderedByCourt := true, rulingDay := 100, startDay := 100,
    length := 5, sixMonths := 181, findingDay := 103 }

theorem witness_applies (r : Reading) : (duty r).applies witness :=
  ⟨⟨rfl, rfl, rfl, by unfold CourtMaySet; decide, by decide, by decide⟩, fun _ he => nomatch he⟩

/-- **The defect**, on the reading 'at the latest on the 7th day before the end'. Witness: `witness`; it is an
involuntary placement for a time the court may set, and the institution has made the finding while it runs. -/
theorem defect : ImpossibleDuty (duty .atLatest) :=
  ⟨witness, impossible_of_short _ (by decide) _ (witness_applies _) (by decide)⟩

/-- The same on the reading 'on that very day'. -/
theorem defect_on_that_day : ImpossibleDuty (duty .onThatDay) :=
  ⟨witness, impossible_of_short _ (by decide) _ (witness_applies _) (by decide)⟩

/-- Control: a placement with 7 days or more left when the finding is made can be met on every reading, so the defect
comes from the short time and not from the model. -/
theorem long_enough_meetable (r : Reading) (s : Placement) (ha : (duty r).applies s)
    (hl : s.findingDay + 7 ≤ s.endDay) : ∃ p, Compliant r s p := by
  obtain ⟨⟨_, _, _, _, h5, _⟩, _⟩ := ha
  refine ⟨⟨s.endDay - 7⟩, ?_, ?_, ?_⟩
  · show s.rulingDay ≤ s.endDay - 7
    omega
  · show s.findingDay ≤ s.endDay - 7
    omega
  · cases r <;> simp only [InTime] <;> omega

/-- Control: on the reading 'within the last 7 days' every case of the duty can be met. -/
theorem within_last_meetable (s : Placement) (ha : (duty .withinLast).applies s) :
    ∃ p, Compliant .withinLast s p := by
  obtain ⟨⟨_, _, _, _, h5, h6⟩, _⟩ := ha
  refine ⟨⟨s.endDay - 1⟩, ?_, ?_, ?_⟩
  · show s.rulingDay ≤ s.endDay - 1
    omega
  · show s.findingDay ≤ s.endDay - 1
    omega
  · simp only [InTime]
    omega

/-- So on that reading there is no impossible duty. -/
theorem not_impossible_within_last : ¬ ImpossibleDuty (duty .withinLast) :=
  not_impossibleDuty_of_meetable rfl within_last_meetable

end BihLaw.Findings.Bih3827CrossCheck
