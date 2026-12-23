import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1061: Changing primary school on the parents' request: attending the catchment-area school is compulsory, an exemption only by the competent ministry in exceptional cases where needed to protect the child's rights (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Srednjobosanski kanton lets a pupil, 'na zahtjev roditelja ili staratelja', move from one primary school to another during schooling, with no condition on the reason and no decision of the Ministry (Zakon o osnovnoj školi čl. 39 st. 2)

Formalized in MH-918. The cantonal act is read in 11/01 with 17/04 applied (corpus `meta.json`); čl. 6–12 and 92–99 are
missing from the source, so nothing here rests on a rule being absent.

Okvirni zakon čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim
ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na
zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja
određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u
interesu djeteta.'

SBK čl. 39 st. 2: 'U toku školovanja učenik može, na zahtjev roditelja ili staratelja, prelaziti iz jedne u drugu osnovnu
školu. Prijelaz se vrši na osnovu pisanog akta - prijevodnice, koja se dostavlja službeno u roku sedam dana.' st. 3:
'Kada učenik promijeni prebivalište, osnovna škola iz stava 2 ovoga člana u novom mjestu prebivališta dužna je upisati
učenika.' čl. 10a st. 5 and 6 (17/04) repeat framework čl. 12 st. 2 and 3.

Modelling choices.
* Situation: a pupil of the public primary school of the area where the pupil lives; the residence does not change (st. 3
  is another case). Conduct: the school the pupil attends.
* **Two readings decide**, and the theorem names both.
  - Framework čl. 12 (`Reading`, as in BIH-0728, BIH-0782 and BIH-0823). On `attendance` st. 2 binds through compulsory
    schooling: it speaks of attending ('Pohađanje'), st. 3 of an exemption 'od obaveze pohađanja', and st. 2 closes the
    exceptions. On `enrolmentOnly` nothing collides (`no_conflict_enrolmentOnly`).
  - SBK čl. 39 st. 2 (`MoveReading`). On `onRequest` it allows the move on the parents' request alone: its words ask for
    nothing else, and st. 3 treats the change of residence separately. On `procedureOnly` it regulates how a move allowed
    on another ground is made, which without a change of residence is the Ministry's exemption of čl. 10a st. 6; then
    nothing collides (`no_conflict_procedureOnly`). čl. 10a is later (17/04) and may speak for that reading; but it left
    čl. 39 unchanged, and its own exception 'kao što je to predviđeno ovim zakonom' has room for čl. 39.
* The exemption of framework st. 3 needs the parents' request and the ministry's grant. Its open terms are dropped, which
  only narrows the framework norm. A request the parents make to the schools is not a grant by the ministry.
* The 'prijevodnica' is the form of the move, not a condition on whether it is allowed.
* A move to another school that serves the same area honours čl. 12 (`compliant_same_area`).
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1061

/-- A pupil of the public primary school of the area where the pupil lives, in Srednjobosanski kanton. -/
structure Pupil where
  /-- 'u dobi obaveznog pohađanja nastave'. -/
  compulsoryAge : Bool
  /-- The parents or guardians asked for the move ('na zahtjev roditelja ili staratelja'). -/
  parentsRequested : Bool
  /-- The other public school lies outside the enrolment area where the pupil lives. -/
  otherOutsideArea : Bool
  /-- The competent ministry exempted the pupil from attending the area school (framework čl. 12 st. 3, SBK čl. 10a
  st. 6). -/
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

/-- The two readings of SBK čl. 39 st. 2. -/
inductive MoveReading where
  /-- The parents' request suffices. -/
  | onRequest
  /-- The paragraph is only the procedure of a move allowed on another ground. -/
  | procedureOnly
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def sbkSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04",
    article := article }

/-- Framework čl. 12 st. 3: 'Na zahtjev roditelja djeteta, nadležno ministarstvo može … dijete izuzeti od obaveze
pohađanja određene škole …'. SBK čl. 10a st. 6 gives the Ministry the same power 'u skladu s članom 12. Okvirnoga
zakona'. -/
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

/-- SBK čl. 39 st. 2: 'U toku školovanja učenik može, na zahtjev roditelja ili staratelja, prelaziti iz jedne u drugu
osnovnu školu.'

Conditions encoded: during schooling; the parents' request; on the `procedureOnly` reading also the Ministry's exemption.
Allowed: attendance of the other public school. -/
def sbkMove (m : MoveReading) : Norm Pupil School :=
  ({ source := sbkSource "čl. 39 st. 2"
     applies := fun p => p.atEnrolment = false ∧ p.parentsRequested = true ∧
       (m = .procedureOnly → p.ministryExempted = true)
     allows := fun _ s => s = .otherPublic } : Permission Pupil School).toNorm

/-- Witness: a fourth-grader of public school A in Vitez, living in A's area. The parents ask for a move to public school
B, in another area, because it is nearer to their work. The family does not move house and nobody asks the Ministry. -/
def witness : Pupil :=
  { compulsoryAge := true, parentsRequested := true, otherOutsideArea := true, ministryExempted := false,
    atEnrolment := false }

theorem framework_applies : (frameworkAttendance .attendance).applies witness := by
  refine ⟨⟨rfl, fun h => by cases h⟩, ?_⟩
  intro e he
  simp only [frameworkAttendance, List.mem_singleton] at he
  subst he
  simp [exemption, witness]

/-- On the `attendance` and `onRequest` readings both norms govern the witness: the cantonal law allows the move to
school B on the parents' request, the framework requires attendance of a school of the pupil's area, and no ministry has
exempted the pupil. Different legal orders, no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkAttendance .attendance) (sbkMove .onRequest) :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => by cases h⟩,
    ⟨.otherPublic, rfl, by
      intro hx
      rcases hx with hx | hx | hx
      · cases hx
      · cases hx
      · exact Bool.noConfusion hx.2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If framework čl. 12 fixes the school at enrolment only, there is no conflict. -/
theorem no_conflict_enrolmentOnly (m : MoveReading) :
    ¬ GenuineConflict (frameworkAttendance .enrolmentOnly) (sbkMove m) := by
  intro ⟨_, ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨h2, _⟩, _⟩, _⟩, _⟩
  rw [h1 rfl] at h2
  exact Bool.noConfusion h2

/-- If SBK čl. 39 st. 2 is only the procedure of a move the Ministry exempted the pupil for, there is no conflict. -/
theorem no_conflict_procedureOnly (r : Reading) :
    ¬ GenuineConflict (frameworkAttendance r) (sbkMove .procedureOnly) := by
  intro ⟨_, hc, _⟩
  exact not_collide_of_defeated_left
    ⟨exemption, List.mem_singleton.mpr rfl, hc.2.1.1.2.1, hc.2.1.1.2.2 rfl⟩ hc

/-- Control: a pupil the ministry exempted at the parents' request. -/
theorem no_collision_exempted (r : Reading) (m : MoveReading) (p : Pupil) (h1 : p.parentsRequested = true)
    (h2 : p.ministryExempted = true) : ¬ Collide (frameworkAttendance r) (sbkMove m) p :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, h1, h2⟩

/-- Control: a move to a school that also serves the pupil's own area is no collision. -/
theorem compliant_same_area (r : Reading) (m : MoveReading) (p : Pupil) (h : p.otherOutsideArea = false) :
    ¬ Collide (frameworkAttendance r) (sbkMove m) p := by
  intro ⟨_, _, s, hs, hn⟩
  exact hn (Or.inr (Or.inr ⟨hs, h⟩))

end BihLaw.Findings.Bih1061
