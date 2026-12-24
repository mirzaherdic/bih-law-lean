import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0812, cross-check (MH-1140)

Second formalization, written without reading `BihLaw.Findings.Bih0812` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1140, the text in
`corpus/canton-zapadnohercegovacki/zakon-o-unutarnjim-poslovima/` (12/03 with 1/04, 16/08, 14/16 and 15/21
applied by the project, not an official consolidation), its `meta.json` and its amendment file.

**The texts** (Zakon o unutarnjim poslovima, Narodne novine Županije Zapadnohercegovačke):

* čl. 39 st. 1 (written by 16/08 čl. 28): "U roku tri mjeseca od dana stupanja na snagu ovog Zakona ministar
  će donijeti sljedeće podzakonske propise: Instrukciju o pružanju pomoći drugim tijelima uprave i pravnim
  osobama (članak 15. a), Odluku o dodatku na plaću za državne službenike i namještenike (članak 31). …"
* čl. 15a st. 4 (inserted by 16/08 čl. 9): "Način i opseg pružanja pomoći, kao i postupanje policijskih
  službenika detaljnije će propisati instrukcija koju, na prijedlog policijskog komesara, donosi ministar."
* čl. 31 st. 3 (inserted by 16/08 čl. 21): "Dodatak iz stavka 2. ovog članka određuje ministar posebnim aktom."
* čl. 42: "Ovaj Zakon stupa na snagu osmog dana od dana objave u «Narodnim novinama Županije
  Zapadnohercegovačke»."

**Dates** (`meta.json`). 12/03 was published on 31 December 2003: in force on the eighth day, 8 January 2004;
three months from then end on 8 April 2004. 16/08 was published on 10 November 2008 and entered into force the
next day (its čl. 32), 11 November 2008.

**What complying means.** The minister adopts both acts the finding names, each within the period, and each on
its legal basis: the instruction 'članak 15. a' on the commissioner's proposal, the decision 'članak 31'. Those
articles are part of the law only from 16/08, so an act adopted under them is adopted no earlier. Act by act the
duty fails too: `instruction_defect` and `supplement_defect`. The third act of st. 1 (the rulebook of čl. 35) is
outside the claim and left out; adding it would only add a requirement.

The proof needs only that the basis came after 8 April 2004 (`impossible_of_basis`), so it holds as well from
the day the Assembly adopted 16/08 (3 November 2008 by the claim; `defect_from_adoption`).

**Reading.** The period is written in an article *of the law* (16/08 replaced the article's text), where 'ovaj
Zakon' is the law itself, as in čl. 42 and in the references 'iz članka 2. ovog Zakona' throughout. Read instead
as 16/08's entry into force the duty can be met (`amending_law_reading_meetable`); that is very likely what the
Assembly meant. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0812CrossCheck

open BihLaw

/-- 12/03: published on 31 December 2003 (the issue's running head). -/
def published12_03 : Date := ⟨2003, 12, 31⟩

/-- čl. 42: "osmog dana od dana objave". -/
def lawInForce : Date := published12_03.addDays 8

theorem lawInForce_eq : lawInForce = ⟨2004, 1, 8⟩ := by decide

/-- Three calendar months later, the same day of the month (for days that exist in every month). -/
def addThreeMonths (d : Date) : Date :=
  if d.month ≤ 9 then { d with month := d.month + 3 }
  else { d with year := d.year + 1, month := d.month - 9 }

/-- "U roku tri mjeseca od dana stupanja na snagu ovog Zakona". -/
def periodEnd : Date := addThreeMonths lawInForce

theorem periodEnd_eq : periodEnd = ⟨2004, 4, 8⟩ := by decide

/-- 16/08: published on 10 November 2008, in force the next day (its čl. 32). -/
def basisInForce : Date := (⟨2008, 11, 10⟩ : Date).addDays 1

theorem basisInForce_eq : basisInForce = ⟨2008, 11, 11⟩ := by decide

/-- The addressee, on the day čl. 39 st. 1 in its present wording joins the law. -/
structure Situation where
  /-- "ministar će donijeti" -/
  minister : Bool
  /-- the instruction of čl. 15a st. 4 already exists -/
  instructionExists : Bool
  /-- the decision of čl. 31 st. 3 already exists -/
  supplementDecisionExists : Bool

/-- What the minister does. -/
structure Conduct where
  adoptsInstruction : Bool
  /-- čl. 15a st. 4: "na prijedlog policijskog komesara" -/
  onCommissionersProposal : Bool
  instructionDay : Date
  adoptsSupplementDecision : Bool
  supplementDay : Date

def zup (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o unutarnjim poslovima",
    gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21",
    article }

/-- The instruction exists, or is adopted under čl. 15a st. 4 (part of the law from `basis`) by `p`. -/
def InstructionBy (basis p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.instructionExists = true ∨
    (c.adoptsInstruction = true ∧ c.onCommissionersProposal = true ∧
      basis ≤ c.instructionDay ∧ c.instructionDay ≤ p)

/-- The decision exists, or is adopted under čl. 31 st. 3 (part of the law from `basis`) by `p`. -/
def SupplementBy (basis p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.supplementDecisionExists = true ∨
    (c.adoptsSupplementDecision = true ∧ basis ≤ c.supplementDay ∧ c.supplementDay ≤ p)

/-- čl. 39 st. 1 with the content `content`. Its one condition is the addressee, the minister; no exception
is written. -/
def bylawDuty (content : Situation → Conduct → Prop) : Norm Situation Conduct :=
  { source := zup "čl. 39 st. 1"
    enacted := 20081111
    scope := fun s => s.minister = true
    deontic := .duty content }

/-- čl. 39 st. 1, both acts, for a legal basis from `basis` and a period ending on `p`. -/
def dutyBy (basis p : Date) : Norm Situation Conduct :=
  bylawDuty fun s c => InstructionBy basis p s c ∧ SupplementBy basis p s c

/-- čl. 39 st. 1 as written: the basis from 11 November 2008, the period until 8 April 2004. -/
def duty : Norm Situation Conduct := dutyBy basisInForce periodEnd

/-- The minister on 11 November 2008 with neither act adopted. -/
def witness : Situation :=
  { minister := true, instructionExists := false, supplementDecisionExists := false }

theorem no_day {basis p : Date} (h : p < basis) (d : Date) : ¬ (basis ≤ d ∧ d ≤ p) := by
  intro ⟨h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at h
  omega

theorem no_instruction {basis p : Date} (h : p < basis) (s : Situation)
    (hs : s.instructionExists = false) (c : Conduct) : ¬ InstructionBy basis p s c := by
  intro hc
  rcases hc with h' | ⟨_, _, h'⟩
  · rw [hs] at h'; cases h'
  · exact no_day h _ h'

theorem no_supplement {basis p : Date} (h : p < basis) (s : Situation)
    (hs : s.supplementDecisionExists = false) (c : Conduct) : ¬ SupplementBy basis p s c := by
  intro hc
  rcases hc with h' | ⟨_, h'⟩
  · rw [hs] at h'; cases h'
  · exact no_day h _ h'

/-- The minister without the instruction is a case, whatever the state of the other act. -/
theorem impossibleAt_of_noInstruction {basis p : Date} (h : p < basis) (s : Situation)
    (hm : s.minister = true) (hs : s.instructionExists = false) : ImpossibleDutyAt (dutyBy basis p) s :=
  ⟨Norm.applies_of_no_exceptions rfl hm, fun c hc => no_instruction h s hs c hc.1⟩

/-- Whenever the legal basis came after the period had ended. -/
theorem impossible_of_basis {basis p : Date} (h : p < basis) : ImpossibleDuty (dutyBy basis p) :=
  ⟨witness, impossibleAt_of_noInstruction h witness rfl rfl⟩

theorem period_before_basis : periodEnd < basisInForce := by decide

/-- The minister on 11 November 2008, without the instruction, has to adopt it by 8 April 2004 under an
article that joined the law on 11 November 2008: no conduct complies. -/
theorem defect : ImpossibleDuty duty := impossible_of_basis period_before_basis

/-- The same, counting the legal basis from the Assembly's vote on 16/08, 3 November 2008. -/
theorem defect_from_adoption : ImpossibleDuty (dutyBy ⟨2008, 11, 3⟩ periodEnd) :=
  impossible_of_basis (by decide)

/-- The duty to adopt the instruction (čl. 15a), taken alone. -/
theorem instruction_defect : ImpossibleDuty (bylawDuty (InstructionBy basisInForce periodEnd)) :=
  ⟨witness, Norm.applies_of_no_exceptions rfl rfl, no_instruction period_before_basis witness rfl⟩

/-- The duty to adopt the decision on the supplement (čl. 31), taken alone. -/
theorem supplement_defect : ImpossibleDuty (bylawDuty (SupplementBy basisInForce periodEnd)) :=
  ⟨witness, Norm.applies_of_no_exceptions rfl rfl, no_supplement period_before_basis witness rfl⟩

/-- The reading not taken: three months from 16/08's entry into force, 11 February 2009. Read so, the
minister complies by adopting both acts on 11 November 2008. -/
theorem amending_law_reading_meetable :
    ¬ ImpossibleDuty (dutyBy basisInForce (addThreeMonths basisInForce)) :=
  not_impossibleDuty_of_meetable rfl fun _ _ =>
    ⟨⟨true, true, basisInForce, true, basisInForce⟩,
      Or.inr ⟨rfl, rfl, by decide, by decide⟩, Or.inr ⟨rfl, by decide, by decide⟩⟩

theorem amending_law_periodEnd_eq : addThreeMonths basisInForce = ⟨2009, 2, 11⟩ := by decide

end BihLaw.Findings.Bih0812CrossCheck
