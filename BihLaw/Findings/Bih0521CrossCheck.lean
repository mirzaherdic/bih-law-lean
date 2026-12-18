import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0521, cross-check (MH-569)

Second formalization, written without reading `BihLaw.Findings.Bih0521`, the finding's explanation, its
`FINDINGS.md` entry or the certifying PR (docs/method.md, "Cross-check"). Written from the claim in MH-569
and the text in `corpus/rs/zakon-o-poljoprivrednom-zemljistu/` (93/06 with the amending laws applied by the
project, not an official consolidation; dates from its `meta.json`) and the edit list
`scripts/corpus/amendments/rs-zakon-o-poljoprivrednom-zemljistu.json`.

**The texts** (Закон о пољопривредном земљишту, Službeni glasnik Republike Srpske 93/06, 86/07, 14/10,
5/12, 58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22):

* čl. 78a, inserted by 58/19 čl. 30: "Министар у року од шест мјесеци од дана ступања на снагу овог закона
  доноси: а) Правилник о начину израде, садржају и доношењу програма за израду основе (члан 10. став 2),
  б) Правилник о методологији за успостављање и праћење стања пољопривредног земљишта (члан 16а. став 5),
  в) Правилник о начину вођења евиденције о промјени намјене пољопривредног земљишта (члан 30. став 7),
  г) Правилник о поступку замјене пољопривредног земљишта у својини Републике (члан 70. став 5)."
* čl. 16a st. 5, inserted by 58/19 čl. 8: "Министар, уз сагласност министарства надлежног за заштиту
  животне средине, доноси правилник којим се прописује методологија за успостављање и праћење стања
  пољопривредног земљишта."
* čl. 83: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике
  Српске”."

**Dates** (`meta.json`). 93/06 published 26 September 2006, in force on 4 October 2006 (čl. 83:
`Date.addDays 8`); six months end on 4 April 2007 (`periodEnd`). 58/19 published 9 July 2019, in force on
the eighth day (its last article), 17 July 2019 (`dutyStart`), the day čl. 78a and čl. 16a join the act. The
proof holds for any count that ends before that day (`impossible_of_periodEnd`), also any count up to a year
(`defect_any_count_within_year`).

**What complying means.** The Minister adopts all four rulebooks (the duty lists them joined: "доноси: а)
…, б) …, в) …, г) …"), each on a day within the period, the methodology rulebook with the consent of the
ministry for environmental protection (čl. 16a st. 5); a rulebook already adopted on the day the duty arises
counts as adopted. What is possible: čl. 78a, and čl. 16a st. 5 on which item б) rests, exist only from
17 July 2019. The witness class: the Minister on that day with no methodology rulebook
(`atStart .methodology = false`); since compliance needs every item, that one item alone makes the duty
impossible, whatever the state of the other three (`impossibleAt_of_noMethodology`).

**Scope.** One condition: the addressee is the Minister. No exception is written.

**Reading.** čl. 78a is an article of the act (58/19 inserts it), so "ступања на снагу овог закона" is the
act's entry into force under čl. 83. Read as 58/19's entry into force the duty is meetable
(`amending_law_reading_meetable`, to 17 January 2020). The finding rests on the literal reading.
-/

namespace BihLaw.Findings.Bih0521CrossCheck

open BihLaw

def published93_06 : Date := ⟨2006, 9, 26⟩

def inForce93_06 : Date := published93_06.addDays 8

theorem inForce93_06_eq : inForce93_06 = ⟨2006, 10, 4⟩ := by decide

/-- "у року од шест мјесеци од дана ступања на снагу овог закона": 4 April 2007. -/
def periodEnd : Date := ⟨2007, 4, 4⟩

theorem periodEnd_valid : periodEnd.Valid := by decide

/-- 58/19, published 9 July 2019 (`meta.json`). -/
def published58_19 : Date := ⟨2019, 7, 9⟩

/-- 58/19's entry into force (eighth day): the day čl. 78a and čl. 16a join the act. -/
def dutyStart : Date := published58_19.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2019, 7, 17⟩ := by decide

/-- The four rulebooks of čl. 78a. -/
inductive Rulebook where
  /-- а) "програма за израду основе (члан 10. став 2)" -/
  | programme
  /-- б) "методологији за успостављање и праћење стања пољопривредног земљишта (члан 16а. став 5)" -/
  | methodology
  /-- в) "евиденције о промјени намјене пољопривредног земљишта (члан 30. став 7)" -/
  | changeRecords
  /-- г) "замјене пољопривредног земљишта у својини Републике (члан 70. став 5)" -/
  | exchange
  deriving DecidableEq

structure Situation where
  /-- "Министар" -/
  minister : Bool
  /-- which rulebooks are already adopted on the day the duty arises -/
  atStart : Rulebook → Bool

structure Conduct where
  adopts : Rulebook → Bool
  adoptDay : Rulebook → Date
  /-- "уз сагласност министарства надлежног за заштиту животне средине" (čl. 16a st. 5) -/
  envConsent : Bool

def zpz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о пољопривредном земљишту",
    gazette := "Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12, 58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22",
    article }

/-- One item complied with: already adopted, or adopted (the methodology with the environment ministry's
consent) on a day the duty governs and within the period. -/
def ItemDone (p : Date) (s : Situation) (c : Conduct) (r : Rulebook) : Prop :=
  s.atStart r = true ∨
    (c.adopts r = true ∧ (r = .methodology → c.envConsent = true) ∧
      dutyStart ≤ c.adoptDay r ∧ c.adoptDay r ≤ p)

/-- Complying with čl. 78a: every item. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  ∀ r, ItemDone p s c r

/-- čl. 78a, with the period ending on `p`. One condition: the addressee is the Minister. -/
def rulebooksDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpz "čl. 78a"
    enacted := 20190717
    scope := fun s => s.minister = true
    deontic := .duty (CompliantBy p) }

/-- čl. 78a as written: six months from the act's entry into force, 4 April 2007. -/
def rulebooksDuty : Norm Situation Conduct := rulebooksDutyBy periodEnd

/-- The witness: the Minister on 17 July 2019 with none of the four rulebooks. -/
def witness : Situation := { minister := true, atStart := fun _ => false }

theorem impossibleAt_of_noMethodology {p : Date} (hp : p < dutyStart) (s : Situation)
    (hmin : s.minister = true) (hno : s.atStart .methodology = false) :
    ImpossibleDutyAt (rulebooksDutyBy p) s := by
  refine ⟨⟨hmin, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc .methodology with h | ⟨_, _, h1, h2⟩
  · rw [hno] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (rulebooksDutyBy p) :=
  ⟨witness, impossibleAt_of_noMethodology hp witness rfl rfl⟩

/-- čl. 78a as written is an impossible duty: the period ended on 4 April 2007, the duty arose on
17 July 2019. -/
theorem defect : ImpossibleDuty rulebooksDuty :=
  impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

theorem defect_any_count_within_year {p : Date} (hp : p ≤ inForce93_06.addDays 366) :
    ImpossibleDuty (rulebooksDutyBy p) := by
  apply impossible_of_periodEnd
  have h : inForce93_06.addDays 366 < dutyStart := by rw [inForce93_06_eq, dutyStart_eq]; decide +kernel
  rw [Date.le_def] at hp
  rw [Date.lt_def] at h ⊢
  omega

/-- The reading not taken: six months from 58/19's entry into force, 17 January 2020: the Minister
complies by adopting all four on 17 July 2019, the methodology with the consent. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (rulebooksDutyBy ⟨2020, 1, 17⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2020, 1, 17⟩) rfl
    fun _ _ => ⟨⟨fun _ => true, fun _ => dutyStart, true⟩,
      fun _ => Or.inr ⟨rfl, fun _ => rfl, Nat.le_refl _,
        show dutyStart ≤ (⟨2020, 1, 17⟩ : Date) by rw [dutyStart_eq]; decide⟩⟩

end BihLaw.Findings.Bih0521CrossCheck
