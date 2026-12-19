import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0557, cross-check (MH-607)

Second formalization, written without reading `BihLaw.Findings.Bih0557` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-607, the text in
`corpus/canton-posavski/zakon-o-osnovnom-skolstvu/` (the consolidated text 12/19 with 18/21, 11/22, 14/22, 7/23 and
7/24 applied by the project; not an official consolidation, see its `meta.json`) and the gazette issues read for
this check (Narodne novine Županije Posavske 3/04 and 7/23, from the Proton Drive share in `meta.json`).

**The texts** (Zakon o osnovnom školstvu, Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22,
14/22, 7/23, 7/24):

* čl. 33a, inserted by 7/23 čl. 2 (the whole article 33a is written into the act: "Iza članka 33. dodaje se novi
  članak 33a. koji glasi: …"). St. 3: "Uvjete i način organizacije i realizacije produženog boravka u osnovnoj školi
  propisuje ministar pravilnikom." St. 4: "Okvirni program rada produženog boravka u osnovnoj školi kojim se
  utvrđuju okvirni sadržaji i dužina trajanja pojedinih aktivnosti donosi Ministarstvo." St. 6: "Provedbene propise
  iz stavaka 3. i 4. ovoga članka, Ministarstvo je dužno donijeti u roku od tri mjeseca od dana stupanja na snagu
  ovoga Zakona." No exception is written to it anywhere in the act. "Ministarstvo" is the cantonal Ministry of education,
  the Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske (so named, since 7/24, in čl. 3a st. 2,
  "u daljnjem tekstu: Ministarstvo"); the rulebook of st. 3 is signed by its minister, and st. 6 charges the Ministry
  with both.
* čl. 95 st. 1: "Ovaj Zakon stupa na snagu osmog dana od dana objave u „Narodnim novinama Županije Posavske“."
  St. 2: "Na dan stupanja na snagu ovog Zakona prestaje važiti Zakon o osnovnom školstvu (… 3/97, 6/97, 7/99 i
  6/01)": the act's own "stupanja na snagu ovog Zakona" is the day the 2004 law replaced the 1997 law.
* čl. 96: "Prečišćeni Zakon o osnovnom školstvu obuhvaća: a) Zakon o osnovnom školstvu (… broj: 3/04), …".
* čl. 97: "Prečišćeni tekst … primjenjuje se od dana objave …, a važnost njegovih odredbi utvrđena je u zakonima
  koji su obuhvaćeni prečišćenim tekstom": the consolidated text does not enter into force anew; its provisions'
  force is that of the laws it consolidates.

**Dates, as read.**

* Issue 3/04 (`2000-2009/2004/Broj 3-04.doc`, read with `scripts/corpus/doc_text.py`): masthead "Godina 9 Broj 3
  Orašje, 27. travnja 2004. godine"; it prints the Zakon o osnovnom školstvu (adopted at Domaljevac on 24.04.2004)
  with "Ovaj Zakon stupa na snagu osmog dana od dana objave …". In force on 5 May 2004 (`inForce3_04_eq`).
* Three months from 5 May 2004 end on 5 August 2004 (`periodEnd_eq`: the same day number three months on).
* Issue 7/23 (`2023/Narodne novine ŽP br. 7_.pdf`): masthead "Orašje, 16. lipnja 2023. godine"; the Zakon o
  izmjenama i dopunama Zakona o osnovnom školstvu adopted by the Assembly "na VI. sjednici održanoj dana 7.6.2023.";
  its čl. 9: "Ovaj Zakon stupa na snagu narednog dana od dana objave …": 17 June 2023 (`dutyStart_eq`). 7/23 sets no
  period of its own for the implementing rules: its articles 1 to 8 amend the act, and čl. 9 is the only one that
  is not an amendment.

**What complying means.** For each of the two implementing rules (the rulebook of st. 3 and the framework
programme of st. 4): it is already adopted and in force on the situation's day (`rulebook`, `programme`, read
generously: any such act counts, whenever adopted), or the Ministry adopts it (`adoptsRulebook`, `adoptsProgramme`)
on a day no earlier than the situation's day and no later than the end of the period. Conduct cannot be dated before the situation it is chosen in.

**The situation class.** The Ministry (the addressee named in st. 6) on the day čl. 33a begins to govern,
17 June 2023, with at least one of the two implementing rules not adopted. The witness is the claim's: 17 June 2023,
neither adopted. The situation is taken on the day the duty arises: on a later day after the period's end every unmet
duty with a time limit is unmeetable (a breach, not a defect of the text), so later days would prove nothing.

**The defect.** The period ended on 5 August 2004; the duty governs only from 17 June 2023 (`defect`); any period
end before that day gives the same (`impossible_of_periodEnd`), so it holds also when the period is counted from the
consolidated text 12/19 (published 15 November 2019, meta.json; even from the eighth day after it the three months end
on 23 February 2020, `consolidated_reading_impossible`).

**Reading.** čl. 33a is an article *of the act*: 7/23 writes it into the act as "novi članak 33a.", and it does not
keep it as a provision of the amending law. "Ovoga Zakona" in an article of the act is the act (čl. 95 st. 2 uses
the same words for the 2004 law's entry into force). Read as the entry into force of 7/23, the duty is meetable
(`amending_law_reading_meetable`, 17 September 2023); the Assembly very likely meant that.
-/

namespace BihLaw.Findings.Bih0557CrossCheck

open BihLaw

/-- `k` calendar months later, the same day number (no month end is crossed for the days used here). -/
def plusMonths (d : Date) (k : Nat) : Date :=
  { year := d.year + (d.month - 1 + k) / 12, month := (d.month - 1 + k) % 12 + 1, day := d.day }

/-- Issue 3/04, 27 April 2004 (its masthead). -/
def published3_04 : Date := ⟨2004, 4, 27⟩

/-- The act's entry into force (čl. 95 st. 1 of 12/19; the same clause in 3/04). -/
def inForce3_04 : Date := published3_04.addDays 8

theorem inForce3_04_eq : inForce3_04 = ⟨2004, 5, 5⟩ := by decide

/-- Three months from the act's entry into force. -/
def periodEnd : Date := ⟨2004, 8, 5⟩

theorem periodEnd_eq : plusMonths inForce3_04 3 = periodEnd := by decide

/-- Issue 7/23, 16 June 2023 (its masthead). -/
def published7_23 : Date := ⟨2023, 6, 16⟩

/-- 7/23 in force the day after publication (its čl. 9): čl. 33a governs from this day. -/
def dutyStart : Date := published7_23.addDays 1

theorem dutyStart_eq : dutyStart = ⟨2023, 6, 17⟩ := by decide

/-- The cantonal Ministry on a given day. -/
structure Situation where
  /-- the day -/
  date : Date
  /-- the body is "Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske" -/
  ministry : Bool
  /-- the rulebook of st. 3 ("Uvjete i način organizacije i realizacije produženog boravka u osnovnoj školi") is
  adopted and in force on that day -/
  rulebook : Bool
  /-- the "Okvirni program rada produženog boravka u osnovnoj školi" of st. 4 is adopted and in force on that day -/
  programme : Bool

/-- What the Ministry does from that day on: whether and on which day it adopts each implementing rule. -/
structure Conduct where
  adoptsRulebook : Bool
  rulebookDay : Date
  adoptsProgramme : Bool
  programmeDay : Date

def zos (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
    article }

/-- Each implementing rule in force already, or adopted by the Ministry between the situation's day and `p`. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  (s.rulebook = true ∨ (c.adoptsRulebook = true ∧ s.date ≤ c.rulebookDay ∧ c.rulebookDay ≤ p)) ∧
  (s.programme = true ∨ (c.adoptsProgramme = true ∧ s.date ≤ c.programmeDay ∧ c.programmeDay ≤ p))

/-- čl. 33a st. 6 with the period ending on `p`. Conditions: the addressee is "Ministarstvo" (the Ministarstvo
prosvjete, znanosti, kulture i sporta Županije Posavske); the day is the one on which the paragraph begins to govern
(7/23's entry into force, its čl. 9). Duty: "Provedbene propise iz stavaka 3. i 4. ovoga članka, Ministarstvo je
dužno donijeti u roku od tri mjeseca od dana stupanja na snagu ovoga Zakona". No exceptions. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zos "čl. 33a st. 6"
    scope := fun s => s.ministry = true ∧ s.date = dutyStart
    deontic := .duty (CompliantBy p) }

/-- čl. 33a st. 6 as written: three months from 5 May 2004. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: the Ministry on 17 June 2023, neither implementing rule adopted. -/
def witness : Situation :=
  { date := ⟨2023, 6, 17⟩, ministry := true, rulebook := false, programme := false }

/-- Any situation of the class is a case of the defect when the period ends before the duty arises. -/
theorem impossibleAt_of_case {p : Date} (hp : p < dutyStart) (s : Situation)
    (hm : s.ministry = true) (hd : s.date = dutyStart)
    (hr : s.rulebook = false ∨ s.programme = false) :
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

/-- čl. 33a st. 6 as written is an impossible duty: the three months ended on 5 August 2004, the duty arose on
17 June 2023. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- Counted from the consolidated text 12/19 (15 November 2019), even from its eighth day: the period ends on
23 February 2020, still before 7/23. -/
theorem consolidated_reading_impossible :
    ImpossibleDuty (dutyBy (plusMonths ((⟨2019, 11, 15⟩ : Date).addDays 8) 3)) :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: three months from 7/23's entry into force, 17 September 2023: adopting both rules on
the first day complies. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy (plusMonths dutyStart 3)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (plusMonths dutyStart 3)) rfl
    fun s ⟨⟨_, hd⟩, _⟩ =>
      ⟨⟨true, s.date, true, s.date⟩,
        Or.inr ⟨rfl, Nat.le_refl _, by rw [hd]; decide⟩, Or.inr ⟨rfl, Nat.le_refl _, by rw [hd]; decide⟩⟩

end BihLaw.Findings.Bih0557CrossCheck
