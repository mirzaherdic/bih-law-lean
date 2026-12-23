import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1103: Changing primary school on the parents' request: attending the enrolment-area school is compulsory, an exemption only by the competent ministry in exceptional cases where needed to protect the child's rights (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs in Hercegovačko-neretvanski kanton the teachers' council of the school the pupil moves to decides, with no condition on the reason (Zakon o osnovnom odgoju i obrazovanju čl. 55)

Formalized in MH-925. **The cantonal text is unofficial**: the consolidation to 7/16 of the Zavod za školstvo Mostar with 7/22 from the Assembly's
minutes (corpus `meta.json`). No gazette page was found.

Okvirni zakon čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim
ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na
zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja
određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u
interesu djeteta.'

HNK čl. 55 st. 1: 'Učenik, u tijeku školovanja, može prijeći iz jedne u drugu osnovnu školu, a zahtjev za prelazak podnosi
roditelj, odnosno skrbnik učenika.' st. 2: 'Odluku iz stavka 1. ovoga članka donosi učiteljsko vijeće škole u koju učenik
prelazi.' čl. 54 st. 3 secures the continuation of schooling in the school nearest to a new residence. čl. 22a st. 5
repeats framework čl. 12 st. 2.

The second consolidation, which two schools post, says the same in čl. 55, but in čl. 22a it also has the Ministry's
exemption of framework čl. 12 st. 3, which the text in corpus lacks. Nothing here rests on that absence: the norms cited
are čl. 55 and the framework's, and with the exemption in force the case is that of BIH-1061 (Srednjobosanski kanton),
whose law has both rules.

Modelling choices.
* Situation: a pupil of the public primary school of the area where the pupil lives; the residence does not change (čl. 54
  st. 3 is another case). Conduct: the school the pupil attends.
* **Two readings decide**, and the theorem names both.
  - Framework čl. 12 (`Reading`, as in BIH-0728, BIH-0782, BIH-0823 and BIH-1061). On `attendance` st. 2 binds through
    compulsory schooling: it speaks of attending ('Pohađanje'), st. 3 of an exemption 'od obaveze pohađanja', and st. 2
    closes the exceptions. On `enrolmentOnly` nothing collides (`no_conflict_enrolmentOnly`).
  - HNK čl. 55 (`MoveReading`). On `councilDecides` the move needs the parents' request and the decision of the receiving
    school's teachers' council, as its words say. On `procedureOnly` čl. 55 regulates only how a move allowed on another
    ground is made, which without a change of residence is the Ministry's exemption; then nothing collides
    (`no_conflict_procedureOnly`). Against that reading: st. 1 itself says 'može prijeći', and st. 2 gives the
    decision on the move, not only its execution, to the council.
* The council's decision is not the exemption of framework st. 3, which the competent ministry grants. The exception is
  written without its open terms, which only narrows the framework norm.
* The 'svjedodžba – prijevodnica' of čl. 54 is the form of the move, not a condition on whether it is allowed.
* A move to another school that serves the same area honours čl. 12 (`compliant_same_area`).
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of the cited provisions orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1103

/-- A pupil of the public primary school of the area where the pupil lives, in Hercegovačko-neretvanski kanton. -/
structure Pupil where
  /-- 'u dobi obaveznog pohađanja nastave'. -/
  compulsoryAge : Bool
  /-- The parent or guardian asked for the move ('zahtjev za prelazak podnosi roditelj, odnosno skrbnik'). -/
  parentsRequested : Bool
  /-- The teachers' council of the receiving school decided for the move (HNK čl. 55 st. 2). -/
  councilApproved : Bool
  /-- The other public school lies outside the enrolment area where the pupil lives. -/
  otherOutsideArea : Bool
  /-- The competent ministry exempted the pupil from attending the area school (framework čl. 12 st. 3). -/
  ministryExempted : Bool
  /-- At issue is the enrolment in school, not a change of school during schooling. -/
  atEnrolment : Bool
  deriving Repr

/-- The school the pupil attends. -/
inductive School where
  | area
  /-- The other public school the parents ask for. -/
  | otherPublic
  | privateSchool
  deriving Repr, DecidableEq

/-- The two readings of framework čl. 12 st. 1–2. -/
inductive Reading where
  /-- The duty to attend the area school lasts through compulsory schooling. -/
  | attendance
  /-- čl. 12 fixes the school at enrolment only. -/
  | enrolmentOnly
  deriving Repr, DecidableEq

/-- The two readings of HNK čl. 55. -/
inductive MoveReading where
  /-- The parents' request and the council's decision suffice. -/
  | councilDecides
  /-- The article is only the procedure of a move allowed on another ground. -/
  | procedureOnly
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def hnkSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22",
    article := article }

/-- Framework čl. 12 st. 3: 'Na zahtjev roditelja djeteta, nadležno ministarstvo može … dijete izuzeti od obaveze
pohađanja određene škole …'. -/
def exemption : Exception Pupil :=
  { source := frameworkSource "čl. 12 st. 3"
    holds := fun p => p.parentsRequested = true ∧ p.ministryExempted = true }

/-- Framework čl. 12 st. 2 with st. 1: 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu
ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.'

Conditions encoded: compulsory school age; on the `enrolmentOnly` reading also that the enrolment is at issue.
Exception: st. 3. Compliant: a school of the area where the pupil lives, or a private school. -/
def frameworkAttendance (r : Reading) : Norm Pupil School :=
  { source := frameworkSource "čl. 12 st. 2"
    scope := fun p => p.compulsoryAge = true ∧ (r = .enrolmentOnly → p.atEnrolment = true)
    exceptions := [exemption]
    deontic := .duty fun p s =>
      s = .area ∨ s = .privateSchool ∨ (s = .otherPublic ∧ p.otherOutsideArea = false) }

/-- HNK čl. 55 st. 1 and 2: 'Učenik, u tijeku školovanja, može prijeći iz jedne u drugu osnovnu školu, a zahtjev za prelazak
podnosi roditelj, odnosno skrbnik učenika.'; 'Odluku … donosi učiteljsko vijeće škole u koju učenik prelazi.'

Conditions encoded: during schooling; the parents' request; the council's decision; on the `procedureOnly` reading also the
ministry's exemption. Allowed: attendance of the other public school. -/
def hnkMove (m : MoveReading) : Norm Pupil School :=
  ({ source := hnkSource "čl. 55 st. 1"
     applies := fun p => p.atEnrolment = false ∧ p.parentsRequested = true ∧ p.councilApproved = true ∧
       (m = .procedureOnly → p.ministryExempted = true)
     allows := fun _ s => s = .otherPublic } : Permission Pupil School).toNorm

/-- Witness: a fourth-grader of public school A in Čapljina, living in A's area. The parents ask for a move to public
school B, in another area, because it is nearer to their work, and B's teachers' council agrees. The family does not move
house and nobody asks the Ministry. -/
def witness : Pupil :=
  { compulsoryAge := true, parentsRequested := true, councilApproved := true, otherOutsideArea := true,
    ministryExempted := false, atEnrolment := false }

theorem framework_applies : (frameworkAttendance .attendance).applies witness := by
  refine ⟨⟨rfl, fun h => by cases h⟩, ?_⟩
  intro e he
  simp only [frameworkAttendance, List.mem_singleton] at he
  subst he
  simp [exemption, witness]

/-- On the `attendance` and `councilDecides` readings both norms govern the witness: the cantonal law allows the move to
school B, the framework requires attendance of a school of the pupil's area, and no ministry has exempted the pupil.
Different legal orders, no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkAttendance .attendance) (hnkMove .councilDecides) :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun h => by cases h⟩,
    ⟨.otherPublic, rfl, by
      intro hx
      rcases hx with hx | hx | hx
      · cases hx
      · cases hx
      · exact Bool.noConfusion hx.2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If framework čl. 12 fixes the school at enrolment only, there is no conflict. -/
theorem no_conflict_enrolmentOnly (m : MoveReading) :
    ¬ GenuineConflict (frameworkAttendance .enrolmentOnly) (hnkMove m) := by
  intro ⟨_, ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨h2, _⟩, _⟩, _⟩, _⟩
  rw [h1 rfl] at h2
  exact Bool.noConfusion h2

/-- If HNK čl. 55 is only the procedure of a move the ministry exempted the pupil for, there is no conflict. -/
theorem no_conflict_procedureOnly (r : Reading) :
    ¬ GenuineConflict (frameworkAttendance r) (hnkMove .procedureOnly) := by
  intro ⟨_, hc, _⟩
  exact not_collide_of_defeated_left
    ⟨exemption, List.mem_singleton.mpr rfl, hc.2.1.1.2.1, hc.2.1.1.2.2.2 rfl⟩ hc

/-- Control: a pupil the ministry exempted at the parents' request. -/
theorem no_collision_exempted (r : Reading) (m : MoveReading) (p : Pupil) (h1 : p.parentsRequested = true)
    (h2 : p.ministryExempted = true) : ¬ Collide (frameworkAttendance r) (hnkMove m) p :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, h1, h2⟩

/-- Control: a move to a school that also serves the pupil's own area is no collision. -/
theorem compliant_same_area (r : Reading) (m : MoveReading) (p : Pupil) (h : p.otherOutsideArea = false) :
    ¬ Collide (frameworkAttendance r) (hnkMove m) p := by
  intro ⟨_, _, s, hs, hn⟩
  exact hn (Or.inr (Or.inr ⟨hs, h⟩))

end BihLaw.Findings.Bih1103
