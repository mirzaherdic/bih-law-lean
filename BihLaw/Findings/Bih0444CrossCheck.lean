import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0444, cross-check (MH-555)

Second formalization, written without reading `BihLaw.Findings.Bih0444` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-555 and the text in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23 and 59/26 applied by
the project, not an official consolidation; see its `meta.json` and the edit list
`scripts/corpus/amendments/rs-zakon-o-srednjem-obrazovanju-i-vaspitanju.json`).

**The texts** (Zakon o srednjem obrazovanju i vaspitanju, Službeni glasnik Republike Srpske 41/18, 35/20,
92/20, 55/23, 59/26), all in "GLAVA XVIII - PRELAZNE I ZAVRŠNE ODREDBE" of the act:

* čl. 173b, inserted by 55/23 čl. 49 (edit list: `insert_article` after čl. 173a): "Ministar će u roku od šest
  mjeseci od dana stupanja na snagu ovog zakona donijeti: … 4) Pravilnik o izvođenju ferijalne prakse (član 46a.
  stav 5), …", seven rulebooks in all.
* čl. 173v and čl. 173g, inserted by the same article, with the same words: two instructions (čl. 57 st. 7,
  čl. 61a st. 6) and the "Katalog programa obuka i usavršavanja (član 116. stav 4)".
* čl. 46a st. 5, inserted by 55/23 čl. 13: "Ministar donosi Pravilnik o izvođenju ferijalne prakse." The basis of
  that rulebook exists only from 55/23.
* čl. 179: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“."
* čl. 173 (41/18) uses the same words, "u roku od godinu dana od dana stupanja na snagu ovog zakona", for the act
  of 2018, and čl. 178 "Stupanjem na snagu ovog zakona prestaje da važi Zakon o srednjem obrazovanju i vaspitanju
  (… 74/08 …)", which can only be the act of 2018.

**Dates.** 41/18 published 16 May 2018 and 55/23 on 22 June 2023: the act lists of Službeni glasnik Republike
Srpske (`scripts/corpus/gazette_toc.py --gazette rs --match "SREDNJEM OBRAZOVANJU"`, read in MH-555: "041/2018
[16. мај 2018.] … Закон о средњем образовању и васпитању", "055/2023 [22. јун 2023.] … Закон о измјенама и
допунама Закона о средњем образовању и васпитању"). The act is in force on 24 May 2018 (čl. 179, eighth day,
the day of publication not counted: `Date.addDays 8`); six months from that day end on 24 November 2018
(`periodEnd`, counted by hand as the same day six months later: the act gives no rule for months). 55/23 enters
into force on the eighth day after publication (meta.json), 30 June 2023 (`dutyStart`).

**What complying means.** The minister adopts the listed act (`adopts`) on a day `adoptDay` within the period.
What is possible: čl. 173b governs only from 30 June 2023, and in the situation the act is not adopted on that day
(`notAdoptedAtStart`), so any adoption of it falls on that day or later (`dutyStart ≤ adoptDay`). For the
ferijalna praksa rulebook (item 4) this holds of every situation, since its basis (čl. 46a st. 5) did not exist
before 55/23.

**The defect.** Such an act had to be adopted by 24 November 2018 and can be adopted only from 30 June 2023
(`defect`). The proof holds for any period end before 30 June 2023 (`impossible_of_periodEnd`): it does not rest
on the count of months. čl. 173v and čl. 173g, worded the same, fail in the same way (`defect_173v`,
`defect_173g`).

**Reading.** čl. 173b is an article *of the act*: 55/23 inserts it among the act's transitional and final
provisions and does not keep it as an article of its own; the act's own čl. 173, 173a (92/20) and 174 use the same
words, and čl. 179 is the act's only provision on its entry into force. So "stupanja na snagu ovog zakona" is the
entry into force of the act (41/18) under čl. 179. Read as the entry into force of 55/23, the period ends in
December 2023 and the duty is meetable (`amending_law_reading_meetable`); the legislator very likely meant that.
The finding rests on the text as written. The article states no exception and no sanction.
-/

namespace BihLaw.Findings.Bih0444CrossCheck

open BihLaw

/-- 41/18, published 16 May 2018 (act list of Službeni glasnik Republike Srpske). -/
def published41_18 : Date := ⟨2018, 5, 16⟩

/-- The act's entry into force (čl. 179): the eighth day after publication. -/
def inForce41_18 : Date := published41_18.addDays 8

theorem inForce41_18_eq : inForce41_18 = ⟨2018, 5, 24⟩ := by decide

/-- Six months from 24 May 2018. -/
def periodEnd : Date := ⟨2018, 11, 24⟩

/-- 55/23, published 22 June 2023 (act list). -/
def published55_23 : Date := ⟨2023, 6, 22⟩

/-- 55/23 in force on the eighth day after publication: čl. 173b governs from this day. -/
def dutyStart : Date := published55_23.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2023, 6, 30⟩ := by decide

/-- The minister, and one act listed in the article, on the day the article enters into force. -/
structure Situation where
  /-- "Ministar" (of education) -/
  minister : Bool
  /-- the act is one the article lists (e.g. "Pravilnik o izvođenju ferijalne prakse (član 46a. stav 5)") -/
  listedAct : Bool
  /-- the act is not adopted on the day the article enters into force -/
  notAdoptedAtStart : Bool

/-- What the minister does: the day of adopting the act, and whether it is adopted. -/
structure Conduct where
  adoptDay : Date
  adopts : Bool

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
    article }

/-- Complying when the period ends on `p`: the act is adopted, on a day the duty governs and within the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.adopts = true ∧ dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p

/-- "Ministar će u roku od šest mjeseci od dana stupanja na snagu ovog zakona donijeti: …" (čl. 173b, and in the
same words čl. 173v and 173g), with the period ending on `p`. Conditions: the minister, an act the article lists,
not yet adopted (an adopted act needs no adoption). No exception is written. -/
def dutyBy (article : String) (p : Date) : Norm Situation Conduct :=
  { source := zsov article
    scope := fun s => s.minister = true ∧ s.listedAct = true ∧ s.notAdoptedAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 173b as written: six months from the act's entry into force, 24 November 2018. -/
def duty : Norm Situation Conduct := dutyBy "čl. 173b" periodEnd

/-- The witness: the minister, without the Pravilnik o izvođenju ferijalne prakse (čl. 173b t. 4) on 30 June 2023. -/
def witness : Situation := { minister := true, listedAct := true, notAdoptedAtStart := true }

/-- Every such situation is a case, for any period end before the duty's start. -/
theorem impossibleAt_of_notAdopted {a : String} {p : Date} (hp : p < dutyStart) (s : Situation)
    (hm : s.minister = true) (hl : s.listedAct = true) (hn : s.notAdoptedAtStart = true) :
    ImpossibleDutyAt (dutyBy a p) s := by
  refine ⟨⟨⟨hm, hl, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem impossible_of_periodEnd {a : String} {p : Date} (hp : p < dutyStart) :
    ImpossibleDuty (dutyBy a p) :=
  ⟨witness, impossibleAt_of_notAdopted hp witness rfl rfl rfl⟩

/-- čl. 173b as written is an impossible duty: the period ended on 24 November 2018, the duty arose on
30 June 2023. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- čl. 173v (two instructions), the same words. -/
theorem defect_173v : ImpossibleDuty (dutyBy "čl. 173v" periodEnd) :=
  impossible_of_periodEnd (by decide)

/-- čl. 173g (the catalogue), the same words. -/
theorem defect_173g : ImpossibleDuty (dutyBy "čl. 173g" periodEnd) :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: six months from 55/23's entry into force, 30 December 2023. The minister who adopts
the act on that day complies. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy "čl. 173b" ⟨2023, 12, 30⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2023, 12, 30⟩) rfl
    fun _ _ => ⟨⟨⟨2023, 12, 30⟩, true⟩, rfl, by decide, Nat.le_refl _⟩

end BihLaw.Findings.Bih0444CrossCheck
