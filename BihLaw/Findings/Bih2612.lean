import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2612: severance pay on retirement: six net salaries with the reward (pay law čl. 46, čl. 5 st. 3) vs without it (collective agreement 14/25 čl. 33 st. 2)

Formalized in MH-1913.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 46: 'Zaposleni … ima pravo na otpremninu prilikom odlaska u penziju u visini svojih šest ostvarenih netoplaća, isplaćenih u prethodnih šest mjeseci ili šest
  prosječnih mjesečnih netoplaća iz prethodne godine u Bosni i Hercegovini, ako je to za njega povoljnije.'
* čl. 5 st. 3: 'Plaća u netoiznosu sastoji se od osnovne plaće, dodatka na plaću i nagrade.'

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"), čl. 33:
* st. 1 repeats PL čl. 46.
* st. 2: 'Neto plaća iz stava (1) ovog člana ne obuhvaća novčanu nagradu i naknadu za obavljanje poslova drugog radnog mjesta.'

**The reward is part of the net salary** by PL čl. 5 st. 3; where the law wants it left out it says so (čl. 31, 'izuzimajući nagrade'). The same reading as in BIH-2539, the same rule in the
Council of Ministers' decision 58/09. The other reading, that 'ostvarene netoplaće' are the regular salaries, leaves no collision (`no_collision_if_regular_salary`).

**The allowance for another post** is no part of the net salary in čl. 5 st. 3: no amount here contains it.

**KU čl. 5 st. 1** ('primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima') is not written as giving way to the PL. This is open (MH-2754, BIH-2615): the PL is
a special law on these very allowances; against that, KU čl. 27, 28 and 33 regulate what the PL regulates too, and čl. 30 sends to it only the other allowances. Read as giving way, the clause
settles the pair for the law (`settled_if_yields`).

**A floor?** The heading of KU čl. 5 speaks of the principle 'in favorem laboratoris', and st. 2 forbids an employer's general act to give less than the law and the agreement. That binds such an
act and does not say that the agreement's own sums are minimums: they are fixed ones, paid from the budget by decision of the head. An inference; read as the least that is due they leave no
collision (`no_collision_if_minimum`).

**Rank.** By the Zakon o radu u institucijama BiH čl. 91 st. 1 an agreement regulates rights 'u skladu sa zakonom i drugim propisima': it stands below the law.
-/

namespace BihLaw.Findings.Bih2612

open BihLaw

/-- A civil servant, police officer or employee (KU čl. 1, 4) who retires after 26 February 2025 (KU čl. 57) from an institution of BiH whose pay the PL regulates (čl. 1). Net amounts in fening. -/
structure Retirement where
  /-- the employer is an institution bound by the agreement (KU čl. 3) -/
  bound : Bool
  /-- basic salary and supplements paid in the previous six months, in all -/
  regular : Nat
  /-- rewards paid with these six salaries, in all -/
  rewards : Nat
  /-- six average monthly net salaries in BiH of the previous year -/
  sixAverage : Nat
  deriving Repr

/-- PL čl. 5 st. 3: the six net salaries paid. -/
def Retirement.net (r : Retirement) : Nat := r.regular + r.rewards

def lawAct : String := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
    article := "čl. 46" }

def agreementSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article := article }

/-- PL čl. 46 (quoted above). The conduct is the severance paid. The more favourable of the two sums, taken as the least that is due: a fixed sum would collide all the more.
Its persons and its event are the situation type. -/
def law : Norm Retirement Nat :=
  { source := lawSource
    enacted := 20080701
    scope := fun _ => True
    deontic := .duty fun r paid => max r.net r.sixAverage ≤ paid }

/-- KU čl. 33 st. 1, 2 (quoted above): the same comparison, without the rewards. Condition: an institution the agreement binds. -/
def agreement : Norm Retirement Nat :=
  { source := agreementSource "čl. 33 st. 1, 2"
    enacted := 20250226
    scope := fun r => r.bound = true
    deontic := .duty fun r paid => paid = max (r.net - r.rewards) r.sixAverage }

/-- Everyone who was paid a reward in the six months and whose own six salaries with it are above six average ones is a case of the collision. -/
theorem collide_of_rule (r : Retirement) (hb : r.bound = true) (hr : 0 < r.rewards) (ha : r.sixAverage < r.net) : Collide agreement law r := by
  refine ⟨Norm.applies_of_no_exceptions rfl hb, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro paid ⟨h1, h2⟩
  have h1' : paid = max (r.regular + r.rewards - r.rewards) r.sixAverage := h1
  have h2' : max (r.regular + r.rewards) r.sixAverage ≤ paid := h2
  have ha' : r.sixAverage < r.regular + r.rewards := ha
  omega

/-- An employee with a regular net salary of 2.500 KM was paid a reward of 1.500 KM in one of the last six months; six average salaries are taken as 9.000 KM. -/
def witness : Retirement := { bound := true, regular := 1500000, rewards := 150000, sixAverage := 900000 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law gives the six net salaries paid, 16.500 KM with the reward; the agreement 15.000 KM. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_rule witness rfl (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness := by
  have hc := collide_of_rule witness rfl (by decide) (by decide)
  exact (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- Without a reward in the six months the sums are the same. -/
theorem no_collision_without_reward (r : Retirement) (h : r.rewards = 0) : ¬ Collide agreement law r := by
  intro hc
  apply hc.2.2 (max (r.net - r.rewards) r.sixAverage)
  refine ⟨rfl, ?_⟩
  show max r.net r.sixAverage ≤ max (r.net - r.rewards) r.sixAverage
  rw [h]
  exact Nat.le_refl _

/-- Where six average salaries are at least the employee's own with the reward, both acts give them. -/
theorem no_collision_below_average (r : Retirement) (h : r.net ≤ r.sixAverage) : ¬ Collide agreement law r := by
  intro hc
  apply hc.2.2 (max (r.net - r.rewards) r.sixAverage)
  refine ⟨rfl, ?_⟩
  show max r.net r.sixAverage ≤ max (r.net - r.rewards) r.sixAverage
  omega

/-! ## Controls: the readings not taken -/

/-- 'Ostvarene netoplaće' are the regular salaries, without the reward. -/
def lawRegular : Norm Retirement Nat := { law with deontic := .duty fun r paid => max r.regular r.sixAverage ≤ paid }

theorem no_collision_if_regular_salary (r : Retirement) : ¬ Collide agreement lawRegular r := by
  intro hc
  apply hc.2.2 (max (r.net - r.rewards) r.sixAverage)
  refine ⟨rfl, ?_⟩
  show max r.regular r.sixAverage ≤ max (r.regular + r.rewards - r.rewards) r.sixAverage
  omega

/-- The agreement's sum is the least that is due. -/
def agreementMinimum : Norm Retirement Nat := { agreement with deontic := .duty fun r paid => max (r.net - r.rewards) r.sixAverage ≤ paid }

theorem no_collision_if_minimum (r : Retirement) : ¬ Collide agreementMinimum law r := by
  intro hc
  apply hc.2.2 (max r.net r.sixAverage)
  refine ⟨?_, Nat.le_refl _⟩
  show max (r.net - r.rewards) r.sixAverage ≤ max r.net r.sixAverage
  omega

/-- KU čl. 5 st. 1 read as giving way wherever the pay law has a rule. -/
def agreementYields : Norm Retirement Nat := { agreement with yields := fun src => src.act = lawAct }

theorem settled_if_yields : Settled law agreementYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | posterior => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact Rank.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2612
