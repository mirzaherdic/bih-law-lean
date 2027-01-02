import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2539: severance pay on retirement: six net salaries with the reward (pay law čl. 46, čl. 5 st. 3) vs without it (retirement decision čl. 2)

Formalized in MH-3885.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 46: 'Zaposleni … ima pravo na otpremninu prilikom odlaska u penziju u visini svojih šest ostvarenih netoplaća, isplaćenih u prethodnih šest mjeseci ili šest
  prosječnih mjesečnih netoplaća iz prethodne godine u Bosni i Hercegovini, ako je to za njega povoljnije.'
* čl. 5 st. 3: 'Plaća u netoiznosu sastoji se od osnovne plaće, dodatka na plaću i nagrade.'
* čl. 31 (annual leave): 'u visini svoje netoplaće iz prethodnog mjeseca, izuzimajući nagrade'.

Odluka o načinu i postupku ostvarivanja prava na otpremninu prilikom odlaska u penziju … (58/09; "decision"), čl. 2: '… u visini svojih šest ostvarenih neto plaća,
izuzimajući novčanu nagradu i naknadu za obavljanje poslova drugog radnog mjesta, isplaćenih u prethodnih šest mjeseci ili šest prosječnih …, ako je to za njega povoljnije.'

**The reward is part of the net salary** by čl. 5 st. 3, and it is paid with the monthly salary (reward decision 31/10 čl. 7). Where the law wants it left out it says so
(čl. 31). The reading that 'ostvarene netoplaće' means the regular salary is the control `no_collision_if_regular_salary`.

**The allowance for another post** (PL čl. 38), which the decision leaves out too, is an allowance and no part of the net salary in čl. 5 st. 3: no amount here contains it.

**Who sets the amount.** Zakon o radu u institucijama BiH ("ZoR") čl. 50 st. 4 tač. g and st. 6 say that the amount of this severance is set by an act of the Council of
Ministers, among others. That is read as covering what the pay law leaves open: PL čl. 46 sets the amount, and čl. 30 st. 2 gives the Council 'način i postupak' only. An
inference, as in BIH-2575; the other reading leaves no collision (`no_collision_if_council_sets`).
-/

namespace BihLaw.Findings.Bih2539

open BihLaw

/-- An employee of an institution of BiH who retires. Net amounts in fening. -/
structure Retirement where
  /-- pay under the PL (čl. 1: not judges, prosecutors and the staff whose pay a special law regulates) -/
  underPayLaw : Bool
  /-- basic salary and supplements paid in the previous six months, in all -/
  regular : Nat
  /-- rewards paid with these six salaries, in all -/
  rewards : Nat
  /-- six average monthly net salaries in BiH of the previous year -/
  sixAverage : Nat
  deriving Repr

/-- PL čl. 5 st. 3: the six net salaries paid. -/
def Retirement.net (r : Retirement) : Nat := r.regular + r.rewards

/-- PL čl. 46 (quoted above). The conduct is the severance paid. The more favourable of the two sums, taken as the least that is due: a fixed sum would collide all the more. -/
def law : Norm Retirement Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 46" }
    enacted := 20080701
    scope := fun r => r.underPayLaw = true
    deontic := .duty fun r paid => max r.net r.sixAverage ≤ paid }

/-- Decision čl. 2 (quoted above): the same comparison, without the rewards. It carries out PL čl. 46 (čl. 1), so it has the same persons. -/
def decision : Norm Retirement Nat :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Odluka o načinu i postupku ostvarivanja prava na otpremninu prilikom odlaska u penziju u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 58/09", article := "čl. 2" }
    enacted := 20090728
    scope := fun r => r.underPayLaw = true
    deontic := .duty fun r paid => paid = max (r.net - r.rewards) r.sixAverage }

/-- Everyone who was paid a reward in the six months and whose own six salaries with it are above six average ones is a case of the collision. -/
theorem collide_of_rule (r : Retirement) (hp : r.underPayLaw = true) (hr : 0 < r.rewards) (ha : r.sixAverage < r.net) : Collide decision law r := by
  refine ⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl hp, ?_⟩
  intro paid ⟨h1, h2⟩
  have h1' : paid = max (r.regular + r.rewards - r.rewards) r.sixAverage := h1
  have h2' : max (r.regular + r.rewards) r.sixAverage ≤ paid := h2
  have ha' : r.sixAverage < r.regular + r.rewards := ha
  omega

/-- An employee with a regular net salary of 2.500 KM was paid a reward of 1.500 KM in one of the last six months; six average salaries are taken as 9.000 KM. -/
def witness : Retirement := { underPayLaw := true, regular := 1500000, rewards := 150000, sixAverage := 900000 }

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law gives the six net salaries paid, 16.500 KM with the reward; the decision 15.000 KM. The decision stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness rfl (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness rfl (by decide) (by decide)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- Without a reward in the six months the sums are the same. -/
theorem no_collision_without_reward (r : Retirement) (h : r.rewards = 0) : ¬ Collide decision law r := by
  intro hc
  apply hc.2.2 (max (r.net - r.rewards) r.sixAverage)
  refine ⟨rfl, ?_⟩
  show max r.net r.sixAverage ≤ max (r.net - r.rewards) r.sixAverage
  rw [h]
  exact Nat.le_refl _

/-- Where six average salaries are at least the employee's own with the reward, both acts give them. -/
theorem no_collision_below_average (r : Retirement) (h : r.net ≤ r.sixAverage) : ¬ Collide decision law r := by
  intro hc
  apply hc.2.2 (max (r.net - r.rewards) r.sixAverage)
  refine ⟨rfl, ?_⟩
  show max r.net r.sixAverage ≤ max (r.net - r.rewards) r.sixAverage
  omega

/-- Reading not taken: 'ostvarene netoplaće' are the regular salaries, without the reward. -/
def lawRegular : Norm Retirement Nat := { law with deontic := .duty fun r paid => max r.regular r.sixAverage ≤ paid }

theorem no_collision_if_regular_salary (r : Retirement) : ¬ Collide decision lawRegular r := by
  intro hc
  apply hc.2.2 (max (r.net - r.rewards) r.sixAverage)
  refine ⟨rfl, ?_⟩
  show max r.regular r.sixAverage ≤ max (r.regular + r.rewards - r.rewards) r.sixAverage
  omega

/-- Reading not taken: ZoR čl. 50 st. 6 lets the Council of Ministers set another amount than the pay law. -/
def lawCouncilSets : Norm Retirement Nat :=
  { law with exceptions := [{ source := { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
                                          gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 50 st. 4 tač. g, st. 6" },
                              holds := fun _ => True }] }

theorem no_collision_if_council_sets (r : Retirement) : ¬ Collide decision lawCouncilSets r :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩

end BihLaw.Findings.Bih2539
