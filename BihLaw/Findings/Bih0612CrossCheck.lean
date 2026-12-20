import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0612, cross-check (MH-696)

Second formalization, written without reading `BihLaw.Findings.Bih0612` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-696 and the text in
`corpus/fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine/`
(the Tax Administration's unofficial consolidation to 84/26; tač. 1.4, 3.3.1–3.3.11 and 12.2 are word for word
54/20, `meta.json`) and `corpus/fbih/zakon-o-porezu-na-dohodak/`.

This module also defines the municipality-code table of tač. 12.2 (`municipalityCodes`, `codeOf`), which the
cross-checks of BIH-0613, BIH-0614 and BIH-0615 import.

**The texts** (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i
Hercegovine, Službene novine Federacije BiH 54/20 … 84/26):

* tač. 3.3.10: "Prihodi iz tačke 3.3.2. ovog pravilnika uplaćuju se u korist računa javnih prihoda
  kantonalnog budžeta, a u platni nalog se unosi šifra općine prema prebivalištu/boravištu fizičkog lica.
  Izuzetno, kod uplate poreza na dohodak fizičkih lica koji imaju prebivalište izvan teritorije Federacije u
  platni nalog se unosi šifra općine isplatioca."
* tač. 3.3.2: the kinds of income tax revenue, 716111 ("Porez na dohodak od nesamostalne djelatnosti") to
  716117 ("Porez na dohodak po konačnom obračunu").
* tač. 10.1: "Svi obveznici uplate javnih prihoda u Federaciji dužni su ispuniti nalog za plaćanje u skladu sa
  odredbama ovog pravilnika." tač. 10.2, field 14: "Općina: Prilikom uplate pojedinih vrsta javnih prihoda,
  lice upisuje šifre općina koje su sastavni dio ovog pravilnika."
* tač. 1.4: "Sastavni dio ovog pravilnika jesu šifre općina i organizacioni kodovi federalnih budžetskih
  korisnika." tač. 12.2: the table "Šifre općina", 79 municipalities and cities of the ten cantons
  (`municipalityCodes`, copied row by row from the corpus text, the leading zeros dropped).
* tač. 10.4 and 10.4.1 (payments from abroad): made "na način propisan odredbama ovog pravilnika", the order
  "sadrži sve elemente za uplatu javnih prihoda, a koji su sadržani i na platnom nalogu u zemlji"; field 14 is
  among the elements of tač. 10.4.2. A payment from abroad gives no other code.

(Zakon o porezu na dohodak, Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13):

* čl. 2 st. 1 tač. 1: the taxpayer is "rezident koji ostvaruje dohodak na teritoriji Federacije i izvan
  teritorije Federacije"; st. 3: "Rezidentom Federacije, u smislu ovog Zakona, smatra se fizičko lice koje:
  1) ima prebivalište na teritoriji Federacije, 2) na teritoriji Federacije neprekidno ili sa prekidima boravi
  183 ili više dana u bilo kojem poreznom periodu, …".
* čl. 27 st. 10: "Porezni obveznik koji dohodak od nesamostalne djelatnosti ostvaruje neposredno iz inozemstva
  dužan je na taj dohodak sam obračunati akontaciju poreza … i uplatiti je u roku od pet dana od dana kada je
  primio dohodak."
* čl. 36 st. 3: the annual return is due from "onaj koji je dohodak ostvario direktno iz inozemstva (bez
  posredovanja rezidentnog poslodavca)"; the tax on it is kind 716117 (tač. 3.3.9: "porez na prihode utvrđene
  prema članu 35").

**What complying means.** The person who pays fills the payment order (tač. 10.1): the account of the
cantonal budget's public revenues, and in field 14 a code. For a natural person domiciled outside the
Federation the second sentence ('Izuzetno') asks for "šifra općine isplatioca", the code of the payer's
municipality; field 14 takes only the codes that are part of the rulebook (tač. 10.2, tač. 1.4), which are
those of tač. 12.2. So complying needs a row of tač. 12.2 for the payer's municipality, and its code in the
order (`codeOf s.payerMunicipality = some o.municipalityCode`).

**The situation.** A citizen of BiH domiciled in Germany who stays 200 days of the tax period in the
Federation (a resident, čl. 2 st. 3 tač. 2) works there for an employer seated in Germany (München) that pays
the salary directly. He pays the advance himself (čl. 27 st. 10, kind 716111) and, after the year, the annual
tax (čl. 36 st. 3, kind 716117). The payer's municipality is not a row of tač. 12.2 (`codeOf "München" =
none`), so no payment order complies (`defect`); every payer seat that is not one of the 79 rows is a case
(`impossibleAt_of_noCode`).

**Reading.** 'Izuzetno' sets the first sentence aside for every income tax payment of a person domiciled
outside the Federation: the words name the domicile only ("koji imaju prebivalište izvan teritorije
Federacije"), not the payer's seat, and so cover a resident by stay whose payer is abroad. The exception was
very likely written for residents domiciled in the Republika Srpska or Brčko who work for an employer in the
Federation (čl. 2 st. 4, čl. 37 st. 2 of the law), where the payer has a code. Read instead as reaching only
payers with a code, the first sentence would apply and the residence ('boravište') code of a person who
stays in the Federation would comply (`residence_reading_meetable`). The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0612CrossCheck

open BihLaw

/-- Tač. 12.2 "Šifre općina": every row of the table, name and code, in the order of the corpus text (two
rows the text layer prints on one line, 'Breza 016 Kakanj 043' and 'Čapljina 021 Čitluk 023', are split). -/
def municipalityCodes : List (String × Nat) :=
  [ -- UNSKO-SANSKI KANTON
    ("Bihać", 3), ("Bosanska Krupa", 8), ("Bosanski Petrovac", 11), ("Cazin", 19), ("Ključ", 48),
    ("Sanski Most", 76), ("Velika Kladuša", 97), ("Bužim", 124),
    -- POSAVSKI KANTON
    ("Orašje", 68), ("Odžak", 66), ("Domaljevac-Šamac", 12),
    -- TUZLANSKI KANTON
    ("Banovići", 1), ("Gračanica", 35), ("Gradačac", 36), ("Kalesija", 44), ("Kladanj", 47),
    ("Čelić", 56), ("Lukavac", 57), ("Srebrenik", 85), ("Tuzla", 94), ("Živinice", 106),
    ("Doboj-Istok", 128), ("Sapna", 138), ("Teočak", 142),
    -- ZENIČKO-DOBOJSKI KANTON
    ("Breza", 16), ("Kakanj", 43), ("Maglaj", 60), ("Olovo", 67), ("Tešanj", 90), ("Vareš", 96),
    ("Visoko", 98), ("Zavidovići", 102), ("Zenica", 103), ("Žepče", 105), ("Doboj-Jug", 132),
    ("Usora", 25),
    -- BOSANSKO-PODRINJSKI KANTON
    ("Goražde", 33), ("Foča", 134), ("Pale", 136),
    -- SREDNJOBOSANSKI KANTON (the corpus text prints 'Dobrezići')
    ("Bugojno", 17), ("Busovača", 18), ("Donji Vakuf", 26), ("Dobrezići", 50), ("Fojnica", 30),
    ("Gornji Vakuf", 34), ("Jajce", 42), ("Kiseljak", 46), ("Kreševo", 51), ("Novi Travnik", 65),
    ("Travnik", 91), ("Vitez", 100),
    -- HERCEGOVAČKO-NERETVANSKI KANTON
    ("Čapljina", 21), ("Čitluk", 23), ("Grad Mostar", 180), ("Jablanica", 41), ("Konjic", 49),
    ("Neum", 107), ("Prozor-Rama", 73), ("Ravno", 207), ("Stolac", 86),
    -- ZAPADNO-HERCEGOVAČKI KANTON
    ("Široki Brijeg", 54), ("Grude", 37), ("Ljubuški", 59), ("Posušje", 70),
    -- KANTON SARAJEVO
    ("Hadžići", 38), ("Ilijaš", 40), ("Centar", 77), ("Ilidža", 78), ("Novo Sarajevo", 79),
    ("Vogošća", 80), ("Novi Grad", 108), ("Stari Grad", 109), ("Trnovo", 93),
    -- KANTON 10
    ("Livno", 55), ("Tomislavgrad", 28), ("Kupres", 52), ("Glamoč", 32), ("Bosansko Grahovo", 13),
    ("Drvar", 27) ]

theorem municipalityCodes_length : municipalityCodes.length = 79 := by decide

/-- The code tač. 12.2 gives a municipality, if it has a row. -/
def codeOf (municipality : String) : Option Nat :=
  (municipalityCodes.find? (fun e => e.1 == municipality)).map (·.2)

/-- A municipality without a row has no code: no order can carry its code. -/
theorem no_code_of_none {m : String} (h : codeOf m = none) (k : Nat) : codeOf m ≠ some k := by
  rw [h]; exact fun e => by cases e

/-- Accounts a payment order of this rulebook can name (only the ones these cross-checks need). -/
inductive Account where
  /-- "računa javnih prihoda kantonalnog budžeta" -/
  | cantonalBudget
  /-- "računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje" -/
  | cantonalHealthInstitute
  /-- "računa javnih prihoda kantonalnih službi/zavoda za zapošljavanje" -/
  | cantonalEmploymentService
  /-- any other account of the rulebook -/
  | other
  deriving DecidableEq, Repr

/-- A payment order (tač. 10.2): the recipient's account (field 6) and the municipality code (field 14). -/
structure PaymentOrder where
  account : Account
  municipalityCode : Nat

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20 … 84/26 (neslužbena prečišćena verzija Porezne uprave)",
    article }

/-- The kinds of tač. 3.3.2. -/
def incomeTaxKinds : List Nat := [716111, 716112, 716113, 716114, 716115, 716116, 716117]

/-- An income tax payment (one payment order). -/
structure Situation where
  /-- the kind of revenue paid (field 11) -/
  kind : Nat
  /-- the natural person owes it: a taxpayer under čl. 2 of the Zakon o porezu na dohodak -/
  taxDue : Bool
  /-- "imaju prebivalište izvan teritorije Federacije" is false -/
  domicileInFederation : Bool
  /-- the municipality of the person's domicile or residence ("prebivalištu/boravištu") -/
  domicileOrResidence : String
  /-- the municipality of the payer ("općine isplatioca") -/
  payerMunicipality : String
  /-- days of the tax period the person stays in the Federation (čl. 2 st. 3 tač. 2) -/
  daysInFederation : Nat
  /-- the salary is paid directly from abroad, without a resident employer (čl. 27 st. 10, čl. 36 st. 3) -/
  incomeDirectFromAbroad : Bool

/-- čl. 2 st. 3 tač. 1 and 2 of the Zakon o porezu na dohodak. -/
def Resident (s : Situation) : Prop := s.domicileInFederation = true ∨ 183 ≤ s.daysInFederation

/-- Tač. 3.3.10 as the article writes it: the cantonal budget's account, and the domicile/residence code or,
for a person domiciled outside the Federation, the payer's code, a code of tač. 12.2 (field 14, tač. 1.4). -/
def Compliant (s : Situation) (o : PaymentOrder) : Prop :=
  o.account = .cantonalBudget ∧
    (if s.domicileInFederation then codeOf s.domicileOrResidence = some o.municipalityCode
     else codeOf s.payerMunicipality = some o.municipalityCode)

/-- Tač. 3.3.10 (with tač. 10.1, 10.2 field 14 and 1.4). Condition: a payment of a revenue of tač. 3.3.2
("Prihodi iz tačke 3.3.2.") that the person owes. No exception removes the duty: 'Izuzetno' changes the code,
it is part of the content (`Compliant`). -/
def incomeTaxOrder : Norm Situation PaymentOrder :=
  { source := pravilnik "čl. 3.3 st. 10"
    scope := fun s => s.kind ∈ incomeTaxKinds ∧ s.taxDue = true
    deontic := .duty Compliant }

/-- The witness: the advance of income tax (716111) a resident by stay, domiciled in Germany, pays himself on a
salary from an employer seated in München. -/
def witness : Situation :=
  { kind := 716111, taxDue := true, domicileInFederation := false, domicileOrResidence := "München",
    payerMunicipality := "München", daysInFederation := 200, incomeDirectFromAbroad := true }

/-- He is a resident (čl. 2 st. 3 tač. 2) and the salary comes directly from abroad, so čl. 27 st. 10 makes him
pay the advance himself: the tax is due. -/
theorem witness_resident : Resident witness ∧ witness.incomeDirectFromAbroad = true :=
  ⟨Or.inr (by decide), rfl⟩

theorem codeOf_munchen : codeOf "München" = none := by decide

/-- Every income tax payment of a person domiciled outside the Federation whose payer's municipality has no
row in tač. 12.2 is a case. -/
theorem impossibleAt_of_noCode (s : Situation) (hk : s.kind ∈ incomeTaxKinds) (hd : s.taxDue = true)
    (hf : s.domicileInFederation = false) (hp : codeOf s.payerMunicipality = none) :
    ImpossibleDutyAt incomeTaxOrder s := by
  refine ⟨⟨⟨hk, hd⟩, fun _ h => by cases h⟩, ?_⟩
  intro o ⟨_, hc⟩
  rw [hf] at hc
  exact no_code_of_none hp o.municipalityCode hc

/-- Tač. 3.3.10 is an impossible duty: the witness's payment order can carry no code of a payer in München. -/
theorem defect : ImpossibleDuty incomeTaxOrder :=
  ⟨witness, impossibleAt_of_noCode witness (by decide) rfl rfl codeOf_munchen⟩

/-- The annual tax (716117, čl. 36 st. 3) of the same person is a case too. -/
theorem defect_annual : ImpossibleDutyAt incomeTaxOrder { witness with kind := 716117 } :=
  impossibleAt_of_noCode _ (by decide) rfl rfl codeOf_munchen

/-- The reading not taken: the exception reaches only payers with a code, otherwise the domicile/residence
code. -/
def CompliantResidenceReading (s : Situation) (o : PaymentOrder) : Prop :=
  o.account = .cantonalBudget ∧
    (if s.domicileInFederation = false ∧ (codeOf s.payerMunicipality).isSome then
      codeOf s.payerMunicipality = some o.municipalityCode
     else codeOf s.domicileOrResidence = some o.municipalityCode)

def incomeTaxOrderResidenceReading : Norm Situation PaymentOrder :=
  { incomeTaxOrder with deontic := .duty CompliantResidenceReading }

/-- On that reading the witness, staying in Mostar, complies with the code of Grad Mostar (180). -/
theorem residence_reading_meetable :
    ¬ ImpossibleDutyAt incomeTaxOrderResidenceReading { witness with domicileOrResidence := "Grad Mostar" } := by
  intro ⟨_, h⟩
  exact h ⟨.cantonalBudget, 180⟩ ⟨rfl, by decide⟩

end BihLaw.Findings.Bih0612CrossCheck
