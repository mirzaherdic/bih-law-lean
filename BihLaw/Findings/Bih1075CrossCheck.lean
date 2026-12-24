import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1075, cross-check (MH-1223)

Second formalization, written without reading `BihLaw.Findings.Bih1075` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1223, the text in
`corpus/canton-srednjobosanski/zakon-o-srednjoj-skoli/` (11/01 with 17/04 applied by the project, not an official
consolidation; the amendment 15/12 is not in the corpus, see `meta.json`) and the transcription of 17/04 in
`scripts/corpus/transcribed/`.

**The texts** (Zakon o srednjoj školi, Službene novine Srednjobosanskog kantona 11/01, 17/04):

* čl. 9a st. 1, inserted by 17/04 čl. 4 ("Iza člana 9. dodaje se novi član 9a. koji glasi"): "Danom stupanja na
  snagu ovoga zakona, ujedinit će se rukovodstvo i uprava u svim školama koje koriste istu školsku zgradu, i u
  područnim školama u kojima rukovodstvo i uprava nisu jedinstveni s matičnom školom, ili gdje se nastava izvodi
  prema više nastavnih planova i programa."
* čl. 9a st. 2: "Škole iz stava 1. ovoga člana imat će jednog direktora i pomoćnika direktora …, jedan upravni
  odbor škole i jedan sekretarijat." What a united management and administration is.
* čl. 99 st. 1 ("Srednjom školom upravlja upravni odbor škole …") and čl. 101 st. 1 ("Srednjom školom rukovodi
  direktor …"): each school has its own board and director, so the union takes acts of the bodies competent for the
  schools (čl. 100, 102) and does not come about by the words of čl. 9a alone. It is read as a duty.
* čl. 127: "Ovaj zakon stupa na snagu osmoga dana od dana objavljivanja u "Službenim novinama Srednjobosanskog
  kantona"."
* 17/04 čl. 21: "Ovaj zakon stupa na snagu idućega dana od dana objavljivanja …, a njime se potvrđuje Zakon o
  izmjenama i dopunama Zakona o srednjoj školi, koji je donio visoki predstavnik … i koji je stupio na snagu 4.
  augusta 2004. godine." 17/04 has no transitional provision with another day for the union.

**Dates** (`meta.json`): 11/01 is the issue of 24 August 2001, so the act entered into force on 1 September 2001
(`unionDay`). 17/04 is the issue of 30 December 2004, in force on 31 December 2004 (`dutyStart`). The High
Representative's law it confirms was in force from 4 August 2004 (`firstStart`); counted from that day the result is
the same (`defect_from_august`).

**What complying means.** The management and administration are united (`united`) on the day the article names
("Danom": on that day, not within a period). What is possible: the duty governs only from the day čl. 9a joins the
act, and in the situation the schools are still separate on that day, so a union falls on that day or later.

**The defect.** The union must happen on 1 September 2001 and can happen only from 31 December 2004 (`defect`).
Every group of schools in the article's scope is a case (`impossibleAt`), whichever of its three cases it is.

**Reading.** čl. 9a is an article *of the act*: 17/04 inserts it there, and "ovoga zakona" in the act (čl. 113 to
127, and čl. 9 st. 1 and 8 as 17/04 itself wrote them, "u skladu s ovim zakonom", "utvrđenim ovim zakonom") is the
act, whose entry into force čl. 127 fixes. Read as the entry into force of 17/04, the duty can be met
(`amending_law_reading_meetable`); the legislator very likely meant that. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih1075CrossCheck

open BihLaw

/-- 11/01, the issue of 24 August 2001. -/
def published11_01 : Date := ⟨2001, 8, 24⟩

/-- "Danom stupanja na snagu ovoga zakona", read in the act (čl. 127, the eighth day). -/
def unionDay : Date := published11_01.addDays 8

theorem unionDay_eq : unionDay = ⟨2001, 9, 1⟩ := by decide

/-- 17/04, the issue of 30 December 2004. -/
def published17_04 : Date := ⟨2004, 12, 30⟩

/-- 17/04 in force (its čl. 21, "idućega dana"): the day čl. 9a joins the act. -/
def dutyStart : Date := published17_04.addDays 1

theorem dutyStart_eq : dutyStart = ⟨2004, 12, 31⟩ := by decide

/-- The entry into force of the High Representative's law that 17/04 confirms (17/04 čl. 21). -/
def firstStart : Date := ⟨2004, 8, 4⟩

/-- Schools under the act, on the day čl. 9a st. 1 starts to govern. -/
structure Situation where
  /-- "školama": secondary schools under the act (čl. 1, 2) -/
  secondarySchools : Bool
  /-- "koje koriste istu školsku zgradu" -/
  sameBuilding : Bool
  /-- "područnim školama": a branch school with its main school ("matična škola") -/
  branchSchool : Bool
  /-- "gdje se nastava izvodi prema više nastavnih planova i programa" -/
  severalCurricula : Bool
  /-- the management and administration are not united on that day ("nisu jedinstveni"): otherwise there is
  nothing to unite -/
  separateAtStart : Bool

/-- What is done: whether the management and administration are united as st. 2 describes, and on which day. -/
structure Conduct where
  united : Bool
  day : Date

def zss (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- Complying where the duty governs from `start` and names the day `d`: united, on a day not before `start`
(no union of schools still separate then, under a duty that did not exist, is possible earlier), and on `d`. -/
def CompliantOn (start d : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.united = true ∧ start ≤ c.day ∧ c.day = d

/-- čl. 9a st. 1, governing from `start` and naming the day `d`. Conditions: secondary schools not yet united that
use the same school building ("koje koriste istu školsku zgradu"), or are a branch school not one with its main
school ("područnim školama …"), or teach by several curricula ("ili gdje se nastava izvodi prema više …"; whether
this last case is limited to branch schools does not matter for the witness). No exception is written. -/
def uniteOn (start d : Date) : Norm Situation Conduct :=
  { source := zss "čl. 9a st. 1"
    enacted := 20010901
    scope := fun s => s.secondarySchools = true ∧ s.separateAtStart = true ∧
      (s.sameBuilding = true ∨ s.branchSchool = true ∨ s.severalCurricula = true)
    deontic := .duty (CompliantOn start d) }

/-- čl. 9a st. 1 as written in the act: the day is 1 September 2001, the duty exists from 31 December 2004. -/
def unite : Norm Situation Conduct := uniteOn dutyStart unionDay

/-- The witness: two secondary schools in one school building, with separate management and administration on
31 December 2004; neither is a branch school. -/
def witness : Situation :=
  { secondarySchools := true, sameBuilding := true, branchSchool := false, severalCurricula := false,
    separateAtStart := true }

/-- Every case in the article's scope is one, for any day that passed before the duty started. -/
theorem impossibleAt {start d : Date} (h : d < start) (s : Situation) (hs : (uniteOn start d).scope s) :
    ImpossibleDutyAt (uniteOn start d) s := by
  refine ⟨⟨hs, fun _ he => by cases he⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [h2, Date.le_def] at h1
  rw [Date.lt_def] at h
  omega

theorem impossible_of_past {start d : Date} (h : d < start) : ImpossibleDuty (uniteOn start d) :=
  ⟨witness, impossibleAt h witness ⟨rfl, rfl, Or.inl rfl⟩⟩

/-- čl. 9a st. 1 as written is an impossible duty: two schools in one building, separate on 31 December 2004, fall
under it, and the only day it names, 1 September 2001, had passed. -/
theorem defect : ImpossibleDuty unite :=
  impossible_of_past (by decide)

/-- The same if the duty is dated from the High Representative's law, 4 August 2004. -/
theorem defect_from_august : ImpossibleDuty (uniteOn firstStart unionDay) :=
  impossible_of_past (by decide)

/-- The reading not taken: "ovoga zakona" is 17/04. The schools comply by uniting on 31 December 2004. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (uniteOn dutyStart dutyStart) :=
  not_impossibleDuty_of_meetable (compliant := CompliantOn dutyStart dutyStart) rfl
    fun _ _ => ⟨⟨true, dutyStart⟩, rfl, Nat.le_refl _, rfl⟩

end BihLaw.Findings.Bih1075CrossCheck
