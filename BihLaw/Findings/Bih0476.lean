import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0476: a new full-time employee on a 24-month contract with neither domicile nor residence in Bosnia and Herzegovina: the double deduction allowed (FBiH Zakon o porezu na dobit čl. 37 st. 1) vs not allowed (Pravilnik o primjeni Zakona o porezu na dobit čl. 93 st. 8, a contrario)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 37 is the 15/16 text, in force since the eighth day
after its publication, čl. 62) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit
(Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26;
the Tax Administration's consolidation of 3 June 2026), adopted under čl. 60 st. 1 of the law. Čl. 93 st. 8 was added
by 39/26 (Pravilnik o izmjeni i dopuni …, čl. 2: 'U članu 93. iza stava(7) dodaje se novi stav(8) …'; read in MH-595 in
the Tax Administration's copy of 39/26), which enters into force 'narednog dana od dana objavljivanja' (čl. 3); the
consolidation's footnote dates its publication 22 May 2026. So st. 8 governs from May 2026; the witness's tax period,
2027, is wholly after it. Formalized in MH-595.

Law čl. 37 st. 1: 'Porezni obveznik ima pravo na porezno priznati rashod u visini dvostrukog iznosa bruto-plaće
isplaćene novoprimljenim zaposlenima ukoliko ispunjava sljedeće uvjete i to: a) trajanje ugovora o radu mora biti
najmanje na period 12 mjeseci sa punim radnim vremenom i b) novoprimljeni zaposleni nije bio zaposlen kod poreznog
obveznika ili povezanog lica u prethodnih pet godina.' St. 2: the taxpayer loses the right if it did not respect the
conditions of st. 1. Čl. 37 has no other paragraph and delegates nothing.
Delegation, law čl. 60 st. 1: the rulebook prescribes 'utvrđivanje porezne osnovice, procedure utvrđivanja i naplate
poreza, procedure za ostvarivanje prava na porezne poticaje, oblik, sadržaj, načine i rokove dostavljanja obrazaca
poreznih prijava i druga pitanja od značaja za primjenu ovog zakona'.
Rulebook čl. 93 st. 8 (39/26): 'Umanjenje utvrđene porezne osnovice iz stava (1) ovog člana po osnovu upošljavanja se
odnosi na upošljavanje lica koja imaju prebivalište ili boravište na teriotoriji Bosne i Hercegovine.' (St. 1: the base
is reduced by the gross salary of new employees 'na način i pod uslovima utvrđenim Zakonom i ovim Pravilnikom'; st. 2
and 6 restate the law's conditions a and b.)

Readings the proof rests on.
* Law čl. 37 st. 1 grants a right ('ima pravo'): a permission to deduct, whose conditions are the two the paragraph
  lists ('ukoliko ispunjava sljedeće uvjete i to: a) … i b) …'), and the salary paid to the new employee. Nothing else
  in the law limits the incentive by the employee's domicile or residence (čl. 36 and 37 are the whole chapter VII;
  čl. 2 st. 1 imports other laws' meanings of terms, and 'zaposleni' has none of that kind).
* Rulebook čl. 93 st. 8 is read *a contrario*: the reduction 'se odnosi na' the employment of persons with domicile or
  residence in Bosnia and Herzegovina, so the employment of anyone else gives none. Read otherwise the paragraph would
  say nothing.
* Čl. 60 st. 1 lets the rulebook set procedures for using incentives and other questions of the law's application; a
  new condition of the right is neither. Whether the delegation could carry it does not matter for the conflict: a bylaw
  that denies what its law grants collides with it, and *lex superior* names the law.

Modelling choices.
* Situation: a person the taxpayer newly employs; whether the contract is for at least 12 months full time (tač. a);
  whether the person worked for the taxpayer or a person related to it in the previous five years (tač. b; rulebook
  st. 6 and 9 with law čl. 44 st. 3); whether the taxpayer pays the person a gross salary in the period; whether the
  person has domicile or residence in Bosnia and Herzegovina. Conduct: whether the taxpayer claims the double deduction
  for that salary.
* The rulebook's prohibition is stated only for persons who meet the law's conditions, so the model asserts nothing
  the rulebook does not.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0476

/-- A person an FBiH profit taxpayer newly employs, in one tax period. -/
structure NewEmployee where
  /-- The employment contract is for at least 12 months, full time (law čl. 37 st. 1 tač. a). -/
  twelveMonthsFullTime : Bool
  /-- The person was employed by the taxpayer or a related person in the previous five years (tač. b). -/
  employedBeforeByTaxpayerOrRelated : Bool
  /-- The taxpayer pays the person a gross salary in the period. -/
  salaryPaid : Bool
  /-- The person has domicile or residence ('prebivalište ili boravište') in Bosnia and Herzegovina. -/
  domicileOrResidenceInBiH : Bool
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

/-- The law's conditions: tač. a and b, and the salary paid. -/
def LawConditions (s : NewEmployee) : Prop :=
  s.twelveMonthsFullTime = true ∧ s.employedBeforeByTaxpayerOrRelated = false ∧ s.salaryPaid = true

/-- Law čl. 37 st. 1: "Porezni obveznik ima pravo na porezno priznati rashod u visini dvostrukog iznosa bruto-plaće
isplaćene novoprimljenim zaposlenima ukoliko ispunjava sljedeće uvjete i to: a) trajanje ugovora o radu mora biti
najmanje na period 12 mjeseci sa punim radnim vremenom i b) novoprimljeni zaposleni nije bio zaposlen kod poreznog
obveznika ili povezanog lica u prethodnih pet godina."

Conditions encoded: tač. a, tač. b, a gross salary paid to the new employee. Allowed: claiming the double deduction. -/
def doubleDeductionRight : Norm NewEmployee Claim :=
  { source := lawSrc "čl. 37 st. 1"
    scope := LawConditions
    deontic := .permission fun _ c => c.doubleDeduction = true }

/-- Rulebook čl. 93 st. 8 (a contrario): "Umanjenje utvrđene porezne osnovice iz stava (1) ovog člana po osnovu
upošljavanja se odnosi na upošljavanje lica koja imaju prebivalište ili boravište na teriotoriji Bosne i Hercegovine."

Conditions encoded: a new employee who meets the law's conditions and has neither domicile nor residence in Bosnia and
Herzegovina. Compliant: no double deduction is claimed. -/
def onlyResidentsOfBiH : Norm NewEmployee Claim :=
  { source := rulebookSrc "čl. 93 st. 8 (a contrario)"
    scope := fun s => LawConditions s ∧ s.domicileOrResidenceInBiH = false
    deontic := .duty fun _ c => c.doubleDeduction = false }

/-- Witness: a full-time employee on a 24-month contract, new to the taxpayer and its related persons, paid a salary,
with domicile in Croatia and neither domicile nor residence in Bosnia and Herzegovina. -/
def witness : NewEmployee :=
  { twelveMonthsFullTime := true, employedBeforeByTaxpayerOrRelated := false, salaryPaid := true,
    domicileOrResidenceInBiH := false }

theorem collide : Collide doubleDeductionRight onlyResidentsOfBiH witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: on 4 January 2027 a company in Mostar employs full time, on a 24-month contract, a person who
lives in Croatia, has neither domicile nor residence registered in Bosnia and Herzegovina and commutes daily (for
example a citizen of Bosnia and Herzegovina who lives in Croatia), and who never worked for the company or a person
related to it. It pays the person's salary through 2027. Law čl. 37 st. 1: both conditions hold, so the company has the
right to deduct twice the gross salary in its 2027 tax balance. Rulebook čl. 93 st. 8 (in force since May 2026): the
reduction is only for the employment of persons with domicile or residence in Bosnia and Herzegovina, so the company may
not claim it. The rulebook forbids what the law allows. It is a bylaw of the law and neither yields, so no reconciling
rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict doubleDeductionRight onlyResidentsOfBiH :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: an employee with domicile or residence in Bosnia and Herzegovina is outside the rulebook's prohibition; the
collision is confined to persons with neither. -/
theorem no_collision_if_resident (s : NewEmployee) (h : s.domicileOrResidenceInBiH = true) :
    ¬ Collide doubleDeductionRight onlyResidentsOfBiH s := by
  intro ⟨_, ⟨⟨_, hr⟩, _⟩, _⟩
  rw [h] at hr
  exact Bool.noConfusion hr

/-- Control: a contract shorter than 12 months or part time is under neither provision (the law gives no right). -/
theorem no_collision_short_contract (s : NewEmployee) (h : s.twelveMonthsFullTime = false) :
    ¬ Collide doubleDeductionRight onlyResidentsOfBiH s := by
  intro ⟨⟨⟨ht, _, _⟩, _⟩, _⟩
  rw [h] at ht
  exact Bool.noConfusion ht

/-- Control: a person who worked for the taxpayer or a related person in the previous five years is under neither. -/
theorem no_collision_if_employed_before (s : NewEmployee) (h : s.employedBeforeByTaxpayerOrRelated = true) :
    ¬ Collide doubleDeductionRight onlyResidentsOfBiH s := by
  intro ⟨⟨⟨_, he, _⟩, _⟩, _⟩
  rw [h] at he
  exact Bool.noConfusion he

end BihLaw.Findings.Bih0476
