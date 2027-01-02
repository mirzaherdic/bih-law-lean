import BihLaw.Defeasible

/-!
# BIH-4496: sick pay while waiting for the final ruling on invalidity, Kanton Sarajevo, illnesses begun before 1 November 2024: at most the lowest pension (Pravilnik 25/20 čl. 8 st. 4) vs at least the minimum pay and 80 % of the base (FBiH Zakon o zdravstvenom osiguranju čl. 47 st. 1)

Formalized in MH-3808.

* Pravilnik 25/20 čl. 8 ('Najviši iznos naknade koji se isplaćuje na teret Zavoda') st. 4: 'Kada osiguranik čeka pravosnažno rješenje o utvrđivanju invalidnosti od nadležnog
  Zavoda za PIO/MIO, naknada koja se isplaćuje ne može biti viša od iznosa najniže penzije koja se isplaćuje na području FBiH prema posljednjem objavljenom podatku …'
  Still governs illnesses begun before 1. 11. 2024 (42/24 čl. 13).
* Law čl. 47 st. 1: 'Naknada plaće određuje se u visini od najmanje 80% osnovice za naknadu s tim da ne može biti niža od iznosa minimalne plaće važeće za mjesec za koji se
  utvrđuje naknada.' St. 3: the institute's board sets 'visinu naknade plaće i najviši iznos naknade plaće koja se isplaćuje na teret kantonalnog zavoda osiguranja'.
* The right lasts while the worker waits: unfitness lasts until a final ruling finds invalidity (čl. 43 st. 2); on the institute's account up to 14 months (čl. 60
  st. 2), and longer where the pension body is late with its assessment (st. 3). Čl. 45: grounds on which the right is lost.

Modelling choices.
* Conduct: the compensation paid for the month, and the part the institute bears. The worker of an injury at work (čl. 58, the employer's account) is outside.
* The lowest pension and the minimum pay are fields: no act in the corpus gives their sums. `collide_iff` says when the norms collide; `conflict_by_share` needs no
  relation between the two sums, only a base high enough.
* Priority: a federal law and a cantonal bylaw.

Readings, each with a control.
* **The board's power (čl. 47 st. 3).** Taken: a highest amount may not be set below the floor of st. 1. Not taken: the cap may go below it; then nothing collides
  (`no_collision_if_board_may_cap`).
* **Only the institute's share** (the heading of čl. 8). Taken: st. 4 caps 'naknada koja se isplaćuje', and after the 42nd day the whole compensation is on the institute's
  account (law čl. 56 st. 3, 4), so no one is named to pay the rest. Not taken: the employer pays the rest (`no_collision_if_share`).
-/

namespace BihLaw.Findings.Bih4496

/-- A full month of an insured worker's sick leave. Sums in fening. -/
structure Month where
  /-- an insured employee with the right to sick pay for the month (law čl. 19, 42, 43, 60 st. 2 or 3) -/
  entitled : Bool
  /-- the illness began before 1 November 2024 and is under 25/20 (42/24 čl. 13) -/
  underOldRulebook : Bool
  /-- on the institute's account (law čl. 56 st. 3) -/
  onInstitute : Bool
  /-- 'čeka pravosnažno rješenje o utvrđivanju invalidnosti' -/
  awaitsRuling : Bool
  /-- one of the grounds of law čl. 45 on which the right is lost -/
  rightLost : Bool
  base : Nat
  /-- 'minimalna plaća važeća za mjesec za koji se utvrđuje naknada' -/
  minimumPay : Nat
  /-- 'najniža penzija' by the last published figure -/
  lowestPension : Nat

/-- The compensation paid to the worker and the part the institute bears. -/
structure Payment where
  compensation : Nat
  borne : Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja Kantona Sarajevo (25/20)"
    gazette := "Službene novine Kantona Sarajevo 25/20", article := article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := article }

/-- Rulebook 25/20 čl. 8 st. 4 (quoted above). Conditions: sick pay due, under this rulebook, on the institute's account, the ruling on invalidity not yet final.
Compliant: the compensation paid is at most the lowest pension. -/
def cap : Norm Month Payment :=
  { source := rulebook "čl. 8 st. 4"
    scope := fun m => m.entitled = true ∧ m.underOldRulebook = true ∧ m.onInstitute = true ∧ m.awaitsRuling = true
    deontic := .duty fun m p => p.compensation ≤ m.lowestPension }

/-- Law čl. 47 st. 1 (quoted above). Conditions: sick pay due, whoever bears it. Exception: the right is lost (čl. 45). Compliant: at least 80 % of the base and at
least the minimum pay. -/
def floor : Norm Month Payment :=
  { source := law "čl. 47 st. 1"
    enacted := 19980102
    scope := fun m => m.entitled = true
    exceptions := [{ source := law "čl. 45", holds := fun m => m.rightLost = true }]
    deontic := .duty fun m p => 80 * m.base ≤ 100 * p.compensation ∧ m.minimumPay ≤ p.compensation }

/-- Wherever both govern, they collide exactly when the lowest pension is below the minimum pay or below 80 % of the base. -/
theorem collide_iff (m : Month) (ha : cap.applies m) (hb : floor.applies m) :
    Collide cap floor m ↔ m.lowestPension < m.minimumPay ∨ 100 * m.lowestPension < 80 * m.base := by
  constructor
  · intro ⟨_, _, h⟩
    refine Decidable.byContradiction fun hn => h ⟨m.lowestPension, 0⟩ ⟨Nat.le_refl _, ?_, ?_⟩
    · show 80 * m.base ≤ 100 * m.lowestPension
      omega
    · show m.minimumPay ≤ m.lowestPension
      omega
  · intro h
    refine ⟨ha, hb, fun p ⟨h1, h2, h3⟩ => ?_⟩
    have h1 : p.compensation ≤ m.lowestPension := h1
    omega

theorem cap_governs (b q l : Nat) : cap.applies ⟨true, true, true, true, false, b, q, l⟩ :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem floor_governs (b q l : Nat) : floor.applies ⟨true, true, true, true, false, b, q, l⟩ := by
  refine ⟨rfl, fun e he => ?_⟩
  simp only [floor, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

/-- Witness: a worker in the twelfth month of an illness begun before November 2024, assessed but without a final ruling. Assumed sums, not looked up: base 700 KM,
minimum pay 600 KM, lowest pension 580 KM. 80 % of the base is 560 KM, so only the minimum pay is above the cap. -/
theorem conflict : GenuineConflict cap floor :=
  ⟨⟨true, true, true, true, false, 70000, 60000, 58000⟩,
    (collide_iff _ (cap_governs ..) (floor_governs ..)).2 (Or.inl (by decide)),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Whatever the minimum pay and the lowest pension are, a base more than 1.25 times the lowest pension gives a collision through the 80 %. -/
theorem conflict_by_share (minimum pension : Nat) :
    GenuineConflictAt cap floor ⟨true, true, true, true, false, 2 * pension + 1, minimum, pension⟩ :=
  ⟨(collide_iff _ (cap_governs ..) (floor_governs ..)).2 (Or.inr (by show 100 * pension < 80 * (2 * pension + 1); omega)),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 47 st. 3 read as letting the board set a highest amount below st. 1, on the institute's account. -/
def floorUnlessBoard : Norm Month Payment :=
  { floor with exceptions := { source := law "čl. 47 st. 3", holds := fun m => m.onInstitute = true } :: floor.exceptions }

/-- Control: then nothing collides. -/
theorem no_collision_if_board_may_cap (m : Month) : ¬ Collide cap floorUnlessBoard m :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_cons_self ..) ha.1.2.2.1

/-- Čl. 8 st. 4 read as capping only what the institute bears. -/
def capShare : Norm Month Payment :=
  { cap with deontic := .duty fun m p => p.borne ≤ m.lowestPension }

/-- Control: then the employer can pay the rest and nothing collides. -/
theorem no_collision_if_share (m : Month) : ¬ Collide capShare floor m := by
  intro ⟨_, _, h⟩
  refine h ⟨m.base + m.minimumPay, 0⟩ ⟨Nat.zero_le _, ?_, ?_⟩
  · show 80 * m.base ≤ 100 * (m.base + m.minimumPay)
    omega
  · show m.minimumPay ≤ m.base + m.minimumPay
    omega

end BihLaw.Findings.Bih4496
