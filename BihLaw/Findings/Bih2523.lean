import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2523: daytime overtime of a ŽZH police officer: 40 % (KU čl. 33 st. (1) f) vs 30 % between 7 and 22 hours (ZPS čl. 90 b)

Formalized in MH-1885.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine ŽZH 20/24; "KU"), čl. 33:
* st. (1): 'Osnovna plaća djelatnika, uvećat će se: a) 40% za rad noću između od 22.00 do 06.00 sati, … f) 40% za prekovremeni rad, …'
* st. (2): 'Gore navedeni dodaci međusobno se isključuju i primjenjuje se onaj koji je najpovoljniji za djelatnika osim naknade pod točkom j).'
* st. (3): 5 % more for work in shifts, not excluded by st. (1): another ground, which ZPS čl. 90 does not speak of; it only widens the gap and is left out of the conduct.

Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine ŽZH 8/07 to 2/25; "ZPS"), čl. 90: 'Osnovna plaća policijskoga službenika koji radi prekovremeno uvećat će se za:
a) 40% ukoliko je prekovremeni rad bio u razdoblju između 22,00 sata i 7,00 sati, b) 30% ukoliko je prekovremeni rad bio u razdoblju između 7,00 sati i 22,00 sata.'

**The two clauses**, as decided for BIH-1543 to 1546 (`docs/method/conflicts--pay-and-collective-agreements.md`).
* KU čl. 3 st. (3), last sentence: 'Ugovorom ili drugim pojedinačnim aktima, primjenjuje se za uposlenika najpovoljnije pravo.' It stands in the lower act (FBiH Zakon o radu
  čl. 141 st. 1: an agreement regulates rights 'u skladu sa zakonom i drugim propisima'). It is encoded as `overrides`; across
  ranks it has no effect.
* ZPS čl. 97: 'Zakon o radu Županije Zapadnohercegovačke, ostali zakoni i kolektivni ugovori … primjenjuju se na policijske službenike i kadete ukoliko nije drugačije određeno
  ovim Zakonom.' It names the law as the norm to apply, as the hierarchy does, and does not cure the lower rule. An inference: read as an exception that takes such cases out of
  the agreement, nothing is left (`not_genuine_if_excluded`).

**Time.** KU is in force from 11. 9. 2024 (čl. 67) for 24 months (čl. 62 st. (1)). The pay law 14/26 (čl. 35 a), 37) ends the pay provisions of ZPS that it regulates otherwise on
1. 6. 2026. Both dates are in the norms' `scope`. The further 90 days of čl. 62 st. (2) and the extension of 2026 (16/26, known from the press only) lie after the shared time and are not modelled.

**The law's percentages are fixed figures**, as decided for BIH-1546 on the same words: 'uvećat će se za' states the increase, and the chapter writes a limit where it means one ('do 30%', čl. 87, 88). As a minimum, nothing
collides (`compatible_if_minimum`). The Government's power to set 'iznose naknada iz Odjeljka 4.' (čl. 95) covers amounts the law leaves open, not a percentage it states.

Situation: one hour of overtime on a working day that is no weekly rest day or holiday and no 'izvanredni rad', within the 16 hours a month that KU pays for (čl. 35 st. (4); beyond them: BIH-2524).
Conduct: the increase paid for the overtime of that hour, in basis points of the basic salary for an hour.
-/

namespace BihLaw.Findings.Bih2523

open BihLaw BihLaw.Patterns

def agreementAct : String := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def lawAct : String := "Zakon o policijskim službenicima Županije Zapadnohercegovačke"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := lawAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25", article }

/-- An hour of paid overtime on an ordinary working day. -/
structure OvertimeHour where
  /-- the hour of the day at which it begins, 0 to 23 -/
  start : Fin 24
  /-- the day, as `YYYYMMDD` -/
  date : Nat
  deriving Repr

/-- ZPS čl. 90: 40 % between 22 and 7 hours, 30 % between 7 and 22 hours. -/
def lawRate (h : OvertimeHour) : Nat :=
  if 22 ≤ h.start.val ∨ h.start.val < 7 then 4000 else 3000

/-- KU čl. 33 st. (1) f, (2) (quoted above): 40 % at any hour; night work (item a) has the same rate and is not added.

Conditions: overtime of a police officer (the situation type; čl. 1), in the 24 months of čl. 62 st. (1). -/
def agreement : Norm OvertimeHour (Qty .basisPoint) :=
  { source := agreementSource "čl. 33 st. 1 tač. f"
    enacted := 20240911
    scope := fun h => 20240911 ≤ h.date ∧ h.date < 20260911
    overrides := fun src => src.act = lawAct
    deontic := exactly fun _ => ⟨4000⟩ }

theorem agreement_applies (h : OvertimeHour) (ht : 20240911 ≤ h.date ∧ h.date < 20260911) : agreement.applies h :=
  Norm.applies_of_no_exceptions rfl ht

/-- ZPS čl. 90 (quoted above).

Conditions: overtime of a police officer (the situation type), before the day the pay law 14/26 applies (its čl. 35 a), 37). -/
def law : Norm OvertimeHour (Qty .basisPoint) :=
  { source := lawSource "čl. 90"
    enacted := 20070707
    scope := fun h => h.date < 20260601
    deontic := exactly fun h => ⟨lawRate h⟩ }

theorem law_applies (h : OvertimeHour) (ht : h.date < 20260601) : law.applies h := Norm.applies_of_no_exceptions rfl ht

/-- Every hour of overtime between 7 and 22 is a case, in the time both rules share. -/
theorem collide_by_day (h : OvertimeHour) (h₁ : 7 ≤ h.start.val) (h₂ : h.start.val < 22) (h₃ : 20240911 ≤ h.date) (h₄ : h.date < 20260601) :
    Collide agreement law h := by
  refine ⟨agreement_applies h ⟨h₃, by omega⟩, law_applies h h₄, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show 4000 ≠ lawRate h
  unfold lawRate
  split <;> omega

/-- Overtime from 15 to 16 hours on a working Wednesday, 15. 10. 2025. -/
def witness : OvertimeHour := { start := 15, date := 20251015 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An hour of overtime from 15 to 16: the agreement raises the basic salary for it by 40 %, the law by 30 %. One amount is paid. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_by_day witness (by decide) (by decide) (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies witness (by decide)) (agreement_applies witness (by decide))).2

/-- Control, the other reading of ZPS čl. 97: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm OvertimeHour (Qty .basisPoint) :=
  { agreement with exceptions := [{ source := lawSource "čl. 97", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- Control: between 22 and 7 hours the two rates are the same. -/
theorem no_collision_at_night (h : OvertimeHour) (hn : 22 ≤ h.start.val ∨ h.start.val < 7) : ¬ Collide agreement law h := by
  intro ⟨_, _, hc⟩
  refine hc ⟨4000⟩ ⟨rfl, ?_⟩
  show (⟨4000⟩ : Qty .basisPoint) = ⟨lawRate h⟩
  unfold lawRate
  rw [if_pos hn]

/-- The law's percentages read as a minimum. -/
def lawMinimum : Norm OvertimeHour (Qty .basisPoint) :=
  { law with deontic := atLeast fun h => ⟨lawRate h⟩ }

/-- Control: against a minimum the agreement's increase never collides. -/
theorem compatible_if_minimum (h : OvertimeHour) : ¬ Collide agreement lawMinimum h := by
  intro ⟨_, _, hc⟩
  refine hc ⟨4000⟩ ⟨rfl, ?_⟩
  show lawRate h ≤ 4000
  unfold lawRate
  split <;> omega

end BihLaw.Findings.Bih2523
