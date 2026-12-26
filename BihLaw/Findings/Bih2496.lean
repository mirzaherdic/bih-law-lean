import BihLaw.Defeasible

/-!
# BIH-2496: holiday allowance of a police officer of Zeničko-dobojski kanton: the amount the Government sets (ZDK 2026 budget execution law čl. 18) vs half of the average net pay (ZDK police pay law čl. 25 st. 1)

Formalized in MH-1865. "ZIB": Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2026. godinu (24/25, 19/26; in force 1. 1. 2026, čl. 67). "ZPP": Zakon o
plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona (13/17 … 16/25; čl. 25 is that of 13/17, in force on the eighth day after 30. 11. 2017).

* ZIB čl. 18, fifth paragraph (printed as a second '(2)'): 'Visinu regresa za sve korisnike Budžeta, utvrđuje Vlada Kantona.'
* ZPP čl. 25 st. 1: 'Policijski službenik ima pravo na naknadu na ime regresa za korištenje godišnjeg odmora u visini od 50% prosječne neto plaće isplaćene u
  Federaciji prema posljednjem objavljenom statističkom podatku.' St. 2: every police officer who has the right to annual leave in the year.

**The power is read as a choice of the amount.** It is given 'za sve korisnike Budžeta', without 'u skladu sa zakonom'. The same article, where it means to follow the
police pay law, says so (st. 1: 'u skladu sa članom 8. Zakona o plaćama …'), and ZPP itself leaves an amount to the Government where it wants to (čl. 24
st. 2, the meal allowance), but not in čl. 25. The other reading, that the Government only works out the half for the police, removes the collision
(`no_collision_if_within_other_laws`); it is the main doubt.

**Priority.** One legal order, one rank, no clause in either law. ZPP is the narrower law (police officers), ZIB the later: the rules point opposite ways.

**The year.** The budget law governs 2026 only. That is its time of application, not a condition that makes it special (`docs/method/temporal.md`: dates change
no priority rule), so the situation type holds allowances for 2026 and the year stands in neither `scope`.
-/

namespace BihLaw.Findings.Bih2496

/-- The holiday allowance for 2026 of one employee of a user of the canton's budget. Amounts in fening. -/
structure Allowance where
  /-- The employee is a police officer of the canton (else an employee of another user or another employee of the ministry). -/
  policeOfficer : Bool
  /-- The employee has the right to annual leave in 2026 (ZPP čl. 25 st. 2). -/
  leaveRight : Bool
  /-- The average net pay in the Federation, last published figure. -/
  averageNetPay : Nat
  deriving Repr

def budgetAct : String := "Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2026. godinu"

/-- ZIB čl. 18, fifth paragraph (quoted above). Condition: an allowance of an employee of a budget user ('za sve korisnike Budžeta') for annual leave. Allowed: whatever amount
the Government sets, since the text names no limit and no other law. The conduct is the amount set and paid. -/
def governmentSets : Norm Allowance Nat :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := budgetAct,
        gazette := "Službene novine Zeničko-dobojskog kantona 24/25, 19/26", article := "čl. 18" }
    enacted := 20260101
    scope := fun s => s.leaveRight = true
    deontic := .permission fun _ _ => True }

/-- ZPP čl. 25 st. 1 and 2 (quoted above). Conditions: a police officer with the right to annual leave in the year. Compliant: half of the average net
pay, no more and no less. -/
def halfAverage : Norm Allowance Nat :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona",
        gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article := "čl. 25 st. 1" }
    enacted := 20171208
    scope := fun s => s.policeOfficer = true ∧ s.leaveRight = true
    deontic := .duty fun s amount => 2 * amount = s.averageNetPay }

/-- Average net pay 1.700 KM (an example figure). -/
def witness : Allowance := { policeOfficer := true, leaveRight := true, averageNetPay := 170000 }

/-- *Lex specialis* points to the police pay law: the budget law also governs the other employees. -/
theorem special : PrevailsBy .specialis halfAverage governmentSets :=
  ⟨rfl, rfl, fun _ h => h.2, { witness with policeOfficer := false }, rfl, fun h => Bool.noConfusion h.1⟩

/-- *Lex posterior* points to the budget law. -/
theorem later : PrevailsBy .posterior governmentSets halfAverage :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem unsettled : ¬ Settled halfAverage governmentSets ∧ ¬ Settled governmentSets halfAverage :=
  unsettled_specialis_posterior special later

theorem collision : Collide governmentSets halfAverage witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 60000, trivial, by show ¬ 2 * 60000 = 170000; decide⟩

/-- A police officer of the canton has the right to annual leave in 2026; the average net pay is 1.700 KM. The Government sets the allowance of all budget
users at 600 KM. ZIB lets it; ZPP requires 850 KM. -/
theorem conflict : GenuineConflict governmentSets halfAverage :=
  ⟨witness, collision, unsettled.2, unsettled.1⟩

/-! ## Other readings and controls -/

/-- The power read as one to name the amount within the other laws ('utvrđuje' for the police: works out the half). -/
def withinOtherLaws : Norm Allowance Nat :=
  { governmentSets with
    deontic := .permission fun s amount => s.policeOfficer = true → 2 * amount = s.averageNetPay }

/-- On that reading nothing collides. -/
theorem no_collision_if_within_other_laws (s : Allowance) : ¬ Collide withinOtherLaws halfAverage s :=
  fun ⟨_, hl, _, hp, hn⟩ => hn (hp hl.1.1)

/-- If the budget law were not the later one, the police pay law would settle the pair as the special one. -/
theorem settled_if_not_later : Settled halfAverage { governmentSets with enacted := 0 } := by
  refine ⟨⟨.specialis, rfl, special⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    obtain ⟨t, hb, ha⟩ := special.2.2.2
    exact ha (hp.2.2.1 t hb)
  | posterior => exact absurd hp.2.2.2.2 (Nat.not_lt_zero _)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (show ¬ Rank.law.Above .law by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih2496
