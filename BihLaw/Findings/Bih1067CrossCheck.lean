import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1067, cross-check (MH-1220)

Second formalization, written without reading `BihLaw.Findings.Bih1067` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1220 and the text in
`corpus/canton-srednjobosanski/zakon-o-osnovnoj-skoli/` (11/01 with 17/04 applied by the project; dates from its `meta.json` and the
transcription of 17/04).

**The texts.**

* čl. 4a st. 1, inserted by 17/04 čl. 3: "Danom stupanja na snagu ovoga zakona, ujedinit će se rukovodstvo i uprava u svim školama koje
  koriste istu školsku zgradu, i u područnim školama u kojima rukovodstvo i uprava nisu jedinstveni s matičnom školom, ili gdje se
  nastava izvodi prema više nastavnih planova i programa."
* čl. 4a st. 2: such schools have one director, one governing board and one secretariat.
* čl. 100: "Ovaj zakon stupa na snagu osmoga dana od dana objavljivanja u "Službenim novinama Srednjobosanskog kantona"."
* 17/04 čl. 18: that law enters into force on the day after its publication and confirms the amending law the High Representative
  enacted (11/04), "koji je stupio na snagu 4. augusta 2004. godine".

**Dates.** 11/01 is of 24 August 2001, so the act entered into force on 1 September 2001. The High Representative's Decision is of
7 July 2004: no one was under this duty before it. 17/04 is of 30 December 2004, in force on 31 December 2004.

**What complying means.** The management and administration are united on the day the article names. A union can carry out čl. 4a only
once the provision has been enacted, at the earliest on 7 July 2004 (the days of entry into force are later still). Schools whose
management was already one on the day named have nothing to unite and comply (`unitedOnDay`).

**Reading.** Čl. 4a stands in the act, so 'ovoga zakona' is the act and its entry into force is that of čl. 100. The Assembly very
likely meant the day the amending law entered into force; read so the duty can be met, by schools that unite on 31 December 2004 or were
already united then under the High Representative's law (`amending_law_reading_meetable`). 17/04 has no other provision on time that
could govern the duty (all its 18 articles read). The act's čl. 92 to 99 are missing in the only copy found; they are of 2001 and cannot
set a day for a duty written in 2004, and 17/04 amended none of them.
-/

namespace BihLaw.Findings.Bih1067CrossCheck

open BihLaw

set_option maxRecDepth 4000

/-- čl. 100: the eighth day after 11/01 of 24 August 2001. -/
def actInForce : Date := (⟨2001, 8, 24⟩ : Date).addDays 8

theorem actInForce_eq : actInForce = ⟨2001, 9, 1⟩ := by decide

/-- The High Representative's Decision that first enacted the provision. -/
def dutyEnacted : Date := ⟨2004, 7, 7⟩

/-- 17/04 čl. 18: the day after publication on 30 December 2004. -/
def dutyInForce : Date := (⟨2004, 12, 30⟩ : Date).addDays 1

theorem dutyInForce_eq : dutyInForce = ⟨2004, 12, 31⟩ := by decide

/-- One or more schools, on a day. -/
structure Situation where
  day : Date
  /-- 'škole koje koriste istu školsku zgradu' -/
  shareBuilding : Bool
  /-- a branch school whose management and administration are not one with the main school's -/
  branchNotUnited : Bool
  /-- 'gdje se nastava izvodi prema više nastavnih planova i programa' -/
  severalCurricula : Bool
  /-- the management and administration were already one on the day the article names -/
  unitedOnDay : Bool

/-- The day the management and administration are united to carry out čl. 4a. -/
structure Conduct where
  uniteDay : Date

/-- Complying when the day named is `d`. -/
def CompliantOn (d : Date) (s : Situation) (c : Conduct) : Prop :=
  s.unitedOnDay = true ∨ (dutyEnacted ≤ c.uniteDay ∧ c.uniteDay = d)

/-- čl. 4a st. 1 with the day named being `d`. It governs, from 31 December 2004, each of the three groups of schools it lists ('i',
'ili': any one suffices). -/
def uniteDutyOn (d : Date) : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o osnovnoj školi"
      gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04"
      article := "čl. 4a st. 1" }
  enacted := 20041231
  scope s := dutyInForce ≤ s.day ∧ (s.shareBuilding = true ∨ s.branchNotUnited = true ∨ s.severalCurricula = true)
  deontic := .duty (CompliantOn d)

/-- čl. 4a st. 1 as written in the act: the day of čl. 100. -/
def uniteDuty : Norm Situation Conduct := uniteDutyOn actInForce

/-- Schools that were not united on the day named cannot comply on any day the duty governs, if that day is before the provision was
enacted. -/
theorem impossibleAt {d : Date} (hd : d < dutyEnacted) (s : Situation) (hs : (uniteDutyOn d).scope s)
    (hn : s.unitedOnDay = false) : ImpossibleDutyAt (uniteDutyOn d) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c hc
  rcases hc with h | ⟨h1, h2⟩
  · rw [hn] at h; cases h
  · rw [h2, Date.le_def] at h1
    rw [Date.lt_def] at hd
    omega

/-- Two schools in one building with separate management on 31 December 2004, and separate too on 1 September 2001. -/
def witness : Situation :=
  { day := dutyInForce, shareBuilding := true, branchNotUnited := false, severalCurricula := false, unitedOnDay := false }

/-- On 31 December 2004 the two schools must unite their management on 1 September 2001: no conduct complies. -/
theorem defect : ImpossibleDuty uniteDuty :=
  ⟨witness, impossibleAt (by decide) witness ⟨by decide, Or.inl rfl⟩ rfl⟩

/-- The reading not taken: the day 17/04 entered into force. The schools comply by uniting on it. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (uniteDutyOn dutyInForce) :=
  not_impossibleDuty_of_meetable (compliant := CompliantOn dutyInForce) rfl
    fun _ _ => ⟨⟨dutyInForce⟩, Or.inr ⟨by decide, rfl⟩⟩

end BihLaw.Findings.Bih1067CrossCheck
