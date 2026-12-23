import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0728: Moving a pupil of compulsory school age to another school: attending the particular school is compulsory, exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Bosansko-podrinjski kanton Goražde lets a pupil of grades VI–IX be transferred, as an educational-disciplinary measure, 'у другу најближу основну школу на подручју кантона', the Ministry deciding finally on the parents' appeal (Закон о основном одгоју и образовању čl. 67 st. 1, 2, 9)

Formalized in MH-760.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 12 st. 1: 'Sve
javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom
području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu
ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na zahtjev roditelja djeteta, nadležno
ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja određene škole iz ovog člana, ako je to
potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta.' čl. 1 st. 16: the
education authorities of the cantons and the schools 'obavezni su primjenjivati i poštivati principe i norme utvrđene
ovim zakonom'; čl. 59 st. 3: harmonisation of the cantonal laws.

Закон о основном одгоју и образовању (Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25),
čl. 67 st. 1: to a pupil 'који се непримјерено односи према учењу, наставницима, другим ученицима, слободним
активностима, школској имовини, као и неоправданом изостајању са наставе могу се изрећи' disciplinary measures. st. 2:
'Одгојно-дисциплинске мјере су: … ф) премјештај у другу најближу основну школу на подручју кантона (ова мјера се може
изрећи само за ученике од vi до iX разреда).' st. 4: the measures are imposed 'поступно, осим у случајевима теже повреде
ученичких дужности'. st. 5–9: the parents may appeal to the school board, which suspends the measure, and then to the
Ministry, whose decision is final. čl. 18 st. 3–5 copy framework čl. 12 st. 1–3; st. 3 adds 'односно школу која је
најближа њиховом мјесту становања'.

Modelling choices.
* Situation: a pupil of a public primary school in the canton, the school of the area where he lives: compulsory age,
  grade, unjustified absence, whether the milder measures were imposed before (st. 4), whether the measure of item ф was
  imposed and is enforceable (no appeal, or appeals refused: st. 5–9), whether the nearest other school lies in another
  enrolment area, and whether the parents asked for, and the Ministry granted, an exemption under framework čl. 12 st. 3.
* Conduct: the school the pupil attends.
* **The reading decides** (`Reading`). On the `attendance` reading framework čl. 12 st. 2 binds as long as the pupil is
  of compulsory age, a change of school during schooling included. Reasons: st. 2 speaks of attending ('Pohađanje'), not
  of enrolling, and st. 3 of an exemption 'od obaveze pohađanja'; st. 2 closes the exceptions ('kao što je to predviđeno
  ovim zakonom'); the BPK act itself, copying st. 3 in čl. 18 st. 5, applies the exemption to a move between schools
  ('Прелазак ће се извршити …'). On the `enrolmentOnly` reading čl. 12 fixes the school at enrolment and leaves
  discipline to the cantons and the schools' acts (čl. 38, 50, 55 st. 2); then nothing collides
  (`no_conflict_enrolmentOnly`).
* A disciplinary transfer is not the exemption of st. 3: that is granted on the parents' request, to protect the child's
  rights. The Ministry's refusal of the parents' appeal is not a grant of it. The exception is written without its open
  terms ('iznimnim slučajevima', the protection of rights, the best interest), which only narrows the framework norm.
* 'непримјерено односи' is an open term the school determines. The other route of st. 4 (a serious breach without milder
  measures before) is left out, which only narrows the permission.
* If the nearest other school lies in the same enrolment area the transfer honours st. 1 (`compliant_same_area`).
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0728

/-- A pupil of the public primary school of the area where he lives, in Bosansko-podrinjski kanton Goražde. -/
structure Pupil where
  /-- 'u dobi obaveznog pohađanja nastave'. -/
  compulsoryAge : Bool
  /-- Grade, 1 to 9. -/
  grade : Nat
  /-- 'неоправдано изостајање са наставе' (BPK čl. 67 st. 1). -/
  unjustifiedAbsence : Bool
  /-- The milder measures were imposed before (BPK čl. 67 st. 4, 'поступно'). -/
  milderMeasuresBefore : Bool
  /-- The transfer of čl. 67 st. 2 item ф was imposed and may be carried out: no appeal, or the appeals were refused
  (st. 5–9). -/
  transferEnforceable : Bool
  /-- The nearest other primary school lies in another enrolment area. -/
  nearestOutsideArea : Bool
  /-- The parents asked for an exemption from attending the area school (framework čl. 12 st. 3). -/
  parentsRequested : Bool
  /-- The competent ministry granted that exemption. -/
  ministryExempted : Bool
  /-- At issue is the enrolment in school, not a change of school during schooling. -/
  atEnrolment : Bool
  deriving Repr

/-- The school the pupil attends. -/
inductive School where
  | area
  /-- 'друга најближа основна школа на подручју кантона'. -/
  | nearestOther
  | privateSchool
  deriving Repr, DecidableEq

/-- The two readings of framework čl. 12 st. 1–2. -/
inductive Reading where
  /-- The duty to attend the area school lasts through compulsory schooling. -/
  | attendance
  /-- čl. 12 fixes the school at enrolment only. -/
  | enrolmentOnly
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25",
    article := article }

/-- BPK čl. 67 st. 1. -/
def improperConduct : OpenTerm Pupil :=
  { term := "непримјерено односи према учењу, наставницима, другим ученицима, слободним активностима, школској имовини"
    source := bpkSource "čl. 67 st. 1"
    decidedBy := "the school imposing the measure, on appeal the school board and the Ministry"
    why := "the law does not say which conduct is improper; the school's rules specify the breaches (st. 10)" }

/-- Framework čl. 12 st. 3: 'Na zahtjev roditelja djeteta, nadležno ministarstvo može … dijete izuzeti od obaveze
pohađanja određene škole …'. -/
def exemption : Exception Pupil :=
  { source := frameworkSource "čl. 12 st. 3"
    holds := fun p => p.parentsRequested = true ∧ p.ministryExempted = true }

/-- Framework čl. 12 st. 2 with st. 1: 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu
ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.'

Conditions encoded: compulsory school age; on the `enrolmentOnly` reading also that the enrolment is at issue.
Exception: st. 3. Compliant: a school in the area where the pupil lives, or a private school. -/
def frameworkAttendance (r : Reading) : Norm Pupil School :=
  { source := frameworkSource "čl. 12 st. 2"
    scope := fun p => p.compulsoryAge = true ∧ (r = .enrolmentOnly → p.atEnrolment = true)
    exceptions := [exemption]
    deontic := .duty fun p s =>
      s = .area ∨ s = .privateSchool ∨ (s = .nearestOther ∧ p.nearestOutsideArea = false) }

/-- BPK čl. 67 st. 1, 2 item ф and 4: 'премјештај у другу најближу основну школу на подручју кантона (ова мјера се може
изрећи само за ученике од vi до iX разреда)'.

Conditions encoded: grades VI to IX; improper conduct or unjustified absence; milder measures before; the measure
imposed and enforceable; a pupil during schooling. Allowed: attendance of the nearest other school. -/
def bpkTransfer : Norm Pupil School :=
  ({ source := bpkSource "čl. 67 st. 2"
     applies := fun p => 6 ≤ p.grade ∧ p.grade ≤ 9 ∧ (improperConduct.Holds p ∨ p.unjustifiedAbsence = true) ∧
       p.milderMeasuresBefore = true ∧ p.transferEnforceable = true ∧ p.atEnrolment = false
     allows := fun _ s => s = .nearestOther } : Permission Pupil School).toNorm

/-- Witness: a seventh-grader of the public primary school of his area in Goražde. After milder measures the school
imposes the transfer for improper conduct; the parents, who oppose it, appeal to the board and the Ministry, and both
refuse. The nearest other school lies in another enrolment area. Nobody asked for an exemption. -/
def witness : Pupil :=
  { compulsoryAge := true, grade := 7, unjustifiedAbsence := false, milderMeasuresBefore := true,
    transferEnforceable := true, nearestOutsideArea := true, parentsRequested := false, ministryExempted := false,
    atEnrolment := false }

theorem framework_applies : (frameworkAttendance .attendance).applies witness := by
  refine ⟨⟨rfl, fun h => by cases h⟩, ?_⟩
  intro e he
  simp only [frameworkAttendance, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h.1

/-- If the school determines the pupil's conduct to be improper (`h`), on the `attendance` reading both norms govern the
witness: BPK lets him be moved to the nearest other school, the framework requires him to attend the school of his area,
and no exemption was asked for or granted. Different legal orders, no deferring clause: genuine. -/
theorem conflict (h : Determined [improperConduct] witness) :
    GenuineConflict (frameworkAttendance .attendance) bpkTransfer :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl
      ⟨by decide, by decide, Or.inl (h _ (by simp)), rfl, rfl, rfl⟩,
    ⟨.nearestOther, rfl, by
      intro hx
      rcases hx with hx | hx | hx
      · cases hx
      · cases hx
      · exact Bool.noConfusion hx.2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `enrolmentOnly` reading there is no conflict: the framework norm governs the enrolment, the measure a pupil
during schooling. -/
theorem no_conflict_enrolmentOnly : ¬ GenuineConflict (frameworkAttendance .enrolmentOnly) bpkTransfer := by
  intro ⟨_, ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, _, _, _, _, h2⟩, _⟩, _⟩, _⟩
  rw [h1 rfl] at h2
  exact Bool.noConfusion h2

/-- Control: where the ministry exempted the child at the parents' request, the framework norm is defeated. -/
theorem no_collision_exempted (r : Reading) :
    ¬ Collide (frameworkAttendance r) bpkTransfer
      { witness with parentsRequested := true, ministryExempted := true } :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, rfl, rfl⟩

/-- Control: a pupil of grade V cannot receive the measure. -/
theorem no_collision_grade_five (r : Reading) :
    ¬ Collide (frameworkAttendance r) bpkTransfer { witness with grade := 5 } := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  revert h; decide

/-- Control: a transfer to a school within the pupil's own enrolment area is no collision. -/
theorem compliant_same_area (r : Reading) :
    ¬ Collide (frameworkAttendance r) bpkTransfer { witness with nearestOutsideArea := false } := by
  intro ⟨_, _, ⟨s, hs, hn⟩⟩
  exact hn (Or.inr (Or.inr ⟨hs, rfl⟩))

end BihLaw.Findings.Bih0728
