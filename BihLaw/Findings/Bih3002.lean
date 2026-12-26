import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3002: distribution of revenue among the municipalities of Kanton Sarajevo: in proportion to what is collected in each (Ustav KS čl. 38 st. 6) vs by the federal formula (FBiH Zakon o pripadnosti javnih prihoda čl. 24 st. 1): rejected, the two divide different money

Formalized in MH-2087.

Ustav Kantona Sarajevo čl. 38 st. 6, second sentence: 'Ostvareni prihodi na području Kantona se raspoređuju Kantonu i općinama srazmjerno nivou
njihovog ostvarivanja na pojedinim općinama, te prema drugim kriterijumima utvrđenim propisom Kantona.'

Zakon o pripadnosti javnih prihoda u FBiH:
* čl. 24 st. 1: 'Ukupni prihodi iz člana 12. ovog zakona, koji pripadaju jedinicama lokalne samouprave, u Kantonu Sarajevo raspodjeljuju se
  jedinicama lokalne samouprave prema sljedećoj formuli …' (68 % population, 5 % area, 20 % pupils, 7 % development).
* čl. 12 st. 1, 6 st. 1 tač. c, 4 st. 1 tač. a: these are the local units' 8,42 % of the Federation's share of the revenue from the State's single
  account, given to each unit by population, area, pupils and development.

Reading. The canton's rule divides revenue realised in the canton, between the canton and its municipalities, by where it was realised. The federal
formula divides a part of a pool collected in the whole country, set apart for local units only and reckoned without regard to where it was
collected. The money of čl. 24 st. 1 is therefore not 'ostvareni prihodi na području Kantona'. This is an inference from the two texts, not an
express clause. On the other reading (every revenue that reaches the canton's municipalities) the pair collides (`conflict_if_every_revenue`).
-/

namespace BihLaw.Findings.Bih3002

/-- Where the money to divide comes from. -/
inductive Pool where
  /-- Collected in the municipalities of the canton. -/
  | realisedInCanton
  /-- The local units' share of the revenue from the State's single account (čl. 6 st. 1 tač. c, 12). -/
  | singleAccountShare
  deriving Repr, DecidableEq

/-- Money divided between two municipalities with the same area, pupils and development. -/
structure Division where
  pool : Pool
  /-- The canton has adopted other criteria by regulation. -/
  otherCriteria : Bool
  amount : Nat
  collectedA : Nat
  collectedB : Nat
  populationA : Nat
  populationB : Nat
  deriving Repr, DecidableEq

/-- What each municipality gets. -/
structure Shares where
  a : Nat
  b : Nat
  deriving Repr, DecidableEq

/-- Ustav KS čl. 38 st. 6 (quoted above). Conditions encoded: revenue realised in the canton; no other criterion adopted. Compliant: all is
divided in proportion to what was collected in each. -/
def byCollection : Norm Division Shares :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
        article := "čl. 38 st. 6" }
    scope := fun s => s.pool = .realisedInCanton ∧ s.otherCriteria = false
    deontic := .duty fun s c => c.a + c.b = s.amount ∧ c.a * s.collectedB = c.b * s.collectedA }

/-- Zakon o pripadnosti javnih prihoda čl. 24 st. 1 (quoted above). Condition encoded: the money is the revenue of čl. 12. Compliant: all is
divided, and of two municipalities alike in the rest the more populous gets more. -/
def byFormula : Norm Division Shares :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22", article := "čl. 24 st. 1" }
    scope := fun s => s.pool = .singleAccountShare
    deontic := .duty fun s c => c.a + c.b = s.amount ∧ (s.populationB < s.populationA → c.b < c.a) }

/-- No money falls under both rules. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt byCollection byFormula s :=
  fun _ ⟨⟨⟨⟨ha, _⟩, _⟩, ⟨hb, _⟩, _⟩, _⟩ => Pool.noConfusion (ha.symm.trans hb)

/-- The reading not taken: the canton's rule covers every revenue that reaches its municipalities. -/
def everyRevenue : Norm Division Shares :=
  { byCollection with scope := fun s => s.otherCriteria = false }

/-- Control: on that reading the pair collides, where equal amounts are collected and one municipality has twice the inhabitants. -/
theorem conflict_if_every_revenue : GenuineConflict everyRevenue byFormula := by
  refine ⟨{ pool := .singleAccountShare, otherCriteria := false, amount := 100, collectedA := 50, collectedB := 50,
            populationA := 60000, populationB := 30000 },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨_, hp⟩, _, hf⟩
  have hp : c.a * 50 = c.b * 50 := hp
  have hf : c.b < c.a := hf (by decide)
  omega

end BihLaw.Findings.Bih3002
