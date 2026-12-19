import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0484, cross-check (MH-603)

Second formalization, written without reading `BihLaw.Findings.Bih0484` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13):

* čl. 24 st. 2: "Rezidentni porezni obveznici iz člana 2. st. (3) i (4) ovog Zakona, mogu odbiti i lični odbitak:
  1) 0,5 osnovnog ličnog odbitka iz stava (1) ovog člana za izdržavanog bračnog druga, …" (tač. 2–5 for children and
  other members of the immediate family).
* čl. 24 st. 3: "Izdržavanim članovima uže porodice i izdržavanom djecom iz stava (2) ovog člana smatraju se fizička
  lica čiji dohodak i drugi prihodi koji se, u smislu ovog Zakona, ne smatraju dohotkom, u godini za koju se utvrđuje
  porez na dohodak ne prelaze iznos osnovnog ličnog odbitka iz stava (1) ovog člana." St. 1 sets that amount at
  3.600,00 KM for the tax period. The only test is the amount; employment and a tax card are not conditions.
* St. 5 adds a common household only for children and "drugi izdržavani članovi"; a spouse (tač. 1) needs none, so
  the spouse is the category formalized.

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dohodak (Službene novine Federacije BiH 48/21 … 62/26), čl. 68
st. 1: "Fizičko lice – rezident Federacije iz člana 2. st. (3) i (4) Zakona, koje je od početka do kraja poreznog
perioda imalo status zaposlenika i kao takvo ima svoju Poreznu karticu (Obrazac PK–1002), ne može se u istom poreznom
periodu smatrati i tretirati izdržavanim licem u smislu člana 24. stav (3) Zakona." (St. 2 confirms that the card
decides: an employee earning below 300,00 KM a month may be a dependant "ukoliko nije kod Porezne uprave pribavio
svoju Poreznu karticu".) Neither text has a clause by which one yields.

**Conduct.** Whether the resident taxpayer deducts the 0,5 factor for the spouse.

The law permits it (st. 2 with st. 3); the bylaw forbids treating the spouse as a dependant, so no such deduction.
Ranks differ and neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0484CrossCheck

open BihLaw BihLaw.Patterns

/-- A resident taxpayer and the spouse he would claim as a dependant, in one tax year. -/
structure Situation where
  /-- the claimant is a resident taxpayer of the Federation (čl. 2 st. 3 and 4; čl. 24 st. 2) -/
  claimantResident : Bool
  /-- the person claimed is the claimant's spouse (čl. 24 st. 2 tač. 1) -/
  isSpouse : Bool
  /-- the person claimed is a resident of the Federation under čl. 2 st. 3 or 4 (Pravilnik čl. 68 st. 1) -/
  personResident : Bool
  /-- the person had employee status from the start to the end of the tax period (čl. 68 st. 1) -/
  employeeWholePeriod : Bool
  /-- the person has an own Porezna kartica (Obrazac PK–1002) (čl. 68 st. 1) -/
  ownTaxCard : Bool
  /-- the person's income and other receipts not counted as income, in the year (čl. 24 st. 3) -/
  incomeYear : Qty .fening
  deriving Repr, DecidableEq

structure Conduct where
  /-- the claimant deducts the 0,5 factor for the spouse as a dependant -/
  claimsDeduction : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Zakon čl. 24 st. 2 tač. 1 with st. 3: a resident taxpayer "mogu odbiti … 0,5 osnovnog ličnog odbitka … za
izdržavanog bračnog druga", a dependant being a person whose income and other receipts in the year "ne prelaze iznos
osnovnog ličnog odbitka" (3.600,00 KM, st. 1). Conditions: claimant resident, the person is the spouse, income at
most 3.600,00 KM. Permission: deduct. -/
def lawPermission : Norm Situation Conduct :=
  { source := zakon "čl. 24 st. 3",
    scope := fun s => s.claimantResident = true ∧ s.isSpouse = true ∧ s.incomeYear.val ≤ (km 3600).val,
    deontic := .permission fun _ c => c.claimsDeduction = true }

/-- Pravilnik čl. 68 st. 1: a resident "koje je od početka do kraja poreznog perioda imalo status zaposlenika i kao
takvo ima svoju Poreznu karticu … ne može se u istom poreznom periodu smatrati i tretirati izdržavanim licem u smislu
člana 24. stav (3) Zakona". Conditions: resident, employee all period, own card. Duty: no dependant deduction for that
person. -/
def bylawDuty : Norm Situation Conduct :=
  { source := pravilnik "čl. 68 st. 1",
    scope := fun s => s.personResident = true ∧ s.employeeWholePeriod = true ∧ s.ownTaxCard = true,
    deontic := .duty fun _ c => c.claimsDeduction = false }

/-- Two residents of the Federation, married; the wife works part time all year for 250,00 KM a month, has her own
Porezna kartica, and has 3.000,00 KM of income and no other receipts in the year. -/
def witness : Situation :=
  { claimantResident := true, isSpouse := true, personResident := true, employeeWholePeriod := true,
    ownTaxCard := true, incomeYear := km 3000 }

theorem law_applies : lawPermission.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩

theorem bylaw_applies : bylawDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem clash (s : Situation) : Deontic.Clash lawPermission.deontic bylawDuty.deontic s :=
  ⟨⟨true⟩, rfl, fun h => nomatch h⟩

theorem unsettled : ¬ Settled lawPermission bylawDuty ∧ ¬ Settled bylawDuty lawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the wife's 3.000,00 KM do not exceed 3.600,00 KM, so under the law she is a dependant spouse and her
husband may deduct 0,5 of the basic deduction for her; she was an employee all year with her own card, so the
rulebook forbids treating her as a dependant. Bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawPermission bylawDuty :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash witness⟩, unsettled⟩

/-- Control: income of 3.600,01 KM is above the law's amount; the law no longer permits the deduction. -/
theorem above_outside : ¬ lawPermission.applies { witness with incomeYear := km 3600 1 } :=
  fun ⟨⟨_, _, h⟩, _⟩ => absurd h (by decide)

/-- Control: without her own Porezna kartica the rulebook's čl. 68 st. 1 does not apply. -/
theorem no_card_outside : ¬ bylawDuty.applies { witness with ownTaxCard := false } :=
  fun ⟨⟨_, _, h⟩, _⟩ => nomatch h

end BihLaw.Findings.Bih0484CrossCheck
