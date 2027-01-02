import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2606: overtime in the institutions of BiH: as a rule free hours, money only exceptionally (decision 4/09 čl. 2 st. 2, 3) vs the basic pay increased by 25% (pay law čl. 36 st. 1 a)

Formalized in MH-3884. Text of the law: the Parliamentary Assembly's unofficial consolidation to 30/25 with 41/26 applied in `corpus/`.

Pay law čl. 36:
* st. 1: 'U slučaju prekovremenog rada, … zaposleni u institucijama Bosne i Hercegovine ima pravo na naknadu osnovne plaće, srazmjerno vremenu trajanja tog
  rada, uvećanom za procenat kako slijedi: a) prekovremeni rad 25% …'
* st. 2: item a) 'primjenjuje se u skladu s odgovarajućim odredbama' of the labour law of the institutions and of the law on police officers.
* st. 3: 'Obračun i isplata naknade … vrši se na osnovu podzakonskog akta koji donosi Vijeće ministara'; st. 4: soldiers have their own rule.

Decision of the Council of Ministers on overtime (4/09), čl. 2:
* st. 2: a right to 'naknadu osnovne plate uvećane za 25% …, koja se u pravilu ostvaruje preraspodjelom radnog vremena i to da za svaki efektivni sat
  prekovremenog rada zaposlenom pripada pravo na 1,25 slobodnih sati'.
* st. 3: 'Izuzetno, ukoliko priroda posla na radnom mjestu zaposlenog češće zahtijeva obimniji prekovremeni rad, te se u razumnom roku ne mogu stvoriti
  uslovi za korištenje slobodnih sati …, zaposlenom se može isplatiti novčana naknada'.
* čl. 7: not for soldiers, nor for elected and appointed officials and heads of institutions.

**The law's allowance is money**: a share of the basic pay (an amount in KM, čl. 2 h), from the budget alone (čl. 4), calculated and paid under the bylaw
(st. 3, which leaves the bylaw no choice of form). The labour law to which st. 2 sends has no free time for overtime: redistributed time is not overtime
(čl. 22 st. 3), and the free day of čl. 24 is for work on the weekly rest day. The police law's choice 'u novcu ili slobodnim satima' (čl. 97 st. 5) is for
work in special conditions, which does not name overtime; its čl. 98 on overtime names no compensation. An inference; if the law leaves the form open,
nothing collides (`no_collision_if_form_open`).

**The decision's rule is free time in place of money.** 'U pravilu' (st. 2) and 'Izuzetno' (st. 3) are read together. An inference; if st. 2 only offers the
free hours, nothing collides (`no_collision_if_offer`).
-/

namespace BihLaw.Findings.Bih2606

open BihLaw

/-- The groups of persons the two acts tell apart. -/
inductive Status where
  /-- civil servant or employee -/
  | staff
  | policeOfficer
  | professionalSoldier
  /-- elected or appointed official, or head of an institution (decision čl. 7 st. 2) -/
  | officialOrHead
  /-- judges, prosecutors and the expert staff whose pay a special law regulates (law čl. 1) -/
  | judicial
  deriving Repr, DecidableEq

/-- Overtime ordered within the labour law of the institutions čl. 21 or the police law čl. 98, by day on ordinary working days, worked from 1 January 2009
(decision čl. 9), for which a person in an institution of BiH claims the allowance. -/
structure Overtime where
  status : Status
  /-- effective hours of overtime -/
  hours : Nat
  /-- the work at the post often requires more extensive overtime (decision čl. 2 st. 3) -/
  oftenExtensive : Bool
  /-- free hours can be made possible 'u razumnom roku' (decision čl. 2 st. 3), as the head of the institution finds; the proof does not use it -/
  usableInTime : Bool
  deriving Repr

/-- What the employer gives for the overtime. -/
structure Given where
  /-- money, in per cent of the basic pay for one hour -/
  money : Nat
  /-- free time, in quarters of an hour -/
  freeQuarters : Nat
  deriving Repr, DecidableEq

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o načinu i postupku ostvarivanja prava na naknadu za prekovremeni rad, rad u neradne dane, noćni rad i rad u dane državnih praznika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/09", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

/-- Čl. 2 st. 2: 1,25 free hours for each hour, in place of money. Conditions: a person the decision covers (čl. 7; law čl. 1). Exception: st. 3, where
money may be paid. -/
def decision : Norm Overtime Given :=
  { source := decisionSource "čl. 2 st. 2"
    enacted := 20090121
    scope := fun o => o.status = .staff ∨ o.status = .policeOfficer
    exceptions := [{ source := decisionSource "čl. 2 st. 3", holds := fun o => o.oftenExtensive = true ∧ o.usableInTime = false }]
    deontic := .duty fun o g => g.freeQuarters = 5 * o.hours ∧ g.money = 0 }

/-- Čl. 36 st. 1 a): the basic pay for the hours worked, increased by 25%, in money. Conditions: overtime of anyone employed in an institution of BiH
(čl. 2 d), except those of čl. 1 and čl. 36 st. 4. Officials and heads are kept in: whether the decision may leave them out is BIH-2608. -/
def law : Norm Overtime Given :=
  { source := lawSource "čl. 36 st. 1 tač. a"
    enacted := 20080701
    scope := fun o => o.status ≠ .professionalSoldier ∧ o.status ≠ .judicial
    deontic := .duty fun o g => g.money = 125 * o.hours }

/-- Every case of some overtime under čl. 2 st. 2 of the decision, outside its st. 3, is a case of the collision. -/
theorem collide_of_rule (o : Overtime) (hs : decision.scope o) (hh : 0 < o.hours)
    (hx : ¬ (o.oftenExtensive = true ∧ o.usableInTime = false)) : Collide decision law o := by
  refine ⟨⟨hs, ?_⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact hx
  · rcases hs with h | h <;> constructor <;> rw [h] <;> decide
  · intro g ⟨ha, hl⟩
    have h0 : g.money = 0 := ha.2
    have h1 : g.money = 125 * o.hours := hl
    omega

/-- An employee of a ministry works ten hours of overtime because of a sudden increase of work (labour law čl. 21); the post seldom needs overtime. -/
def witness : Overtime := { status := .staff, hours := 10, oftenExtensive := false, usableInTime := true }

theorem collide_witness : Collide decision law witness := collide_of_rule witness (Or.inl rfl) (by decide) (by decide)

/-- The law gives the basic pay for ten hours increased by 25%, in money; the decision gives 12,5 free hours and no money, since its st. 3 needs a post
where extensive overtime is frequent. A bylaw and its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_witness, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The witness does not depend on what 'u razumnom roku' means. -/
theorem collide_whatever_the_time (b : Bool) : Collide decision law { witness with usableInTime := b } :=
  collide_of_rule _ (Or.inl rfl) (show 0 < 10 by decide) (fun h => Bool.noConfusion h.1)

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness :=
  (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) collide_witness.2.1 collide_witness.1).2

/-- Control: in the case of st. 3 the rule on free hours does not apply, and nothing collides. -/
theorem no_collision_in_exception (o : Overtime) (h : o.oftenExtensive = true ∧ o.usableInTime = false) : ¬ Collide decision law o :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-! ## Controls: the readings not taken -/

/-- The law read as fixing the worth of the allowance and not its form. -/
def lawFormOpen : Norm Overtime Given :=
  { law with deontic := .duty fun o g => g.money = 125 * o.hours ∨ g.freeQuarters = 5 * o.hours }

theorem no_collision_if_form_open (o : Overtime) : ¬ Collide decision lawFormOpen o :=
  fun h => h.2.2 ⟨0, 5 * o.hours⟩ ⟨⟨rfl, rfl⟩, Or.inr rfl⟩

/-- Čl. 2 st. 2 read as an offer: free hours if the employee takes them, otherwise the money. -/
def decisionOffer : Norm Overtime Given :=
  { decision with deontic := .duty fun o g => (g.freeQuarters = 5 * o.hours ∧ g.money = 0) ∨ (g.freeQuarters = 0 ∧ g.money = 125 * o.hours) }

theorem no_collision_if_offer (o : Overtime) : ¬ Collide decisionOffer law o :=
  fun h => h.2.2 ⟨125 * o.hours, 0⟩ ⟨Or.inr ⟨rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih2606
