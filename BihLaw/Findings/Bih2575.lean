import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2575: sick pay up to 30 days: the net salary without the reward (sick pay decision 6/26 čl. 2 st. 1) vs the basic net salary (pay law čl. 34 st. 1)

Formalized in MH-1903.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 34 st. 1: 'Zaposleni … ima pravo na naknadu za vrijeme privremene spriječenosti za rad (bolovanje) do 30 dana u visini osnovne netoplaće isplaćene za
  prethodni mjesec.'
* čl. 5 st. 3: 'Plaća u netoiznosu sastoji se od osnovne plaće, dodatka na plaću i nagrade.' Čl. 6: the basic salary is the base times the coefficient. Čl. 26 st. 1 a):
  the supplement for years of service is 0,50 % of the basic salary for each year begun.

Odluka o načinu i postupku ostvarivanja prava na naknadu za vrijeme privremene spriječenosti za rad … (6/26, applied from 1 October 2025), čl. 2 st. 1: 'Zaposleni ima
pravo na naknadu … do 30 dana, u visini neto plaće isplaćene za prethodni mjesec, izuzimajući novčanu nagradu (stimulaciju).'

**Two sums.** By čl. 5 st. 3 the net salary without the reward is the basic salary and the supplements. The law uses that sum elsewhere, in other words ('u visini
svoje netoplaće iz prethodnog mjeseca, izuzimajući nagrade', čl. 31), so 'osnovna netoplaća' in čl. 34 is not a loose name for it.

**The law's sum is fixed, not a minimum.** 'U visini' names the amount; the law writes 'ne može biti manja od' (čl. 7 st. 1) where it sets a floor. An inference; read as a
minimum the law leaves no collision (`no_collision_if_minimum`). Zakon o radu u institucijama BiH ("ZoR") čl. 7 forbids decisions that give less than 'ovim zakonom', so it
lets them give more than the ZoR only, and the pay law has no such rule.

**Who sets the amount.** ZoR čl. 50 st. 2 and 6 say that the amount of such allowances is set by an act of the Council of Ministers, among others. That is read as covering
what the pay law leaves open: PL čl. 30 st. 2 gives the Council 'način i postupak' only. An inference; the other reading leaves no collision (`no_collision_if_council_sets`).

**The collective agreement 14/25** čl. 27 st. 1, on which the decision also rests, gives the basic net salary, as the law does. It does not support the decision's sum.
-/

namespace BihLaw.Findings.Bih2575

open BihLaw

/-- A day of sick leave, after 1 October 2025, of an employee of an institution of BiH who is not a judge, prosecutor or other person of PL čl. 1, a police officer (their
law has a rule of its own, čl. 89) or a professional soldier. Amounts are those paid for the month before, net, in fening. -/
structure SickDay where
  /-- which day of the sick leave it is -/
  day : Nat
  basic : Nat
  supplements : Nat
  reward : Nat
  deriving Repr

/-- PL čl. 5 st. 3: the net salary. -/
def SickDay.net (s : SickDay) : Nat := s.basic + s.supplements + s.reward

def lawAct : String := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"

/-- PL čl. 34 st. 1 (quoted above). The conduct is the monthly amount from which the allowance for the day is calculated. Condition: the sick leave is within 30 days. -/
def law : Norm SickDay Nat :=
  { source := { jurisdiction := .state, rank := .law, act := lawAct,
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 34 st. 1" }
    enacted := 20080701
    scope := fun s => s.day ≤ 30
    deontic := .duty fun s paid => paid = s.basic }

/-- Sick pay decision čl. 2 st. 1 (quoted above), on the same condition. -/
def decision : Norm SickDay Nat :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Odluka o načinu i postupku ostvarivanja prava na naknadu za vrijeme privremene spriječenosti za rad u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 6/26", article := "čl. 2 st. 1" }
    enacted := 20251030
    scope := fun s => s.day ≤ 30
    deontic := .duty fun s paid => paid = s.net - s.reward }

/-- Every day up to the thirtieth of an employee who was paid a supplement is a case of the collision. -/
theorem collide_of_rule (s : SickDay) (hd : s.day ≤ 30) (hp : 0 < s.supplements) : Collide decision law s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hd, ?_⟩
  intro paid ⟨h1, h2⟩
  have h1' : paid = s.basic + s.supplements + s.reward - s.reward := h1
  have h2' : paid = s.basic := h2
  omega

/-- The tenth day of sick leave of an employee with 20 years of service: a basic net salary of 1.500 KM, 150 KM for the years of service, no reward. -/
def witness : SickDay := { day := 10, basic := 150000, supplements := 15000, reward := 0 }

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law takes 1.500 KM, the decision 1.650 KM. The decision stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness (by decide) (by decide)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- Without a supplement the two sums are the same, whatever the reward. -/
theorem no_collision_without_supplement (s : SickDay) (h : s.supplements = 0) : ¬ Collide decision law s := by
  intro hc
  apply hc.2.2 s.basic
  refine ⟨?_, rfl⟩
  show s.basic = s.basic + s.supplements + s.reward - s.reward
  omega

/-- The reading not taken: the law's sum is the least that is due. -/
def lawMinimum : Norm SickDay Nat := { law with deontic := .duty fun s paid => s.basic ≤ paid }

theorem no_collision_if_minimum (s : SickDay) : ¬ Collide decision lawMinimum s := by
  intro hc
  apply hc.2.2 (s.net - s.reward)
  refine ⟨rfl, ?_⟩
  show s.basic ≤ s.basic + s.supplements + s.reward - s.reward
  omega

/-- The reading not taken: ZoR čl. 50 st. 2, 6 lets the Council of Ministers set another amount than the pay law. -/
def lawCouncilSets : Norm SickDay Nat :=
  { law with exceptions := [{ source := { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
                                          gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 50 st. 2, 6" },
                              holds := fun _ => True }] }

theorem no_collision_if_council_sets (s : SickDay) : ¬ Collide decision lawCouncilSets s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩

end BihLaw.Findings.Bih2575
