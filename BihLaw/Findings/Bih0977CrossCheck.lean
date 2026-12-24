import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0977, cross-check (MH-1188)

Second formalization, written without reading `BihLaw.Findings.Bih0977` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1188 and the text in
`corpus/canton-tuzlanski/zakon-o-preuzimanju-prava-osnivaca-nad-javnom-zdravstvenom-ustanovom-klinicki-centar-tuzla/`
(9/97 with 1/98 and 6/02 applied by the project; dates from its `meta.json`).

**The texts.**

* čl. 25a, inserted by 1/98 čl. 2: "Ministarstvo zdravstva Kantona će u roku od 30 ( trideset ) dana od dana stupanja na snagu ovog
  Zakona donijeti Uputstvo o primjeni odredaba ovog Zakona."
* čl. 26: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u “Službenim novinama Tuzlansko-podrinjskog kantona”."

**Dates.** 9/97 is of 21 July 1997, so the act entered into force on 29 July 1997 and the 30 days ended on 28 August 1997. 1/98 was
adopted on 28 January 1998 and entered into force on the day of its publication, 6 February 1998 (its čl. 3).

**What complying means.** The Ministry adopts the instruction within the period. It can carry out čl. 25a only once the Assembly has
adopted it, 28 January 1998; the later day of entry into force would make the duty harder still. A Ministry that had adopted such an
instruction within the period of its own accord has met it and complies (`adoptedInPeriod`).

**Reading.** Čl. 25a stands in the act, so 'ovog Zakona' is the act both times it occurs: the instruction is on applying the act, and
the period runs from the act's entry into force under čl. 26. The Assembly very likely meant 30 days from the entry into force of
1/98; read so, the duty can be met until 8 March 1998 (`amending_law_reading_meetable`). The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0977CrossCheck

open BihLaw

set_option maxRecDepth 4000

/-- The act's entry into force (čl. 26): the eighth day after 9/97 of 21 July 1997. -/
def actInForce : Date := (⟨1997, 7, 21⟩ : Date).addDays 8

theorem actInForce_eq : actInForce = ⟨1997, 7, 29⟩ := by decide

/-- 30 days from the act's entry into force. -/
def periodEnd : Date := actInForce.addDays 30

theorem periodEnd_eq : periodEnd = ⟨1997, 8, 28⟩ := by decide

/-- The Assembly adopted 1/98, and with it čl. 25a. -/
def dutyAdopted : Date := ⟨1998, 1, 28⟩

/-- 1/98 čl. 3: in force on the day of publication. The duty exists from this day. -/
def dutyInForce : Date := ⟨1998, 2, 6⟩

structure Situation where
  day : Date
  /-- the body is 'Ministarstvo zdravstva Kantona' -/
  healthMinistry : Bool
  /-- it had adopted an instruction on applying the act within the period, before čl. 25a existed -/
  adoptedInPeriod : Bool

/-- The day the Ministry adopts the instruction to carry out čl. 25a. -/
structure Conduct where
  adoptDay : Date

/-- Complying when the period ends on `p`. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.adoptedInPeriod = true ∨ (dutyAdopted ≤ c.adoptDay ∧ c.adoptDay ≤ p)

/-- čl. 25a with the period ending on `p`: it governs the Ministry of Health of the canton from 6 February 1998. -/
def instructionDutyBy (p : Date) : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla"
      gazette := "Službene novine Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02"
      article := "čl. 25a" }
  enacted := 19980206
  scope s := s.healthMinistry = true ∧ dutyInForce ≤ s.day
  deontic := .duty (CompliantBy p)

/-- čl. 25a as written: 30 days from the act's entry into force. -/
def instructionDuty : Norm Situation Conduct := instructionDutyBy periodEnd

/-- Without an instruction from the summer of 1997, the duty is impossible on every day it governs, for any count of the period that
ends before the Assembly adopted čl. 25a. -/
theorem impossibleAt {p : Date} (hp : p < dutyAdopted) (s : Situation) (hm : s.healthMinistry = true)
    (hd : dutyInForce ≤ s.day) (hn : s.adoptedInPeriod = false) : ImpossibleDutyAt (instructionDutyBy p) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hd⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

/-- The Ministry on 6 February 1998, with no instruction adopted: the 30 days ended on 28 August 1997. -/
def witness : Situation := { day := dutyInForce, healthMinistry := true, adoptedInPeriod := false }

/-- On 6 February 1998 the Ministry must adopt the instruction by 28 August 1997: no conduct complies. -/
theorem defect : ImpossibleDuty instructionDuty :=
  ⟨witness, impossibleAt (by decide) witness rfl (by decide) rfl⟩

/-- The reading not taken: 30 days from the entry into force of 1/98, to 8 March 1998. The Ministry complies by adopting the
instruction on 6 February 1998. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (instructionDutyBy (dutyInForce.addDays 30)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyInForce.addDays 30)) rfl
    fun _ _ => ⟨⟨dutyInForce⟩, Or.inr ⟨by decide, by decide⟩⟩

end BihLaw.Findings.Bih0977CrossCheck
