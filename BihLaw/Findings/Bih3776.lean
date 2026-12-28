import BihLaw.Defects

/-!
# BIH-3776 (rejected): a new Government within 50 days of the end of the old one's mandate (Ustav Republike Srpske čl. 94 st. 10), elected by an Assembly that has to be elected within 60 days (čl. 72 st. 5)

Formalized in MH-2657.

* Čl. 94 st. 10: 'Predsjednik Republike predlaže kandidata za predsjednika Vlade u roku od 10 dana od dana … prestanka mandata prethodnoj Vladi zbog raspuštanja ili skraćivanja mandata Narodne skupštine, a nova Vlada mora biti izabrana u roku od 40
  dana od dana predlaganja kandidata za predsjednika nove Vlade.'
* Čl. 72 st. 5: 'izbori za novu Narodnu skupštinu moraju se održati u roku od 60 dana od dana donošenja odluke o skraćivanju mandata'; st. 6: 'Skraćivanjem mandata Narodne skupštine prestaje i mandat Vlade.'
* Čl. 93 st. 2: the Government is elected by 'većina od ukupnog broja narodnih poslanika'; čl. 91 st. 2: after every constitution of a newly elected Assembly a new Government is elected.
* Izborni zakon BiH čl. 14.3 st. 3: at least 30 days from the call to the early election; čl. 5.32 st. 1: the results are confirmed 'u pravilu u roku od 30 dana' from the election.

**Why it is no impossible duty.** The 60 days are a last day for the election, not a right to wait until then against a shorter time limit elsewhere (as BIH-3765, BIH-1700, BIH-2295). Read together, čl. 72 and 94 ask for an election early enough for the
new Assembly to meet and elect the Government by day 50. Called on the day after the decision and held 30 days later, with the results confirmed within two weeks, it is. The 30 days for the results are a last day too. That is tight, and
the duty is meetable only because no text sets a minimum there. An election on the 60th day makes the duty fail, but the date is chosen, and any duty with a time limit fails when what has to come first is done too late.

**Readings not taken**, each proved below:
* the day of the election is given and the duty is tested only after that (`impossible_if_held_on_last_day`), the finding's claim;
* the results always take the full 30 days (`impossible_if_results_take_thirty`);
* 'predlaže Narodnoj skupštini kandidata' (čl. 80 st. 1 tač. 2) needs an Assembly in session on the day of the proposal (`impossible_if_proposal_needs_assembly`). Čl. 94 st. 10 itself has the ten days run from the end of a mandate 'zbog raspuštanja', so it
  reckons with a proposal made when there is no Assembly. The proposal can wait for the new one.
-/

namespace BihLaw.Findings.Bih3776

open BihLaw

/-- The Government's mandate has ended because the National Assembly shortened its term. Days are counted from that decision. -/
structure Ended where
  /-- the Assembly's term, and with it the Government's mandate, ended with the decision (čl. 72 st. 6) -/
  byShortening : Bool
  deriving Repr, DecidableEq

/-- The whole course of events, by day. -/
structure Course where
  proposed : Nat
  called : Nat
  held : Nat
  /-- the results are confirmed and the new Assembly sits -/
  sitting : Nat
  /-- the new Government is elected -/
  governed : Nat
  deriving Repr, DecidableEq

def src : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05", article := "čl. 94 st. 10" }

/-- What makes an election of the Government possible: a new Assembly, elected 30 to 60 days after the call and the decision, and then in session. The old one has no deputies any more. -/
def lawfulCourse (c : Course) : Prop :=
  1 ≤ c.called ∧ c.called + 30 ≤ c.held ∧ c.held ≤ 60 ∧ c.held < c.sitting ∧ c.sitting ≤ c.held + 30 ∧ c.sitting ≤ c.governed

/-- What čl. 94 st. 10 asks: a proposal within 10 days, the Government elected within 40 days of it. -/
def inTime (c : Course) : Prop := c.proposed ≤ 10 ∧ c.governed ≤ c.proposed + 40

/-- Čl. 94 st. 10 (quoted above). Condition: the mandate ended by the shortening. -/
def newGovernment : Norm Ended Course :=
  { source := src
    scope := fun s => s.byShortening = true
    deontic := .duty fun _ c => lawfulCourse c ∧ inTime c }

/-- Called on day 1, held on day 31, the Assembly sits on day 45; proposed on day 10, the Government is elected on day 50. -/
def course : Course := { proposed := 10, called := 1, held := 31, sitting := 45, governed := 50 }

theorem course_complies : lawfulCourse course ∧ inTime course := by
  unfold lawfulCourse inTime course; decide

/-- The rejection. -/
theorem not_impossible : ¬ ImpossibleDuty newGovernment :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨course, course_complies⟩

/-! ## The readings not taken -/

/-- The duty under a further premise on the course of events. -/
def under (P : Course → Prop) : Norm Ended Course :=
  { newGovernment with deontic := .duty fun _ c => lawfulCourse c ∧ inTime c ∧ P c }

theorem impossible_under {P : Course → Prop} (h : ∀ c, lawfulCourse c → inTime c → ¬ P c) : ImpossibleDuty (under P) :=
  ⟨⟨true⟩, Norm.applies_of_no_exceptions rfl rfl, fun c hc => h c hc.1 hc.2.1 hc.2.2⟩

/-- The election is held on the 60th day. -/
theorem impossible_if_held_on_last_day : ImpossibleDuty (under fun c => c.held = 60) :=
  impossible_under fun c h t hp => by
    obtain ⟨_, _, _, _, _, _⟩ := h
    obtain ⟨_, _⟩ := t
    have hp : c.held = 60 := hp
    omega

/-- More widely: an election on or after the 50th day comes too late. -/
theorem impossible_from_day_fifty : ImpossibleDuty (under fun c => 50 ≤ c.held) :=
  impossible_under fun c h t hp => by
    obtain ⟨_, _, _, _, _, _⟩ := h
    obtain ⟨_, _⟩ := t
    have hp : 50 ≤ c.held := hp
    omega

/-- The results always take 30 days. -/
theorem impossible_if_results_take_thirty : ImpossibleDuty (under fun c => c.held + 30 ≤ c.sitting) :=
  impossible_under fun c h t hp => by
    obtain ⟨_, _, _, _, _, _⟩ := h
    obtain ⟨_, _⟩ := t
    have hp : c.held + 30 ≤ c.sitting := hp
    omega

/-- The proposal can be made only to an Assembly in session. -/
theorem impossible_if_proposal_needs_assembly : ImpossibleDuty (under fun c => c.sitting ≤ c.proposed) :=
  impossible_under fun c h t hp => by
    obtain ⟨_, _, _, _, _, _⟩ := h
    obtain ⟨_, _⟩ := t
    have hp : c.sitting ≤ c.proposed := hp
    omega

end BihLaw.Findings.Bih3776
