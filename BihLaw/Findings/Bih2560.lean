import BihLaw.Defects

/-!
# BIH-2560: registering voluntary pension insurance within seven days of the day the decision sets, with the decision enclosed (čl. 6 st. 2, 10 st. 2), where the decision comes later

FBiH rulebook on applications for entry in the unified system of contributions (73/09 to 86/26; paragraphs by position). Formalized in MH-1897.

* Čl. 6 st. 2: 'Obveznik uplate doprinosa iz čl. 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, podnosi prijavu za upis u Jedinstveni sistem u
  nadležnoj ispostavi Porezne uprave u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju prava na osiguranje.'
* Čl. 10 st. 2: 'Dobrovoljni obveznik uplate doprinosa … za upis u Jedinstveni sistem podnosi nadležnoj ispostavi Porezne uprave sljedeće:
  1) prijavu za osiguranje (JS3110) i 2) rješenje Federalnog zavoda za penzijsko i invalidsko osiguranje i/ili nadležnog zavoda za zdravstveno
  osiguranje kojim se dozvoljava osiguranje na dobrovoljnoj osnovi'.
* Zakon o penzijskom i invalidskom osiguranju čl. 21 st. 1: 'Dobrovoljno osiguranje se obezbjeđuje počev od dana podnošenja zahtjeva za utvrđivanje
  statusa osiguranika u dobrovoljnom osiguranju.' St. 4: 'Status osiguranika u dobrovoljnom osiguranju utvrđuje nosilac osiguranja rješenjem.'
* Zakon o upravnom postupku čl. 216 st. 1 and 2: the institute has 30 or 60 days for the decision.

**Why it is impossible.** The day the decision sets is the day of the request, because the law leaves no other. The seven days run from it, and the
application consists of the form and the decision. A decision issued on the eighth day or later cannot be handed in within them
(`impossible_iff`). An authority that decides within its 30 days puts the person in that position.

**The reading.** 'Dan koji je određen rješenjem' is the day the decision sets for the insurance. If it were the day the decision is issued or served, the
duty could always be met (`meetable_if_from_decision`). The rulebook says so where it means that: 'od dana otpreme rješenja' (čl. 11 st. 2), 'od dana
pravosnažnosti rješenja' (čl. 12 st. 2, 13a st. 2).

**No way out in the text.** Čl. 8 gives 15 days to correct data that are 'netačni ili nepotpuni' in an application already filed. It neither extends the
time for filing nor lets the person file without the decision; the law wants applications complete (čl. 17 st. 2).
-/

namespace BihLaw.Findings.Bih2560

open BihLaw

/-- A request for voluntary pension insurance. Days are numbered from one common day. -/
structure Request where
  /-- the pension institute grants the insurance by its decision -/
  granted : Bool
  /-- the day of the request -/
  requested : Nat
  /-- days from the request to the issue of the decision -/
  waiting : Nat

/-- The day the decision is issued. -/
def Request.issued (s : Request) : Nat := s.requested + s.waiting

/-- The day the decision sets as the start of insurance: the day of the request (pension law čl. 21 st. 1). -/
def Request.daySet (s : Request) : Nat := s.requested

/-- What the person files, and when. -/
structure Application where
  day : Nat
  /-- the decision of the institute is enclosed -/
  withDecision : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
    article }

/-- A complete application in time: within seven days of `start` (čl. 6 st. 2), with the decision (čl. 10 st. 2 tač. 2), which can be enclosed only once
it has been issued (pension law čl. 21 st. 4). -/
def filed (start : Request → Nat) (s : Request) (c : Application) : Prop :=
  c.day ≤ start s + 7 ∧ c.withDecision = true ∧ (c.withDecision = true → s.issued ≤ c.day)

/-- Čl. 6 st. 2 with čl. 10 st. 2 (quoted above), for the voluntary payer of pension contributions.

Condition encoded: the insurance was granted. Before that there is no voluntary payer, and no day set by a decision. Persons who pay health insurance
themselves, also named in čl. 10, are outside the situation type: their start of insurance follows another law. -/
def register : Norm Request Application :=
  { source := src "čl. 6 st. 2", scope := fun s => s.granted = true, deontic := .duty (filed Request.daySet) }

/-- The duty is impossible exactly where the decision comes more than seven days after the request. -/
theorem impossible_iff (s : Request) (hg : s.granted = true) : ImpossibleDutyAt register s ↔ 7 < s.waiting := by
  constructor
  · intro h
    apply Nat.lt_of_not_le
    intro hw
    exact h.2 ⟨s.issued, true⟩ ⟨Nat.add_le_add_left hw _, rfl, fun _ => Nat.le_refl _⟩
  · intro hw
    refine ⟨Norm.applies_of_no_exceptions rfl hg, ?_⟩
    rintro c ⟨h1, h2, h3⟩
    have h4 := h3 h2
    simp only [Request.issued, Request.daySet] at h1 h4
    omega

/-- The witness: requested on 1 June, granted by a decision of 25 June, within the 30 days of the procedure law. -/
def witness : Request := { granted := true, requested := 1, waiting := 24 }

/-- No application meets the duty in the witness: the time ends on 8 June, the decision is of 25 June. -/
theorem defect : ImpossibleDuty register :=
  ⟨witness, (impossible_iff witness rfl).2 (by decide)⟩

/-- Control: a decision within seven days can be met. -/
theorem met_if_decided_in_time (s : Request) (hg : s.granted = true) (h : s.waiting ≤ 7) : ¬ ImpossibleDutyAt register s :=
  fun hi => absurd ((impossible_iff s hg).1 hi) (Nat.not_lt_of_le h)

/-- The reading not taken: seven days from the decision itself. -/
def registerFromDecision : Norm Request Application :=
  { register with deontic := .duty (filed Request.issued) }

theorem meetable_if_from_decision : ¬ ImpossibleDuty registerFromDecision :=
  not_impossibleDuty_of_meetable rfl fun s _ =>
    ⟨⟨s.issued, true⟩, Nat.le_add_right _ _, rfl, fun _ => Nat.le_refl _⟩

end BihLaw.Findings.Bih2560
