import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1303 (rejected): the bylaw on the competition for heads of independent administrations, due within 30 days 'od dana stupanja na snagu ovog Zakona'; the law that wrote the duty gave three months for its bylaws

Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine Županije
Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13; amendments applied in `corpus/`), čl. 16a st. 3, inserted by 8/13: the commission carries out
the competition 'u skladu s podzakonskim propisom kojeg će donijeti Vlada Županije u roku od 30 dana od dana stupanja na snagu ovog
Zakona.' Formalized in MH-989.

Counted from the act's own entry into force (čl. 88: the eighth day after publication on 10 November 2008, so 18 November 2008) the 30 days
ended on 18 December 2008; čl. 16a exists since 7 May 2013.

**Why the finding is rejected.** The candidate did not weigh a final article of 8/13 itself, which the act's `meta.json` notes record.
8/13 čl. 17 st. 1: 'Vlada Županije i županijska tijela uprave koji su ovim Zakonom ovlašteni za donošenje podzakonskih propisa, dužni su
te propise donijeti odnosno postojeće uskladiti u roku od tri mjeseca od dana stupanja na snagu ovog Zakona.' In 8/13's own final
articles 'ovaj Zakon' is 8/13, in force on 7 May 2013 (its čl. 18). The bylaw of čl. 16a st. 3 is one 8/13 empowers the Government to
adopt. So the law that wrote the duty gave it a period, to 7 August 2013, in which it could be met (`meetable`). BIH-0861 was rejected on
the same ground (39/20 čl. 12). If the 30 days are counted from 8/13, as the legislature evidently meant, the duty can be met too
(`amendingLaw_meetable`).

**What the rejection rests on.** That čl. 17 st. 1 covers the bylaw of čl. 16a although that article has a period of its own. By the 30 days
counted from 2008 alone no day complies (`own_period_impossible`); what is left is a slip in the wording, not a duty nobody could meet.
-/

namespace BihLaw.Findings.Bih1303

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths)

/-- 16/08: published 10 November 2008, in force on the eighth day (čl. 88). -/
def inForce16 : Date := Date.addDays ⟨2008, 11, 10⟩ 8
theorem inForce16_eq : inForce16 = ⟨2008, 11, 18⟩ := by decide +kernel

/-- 8/13: published 29 April 2013, in force on the eighth day (its čl. 18). -/
def inForce8 : Date := Date.addDays ⟨2013, 4, 29⟩ 8
theorem inForce8_eq : inForce8 = ⟨2013, 5, 7⟩ := by decide +kernel

/-- 8/12 was published on 23 April 2012. 8/13 amends the law as 8/12 left it and cites 8/12, so it was adopted later. -/
def published812 : Date := ⟨2012, 4, 23⟩

/-- Where the period for the bylaw is taken from. -/
inductive Period where
  /-- čl. 16a st. 3, 'ovog Zakona' read as the act: 30 days from 18 November 2008 -/
  | ownFromAct
  /-- čl. 16a st. 3, read as 8/13: 30 days from 7 May 2013 -/
  | ownFromAmendingLaw
  /-- 8/13 čl. 17 st. 1: three months from 7 May 2013 -/
  | art17

def deadline : Period → Date
  | .ownFromAct => inForce16.addDays 30
  | .ownFromAmendingLaw => inForce8.addDays 30
  | .art17 => plusMonths inForce8 3

theorem deadline_ownFromAct : deadline .ownFromAct = ⟨2008, 12, 18⟩ := by decide +kernel
theorem deadline_ownFromAmendingLaw : deadline .ownFromAmendingLaw = ⟨2013, 6, 6⟩ := by decide +kernel
theorem deadline_art17 : deadline .art17 = ⟨2013, 8, 7⟩ := by decide +kernel

/-- The Government of the canton on a day. -/
structure Situation where
  day : Date

def src : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article := "čl. 16a st. 3" }

/-- Čl. 16a st. 3 (quoted above) with the period of `p`. Condition: a day on which it is in force. Complying (conduct: the day the bylaw
is adopted): a calendar day not after the last day of the period, and not before 8/12 was published, since the bylaw's legal basis was
adopted only after that. -/
def adoptAt (p : Period) : Norm Situation Date :=
  { source := src
    enacted := 20130507
    scope := fun s => inForce8 ≤ s.day
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline p ∧ published812 ≤ d }

/-- The rejection: with the period 8/13 čl. 17 st. 1 gives, the duty can be met wherever it governs (adoption on 1 June 2013). -/
theorem meetable : ¬ ImpossibleDuty (adoptAt .art17) :=
  not_impossibleDuty_of_meetable (n := adoptAt .art17) rfl
    fun _ _ => ⟨⟨2013, 6, 1⟩, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- So it can with 30 days from 8/13's entry into force. -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .ownFromAmendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .ownFromAmendingLaw) rfl
    fun _ _ => ⟨⟨2013, 6, 1⟩, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- By the 30 days counted from 2008 alone no day would comply. -/
theorem own_period_impossible : ImpossibleDuty (adoptAt .ownFromAct) := by
  refine (impossibleDuty_iff (n := adoptAt .ownFromAct) rfl).2
    ⟨⟨⟨2013, 5, 7⟩⟩, Norm.applies_of_no_exceptions rfl (by simp only [adoptAt]; decide +kernel), ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .ownFromAct) (b := published812) (by decide +kernel) ⟨h1, h2⟩

end BihLaw.Findings.Bih1303
