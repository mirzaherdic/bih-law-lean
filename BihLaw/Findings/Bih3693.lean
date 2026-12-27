import BihLaw.Defects

/-!
# BIH-3693: the 15 days to withdraw from a lease run from its conclusion (Brčko Zakon o stečaju čl. 131 st. 5)

Formalized in MH-2447 from the official consolidated text 18/25.

* Čl. 131 st. 3: 'Ako stečajni dužnik u vrijeme otvaranja stečajnog postupka nije stupio u posjed nepokretnosti, stečajni upravnik i druga strana mogu da odustanu od ugovora.'
* Čl. 131 st. 5: 'Svaka strana dužna je da u roku od 15 dana od dana zaključivanja ugovora obavijesti drugu stranu da li namjerava odustati od ugovora, a ako to ne uradi, gubi
  pravo na odustanak od ugovora.'
* Čl. 73 st. 1: 'Stečajni sudija imenuje stečajnog upravnika rješenjem o otvaranju stečajnog postupka.'
* Čl. 13 st. 2: the time limits of the law are preclusive. Čl. 15 st. 3: 'ne može se tražiti povrat u pređašnje stanje'. So nothing reopens the 15 days.

Modelling choices.
* **Who is bound**: 'svaka strana', the two who may withdraw under st. 3: the trustee and the landlord.
* **When a statement can be made**: from the opening. The trustee is appointed only then (čl. 73 st. 1), and for both sides the right depends on who had possession at that moment
  (st. 3). For the landlord, who exists earlier, this is an inference: `landlord_meets_if_early_notice_counts` gives the other reading, and the trustee's duty stays impossible on it.
* **'Dužna je'** is read as a duty. If st. 5 only states a condition of the right (a burden), the effect is the same: the right is lost before it arises (`right_lost_before_it_arises`).
* The temporary trustee of the preliminary procedure (čl. 61) is not named in st. 3 and has no such right.
-/

namespace BihLaw.Findings.Bih3693

open BihLaw

/-- The two who may withdraw under čl. 131 st. 3. -/
inductive Side where
  | trustee
  | landlord
  deriving Repr, DecidableEq

/-- A lease of real property that the later bankrupt concluded as tenant. Days are counted on one calendar. -/
structure Lease where
  /-- 'dan zaključivanja ugovora' -/
  concluded : Nat
  /-- the opening of bankruptcy over the tenant -/
  opened : Nat
  /-- the tenant had taken possession by the opening -/
  inPossession : Bool
  /-- the side whose duty is judged -/
  side : Side
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- čl. 131 st. 5 with st. 3 (quoted above). Conditions: the lease was concluded before the opening and the tenant had not taken possession at the opening.
The conduct is the day on which the side tells the other whether it withdraws: not before the opening, and by the 15th day after the conclusion of the lease. -/
def declare : Norm Lease Nat :=
  { source := src "čl. 131 st. 5"
    scope := fun s => s.concluded ≤ s.opened ∧ s.inPossession = false
    deontic := .duty fun s day => s.opened ≤ day ∧ day ≤ s.concluded + 15 }

/-- Where the duty governs, it cannot be met exactly when bankruptcy opens more than 15 days after the conclusion of the lease. -/
theorem impossible_iff (s : Lease) (h : declare.scope s) :
    ImpossibleDutyAt declare s ↔ s.concluded + 15 < s.opened := by
  constructor
  · intro hi
    refine Nat.lt_of_not_le fun hle => hi.2 s.opened ?_
    exact ⟨Nat.le_refl _, hle⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, fun day hc => ?_⟩
    have hc : s.opened ≤ day ∧ day ≤ s.concluded + 15 := hc
    omega

/-- Day 0 is 1 February, day 28 is 1 March. -/
def witness (side : Side) : Lease := { concluded := 0, opened := 28, inPossession := false, side }

theorem defect_each_side (side : Side) : ImpossibleDutyAt declare (witness side) :=
  (impossible_iff _ ⟨Nat.zero_le _, rfl⟩).2 (by simp [witness])

/-- The lease is signed on 1 February, bankruptcy over the tenant is opened on 1 March, and the tenant has not moved in. The trustee may withdraw under st. 3, but had to say so by
16 February, 13 days before being appointed. -/
theorem defect : ImpossibleDuty declare :=
  ⟨witness .trustee, defect_each_side .trustee⟩

/-! ## Controls and other readings -/

/-- The duty is not empty: with an opening within the 15 days it can be met. -/
theorem met_if_opened_within_15 (s : Lease) (h : s.opened ≤ s.concluded + 15) : ¬ ImpossibleDutyAt declare s := by
  intro hi
  have := (impossible_iff s hi.1.1).1 hi
  omega

/-- The repaired rule: 15 days from the opening, as probably meant. It can always be met. -/
def declareFromOpening : Norm Lease Nat :=
  { declare with deontic := .duty fun s day => s.opened ≤ day ∧ day ≤ s.opened + 15 }

theorem repaired : ¬ ImpossibleDuty declareFromOpening :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨s.opened, Nat.le_refl _, Nat.le_add_right _ _⟩

/-- st. 5 read as a mere condition of the right: the right of st. 3 can be used on `day` only from the opening and only by a statement within the 15 days. -/
def rightUsable (s : Lease) (day : Nat) : Prop := s.opened ≤ day ∧ day ≤ s.concluded + 15

theorem right_lost_before_it_arises (side : Side) (day : Nat) : ¬ rightUsable (witness side) day := by
  intro h
  have h : 28 ≤ day ∧ day ≤ 0 + 15 := h
  omega

/-- The other reading for the landlord: a notice given before any bankruptcy, for the case that one is opened, counts. The trustee can still act only from the opening. -/
def declareEarlyNotice : Norm Lease Nat :=
  { declare with
    deontic := .duty fun s day => (s.side = .trustee → s.opened ≤ day) ∧ s.concluded ≤ day ∧ day ≤ s.concluded + 15 }

theorem landlord_meets_if_early_notice_counts (s : Lease) (h : s.side = .landlord) :
    ¬ ImpossibleDutyAt declareEarlyNotice s := by
  intro hi
  refine hi.2 s.concluded ⟨fun ht => ?_, Nat.le_refl _, Nat.le_add_right _ _⟩
  rw [h] at ht
  cases ht

theorem trustee_defect_on_either_reading : ImpossibleDuty declareEarlyNotice := by
  refine ⟨witness .trustee, Norm.applies_of_no_exceptions rfl ⟨Nat.zero_le _, rfl⟩, fun day hc => ?_⟩
  have hc : (Side.trustee = .trustee → 28 ≤ day) ∧ 0 ≤ day ∧ day ≤ 0 + 15 := hc
  have := hc.1 rfl
  omega

end BihLaw.Findings.Bih3693
