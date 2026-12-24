import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1541: who sets the position supplement of a city or municipal attorney in Zapadnohercegovački kanton: the mayor (Zakon o pravobraniteljstvu čl. 45 st. 4) vs the city or municipal council (FBiH Zakon o plaćama i naknadama u organima vlasti čl. 62 st. 2)

Formalized in MH-1065.

Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj (13/07, 17/11, 21/17, 20/19):
* čl. 1 st. 1: 'Pravobraniteljstvo je samostalno tijelo Županije Zapadnohercegovačke … grada odnosno općine …'
* čl. 45 st. 1, 2: attorneys and deputies have a 'položajni dodatak', 'do 30% od njihove plaće'.
* čl. 45 st. 4: 'Položajni dodatak za gradskog/općinskog pravobranitelja, odnosno zamjenika gradskog/općinskog pravobranitelja utvrđuje
  Gradonačelnik/Općinski načelnik.' (St. 3 has the cantonal Government set the cantonal attorney's.)

Zakon o plaćama i naknadama u organima vlasti Federacije BiH (45/10, 111/12, 20/17):
* čl. 1: governs the pay of, among others, 'pravobranioca', 'te primjena ovog zakona u kantonima, gradovima i općinama u Federaciji'.
* čl. 62 st. 1: 'Prava na naknade i dodatke na plaću zaposlenih u organima vlasti Federacije odnose se i na zaposlene u kantonu, općini i
  gradu u skladu sa članom 43. ovog zakona.'
* čl. 62 st. 2: 'Visinu i način ostvarivanja prava na naknade i dodatke na plaću za kantone utvrdit će vlada kantona, a za općinu i grad
  općinsko, odnosno gradsko vijeće.'

Modelling choices.
* Situation: a supplement to the pay of a person in a city or municipal body. Conduct: which body sets its amount.
* **Čl. 62 st. 2 governs the local units.** The Constitutional Court of FBiH (U-25/17, 24 January 2023) puts the matter of supplements in
  cantonal, city and municipal bodies outside the federal law but for the principles of čl. 3, and rests this on čl. 60 st. 1 and 62 st. 2:
  the local units are free of the federal amounts because čl. 62 st. 2 gives the setting to the council. So the decisions that a federal
  number does not bind a canton (BIH-1280 to 1282) do not reach this provision, which names the body and no number.
* **Reading of st. 2.** 'dodatke na plaću' is read as every supplement in a city or municipality. Read with st. 1 as only those the federal
  law itself provides, it does not reach a position supplement, which that law does not give (`no_collision_if_federal_only`).
* **'zaposleni'.** An attorney is appointed by the council (čl. 23 st. 2) to a body of the municipality (čl. 1 st. 1) and paid by it; the
  federal law counts the attorney among those whose pay it governs (čl. 1).
* 'Visinu … utvrdit će … vijeće' is read as the amount itself. If the council may set a framework and leave the amount to the mayor, both are
  honoured (`no_collision_if_framework`).
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1541

inductive Holder where
  | attorney
  | deputy
  | otherEmployee
  deriving Repr, DecidableEq

inductive Supplement where
  /-- 'položajni dodatak' (čl. 45). -/
  | position
  /-- A supplement the federal law itself provides (its čl. 23). -/
  | federal
  | other
  deriving Repr, DecidableEq

/-- A supplement to the pay of a person in a body of a city or municipality of the canton. -/
structure Case where
  holder : Holder
  supplement : Supplement
  deriving Repr

/-- How its amount is set. -/
inductive Setting where
  | byMayor
  | byCouncil
  /-- The council sets a framework, the mayor the amount within it. -/
  | mayorWithinCouncilFramework
  deriving Repr, DecidableEq

/-- čl. 45 st. 4 (quoted above). Conditions encoded: the position supplement; a city or municipal attorney or deputy. Compliant: the mayor
sets it. -/
def mayorSets : Norm Case Setting :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19", article := "čl. 45 st. 4" }
    enacted := 20171202
    scope := fun c => c.supplement = .position ∧ (c.holder = .attorney ∨ c.holder = .deputy)
    deontic := .duty fun _ x => x = .byMayor ∨ x = .mayorWithinCouncilFramework }

/-- čl. 62 st. 2 (quoted above). Conditions encoded: a supplement in a city or municipality (the situation type). Compliant: the council sets
the amount. -/
def councilSets : Norm Case Setting :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 62 st. 2" }
    scope := fun _ => True
    deontic := .duty fun _ x => x = .byCouncil }

/-- Witness: the position supplement of the municipal attorney of Široki Brijeg. -/
def witness : Case := { holder := .attorney, supplement := .position }

theorem unsettled : ¬ Settled mayorSets councilSets ∧ ¬ Settled councilSets mayorSets :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Set by the mayor the supplement breaks čl. 62 st. 2, set by the council it breaks čl. 45 st. 4. -/
theorem conflict : GenuineConflict mayorSets councilSets := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl trivial, ?_⟩, unsettled⟩
  intro x ⟨hm, hc⟩
  have hc' : x = .byCouncil := hc
  subst hc'
  rcases hm with h | h <;> cases h

/-- Čl. 62 st. 2 read as covering only the supplements the federal law itself provides. -/
def councilSetsFederalOnly : Norm Case Setting :=
  { councilSets with scope := fun c => c.supplement = .federal }

/-- Control: on that reading the two never govern one supplement. -/
theorem no_collision_if_federal_only (c : Case) : ¬ Collide mayorSets councilSetsFederalOnly c := by
  intro ⟨hm, hc, _⟩
  have h1 : c.supplement = .position := hm.1.1
  have h2 : c.supplement = .federal := hc.1
  rw [h1] at h2
  cases h2

/-- Čl. 62 st. 2 read as letting the council set a framework for the amount. -/
def councilSetsFramework : Norm Case Setting :=
  { councilSets with deontic := .duty fun _ x => x = .byCouncil ∨ x = .mayorWithinCouncilFramework }

/-- Control: on that reading the mayor sets the amount within the council's framework and both are honoured. -/
theorem no_collision_if_framework (c : Case) : ¬ Collide mayorSets councilSetsFramework c := by
  intro ⟨_, _, h⟩
  exact h .mayorWithinCouncilFramework ⟨Or.inr rfl, Or.inr rfl⟩

end BihLaw.Findings.Bih1541
