import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0114: large exposure limit: exposure to one person or group may not exceed 25 % of Tier 1 after credit risk mitigation (ZB RS čl. 107 st. 1) vs 0 %-weighted government and similar exposures exempt from the 25 % limit, subject to a 350 % aggregate cap (Odluka o velikim izloženostima RS čl. 11, čl. 6 st. 4)

Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25; the
corpus's rebuild, no official consolidated text) and the Agency's Одлука о великим изложеностима (Službeni
glasnik Republike Srpske 106/25, 103/26; čl. 11 not changed by 103/26, čl. 6 st. 4 changed from 300 % to
350 % by its čl. 3 from 11. 11. 2026). Formalized in MH-326.

The law: 'Zabranjeno je da izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene
tehnike smanjenja kreditnog rizika prelazi 25% njenog osnovnog kapitala' (čl. 107 st. 1); its only
exception is the trading book: 'Banka može, u izuzetnom slučaju, u knjizi trgovanja prekoračiti
izloženost iz člana 107. ovog zakona ako su ispunjeni sljedeći uslovi: …' (čl. 109 st. 1). The decision
restates the limit (čl. 6 st. 1) and exempts from it 'ставке имовине које представљају потраживања од
централне владе, централне банке, регионалне владе или локалних власти и субјеката јавног сектора којима
се у складу са чл. 54-56. Одлуке о израчунавању капитала банака … додјељује пондер ризика 0%' (čl. 11
tač. 1), with a cap: 'Збир изложености према Савјету министара Босне и Херцеговине, Влади Републике Српске,
Влади Федерације Босне и Херцеговине и Влади Брчко Дистрикта Босне и Херцеговине не смије прелазити 350%
основног капитала банке' (čl. 6 st. 4, as 103/26 čl. 3 worded it from 11. 11. 2026; '300%' before). Under the capital decision (6/24, 70/26) exposures to the RS
Government are treated as exposures to the Council of Ministers (čl. 55 st. 2), weighted 0 % in the
domestic currency (čl. 54 st. 4).

Modelling choices.
* Situation: one exposure of a bank in Republika Srpska to one person after credit risk mitigation, its
  Tier 1 capital, whether the exposure is a claim on the RS Government weighted 0 % under the capital
  decision, whether it is in the trading book, and the bank's total exposure to the four governments.
* Conduct: whether the bank holds the exposure.
* The trading-book exception of čl. 109 st. 1 is an `Exception`, taken as holding for every trading-book
  exposure (its conditions 1–4 left out): that only narrows the law. The witness is in the banking book.
* The law's delegations cover calculating exposures, not exempting them: an exposure is the total of the
  claims on one person 'nakon izvršenih odgovarajućih umanjenja tih stavki, u skladu sa propisima
  Agencije' (čl. 106 st. 1), and the Agency prescribes 'postupak i način obračuna velike izloženosti' and
  the aggregate of large exposures (čl. 109 st. 5). The decision does not reduce these exposures; it
  calls them exempt from čl. 6 st. 1, caps them in a separate aggregate, and still requires them reported
  as large exposures 'на које се не примјењује члан 6. став 1.' (čl. 21 st. 1). Its residual clause
  (čl. 1 st. 3) does not reach a matter it defines. Neither act has a clause by which one yields to the
  other.
* Priority: the law outranks the decision (`superior`), which decides but does not reconcile. A bylaw
  against its law: genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0114

/-- One exposure of a bank in Republika Srpska to one person, after credit risk mitigation. -/
structure Exposure where
  /-- The bank's Tier 1 capital (osnovni kapital), KM. -/
  tier1 : Nat
  /-- The exposure, KM. -/
  amount : Nat
  /-- A claim on the RS Government weighted 0 % under the capital decision (čl. 54 st. 4, čl. 55
  st. 2). -/
  rsGovernmentZeroWeight : Bool
  /-- Held in the trading book. -/
  tradingBook : Bool
  /-- The bank's total exposure to the Council of Ministers and the RS, FBiH and Brčko governments, KM,
  this exposure included. -/
  governmentsTotal : Nat
  deriving Repr

/-- Conduct: the bank holds the exposure. -/
abbrev Holds := Bool

def zbSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о великим изложеностима",
    gazette := "Službeni glasnik Republike Srpske 106/25, 103/26", article }

/-- ZB RS čl. 109 st. 1: "Banka može, u izuzetnom slučaju, u knjizi trgovanja prekoračiti izloženost iz
člana 107. ovog zakona ako su ispunjeni sljedeći uslovi: …" Taken as holding for every trading-book
exposure. -/
def tradingBookException : Exception Exposure :=
  { source := zbSource "čl. 109 st. 1", holds := fun e => e.tradingBook = true }

/-- ZB RS čl. 107 st. 1: "Zabranjeno je da izloženost banke prema jednom licu ili grupi povezanih lica
nakon primjene tehnike smanjenja kreditnog rizika prelazi 25% njenog osnovnog kapitala."

Conditions encoded: an exposure of a bank in Republika Srpska to one person after credit risk
mitigation (the situation type); exception: čl. 109 st. 1. Compliant: the bank holds it only if it is at
most 25 % of Tier 1. -/
def limit25 : Norm Exposure Holds :=
  { source := zbSource "čl. 107 st. 1"
    scope := fun _ => True
    exceptions := [tradingBookException]
    deontic := .duty fun e holds => holds = true → 100 * e.amount ≤ 25 * e.tier1 }

/-- Odluka čl. 11: "Сљедеће изложености изузете су од примјене члана 6. став 1. ове oдлуке: 1) ставке
имовине које представљају потраживања од централне владе, централне банке, регионалне владе или
локалних власти и субјеката јавног сектора којима се у складу са чл. 54-56. Одлуке о израчунавању
капитала банака, који се односe на израчунавање капиталних захтјева за кредитни ризик, додјељује пондер
ризика 0%," čl. 6 st. 4: "Збир изложености према Савјету министара Босне и Херцеговине, Влади Републике
Српске, Влади Федерације Босне и Херцеговине и Влади Брчко Дистрикта Босне и Херцеговине не смије
прелазити 350% основног капитала банке." (103/26 čl. 3, from 11. 11. 2026; 300 % before.)

Conditions encoded: a claim on the RS Government weighted 0 %, the total to the four governments at
most 350 % of Tier 1 (the text from 11. 11. 2026). Allows: holding it. -/
def governmentExempt : Norm Exposure Holds :=
  { source := odlukaSource "čl. 11 tač. 1, čl. 6 st. 4"
    scope := fun e => e.rsGovernmentZeroWeight = true ∧ e.amount ≤ e.governmentsTotal ∧
      100 * e.governmentsTotal ≤ 350 * e.tier1
    deontic := .permission fun _ holds => holds = true }

/-- Witness: Tier 1 of 100 000 000 KM; bonds of the RS Government in KM worth 60 000 000 KM in the
banking book, the bank's only government exposure. -/
def witness : Exposure :=
  { tier1 := 100000000, amount := 60000000, rsGovernmentZeroWeight := true, tradingBook := false,
    governmentsTotal := 60000000 }

theorem collide : Collide governmentExempt limit25 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    ⟨trivial, fun e he hs => by
      have he' : e = tradingBookException := List.mem_singleton.mp he
      subst he'
      exact Bool.false_ne_true hs⟩,
    ⟨true, rfl, fun h => absurd (h rfl) (by decide)⟩⟩

/-- The witness in words: a bank in Republika Srpska with Tier 1 capital of 100 000 000 KM holds bonds
of the RS Government in KM worth 60 000 000 KM in its banking book, weighted 0 % (capital decision
čl. 54 st. 4, čl. 55 st. 2). The Agency's decision exempts them from its 25 % limit and they are within
the cap for the governments, both the 350 % from 11. 11. 2026 and the 300 % before (čl. 11 tač. 1, čl. 6
st. 4), so the bank may hold them; the law forbids
any exposure to one person above 25 % of Tier 1 after credit risk mitigation, its only exception the
trading book (čl. 107 st. 1, čl. 109 st. 1). A bylaw against its law, neither yielding: the conflict is
genuine. -/
theorem conflict : GenuineConflict governmentExempt limit25 :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0114
