import BihLaw.Defeasible

/-!
# BIH-2539, cross-check (MH-3980): severance pay on retirement, with or without the reward

State pay law čl. 46 (six net salaries paid in the previous six months) read with čl. 5 st. 3 (the net
salary consists of the basic salary, the supplement and the reward), against čl. 2 of the Council of
Ministers' decision 58/09, which leaves the reward out. Written without opening the first formalization.
-/

namespace BihLaw.Findings.Bih2539CrossCheck

open BihLaw

/-- What an employee was paid for one month, net, in fening. `otherPost` is the allowance for doing the work
of another post: a 'naknada' (pay law čl. 30 st. 1 tač. h, čl. 38), not a part of the salary of čl. 5 st. 3. -/
structure MonthPay where
  basic : Nat
  supplement : Nat
  reward : Nat
  otherPost : Nat

/-- A person leaving an institution of BiH. Professional soldiers, whose other rights follow the law on
service in the armed forces (pay law čl. 16; not in the corpus), are outside this type. -/
structure Leaver where
  /-- 'Zaposleni u institucijama Bosne i Hercegovine': in an employment relation there (čl. 1, 2 tač. d) -/
  employedInInstitution : Bool
  /-- 'prilikom odlaska u penziju' -/
  retires : Bool
  /-- the salaries 'isplaćenih u prethodnih šest mjeseci' -/
  paid : Fin 6 → MonthPay
  /-- the average monthly net salary in BiH of the previous year, in fening -/
  averageNet : Nat

def sumSix (f : Fin 6 → Nat) : Nat := f 0 + f 1 + f 2 + f 3 + f 4 + f 5

/-- Čl. 5 st. 3: 'Plaća u netoiznosu sastoji se od osnovne plaće, dodatka na plaću i nagrade.' -/
def netLaw (m : MonthPay) : Nat := m.basic + m.supplement + m.reward

/-- Decision čl. 2: 'neto plaća, izuzimajući novčanu nagradu i naknadu za obavljanje poslova drugog radnog
mjesta'. The allowance is no part of `netLaw`, so leaving it out takes nothing away. -/
def netDecision (m : MonthPay) : Nat := m.basic + m.supplement

/-- 'ili šest prosječnih mjesečnih netoplaća …, ako je to za njega povoljnije': the larger sum. -/
def severance (net : MonthPay → Nat) (l : Leaver) : Nat :=
  max (sumSix fun i => net (l.paid i)) (6 * l.averageNet)

def lawSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26"
    article := "čl. 46; čl. 5 st. 3" }

def decisionSource : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o načinu i postupku ostvarivanja prava na otpremninu prilikom odlaska u penziju u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 58/09"
    article := "čl. 2" }

def Retiring (l : Leaver) : Prop := l.employedInInstitution = true ∧ l.retires = true

/-- Čl. 46: 'Zaposleni u institucijama Bosne i Hercegovine ima pravo na otpremninu prilikom odlaska u penziju
u visini svojih šest ostvarenih netoplaća, isplaćenih u prethodnih šest mjeseci ili šest prosječnih mjesečnih
netoplaća iz prethodne godine u Bosni i Hercegovini, ako je to za njega povoljnije.' The conduct is the sum the
institution pays. -/
def law : Norm Leaver Nat :=
  { source := lawSource, scope := Retiring
    deontic := .duty fun l paid => paid = severance netLaw l }

/-- Decision čl. 2: the same right, 'u visini svojih šest ostvarenih neto plaća, izuzimajući novčanu nagradu i
naknadu za obavljanje poslova drugog radnog mjesta, isplaćenih u prethodnih šest mjeseci ili šest prosječnih
mjesečnih neto plaća …'. -/
def decision : Norm Leaver Nat :=
  { source := decisionSource, scope := Retiring
    deontic := .duty fun l paid => paid = severance netDecision l }

theorem unsettled : ¬ Settled law decision ∧ ¬ Settled decision law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The whole class: some reward was paid in the six months, and the employee's own six salaries exceed six
average ones. -/
theorem collide_of {l : Leaver} (h : Retiring l) (hr : 0 < sumSix fun i => (l.paid i).reward)
    (ha : 6 * l.averageNet < sumSix fun i => netLaw (l.paid i)) : Collide law decision l := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨h1, h2⟩
  simp only [severance, sumSix, netLaw, netDecision] at *
  omega

/-- Retires with a basic salary of 2.000 KM and a supplement of 200 KM in each month, and a reward of 300 KM in
one; the country's average was 1.600 KM. -/
def witness : Leaver :=
  { employedInInstitution := true, retires := true, averageNet := 160000
    paid := fun i => { basic := 200000, supplement := 20000, reward := if i = 0 then 30000 else 0, otherPost := 0 } }

/-- **Conflict.** The witness falls under čl. 46 and čl. 2 alike, as an employee of an institution who retires.
The law gives 13.500 KM (six salaries with the reward), the decision 13.200 KM. -/
theorem conflict : GenuineConflict law decision :=
  ⟨witness, collide_of ⟨rfl, rfl⟩ (by decide) (by decide), unsettled⟩

/-- The law's rule is the one to apply: it ranks above the decision made to carry it out. -/
theorem law_prevails : Prevails law decision witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.bylaw = Rank.law)
  | posterior => cases (h.2.1 : Rank.bylaw = Rank.law)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.2.1 (by decide)
    · exact h

/-! ## Controls -/

/-- Without a reward in the six months the two sums are equal. -/
theorem no_collision_without_reward {l : Leaver} (h : ∀ i, (l.paid i).reward = 0) :
    ¬ Collide law decision l := by
  intro hc
  apply hc.2.2 (severance netLaw l)
  exact ⟨rfl, by simp [severance, netLaw, netDecision, h]⟩

/-- The other reading of 'netoplaća' in čl. 46 (the salary without the reward, as čl. 31 says expressly with
'izuzimajući nagrade'): nothing collides. -/
theorem no_collision_if_reward_left_out (l : Leaver) :
    ¬ Collide { law with deontic := .duty fun l paid => paid = severance netDecision l } decision l :=
  fun hc => hc.2.2 (severance netDecision l) ⟨rfl, rfl⟩

/-- Were the law's sum only a minimum, the decision's fixed sum would still be below it. -/
theorem collide_if_law_is_minimum :
    Collide { law with deontic := .duty fun l paid => severance netLaw l ≤ paid } decision witness := by
  refine ⟨⟨⟨rfl, rfl⟩, by intro e he; cases he⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h3 : severance netLaw witness = 1350000 := by decide
  have h4 : severance netDecision witness = 1320000 := by decide
  simp only [h3, h4] at h1 h2
  omega

/-- The other reading of the Council's powers (pay law čl. 30 st. 2, 'način i postupak'; Zakon o radu u
institucijama BiH čl. 50 st. 6, 'Visina naknade … utvrđuje se aktom Vijeća ministara'): if they let the Council
set another sum, the law gives way and the pair is settled. -/
theorem settled_if_council_sets :
    Settled decision { law with yields := fun src => src.act = decisionSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.law = Rank.bylaw)
  | posterior => cases (h.2.1 : Rank.law = Rank.bylaw)
  | express => exact h.elim id (fun h => h.1)
  | superior => exact h.2 rfl

end BihLaw.Findings.Bih2539CrossCheck
