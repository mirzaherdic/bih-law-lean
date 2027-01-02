import BihLaw.Defects

/-!
# BIH-2719: unpaid remuneration for sessions held before the decree, payable on a request whose time had passed (FBiH decree 50/24 čl. 12, čl. 8, čl. 10 st. 1)

Formalized in MH-3079. Decree: 50/24, on the remuneration of the boards of the federal institutions of social protection, in force since 11. 7. 2024 (čl. 14; published on 3. 7. 2024).

* Čl. 12: 'Sve neisplaćene novčane naknade za rad u Nadzornom i upravnim odborima federalnih ustanova socijalne zaštite, isplatit će se u skladu s odredbama ove uredbe.'
* Čl. 8: 'Osnov za isplatu … predstavlja akt Vlade Federacije o njihovom imenovanju, kao i pravovremeno podnesen i dokumentiran zahtjev za isplatu predmetne novčane naknade.'
* Čl. 10 st. 1: 'U roku ne dužem od 15 dana od dana održane sjednice predsjednici … podnose zahtjev za isplatu novčane naknade za rad.'
* Čl. 9 st. 1 to 3: it is paid only for a month with a session, and to those who attended.
* Čl. 13: the earlier Odluka (82/19) ceases to apply. It is not in `corpus/`, so whether it asked for a request is not known.

**Readings** (`Reading`). No words say whether čl. 12 takes over the time limit.
* `.withTimeLimit` (the theorem): 'u skladu s odredbama ove uredbe' takes over čl. 8 and with it čl. 10 st. 1. For a session more than 15 days before the decree with no request by then, no later request is in time.
* `.withoutTimeLimit`: čl. 12 orders 'sve' arrears paid, and a time limit laid down for the sessions of the decree's own time cannot have run before it; then a request filed now will do (`no_defect_without_time_limit`).
  In favour: otherwise čl. 12 fails for most of what it is about. Against: it keeps cases, the recent sessions and those with an early request (`met_if_recent`, `met_if_requested`).
-/

namespace BihLaw.Findings.Bih2719

/-- Remuneration for a month of work on a board. Days are counted from the day the decree entered into force (day 0 = 11. 7. 2024). -/
structure Arrears where
  /-- The day of the session in that month. -/
  session : Int
  /-- The member was appointed by an act of the Government (čl. 8) and attended (čl. 9 st. 3). -/
  appointedAndPresent : Bool
  /-- Not paid when the decree entered into force. -/
  unpaid : Bool
  /-- A documented request had been filed before the decree, within 15 days of the session. -/
  requested : Bool

/-- What is done under the decree. -/
structure Conduct where
  paid : Bool
  /-- The day a documented request is filed, if one is. -/
  request : Option Int

inductive Reading where
  | withTimeLimit
  | withoutTimeLimit
  deriving DecidableEq, Repr

/-- A request in accordance with the decree, filed on a day it is in force. -/
def NewRequest (r : Reading) (s : Arrears) (c : Conduct) : Prop :=
  ∃ d, c.request = some d ∧ 0 ≤ d ∧ (r = .withTimeLimit → d ≤ s.session + 15)

def decreeSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o načinu i uslovima za isplatu novčane naknade za rad predsjednicima i članovima Nadzornog i upravnih odbora ustanova socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 50/24", article := "čl. 12, čl. 8, čl. 10 st. 1" }

/-- Čl. 12 with čl. 8, 9 and 10 st. 1 (quoted above). Conditions: unpaid remuneration for a session before the decree, of a member appointed by the Government who attended. Complying: it is paid on a request in time. -/
def payArrears (r : Reading) : Norm Arrears Conduct :=
  { source := decreeSource
    scope := fun s => s.unpaid = true ∧ s.session < 0 ∧ s.appointedAndPresent = true
    deontic := .duty fun s c => c.paid = true ∧ (s.requested = true ∨ NewRequest r s c) }

/-- Every session more than 15 days before the decree for which no request had been filed. -/
theorem impossible_when_late (s : Arrears) (hs : (payArrears .withTimeLimit).scope s) (hl : s.session + 15 < 0) (hr : s.requested = false) :
    ImpossibleDutyAt (payArrears .withTimeLimit) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c ⟨_, h⟩
  cases h with
  | inl h => exact Bool.noConfusion (hr.symm.trans h)
  | inr h =>
    obtain ⟨d, _, h0, h1⟩ := h
    have := h1 rfl
    omega

/-- A session on 13. 3. 2024, 120 days before the decree. -/
def witness : Arrears := { session := -120, appointedAndPresent := true, unpaid := true, requested := false }

/-- The witness in words: a board held a session in March 2024, the remuneration was not paid, and nobody had filed a request. Čl. 12 orders it paid in accordance with the decree, which needs a request filed by the end of
March 2024, before the decree existed. -/
theorem defect : ImpossibleDuty (payArrears .withTimeLimit) :=
  ⟨witness, impossible_when_late witness ⟨rfl, by decide, rfl⟩ (by decide) rfl⟩

/-! ## Controls -/

/-- If the time limit does not reach the arrears, a request filed now will do. -/
theorem no_defect_without_time_limit : ¬ ImpossibleDuty (payArrears .withoutTimeLimit) :=
  not_impossibleDuty_of_meetable (n := payArrears .withoutTimeLimit) rfl fun _ _ =>
    ⟨{ paid := true, request := some 0 }, rfl, Or.inr ⟨0, rfl, by decide, fun h => Reading.noConfusion h⟩⟩

/-- With the time limit, a session in the last 15 days before the decree can still be requested. -/
theorem met_if_recent (s : Arrears) (h : 0 ≤ s.session + 15) : ¬ ImpossibleDutyAt (payArrears .withTimeLimit) s :=
  fun hi => hi.2 { paid := true, request := some 0 } ⟨rfl, Or.inr ⟨0, rfl, by decide, fun _ => h⟩⟩

/-- So can one whose request had been filed in time before the decree. -/
theorem met_if_requested (s : Arrears) (h : s.requested = true) : ¬ ImpossibleDutyAt (payArrears .withTimeLimit) s :=
  fun hi => hi.2 { paid := true, request := none } ⟨rfl, Or.inl h⟩

end BihLaw.Findings.Bih2719
