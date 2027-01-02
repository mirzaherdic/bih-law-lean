import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2576: sick pay over 30 days: 80 % of the net salary without the reward (sick pay decision 6/26 čl. 2 st. 2, 3) vs the rules of the place of contributions (pay law čl. 34 st. 2)

Formalized in MH-1903.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 34 st. 2: 'Za obračun naknade bolovanja za više od 30 dana primjenjuju se propisi kojima se uređuje ova oblast prema mjestu uplate doprinosa zaposlenog.'
* čl. 5 st. 3: 'Plaća u netoiznosu sastoji se od osnovne plaće, dodatka na plaću i nagrade.'

For contributions paid in the Federation those rules are the Zakon o zdravstvenom osiguranju (FBiH, "ZZO"):
* čl. 46 st. 1: 'Naknada plaće utvrđuje se od osnovice za naknadu koju čini plaća isplaćena osiguraniku za mjesec koji prethodi mjesecu u kojem nastupi slučaj …'
* čl. 47 st. 1: 'u visini od najmanje 80% osnovice za naknadu s tim da ne može biti niža od iznosa minimalne plaće važeće za mjesec za koji se utvrđuje naknada'; st. 2:
  100 % for injuries at work and occupational diseases, illness from pregnancy and childbirth, and donation of tissue and organs.

Odluka o načinu i postupku ostvarivanja prava na naknadu za vrijeme privremene spriječenosti za rad … (6/26), čl. 2:
* st. 2: 'preko 30 dana, zaposleni ima pravo na naknadu u visini 80% neto plaće isplaćene za prethodni mjesec, izuzimajući novčanu nagradu (stimulaciju)'
* st. 3: 'Izuzetno, … u slučaju da je propisima koji uređuju ovu oblast prema mjestu uplate doprinosa zaposlenog pravo na naknadu … utvrđeno u većem broju dana ili u većem
  procentu od procenta definisanog odredbama stava (2) ovog člana, zaposleni ima pravo na naknadu u procentu odnosno broju dana definisanom propisom …'

**The base.** The ZZO takes the salary paid and leaves nothing out; the reward is a part of the net salary (PL čl. 5 st. 3). The rulebook of Kanton Sarajevo (25/20, čl. 4 st. 1) takes off
only the contributions.

**St. 3 of the decision** opens for a higher percentage or more days. In an ordinary illness the ZZO's percentage is the same, and only the base is wider, so st. 3 does not help. If it
were read as opening wherever the entity's rules give a higher sum, nothing collides (`no_collision_if_exception_by_sum`). An inference from its words.

**'U visini 80%'** is read as the sum due, as in čl. 34 st. 1 of the law; read as a minimum it leaves no collision (`no_collision_if_minimum`).

Insurance in Republika Srpska and Brčko is not modelled: there the base and the percentage differ, and the RS law (Zakon o obaveznom zdravstvenom osiguranju čl. 83 st. 5) lets a
general act give more.
-/

namespace BihLaw.Findings.Bih2576

open BihLaw

/-- The grounds of sick leave that ZZO čl. 47 tells apart. -/
inductive Ground where
  /-- st. 1 -/
  | ordinary
  /-- st. 2 -/
  | full
  deriving Repr, DecidableEq

/-- A day of sick leave, after 1 October 2025, of an employee of an institution of BiH whose contributions are paid in the Federation, who has the right to sick pay (ZZO čl. 42, 45)
and is not a person of PL čl. 1, a police officer (their law has a rule of its own, čl. 89) or a professional soldier. The leave has lasted less than three months (ZZO čl. 46 st. 3), and the
month before the leave is also the month before the one for which the pay is calculated. Amounts are net, in fening. -/
structure SickDay where
  /-- which day of the sick leave it is -/
  day : Nat
  ground : Ground
  /-- basic salary and supplements paid for the month before -/
  regular : Nat
  /-- reward paid for the month before -/
  reward : Nat
  /-- minimum pay for the month (ZZO čl. 47 st. 1) -/
  minimumPay : Nat
  deriving Repr

/-- The percentage of ZZO čl. 47. -/
def Ground.percent : Ground → Nat
  | .ordinary => 80
  | .full => 100

/-- PL čl. 34 st. 2 with ZZO čl. 46 st. 1 and 47 (quoted above). The conduct is the monthly amount from which the pay for the day is calculated. Condition: over 30 days. -/
def law : Norm SickDay Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 34 st. 2" }
    enacted := 20080701
    scope := fun s => 30 < s.day
    deontic := .duty fun s paid => s.ground.percent * (s.regular + s.reward) ≤ 100 * paid ∧ s.minimumPay ≤ paid }

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o načinu i postupku ostvarivanja prava na naknadu za vrijeme privremene spriječenosti za rad u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 6/26", article := article }

/-- Sick pay decision čl. 2 st. 2 (quoted above): 80 % of the net salary without the reward. Condition: over 30 days. Exception: st. 3, where the percentage of the place of
contributions is higher. The ZZO pays as long as the illness lasts (čl. 43) and the decision sets no number of days, so the other case of st. 3 does not arise. -/
def decision : Norm SickDay Nat :=
  { source := decisionSource "čl. 2 st. 2"
    enacted := 20251030
    scope := fun s => 30 < s.day
    exceptions := [{ source := decisionSource "čl. 2 st. 3", holds := fun s => 80 < s.ground.percent }]
    deontic := .duty fun s paid => 100 * paid = 80 * s.regular }

/-- Every day over the thirtieth in an ordinary illness, where a reward was paid for the month before, is a case of the collision, whatever the minimum pay. -/
theorem collide_of_rule (s : SickDay) (hd : 30 < s.day) (hg : s.ground = .ordinary) (hr : 0 < s.reward) : Collide decision law s := by
  refine ⟨⟨hd, ?_⟩, Norm.applies_of_no_exceptions rfl hd, ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    show ¬ 80 < s.ground.percent
    rw [hg]
    decide
  · intro paid ⟨h1, h2, _⟩
    have h1' : 100 * paid = 80 * s.regular := h1
    have h2' : s.ground.percent * (s.regular + s.reward) ≤ 100 * paid := h2
    rw [hg] at h2'
    have h3 : 80 * (s.regular + s.reward) ≤ 100 * paid := h2'
    omega

/-- An ordinary illness from 1 March to the end of April 2026; the day is 31 March, the thirty-first. For February the employee was paid 1.200 KM of basic salary and supplements and a reward
of 300 KM. The minimum pay is an example; the result does not depend on it. -/
def witness : SickDay := { day := 31, ground := .ordinary, regular := 120000, reward := 30000, minimumPay := 100000 }

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law, through the Federation's rules, asks for at least 80 % of 1.500 KM, 1.200 KM; the decision gives 80 % of 1.200 KM, 960 KM, and its exception is not met. The decision stands
below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness (by decide) rfl (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness (by decide) rfl (by decide)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- Without a reward, and where 80 % is a whole sum not under the minimum pay, the decision's sum meets the law. -/
theorem no_collision_without_reward (s : SickDay) (k : Nat) (hg : s.ground = .ordinary) (hr : s.reward = 0) (hk : s.regular = 5 * k)
    (hm : s.minimumPay ≤ 4 * k) : ¬ Collide decision law s := by
  intro hc
  apply hc.2.2 (4 * k)
  refine ⟨?_, ?_, hm⟩
  · show 100 * (4 * k) = 80 * s.regular
    omega
  · show s.ground.percent * (s.regular + s.reward) ≤ 100 * (4 * k)
    rw [hg]
    show 80 * (s.regular + s.reward) ≤ 100 * (4 * k)
    omega

/-- On the grounds of ZZO čl. 47 st. 2 the decision's st. 3 takes the case out of its st. 2. -/
theorem no_collision_in_exception (s : SickDay) (hg : s.ground = .full) : ¬ Collide decision law s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, by show 80 < s.ground.percent; rw [hg]; decide⟩

/-- The reading not taken: st. 3 opens wherever the rules of the place of contributions give a higher sum. -/
def decisionBySum : Norm SickDay Nat :=
  { decision with exceptions := [{ source := decisionSource "čl. 2 st. 3",
                                   holds := fun s => 80 * s.regular < s.ground.percent * (s.regular + s.reward) }] }

theorem no_collision_if_exception_by_sum : ¬ Collide decisionBySum law witness :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, by show 80 * 120000 < 80 * (120000 + 30000); decide⟩

/-- The reading not taken: the decision's 80 % is the least that is due. -/
def decisionMinimum : Norm SickDay Nat := { decision with deontic := .duty fun s paid => 80 * s.regular ≤ 100 * paid }

theorem no_collision_if_minimum : ¬ Collide decisionMinimum law witness :=
  fun hc => hc.2.2 120000 ⟨by show 80 * 120000 ≤ 100 * 120000; decide, by show 80 * (120000 + 30000) ≤ 100 * 120000; decide, by decide⟩

end BihLaw.Findings.Bih2576
