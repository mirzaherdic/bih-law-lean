import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Findings.Bih0612CrossCheck

/-!
# BIH-0615, cross-check (MH-696)

Second formalization, written without reading `BihLaw.Findings.Bih0615` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-696 and the text in
`corpus/fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine/`
(the Tax Administration's unofficial consolidation to 84/26; tač. 3.1 is not among the points `meta.json` says
were compared with 54/20, and the issue gives it as unchanged since 54/20) and `corpus/fbih/zakon-o-porezu-na-dobit/`.
The table of tač. 12.2, the accounts and the payment order are those of `BihLaw.Findings.Bih0612CrossCheck`.

**The texts** (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i
Hercegovine, Službene novine Federacije BiH 54/20 … 84/26):

* tač. 3.1.2: the kinds of profit tax revenue; rbr 10 "Porez na dobit 711211", rbr 11 "Porez po odbitku 711212"
  (rbr 1 to 9 are the federal kinds 711911 to 711919).
* tač. 3.1.3: "Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta
  Federacije." tač. 3.1.5: those revenues are paid by "pravna lica koja su u skladu sa Klasifikacijom
  djelatnosti Bosne i Hercegovine 2010 razvrstana prema sljedećim djelatnostima" (financial services 64,
  insurance 65, electricity 35.1, post 53.1, telecommunications 61, gambling 92, auxiliary financial services
  66.11 and 66.30). Wholesale trade is not among them.
* tač. 3.1.4: "Prihodi iz tačke 3.1.2. rbr 10. i 11. ovog pravilnika uplaćuju se u korist računa javnih prihoda
  kantonalnog budžeta, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica."
* tač. 10.1, 10.2 field 14, 1.4 and 12.2: as in `Bih0612CrossCheck`: field 14 takes only the codes of the
  rulebook, those of the 79 municipalities and cities of the ten cantons. Tač. 10.4 (payments from abroad): the
  same elements as an order at home.

(Zakon o porezu na dobit, Službene novine Federacije BiH 15/16, 15/20):

* čl. 5 st. 2: "Nerezidentom se smatra pravno lice čije je sjedište van granica Bosne i Hercegovine i/ili čije
  se mjesto stvarne uprave i nadzora poslovanja nalazi van granica Bosne i Hercegovine."
* čl. 39 st. 1: taxable income of a non-resident is also the income "koji ostvari nerezidentno pravno lice od
  rezidentnog pravnog lica … na teritoriji Federacije na osnovu prodaje … za nepokretnu imovinu …, ako ugovorima
  o izbjegavanju dvostrukog oporezivanja nije drugačije propisano."
* čl. 39 st. 3: "Nerezident – primalac prihoda iz stava (1) ovog člana dužan je nadležnoj organizacionoj jedinici
  Porezne uprave, u općini na čijoj se teritoriji nalazi nepokretna imovina, … samostalno ili putem punomoćnika …
  podnijeti poreznu prijavu i izvršiti uplatu u roku 30 dana od dana ostvarivanja prihoda."
* čl. 39 st. 4: only if the non-resident does not file and pay is the buyer the taxpayer.

**What complying means.** The non-resident (itself or through a proxy, who pays its tax) fills the payment
order: the cantonal budget's account and in field 14 the code of the municipality of the legal person's seat,
a row of tač. 12.2 (`codeOf s.seatMunicipality = some o.municipalityCode`). "Pravnog lica" is the legal person
whose tax is paid; the rulebook names no other code for a non-resident (not the municipality of the property,
which čl. 39 st. 3 uses only for the competent unit of the Tax Administration).

**The situation.** A wholesale trading company seated and managed in Austria (Wien), with no business unit in
the Federation (a non-resident, čl. 5 st. 2), sells a building in Mostar to a resident company and, with no
treaty providing otherwise, files and pays the tax itself within 30 days (čl. 39 st. 3). Its activity is none of
tač. 3.1.5, so the tax is cantonal revenue of rbr 10 or 11 (chapter VIII of the law, "Porez po odbitku", points to
711212; the proof holds for both). Wien has no row in tač. 12.2, so no order complies (`defect`); every payment of
rbr 10 or 11 by a legal person whose seat has no row is a case (`impossibleAt_of_noCode`).

**Not encoded.** The buyer's substitute liability (čl. 39 st. 4) is not a way of meeting the non-resident's
duty: it arises only when the non-resident has not paid, and the buyer's payment is its own (with its own seat's
code).
-/

namespace BihLaw.Findings.Bih0615CrossCheck

open BihLaw
open BihLaw.Findings.Bih0612CrossCheck (codeOf no_code_of_none PaymentOrder Account pravilnik)

/-- Tač. 3.1.2 rbr 10 and 11. -/
def cantonalProfitKinds : List Nat := [711211, 711212]

/-- One payment of profit tax. -/
structure Situation where
  /-- the kind of revenue (field 11) -/
  kind : Nat
  /-- the legal person owes the tax and pays it (itself or through a proxy) -/
  taxDue : Bool
  /-- the seat is outside BiH (čl. 5 st. 2) -/
  seatOutsideBiH : Bool
  /-- the income is from the sale of real estate in the Federation to a resident (čl. 39 st. 1) -/
  saleOfRealEstateInFederation : Bool
  /-- a double taxation treaty provides otherwise (čl. 39 st. 1) -/
  treatyOtherwise : Bool
  /-- the activity is one of tač. 3.1.5 (federal revenue) -/
  federalActivity : Bool
  /-- the municipality of the legal person's seat ("sjedištu pravnog lica") -/
  seatMunicipality : String

/-- čl. 39 st. 1 and 3 with čl. 5 st. 2: the non-resident itself owes and pays the tax on the sale. -/
def NonResidentSelfPays (s : Situation) : Prop :=
  s.seatOutsideBiH = true ∧ s.saleOfRealEstateInFederation = true ∧ s.treatyOtherwise = false ∧
    s.taxDue = true

/-- Tač. 3.1.4 as written: the cantonal budget's account and the code of the seat from tač. 12.2. -/
def Compliant (s : Situation) (o : PaymentOrder) : Prop :=
  o.account = .cantonalBudget ∧ codeOf s.seatMunicipality = some o.municipalityCode

/-- Tač. 3.1.4. Condition: a revenue of tač. 3.1.2 rbr 10 or 11, owed ("Prihodi iz tačke 3.1.2. rbr 10. i 11.").
No exception is written. -/
def profitTaxOrder : Norm Situation PaymentOrder :=
  { source := pravilnik "čl. 3.1 st. 4"
    scope := fun s => s.kind ∈ cantonalProfitKinds ∧ s.taxDue = true
    deontic := .duty Compliant }

/-- The witness: the Austrian wholesaler's tax on the sale of a building in Mostar. -/
def witness : Situation :=
  { kind := 711212, taxDue := true, seatOutsideBiH := true, saleOfRealEstateInFederation := true,
    treatyOtherwise := false, federalActivity := false, seatMunicipality := "Wien" }

theorem witness_selfPays : NonResidentSelfPays witness ∧ witness.federalActivity = false :=
  ⟨⟨rfl, rfl, rfl, rfl⟩, rfl⟩

theorem codeOf_wien : codeOf "Wien" = none := by decide

/-- Every owed payment of rbr 10 or 11 by a legal person whose seat has no row in tač. 12.2 is a case. -/
theorem impossibleAt_of_noCode (s : Situation) (hk : s.kind ∈ cantonalProfitKinds) (hd : s.taxDue = true)
    (hc : codeOf s.seatMunicipality = none) : ImpossibleDutyAt profitTaxOrder s := by
  refine ⟨⟨⟨hk, hd⟩, fun _ h => by cases h⟩, ?_⟩
  intro o ⟨_, h⟩
  exact no_code_of_none hc o.municipalityCode h

/-- Tač. 3.1.4 is an impossible duty: a seat in Wien has no code. -/
theorem defect : ImpossibleDuty profitTaxOrder :=
  ⟨witness, impossibleAt_of_noCode witness (by decide) rfl codeOf_wien⟩

/-- With kind 711211 (rbr 10) the same. -/
theorem defect_rbr10 : ImpossibleDutyAt profitTaxOrder { witness with kind := 711211 } :=
  impossibleAt_of_noCode _ (by decide) rfl codeOf_wien

/-- Control: a company seated in Grad Mostar complies with code 180. -/
theorem mostar_meetable :
    ¬ ImpossibleDutyAt profitTaxOrder { witness with seatOutsideBiH := false, seatMunicipality := "Grad Mostar" } := by
  intro ⟨_, h⟩
  exact h ⟨.cantonalBudget, 180⟩ ⟨rfl, by decide⟩

end BihLaw.Findings.Bih0615CrossCheck
