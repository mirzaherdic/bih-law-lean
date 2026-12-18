import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0477, cross-check (MH-596)

Second formalization, written without reading `BihLaw.Findings.Bih0477` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-596 and the texts in
`corpus/fbih/zakon-o-porezu-na-dobit/` (15/16, 15/20) and
`corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit/` (the Tax Administration's consolidation to 39/26).

**The texts.**

* Zakon o porezu na dobit čl. 37 st. 1: "Porezni obveznik ima pravo na porezno priznati rashod u visini dvostrukog
  iznosa bruto-plaće isplaćene novoprimljenim zaposlenima ukoliko ispunjava sljedeće uvjete i to: a) trajanje
  ugovora o radu mora biti najmanje na period 12 mjeseci sa punim radnim vremenom i b) novoprimljeni zaposleni nije
  bio zaposlen kod poreznog obveznika ili povezanog lica u prethodnih pet godina." St. 2 takes the right away only
  where those conditions are not met. The law does not mention subsidies or benefits under other regulations (no
  'subvencij…' or 'povlastic…' in its text); its only rule on combining incentives is čl. 36 st. 8 (one incentive
  "iz ovog člana", i.e. of čl. 36).
* Pravilnik čl. 93 st. 10: "Porezni poticaj iz člana 37. Zakona se ne primjenjuje na novozaposlene radnike za koje
  porezni obveznik koristi povlasticu ili subvencije po osnovu drugih propisa." (čl. 98 st. 2 lets the čl. 37
  incentive be used together with one of čl. 36; that is not a subsidy under other regulations.)
* The Pravilnik is the Federal Minister's bylaw under the law's čl. 60 st. 1 ("procedure za ostvarivanje prava na
  porezne poticaje"); neither text says which prevails.

**Reading.** čl. 37 st. 1 is a permission: where its conditions hold the taxpayer may claim the double gross salary
as a recognised expense. čl. 93 st. 10 excludes the incentive for employees for whom the taxpayer uses a benefit or
subsidy under other regulations: a duty not to claim it for them.

**The witness.** An FBiH company hires a person full time on a 12-month contract, never before employed by the
company or a related person, and receives for that employee an employment subsidy under another regulation (an
employment-promotion programme). The law allows the double deduction; the Pravilnik does not.
-/

namespace BihLaw.Findings.Bih0477CrossCheck

open BihLaw

/-- A taxpayer's newly hired employee, in the year the gross salary is paid. -/
structure Situation where
  /-- an obveznik poreza na dobit of the Federation (čl. 3) -/
  taxpayer : Bool
  /-- a newly hired employee to whom gross salary is paid -/
  newEmployee : Bool
  /-- duration of the employment contract, in months -/
  contractMonths : Nat
  /-- full working time -/
  fullTime : Bool
  /-- employed by the taxpayer or a related person in the previous five years -/
  employedBeforeFiveYears : Bool
  /-- the taxpayer uses a benefit or subsidy under other regulations for this employee -/
  otherBenefitOrSubsidy : Bool

/-- What the taxpayer claims. -/
structure Conduct where
  /-- claims the double gross salary as a recognised expense (the incentive of čl. 37) -/
  claimsIncentive : Bool

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- The law's conditions (čl. 37 st. 1, a and b), which Pravilnik čl. 93 st. 2 and 6 repeat. -/
def incentiveCase (s : Situation) : Prop :=
  s.taxpayer = true ∧ s.newEmployee = true ∧ 12 ≤ s.contractMonths ∧ s.fullTime = true ∧
    s.employedBeforeFiveYears = false

instance (s : Situation) : Decidable (incentiveCase s) := by unfold incentiveCase; infer_instance

/-- Zakon o porezu na dobit čl. 37 st. 1: "Porezni obveznik ima pravo na porezno priznati rashod u visini
dvostrukog iznosa bruto-plaće isplaćene novoprimljenim zaposlenima ukoliko ispunjava sljedeće uvjete i to:
a) trajanje ugovora o radu mora biti najmanje na period 12 mjeseci sa punim radnim vremenom i b) novoprimljeni
zaposleni nije bio zaposlen kod poreznog obveznika ili povezanog lica u prethodnih pet godina." -/
def lawIncentive : Permission Situation Conduct :=
  { source := zpd "čl. 37 st. 1"
    applies := incentiveCase
    allows := fun _ c => c.claimsIncentive = true }

/-- Pravilnik čl. 93 st. 10: "Porezni poticaj iz člana 37. Zakona se ne primjenjuje na novozaposlene radnike za
koje porezni obveznik koristi povlasticu ili subvencije po osnovu drugih propisa." Conditions: the incentive's case
(st. 1, 2, 6). Lawful: claiming it only for an employee with no such benefit or subsidy. -/
def bylawNoSubsidy : Duty Situation Conduct :=
  { source := pravilnik "čl. 93 st. 10"
    applies := incentiveCase
    compliant := fun s c => c.claimsIncentive = true → s.otherBenefitOrSubsidy = false }

def a : Norm Situation Conduct := lawIncentive.toNorm
def b : Norm Situation Conduct := bylawNoSubsidy.toNorm

/-- A new full-time employee on a 12-month contract, never before employed by the company or a related person,
for whom the company receives an employment subsidy under another regulation. -/
def witness : Situation :=
  { taxpayer := true, newEmployee := true, contractMonths := 12, fullTime := true,
    employedBeforeFiveYears := false, otherBenefitOrSubsidy := true }

theorem collision : PermissionConflict lawIncentive bylawNoSubsidy :=
  ⟨witness, ⟨true⟩, by simp [lawIncentive, incentiveCase, witness],
    by simp [bylawNoSubsidy, incentiveCase, witness], rfl, by simp [bylawNoSubsidy, witness]⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- In the witness the law allows the double deduction and the Pravilnik excludes it; a bylaw against its law,
neither yielding: no reconciling rule decides it. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0477CrossCheck
