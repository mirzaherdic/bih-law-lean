import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Findings.Bih0608CrossCheck

/-!
# BIH-0609, cross-check (MH-693)

Second formalization, written without reading `BihLaw.Findings.Bih0609` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-693 (`scripts/show.py finding BIH-0609 --blind`) and
the text in `corpus/fbih/zakon-o-porezu-na-dohodak/` (10/08, 9/10, 44/11, 7/13, 65/13) and
`corpus/fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine/`
(the Tax Administration's unofficial consolidation to 84/26; tač. 1, 3.3.1–3.3.11 and 12.2 are word for word
54/20, its `meta.json`). The payment order (codes of tač. 12.2, accounts, `PaysBy`) is the model of
`BihLaw.Findings.Bih0608CrossCheck`, quoted there.

**The duty** (Zakon o porezu na dohodak):

* čl. 37 st. 7: "Porez na dohodak koji potiče od prihoda ostvarenih iz više različitih izvora plaća se prema mjestu
  prebivališta poreznog obveznika." Conditions: a taxpayer, income from more than one source, a tax on it to be
  paid. No exception is written: st. 2 (the employer's seat for čl. 2 st. 4 residents) speaks only of the salary
  tax "utvrđen u skladu sa članom 27." (withheld), not of the annual tax.
* čl. 2 st. 1 tač. 1: "rezident koji ostvaruje dohodak na teritoriji Federacije i izvan teritorije Federacije" is a
  taxpayer; čl. 2 st. 4 (quoted in `Bih0608CrossCheck`): persons domiciled in the Republika Srpska or Brčko who
  earn salary "kod poslodavaca koji imaju sjedište na području Federacije" are residents.
* čl. 36 st. 3: the annual return is due from one who "je u poreznom periodu ostvario oporezive dohotke iz više
  izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti
  istovremeno iz dva ili više izvora".
* čl. 35 st. 4: "Rezidentu koji dohodak ostvari … na drugoj teritoriji Bosne i Hercegovine porez na dohodak utvrdit
  će se na osnovu odredbi ovog Zakona uz priznavanje plaćenog poreza po odbitku i akontacija poreza na dohodak
  plaćenih … na drugoj teritoriji Bosne i Hercegovine." čl. 35 st. 6: "Porezni obveznik dužan je u roku propisanom
  za podnošenje porezne prijave u cijelosti izmiriti obaveze na osnovu poreza na dohodak za prethodni porezni
  period". The time limit plays no part in the proof: no order pays by the domicile at any time.

**What the legal order makes possible** (Pravilnik o načinu uplate, 54/20): tač. 3.3.2 no. 7 "Porez na dohodak po
konačnom obračunu 716117"; tač. 3.3.9: "Porez iz tačke 3.3.2. rbr. 7 ovog pravilnika je porez na prihode utvrđene
prema članu 35. Zakona o porezu na dohodak"; tač. 3.3.10 (every revenue of 3.3.2 to the cantonal budget account
with the code of the municipality "prema prebivalištu/boravištu fizičkog lica"; "Izuzetno, kod uplate poreza na
dohodak fizičkih lica koji imaju prebivalište izvan teritorije Federacije u platni nalog se unosi šifra općine
isplatioca."); tač. 10.1, 10.2 fields 6, 11 and 14 and tač. 12.2 as in `Bih0608CrossCheck`. Unlike the contributions
(tač. 6.1.4 and 6.1.6: "Izuzetno, za zaposlenike sa prebivalištem u Republici Srpskoj i Brčko Distriktu Bosne i
Hercegovine, … se uplaćuje u korist računa propisanih u Republici Srpskoj i Brčko Distriktu"), the rulebook sends no
income tax to an account of the Republika Srpska or Brčko, so the model's accounts are the rulebook's.

**What complying means.** An order of revenue kind 716117 that pays by the taxpayer's domicile (`PaysBy`): its code
names the domicile in tač. 12.2, its account is that canton's budget.

**The defect.** A person domiciled in the Republika Srpska, not a returnee, who in the tax period works at the same
time for an employer seated in the Federation (a resident under čl. 2 st. 4) and for a second employer, and owes
tax on the annual return (čl. 36 st. 3) beyond what was withheld and credited (čl. 35 st. 4): čl. 37 st. 7 governs,
and no order pays by a municipality of the Republika Srpska, since every code of tač. 12.2 names a municipality of
the Federation (`defect`). Every taxpayer st. 7 governs whose domicile is outside the Federation is a case
(`impossibleAt_of_domicile_outside`); the payer's-municipality order of tač. 3.3.10 is possible and does not comply
(`payer_municipality_order_not_compliant`); a taxpayer domiciled in the Federation complies
(`domiciled_in_federation_meetable`).

**Reading.** 'prebivalište' is the domicile (as in `Bih0608CrossCheck`). The amount owed is a fact of the situation:
whether tax is left after the credit of čl. 35 st. 4 depends on the rates and income, which no provision read here
fixes; the witness is a taxpayer to whom some is left (the claim's own case), and the impossibility does not
depend on the amount.
-/

namespace BihLaw.Findings.Bih0609CrossCheck

open BihLaw
open BihLaw.Findings.Bih0608CrossCheck (Place Order Account PaysBy not_paysBy_outside zpd)

/-- A natural person after the tax period, as čl. 2 and čl. 37 st. 7 need it. -/
structure Situation where
  /-- "prebivalište" -/
  domicile : Place
  /-- days stayed in the Federation in the tax period (čl. 2 st. 3 tač. 2) -/
  daysInFederation : Nat
  /-- "fizička lica-povratnici koji su ostvarili povratak na područje Republike Srpske i/ili Brčko Distrikta" -/
  returneeToRSorBrcko : Bool
  /-- "dohodak od nesamostalne djelatnosti" -/
  employmentIncome : Bool
  /-- "kod poslodavaca koji imaju sjedište na području Federacije" -/
  employerSeatInFederation : Bool
  /-- a non-resident with income of čl. 2 st. 1 tač. 2–4 (a taxpayer without being a resident) -/
  nonresidentWithFederationIncome : Bool
  /-- the number of different sources of the income ("iz više različitih izvora") -/
  sources : Nat
  /-- the tax, in fening, the annual return leaves to be paid beyond what was withheld and credited -/
  taxLeftToPay : Nat

/-- čl. 2 st. 3 (as in `Bih0608CrossCheck.Resident23`). -/
def Resident23 (s : Situation) : Prop :=
  (∃ m, s.domicile = .federation m) ∨ 183 ≤ s.daysInFederation

/-- čl. 2 st. 4 (as in `Bih0608CrossCheck.Resident24`). -/
def Resident24 (s : Situation) : Prop :=
  s.returneeToRSorBrcko = true ∨
    ((s.domicile = .republikaSrpska ∨ s.domicile = .brcko) ∧ s.employmentIncome = true ∧
      s.employerSeatInFederation = true)

/-- "poreznog obveznika": čl. 2 st. 1, a resident (st. 3 or 4) or a non-resident with income it lists. -/
def Taxpayer (s : Situation) : Prop :=
  Resident23 s ∨ Resident24 s ∨ s.nonresidentWithFederationIncome = true

/-- Complying with čl. 37 st. 7: an order of revenue kind 716117 (tač. 3.3.2 no. 7, 3.3.9) paying by the domicile. -/
def Compliant (s : Situation) (o : Order) : Prop :=
  o.revenueKind = 716117 ∧ PaysBy s.domicile o

/-- čl. 37 st. 7. Conditions: a taxpayer, income from more than one source, tax on it to be paid. No exception. -/
def st7 : Norm Situation Order :=
  { source := zpd "čl. 37 st. 7"
    scope := fun s => Taxpayer s ∧ 2 ≤ s.sources ∧ 0 < s.taxLeftToPay
    deontic := .duty Compliant }

/-- Every taxpayer čl. 37 st. 7 governs whose domicile is outside the Federation is a case. -/
theorem impossibleAt_of_domicile_outside (s : Situation) (ha : st7.applies s)
    (hp : ∀ m, s.domicile ≠ .federation m) : ImpossibleDutyAt st7 s :=
  ⟨ha, fun o ⟨_, hpay⟩ => not_paysBy_outside hp o hpay⟩

/-- The witness: domiciled in the Republika Srpska, not a returnee, salary from an employer seated in the Federation
(so a resident under čl. 2 st. 4) and from a second employer at the same time, 100 KM of tax left to pay on the
annual return. -/
def witness : Situation :=
  { domicile := .republikaSrpska, daysInFederation := 0, returneeToRSorBrcko := false, employmentIncome := true,
    employerSeatInFederation := true, nonresidentWithFederationIncome := false, sources := 2,
    taxLeftToPay := 10000 }

theorem witness_applies : st7.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨Or.inr (Or.inl (Or.inr ⟨Or.inl rfl, rfl, rfl⟩)), by decide, by decide⟩

/-- čl. 37 st. 7 is an impossible duty: the annual tax of a resident domiciled in the Republika Srpska cannot be paid
by the place of domicile. -/
theorem defect : ImpossibleDuty st7 :=
  ⟨witness, impossibleAt_of_domicile_outside witness witness_applies (fun _ h => by cases h)⟩

/-- tač. 3.3.10 second sentence: the payer's municipality, say Tuzla (094) with the budget of the Tuzlanski kanton.
A possible order; it does not comply. -/
def payerMunicipalityOrder : Order :=
  { revenueKind := 716117, account := .cantonalBudget .tuzlanski, municipality := 94 }

theorem payerMunicipalityOrder_paysBy : PaysBy (.federation "Tuzla") payerMunicipalityOrder :=
  ⟨.tuzlanski, by decide, rfl⟩

theorem payer_municipality_order_not_compliant : ¬ Compliant witness payerMunicipalityOrder :=
  fun ⟨_, h⟩ => not_paysBy_outside (fun _ h => by cases h) _ h

/-- Control: domiciled in Tuzla, the same taxpayer pays by domicile with code 094. -/
def domiciledInTuzla : Situation := { witness with domicile := .federation "Tuzla" }

theorem domiciled_in_federation_meetable : ¬ ImpossibleDutyAt st7 domiciledInTuzla := by
  intro ⟨_, hu⟩
  exact hu payerMunicipalityOrder ⟨rfl, payerMunicipalityOrder_paysBy⟩

end BihLaw.Findings.Bih0609CrossCheck
