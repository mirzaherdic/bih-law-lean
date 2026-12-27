import BihLaw.Defects

/-!
# BIH-3710: the 15 days to withdraw from a lease run from its conclusion (RS Zakon o stečaju čl. 126 st. 5)

Formalized in MH-2461 from the text of Službeni glasnik Republike Srpske 16/16 (not amended).

* Čl. 126 st. 3: 'Ako stečajni dužnik u vrijeme otvaranja stečajnog postupka nije stupio u posjed nepokretnosti, stečajni upravnik i druga strana mogu da odustanu od ugovora.'
* Čl. 126 st. 5: 'Svaka strana dužna je da u roku od 15 dana od dana zaključivanja ugovora obavijesti drugu stranu da li namjerava odustati od ugovora, a ako to ne uradi, gubi
  pravo na odustanak od ugovora.'
* Čl. 68 st. 1: 'Stečajni sudija imenuje stečajnog upravnika rješenjem o otvaranju stečajnog postupka.'
* Čl. 14 st. 3: 'ne može se tražiti vraćanje u pređašnje stanje'. So a missed period is not reopened.
* Čl. 119 st. 2, for the trustee's general choice: 'u roku 15 dana od dana otvaranja stečajnog postupka'. The law counts from the opening where it says so.

Modelling choices.
* **Who is bound**: 'svaka strana', the two who may withdraw under st. 3: the trustee and the lessor.
* **When a notice can be given**: from the opening. The trustee is appointed only then (čl. 68 st. 1), and the right of both depends on who had possession at that moment (st. 3).
  For the lessor, who exists earlier, this is an inference: `lessor_meets_if_early_notice_counts` gives the other reading.
* **No limit to leases whose 15 days still run at the opening.** St. 5 says 'svaka strana dužna je' and names no such group, and its second half takes the right away from whoever
  misses the period, which presupposes that the duty bound them. With the limit the duty can always be met (`met_if_limited_to_running_periods`), but then nothing would limit in time the
  withdrawal from older leases (`older_leases_left_without_a_period`), or, if the loss still reached them, their right would never exist: st. 3 makes no such difference.
* **'Dužna je'** is read as a duty. Read as a mere condition of the right, the effect is the same (`right_lost_before_it_arises`).
* The temporary trustee of the preliminary procedure (čl. 56, 57) is not named in st. 3.
-/

namespace BihLaw.Findings.Bih3710

open BihLaw

/-- The two who may withdraw under čl. 126 st. 3. -/
inductive Side where
  | trustee
  | lessor
  deriving Repr, DecidableEq

/-- A lease of real property that the later bankrupt concluded as lessee. Days are counted on one calendar. -/
structure Lease where
  /-- 'dan zaključivanja ugovora' -/
  concluded : Nat
  /-- the opening of bankruptcy over the lessee -/
  opened : Nat
  /-- the lessee had taken possession by the opening -/
  inPossession : Bool
  /-- the side whose duty is judged -/
  side : Side
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o stečaju",
    gazette := "Službeni glasnik Republike Srpske 16/16", article }

/-- čl. 126 st. 5 with st. 3 (quoted above). Conditions: the lease was concluded before the opening and the lessee had not taken possession at the opening.
The conduct is the day of the notice: not before the opening, and by the 15th day after the conclusion of the lease. -/
def giveNotice : Norm Lease Nat :=
  { source := src "čl. 126 st. 5"
    scope := fun s => s.concluded ≤ s.opened ∧ s.inPossession = false
    deontic := .duty fun s day => s.opened ≤ day ∧ day ≤ s.concluded + 15 }

/-- Where the duty governs, it cannot be met exactly when bankruptcy opens more than 15 days after the conclusion of the lease. -/
theorem impossible_iff (s : Lease) (h : giveNotice.scope s) :
    ImpossibleDutyAt giveNotice s ↔ s.concluded + 15 < s.opened := by
  constructor
  · intro hi
    exact Nat.lt_of_not_le fun hle => hi.2 s.opened ⟨Nat.le_refl _, hle⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, fun day hc => ?_⟩
    have hc : s.opened ≤ day ∧ day ≤ s.concluded + 15 := hc
    omega

/-- Day 0 is 1 March, day 62 is 2 May. -/
def witness (side : Side) : Lease := { concluded := 0, opened := 62, inPossession := false, side }

theorem defect_each_side (side : Side) : ImpossibleDutyAt giveNotice (witness side) :=
  (impossible_iff _ ⟨Nat.zero_le _, rfl⟩).2 (by simp [witness])

/-- The lease is concluded on 1 March, bankruptcy over the lessee opens on 2 May, and the lessee has not moved in. The trustee may withdraw under st. 3, but had to give notice by
16 March, before being appointed. -/
theorem defect : ImpossibleDuty giveNotice :=
  ⟨witness .trustee, defect_each_side .trustee⟩

/-! ## Controls and other readings -/

/-- St. 5 limited to leases whose 15 days still run at the opening: the reading not taken. -/
def limited : Norm Lease Nat :=
  { giveNotice with scope := fun s => giveNotice.scope s ∧ s.opened ≤ s.concluded + 15 }

theorem met_if_limited_to_running_periods : ¬ ImpossibleDuty limited :=
  not_impossibleDuty_of_meetable rfl fun s h => ⟨s.opened, Nat.le_refl _, h.1.2⟩

/-- On that reading the older lease, which st. 3 covers in the same words, falls outside st. 5. -/
theorem older_leases_left_without_a_period (side : Side) : ¬ limited.applies (witness side) := by
  intro h
  have h : 62 ≤ 0 + 15 := h.1.2
  omega

/-- The repaired rule: 15 days from the opening, as čl. 119 st. 2 counts. It can always be met. -/
def noticeFromOpening : Norm Lease Nat :=
  { giveNotice with deontic := .duty fun s day => s.opened ≤ day ∧ day ≤ s.opened + 15 }

theorem repaired : ¬ ImpossibleDuty noticeFromOpening :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨s.opened, Nat.le_refl _, Nat.le_add_right _ _⟩

/-- St. 5 read as a mere condition of the right: usable on `day` only from the opening and only by a notice within the 15 days. -/
def rightUsable (s : Lease) (day : Nat) : Prop := s.opened ≤ day ∧ day ≤ s.concluded + 15

theorem right_lost_before_it_arises (side : Side) (day : Nat) : ¬ rightUsable (witness side) day := by
  intro h
  have h : 62 ≤ day ∧ day ≤ 0 + 15 := h
  omega

/-- The other reading for the lessor: a notice given before any bankruptcy, for the case that one is opened, counts. The trustee can still act only from the opening. -/
def earlyNotice : Norm Lease Nat :=
  { giveNotice with
    deontic := .duty fun s day => (s.side = .trustee → s.opened ≤ day) ∧ s.concluded ≤ day ∧ day ≤ s.concluded + 15 }

theorem lessor_meets_if_early_notice_counts (s : Lease) (h : s.side = .lessor) : ¬ ImpossibleDutyAt earlyNotice s := by
  intro hi
  refine hi.2 s.concluded ⟨fun ht => ?_, Nat.le_refl _, Nat.le_add_right _ _⟩
  rw [h] at ht
  cases ht

theorem trustee_defect_on_either_reading : ImpossibleDuty earlyNotice := by
  refine ⟨witness .trustee, Norm.applies_of_no_exceptions rfl ⟨Nat.zero_le _, rfl⟩, fun day hc => ?_⟩
  have hc : (Side.trustee = .trustee → 62 ≤ day) ∧ 0 ≤ day ∧ day ≤ 0 + 15 := hc
  have := hc.1 rfl
  omega

end BihLaw.Findings.Bih3710
