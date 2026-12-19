import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0471, cross-check (MH-609)

Second formalization, written without reading `BihLaw.Findings.Bih0471` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dobit (Službene novine Federacije BiH 15/16, 15/20):

* čl. 17 st. 1: "Na teret rashoda priznaju se ispravke vrijednosti i/ili otpis potraživanja koja se u skladu
  sa računovodstvenim propisima iskazuju kao prihod, osim rashoda iz člana 9. stav (1) tačka k), pod
  uvjetima: a) da su potraživanja u prethodnom poreznom periodu bila uključena u prihode obveznika i da nisu
  naplaćena u roku 12 mjeseci od datuma dospijeća naplate ili b) da su potraživanja utužena ili …".
* čl. 9 st. 1 tač. k: not recognised are "rashodi na ime ispravke vrijednosti potraživanja od lica kojem se
  istovremeno duguje, do iznosa obaveze prema tom licu".
* čl. 17 st. 3: the article does not apply to financial institutions forming reserves under the supervisors'
  rules.

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17,
94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26), čl. 38:

* st. 1: "Porezno priznatim rashodom smatraju se rashodi nastali na ime ispravke vrijednosti i/ili otpisa
  potraživanja, za koje porezni obveznik posjeduje, u skladu sa propisima o računovodstvu i reviziji
  Federacije, usaglašeno stanje dugovanja i potraživanja (Izvod otvorenih stavki: IOS), sa dužnikom, i ukoliko
  su ispunjeni uslovi iz člana 17. Stav (1) tačka a) Zakona."
* st. 2: write-offs for which the taxpayer took the measures of law čl. 17 st. 1 tač. b are recognised too
  (without an IOS).
* st. 5 tač. a: for receivables not shown as revenue, the IOS is required as well.
  Read: st. 1 and 2 state the recognised cases; a write-off under tač. a of the law without an IOS, where no
  measure of tač. b was taken, is not a recognised expense (the a contrario reading of st. 1).

**The conduct.** Whether the taxpayer deducts the write-off as a tax-recognised expense.
-/

namespace BihLaw.Findings.Bih0471CrossCheck

open BihLaw

/-- A write-off of an unpaid receivable by an FBiH profit taxpayer. -/
structure Situation where
  /-- an FBiH profit taxpayer, not a financial institution forming supervisory reserves (law čl. 17 st. 3) -/
  taxpayerNotFinancialInstitution : Bool
  /-- the receivable is shown as revenue under the accounting rules (law čl. 17 st. 1) -/
  shownAsRevenue : Bool
  /-- the taxpayer owes the debtor at the same time (law čl. 9 st. 1 tač. k; bylaw čl. 38 st. 3) -/
  owesDebtor : Bool
  /-- included in revenue in the previous tax period and unpaid 12 months after it fell due (law čl. 17
  st. 1 tač. a) -/
  inRevenueUnpaid12Months : Bool
  /-- sued, enforcement started or claimed in liquidation or bankruptcy (law čl. 17 st. 1 tač. b) -/
  suedOrClaimed : Bool
  /-- the taxpayer holds a reconciled statement with the debtor, an IOS (bylaw čl. 38 st. 1) -/
  holdsIOS : Bool
  deriving Repr, DecidableEq

/-- Whether the write-off is deducted as a tax-recognised expense. -/
structure Conduct where
  deducts : Bool
  deriving Repr, DecidableEq

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Law čl. 17 st. 1 tač. a: "Na teret rashoda priznaju se ispravke vrijednosti i/ili otpis potraživanja koja
se … iskazuju kao prihod, osim rashoda iz člana 9. stav (1) tačka k), pod uvjetima: a) da su potraživanja u
prethodnom poreznom periodu bila uključena u prihode obveznika i da nisu naplaćena u roku 12 mjeseci od
datuma dospijeća naplate …". Conditions: a taxpayer outside st. 3, a receivable shown as revenue, no
simultaneous debt to the debtor, tač. a. Allows: deducting. -/
def lawRecognised : Norm Situation Conduct :=
  { source := zpd "čl. 17 st. 1 tač. a",
    scope := fun s => s.taxpayerNotFinancialInstitution = true ∧ s.shownAsRevenue = true ∧
      s.owesDebtor = false ∧ s.inRevenueUnpaid12Months = true,
    deontic := .permission fun _ c => c.deducts = true }

/-- Bylaw čl. 38 st. 1 (a contrario, with st. 2): recognised are write-offs "za koje porezni obveznik
posjeduje … usaglašeno stanje dugovanja i potraživanja (Izvod otvorenih stavki: IOS), sa dužnikom, i ukoliko
su ispunjeni uslovi iz člana 17. Stav (1) tačka a) Zakona", or for which the measures of tač. b were taken.
Conditions: a taxpayer outside st. 7, no IOS, no measure of tač. b. Compliant: not deducting. -/
def bylawNotRecognised : Norm Situation Conduct :=
  { source := pravilnik "čl. 38 st. 1",
    scope := fun s => s.taxpayerNotFinancialInstitution = true ∧ s.holdsIOS = false ∧
      s.suedOrClaimed = false,
    deontic := .duty fun _ c => c.deducts = false }

/-- The witness: a trading company in Sarajevo invoiced goods in 2024 (booked as revenue), due on 1 March
2024; on 31 December 2025 the receivable is still unpaid and the company writes it off. It has not sued, and
the debtor has not signed the statement of open items (no IOS). The company owes the debtor nothing. -/
def witness : Situation :=
  { taxpayerNotFinancialInstitution := true, shownAsRevenue := true, owesDebtor := false,
    inRevenueUnpaid12Months := true, suedOrClaimed := false, holdsIOS := false }

theorem law_applies : lawRecognised.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem bylaw_applies : bylawNotRecognised.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem clash : Deontic.Clash lawRecognised.deontic bylawNotRecognised.deontic witness :=
  ⟨⟨true⟩, rfl, by decide⟩

/-- A receivable booked as revenue in the previous period, unpaid 12 months after it fell due, not sued, with
no IOS: the law recognises its write-off as an expense; the bylaw recognises a tač. a write-off only with an
IOS. A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawRecognised bylawNotRecognised :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0471CrossCheck
