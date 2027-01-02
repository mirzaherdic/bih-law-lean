import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2613: sick pay over 30 days: 80 % of the basic net salary (collective agreement 14/25 čl. 27 st. 2, 3) vs the rules of the place of contributions (pay law čl. 34 st. 2, in the Federation)

Formalized in MH-1913.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 34 st. 2: 'Za obračun naknade bolovanja za više od 30 dana primjenjuju se propisi kojima se uređuje ova oblast prema mjestu uplate doprinosa zaposlenog.'
* čl. 5 st. 3: 'Plaća u netoiznosu sastoji se od osnovne plaće, dodatka na plaću i nagrade.'

For contributions paid in the Federation those rules are the Zakon o zdravstvenom osiguranju (FBiH, "ZZO"):
* čl. 46 st. 1: 'Naknada plaće utvrđuje se od osnovice za naknadu koju čini plaća isplaćena osiguraniku za mjesec koji prethodi mjesecu u kojem nastupi slučaj …'
* čl. 47 st. 1: 'u visini od najmanje 80% osnovice za naknadu s tim da ne može biti niža od iznosa minimalne plaće važeće za mjesec za koji se utvrđuje naknada'; st. 2:
  100 % for injuries at work and occupational diseases, illness from pregnancy and childbirth, and donation of tissue and organs.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"), čl. 27:
* st. 2: 'preko 30 dana, zaposleni ima pravo na naknadu u visini 80% osnovne neto plaće isplaćene za prethodni mjesec.'
* st. 3: 'Izuzetno, … u slučaju da je propisima … prema mjestu uplate doprinosa zaposlenog utvrđeno pravo na naknadu u većem procentu …, zaposleni ima pravo na naknadu u procentu
  definisanom propisom koji uređuje ovu oblast prema mjestu uplate doprinosa zaposlenog.'

**The base.** The ZZO takes the salary paid and leaves nothing out; the PL keeps the basic salary (čl. 6) apart from the net salary with supplements and reward (čl. 5 st. 3). The rulebooks of
Kanton Sarajevo (25/20, čl. 4 st. 1), Tuzlanski kanton (čl. 2, 4), Srednjobosanski kanton (čl. 3) and Bosansko-podrinjski kanton (čl. 3) take the salary paid for the month before less
contributions (and tax), not the basic salary.

**KU čl. 27 st. 3** opens for a higher percentage. In an ordinary illness the ZZO's percentage is the same and only the base is wider, so st. 3 does not help. Read as opening wherever the
entity's rules give a higher sum, it leaves no collision (`no_collision_if_exception_by_sum`). An inference from its words.

Insurance in Republika Srpska and Brčko is not modelled: there the base and the percentage differ.

**KU čl. 5 st. 1** ('primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima') is not written as giving way to the PL. This is open (MH-2754, BIH-2615): the PL is
a special law on these very allowances; against that, KU čl. 27, 28 and 33 regulate what the PL regulates too, and čl. 30 sends to it only the other allowances. Read as giving way, the clause
settles the pair for the law (`settled_if_yields`).

**A floor?** The heading of KU čl. 5 speaks of the principle 'in favorem laboratoris', and st. 2 forbids an employer's general act to give less than the law and the agreement. That binds such an
act and does not say that the agreement's own sums are minimums: they are fixed ones, paid from the budget by decision of the head. An inference; read as the least that is due they leave no
collision (`no_collision_if_minimum`).

**Rank.** By the Zakon o radu u institucijama BiH čl. 91 st. 1 an agreement regulates rights 'u skladu sa zakonom i drugim propisima': it stands below the law.
-/

namespace BihLaw.Findings.Bih2613

open BihLaw

/-- The grounds of sick leave that ZZO čl. 47 tells apart. -/
inductive Ground where
  /-- st. 1 -/
  | ordinary
  /-- st. 2 -/
  | full
  deriving Repr, DecidableEq

/-- A day of sick leave, after 26 February 2025 (KU čl. 57), of a civil servant or employee of an institution of BiH whose contributions are paid in the Federation, who has the right to sick pay
(ZZO čl. 42, 45) and is not a person of PL čl. 1, a police officer (their law has a rule of its own, čl. 89) or a professional soldier. The leave has lasted less than three months (ZZO čl. 46
st. 3), and the month before the leave is also the month before the one for which the pay is calculated. Amounts are net, in fening. -/
structure SickDay where
  /-- the employer is an institution bound by the agreement (KU čl. 3) -/
  bound : Bool
  /-- which day of the sick leave it is -/
  day : Nat
  ground : Ground
  /-- basic salary paid for the month before -/
  basic : Nat
  /-- supplements (years of service and others) paid for the month before -/
  supplements : Nat
  /-- reward paid for the month before -/
  reward : Nat
  /-- minimum pay for the month (ZZO čl. 47 st. 1) -/
  minimumPay : Nat
  deriving Repr

/-- The salary paid for the month before (ZZO čl. 46 st. 1, PL čl. 5 st. 3). -/
def SickDay.paidSalary (s : SickDay) : Nat := s.basic + s.supplements + s.reward

/-- The percentage of ZZO čl. 47. -/
def Ground.percent : Ground → Nat
  | .ordinary => 80
  | .full => 100

def lawAct : String := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
    article := "čl. 34 st. 2" }

def agreementSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article := article }

/-- PL čl. 34 st. 2 with ZZO čl. 46 st. 1 and 47 (quoted above). The conduct is the monthly amount from which the pay for the day is calculated. Condition: over 30 days. -/
def law : Norm SickDay Nat :=
  { source := lawSource
    enacted := 20080701
    scope := fun s => 30 < s.day
    deontic := .duty fun s paid => s.ground.percent * s.paidSalary ≤ 100 * paid ∧ s.minimumPay ≤ paid }

/-- KU čl. 27 st. 2 (quoted above): 80 % of the basic net salary. Conditions: over 30 days; an institution the agreement binds. Exception: st. 3, where the percentage of the place of
contributions is higher. -/
def agreement : Norm SickDay Nat :=
  { source := agreementSource "čl. 27 st. 2"
    enacted := 20250226
    scope := fun s => s.bound = true ∧ 30 < s.day
    exceptions := [{ source := agreementSource "čl. 27 st. 3", holds := fun s => 80 < s.ground.percent }]
    deontic := .duty fun s paid => 100 * paid = 80 * s.basic }

/-- Every day over the thirtieth in an ordinary illness, where a supplement or a reward was paid for the month before, is a case of the collision, whatever the minimum pay. -/
theorem collide_of_rule (s : SickDay) (hb : s.bound = true) (hd : 30 < s.day) (hg : s.ground = .ordinary) (hr : 0 < s.supplements + s.reward) :
    Collide agreement law s := by
  refine ⟨⟨⟨hb, hd⟩, ?_⟩, Norm.applies_of_no_exceptions rfl hd, ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    show ¬ 80 < s.ground.percent
    rw [hg]
    decide
  · intro paid ⟨h1, h2, _⟩
    have h1' : 100 * paid = 80 * s.basic := h1
    have h2' : s.ground.percent * (s.basic + s.supplements + s.reward) ≤ 100 * paid := h2
    rw [hg] at h2'
    have h3 : 80 * (s.basic + s.supplements + s.reward) ≤ 100 * paid := h2'
    omega

/-- An ordinary illness from 1 March to the middle of April 2026; the day is 31 March, the thirty-first. For February the employee was paid a basic salary of 1.500 KM and 150 KM for years of
service, and no reward. The minimum pay is an example; the result does not depend on it. -/
def witness : SickDay := { bound := true, day := 31, ground := .ordinary, basic := 150000, supplements := 15000, reward := 0, minimumPay := 100000 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law, through the Federation's rules, asks for at least 80 % of 1.650 KM, 1.320 KM; the agreement gives 80 % of 1.500 KM, 1.200 KM, and its exception is not met. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_rule witness rfl (by decide) rfl (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness := by
  have hc := collide_of_rule witness rfl (by decide) rfl (by decide)
  exact (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- Without supplements and reward, and where 80 % is a whole sum not under the minimum pay, the agreement's sum meets the law. -/
theorem no_collision_without_supplement (s : SickDay) (k : Nat) (hg : s.ground = .ordinary) (hs : s.supplements = 0) (hr : s.reward = 0)
    (hk : s.basic = 5 * k) (hm : s.minimumPay ≤ 4 * k) : ¬ Collide agreement law s := by
  intro hc
  apply hc.2.2 (4 * k)
  refine ⟨?_, ?_, hm⟩
  · show 100 * (4 * k) = 80 * s.basic
    omega
  · show s.ground.percent * (s.basic + s.supplements + s.reward) ≤ 100 * (4 * k)
    rw [hg]
    show 80 * (s.basic + s.supplements + s.reward) ≤ 100 * (4 * k)
    omega

/-- On the grounds of ZZO čl. 47 st. 2 the agreement's st. 3 takes the case out of its st. 2. -/
theorem no_collision_in_exception (s : SickDay) (hg : s.ground = .full) : ¬ Collide agreement law s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, by show 80 < s.ground.percent; rw [hg]; decide⟩

/-! ## Controls: the readings not taken -/

/-- KU čl. 27 st. 3 opens wherever the rules of the place of contributions give a higher sum. -/
def agreementBySum : Norm SickDay Nat :=
  { agreement with exceptions := [{ source := agreementSource "čl. 27 st. 3",
                                    holds := fun s => 80 * s.basic < s.ground.percent * s.paidSalary }] }

theorem no_collision_if_exception_by_sum : ¬ Collide agreementBySum law witness :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, by show 80 * 150000 < 80 * (150000 + 15000 + 0); decide⟩

/-- The agreement's 80 % is the least that is due. -/
def agreementMinimum : Norm SickDay Nat := { agreement with deontic := .duty fun s paid => 80 * s.basic ≤ 100 * paid }

theorem no_collision_if_minimum : ¬ Collide agreementMinimum law witness :=
  fun hc => hc.2.2 132000 ⟨by show 80 * 150000 ≤ 100 * 132000; decide, by show 80 * (150000 + 15000 + 0) ≤ 100 * 132000; decide, by decide⟩

/-- KU čl. 5 st. 1 read as giving way wherever the pay law has a rule. -/
def agreementYields : Norm SickDay Nat := { agreement with yields := fun src => src.act = lawAct }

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

end BihLaw.Findings.Bih2613
