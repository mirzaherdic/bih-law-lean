import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0784, cross-check (MH-1135)

Second formalization, written without reading `BihLaw.Findings.Bih0784` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1135 and the text in `corpus/` of the Okvirni zakon o osnovnom i
srednjem obrazovanju u BiH (18/03, "OZ") and the Zakon o odgoju i obrazovanju u osnovnoj školi of Županija
Zapadnohercegovačka (20/17, 11/24, "ZOŠ").

The OZ binds the canton: čl. 1 st. 16 obliges the education authorities of the cantons and the schools to "primjenjivati
i poštivati principe i norme utvrđene ovim zakonom", and čl. 59 st. 3 has cantonal laws brought into line with it. No
clause of either act lets the cantonal rule prevail; the two are of different legal orders.

**The time between two school years.** ZOŠ čl. 11 st. 2 makes the chosen religious education compulsory to the end of
primary school unless the parent asks to stop 'na početku školske godine'. OZ čl. 9 st. 2 ties attendance to the
convictions of the pupil or the parents, with no date. They part when the convictions change during the year.
-/

namespace BihLaw.Findings.Bih0784CrossCheck

open BihLaw

/-- When the question arises. -/
inductive Time where
  | startOfSchoolYear
  | duringSchoolYear
  deriving DecidableEq, Repr

/-- A pupil of a primary school of the canton and the religious classes on the timetable. -/
structure Situation where
  /-- the parent chose a religious education at enrolment (ZOŠ čl. 11 st. 1) -/
  chosen : Bool
  time : Time
  /-- the parent asked at the start of this (or an earlier) school year to stop or to change it -/
  askedAtStart : Bool
  /-- the classes accord with the pupil's convictions -/
  accordsPupil : Bool
  /-- the classes accord with the parents' convictions -/
  accordsParents : Bool
  deriving DecidableEq, Repr

/-- Whether the pupil attends the classes. -/
abbrev Conduct := Bool

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

/-- OZ čl. 9 st. 2: "učenici će pohađati časove vjeronauke samo ako su u skladu s njihovim ubjeđenjem ili ubjeđenjima
njihovih roditelja"; st. 4: "Učenici koji ne žele pohađati vjeronauku neće ni na koji način biti dovedeni u nepovoljan
položaj". Read narrowly, 'ili' as either: only where the classes accord with the convictions of neither the pupil nor
the parents. It is formalized as the weaker claim, a freedom to stay away, not a ban on attending. -/
def freeToStayAway : Norm Situation Conduct :=
  { source := okvirni "čl. 9 st. 2"
    enacted := 20030701
    scope := fun s => s.accordsPupil = false ∧ s.accordsParents = false
    deontic := .permission fun _ attends => attends = false }

/-- ZOŠ čl. 11 st. 2: "Za učenika čiji roditelj/skrbnik izabere određeni vjeronauk nastava vjeronauka postaje obvezan
predmet do kraja osnovnoškolskog obrazovanja, osim ako roditelj/skrbnik na početku školske godine ne zatraži prekid
pohađanja nastave vjeronauka ili promjenu vrste vjeronauka". Čl. 47 st. 3 tač. a obliges pupils to attend the
compulsory part of the programme. -/
def compulsoryOnceChosen : Norm Situation Conduct :=
  { source := zzh "čl. 11 st. 2"
    enacted := 20171124
    scope := fun s => s.chosen = true
    exceptions := [{ source := zzh "čl. 11 st. 2 ('osim ako')", holds := fun s => s.askedAtStart = true }]
    deontic := .duty fun _ attends => attends = true }

/-- The convictions of the pupil and the parents changed in the middle of the year. -/
def witness : Situation :=
  { chosen := true, time := .duringSchoolYear, askedAtStart := false, accordsPupil := false, accordsParents := false }

/-- Witness: a parent chose a religious education; in the middle of a school year the family's convictions change, so
the classes accord with neither the pupil's nor the parents'. Nothing was asked at the start of the year, when nothing
had changed. The pupil may stay away (OZ), and must attend at least to the next start of a school year (ZOŠ). -/
theorem conflict : GenuineConflict freeToStayAway compulsoryOnceChosen := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, ?_⟩, false, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [freeToStayAway, compulsoryOnceChosen, okvirni, zzh]) id id⟩
  intro e he
  simp only [compulsoryOnceChosen, List.mem_singleton] at he
  subst he
  simp [witness]

/-- Control: after a request at the start of the year the subject is no longer compulsory; nothing collides. -/
theorem no_conflict_when_asked {s : Situation} (h : s.askedAtStart = true) :
    ¬ GenuineConflictAt freeToStayAway compulsoryOnceChosen s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h⟩)

end BihLaw.Findings.Bih0784CrossCheck
