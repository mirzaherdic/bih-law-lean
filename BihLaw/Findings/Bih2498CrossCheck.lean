import BihLaw.Defeasible

/-!
# BIH-2498, cross-check (MH-2295)

Second formalization, written from the claim and the articles in `corpus/` without the first module.

Srednjobosanski kanton: the budget execution law for 2026 limits an employee's overtime to eight hours a week; the law
on police officers lets an officer be ordered to work up to four hours of overtime a day and twenty a week.
-/

namespace BihLaw.Findings.Bih2498CrossCheck

/-- Where the person works. The police administration stands in the Ministry of Internal Affairs (law on police
officers čl. 2 st. 1), paid from the budget. -/
inductive Employer where
  | policeAdministration
  | otherBudgetUser
  | outsideBudget
  deriving DecidableEq

def Employer.BudgetUser (e : Employer) : Prop := e ≠ .outsideBudget

/-- One employee's working week. -/
structure Week where
  year : Nat
  employer : Employer
  policeOfficer : Bool
  /-- 'Ako je potrebno obaviti' -/
  necessary : Bool
  /-- 'hitan posao' -/
  urgentWork : Bool
  /-- 'zadatak do određenoga roka' -/
  taskWithDeadline : Bool
  /-- 'u određenome vremenskom razdoblju' -/
  taskInSetPeriod : Bool

/-- Overtime ordered and worked in the week, in minutes for each day. -/
abbrev Overtime := List Nat

def total (c : Overtime) : Nat := c.foldr (· + ·) 0

def order : Jurisdiction := .canton "Srednjobosanski"

def budgetSource : Source :=
  { jurisdiction := order, rank := .law
    act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu"
    gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26"
    article := "čl. 21 st. 8" }

def policeSource : Source :=
  { jurisdiction := order, rank := .law
    act := "Zakon o policijskim službenicima Kantona Središnja Bosna"
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24"
    article := "čl. 100 st. 1, 2" }

/-- Čl. 100 st. 1: 'Ako je potrebno obaviti hitan posao ili zadatak do određenoga roka ili u određenome vremenskom
razdoblju, izdat će se naredba policijskim službenicima za prekovremeni rad.' St. 2: it 'može trajati do četiri sata
dnevno i ne više od 20 sati tjedno'. St. 1 gives the power to order the work, st. 2 how far it goes. Čl. 2 st. 1: the
officers of the police administration.

Čl. 97 (words on other laws): 'ostali zakoni te kolektivni ugovori kojima se uređuju prava i obveze iz radnih odnosa
primjenjuju se na policijske službenike … ako nije drugačije određeno ovim zakonom'; taken into the controls below.

The date: adopted on 16. 10. 2006, published in 12/06, in force on the eighth day (čl. 139). The issue's day was not
read; the day of adoption stands here as the earliest possible. Only its order before 2026 matters, and čl. 100 has not
been amended. -/
def officersOvertime : Norm Week Overtime :=
  { source := policeSource
    enacted := 20061016
    scope := fun s => s.employer = .policeAdministration ∧ s.policeOfficer = true ∧ s.necessary = true ∧
      (s.urgentWork = true ∨ s.taskWithDeadline = true ∨ s.taskInSetPeriod = true)
    deontic := .permission fun _ c => c.length = 7 ∧ (∀ d ∈ c, d ≤ 4 * 60) ∧ total c ≤ 20 * 60 }

/-- Čl. 21 st. 8: 'Prekovremeni rad zaposlenika može trajati najviše osam sati sedmično, o čemu rješenjem odlučuje
rukovodilac.' The staff of budget users (the article's st. 1, 6), with no exception for anyone. For the year 2026
(čl. 58), in force on 6. 1. 2026: a date of validity, so an exception. Čl. 57 (other laws on 'prava i obaveze korisnika
budžetskih sredstava' contrary to this law give way) is taken at its widest. -/
def eightHours : Norm Week Overtime :=
  { source := budgetSource
    enacted := 20260106
    scope := fun s => s.employer.BudgetUser
    exceptions := [⟨{ budgetSource with article := "čl. 58" }, fun s => s.year ≠ 2026⟩]
    overrides := fun src => src.act ≠ budgetSource.act
    deontic := .duty fun _ c => total c ≤ 8 * 60 }

/-- In a week of 2026 a police officer has to finish a task by a set day. -/
def witness : Week :=
  { year := 2026, employer := .policeAdministration, policeOfficer := true, necessary := true
    urgentWork := false, taskWithDeadline := true, taskInSetPeriod := false }

theorem collide : Collide officersOvertime eightHours witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by simp [officersOvertime, witness]),
    ⟨by simp [eightHours, witness, Employer.BudgetUser], ?_⟩, [180, 180, 180, 180, 0, 0, 0], ?_, ?_⟩
  · simp [eightHours, witness]
  · simp [officersOvertime, total]
  · simp [eightHours, total]

/-- The police rule is the narrower one. -/
theorem police_special : PrevailsBy .specialis officersOvertime eightHours := by
  refine ⟨rfl, rfl, ?_, { witness with employer := .otherBudgetUser }, ?_, ?_⟩
  · intro t h
    simp only [officersOvertime] at h
    simp [eightHours, Employer.BudgetUser, h.1]
  · simp [eightHours, witness, Employer.BudgetUser]
  · simp [officersOvertime, witness]

/-- The budget execution law is the later one. -/
theorem budget_later : PrevailsBy .posterior eightHours officersOvertime := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [eightHours, officersOvertime, budgetSource, policeSource]

/-- **The conflict.** A task must be finished by a set day, and the officer is ordered to work three hours of overtime
on each of four days: twelve hours. Čl. 100 of the law on police officers allows it (not over four a day, not over
twenty a week); čl. 21 st. 8 of the budget execution law stops every employee of a budget user at eight. The earlier
law is the special one, the later law is general and has the clause of čl. 57: the rules point opposite ways. -/
theorem conflict : GenuineConflict officersOvertime eightHours :=
  ⟨witness, collide, unsettled_specialis_posterior police_special budget_later⟩

/-! ## Controls: the other readings -/

/-- Whatever priority clauses are read into the two laws (čl. 97 of the law on police officers, čl. 57 of the budget
execution law, both or neither), the conflict stays. -/
theorem conflict_whatever_clauses (o₁ o₂ : Source → Prop) :
    GenuineConflict { officersOvertime with overrides := o₁ } { eightHours with overrides := o₂ } :=
  ⟨witness, collide, unsettled_specialis_posterior (a := { officersOvertime with overrides := o₁ })
    (b := { eightHours with overrides := o₂ }) police_special budget_later⟩

/-- Čl. 100 st. 2 read as a bare limit, with no power behind it. -/
def officersLimit : Norm Week Overtime :=
  { officersOvertime with
    deontic := .duty fun _ c => c.length = 7 ∧ (∀ d ∈ c, d ≤ 4 * 60) ∧ total c ≤ 20 * 60 }

/-- Two limits can both be kept: nothing collides. St. 1 gives the power to order the work, so this is not the reading
taken. -/
theorem no_conflict_if_bare_limit : ¬ GenuineConflict officersLimit eightHours := by
  intro ⟨_, hg⟩
  exact hg.1.2.2 [0, 0, 0, 0, 0, 0, 0] (by simp [officersLimit, eightHours, total])

/-- The budget year read as a condition of čl. 21 st. 8, not as its period of validity. -/
def eightHours2026 : Norm Week Overtime :=
  { eightHours with scope := fun s => s.employer.BudgetUser ∧ s.year = 2026 }

/-- Then the conditions cross and the later law prevails. Dates of validity do not enter the comparison of two rules,
so this is not the reading taken. -/
theorem settled_if_year_is_condition : Settled eightHours2026 officersOvertime := by
  refine ⟨⟨.posterior, rfl, budget_later⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have := h.2.2.1 { witness with year := 2027 } (by simp [officersOvertime, witness])
    simp [eightHours2026, witness] at this
  | posterior =>
    have := h.2.2.2.2
    simp [eightHours2026, eightHours, officersOvertime] at this
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · simp [officersOvertime, policeSource, order] at h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2498CrossCheck
