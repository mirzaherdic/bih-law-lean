import BihLaw.Defeasible

/-!
# BIH-2498: overtime of a police officer of Srednjobosanski kanton: at most 8 hours a week (SBK 2026 budget execution law čl. 21 st. 8) vs up to 4 hours a day and 20 hours a week (SBK law on police officers čl. 100 st. 2)

Formalized in MH-1865. "ZIB": Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu (1/26, 2/26, 9/26; in force 6. 1. 2026, čl. 58). "ZPS": Zakon o
policijskim službenicima Kantona Središnja Bosna (12/06 … 7/24; čl. 100 is that of 12/06). The issue 12/06 is not in `corpus/`: `enacted` is the day of
adoption, 16. 10. 2006; any day before 2026 gives the same result.

* ZIB čl. 21 st. 8: 'Prekovremeni rad zaposlenika može trajati najviše osam sati sedmično, o čemu rješenjem odlučuje rukovodilac.'
* ZIB čl. 57: 'Ako drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Budžeta te o pravima i obavezama korisnika budžetskih sredstava koje su u suprotnosti
  s ovim Zakonom, primjenjuju se odredbe ovog Zakona.'
* ZPS čl. 100 st. 1: 'Ako je potrebno obaviti hitan posao ili zadatak do određenoga roka ili u određenome vremenskom razdoblju, izdat će se naredba policijskim
  službenicima za prekovremeni rad.' St. 2: 'Prekovremeni rad iz stavka (1) ovoga članka može trajati do četiri sata dnevno i ne više od 20 sati tjedno.'

**'Zaposlenik'.** ZIB does not define it. St. 2 of the article sets the base for the police pay law by name, and st. 6, 7 and 9 speak of 'zaposlenik' for every user whose pay
the Ministry calculates; so a police officer is read as one. The other reading: `no_collision_if_police_apart`.

**'Može trajati do'** in ZPS st. 2 is read as allowing the order of st. 1 up to that length, as well as limiting it. The two ceilings, read as limits alone, could both be kept; but st. 1
has the order issued where the urgent task needs it, and st. 2 lets it reach 20 hours.

**Priority.** One legal order and rank. ZPS is the narrower law (police officers, an urgent task, an order); ZIB is later and has čl. 57. They point opposite ways, so the
pair stays open (`docs/method/conflicts.md`, "Two laws that each claim priority", BIH-1988). Whether the length of overtime is a matter of čl. 57 decides nothing
(`conflict_without_clause`). The year 2026 is ZIB's time of application, not a condition that makes it special: the situation type holds weeks of 2026.
-/

namespace BihLaw.Findings.Bih2498

/-- A week of 2026 in which an employee of a user of the canton's budget is to work overtime. -/
structure Week where
  /-- A police officer of the canton's Uprava policije (ZPS čl. 2). -/
  policeOfficer : Bool
  /-- An urgent job or a task to be done by or within a set time (ZPS čl. 100 st. 1). -/
  urgentTask : Bool
  /-- An order for overtime was issued (ZPS čl. 100 st. 1). -/
  ordered : Bool
  deriving Repr

/-- The overtime worked in the week: on `days` days, `hoursPerDay` hours each. -/
structure Overtime where
  days : Nat
  hoursPerDay : Nat
  deriving Repr

def Overtime.weekly (c : Overtime) : Nat := c.days * c.hoursPerDay

def budgetAct : String := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu"

/-- ZIB čl. 21 st. 8 (quoted above). It governs every employee of a budget user. Compliant: at most 8 hours in the week. The decision of the head
('o čemu rješenjem odlučuje rukovodilac') adds a form and is left out: it collides with nothing. ZIB čl. 57 puts it before other laws. -/
def eightHours : Norm Week Overtime :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := budgetAct,
        gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26", article := "čl. 21 st. 8" }
    enacted := 20260106
    scope := fun _ => True
    overrides := fun src => src.act ≠ budgetAct
    deontic := .duty fun _ c => c.weekly ≤ 8 }

/-- ZPS čl. 100 st. 2 with st. 1 (quoted above). Conditions: a police officer, an urgent or timed task, an order. Allowed: up to 4 hours a day and 20 a week. -/
def twentyHours : Norm Week Overtime :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
        gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article := "čl. 100 st. 2" }
    enacted := 20061016
    scope := fun s => s.policeOfficer = true ∧ s.urgentTask = true ∧ s.ordered = true
    deontic := .permission fun _ c => c.hoursPerDay ≤ 4 ∧ c.weekly ≤ 20 }

def witness : Week := { policeOfficer := true, urgentTask := true, ordered := true }

/-- *Lex specialis* points to the law on police officers. -/
theorem special : PrevailsBy .specialis twentyHours eightHours :=
  ⟨rfl, rfl, fun _ _ => trivial, { witness with policeOfficer := false }, trivial, fun h => Bool.noConfusion h.1⟩

/-- *Lex posterior* points to the budget execution law. -/
theorem later : PrevailsBy .posterior eightHours twentyHours :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Čl. 57 points to the budget execution law too. -/
theorem clause_for_budget_law : PrevailsBy .express eightHours twentyHours :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

/-- 3 hours on each of 5 days: 15 hours. -/
theorem collision : Collide twentyHours eightHours witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, { days := 5, hoursPerDay := 3 },
    by show 3 ≤ 4 ∧ 5 * 3 ≤ 20; decide, by show ¬ 5 * 3 ≤ 8; decide⟩

/-- For an urgent task a police officer of the canton is ordered to work 3 hours of overtime on each of 5 days in one week of 2026. ZPS allows it (at most 4 a
day, 15 of the 20 a week); ZIB allows no employee more than 8 hours a week. -/
theorem conflict : GenuineConflict twentyHours eightHours :=
  ⟨witness, collision, unsettled_specialis_posterior special later⟩

/-! ## Other readings and controls -/

/-- If čl. 57 does not reach overtime, *specialis* and *posterior* still point opposite ways. -/
theorem conflict_without_clause : GenuineConflict twentyHours { eightHours with overrides := fun _ => False } :=
  ⟨witness, collision, unsettled_specialis_posterior special later⟩

/-- 'Zaposlenik' read as not covering police officers. -/
def othersOnly : Norm Week Overtime := { eightHours with scope := fun s => s.policeOfficer = false }

/-- On that reading no week falls under both. -/
theorem no_collision_if_police_apart (s : Week) : ¬ Collide twentyHours othersOnly s :=
  fun ⟨h1, h2, _⟩ => Bool.noConfusion (h1.1.1.symm.trans h2.1)

/-- Overtime of at most 8 hours in the week honours both. -/
theorem no_clash_up_to_eight (c : Overtime) (hd : c.hoursPerDay ≤ 4) (h : c.weekly ≤ 8) (s : Week) :
    (c.hoursPerDay ≤ 4 ∧ c.weekly ≤ 20) ∧ ∀ g, eightHours.deontic = .duty g → g s c := by
  refine ⟨⟨hd, by omega⟩, fun g hg => ?_⟩
  cases hg
  exact h

end BihLaw.Findings.Bih2498
