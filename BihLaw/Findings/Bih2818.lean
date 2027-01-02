import BihLaw.Patterns.Numeric

/-!
# BIH-2818 (rejected): subsistence allowance of demobilised veterans when the budget does not suffice: the last adjusted amount shall not be lowered (čl. 22 st. 5) vs a coefficient shall be applied (čl. 27 st. 2, 3)

FBiH Zakon o pravima demobiliziranih branilaca i članova njihovih porodica (54/19 to 59/26, consolidated by the project). Decided in MH-3081.

* Čl. 22 st. 1: 5 KM for each month in the armed forces. St. 2: 'Iznos mjesečne novčane egzistencijalne naknade može biti i niži uz primjenu koeficijenta za obračun.'
* St. 3 (60/24): 'Utvrđeni iznos … iz stava (1) ovog člana usklađivat će se na način kako je regulisano usklađivanje penzija …'. St. 5 (60/24): 'Posljednji iznos mjesečne novčane egzistencijalne naknade utvrđen u
  skladu sa stavom (3) ovog člana neće se smanjivati.'
* Čl. 27 st. 2: if the allowance of čl. 22 times the users needs more than there is, 'primijenit će se koeficijent za obračun'. St. 3: the Government sets each quarter the coefficient and the amount so that the total
  'ne prelazi iznos planiran budžetom'.

**Two quantities, so both are met** (`not_genuine`). St. 5 names the amount set under st. 3, and st. 3 adjusts the amount 'iz stava (1)', the KM for each month of service. The coefficient works on the calculation of what is paid.
* 81/23 wrote both sides: its čl. 3 added st. 3 to 5 and its čl. 5 rewrote čl. 27 st. 3 for the coefficient. Its st. 5 began 'U slučaju negativnog kretanja potrošačkih cijena i realnog bruto društvenog proizvoda':
  a floor for the adjustment, not for a short budget. 60/24 put the manner of pensions in place of that index and kept the reference to st. 3.
* The budgets law (Zakon o budžetima u Federaciji BiH čl. 54 st. 2, 3) keeps the two apart too: the coefficient divides the planned money by the sum calculated on the base.
* The same pair of rules, with the word 'osnovica', stands in the law on holders of war honours (BIH-2983, rejected).

**If they were one quantity**, the coefficient would be the exception: every amount has been subject to adjustment since 1. 7. 2024 (st. 4), so a floor without it would leave čl. 22 st. 2 and 27 st. 2 and 3 nothing to do
(`settled_if_one_quantity`).

These are inferences: no clause says 'osim'. The reading not taken (one quantity, and a coefficient that also has cases of amounts never adjusted) is `conflict_if_side_by_side`.
-/

namespace BihLaw.Findings.Bih2818

open BihLaw BihLaw.Patterns

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article }

/-- A quarter in which the Government sets the coefficient and the amount, for users of equal service. -/
structure Quarter where
  /-- the amount was adjusted under čl. 22 st. 3 -/
  adjusted : Bool
  /-- the last set amount for a user -/
  last : Nat
  users : Nat
  /-- what the budget leaves for the quarter's payments of one month -/
  budget : Nat
  deriving Repr

/-- Čl. 27 st. 2: the amount times the users needs more than there is. -/
def short (s : Quarter) : Prop := s.budget < s.last * s.users

/-- What the Government sets: the amount of čl. 22 st. 1 and 3, and what is paid after the coefficient. -/
structure Setting where
  amount : Nat
  paid : Nat
  deriving Repr

/-- Čl. 22 st. 5, on the adjusted amount of st. 1. -/
def floor : Norm Quarter Setting :=
  { source := law "čl. 22 st. 5", scope := fun s => s.adjusted = true, deontic := .duty fun s c => s.last ≤ c.amount }

/-- Čl. 27 st. 2, 3: when the money is short, the payment is lowered from the amount until the total fits the budget. -/
def coefficient : Norm Quarter Setting :=
  { source := law "čl. 27 st. 2 i 3", scope := short, deontic := .duty fun s c => c.paid ≤ c.amount ∧ c.paid * s.users ≤ s.budget }

/-- In every quarter the amount can stay while the payment fits the budget. -/
theorem no_collision (s : Quarter) : ¬ Collide floor coefficient s := by
  intro h
  have hs : s.budget < s.last * s.users := h.2.1.1
  refine h.2.2 ⟨s.last, s.budget / s.users⟩ ⟨Nat.le_refl _, ?_, Nat.div_mul_le_self _ _⟩
  exact Nat.le_of_lt (Nat.div_lt_of_lt_mul (by rw [Nat.mul_comm]; exact hs))

/-- **BIH-2818 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict floor coefficient := not_genuine_of_no_collide no_collision

/-! ## One quantity -/

/-- Čl. 22 st. 5 read on the sum paid. -/
def floorPaid : Norm Quarter Nat :=
  { source := law "čl. 22 st. 5", scope := fun s => s.adjusted = true, deontic := .duty fun s c => s.last ≤ c }

/-- The coefficient read on the same sum, for amounts already adjusted: every case since 1. 7. 2024. -/
def coefficientPaid : Norm Quarter Nat :=
  { source := law "čl. 27 st. 2 i 3", scope := fun s => s.adjusted = true ∧ short s, deontic := .duty fun s c => c * s.users ≤ s.budget }

/-- Ten users with 100 KM each and 900 KM in the budget. -/
def witness : Quarter := { adjusted := true, last := 100, users := 10, budget := 900 }

theorem clash_paid (s : Quarter) (h : short s) (c : Nat) : ¬ (s.last ≤ c ∧ c * s.users ≤ s.budget) :=
  fun ⟨h1, h2⟩ => absurd h (Nat.not_lt.mpr (Nat.le_trans (Nat.mul_le_mul_right _ h1) h2))

/-- On one quantity the floor would undo every use of the coefficient. -/
theorem never_usable_otherwise (s : Quarter) (h : coefficientPaid.applies s) : Collide floorPaid coefficientPaid s :=
  ⟨Norm.applies_of_no_exceptions rfl h.1.1, h, fun c hc => clash_paid s h.1.2 c hc⟩

/-- So on one quantity the coefficient is the narrower rule and prevails. -/
theorem settled_if_one_quantity : Settled coefficientPaid floorPaid :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with budget := 1000 }, rfl, fun h => absurd h.2 (by unfold short; decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control, the reading not taken: one quantity, and the coefficient also for amounts never adjusted, so that the conditions cross. -/
theorem conflict_if_side_by_side : GenuineConflict floorPaid { coefficientPaid with scope := short } :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (by show short witness; unfold short; decide),
      fun c hc => clash_paid witness (by unfold short; decide) c hc⟩ rfl
    (t₁ := { witness with budget := 1000 }) (t₂ := { witness with adjusted := false })
    rfl (fun h => absurd (show short _ from h) (by unfold short; decide))
    (by show short _; unfold short; decide) (fun h => Bool.noConfusion h)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2818
