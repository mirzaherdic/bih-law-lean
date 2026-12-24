import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0930, cross-check (MH-1196)

Second formalization, written without reading `BihLaw.Findings.Bih0930` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**Canton.** Zakon o prostornom uređenju (4/04, 4/14, 16/25), čl. 66:

* st. 1: "Uređenje zemljišta za gradnju financira se sredstvima ostvarenim iz nadoknade troškova za uređenje
  zemljišta za gradnju, iz nadoknade za korištenje zemljišta za gradnju, nadoknade za pogodnosti i iz drugih sredstava
  koja čine fond za uređenje zemljišta za gradnju na različitim razinama (županijska razina i razina jedinica lokalne
  samouprave) i ne drži se javnim prihodom."
* st. 2 earmarks the fund; st. 6 leaves payment and the fund's organisation to the canton's own regulation.

**Federation.** Zakon o pripadnosti javnih prihoda u FBiH (22/06 … 17/22):

* čl. 2 st. 1: public revenues are, among others, "naknade … utvrđeni zakonima i drugim propisima Bosne i
  Hercegovine, Federacije, kantona i jedinica lokalne samouprave". A fee a cantonal law sets is one.
* čl. 13 st. 1: "… jedinicama lokalne samouprave pripadaju i drugi javni prihodi kako slijedi: … b) 100% od naknada po
  osnovu korištenja i uređenja zemljišta".
* čl. 3 st. 2: the distribution "utvrđuje se i iskazuje u budžetu: … kantona i jedinica lokalne samouprave".
* čl. 25: "Danom stupanja na snagu ovog Zakona na teritoriji Federacije prestaje primjena propisa i drugih akata o
  finansiranju javne potrošnje i o pripadnosti javnih prihoda obuhvaćenih ovim Zakonom, koji su se do dana stupanja na
  snagu ovog Zakona primjenjivali na teritoriji Federacije."

The rulebook under that law (54/20 …, čl. 5.11) lists both fees as public revenues (722433, 722434) paid to the
accounts "budžeta jedinica lokalne samouprave".

**Readings.** "Ne drži se javnim prihodom" is grammatically said of the development of land; only the money can be a
revenue, so it is read of the fees. The collision proved is this classification, which is certain. That the canton's
own fund takes a part of the fees is not certain (čl. 66 names the levels, not the shares), so it is not used.
The fee for benefits ("pogodnosti", rent) is left out of the federal scope: čl. 13 names use and development only.

**čl. 25, the doubt.** The cantonal provision is of 2004, the clause of 2006. If čl. 25 reaches cantonal laws and
čl. 66 st. 1 is a rule "o pripadnosti javnih prihoda", the cantonal provision has had no application since May 2006.
The clause belongs to another legal order than the provision: the framework lets a clause settle a collision only
within one order, as decided for čl. 113 of the FBiH misdemeanour law ("Čl. 113", `docs/method/conflicts.md`; MH-988).
The provision still stands in the canton's law, amended in 2014 and 2025. `none_if_ended` states what the other
reading gives.
-/

namespace BihLaw.Findings.Bih0930CrossCheck

open BihLaw

inductive Fee where
  /-- "nadoknada troškova za uređenje zemljišta za gradnju"; "naknada po osnovu … uređenja zemljišta" -/
  | development
  /-- "nadoknada za korištenje zemljišta za gradnju"; "naknada po osnovu korištenja … zemljišta" -/
  | use
  /-- "nadoknada za pogodnosti" -/
  | benefits
  /-- other payments -/
  | other
  deriving Repr, DecidableEq

/-- A payment collected in a local unit of Hercegovačko-neretvanski kanton. -/
structure Payment where
  fee : Fee
  /-- the fee is for land for construction ("zemljište za gradnju") -/
  buildingLand : Bool

/-- How the money is treated. -/
structure Treatment where
  /-- held to be public revenue -/
  publicRevenue : Bool
  /-- the percentage that belongs to the local self-government unit -/
  localShare : Nat
  /-- shown in the unit's budget -/
  inLocalBudget : Bool

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o prostornom uređenju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

def fed (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22", article }

/-- Canton čl. 66 st. 1: the fees for building land that form the fund are not held to be public revenue. -/
def notRevenue : Norm Payment Treatment :=
  { source := hnk "čl. 66 st. 1"
    enacted := 20040616
    scope := fun p => p.buildingLand = true ∧ (p.fee = .development ∨ p.fee = .use ∨ p.fee = .benefits)
    deontic := .duty fun _ t => t.publicRevenue = false }

/-- FBiH čl. 13 st. 1 tač. b with čl. 2 st. 1 and čl. 3 st. 2: fees for the use and development of land (any land)
are public revenue, belong wholly to the local units and are shown in their budget. -/
def localRevenue : Norm Payment Treatment :=
  { source := fed "čl. 13 st. 1 tač. b"
    enacted := 20060509
    scope := fun p => p.fee = .development ∨ p.fee = .use
    deontic := .duty fun _ t => t.publicRevenue = true ∧ t.localShare = 100 ∧ t.inLocalBudget = true }

/-- An investor in Mostar pays the fee for the development of building land. -/
def witness : Payment := { fee := .development, buildingLand := true }

/-- The municipality must hold the fee of `witness` to be public revenue of its budget (federal law) and may not
hold it to be public revenue (cantonal law). Two legal orders; neither norm's own text yields. -/
theorem conflict : GenuineConflict notRevenue localRevenue := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩,
    unsettled_of_order_ne (by simp [notRevenue, localRevenue, hnk, fed]) (fun h => h) (fun h => h)⟩
  intro t ⟨h1, h2, _⟩
  simp only at h1 h2
  rw [h1] at h2
  cases h2

/-- The cantonal provision on the reading that čl. 25 of the federal law ended its application for the revenues that
law covers. -/
def notRevenueIfEnded : Norm Payment Treatment :=
  { notRevenue with
    exceptions := [{ source := fed "čl. 25", holds := fun p => p.fee = .development ∨ p.fee = .use }] }

/-- On that reading nothing collides: every payment the federal norm governs is taken out of the cantonal one. -/
theorem none_if_ended : ¬ GenuineConflict notRevenueIfEnded localRevenue := by
  intro ⟨p, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self _ _, hg.1.2.1.1⟩) hg

end BihLaw.Findings.Bih0930CrossCheck
