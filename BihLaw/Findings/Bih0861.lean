import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0861 (rejected): the regulation on criminal-intelligence work under a lead-in whose period ended in 2016; the law that added it gave nine months

Kanton Sarajevo, Zakon o unutrašnjim poslovima Kantona Sarajevo (Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20,
18/26; amendments applied in `corpus/`), čl. 94 st. 1: 'U roku od tri mjeseca od dana stupanja na snagu ovog zakona, ministar
će na prijedlog policijskog komesara donijeti slijedeće podzakonske propise: … f) propis iz člana 20. tačka c) ovog zakona.'
Formalized in MH-826.

Who wrote what. 39/20 čl. 11 added item f), and 39/20 čl. 4 the regulation's legal basis in čl. 20 tač. c ('što će ministar
bliže urediti posebnim propisom na prijedlog policijskog komesara'). Counted from the act's own entry into force (čl. 99: the
eighth day after publication on 7 January 2016, so 15 January 2016), the lead-in's period ended on 15 April 2016.

**Why the finding is rejected.** The candidate had not read the final articles of 39/20. Its čl. 12 ('Donošenje podzakonskih
akata', read in the Ministry's copy of the gazette page, a source of `meta.json`, whose notes record it) sets the period for
these very bylaws: 'U roku od devet mjeseci od dana stupanja na snagu ovog zakona uskladit će se ili donijeti novi podzakonski
akti čija je obaveza donošenja propisana u čl. 93. i 94. Zakona o unutrašnjim poslovima Kantona Sarajevo ("Službene novine
Kantona Sarajevo", br. 1/16, 26/19 i 31/19).' In 39/20 'ovaj zakon' is 39/20 itself, in force on 9 October 2020 (its čl. 14).
The law that wrote the duty thus gave it a period, to 9 July 2021, and in it the regulation could be adopted (`meetable`).
BIH-0409, BIH-0410 and BIH-0812 differ: no provision of the amending law was found there that sets a period for the duty.

**What the rejection rests on.** That čl. 12 covers item f). It speaks of the bylaws 'čija je obaveza donošenja propisana u
čl. 93. i 94.' and of adopting new ones; item f) is such a bylaw, added by the article just before it. The gazette numbers it
gives (without 39/20) are how an amending law names the act it amends. By the lead-in's period alone the duty would be
impossible (`leadIn_impossible`).
-/

namespace BihLaw.Findings.Bih0861

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths)

/-- 1/16: published 7 January 2016, in force on the eighth day (čl. 99). -/
def published1 : Date := ⟨2016, 1, 7⟩
def inForce1 : Date := published1.addDays 8
theorem inForce1_eq : inForce1 = ⟨2016, 1, 15⟩ := by decide

/-- 39/20: adopted 28 September 2020, published 1 October 2020, in force on the eighth day (`meta.json` notes). -/
def adopted39 : Date := ⟨2020, 9, 28⟩
def published39 : Date := ⟨2020, 10, 1⟩
def inForce39 : Date := published39.addDays 8
theorem inForce39_eq : inForce39 = ⟨2020, 10, 9⟩ := by decide

/-- The provision the period for the regulation is taken from. -/
inductive Period where
  /-- the lead-in of čl. 94 st. 1: three months from the act's entry into force -/
  | leadIn
  /-- 39/20 čl. 12: nine months from 39/20's entry into force -/
  | art12
  deriving DecidableEq

/-- The last day of the period, counted to the day of the same number in the last month. -/
def deadline : Period → Date
  | .leadIn => plusMonths inForce1 3
  | .art12 => plusMonths inForce39 9

theorem deadline_leadIn : deadline .leadIn = ⟨2016, 4, 15⟩ := by decide
theorem deadline_art12 : deadline .art12 = ⟨2021, 7, 9⟩ := by decide

/-- The minister of internal affairs of the canton on a day. -/
structure Situation where
  day : Date

def src : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o unutrašnjim poslovima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26", article := "čl. 94 st. 1 tač. f" }

/-- čl. 94 st. 1 tač. f (quoted above), with the period of either provision.

Conditions encoded: a day on which the item governs, from 39/20's entry into force (9 October 2020). The addressee is the
minister, with no further condition.

Complying (conduct: the day the regulation is adopted): a calendar day no later than the last day of the period, and not
before the Assembly adopted the regulation's legal basis (28 September 2020). -/
def adoptAt (p : Period) : Norm Situation Date :=
  { source := src
    enacted := 20201009
    scope := fun s => inForce39 ≤ s.day
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline p ∧ adopted39 ≤ d }

/-- The duty with the period 39/20 čl. 12 sets for the bylaws of čl. 94. -/
def regulation : Norm Situation Date := adoptAt .art12

/-- The rejection of BIH-0861: the duty can be met in every situation it governs (adoption on 1 March 2021, for instance). -/
theorem meetable : ¬ ImpossibleDuty regulation :=
  not_impossibleDuty_of_meetable (n := regulation) rfl
    fun _ _ => ⟨⟨2021, 3, 1⟩, by decide, by decide, by decide⟩

/-- What the rejection rests on: by the lead-in's period alone (to 15 April 2016) no day would comply. -/
theorem leadIn_impossible : ImpossibleDuty (adoptAt .leadIn) := by
  refine (impossibleDuty_iff (n := adoptAt .leadIn) rfl).2
    ⟨⟨⟨2020, 10, 9⟩⟩, ⟨by simp only [adoptAt]; decide, by simp [adoptAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .leadIn) (b := adopted39) (by decide) ⟨h1, h2⟩

end BihLaw.Findings.Bih0861
