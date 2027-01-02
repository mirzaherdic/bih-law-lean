import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2524: overtime of a ŽZH police officer beyond 16 hours in a month: free time (KU čl. 35 st. (4)) vs an increased basic salary (ZPS čl. 90)

Formalized in MH-1885.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine ŽZH 20/24; "KU"), čl. 35:
* st. (2): 'Umjesto uvećanja osnovne plaće po osnovi prekovremenog rada, djelatnik može koristiti slobodno vrijeme prema ostvarenim satima u prekovremenom radu u omjeru 1:1,5 …'
* st. (4): 'Za obavljeni prekovremeni rad do 16 sati unutar jednog mjeseca, djelatniku se isplaćuje naknada sukladno članku 33. stavku (1) točki f) ovog Kolektivnog ugovora, a preko 16 sati
  djelatniku se daje slobodno vrijeme sukladno stavku (2) ovog članka u roku od 14 dana.'

Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine ŽZH 8/07 to 2/25; "ZPS"):
* čl. 90: 'Osnovna plaća policijskoga službenika koji radi prekovremeno uvećat će se za: a) 40% …, b) 30% …', without a limit of hours.
* čl. 99 st. 5: for work in the special conditions of st. 2 and 3 'naknadu u novcu ili slobodnim satima'. St. 2 does not list overtime, which has čl. 90 and 100 of its own.
* čl. 100 st. 2: overtime 'može trajati do četiri sata dnevno i ne više od 20 sati tjedno', so 20 hours in a month are lawful.

**The two clauses**, as decided for BIH-1543 to 1546 (`docs/method/conflicts--pay-and-collective-agreements.md`).
* KU čl. 3 st. (3), last sentence: 'Ugovorom ili drugim pojedinačnim aktima, primjenjuje se za uposlenika najpovoljnije pravo.' It stands in the lower act (FBiH Zakon o radu
  čl. 141 st. 1: an agreement regulates rights 'u skladu sa zakonom i drugim propisima').
  Here the agreement gives the officer something else, not simply more: pay raised by 30 or 40 % against one and a half hours free. Nobody is named who says which is more favourable. The clause is encoded as
  `overrides`, without effect across ranks; read as making the agreement give way to an officer who is better served by pay, it would remove the case (`no_collision_if_pay_preferred`).
* ZPS čl. 97: 'Zakon o radu Županije Zapadnohercegovačke, ostali zakoni i kolektivni ugovori … primjenjuju se na policijske službenike i kadete ukoliko nije drugačije određeno
  ovim Zakonom.' It names the law as the norm to apply, as the hierarchy does, and does not cure the lower rule. An inference: read as an exception that takes such cases out of
  the agreement, nothing is left (`not_genuine_if_excluded`).

**Time.** KU is in force from 11. 9. 2024 (čl. 67) for 24 months (čl. 62 st. (1)). The pay law 14/26 (čl. 35 a), 37) ends the pay provisions of ZPS that it regulates otherwise on
1. 6. 2026. Both dates are in the norms' `scope`. The further 90 days of čl. 62 st. (2) and the extension of 2026 (16/26, known from the press only) lie after the shared time and are not modelled.

**How čl. 35 st. (4) is read** (inferences; the other readings are controls).
* 'Daje se' is an order, set against 'isplaćuje se' for the first 16 hours. 'Sukladno stavku (2)' brings in the ratio, and the choice of st. (2) ('može koristiti') is for the hours that are otherwise paid. If the
  choice reached the hours beyond 16 too, nothing would collide (`no_collision_if_officer_chooses`).
* The free time replaces the pay ('umjesto', st. (2)). If both were given, both acts would be honoured (`no_collision_if_both_given`).
* ZPS čl. 90 orders the increase for all overtime. If free hours could take its place, as čl. 99 st. 5 allows for other work, nothing would collide (`no_collision_if_law_allows_free_time`).

Conduct: how the overtime of one month is settled: the hours paid with the increase, and the free time given. The rate itself is BIH-2523.
-/

namespace BihLaw.Findings.Bih2524

open BihLaw BihLaw.Patterns

def agreementAct : String := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def lawAct : String := "Zakon o policijskim službenicima Županije Zapadnohercegovačke"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := lawAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25", article }

/-- The overtime of a police officer in one month. -/
structure OvertimeMonth where
  /-- hours of overtime ordered and worked in the month (KU čl. 35 st. (1), ZPS čl. 100) -/
  hours : Nat
  /-- a day of the month, as `YYYYMMDD` -/
  date : Nat
  /-- the officer asks for pay and is better served by it -/
  wantsPay : Bool
  deriving Repr

/-- How the month's overtime is settled. -/
structure Settlement where
  /-- hours for which the increased basic salary is paid -/
  paidHours : Nat
  /-- free time given, in minutes -/
  freeMinutes : Nat
  deriving Repr, DecidableEq

/-- KU čl. 35 st. (4) with st. (2) (quoted above): up to 16 hours are paid; the rest gives free time, 90 minutes for each hour, in place of pay.

Conditions: overtime of a police officer (the situation type; čl. 1), in the 24 months of čl. 62 st. (1). -/
def agreement : Norm OvertimeMonth Settlement :=
  { source := agreementSource "čl. 35 st. 4"
    enacted := 20240911
    scope := fun m => 20240911 ≤ m.date ∧ m.date < 20260911
    overrides := fun src => src.act = lawAct
    deontic := .duty fun m c => c.paidHours = min m.hours 16 ∧ c.freeMinutes = 90 * (m.hours - 16) }

theorem agreement_applies (m : OvertimeMonth) (h : 20240911 ≤ m.date ∧ m.date < 20260911) : agreement.applies m :=
  Norm.applies_of_no_exceptions rfl h

/-- ZPS čl. 90 (quoted above): the basic salary is increased for every hour of overtime.

Conditions: overtime of a police officer (the situation type), before the day the pay law 14/26 applies (its čl. 35 a), 37). -/
def law : Norm OvertimeMonth Settlement :=
  { source := lawSource "čl. 90"
    enacted := 20070707
    scope := fun m => m.date < 20260601
    deontic := .duty fun m c => c.paidHours = m.hours }

theorem law_applies (m : OvertimeMonth) (h : m.date < 20260601) : law.applies m := Norm.applies_of_no_exceptions rfl h

/-- Every month with more than 16 hours of overtime is a case, in the time both rules share. -/
theorem collide_beyond_16 (m : OvertimeMonth) (h₁ : 16 < m.hours) (h₂ : 20240911 ≤ m.date) (h₃ : m.date < 20260601) : Collide agreement law m := by
  refine ⟨agreement_applies m ⟨h₂, by omega⟩, law_applies m h₃, ?_⟩
  intro c ⟨⟨hp, _⟩, hl⟩
  have hl' : c.paidHours = m.hours := hl
  omega

/-- Twenty hours of overtime in October 2025, four on each of five days; the officer asks to be paid for all. -/
def witness : OvertimeMonth := { hours := 20, date := 20251015, wantsPay := true }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Twenty hours of overtime in a month: the law orders the increased salary for all twenty, the agreement for sixteen, and six hours free for the other four. The agreement stands below the law, so no
reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_beyond_16 witness (by decide) (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies witness (by decide)) (agreement_applies witness (by decide))).2

/-- Control, the other reading of ZPS čl. 97: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm OvertimeMonth Settlement :=
  { agreement with exceptions := [{ source := lawSource "čl. 97", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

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

theorem no_collision_if_officer_chooses (m : OvertimeMonth) : ¬ Collide agreementChoice law m :=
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

/-- The agreement with its čl. 3 st. (3) read as giving way to the law for an officer who is better served by pay. -/
def agreementFavourable : Norm OvertimeMonth Settlement :=
  { agreement with exceptions := [{ source := agreementSource "čl. 3 st. 3", holds := fun m => m.wantsPay = true }] }

theorem no_collision_if_pay_preferred (m : OvertimeMonth) (h : m.wantsPay = true) : ¬ Collide agreementFavourable law m :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih2524
