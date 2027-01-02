import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2566: overtime in the ŽZH interior ministry beyond 16 hours in a month: free time (KU čl. 35 st. (4)) vs paid (PL čl. 27 st. (1))

Formalized in MH-1900.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine ŽZH 20/24; "KU"), čl. 35:
* st. (2): 'Umjesto uvećanja osnovne plaće po osnovi prekovremenog rada, djelatnik može koristiti slobodno vrijeme prema ostvarenim satima u prekovremenom radu u omjeru 1:1,5 …'
* st. (4): 'Za obavljeni prekovremeni rad do 16 sati unutar jednog mjeseca, djelatniku se isplaćuje naknada …, a preko 16 sati djelatniku se daje slobodno vrijeme sukladno stavku (2) ovog članka u roku od 14 dana.'

Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (Narodne novine ŽZH 14/26; "PL"):
* čl. 27 st. (1): 'U slučaju prekovremenog rada … državni službenik i namještenik ima pravo na naknadu osnovne plaće, razmjerno vremenu trajanja tog rada, uvećanom za postotak utvrđen propisom Vlade.'
* čl. 2 st. (1) l): overtime is work beyond full working time, 'a najviše do osam sati tjedno'.

The twin for police officers is BIH-2524, against another law. The same three readings are made here, all inferences, each with a control that leaves no collision: 'daje se' is an order and not the
choice of st. (2) (`no_collision_if_employee_chooses`); the free time replaces the pay, 'umjesto' (`no_collision_if_both_given`); PL gives pay for all overtime and names no free time
(`no_collision_if_law_allows_free_time`).

**Priority.** An agreement regulates rights 'sukladno zakonu i drugim propisima' (ŽZH Zakon o radu čl. 140 st. 1), so it stands below the law. KU čl. 3 st. (3), last sentence ('primjenjuje se za
uposlenika najpovoljnije pravo'), stands in the lower act: it is encoded as `overrides`, without effect across ranks.
An hour and a half free may be worth more to an employee than an hour paid, so the clause does not plainly point to the law either. KU čl. 64 st. (3) only obliges the parties to negotiate once new pay laws are in force.

**Time.** KU is in force from 11. 9. 2024 (čl. 67) for 24 months (čl. 62 st. (1)); the further 90 days of st. (2) are not modelled. PL applies from 1. 6. 2026 (čl. 60). Both dates are in the norms' `scope`.
The amendment of KU published in 16/26 could not be read. The press reports that KU's provisions on the same matters cease once the canton's pay laws apply. If its words say so from
1. 6. 2026, no day is left that both norms govern (`no_collision_if_ended`). The theorem is about the two texts that were read.

Conduct: how the overtime of one month is settled: the hours paid, and the free time given.
-/

namespace BihLaw.Findings.Bih2566

open BihLaw

def agreementAct : String := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def lawAct : String := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := lawAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- The overtime of a civil servant or employee of the ministry in one month. -/
structure OvertimeMonth where
  /-- hours of overtime worked in the month -/
  hours : Nat
  /-- a day of the month, as `YYYYMMDD` -/
  date : Nat
  deriving Repr

/-- How the month's overtime is settled. -/
structure Settlement where
  /-- hours for which the compensation is paid -/
  paidHours : Nat
  /-- free time given, in minutes -/
  freeMinutes : Nat
  deriving Repr, DecidableEq

/-- KU čl. 35 st. (4) with st. (2) (quoted above): up to 16 hours are paid; the rest gives free time, 90 minutes for each hour, in place of pay.

Conditions: overtime of an employee of the ministry, within the time of the agreement. -/
def agreement : Norm OvertimeMonth Settlement :=
  { source := agreementSource "čl. 35 st. 4"
    enacted := 20240911
    scope := fun m => 20240911 ≤ m.date ∧ m.date < 20260911
    overrides := fun src => src.act = lawAct
    deontic := .duty fun m c => c.paidHours = min m.hours 16 ∧ c.freeMinutes = 90 * (m.hours - 16) }

theorem agreement_applies (m : OvertimeMonth) (h : 20240911 ≤ m.date ∧ m.date < 20260911) : agreement.applies m :=
  Norm.applies_of_no_exceptions rfl h

/-- PL čl. 27 st. (1) (quoted above): the compensation for every hour of overtime.

Conditions: overtime of a civil servant or employee (the situation type), from the day the law applies (čl. 60). -/
def law : Norm OvertimeMonth Settlement :=
  { source := lawSource "čl. 27 st. 1"
    enacted := 20260618
    scope := fun m => 20260601 ≤ m.date
    deontic := .duty fun m c => c.paidHours = m.hours }

theorem law_applies (m : OvertimeMonth) (h : 20260601 ≤ m.date) : law.applies m := Norm.applies_of_no_exceptions rfl h

/-- Every month with more than 16 hours of overtime is a case, in the time both texts share. -/
theorem collide_beyond_16 (m : OvertimeMonth) (h : 16 < m.hours) (h₁ : 20260601 ≤ m.date) (h₂ : m.date < 20260911) : Collide agreement law m := by
  refine ⟨agreement_applies m ⟨by omega, h₂⟩, law_applies m h₁, ?_⟩
  intro c ⟨⟨hp, _⟩, hl⟩
  have hl' : c.paidHours = m.hours := hl
  omega

/-- Twenty hours of overtime in July 2026, five in each of four weeks (at most eight a week are allowed). -/
def witness : OvertimeMonth := { hours := 20, date := 20260715 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Twenty hours of overtime in a month: the law orders pay for all twenty, the agreement for sixteen, and six hours free for the other four. The agreement stands below the law, so no reconciling
rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_beyond_16 witness (by decide) (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies witness (by decide)) (agreement_applies witness (by decide))).2

/-- Control: up to 16 hours both order pay. -/
theorem no_collision_to_16 (m : OvertimeMonth) (h : m.hours ≤ 16) : ¬ Collide agreement law m := by
  intro ⟨_, _, hc⟩
  refine hc ⟨m.hours, 0⟩ ⟨⟨?_, ?_⟩, rfl⟩
  · show m.hours = min m.hours 16
    omega
  · show 0 = 90 * (m.hours - 16)
    omega

/-- The agreement with the choice of st. (2) for the hours beyond 16 as well: free time, or pay. -/
def agreementChoice : Norm OvertimeMonth Settlement :=
  { agreement with deontic := .duty fun m c => c.paidHours = m.hours ∨ (c.paidHours = min m.hours 16 ∧ c.freeMinutes = 90 * (m.hours - 16)) }

theorem no_collision_if_employee_chooses (m : OvertimeMonth) : ¬ Collide agreementChoice law m :=
  fun hc => hc.2.2 ⟨m.hours, 0⟩ ⟨Or.inl rfl, rfl⟩

/-- The agreement with free time beside the pay: at least 16 hours paid, and the free time. -/
def agreementBoth : Norm OvertimeMonth Settlement :=
  { agreement with deontic := .duty fun m c => min m.hours 16 ≤ c.paidHours ∧ c.freeMinutes = 90 * (m.hours - 16) }

theorem no_collision_if_both_given (m : OvertimeMonth) : ¬ Collide agreementBoth law m :=
  fun hc => hc.2.2 ⟨m.hours, 90 * (m.hours - 16)⟩ ⟨⟨Nat.min_le_left _ _, rfl⟩, rfl⟩

/-- The law with free time allowed in place of pay: every hour is paid or answered with at least an hour free. -/
def lawFreeTime : Norm OvertimeMonth Settlement :=
  { law with deontic := .duty fun m c => 60 * m.hours ≤ 60 * c.paidHours + c.freeMinutes }

theorem no_collision_if_law_allows_free_time (m : OvertimeMonth) : ¬ Collide agreement lawFreeTime m := by
  intro ⟨_, _, hc⟩
  refine hc ⟨min m.hours 16, 90 * (m.hours - 16)⟩ ⟨⟨rfl, rfl⟩, ?_⟩
  show 60 * m.hours ≤ 60 * min m.hours 16 + 90 * (m.hours - 16)
  omega

/-- KU as it would stand if the unread amendment (16/26) ended the provision on the day the pay law applies. -/
def agreementEnded : Norm OvertimeMonth Settlement :=
  { agreement with scope := fun m => 20240911 ≤ m.date ∧ m.date < 20260601 }

theorem no_collision_if_ended (m : OvertimeMonth) : ¬ Collide agreementEnded law m := by
  intro ⟨ha, hl, _⟩
  have h₁ : m.date < 20260601 := ha.1.2
  have h₂ : 20260601 ≤ m.date := hl.1
  omega

end BihLaw.Findings.Bih2566
