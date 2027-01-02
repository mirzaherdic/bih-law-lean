import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2540: severance pay of a surplus civil servant: six or twelve net salaries with the reward (pay law čl. 47 st. 1, čl. 5 st. 3) vs without it (surplus decision čl. 2 st. 1, 2)

Formalized in MH-3885.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 47 st. 1: 'U slučaju razrješenja državnog službenika zbog prekobrojnosti, državni službenik ima pravo na otpremninu u iznosu od šest netoplaća, a državni službenik s
  radnim stažom od najmanje 15 godina na otpremninu u iznosu od 12 svojih netoplaća.'
* čl. 5 st. 3: 'Plaća u netoiznosu sastoji se od osnovne plaće, dodatka na plaću i nagrade.' Čl. 31 (annual leave): '… izuzimajući nagrade'.

Odluka o načinu i postupku ostvarivanja prava na naknadu za prekobrojnost … (66/09; "decision"), čl. 2: st. 1, 's radnim stažom do 15 godina … u iznosu od šest svojih neto
plata izuzimajući novčanu nagradu i naknadu za obavljanje poslova drugog radnog mjesta'; st. 2, 's radnim stažom od najmanje 15 godina … u iznosu od 12 svojih neto plata
izuzimajući' the same.

**The reward is part of the net salary** by PL čl. 5 st. 3; where the law wants it left out it says so (čl. 31). Control: `no_collision_if_regular_salary`. The allowance
for another post is no part of the net salary there.

**Which month's salary is multiplied** neither act says. The situation has the month the institution starts from, and both norms take the same one: what the decision takes out,
it takes out of whatever month that is. The collision needs a reward in that month. If the law left the month to the institution's choice, a month without a reward would
honour both (`no_collision_if_month_is_free`); a servant who got one with every salary would still be a case (`collide_in_every_month`).

**Who sets the amount.** Unlike severance on retirement, this one is not among the allowances whose amount Zakon o radu u institucijama BiH čl. 50 st. 4, 6 leaves to an act of the
Council of Ministers, unless 'slučaj stavljanja na raspolaganje' (tač. h) is taken to cover it; PL čl. 30 st. 2 gives the Council 'način i postupak' only. The other
reading leaves no collision (`no_collision_if_council_sets`).

**Exactly 15 years.** 'Do 15 godina' in st. 1, read with its end included, gives six salaries beside the twelve of st. 2. That is another question, not decided here: the witness has 20 years.
-/

namespace BihLaw.Findings.Bih2540

open BihLaw

/-- A person who leaves an institution of BiH. Net amounts in fening, of the month whose salary is multiplied. -/
structure Dismissal where
  civilServant : Bool
  /-- 'razrješenje zbog prekobrojnosti' -/
  surplus : Bool
  /-- completed years of 'radni staž' -/
  years : Nat
  /-- basic salary and supplements -/
  regular : Nat
  reward : Nat
  deriving Repr

/-- PL čl. 5 st. 3: the net salary. -/
def Dismissal.net (d : Dismissal) : Nat := d.regular + d.reward

/-- PL čl. 47 st. 1: the number of salaries. -/
def salaries (years : Nat) : Nat := if 15 ≤ years then 12 else 6

/-- PL čl. 47 st. 1 (quoted above). The conduct is the severance paid; the law's sum is taken as the least that is due. -/
def law : Norm Dismissal Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 47 st. 1" }
    enacted := 20080701
    scope := fun d => d.civilServant = true ∧ d.surplus = true
    deontic := .duty fun d paid => salaries d.years * d.net ≤ paid }

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o načinu i postupku ostvarivanja prava na naknadu za prekobrojnost u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 66/09", article }

/-- Decision čl. 2 st. 2 (quoted above): at least 15 years. -/
def decision : Norm Dismissal Nat :=
  { source := decisionSource "čl. 2 st. 2"
    enacted := 20090825
    scope := fun d => d.civilServant = true ∧ d.surplus = true ∧ 15 ≤ d.years
    deontic := .duty fun d paid => paid = 12 * (d.net - d.reward) }

/-- Decision čl. 2 st. 1 (quoted above): 'do 15 godina'. -/
def decisionShorter : Norm Dismissal Nat :=
  { source := decisionSource "čl. 2 st. 1"
    enacted := 20090825
    scope := fun d => d.civilServant = true ∧ d.surplus = true ∧ d.years ≤ 15
    deontic := .duty fun d paid => paid = 6 * (d.net - d.reward) }

/-- Every surplus civil servant with at least 15 years who had a reward in the month that counts is a case of the collision. -/
theorem collide_of_rule (d : Dismissal) (hc : d.civilServant = true) (hs : d.surplus = true) (hy : 15 ≤ d.years) (hr : 0 < d.reward) : Collide decision law d := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hs, hy⟩, Norm.applies_of_no_exceptions rfl ⟨hc, hs⟩, ?_⟩
  intro paid ⟨h1, h2⟩
  have h1' : paid = 12 * (d.regular + d.reward - d.reward) := h1
  have h2' : salaries d.years * (d.regular + d.reward) ≤ paid := h2
  have h3 : salaries d.years = 12 := if_pos hy
  rw [h3] at h2'
  omega

/-- The same below 15 years, against st. 1. -/
theorem collide_shorter (d : Dismissal) (hc : d.civilServant = true) (hs : d.surplus = true) (hy : d.years < 15) (hr : 0 < d.reward) :
    Collide decisionShorter law d := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hs, Nat.le_of_lt hy⟩, Norm.applies_of_no_exceptions rfl ⟨hc, hs⟩, ?_⟩
  intro paid ⟨h1, h2⟩
  have h1' : paid = 6 * (d.regular + d.reward - d.reward) := h1
  have h2' : salaries d.years * (d.regular + d.reward) ≤ paid := h2
  have h3 : salaries d.years = 6 := if_neg (Nat.not_le.2 hy)
  rw [h3] at h2'
  omega

/-- A civil servant with 20 years of service, dismissed as surplus; the salary that is multiplied is 2.500 KM and was paid with a reward of 500 KM. -/
def witness : Dismissal := { civilServant := true, surplus := true, years := 20, regular := 250000, reward := 50000 }

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law gives twelve net salaries of 3.000 KM, the reward included; the decision twelve of 2.500 KM. The decision stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness rfl rfl (by decide) (by decide), unsettled⟩

/-- The same conflict of the decision's st. 1, for a servant with eight years of service. -/
theorem conflict_shorter : GenuineConflict decisionShorter law :=
  ⟨{ witness with years := 8 }, collide_shorter _ rfl rfl (by decide) (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness rfl rfl (by decide) (by decide)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- Without a reward in the month that counts the sums are the same. -/
theorem no_collision_without_reward (d : Dismissal) (h : d.reward = 0) : ¬ Collide decision law d := by
  intro hc
  apply hc.2.2 (12 * (d.net - d.reward))
  refine ⟨rfl, ?_⟩
  show salaries d.years * d.net ≤ 12 * (d.net - d.reward)
  have h3 : salaries d.years = 12 := if_pos hc.1.1.2.2
  rw [h3, h]
  exact Nat.le_refl _

/-- Reading not taken: 'netoplaća' in čl. 47 is the regular salary, without the reward. -/
def lawRegular : Norm Dismissal Nat := { law with deontic := .duty fun d paid => salaries d.years * d.regular ≤ paid }

theorem no_collision_if_regular_salary (d : Dismissal) : ¬ Collide decision lawRegular d := by
  intro hc
  apply hc.2.2 (12 * (d.net - d.reward))
  refine ⟨rfl, ?_⟩
  show salaries d.years * d.regular ≤ 12 * (d.regular + d.reward - d.reward)
  have h3 : salaries d.years = 12 := if_pos hc.1.1.2.2
  rw [h3]
  omega

/-- Reading not taken: the labour law čl. 50 st. 6 lets the Council of Ministers set another amount than the pay law. -/
def lawCouncilSets : Norm Dismissal Nat :=
  { law with exceptions := [{ source := { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
                                          gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 50 st. 4 tač. h, st. 6" },
                              holds := fun _ => True }] }

theorem no_collision_if_council_sets (d : Dismissal) : ¬ Collide decision lawCouncilSets d :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩

/-! ### The month left to the institution -/

/-- The months from which a surplus civil servant with at least 15 years could be paid: regular salary and reward of each. -/
abbrev Months := List (Nat × Nat)

/-- PL čl. 47 st. 1 with the month free: twelve net salaries of some month. -/
def lawAnyMonth : Norm Months Nat :=
  { source := law.source, enacted := law.enacted, scope := fun _ => True
    deontic := .duty fun ms paid => ∃ m ∈ ms, 12 * (m.1 + m.2) ≤ paid }

/-- Decision čl. 2 st. 2 with the month free. -/
def decisionAnyMonth : Norm Months Nat :=
  { source := decision.source, enacted := decision.enacted, scope := fun _ => True
    deontic := .duty fun ms paid => ∃ m ∈ ms, paid = 12 * (m.1 + m.2 - m.2) }

theorem no_collision_if_month_is_free (ms : Months) (m : Nat × Nat) (hm : m ∈ ms) (h : m.2 = 0) : ¬ Collide decisionAnyMonth lawAnyMonth ms := by
  intro hc
  exact hc.2.2 (12 * (m.1 + m.2 - m.2)) ⟨⟨m, hm, rfl⟩, m, hm, by omega⟩

/-- With the same regular salary and a reward in every month, no choice of the month helps. -/
theorem collide_in_every_month : Collide decisionAnyMonth lawAnyMonth [(250000, 50000), (250000, 30000)] := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro paid ⟨⟨m, hm, h1⟩, k, hk, h2⟩
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hm hk
  rcases hm with rfl | rfl <;> rcases hk with rfl | rfl <;> simp at h1 h2 <;> omega

end BihLaw.Findings.Bih2540
