import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0477: a new full-time employee for whom the employer uses a benefit or subsidy under another regulation: the double deduction allowed (FBiH Zakon o porezu na dobit čl. 37 st. 1) vs excluded (Pravilnik o primjeni Zakona o porezu na dobit čl. 93 st. 10)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 37 is the 15/16 text, in force since the eighth day
after its publication, čl. 62) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit
(Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26;
the Tax Administration's consolidation of 3 June 2026), adopted under čl. 60 st. 1 of the law. Čl. 93 st. 10 is the
88/16 text (88/16 prints it as čl. 93 st. 8, 'po osnovi drugih propisa' in its Croatian edition): 94/19 čl. 6
inserted st. 7 ('Dosadašnji st. (7) i (8) postaju st. (8) i (9).') and 39/26 čl. 2 inserted the present st. 8 ('Dosadašnji stavovi (8) i (9) postaju stavovi (9) i (10).'),
and no amending act words it (read in MH-595 against the eleven amending rulebooks). Both texts govern since 2016.
Formalized in MH-595.

Law čl. 37 st. 1: 'Porezni obveznik ima pravo na porezno priznati rashod u visini dvostrukog iznosa bruto-plaće
isplaćene novoprimljenim zaposlenima ukoliko ispunjava sljedeće uvjete i to: a) trajanje ugovora o radu mora biti
najmanje na period 12 mjeseci sa punim radnim vremenom i b) novoprimljeni zaposleni nije bio zaposlen kod poreznog
obveznika ili povezanog lica u prethodnih pet godina.' St. 2: the right is lost if the conditions of st. 1 are not
respected. The law has no clause against combining the incentive with other benefits (čl. 36 st. 8 allows one
incentive 'iz ovog člana' per period, and speaks only of čl. 36's own two incentives).
Delegation, law čl. 60 st. 1: the rulebook prescribes 'utvrđivanje porezne osnovice, procedure utvrđivanja i naplate
poreza, procedure za ostvarivanje prava na porezne poticaje, oblik, sadržaj, načine i rokove dostavljanja obrazaca
poreznih prijava i druga pitanja od značaja za primjenu ovog zakona'.
Rulebook čl. 93 st. 10: 'Porezni poticaj iz člana 37. Zakona se ne primjenjuje na novozaposlene radnike za koje porezni
obveznik koristi povlasticu ili subvencije po osnovu drugih propisa.'

Readings the proof rests on.
* Law čl. 37 st. 1 grants a right ('ima pravo') whose conditions are the two it lists and a gross salary paid to the new
  employee; it names no condition on other benefits.
* 'bruto-plaće isplaćene novoprimljenim zaposlenima': the dative names the person paid, the new employee; the salary
  is the one the taxpayer, the employer, pays under the employment contract. A subsidy that reimburses the employer for
  part of the salary is paid to the employer by someone else and does not make the salary paid by anyone but the
  employer. That is the reading of the words; the module does not rest on it, since the witness's benefit reimburses no
  part of the salary (`coversSalary = false`), a case rulebook st. 10 excludes too ('povlasticu ili subvencije', any
  benefit for the worker). `collide_with_salary_subsidy` shows the collision for a salary subsidy on that reading.
* Čl. 60 st. 1 lets the rulebook set procedures for using incentives; a further condition of the right is not a
  procedure. Whether the delegation could carry it does not matter for the conflict: a bylaw that denies what its law
  grants collides with it, and *lex superior* names the law.

Modelling choices.
* Situation: a person the taxpayer newly employs; whether the contract is for at least 12 months full time (tač. a);
  whether the person worked for the taxpayer or a related person in the previous five years (tač. b); whether the
  taxpayer pays the person a gross salary in the period; whether the taxpayer uses for that person a benefit or subsidy
  under another regulation; whether that benefit reimburses part of the salary. Conduct: whether the taxpayer claims the
  double deduction for that salary.
* The rulebook's prohibition is stated only for persons who meet the law's conditions, so the model asserts nothing
  the rulebook does not.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0477

/-- A person an FBiH profit taxpayer newly employs, in one tax period. -/
structure NewEmployee where
  /-- The employment contract is for at least 12 months, full time (law čl. 37 st. 1 tač. a). -/
  twelveMonthsFullTime : Bool
  /-- The person was employed by the taxpayer or a related person in the previous five years (tač. b). -/
  employedBeforeByTaxpayerOrRelated : Bool
  /-- The taxpayer pays the person a gross salary in the period. -/
  salaryPaid : Bool
  /-- The taxpayer uses for the person a benefit or subsidy under another regulation (rulebook čl. 93 st. 10). -/
  otherBenefitUsed : Bool
  /-- That benefit reimburses the taxpayer for part of the person's salary. -/
  coversSalary : Bool
  deriving Repr

/-- What the taxpayer does in its tax balance. -/
structure Claim where
  /-- It claims the double deduction of the salary (law čl. 37; rulebook čl. 93, Obrazac PP-812). -/
  doubleDeduction : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- The law's conditions: tač. a and b, and the salary paid by the taxpayer. -/
def LawConditions (s : NewEmployee) : Prop :=
  s.twelveMonthsFullTime = true ∧ s.employedBeforeByTaxpayerOrRelated = false ∧ s.salaryPaid = true

/-- Law čl. 37 st. 1: "Porezni obveznik ima pravo na porezno priznati rashod u visini dvostrukog iznosa bruto-plaće
isplaćene novoprimljenim zaposlenima ukoliko ispunjava sljedeće uvjete i to: a) trajanje ugovora o radu mora biti
najmanje na period 12 mjeseci sa punim radnim vremenom i b) novoprimljeni zaposleni nije bio zaposlen kod poreznog
obveznika ili povezanog lica u prethodnih pet godina."

Conditions encoded: tač. a, tač. b, a gross salary the taxpayer pays the new employee. Allowed: claiming the double
deduction. -/
def doubleDeductionRight : Norm NewEmployee Claim :=
  { source := lawSrc "čl. 37 st. 1"
    scope := LawConditions
    deontic := .permission fun _ c => c.doubleDeduction = true }

/-- Rulebook čl. 93 st. 10: "Porezni poticaj iz člana 37. Zakona se ne primjenjuje na novozaposlene radnike za koje
porezni obveznik koristi povlasticu ili subvencije po osnovu drugih propisa."

Conditions encoded: a new employee who meets the law's conditions, for whom the taxpayer uses a benefit or subsidy under
another regulation. Compliant: no double deduction is claimed. -/
def noIncentiveWithOtherBenefit : Norm NewEmployee Claim :=
  { source := rulebookSrc "čl. 93 st. 10"
    scope := fun s => LawConditions s ∧ s.otherBenefitUsed = true
    deontic := .duty fun _ c => c.doubleDeduction = false }

/-- Witness: a full-time employee on a 12-month contract, new to the taxpayer and its related persons, whose whole
salary the taxpayer pays, and for whom it uses a benefit under another regulation that reimburses no part of it. -/
def witness : NewEmployee :=
  { twelveMonthsFullTime := true, employedBeforeByTaxpayerOrRelated := false, salaryPaid := true,
    otherBenefitUsed := true, coversSalary := false }

theorem collide : Collide doubleDeductionRight noIncentiveWithOtherBenefit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a company employs a previously unemployed person full time on a 12-month contract; the person
never worked for the company or a person related to it, and the company pays the whole gross salary itself. For that
person it also uses a benefit under another regulation (an employment programme or a relief) that reimburses no part of
the salary. Law čl. 37 st. 1: both conditions hold and the salary is paid, so the company has the right to deduct twice
the gross salary. Rulebook čl. 93 st. 10: the incentive does not apply to a new worker for whom the taxpayer uses a
benefit or subsidy under other regulations, so the company may not claim it. The rulebook forbids what the law allows.
It is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict doubleDeductionRight noIncentiveWithOtherBenefit :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On the reading that a salary the employer pays is 'isplaćena' by it however it is financed, the collision holds as
well for a subsidy that reimburses part of the salary (an employment co-financing programme). -/
theorem collide_with_salary_subsidy :
    Collide doubleDeductionRight noIncentiveWithOtherBenefit { witness with coversSalary := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- Control: without another benefit or subsidy the rulebook's paragraph does not apply; the collision is confined to
new employees for whom one is used. -/
theorem no_collision_without_other_benefit (s : NewEmployee) (h : s.otherBenefitUsed = false) :
    ¬ Collide doubleDeductionRight noIncentiveWithOtherBenefit s := by
  intro ⟨_, ⟨⟨_, hb⟩, _⟩, _⟩
  rw [h] at hb
  exact Bool.noConfusion hb

/-- Control: a contract shorter than 12 months or part time is under neither provision (the law gives no right). -/
theorem no_collision_short_contract (s : NewEmployee) (h : s.twelveMonthsFullTime = false) :
    ¬ Collide doubleDeductionRight noIncentiveWithOtherBenefit s := by
  intro ⟨⟨⟨ht, _, _⟩, _⟩, _⟩
  rw [h] at ht
  exact Bool.noConfusion ht

/-- Control: a person who worked for the taxpayer or a related person in the previous five years is under neither. -/
theorem no_collision_if_employed_before (s : NewEmployee) (h : s.employedBeforeByTaxpayerOrRelated = true) :
    ¬ Collide doubleDeductionRight noIncentiveWithOtherBenefit s := by
  intro ⟨⟨⟨_, he, _⟩, _⟩, _⟩
  rw [h] at he
  exact Bool.noConfusion he

end BihLaw.Findings.Bih0477
