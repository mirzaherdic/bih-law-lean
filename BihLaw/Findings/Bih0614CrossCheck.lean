import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Findings.Bih0612CrossCheck

/-!
# BIH-0614, cross-check (MH-696)

Second formalization, written without reading `BihLaw.Findings.Bih0614` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-696 and the text in
`corpus/fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine/`
(the Tax Administration's unofficial consolidation to 84/26) and `corpus/fbih/zakon-o-doprinosima/`. The
table of tač. 12.2, the accounts and the payment order are those of `BihLaw.Findings.Bih0612CrossCheck`.

**The texts** (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i
Hercegovine, Službene novine Federacije BiH 54/20 … 84/26):

* tač. 6.1.6: "Prihodi iz tačke 6.1.2. rbr 14. ovog pravilnika uplaćuju se: 70% iznosa u korist računa javnih
  prihoda kantonalnih službi/zavoda za zapošljavanje, a u platni nalog se unosi šifra općine prema prebivalištu
  zaposlenika, i 30% iznosa jednim nalogom u korist računa Federalnog zavoda za zapošljavanje Federacije Bosne i
  Hercegovine. Izuzetno, za zaposlenike sa prebivalištem u Republici Srpskoj i Brčko Distriktu Bosne i
  Hercegovine, 70% iznosa se uplaćuje u korist računa propisanih u Republici Srpskoj i Brčko Distriktu Bosne i
  Hercegovine."
* tač. 6.1.2 rbr 14: "Doprinos za osiguranje od nezaposlenosti 712113".
* tač. 10.1, 10.2 field 14, 1.4 and 12.2: as in `Bih0612CrossCheck`: field 14 takes only the codes of the
  rulebook, those of the 79 municipalities and cities of the ten cantons.

(Zakon o doprinosima, Službene novine Federacije BiH 35/98 … 33/25):

* čl. 5 st. 2, first indent: "Obveznik doprinosa … je i fizičko lice - nerezident Federacije koje je na
  teritoriji Federacije: - u radnom odnosu kod pravnog ili fizičkog lica - rezidenta Federacije;" (the second and
  third indents carry "ako međunarodnim ugovorom … nije drugačije određeno", the first does not).
* čl. 5 st. 5: "Rezidentom Federacije u smislu ovog zakona smatra se fizičko lice koje na teritoriji Federacije
  ima prebivalište ili boravište."
* čl. 11 st. 1: "Uplatu doprinosa … vrši isplatilac plaće i drugih ličnih primanja - rezident Federacije
  prilikom svake isplate"; čl. 12 st. 2: "Doprinosi se uplaćuju po vrsti na propisane uplatne račune".

**What complying means.** The employer fills the payment order for the 70% share: the account of a cantonal
employment service, and in field 14 the code of the municipality of the employee's domicile, a row of tač. 12.2
(`codeOf s.employeeDomicile = some o.municipalityCode`). The 30% share to the Federal employment institute is a
separate order ("jednim nalogom") and plays no part.

**The exception.** 'Izuzetno … za zaposlenike sa prebivalištem u Republici Srpskoj i Brčko Distriktu' takes the
70% share out of the cantonal account for those employees (`Exception`): it names those two places only.
No other point of the rulebook names a cantonal account or a code for an employee domiciled abroad (searched:
'inostran', 'nerezident', 'izvan', 'šifr', 'sjedi' over the whole rulebook; tač. 10.4 on payments from abroad
asks for the same elements). The Zakon o doprinosima names no account or canton for such an employee (čl. 12 st. 2
sends the contributions to "propisane uplatne račune", those of this rulebook), nor does the Zakon o posredovanju
u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba in the corpus (searched 'inozemstv', 'inostranstv',
'prebivališt', 'doprinos': its čl. 32 places the rights of an unemployed person by domicile, not the payment).

**The situation.** A citizen of Croatia domiciled in Metković, with neither a domicile nor a residence in the
Federation (a non-resident, čl. 5 st. 5), employed by a company seated in Čapljina and commuting daily: a
contributor under čl. 5 st. 2, first indent. His employer pays the unemployment insurance contribution (712113) on
his salary. Metković has no row in tač. 12.2 and is neither in the Republika Srpska nor in Brčko, so no order for
the 70% share complies (`defect`); every employee whose domicile has no row and is outside the RS and Brčko is
a case (`impossibleAt_of_noCode`).
-/

namespace BihLaw.Findings.Bih0614CrossCheck

open BihLaw
open BihLaw.Findings.Bih0612CrossCheck (codeOf no_code_of_none PaymentOrder Account pravilnik)

/-- Tač. 6.1.2 rbr 14. -/
def unemploymentKinds : List Nat := [712113]

/-- One payment of a contribution for one employee: the 70% share. -/
structure Situation where
  /-- the kind of revenue (field 11) -/
  kind : Nat
  /-- the contribution is owed for this employee (a contributor under čl. 5 of the Zakon o doprinosima) -/
  contributionDue : Bool
  /-- the employee is in employment ("u radnom odnosu") on the territory of the Federation -/
  employedInFederation : Bool
  /-- the employer is a resident of the Federation -/
  employerResident : Bool
  /-- the employee has a domicile in the Federation (čl. 5 st. 5) -/
  domicileInFederation : Bool
  /-- the employee has a residence ('boravište') in the Federation (čl. 5 st. 5) -/
  residenceInFederation : Bool
  /-- "sa prebivalištem u Republici Srpskoj i Brčko Distriktu" -/
  domicileInRSorBrcko : Bool
  /-- the municipality of the employee's domicile ("prebivalištu zaposlenika") -/
  employeeDomicile : String

/-- čl. 5 st. 2, first indent, with st. 5: a non-resident in employment in the Federation with a resident
employer is a contributor. -/
def NonResidentContributor (s : Situation) : Prop :=
  s.domicileInFederation = false ∧ s.residenceInFederation = false ∧ s.employedInFederation = true ∧
    s.employerResident = true

/-- The 70% share as tač. 6.1.6 writes it: a cantonal employment service's account and the code of the
employee's domicile from tač. 12.2. -/
def Compliant (s : Situation) (o : PaymentOrder) : Prop :=
  o.account = .cantonalEmploymentService ∧ codeOf s.employeeDomicile = some o.municipalityCode

/-- Tač. 6.1.6, the 70% share. Condition: the revenue of tač. 6.1.2 rbr 14, owed ("Prihodi iz tačke 6.1.2.
rbr 14."). Exception: an employee domiciled in the Republika Srpska or Brčko ('Izuzetno'). -/
def unemploymentShareOrder : Norm Situation PaymentOrder :=
  { source := pravilnik "čl. 6.1 st. 6"
    scope := fun s => s.kind ∈ unemploymentKinds ∧ s.contributionDue = true
    exceptions := [{ source := pravilnik "čl. 6.1 st. 6 (Izuzetno)",
                     holds := fun s => s.domicileInRSorBrcko = true }]
    deontic := .duty Compliant }

/-- The witness: the unemployment insurance contribution for an employee domiciled in Metković (Croatia), employed by
a company in Čapljina. -/
def witness : Situation :=
  { kind := 712113, contributionDue := true, employedInFederation := true, employerResident := true,
    domicileInFederation := false, residenceInFederation := false, domicileInRSorBrcko := false,
    employeeDomicile := "Metković" }

/-- He is a contributor under čl. 5 st. 2, first indent: the contribution is owed. -/
theorem witness_contributor : NonResidentContributor witness := ⟨rfl, rfl, rfl, rfl⟩

theorem codeOf_metkovic : codeOf "Metković" = none := by decide

/-- Every owed unemployment contribution for an employee whose domicile has no row in tač. 12.2 and is neither in
the RS nor in Brčko is a case. -/
theorem impossibleAt_of_noCode (s : Situation) (hk : s.kind ∈ unemploymentKinds) (hd : s.contributionDue = true)
    (hx : s.domicileInRSorBrcko = false) (hc : codeOf s.employeeDomicile = none) :
    ImpossibleDutyAt unemploymentShareOrder s := by
  refine ⟨⟨⟨hk, hd⟩, ?_⟩, ?_⟩
  · intro e he
    simp [unemploymentShareOrder] at he
    subst he
    simp [hx]
  · intro o ⟨_, h⟩
    exact no_code_of_none hc o.municipalityCode h

/-- Tač. 6.1.6 is an impossible duty for the 70% share: Metković has no code. -/
theorem defect : ImpossibleDuty unemploymentShareOrder :=
  ⟨witness, impossibleAt_of_noCode witness (by decide) rfl rfl codeOf_metkovic⟩

/-- Control: an employee domiciled in Čapljina is served (code 021). -/
theorem capljina_meetable :
    ¬ ImpossibleDutyAt unemploymentShareOrder { witness with employeeDomicile := "Čapljina", domicileInFederation := true } := by
  intro ⟨_, h⟩
  exact h ⟨.cantonalEmploymentService, 21⟩ ⟨rfl, by decide⟩

end BihLaw.Findings.Bih0614CrossCheck
