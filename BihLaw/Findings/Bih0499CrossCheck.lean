import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0499, cross-check (MH-594)

Second formalization, written without reading `BihLaw.Findings.Bih0499` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25), čl. 36 (paragraphs are not numbered in the text; cited by position):

* st. 2: "Obveznik, koji je ostvario pravo na odbitak ulaznog poreza pri nabavci opreme i objekata za vršenje
  svoje poslovne djelatnosti, dužan je izvršiti ispravku odbitka ulaznog poreza ako prestane ispunjavati uslove
  za ostvarivanje ovog prava, i to u roku od pet godina od kalendarske godine u kojoj je počela upotreba opreme,
  a u slučaju nepokretne imovine, deset godina od momenta početka upotrebe objekata."
* st. 3: "Momenat početka upotrebe opreme i objekata iz stava 2. ovog člana smatra se poreskim periodom u kojem
  je izvršen odbitak ulaznog poreza."
* st. 5: "Ispravka odbitka ulaznog poreza ne vrši se ako je iznos ispravke dijela PDV-a koji se može odbiti
  manji od pet procenata (najniži nivo)."
* st. 6: "UIO može bliže regulirati primjenu odredbi ovog člana …": a delegation to regulate more closely, not a
  clause by which the law gives way to the rulebook.
* čl. 38 st. 1: "Poreski period za koji se obračunava PDV je jedan kalendarski mjesec."

*Reading.* For real property the duty to adjust arises when the taxpayer stops meeting the conditions of the
deduction within ten years counted from the tax period (a month) in which the deduction was made (st. 3 deems
that period the moment use began). The witness below is inside the ten years whether they run from the first or
the last day of that month.

**Rulebook.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 … 45/26), a
bylaw of the Indirect Taxation Authority, čl. 76:

* st. 1: "Periodom za ispravku iz člana 36. stav (2) Zakona smatra se period od pet kalendarskih godina,
  uključujući godinu početka upotrebe opreme. U slučaju nepokretne imovine, radi se o periodu od deset
  kalendarskih godina, uključujući godinu početka upotrebe objekta."
* st. 2: the moment use of a building began "dokazuje se knjigovodstvenom evidencijom …" (the actual start of
  use, not the tax period of the deduction).
* st. 3: "Nije potrebno da porezni obveznik izvrši ispravku odbitka ukoliko se srazmjerni dio PDV-a koji se može
  odbiti promijenio za manje od 5 % …" (the same floor as the law's st. 5).

*Reading (a contrario).* The adjustment period for real property is the ten calendar years from (and including)
the year use began; a change of use in a later calendar year falls outside it, so the rulebook allows the
taxpayer not to adjust. This permission is read a contrario from st. 1, which defines the period of the law's
duty.

**Witness.** Use of a business building begins in 2020 and the input tax on it is deducted in the tax period
March 2020. In January 2030 the taxpayer stops meeting the conditions (the building is put to exempt use), so
that the deductible share changes by 100 %. The law: January 2030 is within ten years of March 2020, adjust.
The rulebook: the period was 2020–2029, no adjustment. The clash is in the counting alone (here the use began
in the year of the deduction); a later start of use widens it the other way (not formalized).

**Priority.** A law and a bylaw of one legal order: specialis and posterior do not reach across ranks, and
neither text yields to the other; superior decides for the law but does not reconcile (subordinate illegality).

**Units.** Months as an index from January 2000 (0 = January 2000); calendar years as an index from 2000 (the
year of month `m` is `m / 12`).
-/

namespace BihLaw.Findings.Bih0499CrossCheck

open BihLaw

structure Situation where
  /-- the taxpayer exercised the right to deduct input tax on the purchase of the asset for its business
  (čl. 36 st. 2 "ostvario pravo na odbitak … pri nabavci opreme i objekata") -/
  deducted : Bool
  /-- the asset is real property (an "objekat", "nepokretna imovina"), not equipment -/
  realProperty : Bool
  /-- the taxpayer stopped meeting the conditions for the deduction (st. 2 "prestane ispunjavati uslove") -/
  ceasesConditions : Bool
  /-- the change of the deductible share, in whole percent (st. 5; Pravilnik čl. 76 st. 3: under 5 % no
  adjustment) -/
  changePercent : Nat
  /-- the tax period (month index) in which the deduction was made (st. 3) -/
  deductionMonth : Nat
  /-- the calendar year (index from 2000) in which use of the building actually began (Pravilnik čl. 76 st. 2) -/
  useStartYear : Nat
  /-- the month (index) in which the taxpayer stopped meeting the conditions -/
  changeMonth : Nat
  deriving Repr, DecidableEq

/-- Whether the taxpayer adjusts the deduction for that change. -/
abbrev Conduct := Bool

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Zakon čl. 36 st. 2, 3 and 5: "dužan je izvršiti ispravku odbitka ulaznog poreza ako prestane ispunjavati
uslove …, a u slučaju nepokretne imovine, deset godina od momenta početka upotrebe objekata"; the moment "smatra
se poreskim periodom u kojem je izvršen odbitak"; no adjustment under 5 %. Conditions: a deduction on real
property, the conditions cease, a change of at least 5 %, in a month from the deduction month to the ten years
after it (`< deductionMonth + 120`). Duty: adjust. -/
def lawDuty : Norm Situation Conduct :=
  { source := zakon "čl. 36 st. 2",
    scope := fun s => s.deducted = true ∧ s.realProperty = true ∧ s.ceasesConditions = true ∧
      5 ≤ s.changePercent ∧ s.deductionMonth ≤ s.changeMonth ∧ s.changeMonth < s.deductionMonth + 120,
    deontic := .duty fun _ c => c = true }

/-- Pravilnik čl. 76 st. 1 (a contrario): "U slučaju nepokretne imovine, radi se o periodu od deset kalendarskih
godina, uključujući godinu početka upotrebe objekta." Conditions: a deduction on real property and a change in
a calendar year after those ten (`useStartYear + 10 ≤ year of changeMonth`). Permission: not to adjust. -/
def bylawPermission : Norm Situation Conduct :=
  { source := pravilnik "čl. 76 st. 1 (a contrario)",
    scope := fun s => s.deducted = true ∧ s.realProperty = true ∧ s.useStartYear + 10 ≤ s.changeMonth / 12,
    deontic := .permission fun _ c => c = false }

/-- Use begins in 2020, deduction in March 2020 (month 242), the conditions cease in January 2030 (month 360)
with a 100 % change. -/
def witness : Situation :=
  { deducted := true, realProperty := true, ceasesConditions := true, changePercent := 100,
    deductionMonth := 242, useStartYear := 20, changeMonth := 360 }

theorem law_applies : lawDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [lawDuty, witness])

theorem bylaw_applies : bylawPermission.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [bylawPermission, witness])

/-- The rulebook allows not adjusting, which the law's duty forbids. -/
theorem clash : Deontic.Clash bylawPermission.deontic lawDuty.deontic witness :=
  ⟨false, rfl, Bool.noConfusion⟩

/-- Law and bylaw, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled bylawPermission lawDuty ∧ ¬ Settled lawDuty bylawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A building used from 2020 whose input tax was deducted in March 2020 and which goes to exempt use in January
2030: inside the law's ten years from the tax period of the deduction (čl. 36 st. 2, 3), so the taxpayer must
adjust; outside the rulebook's ten calendar years 2020–2029 (čl. 76 st. 1), so it need not. Law against bylaw:
genuine. -/
theorem conflict : GenuineConflict bylawPermission lawDuty :=
  ⟨witness, ⟨bylaw_applies, law_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- In December 2029 both periods are running: the rulebook's permission does not reach the case. -/
theorem no_collision_december_2029 :
    ¬ Collide bylawPermission lawDuty { witness with changeMonth := 359 } := by
  intro ⟨⟨h, _⟩, _⟩
  exact absurd h.2.2 (by decide)

/-- A change under 5 % needs no adjustment under the law either (st. 5): no collision. -/
theorem no_collision_under_floor :
    ¬ Collide bylawPermission lawDuty { witness with changePercent := 4 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h.2.2.2.1 (by decide)

end BihLaw.Findings.Bih0499CrossCheck
