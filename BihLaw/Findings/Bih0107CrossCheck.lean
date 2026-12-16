import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0107, cross-check (MH-327)

Second formalization, written without reading `BihLaw.Findings.Bih0107` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26; čl. 90 as amended by 22/25 čl. 12),
`corpus/fbih/odluka-o-velikim-izlozenostima/` (98/25, not amended) and, for the risk weights it cites,
`corpus/fbih/odluka-o-izracunavanju-kapitala-banke/` (98/23, 13/24).

**The provisions.** Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26):

* čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika
  smanjenja kreditnog rizika ne smije prelaziti 25% osnovnog kapitala banke."
* čl. 90 st. 3: "Banka može u izuzetnom slučaju prekoračiti ograničenja iz stava (1) ovog člana za
  izloženosti u knjizi trgovanja ako su ispunjeni sljedeći uslovi: a) … prekoračenje u potpunosti
  proizlazi iz knjige trgovanja, b) … dodatni kapitalni zahtjev …, c) … 500% …, d) … 600% …": the only
  exception the law makes.
* čl. 90 st. 6: the Agency sets a deadline for a bank to comply with the limit after an excess; this is a
  remedy, not a permission to exceed. čl. 90 st. 7: "Agencija propisuje bliže uslove i način izračuna
  velike izloženosti kao i zbir svih najvećih dozvolјenih izloženosti banke."
* čl. 2 tač. nn: "Izloženost banke predstavlјa zbir svih bilansnih i svih vanbilansnih izloženosti
  kreditnom i ostalim vrstama rizika prema jednom licu ili grupi povezanih lica."
* čl. 254: in force on the eighth day after publication (12. 4. 2017), so 20. 4. 2017.

Odluka o velikim izloženostima (Službene novine Federacije BiH 98/25), binding banks with their seat in
FBiH licensed by the Agency (čl. 1 st. 2):

* čl. 9 st. 1: the same 25 % limit; st. 4: "Zbir izloženosti prema Vijeću ministara BiH, Vladi FBiH,
  Vladi RS-a i Vladi Brčko Distrikta ne smije prelaziti 300% osnovnog kapitala banke."
* čl. 14: "Izloženosti koje su izuzete od primjene člana 9. stava (1) ove odluke su: … b) stavke imovine
  koje predstavljaju potraživanja od Vlade FBiH, Vlade Republike Srpske, Vlade Distrikta Brčko, kojima
  se u skladu sa članom 55. Odluke o izračunavanju kapitala banke, dodjeljuje ponder rizika 0%; …".
* čl. 1 st. 3 sends matters the decision does not define to the law: a gap rule, not a clause that
  yields where the decision does define (as čl. 14 does).
* čl. 27: in force on the eighth day after publication (24. 12. 2025), so 1. 1. 2026.

Odluka o izračunavanju kapitala banke: čl. 55 st. 2 treats exposures to Vlada FBiH as exposures to the
Centralna vlada BiH, and čl. 54 st. 4 weights those in domestic currency at 0 %.

**The collision.** A bank holds a claim on the Government of FBiH in KM in its banking book (0 % weight)
of 40 % of its Tier 1 capital, with no other exposure to the governments of čl. 9 st. 4. The decision
exempts it from the 25 % limit and its 300 % aggregate cap is met: allowed. The law forbids any exposure to
one person above 25 % of Tier 1; its only exception, the trading book, does not apply.

**Priority.** A law and a bylaw of the Federation; neither yields to the other. Genuine
(`unsettled_of_rank_ne`); the law prevails as the higher norm (`law_prevails`).

**Readings.**

* The Government of FBiH is "jedno lice" for čl. 90 st. 1: the law exempts no debtor, and a direct
  claim on it is not reduced by a technique of credit risk mitigation (unlike a guaranteed exposure,
  which the law's own "nakon primjene tehnika smanjenja kreditnog rizika" may already reduce). The
  witness therefore uses a direct claim (čl. 14 tač. b), not a guarantee (tač. d, e).
* čl. 90 st. 7 lets the Agency set "bliže uslove i način izračuna"; an exemption of whole classes of
  exposures from the limit is read as beyond that delegation, not as a calculation method. Whether the
  delegation reaches so far is the question on which the finding turns.
* "izuzete od primjene člana 9. stava (1)" is read as a permission to exceed 25 % for such claims,
  limited only by the 300 % aggregate of čl. 9 st. 4.
* The trading-book exception of čl. 90 st. 3 is one `Exception` that holds when all of its conditions
  a–d do; the witness's claim is in the banking book.
-/

namespace BihLaw.Findings.Bih0107CrossCheck

open BihLaw

/-- An exposure of an FBiH bank to one person. -/
structure Situation where
  /-- the bank has its seat in FBiH and the Agency's licence (decision čl. 1 st. 2) -/
  fbihBank : Bool
  /-- the exposure is an asset item that is a claim on Vlada FBiH, Vlada RS or Vlada Distrikta Brčko
  (decision čl. 14 tač. b) -/
  claimOnEntityGovernment : Bool
  /-- the capital decision (čl. 55 st. 2 with čl. 54 st. 4) assigns it a 0 % risk weight -/
  zeroWeight : Bool
  /-- the bank's exposures to the other governments of decision čl. 9 st. 4, in % of Tier 1 -/
  otherGovernmentsPct : Nat
  /-- an excess over 25 % would arise wholly from the trading book and meet ZoB čl. 90 st. 3 tač. a–d -/
  tradingBookExcess : Bool
  deriving Repr, DecidableEq

/-- What the bank holds. -/
structure Conduct where
  /-- its exposure to that person after credit risk mitigation, in % of Tier 1 capital -/
  exposurePct : Nat
  deriving Repr, DecidableEq

def zobSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def leSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službene novine Federacije BiH 98/25", article }

/-- ZoB čl. 90 st. 3: an excess wholly from the trading book, conditions a–d met. -/
def tradingBook : Exception Situation :=
  { source := zobSrc "čl. 90 st. 3", holds := fun s => s.tradingBookExcess = true }

/-- ZoB čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene
tehnika smanjenja kreditnog rizika ne smije prelaziti 25% osnovnog kapitala banke." Condition: an FBiH
bank's exposure to one person. Duty: at most 25 % of Tier 1. Exception: st. 3 (trading book). -/
def lawLimit : Norm Situation Conduct :=
  { source := zobSrc "čl. 90 st. 1",
    enacted := 20170420,
    scope := fun s => s.fbihBank = true,
    exceptions := [tradingBook],
    deontic := .duty fun _ c => c.exposurePct ≤ 25 }

/-- Decision čl. 14 tač. b with čl. 9 st. 4: claims on Vlada FBiH, RS or Brčko weighted 0 % "izuzete
[su] od primjene člana 9. stava (1)"; "Zbir izloženosti prema Vijeću ministara BiH, Vladi FBiH, Vladi
RS-a i Vladi Brčko Distrikta ne smije prelaziti 300% osnovnog kapitala banke." Conditions: an FBiH bank,
a claim on an entity or Brčko government, 0 % weight. Allows: an exposure that keeps the aggregate within
300 %. -/
def exemption : Norm Situation Conduct :=
  { source := leSrc "čl. 14 tač. b, čl. 9 st. 4",
    enacted := 20260101,
    scope := fun s => s.fbihBank = true ∧ s.claimOnEntityGovernment = true ∧ s.zeroWeight = true,
    deontic := .permission fun s c => c.exposurePct + s.otherGovernmentsPct ≤ 300 }

/-- The witness: a banking-book claim on Vlada FBiH in KM, no other government exposures. -/
def witness : Situation :=
  { fbihBank := true, claimOnEntityGovernment := true, zeroWeight := true, otherGovernmentsPct := 0,
    tradingBookExcess := false }

theorem collide : Collide exemption lawLimit witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he
    simp [lawLimit] at he
    subst he
    simp [tradingBook, witness]
  · refine ⟨{ exposurePct := 40 }, ?_, ?_⟩
    · show 40 + 0 ≤ 300
      decide
    · show ¬ (40 ≤ 25)
      decide

theorem unsettled : ¬ Settled exemption lawLimit ∧ ¬ Settled lawLimit exemption :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is applied where they collide: it is the higher norm of one legal order. -/
theorem law_prevails : Prevails lawLimit exemption witness :=
  (superior_beats_posterior (a := lawLimit) (b := exemption) rfl (by decide) (fun h => h)
    (fun h => h) collide.2.1 collide.1).2

/-- An FBiH bank holds a banking-book claim on the Government of FBiH in KM (0 % weight) of 40 % of its
Tier 1 capital and no other government exposure. Decision čl. 14 tač. b exempts it from the 25 % limit
and the 300 % aggregate of čl. 9 st. 4 is met; ZoB čl. 90 st. 1 forbids any exposure to one person above
25 %, with an exception only for the trading book. Bylaw against law: no reconciling rule decides it. -/
theorem conflict : GenuineConflict exemption lawLimit :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0107CrossCheck
