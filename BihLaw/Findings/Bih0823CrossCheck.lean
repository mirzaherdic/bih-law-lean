import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0823, cross-check (MH-1145)

Second formalization, written without reading `BihLaw.Findings.Bih0823` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1145 and the two laws in `corpus/`.

**State framework law** (Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini, 18/03):

* čl. 12 st. 1: "Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja nastave
  upisuju se u školu u upisnom području u kojem su nastanjeni."
* čl. 12 st. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je izuzet od
  pohađanja škole kao što je to predviđeno ovim zakonom."
* čl. 12 st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od
  obaveze pohađanja određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe
  da je to najbolje u interesu djeteta."
* čl. 1 (its 16th paragraph) binds the cantonal authorities and the schools to the law's principles and norms; the
  17th: they "ne mogu se smanjivati".

**Kanton Sarajevo** (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo, 27/24):

* čl. 94 st. 2 tač. f): 'mjera "premještaj u drugu najbližu osnovnu školu na području općine, odnosno Kantona"'.
* čl. 94 st. 3: the measure "može se izreći dva puta samo za učenike od petog do devetog razreda osnovne škole,
  isključivo nakon što su prethodno preduzete sve odgojno-obrazovne metode u korekciji ponašanja učenika".
* čl. 94 st. 4: the nearest school "obavezna je primiti učenika kome je, nakon konačnog rješenja, izrečena" the measure.
* čl. 94 st. 6: measures are imposed gradually, except for the heavier breaches of st. 1 tač. b)–g), j) and others the
  school's rules exempt.
* čl. 95 st. 1: the teachers' council imposes it by a separate decision.

**Reading.** 'Određena škola' (st. 2) is the school of the pupil's enrolment area (st. 1). The exemption named by
st. 2 is the one of st. 3: the only one the law provides from attending a *particular* school. A transfer imposed on
the pupil by the school is neither. If a parent asks and the ministry exempts, the two agree
(`no_conflict_when_exempted`).

**Changed after the comparison** (the blind version is commit 6784e8f13, which proved the same conflict): that all
methods were tried is an open term, not a plain field; and a transfer to a school that also serves the pupil's own
area honours the state law (`otherServesOwnArea`). Both are the first module's, and right.
-/

namespace BihLaw.Findings.Bih0823CrossCheck

open BihLaw

/-- A pupil whose transfer the teachers' council considers. -/
structure Situation where
  /-- enrolled in a primary school of Kanton Sarajevo -/
  primarySchoolInCanton : Bool
  /-- 'u dobi obaveznog pohađanja nastave' (framework law čl. 12 st. 1) -/
  compulsoryAge : Bool
  /-- the school attended is the public school of the enrolment area where the pupil lives -/
  inSchoolOfOwnArea : Bool
  /-- 'pohađa privatnu školu' -/
  attendsPrivateSchool : Bool
  /-- st. 3: 'na zahtjev roditelja' -/
  parentsRequested : Bool
  /-- st. 3: the ministry has exempted the child, having found an exceptional case, the need to protect the child's
  rights and the child's best interest -/
  ministryExempted : Bool
  grade : Nat
  /-- a breach of duty under čl. 94 st. 1 or the school's rules -/
  breachOfDuty : Bool
  /-- the other nearest school also serves the area where the pupil lives -/
  otherServesOwnArea : Bool
  /-- čl. 94 st. 6: the milder measures came first, or the breach is one exempt from gradual imposition -/
  gradualOrExempt : Bool
  /-- how many times the measure has already been imposed on the pupil -/
  earlierTransfers : Nat

/-- The primary school the pupil is made to attend from now on. -/
inductive Attendance where
  | schoolOfOwnArea
  /-- the other nearest primary school, by a final decision of the teachers' council -/
  | otherNearestSchool
  deriving DecidableEq

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- čl. 94 st. 3: the last resort. -/
def allMethodsTried : OpenTerm Situation :=
  { term := "nakon što su prethodno preduzete sve odgojno-obrazovne metode u korekciji ponašanja učenika"
    source := ks "čl. 94 st. 3"
    decidedBy := "the teachers' council imposing the measure, on appeal the school board, under court review"
    why := "the law does not say which methods there are or when all of them have been tried" }

/-- čl. 12 st. 2 'osim ako učenik ne pohađa privatnu školu'. -/
def privateSchool : Exception Situation :=
  { source := okvirni "čl. 12 st. 2", holds := fun s => s.attendsPrivateSchool = true }

/-- čl. 12 st. 2 'ili je izuzet … kao što je to predviđeno ovim zakonom', with st. 3: on the parents' request, by
the ministry. -/
def exempted : Exception Situation :=
  { source := okvirni "čl. 12 st. 3"
    holds := fun s => s.parentsRequested = true ∧ s.ministryExempted = true }

/-- čl. 12 st. 2 with st. 1: a pupil of compulsory age, in the public school of the pupil's own area, attends that
school (or another that serves the same area). -/
def particularSchool : Norm Situation Attendance :=
  { source := okvirni "čl. 12 st. 2, 3"
    enacted := 20030701
    scope := fun s => s.compulsoryAge = true ∧ s.inSchoolOfOwnArea = true
    exceptions := [privateSchool, exempted]
    deontic := .duty fun s c => c = .schoolOfOwnArea ∨ s.otherServesOwnArea = true }

/-- čl. 94 st. 2 tač. f, st. 3, 4, 6 and čl. 95 st. 1: the council may move the pupil (grades V–IX, a breach, all
methods tried, gradually unless exempt, at most twice). -/
def disciplinaryTransfer : Norm Situation Attendance :=
  { source := ks "čl. 94 st. 2 tač. f, st. 3, 4; čl. 95 st. 1"
    enacted := 20240719
    scope := fun s => s.primarySchoolInCanton = true ∧ 5 ≤ s.grade ∧ s.grade ≤ 9 ∧ s.breachOfDuty = true ∧
      allMethodsTried.Holds s ∧ s.gradualOrExempt = true ∧ s.earlierTransfers < 2
    deontic := .permission fun _ c => c = .otherNearestSchool }

/-- A seventh-grader in the public school of the pupil's own area, for whom no parent asked anything. -/
def witness : Situation :=
  { primarySchoolInCanton := true, compulsoryAge := true, inSchoolOfOwnArea := true, attendsPrivateSchool := false
    parentsRequested := false, ministryExempted := false, grade := 7, breachOfDuty := true, otherServesOwnArea := false
    gradualOrExempt := true, earlierTransfers := 0 }

/-- **Witness**: a pupil of grade VII attends the public primary school of the area where the pupil lives; the
parents asked for no exemption and the ministry granted none. After a breach, and if all
other methods are determined to have been tried (`h`), the teachers' council may move the pupil to the other nearest school (KS), while attending the particular school is
compulsory (framework law). The orders differ, and no clause of either law yields. -/
theorem conflict (h : Determined [allMethodsTried] witness) : GenuineConflict disciplinaryTransfer particularSchool := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [disciplinaryTransfer, particularSchool, ks, okvirni])
    (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl 
      ⟨rfl, by decide, by decide, rfl, h _ (by simp), rfl, by decide⟩
  · refine ⟨by simp [particularSchool, witness], ?_⟩
    intro e he
    simp [particularSchool] at he
    rcases he with rfl | rfl <;> simp [privateSchool, exempted, witness]
  · exact ⟨.otherNearestSchool, rfl, by simp [witness]⟩

/-- Where the ministry exempted the child on the parents' request the framework duty is gone. -/
theorem no_conflict_when_exempted (s : Situation) (hp : s.parentsRequested = true) (hm : s.ministryExempted = true) :
    ¬ GenuineConflictAt disciplinaryTransfer particularSchool s :=
  not_genuine_of_defeated (Or.inr ⟨exempted, by simp [particularSchool], hp, hm⟩)

end BihLaw.Findings.Bih0823CrossCheck
