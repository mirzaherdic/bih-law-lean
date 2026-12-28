import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2615: overtime in the institutions of BiH: money (pay law čl. 36 st. 1 a) vs free hours, money only as an exception (collective agreement 14/25 čl. 28 st. 1, 2)

Formalized in MH-2671.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 36 st. 1: 'U slučaju prekovremenog rada, … zaposleni u institucijama Bosne i Hercegovine ima pravo na naknadu osnovne plaće, srazmjerno vremenu
  trajanja tog rada, uvećanom za procenat kako slijedi: a) prekovremeni rad 25% …'
* čl. 36 st. 2: item a) 'primjenjuje se u skladu s odgovarajućim odredbama' of the Zakon o radu u institucijama BiH ("ZoR") and the police law.
* čl. 36 st. 3: 'Obračun i isplata naknade … vrši se na osnovu podzakonskog akta koji donosi Vijeće ministara'; st. 4: professional soldiers have
  their own rule. Čl. 1 leaves out judges, prosecutors and certain expert staff of the judicial institutions.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"), čl. 28:
* st. 1: 'U pravilu se za prekovremeni rad zaposlenom omogućavaju slobodni sati, tj. preraspodjela radnog vremena, na način da za svaki efektivni sat
  prekovremenog rada zaposlenom pripada 1,25 slobodnih sati.'
* st. 2: 'Izuzetno, ukoliko priroda posla na radnom mjestu zaposlenog češće zahtijeva obimniji prekovremeni rad, te se u razumnom roku ne mogu
  stvoriti uslovi za korištenje slobodnih sati …, zaposlenom će se isplatiti novčana naknada za prekovremeni rad.'
* st. 5: the reasonable time is three months from the overtime.

**The law's allowance is money.** It is a share of the basic salary (an amount in KM, čl. 2 h), comes 'isključivo iz budžeta' (čl. 4), and is
calculated and paid (čl. 36 st. 3). Free hours are not named. Where the state's legislator allows a choice it writes it: police law čl. 97 st. 5,
'pravo na naknadu u novcu ili slobodnim satima', for work in special conditions, which does not list overtime. The ZoR, to which st. 2 sends, has no
time off for overtime: redistributed time (čl. 22) is not overtime (st. 3), and the free day of čl. 24 is for work on the weekly rest day. Read as
leaving the form open, the law leaves no collision (`no_collision_if_form_open`).

**The agreement's rule is free time.** 'U pravilu' (st. 1) and 'Izuzetno' (st. 2) are read together: money is paid in the case of st. 2, and otherwise
free hours are given in its place. St. 3 repeats the law's right to the 25 %. Read as making st. 1 an offer the employee may refuse, it leaves no
collision (`no_collision_if_offer`).

**KU čl. 5 st. 1** ('primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima') is not read as giving way to the PL. The PL has
a rule on all the matters of KU čl. 28, so the article would never apply; and čl. 30 sends to the PL only the allowances the agreement does not regulate
itself. An inference; the other reading settles the pair for the law (`settled_if_yields`).

**Rank.** By ZoR čl. 91 st. 1 an agreement regulates rights 'u skladu sa zakonom i drugim propisima'. The ZoR has no rule by which the more favourable
source applies.
-/

namespace BihLaw.Findings.Bih2615

open BihLaw

/-- The groups of persons that the two acts tell apart. -/
inductive Status where
  | civilServant
  | employee
  | policeOfficer
  | professionalSoldier
  /-- judges, prosecutors and the expert staff whose pay a special law regulates (PL čl. 1) -/
  | judicial
  /-- elected and appointed officials -/
  | official
  deriving Repr, DecidableEq

/-- Overtime ordered and worked after 26 February 2025 (KU čl. 57), within the limits of ZoR čl. 21, by day on ordinary working days, for which a person
in an institution of BiH claims the allowance. -/
structure Overtime where
  status : Status
  /-- the employer is an institution bound by the agreement (KU čl. 3, 52; ZoR čl. 91 st. 3) -/
  bound : Bool
  /-- effective hours of overtime -/
  hours : Nat
  /-- the work at the post often requires more extensive overtime (KU čl. 28 st. 2) -/
  oftenExtensive : Bool
  /-- the free hours can be used within three months of the overtime (KU čl. 28 st. 2, 5) -/
  usableInTime : Bool
  deriving Repr

/-- What the employer gives for the overtime. -/
structure Given where
  /-- money, in per cent of the basic salary for one hour -/
  money : Nat
  /-- free time, in quarters of an hour -/
  freeQuarters : Nat
  deriving Repr, DecidableEq

def lawAct : String := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"

/-- PL čl. 36 st. 1 a) (quoted above): the basic salary for the hours worked, increased by 25 %, in money.

Conditions: overtime of anyone employed in an institution of BiH (čl. 2 d), except those of čl. 1 and čl. 36 st. 4. Officials are kept in: whether
they have the right is another question (BIH-2608), and the agreement does not cover them. The norm says nothing on free time given besides. -/
def law : Norm Overtime Given :=
  { source := { jurisdiction := .state, rank := .law, act := lawAct,
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 36 st. 1 tač. a" }
    enacted := 20080701
    scope := fun o => o.status ≠ .professionalSoldier ∧ o.status ≠ .judicial
    deontic := .duty fun o g => g.money = 125 * o.hours }

def agreementSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article := article }

/-- KU čl. 28 st. 1 (quoted above): 1,25 free hours for each hour of overtime, in place of money.

Conditions: a civil servant, police officer or employee (čl. 1) of an institution the agreement binds. Exception: st. 2, where money is paid. -/
def agreement : Norm Overtime Given :=
  { source := agreementSource "čl. 28 st. 1"
    enacted := 20250226
    scope := fun o => o.bound = true ∧ (o.status = .civilServant ∨ o.status = .employee ∨ o.status = .policeOfficer)
    exceptions := [{ source := agreementSource "čl. 28 st. 2, 5",
                     holds := fun o => o.oftenExtensive = true ∧ o.usableInTime = false }]
    deontic := .duty fun o g => g.freeQuarters = 5 * o.hours ∧ g.money = 0 }

/-- Every case of some overtime under KU čl. 28 st. 1, outside its st. 2, is a case of the collision. -/
theorem collide_of_rule (o : Overtime) (hs : agreement.scope o) (hh : 0 < o.hours)
    (hx : ¬ (o.oftenExtensive = true ∧ o.usableInTime = false)) : Collide agreement law o := by
  refine ⟨⟨hs, ?_⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact hx
  · rcases hs.2 with h | h | h <;> constructor <;> rw [h] <;> decide
  · intro g ⟨ha, hl⟩
    have h0 : g.money = 0 := ha.2
    have h1 : g.money = 125 * o.hours := hl
    omega

/-- An employee of a ministry works ten hours of overtime because of a sudden increase of work; the post seldom needs overtime, and the free hours can
be used within three months. -/
def witness : Overtime := { status := .employee, bound := true, hours := 10, oftenExtensive := false, usableInTime := true }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The employee claims the allowance. The law gives the basic salary for ten hours increased by 25 % in money; the agreement gives 12,5 free hours and no
money, since its exception does not apply. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_rule witness ⟨rfl, Or.inr (Or.inl rfl)⟩ (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness := by
  have hc := collide_of_rule witness ⟨rfl, Or.inr (Or.inl rfl)⟩ (by decide) (by decide)
  exact (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-- Control: in the case of KU čl. 28 st. 2 the agreement's rule on free hours does not apply, and nothing collides. -/
theorem no_collision_in_exception (o : Overtime) (h : o.oftenExtensive = true ∧ o.usableInTime = false) : ¬ Collide agreement law o :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-! ## Controls: the readings not taken -/

/-- The law read as fixing the worth of the allowance and not its form: 1,25 hours for each hour, in money or in free time. -/
def lawFormOpen : Norm Overtime Given :=
  { law with deontic := .duty fun o g => g.money = 125 * o.hours ∨ g.freeQuarters = 5 * o.hours }

theorem no_collision_if_form_open (o : Overtime) : ¬ Collide agreement lawFormOpen o :=
  fun h => h.2.2 ⟨0, 5 * o.hours⟩ ⟨⟨rfl, rfl⟩, Or.inr rfl⟩

/-- KU čl. 28 st. 1 read with st. 3 as an offer: free hours if the employee takes them, otherwise the money. -/
def agreementOffer : Norm Overtime Given :=
  { agreement with deontic := .duty fun o g => (g.freeQuarters = 5 * o.hours ∧ g.money = 0) ∨ (g.freeQuarters = 0 ∧ g.money = 125 * o.hours) }

theorem no_collision_if_offer (o : Overtime) : ¬ Collide agreementOffer law o :=
  fun h => h.2.2 ⟨125 * o.hours, 0⟩ ⟨Or.inr ⟨rfl, rfl⟩, rfl⟩

/-- KU čl. 5 st. 1 read as giving way wherever the pay law has a rule. -/
def agreementYields : Norm Overtime Given :=
  { agreement with yields := fun src => src.act = lawAct }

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

end BihLaw.Findings.Bih2615
