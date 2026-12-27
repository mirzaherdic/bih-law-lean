import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-3710, cross-check (MH-2543)

Second formalization, written without reading `BihLaw.Findings.Bih3710` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-2543 and `corpus/rs/zakon-o-stecaju/`. The session had seen the
cross-check module of the same rule in the Brčko law (BIH-3693), as an example of the format.

**The texts** (Zakon o stečaju, Službeni glasnik Republike Srpske 16/16):

* čl. 126 st. 5: "Svaka strana dužna je da u roku od 15 dana od dana zaključivanja ugovora obavijesti drugu stranu da
  li namjerava odustati od ugovora, a ako to ne uradi, gubi pravo na odustanak od ugovora."
* čl. 126 st. 3: "Ako stečajni dužnik u vrijeme otvaranja stečajnog postupka nije stupio u posjed nepokretnosti,
  stečajni upravnik i druga strana mogu da odustanu od ugovora."
* čl. 126 st. 1 and its heading ("Stečajni dužnik kao zakupac"): the contract is a "Zakup nepokretnosti u koju je
  stečajni dužnik ušao kao zakupoprimac".
* čl. 15 tač. 7: "stečajni dužnik je pravno lice ili dužnik pojedinac nad kojim je otvoren i vodi se stečajni postupak".
* čl. 68 st. 1: "Stečajni sudija imenuje stečajnog upravnika rješenjem o otvaranju stečajnog postupka." The temporary
  trustee of the preliminary procedure (čl. 15 tač. 13) is another organ, whom st. 3 does not name.

**Meaning.** "Svaka strana" are the two whom st. 3 gives the right: the trustee and the other party. Each owes the other
a notice about using that right, within 15 days of the conclusion of the lease. The right, and the trustee who gives
or receives the notice, exist only from the opening. If the opening comes later than the 15 days, no notice is in time.

**Readings not taken**, on each of which the duty can be met: the 15 days run from the opening (probably what was
meant; čl. 119 st. 2 says so for the general right of choice, st. 5 does not), and a notice given in advance by the
parties to the lease, before anyone is bankrupt (the duty is about the right of st. 3, which nobody has then).
Čl. 119 (choice of performance) and čl. 127 (ban on termination for two reasons) write no exception to st. 5.
-/

namespace BihLaw.Findings.Bih3710CrossCheck

open BihLaw

/-- "Svaka strana": the two holders of the right of st. 3. -/
inductive Party where
  | trustee
  | landlord
  deriving DecidableEq

/-- One lease and one bankruptcy, seen from the party that owes the notice. Days are counted on one calendar. -/
structure Lease where
  party : Party
  /-- "zakup nepokretnosti" -/
  immovable : Bool
  /-- the bankrupt is the lessee ("kao zakupoprimac") -/
  bankruptIsLessee : Bool
  /-- "dan zaključivanja ugovora" -/
  concluded : Nat
  /-- the day bankruptcy is opened over the lessee -/
  opened : Nat
  /-- the lessee had taken possession when bankruptcy was opened -/
  possession : Bool

/-- The day on which the party tells the other whether it intends to withdraw; `none`: it does not. -/
structure Notice where
  day : Option Nat

/-- čl. 126 st. 3 with st. 1: the right to withdraw the notice of st. 5 is about. The lease exists at the opening. -/
def HasRight (s : Lease) : Prop :=
  s.immovable = true ∧ s.bankruptIsLessee = true ∧ s.concluded ≤ s.opened ∧ s.possession = false

/-- A notice given no earlier than `possible` and no later than the 15th day after `start` (the day of the event is not
counted). -/
def InTime (possible start : Lease → Nat) (s : Lease) (c : Notice) : Prop :=
  ∃ d, c.day = some d ∧ possible s ≤ d ∧ d ≤ start s + 15

/-- The duty of st. 5, by the first day a notice is possible and the day the 15 days run from. -/
def rule (possible start : Lease → Nat) : Norm Lease Notice :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o stečaju",
        gazette := "Službeni glasnik Republike Srpske 16/16", article := "čl. 126 st. 5" }
    scope := HasRight
    deontic := .duty (InTime possible start) }

/-- čl. 126 st. 5 as written: "u roku od 15 dana od dana zaključivanja ugovora". The notice is possible from the
opening: before it there is no right to withdraw (st. 3) and no trustee (čl. 68 st. 1). -/
def duty : Norm Lease Notice := rule Lease.opened Lease.concluded

/-- Under st. 5 the duty is impossible exactly where bankruptcy is opened after the 15 days. -/
theorem impossible_iff (s : Lease) (h : HasRight s) :
    ImpossibleDutyAt duty s ↔ s.concluded + 15 < s.opened := by
  constructor
  · intro hi
    apply Nat.lt_of_not_le
    intro hle
    exact hi.2 ⟨some s.opened⟩ ⟨s.opened, rfl, Nat.le_refl _, hle⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, ?_⟩
    intro c ⟨d, _, h1, h2⟩
    exact absurd (Nat.le_trans h1 h2) (Nat.not_le_of_lt hlt)

/-- A lease of business premises concluded on day 10, bankruptcy opened over the lessee on day 100, before it moved in. -/
def witness (p : Party) : Lease :=
  { party := p, immovable := true, bankruptIsLessee := true, concluded := 10, opened := 100, possession := false }

theorem impossible_for (p : Party) : ImpossibleDutyAt duty (witness p) :=
  (impossible_iff _ ⟨rfl, rfl, by show 10 ≤ 100; decide, rfl⟩).2 (by show 10 + 15 < 100; decide)

/-- The trustee appointed on day 100 had to give the notice by day 25. The case falls under st. 5: the bankrupt is
the lessee of an immovable it had not taken into possession when bankruptcy was opened. `impossible_for .landlord` is the same
for the other party. -/
theorem defect : ImpossibleDuty duty := ⟨witness .trustee, impossible_for .trustee⟩

/-- Control: bankruptcy opened within the 15 days; the duty can be met. -/
theorem possible_if_opened_in_time (s : Lease) (h : HasRight s) (ht : s.opened ≤ s.concluded + 15) :
    ¬ ImpossibleDutyAt duty s :=
  fun hi => absurd ((impossible_iff s h).1 hi) (Nat.not_lt_of_le ht)

/-- Control, reading not taken: 15 days from the opening. -/
theorem possible_from_opening : ¬ ImpossibleDuty (rule Lease.opened Lease.opened) :=
  not_impossibleDuty_of_meetable (compliant := InTime Lease.opened Lease.opened) rfl
    fun s _ => ⟨⟨some s.opened⟩, s.opened, rfl, Nat.le_refl _, Nat.le_add_right _ _⟩

/-- Control, reading not taken: a notice in advance, before any bankruptcy. -/
theorem possible_in_advance : ¬ ImpossibleDuty (rule Lease.concluded Lease.concluded) :=
  not_impossibleDuty_of_meetable (compliant := InTime Lease.concluded Lease.concluded) rfl
    fun s _ => ⟨⟨some s.concluded⟩, s.concluded, rfl, Nat.le_refl _, Nat.le_add_right _ _⟩

end BihLaw.Findings.Bih3710CrossCheck
