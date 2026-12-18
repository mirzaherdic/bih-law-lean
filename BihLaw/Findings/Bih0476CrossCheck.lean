import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0476, cross-check (MH-596)

Second formalization, written without reading `BihLaw.Findings.Bih0476` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-596 and the texts in
`corpus/fbih/zakon-o-porezu-na-dobit/` (15/16, 15/20) and
`corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit/` (the Tax Administration's consolidation to 39/26).

**The texts.**

* Zakon o porezu na dobit čl. 37 st. 1: "Porezni obveznik ima pravo na porezno priznati rashod u visini dvostrukog
  iznosa bruto-plaće isplaćene novoprimljenim zaposlenima ukoliko ispunjava sljedeće uvjete i to: a) trajanje
  ugovora o radu mora biti najmanje na period 12 mjeseci sa punim radnim vremenom i b) novoprimljeni zaposleni nije
  bio zaposlen kod poreznog obveznika ili povezanog lica u prethodnih pet godina." St. 2 takes the right away only
  where the conditions of st. 1 are not met. The law nowhere names the employee's domicile or residence (no
  'prebivalište' or 'boravište' in its text); čl. 2 defines no 'zaposleni'.
* Pravilnik čl. 93 st. 1: the base is reduced "na način i pod uslovima utvrđenim Zakonom i ovim Pravilnikom";
  st. 2 and 6 repeat the law's two conditions; st. 8: "Umanjenje utvrđene porezne osnovice iz stava (1) ovog člana
  po osnovu upošljavanja se odnosi na upošljavanje lica koja imaju prebivalište ili boravište na teriotoriji Bosne i
  Hercegovine." (the misprint 'teriotoriji' as published).
* The Pravilnik is the Federal Minister's bylaw under the law's čl. 60 st. 1 ("procedure za ostvarivanje prava na
  porezne poticaje"); a procedure, not a further condition of the right. Neither text says which prevails.

**Reading.** čl. 37 st. 1 is a permission: where its conditions hold the taxpayer may claim the double gross salary
as a recognised expense. čl. 93 st. 8 limits the reduction to employing persons with domicile or residence in BiH:
a duty not to claim it for other employees.

**The witness.** An FBiH company hires a person who has neither domicile nor residence in Bosnia and Herzegovina
(a person living abroad, employed full time on a contract of 12 months), never before employed by the company or a
related person. The law allows the double deduction for that employee's gross salary; the Pravilnik does not.
-/

namespace BihLaw.Findings.Bih0476CrossCheck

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
  /-- the employee has domicile or residence (prebivalište ili boravište) in BiH -/
  domicileOrResidenceInBiH : Bool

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

/-- Pravilnik čl. 93 st. 8: "Umanjenje utvrđene porezne osnovice iz stava (1) ovog člana po osnovu upošljavanja se
odnosi na upošljavanje lica koja imaju prebivalište ili boravište na teriotoriji Bosne i Hercegovine." Conditions:
the incentive's case (st. 1, 2, 6). Lawful: claiming it only for an employee with domicile or residence in BiH. -/
def bylawResidence : Duty Situation Conduct :=
  { source := pravilnik "čl. 93 st. 8"
    applies := incentiveCase
    compliant := fun s c => c.claimsIncentive = true → s.domicileOrResidenceInBiH = true }

def a : Norm Situation Conduct := lawIncentive.toNorm
def b : Norm Situation Conduct := bylawResidence.toNorm

/-- A new full-time employee on a 12-month contract, never before employed by the company or a related person,
with neither domicile nor residence in BiH. -/
def witness : Situation :=
  { taxpayer := true, newEmployee := true, contractMonths := 12, fullTime := true,
    employedBeforeFiveYears := false, domicileOrResidenceInBiH := false }

theorem collision : PermissionConflict lawIncentive bylawResidence :=
  ⟨witness, ⟨true⟩, by simp [lawIncentive, incentiveCase, witness],
    by simp [bylawResidence, incentiveCase, witness], rfl, by simp [bylawResidence, witness]⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- In the witness the law allows the double deduction and the Pravilnik forbids it; a bylaw against its law,
neither yielding: no reconciling rule decides it. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0476CrossCheck
