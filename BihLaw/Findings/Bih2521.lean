import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2521: seniority increase of a ŽZH police officer: each started year, increased duration counted (KU čl. 30) vs each full year (ZPS čl. 86 item 2)

Formalized in MH-1885.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine ŽZH 20/24; "KU"):
* čl. 1 st. (1): it covers 'policijskih službenika, državnih službenika i namještenika', together 'djelatnici'.
* čl. 30: '(1) Obvezni sastavni dio plaće čini uvećanje iznosa iz članka 28. ovog Kolektivnog ugovora za 0,5% za svaku započetu godinu radnog staža djelatnika, do maksimalno 20%.
  (2) Djelatnicima ministarstva u minuli rad uračunava se i ostvareni beneficirani radni staž.'

Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine ŽZH 8/07 to 2/25; "ZPS"):
* čl. 86 item 2: 'radni staž: plaća se uvećava za 0,5% za svaku punu godinu radnoga staža, s tim da ukupno povećanje ne može biti veće od 20%.'
* čl. 104: 'svakih 12 mjeseci provedenih na dužnosti računa kao 16 mjeseci staža osiguranja.'

**The two clauses**, as decided for BIH-1543 to 1546 (`docs/method/conflicts--pay-and-collective-agreements.md`).
* KU čl. 3 st. (3), last sentence: 'Ugovorom ili drugim pojedinačnim aktima, primjenjuje se za uposlenika najpovoljnije pravo.' It stands in the lower act (FBiH Zakon o radu
  čl. 141 st. 1: an agreement regulates rights 'u skladu sa zakonom i drugim propisima'). It is encoded as `overrides`; across
  ranks it has no effect.
* ZPS čl. 97: 'Zakon o radu Županije Zapadnohercegovačke, ostali zakoni i kolektivni ugovori … primjenjuju se na policijske službenike i kadete ukoliko nije drugačije određeno
  ovim Zakonom.' It names the law as the norm to apply, as the hierarchy does, and does not cure the lower rule. An inference: read as an exception that takes such cases out of
  the agreement, nothing is left (`not_genuine_if_excluded`).

**Time.** KU is in force from 11. 9. 2024 (čl. 67) for 24 months (čl. 62 st. (1)). The pay law 14/26 (čl. 35 a), 37) ends the pay provisions of ZPS that it regulates otherwise on
1. 6. 2026. Both dates are in the norms' `scope`. The further 90 days of čl. 62 st. (2) and the extension of 2026 (16/26, known from the press only) lie after the shared time and are not modelled.

**Readings of the law.**
* The 0,5 % is a figure: 'uvećava se za', with a limit only for the total. As a minimum, nothing collides (`compatible_if_minimum`).
* 'radni staž' in ZPS is calendar service: čl. 104 gives increased duration to 'staž osiguranja' only. The conflict does not rest on this: the witness collides also if the law counts increased
  duration (`collide_if_law_counts_increase`), and if the agreement did not (`collide_without_increase`).

Conduct: the seniority increase paid, in basis points of the salary it is counted on. KU counts it on the basic salary (čl. 28), ZPS on 'plaća'; the percentages are compared, as in BIH-1543, for an officer without supplements.
-/

namespace BihLaw.Findings.Bih2521

open BihLaw BihLaw.Patterns

def agreementAct : String := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def lawAct : String := "Zakon o policijskim službenicima Županije Zapadnohercegovačke"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := lawAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25", article }

/-- A police officer of the canton and a month's salary for work on `date`. -/
structure Officer where
  /-- completed months on police duty ('mjeseci provedenih na dužnosti', ZPS čl. 104) -/
  policeMonths : Nat
  /-- completed months of other service, counted as they are -/
  otherMonths : Nat
  /-- the day of the work paid for, as `YYYYMMDD` -/
  date : Nat
  deriving Repr

/-- 'puna godina radnoga staža': calendar service. -/
def fullYears (o : Officer) : Nat := (o.policeMonths + o.otherMonths) / 12

/-- Service with increased duration, in thirds of a month: 12 months on duty count as 16 (ZPS čl. 104), so one counts as 4/3. -/
def increasedThirds (o : Officer) : Nat := 4 * o.policeMonths + 3 * o.otherMonths

/-- KU čl. 30: 'započeta godina', with 'beneficirani radni staž' counted in (st. (2)). A year has 36 thirds of a month. -/
def startedYears (o : Officer) : Nat := (increasedThirds o + 35) / 36

/-- Whoever has been on duty has always started more years than are full. -/
theorem full_lt_started (o : Officer) (h : 1 ≤ o.policeMonths) : fullYears o < startedYears o := by
  unfold fullYears startedYears increasedThirds
  omega

/-- KU čl. 30 (quoted above): 0,5 % for each started year, increased duration counted, at most 20 %.

Conditions: a police officer of the canton (the situation type; čl. 1), work in the 24 months of čl. 62 st. (1). -/
def agreement : Norm Officer (Qty .basisPoint) :=
  { source := agreementSource "čl. 30 st. 1–2"
    enacted := 20240911
    scope := fun o => 20240911 ≤ o.date ∧ o.date < 20260911
    overrides := fun src => src.act = lawAct
    deontic := exactly fun o => ⟨min (50 * startedYears o) 2000⟩ }

theorem agreement_applies (o : Officer) (h : 20240911 ≤ o.date ∧ o.date < 20260911) : agreement.applies o :=
  Norm.applies_of_no_exceptions rfl h

/-- ZPS čl. 86 item 2 (quoted above): 0,5 % for each full year, at most 20 %.

Conditions: a police officer of the canton (the situation type), work before the day the pay law 14/26 applies (its čl. 35 a), 37). -/
def law : Norm Officer (Qty .basisPoint) :=
  { source := lawSource "čl. 86 st. 1 tač. 2"
    enacted := 20070707
    scope := fun o => o.date < 20260601
    deontic := exactly fun o => ⟨min (50 * fullYears o) 2000⟩ }

theorem law_applies (o : Officer) (h : o.date < 20260601) : law.applies o := Norm.applies_of_no_exceptions rfl h

/-- Nine and a half years, all of them on duty, paid for October 2025: 9 full years; 152 months with increased duration, so the 13th year is begun. -/
def witness : Officer := { policeMonths := 114, otherMonths := 0, date := 20251015 }

/-- Every officer who has been on duty and has under 40 full years is a case, in the time both rules share. -/
theorem collide_of_duty (o : Officer) (h₁ : 1 ≤ o.policeMonths) (h₂ : fullYears o < 40) (h₃ : 20240911 ≤ o.date) (h₄ : o.date < 20260601) :
    Collide agreement law o := by
  refine ⟨agreement_applies o ⟨h₃, by omega⟩, law_applies o h₄, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (50 * startedYears o) 2000 ≠ min (50 * fullYears o) 2000
  have := full_lt_started o h₁
  omega

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An officer with nine and a half years on duty, paid for October 2025: the agreement orders 6,5 % (13 started years), the law 4,5 % (9 full years). One salary is paid. The agreement
stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_duty witness (by decide) (by decide) (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies witness (by decide)) (agreement_applies witness (by decide))).2

/-- Control, the other reading of ZPS čl. 97: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm Officer (Qty .basisPoint) :=
  { agreement with exceptions := [{ source := lawSource "čl. 97", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- The law with increased duration counted in 'radni staž'. -/
def lawIncreased : Norm Officer (Qty .basisPoint) :=
  { law with deontic := exactly fun o => ⟨min (50 * (increasedThirds o / 36)) 2000⟩ }

/-- 13 started years against 12 full ones: 6,5 % and 6 %. -/
theorem collide_if_law_counts_increase : Collide agreement lawIncreased witness :=
  ⟨agreement_applies witness (by decide), Norm.applies_of_no_exceptions rfl (by decide : witness.date < 20260601), clash_exactly (by decide)⟩

/-- The agreement's st. (1) alone, without the increased duration of st. (2). -/
def agreementCalendar : Norm Officer (Qty .basisPoint) :=
  { agreement with deontic := exactly fun o => ⟨min (50 * ((o.policeMonths + o.otherMonths + 11) / 12)) 2000⟩ }

/-- 10 started years against 9 full ones: 5 % and 4,5 %. -/
theorem collide_without_increase : Collide agreementCalendar law witness :=
  ⟨Norm.applies_of_no_exceptions rfl (by decide : 20240911 ≤ witness.date ∧ witness.date < 20260911), law_applies witness (by decide), clash_exactly (by decide)⟩

/-- The law's rate read as a minimum, with its ceiling. -/
def lawMinimum : Norm Officer (Qty .basisPoint) :=
  { law with deontic := within (fun o => ⟨min (50 * fullYears o) 2000⟩) (fun _ => ⟨2000⟩) }

/-- Control: on that reading the agreement's increase honours both. -/
theorem compatible_if_minimum (o : Officer) : ¬ Collide agreement lawMinimum o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨min (50 * startedYears o) 2000⟩ ⟨rfl, ?_, ?_⟩
  · show min (50 * fullYears o) 2000 ≤ min (50 * startedYears o) 2000
    unfold fullYears startedYears increasedThirds
    omega
  · show min (50 * startedYears o) 2000 ≤ 2000
    omega

/-- Control: from 1. 6. 2026 the law's rule no longer applies, so nothing collides. -/
theorem no_collision_after_pay_law (o : Officer) (h : 20260601 ≤ o.date) : ¬ Collide agreement law o := by
  intro hc
  have : o.date < 20260601 := hc.2.1.1
  omega

end BihLaw.Findings.Bih2521
