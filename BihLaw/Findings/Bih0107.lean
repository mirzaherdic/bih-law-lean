import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0107: large exposure limit: exposure to one person or group may not exceed 25 % of Tier 1 capital, with an exception only for the trading book (ZoB čl. 90 st. 1, 3) vs 0 %-weighted government exposures exempt from the 25 % limit, subject to a 300 % aggregate cap (Odluka o velikim izloženostima čl. 14, čl. 9 st. 4)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the corpus's rebuild, no official
consolidated text; čl. 90 st. 1–3 as amended by 22/25 čl. 12, which put 'osnovnog' (Tier 1) capital in
place of 'priznatog') and the Agency's
Odluka o velikim izloženostima (Službene novine Federacije BiH 98/25). Formalized in MH-326.

The law: 'Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika smanjenja
kreditnog rizika ne smije prelaziti 25% osnovnog kapitala banke' (čl. 90 st. 1); its only exception is the
trading book: 'Banka može u izuzetnom slučaju prekoračiti ograničenja iz stava (1) ovog člana za
izloženosti u knjizi trgovanja ako su ispunjeni sljedeći uslovi: …' (st. 3). The decision restates the
limit (čl. 9 st. 1) and exempts from it, among others, 'stavke imovine koje predstavljaju potraživanja od
Vlade FBiH, Vlade Republike Srpske, Vlade Distrikta Brčko, kojima se u skladu sa članom 55. Odluke o
izračunavanju kapitala banke, dodjeljuje ponder rizika 0%' (čl. 14 tač. b), with a cap: 'Zbir izloženosti
prema Vijeću ministara BiH, Vladi FBiH, Vladi RS-a i Vladi Brčko Distrikta ne smije prelaziti 300%
osnovnog kapitala banke' (čl. 9 st. 4). Under the capital decision (98/23, 13/24) exposures to the FBiH
Government are treated as exposures to the central government of BiH (čl. 55 st. 2), weighted 0 % when
in the domestic currency (čl. 54 st. 4).

Modelling choices.
* Situation: one exposure of an FBiH bank to one person after credit risk mitigation, its Tier 1 capital,
  whether the exposure is a claim on the FBiH Government weighted 0 % under the capital decision, whether
  it is in the trading book, and the bank's total exposure to the four governments.
* Conduct: whether the bank holds the exposure.
* The trading-book exception of čl. 90 st. 3 is an `Exception`, taken as holding for every trading-book
  exposure (its conditions a–d left out): that only narrows the law, so no conflict is invented by it.
  The witness is in the banking book.
* The law's delegation, 'Agencija propisuje bliže uslove i način izračuna velike izloženosti kao i zbir
  svih najvećih dozvoljenih izloženosti banke' (čl. 90 st. 7), covers how an exposure is calculated and
  the aggregate of large exposures, not exempting a calculated exposure from the limit: the decision
  itself calls these 'izloženosti koje su izuzete od primjene člana 9. stava (1)' and caps them in a
  separate aggregate. Its residual clause (čl. 1 st. 3: matters 'koja nisu definisana ovom odlukom' are
  governed by the law) does not reach a matter the decision defines. Neither act has a clause by which one
  yields to the other. The exemptions of tač. g–i (cash collateral, own certificates of deposit, unused
  low-risk credit lines) may amount to credit risk mitigation and are not used.
* Priority: the law outranks the decision (`superior`), which decides but does not reconcile. A bylaw
  against its law: genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0107

/-- One exposure of an FBiH bank to one person, after credit risk mitigation. -/
structure Exposure where
  /-- The bank's Tier 1 capital (osnovni kapital, ZoB čl. 2 tač. gg), KM. -/
  tier1 : Nat
  /-- The exposure, KM. -/
  amount : Nat
  /-- A claim on the FBiH Government weighted 0 % under the capital decision (čl. 54 st. 4, čl. 55
  st. 2). -/
  fbihGovernmentZeroWeight : Bool
  /-- Held in the trading book. -/
  tradingBook : Bool
  /-- The bank's total exposure to the Council of Ministers and the FBiH, RS and Brčko governments, KM,
  this exposure included. -/
  governmentsTotal : Nat
  deriving Repr

/-- Conduct: the bank holds the exposure. -/
abbrev Holds := Bool

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službene novine Federacije BiH 98/25", article }

/-- ZoB čl. 90 st. 3: "Banka može u izuzetnom slučaju prekoračiti ograničenja iz stava (1) ovog člana za
izloženosti u knjizi trgovanja ako su ispunjeni sljedeći uslovi: …" Taken as holding for every
trading-book exposure. -/
def tradingBookException : Exception Exposure :=
  { source := zobSource "čl. 90 st. 3", holds := fun e => e.tradingBook = true }

/-- ZoB čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene
tehnika smanjenja kreditnog rizika ne smije prelaziti 25% osnovnog kapitala banke."

Conditions encoded: an exposure of an FBiH bank to one person after credit risk mitigation (the
situation type); exception: st. 3. Compliant: the bank holds it only if it is at most 25 % of Tier 1. -/
def limit25 : Norm Exposure Holds :=
  { source := zobSource "čl. 90 st. 1"
    scope := fun _ => True
    exceptions := [tradingBookException]
    deontic := .duty fun e holds => holds = true → 100 * e.amount ≤ 25 * e.tier1 }

/-- Odluka čl. 14: "Izloženosti koje su izuzete od primjene člana 9. stava (1) ove odluke su: … b) stavke
imovine koje predstavljaju potraživanja od Vlade FBiH, Vlade Republike Srpske, Vlade Distrikta Brčko,
kojima se u skladu sa članom 55. Odluke o izračunavanju kapitala banke, dodjeljuje ponder rizika 0%;"
čl. 9 st. 4: "Zbir izloženosti prema Vijeću ministara BiH, Vladi FBiH, Vladi RS-a i Vladi Brčko
Distrikta ne smije prelaziti 300% osnovnog kapitala banke."

Conditions encoded: a claim on the FBiH Government weighted 0 %, the total to the four governments at
most 300 % of Tier 1. Allows: holding it. -/
def governmentExempt : Norm Exposure Holds :=
  { source := odlukaSource "čl. 14 tač. b, čl. 9 st. 4"
    scope := fun e => e.fbihGovernmentZeroWeight = true ∧ e.amount ≤ e.governmentsTotal ∧
      100 * e.governmentsTotal ≤ 300 * e.tier1
    deontic := .permission fun _ holds => holds = true }

/-- Witness: Tier 1 of 100 000 000 KM; bonds of the FBiH Government in KM worth 60 000 000 KM in the
banking book, the bank's only government exposure. -/
def witness : Exposure :=
  { tier1 := 100000000, amount := 60000000, fbihGovernmentZeroWeight := true, tradingBook := false,
    governmentsTotal := 60000000 }

theorem collide : Collide governmentExempt limit25 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    ⟨trivial, fun e he hs => by
      have he' : e = tradingBookException := List.mem_singleton.mp he
      subst he'
      exact Bool.false_ne_true hs⟩,
    ⟨true, rfl, fun h => absurd (h rfl) (by decide)⟩⟩

/-- The witness in words: an FBiH bank with Tier 1 capital of 100 000 000 KM holds bonds of the FBiH
Government in KM worth 60 000 000 KM in its banking book, weighted 0 % (capital decision čl. 54 st. 4,
čl. 55 st. 2). The Agency's decision exempts them from its 25 % limit and they are within the 300 % cap
for the governments (čl. 14 tač. b, čl. 9 st. 4), so the bank may hold them; the law forbids any exposure
to one person above 25 % of Tier 1 after credit risk mitigation, its only exception the trading book
(čl. 90 st. 1, 3). A bylaw against its law, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict governmentExempt limit25 :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0107
