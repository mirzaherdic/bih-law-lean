import BihLaw.Defeasible

/-!
# BIH-3700: maintenance of at least 15 % of the average wage for each person vs at most 50 % of the payer's income for all (RS Porodični zakon čl. 292 st. 1)

Porodični zakon (Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25; 17/23 with the amending acts applied in corpus/, no official consolidated text). Formalized in MH-2458.

Čl. 292 st. 1: 'Iznos izdržavanja određen u skladu sa odredbama ovog zakona ne može biti manji od 15% od prosječne mjesečne neto plate u Republici Srpskoj za svako izdržavano lice,
niti veći od 50% od ukupnih mjesečnih prihoda davaoca izdržavanja za sva lica koja traže izdržavanje.'

Modelling choices.
* Situation: a court sets the maintenance one payer owes to `persons` persons who all seek it and get it. That maintenance is due, and to whom, is decided first, by other articles
  (`awarded`; for children čl. 91, 265 st. 2, 266, 295). Where none is set, čl. 292 says nothing.
* Conduct: the fixed monthly amount (čl. 291 st. 1) for each person, in fening; wage and income in fening too.
* The figure of the average wage is not in the law; it is a number of the situation, and the result depends only on the ratio (`collide_of_low_income`).

**Does the ceiling prevail?** Checked first. Čl. 10 st. 2 ('po pravilu'), 265 st. 1 and 285 st. 3 have the payer's means and own needs weighed when the amount is determined. Čl. 292 st. 1
limits the amount 'određen u skladu sa odredbama ovog zakona', so after that weighing, and names no case in which the floor gives way. Čl. 287 has the court notify the guardianship
authority when both parents together cannot cover the child's needs: it brings in other means and says nothing on the amount the payer owes. The two limits stand side by side ('ne može biti
manji … niti veći'). None of this is a clause of priority. If the floor did give way where the income does not carry it, nothing would collide: `no_collision_if_floor_gives_way`.

**One payer or both parents?** 'Iznos izdržavanja … za svako izdržavano lice' may mean what the person gets from all payers together. Then nothing collides while the other payer can fill the
gap (`shared_met_if_other_can_pay`), but the conflict stays where there is no other payer (`conflict_if_shared`).
-/

namespace BihLaw.Findings.Bih3700

def pz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Porodični zakon",
    gazette := "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25", article }

/-- Maintenance claimed from one payer. Amounts per month, in fening. -/
structure Case where
  /-- 'prosječna mjesečna neto plata u Republici Srpskoj' -/
  wage : Nat
  /-- 'ukupni mjesečni prihodi davaoca izdržavanja' -/
  income : Nat
  /-- the persons who seek maintenance from the payer and are maintained -/
  persons : Nat
  /-- maintenance is due under the act and an amount is set for each of them -/
  awarded : Bool

/-- The amount for each person. -/
abbrev Award := List Nat

/-- Čl. 292 st. 1, first limit: 'ne može biti manji od 15% od prosječne mjesečne neto plate … za svako izdržavano lice'. -/
def floor : Norm Case Award :=
  { source := pz "čl. 292 st. 1", scope := fun s => s.awarded = true
    deontic := .duty fun s c => c.length = s.persons ∧ ∀ x ∈ c, 15 * s.wage ≤ 100 * x }

/-- Čl. 292 st. 1, second limit: 'niti veći od 50% od ukupnih mjesečnih prihoda davaoca izdržavanja za sva lica koja traže izdržavanje'. -/
def ceiling : Norm Case Award :=
  { source := pz "čl. 292 st. 1", scope := fun s => s.awarded = true
    deontic := .duty fun s c => c.length = s.persons ∧ 100 * c.sum ≤ 50 * s.income }

theorem sum_ge (a : Nat) : ∀ c : List Nat, (∀ x ∈ c, a ≤ 100 * x) → c.length * a ≤ 100 * c.sum
  | [], _ => by simp
  | x :: c, h => by
    have h1 := h x (List.mem_cons_self ..)
    have h2 := sum_ge a c fun y hy => h y (List.mem_cons_of_mem _ hy)
    rw [List.length_cons, List.sum_cons, Nat.succ_mul, Nat.mul_add]
    omega

/-- The two limits collide whenever half the income is less than 15 % of the average wage for each person: an income under 30 % of that wage for one, 60 % for two, 90 % for three. -/
theorem collide_of_low_income (s : Case) (ha : s.awarded = true) (h : 50 * s.income < s.persons * (15 * s.wage)) : Collide floor ceiling s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl ha, fun c hc => ?_⟩
  obtain ⟨⟨hl, hf⟩, _, hs⟩ := hc
  have := sum_ge _ c hf
  rw [hl] at this
  omega

/-- Three children, an average wage of 1.500 KM, an income of 1.200 KM (80 % of it). -/
def witness : Case := { wage := 150000, income := 120000, persons := 3, awarded := true }

/-- The witness in words: a father of three earns 80 % of the average wage. The floor asks for at least 3 × 15 % = 45 % of that wage, the ceiling allows half his income, 40 % of it. Both
limits bind every award of maintenance, stand in one sentence and name no order between them. -/
theorem conflict : GenuineConflict floor ceiling :=
  ⟨witness, collide_of_low_income witness rfl (by decide),
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: with an income equal to the average wage both limits can be kept for three children. -/
theorem no_collision_at_average_wage : ¬ Collide floor ceiling { witness with income := 150000 } := fun h =>
  h.2.2 [22500, 22500, 22500] ⟨⟨rfl, by decide⟩, rfl, by decide⟩

/-! ## The readings not taken -/

/-- The floor if it gave way where half the income does not carry it. -/
def floorIfMeans : Norm Case Award :=
  { floor with exceptions := [{ source := pz "čl. 285 st. 3", holds := fun s => 50 * s.income < s.persons * (15 * s.wage) }] }

theorem replicate_sum (x : Nat) : ∀ n, (List.replicate n x).sum = n * x
  | 0 => by simp
  | n + 1 => by rw [List.replicate_succ, List.sum_cons, replicate_sum x n, Nat.succ_mul, Nat.add_comm]

/-- Then nothing collides (for a wage whose 15 % is a whole number of fening, `15 * wage = 100 * x`). -/
theorem no_collision_if_floor_gives_way (s : Case) (x : Nat) (hx : 15 * s.wage = 100 * x) : ¬ Collide floorIfMeans ceiling s := by
  intro ⟨ha, _, hc⟩
  have hn : ¬ 50 * s.income < s.persons * (15 * s.wage) := ha.2 _ (List.mem_singleton.2 rfl)
  refine hc (List.replicate s.persons x) ⟨⟨List.length_replicate .., fun y hy => ?_⟩, List.length_replicate .., ?_⟩
  · rw [List.eq_of_mem_replicate hy, hx]
    exact Nat.le_refl _
  · rw [replicate_sum]
    rw [hx, Nat.mul_left_comm] at hn
    omega

/-- A claim with what others who owe maintenance to the same persons can pay to each of them. -/
structure SharedCase where
  own : Case
  otherCanPay : Nat

/-- The payer's own amounts, and what others pay to each person. -/
structure SharedAward where
  own : Award
  others : Nat

/-- The first limit if it were one for what the person gets from all payers. -/
def floorShared : Norm SharedCase SharedAward :=
  { source := pz "čl. 292 st. 1", scope := fun s => s.own.awarded = true
    deontic := .duty fun s c => c.own.length = s.own.persons ∧ c.others ≤ s.otherCanPay ∧ ∀ x ∈ c.own, 15 * s.own.wage ≤ 100 * (x + c.others) }

def ceilingShared : Norm SharedCase SharedAward :=
  { source := pz "čl. 292 st. 1", scope := fun s => s.own.awarded = true
    deontic := .duty fun s c => c.own.length = s.own.persons ∧ 100 * c.own.sum ≤ 50 * s.own.income }

/-- The conflict stays where nobody else can pay, as when the other parent has died. -/
theorem conflict_if_shared : GenuineConflict floorShared ceilingShared := by
  refine ⟨⟨witness, 0⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, fun c hc => ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  obtain ⟨⟨hl, ho, hf⟩, _, hs⟩ := hc
  have ho : c.others ≤ 0 := ho
  refine (collide_of_low_income witness rfl (by decide)).2.2 c.own ⟨⟨hl, fun x hx => ?_⟩, hl, hs⟩
  have := hf x hx
  have e : c.others = 0 := by omega
  rw [e] at this
  exact this

/-- It is gone where the other parent can add 50 KM for each of the three children. -/
theorem shared_met_if_other_can_pay : ¬ Collide floorShared ceilingShared ⟨witness, 5000⟩ := fun h =>
  h.2.2 ⟨[20000, 20000, 20000], 5000⟩ ⟨⟨rfl, by decide, by decide⟩, rfl, by decide⟩

end BihLaw.Findings.Bih3700
