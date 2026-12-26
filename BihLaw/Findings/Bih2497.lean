import BihLaw.Defeasible

/-!
# BIH-2497: holiday allowance of a police officer of Srednjobosanski kanton: the amount the Government sets (SBK 2026 budget execution law čl. 21 st. 3) vs half of the average net pay (SBK police pay law čl. 25 st. 1)

Formalized in MH-1865. "ZIB": Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu (1/26, 2/26, 9/26; in force 6. 1. 2026, čl. 58). "ZPP": Zakon o
plaćama i naknadama policijskih službenika Srednjobosanskog kantona (11/11 … 8/26; čl. 25 st. 1 as completed by 6/19 čl. 8, in force 24. 5. 2019).

* ZIB čl. 21 st. 3: 'Visinu naknade za korištenje godišnjeg odmora (regresa) za sve korisnike Budžeta utvrđuje Vlada Kantona, na prijedlog Ministarstva finansija.'
* ZIB čl. 57: 'Ako drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Budžeta te o pravima i obavezama korisnika budžetskih sredstava koje su u suprotnosti
  s ovim Zakonom, primjenjuju se odredbe ovog Zakona.'
* ZPP čl. 25 st. 1: 'Policijski službenik ima pravo na naknadu za regres za korištenje godišnjega odmora u iznosu od 50% prosječne netoplaće isplaćene u
  Federaciji, prema posljednjem objavljenom statističkom podatku Federalnog zavoda za statistiku.' St. 2: every police officer who has the right to annual leave.
* ZPP čl. 34: čl. 24 and 25 apply from the month after the signing of the changes to the collective agreement of federal servants that regulate these allowances.
  Written as an exception until that day; the signing was not looked up. The Government's decree on police allowances, which cites ZPP with 8/26, pays the
  allowance (čl. 15), so čl. 25 is taken to apply in 2026.

**The power is read as a choice of the amount.** It is given 'za sve korisnike Budžeta', without a reference to other laws, while st. 5 of the same article fixes the
base 'u skladu sa kolektivnim ugovorima …'. The other reading, that the Government only works out the half for the police, removes the collision
(`no_collision_if_within_other_laws`); it is the main doubt. St. 1 (the money is provided 'na osnovu zakona i drugih propisa kojima su uređene plate i naknade') speaks for it.

**Priority.** ZPP is the narrower law, ZIB the later. Čl. 57 also points to ZIB if the allowance a ministry owes its officers is one of the 'obaveze korisnika budžetskih
sredstava'; it is encoded so. ZPP has no clause of its own. Rules that point opposite ways leave the pair open (`docs/method/conflicts.md`, "Two laws that each claim
priority", BIH-1988), so the reach of čl. 57 decides nothing (`conflict_without_clause`).

**The year.** The budget law governs 2026 only. That is its time of application, not a condition that makes it special (`docs/method/temporal.md`: dates change
no priority rule), so the situation type holds allowances for 2026 and the year stands in neither `scope`.
-/

namespace BihLaw.Findings.Bih2497

/-- The holiday allowance for 2026 of one employee of a user of the canton's budget. Amounts in fening. -/
structure Allowance where
  /-- The employee is a police officer of the canton (else an employee of another user or another employee of the ministry). -/
  policeOfficer : Bool
  /-- The employee has the right to annual leave in 2026 (ZPP čl. 25 st. 2). -/
  leaveRight : Bool
  /-- The average net pay in the Federation, last published figure. -/
  averageNetPay : Nat
  /-- ZPP čl. 25 does not apply yet (ZPP čl. 34). -/
  notYetApplied : Bool
  deriving Repr

def budgetAct : String := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu"

/-- ZIB čl. 21 st. 3 (quoted above). Condition: an allowance of an employee of a budget user ('za sve korisnike Budžeta') for annual leave. Allowed: whatever amount
the Government sets, since the text names no limit and no other law. The conduct is the amount set and paid. ZIB čl. 57 puts it before other laws. -/
def governmentSets : Norm Allowance Nat :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := budgetAct,
        gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26", article := "čl. 21 st. 3" }
    enacted := 20260106
    scope := fun s => s.leaveRight = true
    overrides := fun src => src.act ≠ budgetAct
    deontic := .permission fun _ _ => True }

/-- ZPP čl. 25 st. 1 and 2 (quoted above). Conditions: a police officer with the right to annual leave in the year. Compliant: half of the average net
pay, no more and no less. Exception: čl. 34. -/
def halfAverage : Norm Allowance Nat :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
        gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article := "čl. 25 st. 1" }
    enacted := 20190524
    scope := fun s => s.policeOfficer = true ∧ s.leaveRight = true
    exceptions := [
      { source :=
          { jurisdiction := .canton "Srednjobosanski", rank := .law,
            act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
            gazette := "Službene novine Srednjobosanskog kantona 11/11", article := "čl. 34" }
        holds := fun s => s.notYetApplied = true }]
    deontic := .duty fun s amount => 2 * amount = s.averageNetPay }

/-- Average net pay 1.700 KM (an example figure). -/
def witness : Allowance := { policeOfficer := true, leaveRight := true, averageNetPay := 170000, notYetApplied := false }

/-- *Lex specialis* points to the police pay law: the budget law also governs the other employees. -/
theorem special : PrevailsBy .specialis halfAverage governmentSets :=
  ⟨rfl, rfl, fun _ h => h.2, { witness with policeOfficer := false }, rfl, fun h => Bool.noConfusion h.1⟩

/-- *Lex posterior* points to the budget law. -/
theorem later : PrevailsBy .posterior governmentSets halfAverage :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem unsettled : ¬ Settled halfAverage governmentSets ∧ ¬ Settled governmentSets halfAverage :=
  unsettled_specialis_posterior special later

theorem law_applies : halfAverage.applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

theorem collision : Collide governmentSets halfAverage witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, law_applies, 60000, trivial, by show ¬ 2 * 60000 = 170000; decide⟩

/-- A police officer of the canton has the right to annual leave in 2026; the average net pay is 1.700 KM. On the proposal of the Ministry of Finance the
Government sets the allowance of all budget users at 600 KM. ZIB lets it; ZPP requires 850 KM. -/
theorem conflict : GenuineConflict governmentSets halfAverage :=
  ⟨witness, collision, unsettled.2, unsettled.1⟩

/-! ## Other readings and controls -/

/-- If čl. 57 does not reach the allowance (the 'korisnici' are the bodies, not their employees), *specialis* and *posterior* still point opposite ways. -/
theorem conflict_without_clause : GenuineConflict { governmentSets with overrides := fun _ => False } halfAverage :=
  ⟨witness, collision, fun h => h.2 .specialis special, fun h => h.2 .posterior later⟩

/-- Čl. 57, read as reaching the allowance, points to the budget law, but does not settle the pair against the special law. -/
theorem clause_for_budget_law : PrevailsBy .express governmentSets halfAverage :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

/-- The power read as one to name the amount within the other laws ('utvrđuje' for the police: works out the half). -/
def withinOtherLaws : Norm Allowance Nat :=
  { governmentSets with
    deontic := .permission fun s amount => s.policeOfficer = true → 2 * amount = s.averageNetPay }

/-- On that reading nothing collides. -/
theorem no_collision_if_within_other_laws (s : Allowance) : ¬ Collide withinOtherLaws halfAverage s :=
  fun ⟨_, hl, _, hp, hn⟩ => hn (hp hl.1.1)

/-- If the budget law were not the later one, the police pay law would settle the pair as the special one (without the clause). -/
theorem settled_if_not_later : Settled halfAverage { governmentSets with enacted := 0, overrides := fun _ => False } := by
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

end BihLaw.Findings.Bih2497
