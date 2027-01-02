import BihLaw.Defeasible

/-!
# BIH-2540, cross-check (MH-3980): severance of a surplus civil servant, with or without the reward

State pay law čl. 47 st. 1 read with čl. 5 st. 3, against čl. 2 st. 1 and 2 of the Council of Ministers'
decision 66/09. Written without opening the first formalization.
-/

namespace BihLaw.Findings.Bih2540CrossCheck

open BihLaw

/-- One month's pay, net, in fening. `otherPost` is the allowance of čl. 38, a 'naknada' and no part of the
salary of čl. 5 st. 3. -/
structure MonthPay where
  basic : Nat
  supplement : Nat
  reward : Nat
  otherPost : Nat

/-- A civil servant whose service ends. Neither act says which month's salary is multiplied, so both norms get
the same one, `month`: what differs is only what counts as net salary in it. -/
structure Dismissal where
  /-- 'državni službenik' of an institution of BiH; employees and police officers are not meant -/
  civilServant : Bool
  /-- 'U slučaju razrješenja … zbog prekobrojnosti' (also after the steps of Zakon o državnoj službi čl. 33) -/
  dismissedAsSurplus : Bool
  /-- completed years of service ('radni staž') -/
  years : Nat
  month : MonthPay

/-- Čl. 5 st. 3: 'Plaća u netoiznosu sastoji se od osnovne plaće, dodatka na plaću i nagrade.' -/
def netLaw (m : MonthPay) : Nat := m.basic + m.supplement + m.reward

/-- 'neto plata izuzimajući novčanu nagradu i naknadu za obavljanje poslova drugog radnog mjesta' -/
def netDecision (m : MonthPay) : Nat := m.basic + m.supplement

/-- Six salaries, twelve with at least 15 years of service: the same number in both acts. The decision's st. 1
says 'do 15 godina' and st. 2 'od najmanje 15': at exactly 15 years st. 2 is taken, as in the law. -/
def count (d : Dismissal) : Nat := if 15 ≤ d.years then 12 else 6

def lawSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26"
    article := "čl. 47 st. 1; čl. 5 st. 3" }

def decisionSource : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o načinu i postupku ostvarivanja prava na naknadu za prekobrojnost u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 66/09"
    article := "čl. 2 st. 1, 2" }

def Surplus (d : Dismissal) : Prop := d.civilServant = true ∧ d.dismissedAsSurplus = true

/-- Čl. 47 st. 1: 'U slučaju razrješenja državnog službenika zbog prekobrojnosti, državni službenik ima pravo na
otpremninu u iznosu od šest netoplaća, a državni službenik s radnim stažom od najmanje 15 godina na otpremninu u
iznosu od 12 svojih netoplaća.' -/
def law : Norm Dismissal Nat :=
  { source := lawSource, scope := Surplus
    deontic := .duty fun d paid => paid = count d * netLaw d.month }

/-- Decision čl. 2 st. 1 and 2: 'državni službenik s radnim stažom do 15 godina ima pravo na otpremninu u iznosu
od šest svojih neto plata izuzimajući novčanu nagradu i naknadu za obavljanje poslova drugog radnog mjesta';
'… od najmanje 15 godina … od 12 svojih neto plata izuzimajući …'. -/
def decision : Norm Dismissal Nat :=
  { source := decisionSource, scope := Surplus
    deontic := .duty fun d paid => paid = count d * netDecision d.month }

theorem unsettled : ¬ Settled law decision ∧ ¬ Settled decision law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The whole class: every surplus civil servant with a reward in the month that is multiplied, whatever the
length of service. -/
theorem collide_of {d : Dismissal} (h : Surplus d) (hr : 0 < d.month.reward) : Collide law decision d := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨h1, h2⟩
  simp only [count, netLaw, netDecision] at h1 h2
  split at h1 <;> simp_all <;> omega

/-- Ten years of service; 2.000 KM basic salary, 100 KM supplement and 300 KM reward in the month. -/
def witness : Dismissal :=
  { civilServant := true, dismissedAsSurplus := true, years := 10
    month := { basic := 200000, supplement := 10000, reward := 30000, otherPost := 0 } }

/-- **Conflict.** A civil servant dismissed as surplus falls under čl. 47 st. 1 and under čl. 2 of the decision.
The law gives six salaries of 2.400 KM (14.400 KM), the decision six of 2.100 KM (12.600 KM). -/
theorem conflict : GenuineConflict law decision :=
  ⟨witness, collide_of ⟨rfl, rfl⟩ (by decide), unsettled⟩

/-- The same with 20 years of service (twelve salaries; decision čl. 2 st. 2). -/
theorem conflict_with_fifteen_years : GenuineConflictAt law decision { witness with years := 20 } :=
  ⟨collide_of ⟨rfl, rfl⟩ (by decide), unsettled⟩

/-! ## Controls -/

/-- Without a reward in the month that is multiplied the sums are equal. -/
theorem no_collision_without_reward {d : Dismissal} (h : d.month.reward = 0) : ¬ Collide law decision d :=
  fun hc => hc.2.2 (count d * netLaw d.month) ⟨rfl, by simp [netLaw, netDecision, h]⟩

/-- The other reading of 'netoplaća' in čl. 47 (the salary without the reward): nothing collides. -/
theorem no_collision_if_reward_left_out (d : Dismissal) :
    ¬ Collide { law with deontic := .duty fun d paid => paid = count d * netDecision d.month } decision d :=
  fun hc => hc.2.2 (count d * netDecision d.month) ⟨rfl, rfl⟩

/-- Were the law's sum only a minimum, the decision's fixed sum would still be below it. -/
theorem collide_if_law_is_minimum :
    Collide { law with deontic := .duty fun d paid => count d * netLaw d.month ≤ paid } decision witness := by
  refine ⟨⟨⟨rfl, rfl⟩, by intro e he; cases he⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h3 : count witness * netLaw witness.month = 1440000 := by decide
  have h4 : count witness * netDecision witness.month = 1260000 := by decide
  simp only [h3, h4] at h1 h2
  omega

/-- The other reading of the Council's power (pay law čl. 30 st. 2, 'način i postupak'): if it covered the
amount, the law would give way and the pair would be settled. -/
theorem settled_if_council_sets :
    Settled decision { law with yields := fun src => src.act = decisionSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.law = Rank.bylaw)
  | posterior => cases (h.2.1 : Rank.law = Rank.bylaw)
  | express => exact h.elim id (fun h => h.1)
  | superior => exact h.2 rfl

end BihLaw.Findings.Bih2540CrossCheck
