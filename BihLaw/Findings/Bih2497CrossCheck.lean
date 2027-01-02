import BihLaw.Defeasible

/-!
# BIH-2497, cross-check (MH-2295)

Second formalization, written from the claim and the articles in `corpus/` without the first module.

Srednjobosanski kanton: the budget execution law for 2026 lets the Government set the holiday allowance (regres) for
every budget user; the police pay law fixes it at half of the average net pay in the Federation.
-/

namespace BihLaw.Findings.Bih2497CrossCheck

/-- Where the person works. The Ministry of Internal Affairs with its police administration is paid from the budget
(police pay law čl. 3 st. 1; budget execution law čl. 21 st. 2 names that law among those for 'budžetski korisnici'). -/
inductive Employer where
  | policeAdministration
  | otherBudgetUser
  | outsideBudget
  deriving DecidableEq

def Employer.BudgetUser (e : Employer) : Prop := e ≠ .outsideBudget

/-- One person's holiday allowance in one calendar year. Amounts in fening. -/
structure Case where
  year : Nat
  employer : Employer
  /-- Police pay law čl. 2 tač. a: 'policijski službenik Ministarstva zaposlen u Upravi policije'. -/
  policeOfficer : Bool
  /-- Police pay law čl. 25 st. 2: 'u toku tekuće kalendarske godine ima pravo na godišnji odmor'. -/
  annualLeaveRight : Bool
  /-- 'prosječn[a] netoplać[a] isplaćen[a] u Federaciji, prema posljednjem objavljenom statističkom podatku' -/
  averageNetPay : Nat
  /-- what the budget plans for this person's allowance -/
  planned : Nat

/-- The amount at which the allowance is set and paid. -/
abbrev Amount := Nat

def order : Jurisdiction := .canton "Srednjobosanski"

def budgetSource : Source :=
  { jurisdiction := order, rank := .law
    act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu"
    gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26"
    article := "čl. 21 st. 3" }

def policeSource : Source :=
  { jurisdiction := order, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26"
    article := "čl. 25 st. 1" }

/-- Police pay law čl. 34: čl. 24 and 25 'počet će se primjenjivati idućega mjeseca od dana potpisivanja izmjena i
dopuna Kolektivnog ugovora za službenike organa uprave i sudske vlasti u Federaciji Bosne i Hercegovine, kojim su
regulirane ove naknade'. The day of that signing is not in the corpus. -/
def started : OpenTerm Case :=
  { term := "počet će se primjenjivati idućega mjeseca od dana potpisivanja izmjena i dopuna Kolektivnog ugovora za službenike organa uprave i sudske vlasti u Federaciji Bosne i Hercegovine, kojim su regulirane ove naknade"
    source := { policeSource with article := "čl. 34" }
    decidedBy := "the body that pays the allowance, from the signed amendments to the collective agreement"
    why := "the amendments to the collective agreement and the day they were signed are not in the corpus" }

/-- Čl. 21 st. 3: 'Visinu naknade za korištenje godišnjeg odmora (regresa) za sve korisnike Budžeta utvrđuje Vlada
Kantona, na prijedlog Ministarstva finansija.' St. 1 limits payment to the means planned. The law is for the year 2026
(čl. 58), in force on 6. 1. 2026: a date of validity, so an exception. Čl. 57: 'Ako drugi zakoni i propisi sadrže
odredbe o načinu izvršavanja Budžeta te o pravima i obavezama korisnika budžetskih sredstava koje su u suprotnosti s
ovim Zakonom, primjenjuju se odredbe ovog Zakona': taken here at its widest, as reaching the staff's allowances. -/
def governmentSets : Norm Case Amount :=
  { source := budgetSource
    enacted := 20260106
    scope := fun s => s.employer.BudgetUser
    exceptions := [⟨{ budgetSource with article := "čl. 58" }, fun s => s.year ≠ 2026⟩]
    overrides := fun src => src.act ≠ budgetSource.act
    deontic := .permission fun s c => c ≤ s.planned }

/-- Čl. 25 st. 1: 'Policijski službenik ima pravo na naknadu za regres za korištenje godišnjega odmora u iznosu od 50%
prosječne netoplaće isplaćene u Federaciji, prema posljednjem objavljenom statističkom podatku Federalnog zavoda za
statistiku'; st. 2: who has a right to annual leave in the year. Exceptions: čl. 34 (not yet applied) and čl. 4 tač. c
(payment 'samo do visine sredstava planiranih u Budžetu'). St. 1 was last worded by 6/19, in force on 24. 5. 2019;
8/26 left čl. 25 alone. -/
def halfOfAverage : Norm Case Amount :=
  { source := policeSource
    enacted := 20190524
    scope := fun s => s.employer = .policeAdministration ∧ s.policeOfficer = true ∧ s.annualLeaveRight = true
    exceptions :=
      [⟨{ policeSource with article := "čl. 34" }, fun s => ¬ started.Holds s⟩,
       ⟨{ policeSource with article := "čl. 4 tač. c" }, fun s => 2 * s.planned < s.averageNetPay⟩]
    deontic := .duty fun s c => 2 * c = s.averageNetPay }

/-- A police officer with a right to annual leave in 2026; the average net pay is taken as 1.600,00 KM and the plan
covers half of it (figures chosen for the example). -/
def witness : Case :=
  { year := 2026, employer := .policeAdministration, policeOfficer := true, annualLeaveRight := true
    averageNetPay := 160000, planned := 80000 }

theorem collide (h : Determined [started] witness) : Collide governmentSets halfOfAverage witness := by
  have h' : started.Holds witness := h _ (by simp)
  refine ⟨⟨by simp [governmentSets, witness, Employer.BudgetUser], ?_⟩,
    ⟨by simp [halfOfAverage, witness], ?_⟩, 50000, ?_, ?_⟩
  · simp [governmentSets, witness]
  · intro e he
    simp only [halfOfAverage, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact fun hn => hn h'
    · simp [witness]
  · simp [governmentSets, witness]
  · simp [halfOfAverage, witness]

/-- The police rule is the narrower one: officers only, among the staff of all budget users. -/
theorem police_special : PrevailsBy .specialis halfOfAverage governmentSets := by
  refine ⟨rfl, rfl, ?_, { witness with employer := .otherBudgetUser }, ?_, ?_⟩
  · intro t h
    simp only [halfOfAverage] at h
    simp [governmentSets, Employer.BudgetUser, h.1]
  · simp [governmentSets, witness, Employer.BudgetUser]
  · simp [halfOfAverage, witness]

/-- The budget execution law is the later one. -/
theorem budget_later : PrevailsBy .posterior governmentSets halfOfAverage := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [governmentSets, halfOfAverage, budgetSource, policeSource]

/-- **The conflict.** For an officer with a right to annual leave in 2026 the Government may set the allowance at, say,
500 KM under čl. 21 st. 3 of the budget execution law, while čl. 25 of the police pay law gives 800 KM (half of an
average of 1.600 KM). The officer works for a budget user, so both rules apply. The earlier law is
the special one; the later law is the general one and has the clause of čl. 57: the rules point opposite ways. -/
theorem conflict (h : Determined [started] witness) : GenuineConflict governmentSets halfOfAverage :=
  ⟨witness, collide h, (unsettled_specialis_posterior police_special budget_later).2,
    (unsettled_specialis_posterior police_special budget_later).1⟩

/-! ## Controls: the other readings -/

/-- Čl. 57 read as speaking of the budget bodies only, not of their staff's allowances. -/
def governmentSetsNoClause : Norm Case Amount := { governmentSets with overrides := fun _ => False }

/-- The result does not rest on čl. 57. -/
theorem conflict_without_clause (h : Determined [started] witness) :
    GenuineConflict governmentSetsNoClause halfOfAverage :=
  ⟨witness, collide h, (unsettled_specialis_posterior (b := governmentSetsNoClause) police_special budget_later).2,
    (unsettled_specialis_posterior (b := governmentSetsNoClause) police_special budget_later).1⟩

/-- The power read as leaving alone the allowances another law fixes, from čl. 21 st. 1: 'Sredstva za plate i naknade
osiguravaju se budžetskim korisnicima na osnovu zakona i drugih propisa kojima su uređene plate i naknade'. -/
def governmentSetsTheRest : Norm Case Amount :=
  { governmentSets with
    exceptions := ⟨{ budgetSource with article := "čl. 21 st. 1" }, fun s => halfOfAverage.scope s⟩
      :: governmentSets.exceptions }

/-- Read so, nothing collides. St. 1 speaks of the means for the allowances; st. 3 has the amount, 'za sve korisnike
Budžeta', which speaks against leaving anyone out. -/
theorem no_conflict_if_fixed_allowances_left_out :
    ¬ GenuineConflict governmentSetsTheRest halfOfAverage := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self _ _, hg.1.2.1.1⟩) hg

/-- The budget year read as a condition of čl. 21 st. 3, not as its period of validity. -/
def governmentSets2026 : Norm Case Amount :=
  { governmentSets with scope := fun s => s.employer.BudgetUser ∧ s.year = 2026 }

/-- Then the conditions cross and the later law prevails. Dates of validity do not enter the comparison of two rules,
so this is not the reading taken. -/
theorem settled_if_year_is_condition : Settled governmentSets2026 halfOfAverage := by
  refine ⟨⟨.posterior, rfl, budget_later⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have := h.2.2.1 { witness with year := 2027 } (by simp [halfOfAverage, witness])
    simp [governmentSets2026, witness] at this
  | posterior =>
    have := h.2.2.2.2
    simp [governmentSets2026, governmentSets, halfOfAverage] at this
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · simp [halfOfAverage, policeSource, order] at h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2497CrossCheck
