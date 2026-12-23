import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0719: the rulebook on police officers' medical examinations due "u roku od tri mjeseca od stupanja na snagu ovog Zakona", a period that ended years before 14/13 wrote the duty

Zeničko-dobojski kanton, Zakon o policijskim službenicima Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog
kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25), čl. 133: "U roku od tri mjeseca od stupanja na snagu ovog Zakona
ministar će donijeti propise o: … r) zdravstvenim pregledima policijskih službenika (član 36a. stav (4))." ("ministar će
donijeti": the future tense of the transitional provisions states a duty.) The consolidated text does not mark which law
wrote which provision. The Zakon o izmjenama i dopunama Zakona o policijskim službenicima ZDK (Službene novine ZDK 14/13,
item 501; adopted by the Assembly on 17. 12. 2013, Broj: 01-02-26591/13; masthead 30. 12. 2013; read in the gazette in
MH-180 and again in MH-753) wrote what this finding rests on:
* čl. 49: "tačke i) i k) mijenjaju se i glase: …" and "iza tačke p) dodaje se nova tačka r)" (of čl. 133);
* čl. 50: "iza tačke b) dodaje se nova tačka c)" (of čl. 134);
* the provisions those items name: čl. 36a (its čl. 15, "Iza člana 36. dodaje se novi član 36a."), čl. 5 st. 4 (čl. 2),
  čl. 36 st. 7 (čl. 14), and čl. 10 st. 2, which it replaced (čl. 3).

It did not touch the lead-ins of čl. 133 and 134.

**The reading.** Inside the act, "ovaj Zakon" is the Zakon o policijskim službenicima ZDK of 8/06, whose entry into force
čl. 139 fixes ("osmog dana od dana objavljivanja"). Read so, the three months ran from 8/06's entry into force, the reading
of BIH-0410 and BIH-0517. 8/06 is a scan without a text layer and its date was not read; the act itself bounds it: čl. 126
st. 5 speaks of an appointment "do kojeg će doći nakon stupanja na snagu ovog Zakona, a prije 01.01.2007. godine", so the
act was in force before 1 January 2007. The proof uses nothing else about that day: complying is allowed within three
months of **any** day before 1 January 2007 (`WithinAct`), so it ends before 1 April 2007 at the latest. 14/13 was adopted
on 17 December 2013 and entered into force on the eighth day after publication (its čl. 51), 7 January 2014.

The other reading counts from 14/13's entry into force; each duty is then meetable (`amendingLaw_meetable`). It is
evidently what the legislature meant. The finding rests on the first reading, the text as consolidated, and says so.
-/

namespace BihLaw.Findings.Bih0719

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths)

/-- 14/13: adopted 17 December 2013, published 30 December 2013 (masthead), in force on the eighth day (its čl. 51). -/
def adopted14 : Date := ⟨2013, 12, 17⟩
def published14 : Date := ⟨2013, 12, 30⟩
def inForce14 : Date := published14.addDays 8
theorem inForce14_eq : inForce14 = ⟨2014, 1, 7⟩ := by decide +kernel

/-- `e` can be the day 8/06 entered into force, as far as čl. 126 st. 5 shows it: a calendar day before 1 January 2007. -/
def PossibleStart (e : Date) : Prop := e.Valid ∧ e < ⟨2007, 1, 1⟩

/-- `d` is no later than three months from the act's entry into force, for some day that can be it. -/
def WithinAct (d : Date) : Prop := ∃ e, PossibleStart e ∧ d ≤ plusMonths e 3

/-- The same period counted from 14/13's entry into force: to 7 April 2014. -/
def WithinAmendingLaw (d : Date) : Prop := d ≤ plusMonths inForce14 3

theorem deadline_amendingLaw : plusMonths inForce14 3 = ⟨2014, 4, 7⟩ := by decide +kernel

/-- The body a provision charges (the minister, čl. 133; the police commissioner, čl. 134) on a day. -/
structure Situation where
  /-- the addressee is the body the provision names -/
  addressee : Bool
  /-- the day of the situation -/
  day : Date
  /-- a regulation that already does what the item asks stands on that day (for items i, k and čl. 134 tač. c one could
  have been made under earlier wording) -/
  alreadyStands : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o policijskim službenicima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25",
    article }

/-- The duty of `article`, with the period `within`:
* čl. 133 tač. r) (minister; quoted above), on čl. 36a st. 4: "Pravilnik o zdravstvenim pregledima iz stavova (1) i (2)
  ovog člana donosi ministar na prijedlog policijskog komesara, uz konsultaciju sa Ministarstvom zdravstva …";
* čl. 133 tač. i) "uslovima i roku trajanja policijske uniforme (član 5. stav (4))" and tač. k) "etičkom kodeksu za
  policijske službenike (član 36. stav (7))" (minister);
* čl. 134 tač. c) ("U roku od tri mjeseca od stupanja na snagu ovog Zakona policijski komesar će donijeti propise o: … c)
  načinu vršenja policijskih dužnosti i ovlasti (član 10. stav (2)).").

Conditions encoded: the addressee is the body the provision names, on a day the item governs (from 14/13's entry into
force; it did not exist before). No exception is written elsewhere.

Complying (conduct: the day the regulation is adopted): nothing more is needed where one already stands; otherwise it is
adopted on a calendar day within the period, and not before the Assembly adopted 14/13: no regulation can be adopted on
a provision that is not yet a law's. The proposal and the consultation of čl. 36a st. 4 are left out, which only makes
complying easier. -/
def dutyAt (article : String) (within : Date → Prop) : Norm Situation Date :=
  { source := src article,
    enacted := 20140107,
    scope := fun s => s.addressee = true ∧ inForce14 ≤ s.day,
    deontic := .duty fun s d => s.alreadyStands = true ∨ (d.Valid ∧ within d ∧ adopted14 ≤ d) }

/-- čl. 133 tač. r on the reading the finding rests on. -/
def medicalRulebook : Norm Situation Date := dutyAt "čl. 133 tač. r" WithinAct

/-- The witness: the minister on 7 January 2014, when 14/13 enters into force, with no rulebook on the medical
examinations of police officers. -/
def witness : Situation := ⟨true, ⟨2014, 1, 7⟩, false⟩

/-- Whatever day before 1 January 2007 the act entered into force, three months from it ended before 14/13 was adopted. -/
theorem deadline_before {e : Date} (h : PossibleStart e) : plusMonths e 3 < adopted14 := by
  obtain ⟨⟨h1, h2, h3, h4⟩, hlt⟩ := h
  have := Date.daysIn_le e.year e.month
  rw [Date.lt_def] at hlt ⊢
  simp only [Date.key, plusMonths, adopted14] at hlt ⊢
  omega

/-- The witness falls under each item (the body named, on the day the item begins to govern, nothing adopted), and no day
is both within three months of 8/06's entry into force and after 14/13's adoption. -/
theorem impossible (article : String) : ImpossibleDuty (dutyAt article WithinAct) := by
  refine (impossibleDuty_iff (n := dutyAt article WithinAct) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [dutyAt]⟩, ?_⟩
  intro d hd
  rcases hd with hd | ⟨_, ⟨e, he, h1⟩, h2⟩
  · exact Bool.noConfusion hd
  · exact not_between (deadline_before he) ⟨h1, h2⟩

/-- BIH-0719: the minister's duty to adopt the rulebook on medical examinations cannot be met in its time limit. -/
theorem defect : ImpossibleDuty medicalRulebook := impossible _

theorem defect_i : ImpossibleDuty (dutyAt "čl. 133 tač. i" WithinAct) := impossible _

theorem defect_k : ImpossibleDuty (dutyAt "čl. 133 tač. k" WithinAct) := impossible _

theorem defect_134c : ImpossibleDuty (dutyAt "čl. 134 tač. c" WithinAct) := impossible _

/-- Control: counted from 14/13's entry into force, each duty can be met in every situation it governs (the regulation
adopted on 7 January 2014, for instance). -/
theorem amendingLaw_meetable (article : String) : ¬ ImpossibleDuty (dutyAt article WithinAmendingLaw) :=
  not_impossibleDuty_of_meetable (n := dutyAt article WithinAmendingLaw) rfl
    fun _ _ => ⟨inForce14, Or.inr ⟨by decide +kernel, by unfold WithinAmendingLaw; decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0719
