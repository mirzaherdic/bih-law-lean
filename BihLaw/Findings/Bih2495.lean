import BihLaw.Defeasible

/-!
# BIH-2495: salary where the decision on salary reached the Ministry of Finance late: not calculated (SBK 2026 budget execution law čl. 21 st. 9) vs paid at intervals of at most 30 days (FBiH Zakon o radu čl. 79 st. 1)

Formalized in MH-1865. "ZIB": Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu (1/26, 2/26, 9/26; in force 6. 1. 2026). "ZR": FBiH
Zakon o radu (26/16 … 39/24; the corpus's consolidation, not an official one; its date decides nothing
between two legal orders and is left out).

* ZIB čl. 21 st. 6: 'Dokaz o zasnivanju radnog odnosa (rješenje o postavljenju i/ili ugovor o radu) … budžetski korisnik dužan je dostaviti Ministarstvu
  finansija u roku od osam dana …, kao i rješenje o plati i rješenje o prekovremenom radu, do kraja tekućeg mjeseca.'
* ZIB čl. 21 st. 9: 'Ako se u roku iz stava (6) ovog člana rješenje ne dostavi, Ministarstvo finansija neće zaposleniku obračunati platu i naknade.'
* ZR čl. 79 st. 1: 'Plaća se isplaćuje nakon obavljenog rada, u periodima isplate koji ne mogu biti duži od 30 dana.'

**The persons bound.** ZR binds the employer (čl. 5), ZIB the Ministry that calculates the pay of budget users. The model takes the public side as one:
the salary comes from the canton's budget only and is paid once the Ministry has calculated it. An employer that pays from other money keeps
both rules (`meet_if_other_money`). The employee has a contract of employment (ZIB st. 6 names it; ZR čl. 6), so is no civil servant or police officer.

**How long the ban lasts.** The text does not say whether a decision that arrives after the time limit lifts it. The mild reading is encoded: no
calculation before the decision arrives. The conflict stands on the strict one too (`conflict_if_never`). Likewise the mild reading of ZR: 30 days
counted from the end of the month worked, not from its first day.

**ZR čl. 1** ('ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno'). A cantonal law is not read as a 'drugi zakon', as decided in
MH-1001 (BIH-1320) for a cantonal labour law: ZR names 'propis kantona' beside 'zakon' where it gives way to a canton (čl. 33, 40 st. 1, 53
st. 6, 63 st. 1, 81), čl. 79 names none, and čl. 181 orders the cantons to align their regulations with it. A special law of the Federation is an exception.
Other reading: `settled_if_cantonal_law_counts`. ZIB čl. 57 (priority over contrary laws) cannot lift a cantonal law over a federal one: two legal orders.
-/

namespace BihLaw.Findings.Bih2495

/-- The salary of one employee of a budget user of the canton for one full month of work in 2026. -/
structure Salary where
  /-- The decision on salary reached the Ministry of Finance by the end of that month (ZIB st. 6). -/
  decisionInTime : Bool
  /-- Days from the end of the month to the day the decision reached the Ministry, where it was late. -/
  decisionDay : Nat
  /-- The work of the month was done (ZR čl. 79 st. 1). -/
  workDone : Bool
  /-- Another law of the Federation or a treaty regulates the payment otherwise (ZR čl. 1). -/
  otherFederalLaw : Bool
  /-- The employee is a director (ZR čl. 27 st. 4; added in the cross-check, MH-2704). -/
  director : Bool
  deriving Repr

/-- What is done with the salary; days are counted from the end of the month worked. -/
structure Handling where
  /-- The day the Ministry calculates it for payment from the budget, if at all. -/
  calculated : Option Nat
  /-- The day the employer pays it from money other than the budget, if at all. -/
  paidOtherwise : Option Nat
  deriving Repr

/-- The salary is in the employee's hands by day `n`. A salary from the budget is paid on the day of the calculation at the earliest. -/
def Handling.paidBy (c : Handling) (n : Nat) : Prop :=
  (∃ d, c.calculated = some d ∧ d ≤ n) ∨ ∃ d, c.paidOtherwise = some d ∧ d ≤ n

/-- Only budget money is used. -/
def Handling.budgetOnly (c : Handling) : Prop := c.paidOtherwise = none

/-- ZIB čl. 21 st. 9 with st. 6 (quoted above). Condition: the decision did not arrive in time. Compliant: the Ministry calculates nothing before it
arrives (mild reading), and the salary of a budget user is money of the budget (st. 1: 'Sredstva za plate i naknade osiguravaju se budžetskim
korisnicima …'). -/
def noCalculation : Norm Salary Handling :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu",
        gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26", article := "čl. 21 st. 9" }
    enacted := 20260106
    scope := fun s => s.decisionInTime = false
    deontic := .duty fun s c => c.budgetOnly ∧ ∀ d, c.calculated = some d → s.decisionDay ≤ d }

/-- ZR čl. 79 st. 1 (quoted above). Condition: the work is done. Exceptions: čl. 1 and čl. 27 st. 4 ('Na direktora se ne primjenjuju odredbe
Glave IV-VII i XI ovog zakona', čl. 79 is in Glava VII). Compliant: paid within 30 days. -/
def paidWithin30Days : Norm Salary Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
        gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := "čl. 79 st. 1" }
    scope := fun s => s.workDone = true
    exceptions := [
      { source :=
          { jurisdiction := .fbih, rank := .law, act := "Zakon o radu", gazette := "Službene novine Federacije BiH 26/16", article := "čl. 1" }
        holds := fun s => s.otherFederalLaw = true },
      { source :=
          { jurisdiction := .fbih, rank := .law, act := "Zakon o radu", gazette := "Službene novine Federacije BiH 26/16", article := "čl. 27 st. 4" }
        holds := fun s => s.director = true }]
    deontic := .duty fun _ c => c.paidBy 30 }

/-- October 2026 worked in full; the decision reaches the Ministry on 15 December, 45 days after the end of October. -/
def witness : Salary := { decisionInTime := false, decisionDay := 45, workDone := true, otherFederalLaw := false, director := false }

theorem federal_applies {s : Salary} (hw : s.workDone = true) (ho : s.otherFederalLaw = false)
    (hd : s.director = false) : paidWithin30Days.applies s := by
  refine ⟨hw, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.false_ne_true (ho.symm.trans h)
  | tail _ h =>
    cases h with
    | head => exact fun h => Bool.false_ne_true (hd.symm.trans h)
    | tail _ h => cases h

theorem unsettled : ¬ Settled noCalculation paidWithin30Days ∧ ¬ Settled paidWithin30Days noCalculation :=
  unsettled_of_order_ne (by simp [noCalculation, paidWithin30Days]) (fun h => h) (fun h => h)

/-- A cook in a cantonal school, employed under a contract from 1 October 2026, works the whole of October. The school sends the decision on salary to
the Ministry of Finance only on 15 December. ZIB forbids the calculation at least until then; ZR requires the October salary by 30 November at
the latest. -/
theorem conflict : GenuineConflict noCalculation paidWithin30Days := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, federal_applies rfl rfl rfl, ?_⟩, unsettled⟩
  intro c ⟨⟨hb, hn⟩, hp⟩
  rcases hp with ⟨d, hd, hle⟩ | ⟨d, hd, _⟩
  · have h : 45 ≤ d := hn d hd
    omega
  · have hb' : c.paidOtherwise = none := hb
    rw [hb'] at hd
    cases hd

/-! ## Other readings and controls -/

/-- The strict reading of st. 9: a salary whose decision was late is never calculated. -/
def neverCalculated : Norm Salary Handling :=
  { noCalculation with deontic := .duty fun _ c => c.budgetOnly ∧ c.calculated = none }

/-- On the strict reading every late decision gives the conflict, also one late by a day. -/
theorem conflict_if_never : GenuineConflictAt neverCalculated paidWithin30Days { witness with decisionDay := 1 } := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl rfl, federal_applies rfl rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [neverCalculated, noCalculation, paidWithin30Days]) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨hb, hn⟩, hp⟩
  rcases hp with ⟨d, hd, _⟩ | ⟨d, hd, _⟩
  · rw [hn] at hd; cases hd
  · have hb' : c.paidOtherwise = none := hb
    rw [hb'] at hd; cases hd

/-- On the mild reading a decision at most 30 days late does no harm: the salary is calculated on its arrival. -/
theorem no_collision_if_soon (s : Salary) (h : s.decisionDay ≤ 30) : ¬ Collide noCalculation paidWithin30Days s :=
  fun ⟨_, _, hc⟩ => hc { calculated := some s.decisionDay, paidOtherwise := none }
    ⟨⟨rfl, fun _ hd => by cases hd; exact Nat.le_refl _⟩, Or.inl ⟨_, rfl, h⟩⟩

/-- St. 9 read as binding the Ministry alone, so that the employer may pay from money of its own. -/
def ministryOnly : Norm Salary Handling :=
  { noCalculation with deontic := .duty fun s c => ∀ d, c.calculated = some d → s.decisionDay ≤ d }

/-- On that reading an employer with other money keeps both rules. -/
theorem meet_if_other_money (s : Salary) : ¬ Collide ministryOnly paidWithin30Days s :=
  fun ⟨_, _, hc⟩ => hc { calculated := none, paidOtherwise := some 0 } ⟨fun _ hd => (by cases hd), Or.inr ⟨0, rfl, Nat.zero_le _⟩⟩

/-- If a cantonal law were a 'drugi zakon' in ZR čl. 1, ZR would give way and the pair would be settled. -/
theorem settled_if_cantonal_law_counts :
    Settled noCalculation { paidWithin30Days with yields := fun src => src.jurisdiction = .canton "Srednjobosanski" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih2495
