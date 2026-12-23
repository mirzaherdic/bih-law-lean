import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0718: the rulebook on the special-purpose cash fund, due within six months of 5 October 2018 (Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona čl. 84 st. 2 tač. a), a duty čl. 90 now applies only from 1 January 2022: no impossible duty

Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19,
21/20, 10/21, 8/23; amendments applied in `corpus/`). Formalized in MH-752. **Rejected.**

The provisions.
* Čl. 84 st. 2: 'U roku od šest mjeseci od dana stupanja na snagu ovog zakona ministar će na prijedlog policijskog
  komesara donijeti: a) Pravilnik o uslovima, načinu i postupku korištenja odobrenih finansijskih sredstava iz člana 7.
  stav (4) ovog zakona'.
* Čl. 7 st. 4, the legal basis: 'Na prijedlog policijskog komesara, ministar pravilnikom propisuje uvjete, način i
  postupak korištenja odobrenih finansijskih sredstava …'.
* Čl. 90 as adopted (13/18): in force on the eighth day after publication (27 September 2018, so 5 October 2018), 'a
  primjenjivat će se od 01.01.2019. godine.', with no provision left out. The words 'izuzev odredbi članova 7., … i člana
  84. stav (2) tačka a), koje će se primjenjivati počev od 01.01.2020. godine' were added by 6/19 čl. 2 (published 20 May
  2019, in force the next day); 22/19 and 21/20 moved the day to 2021 and 2022.

**Why it is rejected.** On the literal reading (the one of BIH-0409, BIH-0410 and BIH-0517) the six months ended on 5
April 2019. In those findings the duty and its legal basis were *inserted after* the period had ended, so no day of
adoption could ever comply. Here both stood in the law from the start: čl. 7 st. 4 was in force from 5 October 2018 and,
under čl. 90 as then in force, applied from 1 January 2019. A rulebook adopted between 1 January and 5 April 2019
complied with the paragraph (`not_defect`). The later deferral moved the start of application after the end
of a period in which the duty could have been met. A minister who had adopted nothing by 2022 had missed a deadline;
that is true of every expired deadline and is no impossible duty.

6/19 applies 'od 01.01.2019', so its deferral reaches back. That does not make a rulebook adopted before it on a
provision in force and then applied one adopted without a basis.

**What the candidate assumed.** That the rulebook could not be adopted before 1 January 2022, when čl. 7 applies under
the present čl. 90. On that floor no day complies (`impossible_if_basis_from_2022`); the original čl. 90 refutes it.
-/

namespace BihLaw.Findings.Bih0718

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths)

/-- 13/18: published 27 September 2018, in force on the eighth day (čl. 90). -/
def inForce : Date := (⟨2018, 9, 27⟩ : Date).addDays 8
theorem inForce_eq : inForce = ⟨2018, 10, 5⟩ := by decide

/-- The last day of 'šest mjeseci od dana stupanja na snagu ovog zakona'. -/
def deadline : Date := plusMonths inForce 6
theorem deadline_eq : deadline = ⟨2019, 4, 5⟩ := by decide

/-- The start of application under čl. 90 as adopted, čl. 7 and čl. 84 included. -/
def appliedFrom : Date := ⟨2019, 1, 1⟩

/-- The start of application of čl. 7 and čl. 84 st. 2 tač. a under čl. 90 as 6/19, 22/19 and 21/20 left it. -/
def deferredTo : Date := ⟨2022, 1, 1⟩

/-- The minister on a day. -/
structure Situation where
  day : Date

/-- Čl. 84 st. 2 tač. a (quoted above), with `basisFrom` the first day on which a rulebook could rest on čl. 7 st. 4.

Conditions encoded: a day on which the item governs under the present čl. 90 (from 1 January 2022). Compliant (conduct:
the day of adoption): a calendar day no later than the last day of the six months and not before the legal basis. -/
def adoptFrom (basisFrom : Date) : Norm Situation Date :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
        gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23",
        article := "čl. 84 st. 2 tač. a" }
    scope := fun s => deferredTo ≤ s.day
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline ∧ basisFrom ≤ d }

/-- The duty with the basis čl. 7 st. 4 had: applied from 1 January 2019 under čl. 90 as adopted. The later of its two
possible first days (it was in force from 5 October 2018), so the harder one for compliance. -/
def rulebook : Norm Situation Date := adoptFrom appliedFrom

/-- The rejection: adoption on 1 March 2019 is within the six months and rests on a provision in force
and applied, so the duty is not impossible. -/
theorem not_defect : ¬ ImpossibleDuty rulebook :=
  not_impossibleDuty_of_meetable (n := rulebook) rfl
    fun _ _ => ⟨⟨2019, 3, 1⟩, by decide, by decide, by decide⟩

/-- What the candidate rested on: if no rulebook could rest on čl. 7 st. 4 before 1 January 2022, the duty would be
impossible on that day. -/
theorem impossible_if_basis_from_2022 : ImpossibleDuty (adoptFrom deferredTo) := by
  refine (impossibleDuty_iff (n := adoptFrom deferredTo) rfl).2
    ⟨⟨deferredTo⟩, ⟨show deferredTo ≤ deferredTo by decide, by simp [adoptFrom]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline) (b := deferredTo) (by decide) ⟨h1, h2⟩

end BihLaw.Findings.Bih0718
