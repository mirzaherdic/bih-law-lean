import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0564, cross-check (MH-607)

Second formalization, written without reading `BihLaw.Findings.Bih0564` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-607, the text in
`corpus/canton-posavski/zakon-o-predskolskom-odgoju-i-obrazovanju-u-zupaniji-posavskoj/` (8/08 with 10/16, 11/22 and
6/26 applied by the project; no consolidated text exists, see its `meta.json`) and the gazette issues read for this
check (Narodne novine Županije Posavske 8/08 and 6/26, from the Proton Drive share in `meta.json`).

**The texts** (Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj, Narodne novine Županije Posavske 8/08,
10/16, 11/22, 6/26):

* čl. 5 st. 3, written by 6/26 čl. 4 ("Članak 5. mijenja se i glasi: …", the whole article replaced): "Ministarstvo
  prosvjete, znanosti, kulture i sporta Županije Posavske (u daljnjem tekstu: Ministarstvo) dužno je donijeti
  Pravilnik o prepoznavanju, prevenciji i zaštiti od diskriminacije u predškolskim ustanovama u roku od šest mjeseci
  od dana stupanja na snagu ovoga Zakona." No exception is written to it anywhere in the act.
* čl. 5 as published in 8/08 (`2000-2009/2008/Broj 8-08.doc`, read with `scripts/corpus/doc_text.py`) had two
  paragraphs ("(1) Svako dijete ima jednako pravo pristupa …", "(2) Jednak pristup i jednake mogućnosti …") and no
  duty to adopt a rulebook: the duty exists only from 6/26.
* čl. 97: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u " Narodnim novinama Županije Posavske.""
  čl. 95 ("u roku od jedne (1) godine od dana stupanja na snagu ovog Zakona") and čl. 96 st. 1 ("Danom stupanja na
  snagu ovog Zakona prestaje primjena Zakona o predškolskom odgoju i naobrazbi (… 5/98)") use the act's own words
  for the 2008 law's entry into force.

**Dates, as read.**

* Issue 8/08: masthead "Godina 13 Broj 8 Orašje, 04. prosinca 2008. godine" (also `published` in meta.json). In force
  on 12 December 2008 (`inForce8_08_eq`). Six months from that day end on 12 June 2009 (`periodEnd_eq`: the same day
  number six months on).
* Issue 6/26 (`2026/Narodne novine ŽP br. 6.pdf`): masthead "Orašje, 16. svibnja 2026. godine"; the Zakon o
  izmjenama i dopunama Zakona o predškolskom odgoju i obrazovanju u Županiji Posavskoj adopted by the Assembly "na
  XXXI. redovitoj sjednici održanoj dana 22. travnja 2026."; its čl. 22: "… stupa na snagu narednog dana od dana
  objave …": 17 May 2026 (`dutyStart_eq`). 6/26 sets no period of its own for the rulebook: its čl. 21 sets one only
  for the consolidated text ("Zadužuje se Ministarstvo … za pripremu pročišćenog teksta … u roku od godinu dana od dana
  stupanja na snagu ovoga Zakona", in an article of the amending law itself), and its other articles amend the act.

**What complying means.** The rulebook is already adopted and in force on the situation's day (`rulebook`, read
generously: any such rulebook counts, whenever adopted), or the Ministry adopts it (`adopts`) on a day no earlier
than the situation's day and no later than the end of the period.

**The situation class.** The Ministry (the addressee named in st. 3) on the day the new čl. 5 begins to govern,
17 May 2026, with the rulebook not adopted (the claim's witness). The situation is taken on the day the duty arises:
on a later day after the period's end every unmet duty with a time limit is unmeetable (a breach, not a defect of
the text), so later days would prove nothing.

**The defect.** The period ended on 12 June 2009; the duty governs only from 17 May 2026 (`defect`); any period end
before that day gives the same (`impossible_of_periodEnd`).

**Reading.** čl. 5 is an article *of the act*: 6/26 replaces the act's own čl. 5 and does not keep it as a provision
of the amending law. "Ovoga Zakona" in an article of the act is the act (čl. 95 and 96 use the same words for the
2008 law's entry into force); 6/26 čl. 21, an article of the amending law, uses the same words for 6/26 itself, which
shows the drafters meant the amending law, but the words are written into the act. Read as the entry into force of
6/26, the duty is meetable (`amending_law_reading_meetable`, 17 November 2026).
-/

namespace BihLaw.Findings.Bih0564CrossCheck

open BihLaw

/-- `k` calendar months later, the same day number (no month end is crossed for the days used here). -/
def plusMonths (d : Date) (k : Nat) : Date :=
  { year := d.year + (d.month - 1 + k) / 12, month := (d.month - 1 + k) % 12 + 1, day := d.day }

/-- Issue 8/08, 4 December 2008 (its masthead). -/
def published8_08 : Date := ⟨2008, 12, 4⟩

/-- The act's entry into force (čl. 97). -/
def inForce8_08 : Date := published8_08.addDays 8

theorem inForce8_08_eq : inForce8_08 = ⟨2008, 12, 12⟩ := by decide

/-- Six months from the act's entry into force. -/
def periodEnd : Date := ⟨2009, 6, 12⟩

theorem periodEnd_eq : plusMonths inForce8_08 6 = periodEnd := by decide

/-- Issue 6/26, 16 May 2026 (its masthead). -/
def published6_26 : Date := ⟨2026, 5, 16⟩

/-- 6/26 in force the day after publication (its čl. 22): the new čl. 5 governs from this day. -/
def dutyStart : Date := published6_26.addDays 1

theorem dutyStart_eq : dutyStart = ⟨2026, 5, 17⟩ := by decide

/-- The cantonal Ministry on a given day. -/
structure Situation where
  /-- the day -/
  date : Date
  /-- the body is "Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske" -/
  ministry : Bool
  /-- a "Pravilnik o prepoznavanju, prevenciji i zaštiti od diskriminacije u predškolskim ustanovama" is adopted and
  in force on that day -/
  rulebook : Bool

/-- What the Ministry does from that day on: whether and on which day it adopts the rulebook. -/
structure Conduct where
  adopts : Bool
  day : Date

def zpo (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26",
    article }

/-- The rulebook in force already, or adopted by the Ministry between the situation's day and `p`. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.rulebook = true ∨ (c.adopts = true ∧ s.date ≤ c.day ∧ c.day ≤ p)

/-- čl. 5 st. 3 with the period ending on `p`. Conditions: the addressee is "Ministarstvo prosvjete, znanosti,
kulture i sporta Županije Posavske"; the day is the one on which the paragraph begins to govern (6/26's entry into
force, its čl. 22). Duty: "dužno je donijeti Pravilnik … u roku od šest mjeseci od dana stupanja na snagu ovoga
Zakona". No exceptions. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpo "čl. 5 st. 3"
    scope := fun s => s.ministry = true ∧ s.date = dutyStart
    deontic := .duty (CompliantBy p) }

/-- čl. 5 st. 3 as written: six months from 12 December 2008. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: the Ministry on 17 May 2026, the rulebook not adopted. -/
def witness : Situation :=
  { date := ⟨2026, 5, 17⟩, ministry := true, rulebook := false }

/-- Any situation of the class is a case of the defect when the period ends before the duty arises. -/
theorem impossibleAt_of_case {p : Date} (hp : p < dutyStart) (s : Situation)
    (hm : s.ministry = true) (hd : s.date = dutyStart) (hr : s.rulebook = false) :
    ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hd⟩, ?_⟩
  intro c h
  rw [Date.lt_def] at hp
  rcases h with h | ⟨_, ha, hb⟩
  · rw [hr] at h; cases h
  · rw [Date.le_def] at ha hb; rw [hd] at ha; omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt_of_case hp witness rfl (by decide) rfl⟩

/-- čl. 5 st. 3 as written is an impossible duty: the six months ended on 12 June 2009, the duty arose on
17 May 2026. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: six months from 6/26's entry into force, 17 November 2026: adopting the rulebook on the
first day complies. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy (plusMonths dutyStart 6)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (plusMonths dutyStart 6)) rfl
    fun s ⟨⟨_, hd⟩, _⟩ => ⟨⟨true, s.date⟩, Or.inr ⟨rfl, Nat.le_refl _, by rw [hd]; decide⟩⟩

end BihLaw.Findings.Bih0564CrossCheck
