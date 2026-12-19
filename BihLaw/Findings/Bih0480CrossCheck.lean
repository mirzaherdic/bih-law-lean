import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0480, cross-check (MH-616)

Second formalization, written without reading `BihLaw.Findings.Bih0480` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**The texts.** Pravilnik o primjeni Zakona o porezu na dobit (FBiH; Službene novine Federacije BiH 88/16, 11/17,
96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26; the Tax Administration's consolidation as
corrected in `corpus/`; čl. 6 and 45 are not among the provisions the amending acts wrote):

* čl. 6 (Ograničeni porezni obveznik) st. 2: "Poslovna jedinica nerezidenta prema članu 6. Zakona je porezni
  obveznik, ukoliko se mjesto stvarne uprave i nadzora poslovanja nalazi na teritoriju Federacije, samo za dobit
  koju je ona ostvarila poslovanjem na teritoriju Federacije."
* čl. 45 (Oporezivi prihodi nerezidenta) st. 1: "Svi prihodi nerezidentnih pravnih osoba koje imaju poslovnu
  jedinicu na teritoriju Federacije su predmet oporezivanja, uključujući i prihode te poslovne jedinice ostvarene
  izvan teritorija Federacije." St. 2: non-residents without a business unit are taxed "samo" on revenue earned
  in the Federation.

Scope articles relied on: Zakon o porezu na dobit (Službene novine Federacije BiH 15/16, 15/20) čl. 6 st. 1: "Poslovnom
jedinicom nerezidenta smatra se stalno mjesto poslovanja putem kojeg nerezidentno pravno lice obavlja poslovanje u
cijelosti ili djelimično" (st. 2 to 8: what is and is not a permanent place of business); čl. 3 st. 3: "Obveznik
poreza na dobit je i poslovna jedinica nerezidentnog pravnog lica koja posluje putem stalnog mjesta poslovanja na
teritoriji Federacije i koja je rezident Federacije"; čl. 38 st. 1 takes revenue "koji se može pripisati poslovnoj
jedinici nerezidenta" out of the withholding tax. Pravilnik čl. 4 tač. e and f: unlimited and limited tax
liability.

**Readings.**

1. *Who is taxed under čl. 45 st. 1.* A non-resident's revenue goes through a business unit only where the unit
   is a taxpayer: the law makes it one only if it is a resident of the Federation (čl. 3 st. 3), and the withholding
   tax does not reach revenue attributable to the unit (čl. 38 st. 1). The rulebook's test of that residence for a
   unit is the place of its effective management and supervision in the Federation (čl. 6 st. 2). So čl. 45 st. 1,
   read with the scope articles it relies on, governs the revenue of a non-resident whose business unit in the
   Federation is a resident taxpayer: the same persons as čl. 6 st. 2 (`residentUnit` in both scopes). Read without
   that condition, čl. 45 st. 1 would be the broader norm and čl. 6 st. 2 *lex specialis* (`settled_if_broad_45`
   below): the conflict rests on reading 1.
2. *The witness item.* Revenue of the unit earned outside the Federation through work the unit does outside it
   (a contract performed in Republika Srpska by the unit's staff): earned outside the territory (čl. 45 st. 1) and
   not profit earned "poslovanjem na teritoriju Federacije" (čl. 6 st. 2). The two criteria (place where revenue is
   earned, place of the operations) are kept as two fields; the witness meets both.
3. *Permission against duty.* "samo za dobit koju je ona ostvarila poslovanjem na teritoriju Federacije" at least
   allows the unit to leave out of its tax base profit not earned by operations in the Federation (the weaker,
   permission reading the claim names); "su predmet oporezivanja, uključujući i prihode te poslovne jedinice
   ostvarene izvan teritorija" requires it to be included. Including revenue and taxing the profit made from it
   are taken together as one conduct, `included`.

**Priority.** Two provisions of one rulebook (same order, rank and act): posterior does not apply. With reading 1
their scopes are the same, and neither has a clause on priority: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0480CrossCheck

open BihLaw

/-- A business unit of a non-resident in the Federation and one item of revenue (with the profit made from it). -/
structure Situation where
  /-- a non-resident legal person ("nerezidentne pravne osobe"; "nerezidentno pravno lice") -/
  nonResident : Bool
  /-- it has a business unit in the Federation: a permanent place of business through which it does business
  (Zakon čl. 6) -/
  businessUnit : Bool
  /-- the unit's place of effective management and supervision is in the Federation, so it is a resident
  taxpayer (Pravilnik čl. 6 st. 2; Zakon čl. 3 st. 3) -/
  residentUnit : Bool
  /-- the item is revenue of the unit ("prihode te poslovne jedinice") -/
  ofUnit : Bool
  /-- earned outside the Federation ("ostvarene izvan teritorija Federacije") -/
  earnedOutside : Bool
  /-- earned by the unit's operations in the Federation ("ostvarila poslovanjem na teritoriju Federacije") -/
  byOperationsInFBiH : Bool
  deriving Repr, DecidableEq

/-- Whether the item is included in the tax base. -/
structure Conduct where
  included : Bool
  deriving Repr, DecidableEq

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Pravilnik čl. 6 st. 2: "Poslovna jedinica nerezidenta prema članu 6. Zakona je porezni obveznik, ukoliko se
mjesto stvarne uprave i nadzora poslovanja nalazi na teritoriju Federacije, samo za dobit koju je ona ostvarila
poslovanjem na teritoriju Federacije."

Conditions encoded: a non-resident's business unit (Zakon čl. 6) in the Federation whose place of effective
management and supervision is there. Permission (reading 3): leave out of the tax base an item not earned by
operations in the Federation. No exception; no clause on priority. -/
def unitOnlyFBiH : Norm Situation Conduct :=
  { source := pravilnik "čl. 6 st. 2",
    scope := fun s => s.nonResident = true ∧ s.businessUnit = true ∧ s.residentUnit = true,
    deontic := .permission fun s c => s.byOperationsInFBiH = false ∧ c.included = false }

/-- Pravilnik čl. 45 st. 1: "Svi prihodi nerezidentnih pravnih osoba koje imaju poslovnu jedinicu na teritoriju
Federacije su predmet oporezivanja, uključujući i prihode te poslovne jedinice ostvarene izvan teritorija
Federacije."

Conditions encoded: a non-resident legal person with a business unit in the Federation that is a resident taxpayer
(reading 1). Duty: every revenue is included in the tax base, the unit's revenue earned outside the Federation
expressly. No exception (st. 3 and 4 say what is earned *in* the Federation, for st. 2; they take nothing out of
st. 1); no clause on priority. -/
def allRevenue : Norm Situation Conduct :=
  { source := pravilnik "čl. 45 st. 1",
    scope := fun s => s.nonResident = true ∧ s.businessUnit = true ∧ s.residentUnit = true,
    deontic := .duty fun _ c => c.included = true }

/-- A resident business unit of a non-resident earns revenue in Republika Srpska by work its staff do there. -/
def witness : Situation :=
  { nonResident := true, businessUnit := true, residentUnit := true, ofUnit := true, earnedOutside := true,
    byOperationsInFBiH := false }

theorem unit_applies : unitOnlyFBiH.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem all_applies : allRevenue.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- Leaving the revenue out, which čl. 6 st. 2 allows, breaks čl. 45 st. 1. -/
theorem clash : Deontic.Clash unitOnlyFBiH.deontic allRevenue.deontic witness :=
  ⟨⟨false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

/-- One act, the same scope, no clause on priority: never settled. -/
theorem unsettled : ¬ Settled unitOnlyFBiH allRevenue ∧ ¬ Settled allRevenue unitOnlyFBiH :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: the business unit in the Federation of a non-resident company, managed and supervised there (so
a resident taxpayer), earns revenue on a contract its staff perform in Republika Srpska. Čl. 6 st. 2 makes the
unit a taxpayer only for profit earned by operating in the Federation, so it may leave this revenue out; čl. 45
st. 1 makes all the non-resident's revenue taxable, the unit's revenue earned outside the Federation expressly.
Two provisions of one rulebook with the same scope and no priority clause: genuine. -/
theorem conflict : GenuineConflict unitOnlyFBiH allRevenue :=
  ⟨witness, ⟨unit_applies, all_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- Revenue the unit earns by operating in the Federation: čl. 6 st. 2 allows no exclusion, no clash. -/
theorem no_clash_fbih_revenue :
    ¬ Deontic.Clash unitOnlyFBiH.deontic allRevenue.deontic { witness with byOperationsInFBiH := true } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- The alternative reading (čl. 45 st. 1 without the condition that the unit be a resident taxpayer): it is the
broader norm, čl. 6 st. 2 is strictly narrower, and *lex specialis* settles the collision for čl. 6 st. 2. The
conflict rests on reading 1. -/
def allRevenueBroad : Norm Situation Conduct :=
  { allRevenue with scope := fun s => s.nonResident = true ∧ s.businessUnit = true }

theorem settled_if_broad_45 : Settled unitOnlyFBiH allRevenueBroad := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨h1, h2, _⟩; exact ⟨h1, h2⟩
  · exact ⟨{ witness with residentUnit := false }, ⟨rfl, rfl⟩, fun ⟨_, _, h⟩ => Bool.noConfusion h⟩

end BihLaw.Findings.Bih0480CrossCheck
