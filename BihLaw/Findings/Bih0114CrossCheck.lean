import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0114, cross-check (MH-327)

Second formalization, written without reading `BihLaw.Findings.Bih0114` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-bankama-republike-srpske/` (4/17, 19/18, 54/19, 63/24, 45/25),
`corpus/rs/odluka-o-velikim-izlozenostima/` (106/25 with 103/26 applied; 103/26 does not touch čl. 11,
but its čl. 3 replaced "300%" by "350%" in čl. 6 st. 4, applied from its entry into force on 11. 11. 2026;
corrected in MH-408) and, for the risk weights it cites, `corpus/rs/odluka-o-izracunavanju-kapitala-banaka/`
(6/24, 70/26).

**The provisions.** Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18,
54/19, 63/24, 45/25):

* čl. 107 st. 1: "Zabranjeno je da izloženost banke prema jednom licu ili grupi povezanih lica nakon
  primjene tehnike smanjenja kreditnog rizika prelazi 25% njenog osnovnog kapitala."
* čl. 109 st. 1: "Banka može, u izuzetnom slučaju, u knjizi trgovanja prekoračiti izloženost iz člana
  107. ovog zakona ako su ispunjeni slјedeći uslovi: 1) prekoračenje … proizlazi u potpunosti iz knjige
  trgovanja, 2) … dodatni kapitalni zahtjev …, 3) … 500% …, 4) … 600% …": the only exception the law
  makes.
* čl. 109 st. 5: "Agencija donosi akt kojim propisuje postupak i način obračuna velike izloženosti, kao i
  propisuje najveći dozvolјeni zbir svih velikih izloženosti banke."
* čl. 296: in force on the eighth day after publication (17. 1. 2017), so 25. 1. 2017.

Одлука о великим изложеностима (Službeni glasnik Republike Srpske 106/25, 103/26), binding banks with
their seat in RS licensed by the Agency (čl. 1 st. 2):

* čl. 6 st. 1: the same 25 % limit; st. 4: "Збир изложености према Савјету министара Босне и
  Херцеговине, Влади Републике Српске, Влади Федерације Босне и Херцеговине и Влади Брчко Дистрикта Босне
  и Херцеговине не смије прелазити 350% основног капитала банке." (103/26 čl. 3, from 11. 11. 2026;
  before that day the text read "300%")
* čl. 11: "Сљедеће изложености изузете су од примјене члана 6. став 1. ове одлуке: 1) ставке имовине које
  представљају потраживања од централне владе, централне банке, регионалне владе или локалних власти и
  субјеката јавног сектора којима се у складу са чл. 54-56. Одлуке о израчунавању капитала банака …
  додјељује пондер ризика 0%, … 4) остале изложености према лицима из т. 1. и 2. овог става или за које
  гарантују та лица, …".
* čl. 1 st. 3 sends matters the decision does not define to the law: a gap rule, not a clause that
  yields where the decision does define (as čl. 11 does).
* čl. 22 st. 1: in force on the eighth day after publication (5. 12. 2025), so 13. 12. 2025, and applied
  as ZB RS čl. 292a provides (nine months from the entry into force of the law as amended); the witness
  is a later situation.

Одлука о израчунавању капитала банака: čl. 55 st. 2 treats exposures to the Government of RS as
exposures to the Савјет министара БиХ, and čl. 54 st. 4 weights those in domestic currency at 0 %.

**The collision.** A bank in RS holds a claim on the Government of RS in KM in its banking book (0 %
weight) of 40 % of its Tier 1 capital, with no other exposure to the governments of čl. 6 st. 4. The
decision exempts it from the 25 % limit (čl. 11 tač. 1) and the aggregate is met, below both the 350 %
of 103/26 and the 300 % before 11. 11. 2026: allowed. The law
forbids any exposure to one person above 25 % of Tier 1 after credit risk mitigation; its only exception,
the trading book (čl. 109 st. 1), does not apply.

**Priority.** A law and a bylaw of Republika Srpska; neither yields to the other. Genuine
(`unsettled_of_rank_ne`); the law prevails as the higher norm (`law_prevails`).

**Readings.**

* The Government of RS is "jedno lice" for čl. 107 st. 1: the law exempts no debtor. A direct claim on
  it is not reduced by a technique of credit risk mitigation; an exposure guaranteed by it (čl. 11 tač. 3,
  4) may be, by the law's own words "nakon primjene tehnike smanjenja kreditnog rizika", so the witness
  uses a direct claim (tač. 1). Tač. 4's other exposures to the persons of tač. 1 (off-balance-sheet
  items) collide the same way and are not modelled.
* čl. 109 st. 5 lets the Agency set "postupak i način obračuna"; an exemption of whole classes of
  exposures from the limit is read as beyond that delegation, not a calculation method.
* "изузете су од примјене члана 6. став 1." is read as a permission to exceed 25 % for such claims,
  limited only by the aggregate of čl. 6 st. 4 (350 % from 11. 11. 2026, 300 % before).
* The trading-book exception of čl. 109 st. 1 is one `Exception` that holds when all of its conditions
  1–4 do; the witness's claim is in the banking book.
-/

namespace BihLaw.Findings.Bih0114CrossCheck

open BihLaw

/-- An exposure of an RS bank to one person. -/
structure Situation where
  /-- the bank has its seat in RS and the Agency's licence (decision čl. 1 st. 2) -/
  rsBank : Bool
  /-- the exposure is an asset item that is a claim on a central or regional government, central bank,
  local authority or public sector entity (decision čl. 11 tač. 1) -/
  claimOnGovernment : Bool
  /-- the capital decision (čl. 54–56) assigns it a 0 % risk weight -/
  zeroWeight : Bool
  /-- the bank's exposures to the other governments of decision čl. 6 st. 4, in % of Tier 1 -/
  otherGovernmentsPct : Nat
  /-- an excess over 25 % would arise wholly from the trading book and meet ZB RS čl. 109 st. 1
  tač. 1–4 -/
  tradingBookExcess : Bool
  deriving Repr, DecidableEq

/-- What the bank holds. -/
structure Conduct where
  /-- its exposure to that person after credit risk mitigation, in % of Tier 1 capital -/
  exposurePct : Nat
  deriving Repr, DecidableEq

def zbSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

def leSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о великим изложеностима",
    gazette := "Službeni glasnik Republike Srpske 106/25, 103/26", article }

/-- ZB RS čl. 109 st. 1: an excess wholly from the trading book, conditions 1–4 met. -/
def tradingBook : Exception Situation :=
  { source := zbSrc "čl. 109 st. 1", holds := fun s => s.tradingBookExcess = true }

/-- ZB RS čl. 107 st. 1: "Zabranjeno je da izloženost banke prema jednom licu ili grupi povezanih lica
nakon primjene tehnike smanjenja kreditnog rizika prelazi 25% njenog osnovnog kapitala." Condition: an RS
bank's exposure to one person. Duty: at most 25 % of Tier 1. Exception: čl. 109 st. 1 (trading book). -/
def lawLimit : Norm Situation Conduct :=
  { source := zbSrc "čl. 107 st. 1",
    enacted := 20170125,
    scope := fun s => s.rsBank = true,
    exceptions := [tradingBook],
    deontic := .duty fun _ c => c.exposurePct ≤ 25 }

/-- Decision čl. 11 tač. 1 with čl. 6 st. 4: claims on governments and similar bodies weighted 0 %
"изузете су од примјене члана 6. став 1."; the sum of exposures to the Council of Ministers and the
governments of RS, FBiH and Brčko "не смије прелазити 350% основног капитала банке". Conditions: an RS
bank, such a claim, 0 % weight. Allows: an exposure that keeps the aggregate within 350 % (the text of
103/26 čl. 3, from 11. 11. 2026; 300 % before, which the witness meets too). -/
def exemption : Norm Situation Conduct :=
  { source := leSrc "čl. 11 tač. 1, čl. 6 st. 4",
    enacted := 20251213,
    scope := fun s => s.rsBank = true ∧ s.claimOnGovernment = true ∧ s.zeroWeight = true,
    deontic := .permission fun s c => c.exposurePct + s.otherGovernmentsPct ≤ 350 }

/-- The witness: a banking-book claim on the Government of RS in KM, no other government exposures. -/
def witness : Situation :=
  { rsBank := true, claimOnGovernment := true, zeroWeight := true, otherGovernmentsPct := 0,
    tradingBookExcess := false }

theorem collide : Collide exemption lawLimit witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he
    simp [lawLimit] at he
    subst he
    simp [tradingBook, witness]
  · refine ⟨{ exposurePct := 40 }, ?_, ?_⟩
    · show 40 + 0 ≤ 350
      decide
    · show ¬ (40 ≤ 25)
      decide

theorem unsettled : ¬ Settled exemption lawLimit ∧ ¬ Settled lawLimit exemption :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is applied where they collide: it is the higher norm of one legal order. -/
theorem law_prevails : Prevails lawLimit exemption witness :=
  (superior_beats_posterior (a := lawLimit) (b := exemption) rfl (by decide) (fun h => h)
    (fun h => h) collide.2.1 collide.1).2

/-- A bank in RS holds a banking-book claim on the Government of RS in KM (0 % weight) of 40 % of its
Tier 1 capital and no other government exposure. Decision čl. 11 tač. 1 exempts it from the 25 % limit
and the aggregate of čl. 6 st. 4 is met (350 % from 11. 11. 2026, 300 % before); ZB RS čl. 107 st. 1 forbids any exposure to one person
above 25 %, with an exception only for the trading book (čl. 109 st. 1). Bylaw against law: no
reconciling rule decides it. -/
theorem conflict : GenuineConflict exemption lawLimit :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0114CrossCheck
