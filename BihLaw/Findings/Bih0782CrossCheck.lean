import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0782, cross-check (MH-1135)

Second formalization, written without reading `BihLaw.Findings.Bih0782` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1135 and the text in `corpus/` of the Okvirni zakon o osnovnom i
srednjem obrazovanju u BiH (18/03, "OZ") and the Zakon o odgoju i obrazovanju u osnovnoj školi of Županija
Zapadnohercegovačka (20/17, 11/24, "ZOŠ").

The OZ binds the canton: čl. 1 st. 16 obliges the education authorities of the cantons and the schools to "primjenjivati
i poštivati principe i norme utvrđene ovim zakonom", and čl. 59 st. 3 has cantonal laws brought into line with it. No
clause of either act lets the cantonal rule prevail; the two are of different legal orders.

**The measure.** ZOŠ čl. 71 st. 3 lets the teachers' council move a pupil to another school as a pedagogical measure. The
council picks the school (st. 8); the school board decides the appeal, finally (st. 7, 10). Neither the ministry nor a
request of the parents is part of it. OZ čl. 12 makes the school of the catchment area compulsory and knows one
exemption, by the ministry on the parents' request.
-/

namespace BihLaw.Findings.Bih0782CrossCheck

open BihLaw

/-- The public school the pupil attends as a result. -/
inductive Conduct where
  /-- the school of the catchment area the pupil lives in -/
  | catchment
  /-- another public school, outside that area -/
  | other
  deriving DecidableEq, Repr

/-- Why a pedagogical measure is considered (ZOŠ čl. 71 st. 3). -/
inductive Ground where
  | breachOfDuty
  | unmetObligations
  | violence
  | none
  deriving DecidableEq, Repr

/-- A pupil of a primary school of the canton. -/
structure Situation where
  compulsoryAge : Bool
  /-- the pupil attends a private school -/
  privateSchool : Bool
  /-- the school attended now is the public school of the pupil's catchment area -/
  inCatchmentSchool : Bool
  ground : Ground
  /-- another school, outside the catchment area, stands in the same unit of local self-government -/
  otherSchoolInUnit : Bool
  parentsRequest : Bool
  ministryExempted : Bool
  deriving DecidableEq, Repr

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

/-- OZ čl. 12 st. 1: "Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u kojem su
nastanjeni"; st. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je izuzet od
pohađanja škole kao što je to predviđeno ovim zakonom". The two cases of st. 2 are its exceptions; the only exemption
the OZ provides is st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete
izuzeti …, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta". -/
def catchmentSchool : Norm Situation Conduct :=
  { source := okvirni "čl. 12 st. 1, 2"
    enacted := 20030701
    scope := fun s => s.compulsoryAge = true
    exceptions := [{ source := okvirni "čl. 12 st. 2", holds := fun s => s.privateSchool = true },
                   { source := okvirni "čl. 12 st. 3"
                     holds := fun s => s.parentsRequest = true ∧ s.ministryExempted = true }]
    deontic := .duty fun _ c => c = .catchment }

/-- ZOŠ čl. 71 st. 3: "Zbog povreda dužnosti, neispunjavanja obveza i nasilničkog ponašanja učeniku se izriču pedagoške
mjere: opomena, ukor, strogi ukor i premještaj, koji uključuje premještaj u drugi odjel i/ili u drugu školu. … strogi
ukor i premještaj izriče učiteljsko vijeće"; st. 8: the council names the school, "koja mora biti na području iste
jedinice lokalne samouprave"; st. 9: for the current school year, for good after violence. The three grounds are read
as alternatives: each is a reason of its own. The measure is a choice among four, so a permission. No grade is left
out, and no condition is put on the parents' will (st. 6 gives them an appeal only). -/
def disciplinaryTransfer : Norm Situation Conduct :=
  { source := zzh "čl. 71 st. 3, 8, 9"
    enacted := 20171124
    scope := fun s => s.inCatchmentSchool = true ∧ s.ground ≠ .none ∧ s.otherSchoolInUnit = true
    deontic := .permission fun _ c => c = .other }

/-- A pupil of the catchment school who beat another pupil; the parents asked for nothing. -/
def witness : Situation :=
  { compulsoryAge := true, privateSchool := false, inCatchmentSchool := true, ground := .violence
    otherSchoolInUnit := true, parentsRequest := false, ministryExempted := false }

theorem duty_applies : catchmentSchool.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [catchmentSchool, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with h | h <;> subst h <;> simp [witness]

/-- Witness: a pupil of compulsory school age in the public school of the catchment area beats another pupil. The
teachers' council may move the pupil to another school of the municipality (ZOŠ); without an exemption by the ministry
on the parents' request the pupil must attend the catchment school (OZ). -/
theorem conflict : GenuineConflict disciplinaryTransfer catchmentSchool :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [witness], rfl⟩, duty_applies,
      .other, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [disciplinaryTransfer, catchmentSchool, okvirni, zzh]) id id⟩

/-- Control: a pupil the ministry exempted on the parents' request is outside the OZ duty; nothing collides. -/
theorem no_conflict_when_exempted {s : Situation} (hr : s.parentsRequest = true) (hm : s.ministryExempted = true) :
    ¬ GenuineConflictAt disciplinaryTransfer catchmentSchool s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), hr, hm⟩)

end BihLaw.Findings.Bih0782CrossCheck
