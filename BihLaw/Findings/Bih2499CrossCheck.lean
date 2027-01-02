import BihLaw.Defeasible

/-!
# BIH-2499, cross-check (MH-2297)

Unused appropriations of the Bosansko-podrinjski kanton for a multi-year capital project below 500.000 KM: carried
over into the next fiscal year by the canton's law on the execution of the 2026 budget (čl. 24 st. 3), usable only
until 31 January by the FBiH budgets law (čl. 58 st. 1, with čl. 66), whose cases of carry-over (čl. 48, čl. 58
st. 2 and 3 with čl. 2 item 56) the project does not meet. Written from the articles in `corpus/`, without the first
formalization.
-/

namespace BihLaw.Findings.Bih2499CrossCheck

def cantonAct : String :=
  "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu"

def fbihAct : String := "Zakon o budžetima u Federaciji Bosne i Hercegovine"

def cantonSource : Source where
  jurisdiction := .canton "Bosansko-podrinjski"
  rank := .law
  act := cantonAct
  gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26"
  article := "čl. 24 st. 3"

def fbihSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := fbihAct
  gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, \
    5/18, 11/19, 99/19, 25a/22, 7/25, 6/26"
  article := article

/-- An appropriation left unused at the end of its fiscal year. Amounts in KM. -/
structure Appropriation where
  /-- it is approved in the budget of the Bosansko-podrinjski kanton -/
  cantonBudget : Bool
  fiscalYear : Nat
  /-- it finances a capital project -/
  capitalProject : Bool
  /-- how many years the project lasts -/
  projectYears : Nat
  /-- the value of the investment -/
  projectValue : Nat
  /-- the part of the appropriation the framework budget document (DOB) lays in the next year -/
  dobAmount : Nat
  /-- the last day of the next year (1 = 1 January) the DOB's schedule gives for it -/
  dobLastDay : Nat
  /-- 'iz posebnih fondova' -/
  specialFund : Bool
  /-- 'namjenski prihodi i primici' (FBiH law čl. 47, 48) -/
  earmarkedRevenue : Bool
  /-- planned and adopted in the public investment programme -/
  inInvestmentProgramme : Bool
  /-- shown in the table of the overview of multi-year capital investments -/
  inOverview : Bool
  /-- the realization of the investment financed from the budget goes on -/
  goesOn : Bool
  /-- the budget user asked for the carry-over after the end of the fiscal year, with the explanation -/
  requested : Bool

/-- Use of the unused appropriation in the next fiscal year: how much, on which day of that year. -/
structure Use where
  amount : Nat
  day : Nat

/-- FBiH law čl. 2 item 56, for a canton: 'ulaganja u značajniju nabavku stalnih sredstava i kapitalnih transfera u
iznosu od najmanje … 500.000 KM na nivou kantona, što podrazumijeva višegodišnje ulaganje u trajanju od najmanje tri
godine, a koja su planirana i usvojena u programima javnih investicija i dijelom ili u potpunosti se finansiraju iz
sredstava budžeta …'. -/
def FederalMultiYear (s : Appropriation) : Prop :=
  s.capitalProject = true ∧ 500000 ≤ s.projectValue ∧ 3 ≤ s.projectYears ∧
    s.inInvestmentProgramme = true

/-- Canton, čl. 24 st. 3: 'Апропријације у сврху финансирања вишегодишњих капиталних пројеката преносе се у наредну
фискалну годину према износима и временском распореду утврђеном у ДОБ-у.' The law covers the 2026 budget of the canton
(čl. 1, 4 st. 2). A project of several years is one of more than one; the article names no amount. Carried over,
the appropriation may be used in the next year within the amounts and the schedule of the DOB.
Čl. 82: 'У случају да су одредбе других закона и прописа у супротности са овим Законом, примјењиваће се овај Закон'
is `overrides`; it can order only norms of the canton's own legal order. Čl. 81 sends to the FBiH law only
questions 'која нису регулисана овим Законом', so the article does not yield. -/
def cantonCarryOver : Norm Appropriation Use where
  source := cantonSource
  enacted := 20251229
  scope := fun s => s.cantonBudget = true ∧ s.fiscalYear = 2026 ∧ s.capitalProject = true ∧
    2 ≤ s.projectYears ∧ 0 < s.dobAmount
  overrides := fun src => src.act ≠ cantonAct
  deontic := .permission fun s c => c.amount ≤ s.dobAmount ∧ c.day ≤ s.dobLastDay ∧ c.day ≤ 365

/-- FBiH law čl. 48: 'Namjenski prihodi i primici koji nisu iskorišteni u prethodnoj godini prenose se u budžet za
tekuću budžetsku godinu.' -/
def earmarked : Exception Appropriation where
  source := fbihSource "čl. 48"
  holds := fun s => s.earmarkedRevenue = true

/-- FBiH law čl. 58 st. 2: 'Aproprijacije se mogu prenositi u narednu fiskalnu godinu za finansiranje kapitalnih
projekata iz posebnih fondova.' -/
def fromSpecialFunds : Exception Appropriation where
  source := fbihSource "čl. 58 st. 2"
  holds := fun s => s.capitalProject = true ∧ s.specialFund = true

/-- FBiH law čl. 58 st. 3: 'Aproprijacije se mogu prenositi … za finansiranje višegodišnjih kapitalnih ulaganja iz
usvojenih programa javnih investicija, a koji su iskazani u tabeli pregleda višegodišnjih kapitalnih ulaganja. Iste se
prenose pod uslovom da se nastavlja realizacija ulaganja …, a na osnovu zahtjeva budžetskog korisnika …', the
investments being those of čl. 2 item 56. -/
def multiYearInvestment : Exception Appropriation where
  source := fbihSource "čl. 58 st. 3, čl. 2 st. 1 tač. 56"
  holds := fun s => FederalMultiYear s ∧ s.inOverview = true ∧ s.goesOn = true ∧ s.requested = true

/-- FBiH law čl. 58 st. 1: 'Odobrene aproprijacije za fiskalnu godinu mogu se koristiti do 31. januara naredne
godine', applied 'shodno' to the execution of the budgets of cantons (čl. 66). Read as a limit: after 31 January an
appropriation is no longer used, outside the cases of čl. 48 and čl. 58 st. 2 and 3. Čl. 105: 'U slučaju da su odredbe
drugih zakona i propisa u suprotnosti sa ovim zakonom, primjenjivat će se ovaj zakon' is `overrides`. -/
def federalLimit : Norm Appropriation Use where
  source := fbihSource "čl. 58 st. 1, čl. 66"
  enacted := 20140102
  scope := fun s => s.cantonBudget = true ∧ 2014 ≤ s.fiscalYear
  exceptions := [earmarked, fromSpecialFunds, multiYearInvestment]
  overrides := fun src => src.act ≠ fbihAct
  deontic := .duty fun _ c => 0 < c.amount → c.day ≤ 31

/-- A four-year project of 300.000 KM in the adopted investment programme, its unused 100.000 KM laid in the next year
by the DOB, until the end of June; no special fund, no earmarked revenue. -/
def witness : Appropriation where
  cantonBudget := true
  fiscalYear := 2026
  capitalProject := true
  projectYears := 4
  projectValue := 300000
  dobAmount := 100000
  dobLastDay := 181
  specialFund := false
  earmarkedRevenue := false
  inInvestmentProgramme := true
  inOverview := true
  goesOn := true
  requested := true

theorem canton_applies : cantonCarryOver.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [cantonCarryOver, witness])

theorem federal_applies : federalLimit.applies witness := by
  refine ⟨by simp [federalLimit, witness], ?_⟩
  simp [federalLimit, earmarked, fromSpecialFunds, multiYearInvestment, FederalMultiYear, witness]

/-- The witness: the canton's 2026 budget has an appropriation for a four-year capital project of 300.000 KM; 100.000
KM of it are unused and the DOB lays them in the first half of 2027. On 1 March 2027 (day 60) the canton's čl. 24 st. 3
lets the user spend them; the FBiH čl. 58 st. 1 ended their use on 31 January, and the project, below 500.000 KM,
is no multi-year capital investment of st. 3. The laws belong to two legal orders, so *specialis*, *posterior* and the
two priority clauses (čl. 82, čl. 105) do not order them. -/
theorem conflict : GenuineConflict cantonCarryOver federalLimit := by
  refine ⟨witness, ⟨canton_applies, federal_applies, ⟨100000, 60⟩, ?_, ?_⟩, ?_⟩
  · simp [witness]
  · simp
  · exact unsettled_of_order_ne (by simp [cantonCarryOver, federalLimit, cantonSource, fbihSource])
      (fun h => h) (fun h => h)

/-! ## Controls: the readings that would remove the collision -/

/-- The canton's article with 'вишегодишњи капитални пројекти' read as the investments of the FBiH law's definition
(čl. 2 item 56), and carried over under the conditions of its čl. 58 st. 3. -/
def cantonFederalTerm : Norm Appropriation Use :=
  { cantonCarryOver with
    scope := fun s => cantonCarryOver.scope s ∧ multiYearInvestment.holds s }

/-- On that reading nothing collides. The canton's law neither defines the term nor refers to the definition. -/
theorem no_conflict_if_federal_term : ¬ GenuineConflict cantonFederalTerm federalLimit := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact hb.2 multiYearInvestment (by simp [federalLimit]) ha.1.2

/-- Čl. 58 st. 1 read only as a permission, without a limit: two permissions do not collide. -/
theorem no_conflict_if_no_limit :
    ¬ GenuineConflict cantonCarryOver
      { federalLimit with deontic := .permission fun _ c => c.day ≤ 31 } := by
  rintro ⟨_, ⟨_, _, h⟩, _⟩
  exact h

end BihLaw.Findings.Bih2499CrossCheck
