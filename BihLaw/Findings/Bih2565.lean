import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2565: standby in the ŽZH interior ministry: 1,20 KM an hour (KU čl. 37 st. (6)) vs the basic salary for the time, increased (PL čl. 27 st. (1))

Formalized in MH-1900.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine ŽZH 20/24; "KU"), čl. 37 st. (6): 'Za obavljenu pripravu za rad (pasivno dežurstvo)
djelatniku se isplaćuje dodatak na plaću u iznosu od 1,20 KM za svaki ostvareni sat priprave za rad ili pasivnog dežurstva, a maksimalno do 105 KM tjedno.'

Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (Narodne novine ŽZH 14/26; "PL"), čl. 27:
* st. (1): '… i za vrijeme pripravnosti za rad, državni službenik i namještenik ima pravo na naknadu osnovne plaće, razmjerno vremenu trajanja tog rada, uvećanom za postotak utvrđen propisom Vlade.'
* st. (3): the compensation is reckoned from the basic salary without the part for years of service.

Uredba o utvrđivanju naknade za pripravnost za rad … (Narodne novine ŽZH 17/26), čl. 3 st. (1), applied from 1. 7. 2026 (čl. 7): 'naknada u iznosu od 1,50 KM (neto iznos) za svaki ostvareni sat
pripravnosti za rad, s tim da ukupni mjesečni iznos naknade ne može biti veći od 300,00 KM (neto iznos)'.

**How PL čl. 27 st. (1) is read.** Its words give the basic salary for the time ('naknadu osnovne plaće, razmjerno vremenu') and add a percentage ('uvećanom za postotak'). This is an inference, with two
other readings. If only a percentage of the basic salary were due, the two could agree for some salary and percentage (`agree_if_percentage_only`). If the law left the whole amount to the
Government, as the Government's own fixed sum suggests, the law itself would fix nothing to collide with (`no_collision_if_amount_left_open`). Even then the sum of the decree and that of the
agreement differ for every hour of a week (`decree_differs`).

**Priority.** An agreement regulates rights 'sukladno zakonu i drugim propisima' (ŽZH Zakon o radu čl. 140 st. 1), so it stands below the law. KU čl. 3 st. (3), last sentence ('primjenjuje se za
uposlenika najpovoljnije pravo'), stands in the lower act: it is encoded as `overrides`, without effect across ranks. KU čl. 64 st. (3) only obliges the parties to negotiate once new pay laws are in force.

**Time.** KU is in force from 11. 9. 2024 (čl. 67) for 24 months (čl. 62 st. (1)); the further 90 days of st. (2) are not modelled. PL applies from 1. 6. 2026 (čl. 60). Both dates are in the norms' `scope`.
The amendment of KU published in 16/26 could not be read. The press reports that KU's provisions on the same matters cease once the canton's pay laws apply. If its words say so from
1. 6. 2026, no day is left that both norms govern (`no_collision_if_ended`). The theorem is about the two texts that were read.

Conduct: the amount paid for one week's standby, in fening.
-/

namespace BihLaw.Findings.Bih2565

open BihLaw

def agreementAct : String := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def lawAct : String := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := lawAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- The standby of a civil servant or employee of the ministry in one week. -/
structure Standby where
  /-- hours of standby -/
  hours : Nat
  /-- the basic salary for one hour, without the part for years of service, in fening (PL čl. 6, 27 st. (3)) -/
  hourlyBase : Nat
  /-- the percentage the Government's act adds (PL čl. 27 st. (1)) -/
  percent : Nat
  /-- the day, as `YYYYMMDD` -/
  date : Nat
  deriving Repr

/-- KU čl. 37 st. (6) (quoted above): 120 fening for each hour, at most 10500 a week.

Conditions: standby done, within the time of the agreement. -/
def agreement : Norm Standby Nat :=
  { source := agreementSource "čl. 37 st. 6"
    enacted := 20240911
    scope := fun m => 20240911 ≤ m.date ∧ m.date < 20260911
    overrides := fun src => src.act = lawAct
    deontic := .duty fun m paid => paid = min (120 * m.hours) 10500 }

theorem agreement_applies (m : Standby) (h : 20240911 ≤ m.date ∧ m.date < 20260911) : agreement.applies m :=
  Norm.applies_of_no_exceptions rfl h

/-- PL čl. 27 st. (1) (quoted above): the basic salary for the hours of standby, increased by the percentage.

Conditions: standby of a civil servant or employee (the situation type), from the day the law applies (čl. 60). -/
def law : Norm Standby Nat :=
  { source := lawSource "čl. 27 st. 1"
    enacted := 20260618
    scope := fun m => 20260601 ≤ m.date
    deontic := .duty fun m paid => 100 * paid = m.hours * m.hourlyBase * (100 + m.percent) }

theorem law_applies (m : Standby) (h : 20260601 ≤ m.date) : law.applies m := Norm.applies_of_no_exceptions rfl h

/-- Every standby is a case where an hour of the basic salary is more than 1,20 KM, whatever the percentage. -/
theorem collide_above_120 (m : Standby) (hh : 0 < m.hours) (hb : 120 < m.hourlyBase) (h₁ : 20260601 ≤ m.date) (h₂ : m.date < 20260911) :
    Collide agreement law m := by
  refine ⟨agreement_applies m ⟨by omega, h₂⟩, law_applies m h₁, ?_⟩
  intro paid ⟨ha, hl⟩
  have ha' : paid = min (120 * m.hours) 10500 := ha
  have hl' : 100 * paid = m.hours * m.hourlyBase * (100 + m.percent) := hl
  have h₃ : m.hours * 121 ≤ m.hours * m.hourlyBase := Nat.mul_le_mul_left _ hb
  have h₄ : m.hours * m.hourlyBase * 100 ≤ m.hours * m.hourlyBase * (100 + m.percent) := Nat.mul_le_mul_left _ (by omega)
  omega

/-- Ten hours on a Saturday in August 2026; 14 KM of basic salary an hour (the lowest civil servant's grade: 680,00 KM times 3,70 is 2.516 KM gross a month); no percentage is assumed. -/
def witness : Standby := { hours := 10, hourlyBase := 1400, percent := 0, date := 20260808 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Ten hours of standby in August 2026: 12 KM by the agreement, at least 140 KM by the law. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_above_120 witness (by decide) (by decide) (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies witness (by decide)) (agreement_applies witness (by decide))).2

/-- The law read as giving only a percentage of the basic salary. -/
def lawPercentageOnly : Norm Standby Nat :=
  { law with deontic := .duty fun m paid => 100 * paid = m.hours * m.hourlyBase * m.percent }

/-- Control: on that reading the two can agree, here with 12 KM an hour and ten per cent. -/
theorem agree_if_percentage_only : ¬ Collide agreement lawPercentageOnly { hours := 10, hourlyBase := 1200, percent := 10, date := 20260808 } :=
  fun hc => hc.2.2 1200 ⟨by decide, by decide⟩

/-- The law read as leaving the amount to the Government altogether. -/
def lawAmountLeftOpen : Norm Standby Nat :=
  { law with deontic := .duty fun _ _ => True }

theorem no_collision_if_amount_left_open (m : Standby) : ¬ Collide agreement lawAmountLeftOpen m :=
  fun hc => hc.2.2 _ ⟨rfl, trivial⟩

/-- The Government's 1,50 KM an hour and the agreement's 1,20 KM never give the same amount for a week below the decree's ceiling (at most 200 hours). -/
theorem decree_differs (hours : Nat) (h : 0 < hours) : min (150 * hours) 30000 ≠ min (120 * hours) 10500 := by
  omega

/-- KU as it would stand if the unread amendment (16/26) ended the provision on the day the pay law applies. -/
def agreementEnded : Norm Standby Nat :=
  { agreement with scope := fun m => 20240911 ≤ m.date ∧ m.date < 20260601 }

theorem no_collision_if_ended (m : Standby) : ¬ Collide agreementEnded law m := by
  intro ⟨ha, hl, _⟩
  have h₁ : m.date < 20260601 := ha.1.2
  have h₂ : 20260601 ≤ m.date := hl.1
  omega

end BihLaw.Findings.Bih2565
