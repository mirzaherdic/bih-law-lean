import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0558, cross-check (MH-607)

Second formalization, written without reading `BihLaw.Findings.Bih0558` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-607, the text in
`corpus/canton-posavski/zakon-o-srednjem-skolstvu/` (the consolidated text 12/19 with 18/21, 11/22 and 7/24
applied by the project; not an official consolidation, see its `meta.json`) and the gazette issues read for
this check (Narodne novine Županije Posavske 3/04 and 7/24, from the Proton Drive share in `meta.json`).

**The texts** (Zakon o srednjem školstvu, Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22,
7/24):

* čl. 4a st. 2, inserted by 7/24 čl. 5 (the whole article 4a is written into the act: "Iza članka 4. dodaje se novi
  članak 4a. koji glasi: …"): "Pravilnik o prepoznavanju, prevenciji i zaštiti od diskriminacije u srednjoj školi i
  Pravilnik o postupanju srednje škole u slučaju nasilja, Ministarstvo dužno je donijeti u roku od šest mjeseci od
  dana stupanja na snagu ovoga Zakona." No exception is written to it anywhere in the act.
* čl. 2a st. 1 (as amended by 7/24 čl. 2) defines the addressee: "Ministarstva prosvjete, znanosti, kulture i sporta
  Županije Posavske (u daljnjem tekstu: Ministarstvo)".
* čl. 92: "Ovaj Zakon stupa na snagu osmog dana od dana objave u „Narodnim novinama Županije Posavske“."
  čl. 91: "Danom stupanja na snagu ovog Zakona prestaje vrijediti Zakon o srednjem školstvu (… broj 1/98 i 7/99)":
  the act's own "stupanja na snagu ovog Zakona" is the day the 2004 law replaced the 1998 law.
* čl. 93: "Prečišćeni Zakon o srednjem školstvu obuhvaća: a) Zakon o srednjem školstvu (… broj: 3/04), …".
* čl. 94: "Prečišćeni tekst … primjenjuje se od dana objave …, a važnost njegovih odredbi utvrđena je u zakonima
  koji su obuhvaćeni prečišćenim tekstom": the consolidated text does not enter into force anew; its provisions'
  force is that of the laws it consolidates.

**Dates, as read.**

* Issue 3/04 (`2000-2009/2004/Broj 3-04.doc`, read with `scripts/corpus/doc_text.py`): masthead "Godina 9 Broj 3
  Orašje, 27. travnja 2004. godine"; it prints the Zakon o srednjem školstvu (adopted at Domaljevac on 24.04.2004)
  with "Ovaj Zakon stupa na snagu osmog dana od dana objave …". In force on 5 May 2004 (`inForce3_04_eq`).
* Six months from 5 May 2004 end on 5 November 2004 (`periodEnd_eq`: the same day number six months on).
* Issue 7/24 (`2024/Narodne novine ŽP br. 7.pdf`): masthead "Orašje, 31. svibnja 2024. godine"; the Zakon o
  izmjenama i dopunama Zakona o srednjem školstvu adopted by the Assembly "na XIV. redovitoj sjednici održanoj dana
  21.5.2024."; its čl. 30: "Ovaj Zakon stupa na snagu narednog dana od dana objave …": 1 June 2024 (`dutyStart_eq`).
  7/24 sets no period of its own for the rulebooks: its 30 articles amend the act, and čl. 30 is the only one that
  is not an amendment.

**What complying means.** For each of the two rulebooks: it is already adopted and in force on the situation's day
(`discrimRulebook`, `violenceRulebook`, read generously: any such rulebook counts, whenever adopted), or the
Ministry adopts it (`adoptsDiscrim`, `adoptsViolence`) on a day no earlier than the situation's day and no later
than the end of the period. Conduct cannot be dated before the situation it is chosen in.

**The situation class.** The Ministry (the addressee named in st. 2, čl. 2a) on the day čl. 4a begins to govern,
1 June 2024, with at least one of the two rulebooks not adopted. The witness is the claim's: 1 June 2024, neither
adopted. The situation is taken on the day the duty arises: on a later day after the period's end every unmet
duty with a time limit is unmeetable (a breach, not a defect of the text), so later days would prove nothing.

**The defect.** The period ended on 5 November 2004; the duty governs only from 1 June 2024 (`defect`); any period
end before that day gives the same (`impossible_of_periodEnd`), so it holds also when the period is counted from the
consolidated text 12/19 (published 15 November 2019, meta.json; even from the eighth day after it the six months end
on 23 May 2020, `consolidated_reading_impossible`).

**Reading.** čl. 4a is an article *of the act*: 7/24 writes it into the act as "novi članak 4a.", and it does not
keep it as a provision of the amending law. "Ovoga Zakona" in an article of the act is the act (čl. 91 uses the same
words for the 2004 law's entry into force). Read as the entry into force of 7/24, the duty is meetable
(`amending_law_reading_meetable`, 1 December 2024); the Assembly very likely meant that.
-/

namespace BihLaw.Findings.Bih0558CrossCheck

open BihLaw

/-- `k` calendar months later, the same day number (no month end is crossed for the days used here). -/
def plusMonths (d : Date) (k : Nat) : Date :=
  { year := d.year + (d.month - 1 + k) / 12, month := (d.month - 1 + k) % 12 + 1, day := d.day }

/-- Issue 3/04, 27 April 2004 (its masthead). -/
def published3_04 : Date := ⟨2004, 4, 27⟩

/-- The act's entry into force (čl. 92 of 12/19; the same clause in 3/04). -/
def inForce3_04 : Date := published3_04.addDays 8

theorem inForce3_04_eq : inForce3_04 = ⟨2004, 5, 5⟩ := by decide

/-- Six months from the act's entry into force. -/
def periodEnd : Date := ⟨2004, 11, 5⟩

theorem periodEnd_eq : plusMonths inForce3_04 6 = periodEnd := by decide

/-- Issue 7/24, 31 May 2024 (its masthead). -/
def published7_24 : Date := ⟨2024, 5, 31⟩

/-- 7/24 in force the day after publication (its čl. 30): čl. 4a governs from this day. -/
def dutyStart : Date := published7_24.addDays 1

theorem dutyStart_eq : dutyStart = ⟨2024, 6, 1⟩ := by decide

/-- The cantonal Ministry on a given day. -/
structure Situation where
  /-- the day -/
  date : Date
  /-- the body is "Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske" -/
  ministry : Bool
  /-- a "Pravilnik o prepoznavanju, prevenciji i zaštiti od diskriminacije u srednjoj školi" is adopted and in force
  on that day -/
  discrimRulebook : Bool
  /-- a "Pravilnik o postupanju srednje škole u slučaju nasilja" is adopted and in force on that day -/
  violenceRulebook : Bool

/-- What the Ministry does from that day on: whether and on which day it adopts each rulebook. -/
structure Conduct where
  adoptsDiscrim : Bool
  discrimDay : Date
  adoptsViolence : Bool
  violenceDay : Date

def zss (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o srednjem školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 7/24",
    article }

/-- Each rulebook in force already, or adopted by the Ministry between the situation's day and `p`. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  (s.discrimRulebook = true ∨ (c.adoptsDiscrim = true ∧ s.date ≤ c.discrimDay ∧ c.discrimDay ≤ p)) ∧
  (s.violenceRulebook = true ∨ (c.adoptsViolence = true ∧ s.date ≤ c.violenceDay ∧ c.violenceDay ≤ p))

/-- čl. 4a st. 2 with the period ending on `p`. Conditions: the addressee is "Ministarstvo" (čl. 2a: "Ministarstva
prosvjete, znanosti, kulture i sporta Županije Posavske"); the day is the one on which the paragraph begins to govern (7/24's entry into
force, its čl. 30). Duty: "dužno je donijeti" both rulebooks "u roku od šest mjeseci od dana stupanja na snagu ovoga
Zakona". No exceptions. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zss "čl. 4a st. 2"
    scope := fun s => s.ministry = true ∧ s.date = dutyStart
    deontic := .duty (CompliantBy p) }

/-- čl. 4a st. 2 as written: six months from 5 May 2004. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: the Ministry on 1 June 2024, neither rulebook adopted. -/
def witness : Situation :=
  { date := ⟨2024, 6, 1⟩, ministry := true, discrimRulebook := false, violenceRulebook := false }

/-- Any situation of the class is a case of the defect when the period ends before the duty arises. -/
theorem impossibleAt_of_case {p : Date} (hp : p < dutyStart) (s : Situation)
    (hm : s.ministry = true) (hd : s.date = dutyStart)
    (hr : s.discrimRulebook = false ∨ s.violenceRulebook = false) :
    ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hd⟩, ?_⟩
  intro c ⟨h1, h2⟩
  rw [Date.lt_def] at hp
  rcases hr with hr | hr
  · rcases h1 with h | ⟨_, ha, hb⟩
    · rw [hr] at h; cases h
    · rw [Date.le_def] at ha hb; rw [hd] at ha; omega
  · rcases h2 with h | ⟨_, ha, hb⟩
    · rw [hr] at h; cases h
    · rw [Date.le_def] at ha hb; rw [hd] at ha; omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt_of_case hp witness rfl (by decide) (Or.inl rfl)⟩

/-- čl. 4a st. 2 as written is an impossible duty: the six months ended on 5 November 2004, the duty arose on
1 June 2024. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- Counted from the consolidated text 12/19 (15 November 2019), even from its eighth day: the period ends on
23 May 2020, still before 7/24. -/
theorem consolidated_reading_impossible :
    ImpossibleDuty (dutyBy (plusMonths ((⟨2019, 11, 15⟩ : Date).addDays 8) 6)) :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: six months from 7/24's entry into force, 1 December 2024: adopting both rulebooks on
the first day complies. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy (plusMonths dutyStart 6)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (plusMonths dutyStart 6)) rfl
    fun s ⟨⟨_, hd⟩, _⟩ =>
      ⟨⟨true, s.date, true, s.date⟩,
        Or.inr ⟨rfl, Nat.le_refl _, by rw [hd]; decide⟩, Or.inr ⟨rfl, Nat.le_refl _, by rw [hd]; decide⟩⟩

end BihLaw.Findings.Bih0558CrossCheck
