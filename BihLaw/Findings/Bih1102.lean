import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1102: Moving a pupil of compulsory school age to another school: attending the particular school is compulsory, an exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Hercegovačko-neretvanski kanton imposes 'premještaj u drugu školu' as a pedagogical measure, and the nearest other school must take the pupil (Zakon o osnovnom odgoju i obrazovanju čl. 73 st. 2, 3)

Formalized in MH-925. **The cantonal text is unofficial**: the consolidation to 7/16 of the Zavod za školstvo Mostar with 7/22 from the Assembly's
minutes (corpus `meta.json`). No gazette page was found.

Okvirni zakon čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim
ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na
zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja
određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u
interesu djeteta.'

HNK čl. 73 st. 2: 'Učeniku koji se neprimjereno odnosi prema učenju, učiteljima, si drugim djelatnicima škole, učenicima i
školskoj imovini izriču se pedagoške mjere: opomena, ukor, strogi ukor i premještaj u drugu školu.' st. 3: 'Aktom o
izrečenoj pedagoškoj mjeri premještaja u drugu školu obvezno se određuje najbliža druga osnovna škola koja je dužna
primiti učenika radi nastavka osnovnog školovanja.' čl. 74 st. 3: 'Način, postupak, vrstu pedagoške mjere i organe za
izricanje pedagoških mjera bliže uređuje škola općim aktom.' čl. 75: appeal to the school's second-instance body, then an
objection to the Ministry within three days; 'Ulaganje prigovora odlaže izvršenje izrečene mjere.' The second
consolidation, which two schools post, says the same in čl. 73.

Modelling choices.
* Situation: a pupil of the public primary school of the area where the pupil lives. Conduct: the school the pupil attends.
* **The reading decides** (`Reading`, as in BIH-0728, BIH-0782 and BIH-0823). On `attendance` framework čl. 12 st. 2 binds
  through compulsory schooling: st. 2 speaks of attending ('Pohađanje'), st. 3 of an exemption 'od obaveze pohađanja', and
  st. 2 closes the exceptions ('kao što je to predviđeno ovim zakonom'). On `enrolmentOnly` čl. 12 fixes the school at
  enrolment and leaves discipline to the cantons and the schools; then nothing collides (`no_conflict_enrolmentOnly`).
* A disciplinary transfer is not the exemption of st. 3, which the ministry grants on the parents' request to protect the
  child's rights. The Ministry's part under čl. 75 st. 2 is a decision on an objection against the move. The exception is
  written without its open terms, which only narrows the framework norm.
* 'neprimjereno odnosi' is an open term: the act gives no criteria and leaves the measures to the school's general act.
* The school's general act is not in corpus: that its grounds and procedure are met is a condition of the permission.
* If the nearest other school also serves the pupil's area the transfer honours čl. 12 (`compliant_same_area`).
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of the cited provisions orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1102

/-- A pupil of the public primary school of the area where the pupil lives, in Hercegovačko-neretvanski kanton. -/
structure Pupil where
  /-- 'u dobi obaveznog pohađanja nastave'. -/
  compulsoryAge : Bool
  /-- The transfer was imposed by an act that names the nearest other primary school (HNK čl. 73 st. 2, 3). -/
  transferImposed : Bool
  /-- The grounds, procedure and body are those of the school's general act (HNK čl. 74 st. 3). -/
  generalActMet : Bool
  /-- The measure can be carried out: no appeal or objection was lodged, or it was refused (HNK čl. 75). -/
  enforceable : Bool
  /-- The nearest other school lies outside the enrolment area where the pupil lives. -/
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
  /-- 'najbliža druga osnovna škola'. -/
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

def hnkSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22",
    article := article }

/-- HNK čl. 73 st. 2. -/
def improperConduct : OpenTerm Pupil :=
  { term := "neprimjereno odnosi prema učenju, učiteljima, si drugim djelatnicima škole, učenicima i školskoj imovini"
    source := hnkSource "čl. 73 st. 2"
    decidedBy := "the school's body imposing the measure, then its second-instance body and, on objection, the Ministry"
    why := "the law gives no criteria for improper conduct or for the choice among the measures" }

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
      s = .area ∨ s = .privateSchool ∨ (s = .nearestOther ∧ p.nearestOutsideArea = false) }

/-- HNK čl. 73 st. 2 and 3 with čl. 74 st. 3 and čl. 75: 'izriču se pedagoške mjere: … premještaj u drugu školu'; 'najbliža
druga osnovna škola koja je dužna primiti učenika'.

Conditions encoded: improper conduct (open term); the transfer imposed, naming the nearest other school; the school's
general act met; the measure enforceable; a pupil during schooling. Allowed: attendance of the nearest other school. -/
def hnkTransfer : Norm Pupil School :=
  ({ source := hnkSource "čl. 73 st. 2"
     applies := fun p => improperConduct.Holds p ∧ p.transferImposed = true ∧ p.generalActMet = true ∧
       p.enforceable = true ∧ p.atEnrolment = false
     allows := fun _ s => s = .nearestOther } : Permission Pupil School).toNorm

/-- Witness: a seventh-grader of public primary school A in Mostar, whose area includes the pupil's home, repeatedly
damages school property. A imposes the transfer to school B, the nearest other school, whose area does not include the
home. The parents do not appeal, and nobody asked the Ministry for an exemption. -/
def witness : Pupil :=
  { compulsoryAge := true, transferImposed := true, generalActMet := true, enforceable := true,
    nearestOutsideArea := true, parentsRequested := false, ministryExempted := false, atEnrolment := false }

theorem framework_applies : (frameworkAttendance .attendance).applies witness := by
  refine ⟨⟨rfl, fun h => by cases h⟩, ?_⟩
  intro e he
  simp only [frameworkAttendance, List.mem_singleton] at he
  subst he
  simp [exemption, witness]

/-- If the school determines the conduct as improper (`h`), on the `attendance` reading both norms govern the witness: the
cantonal law lets the pupil be moved to school B, the framework requires attendance of a school of the pupil's area, and no
exemption was asked for or granted. Different legal orders, no deferring clause: genuine. -/
theorem conflict (h : Determined [improperConduct] witness) :
    GenuineConflict (frameworkAttendance .attendance) hnkTransfer :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨h _ (by simp), rfl, rfl, rfl, rfl⟩,
    ⟨.nearestOther, rfl, by
      intro hx
      rcases hx with hx | hx | hx
      · cases hx
      · cases hx
      · exact Bool.noConfusion hx.2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `enrolmentOnly` reading there is no conflict: the framework norm governs the enrolment, the measure a pupil
during schooling. -/
theorem no_conflict_enrolmentOnly : ¬ GenuineConflict (frameworkAttendance .enrolmentOnly) hnkTransfer := by
  intro ⟨_, ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, _, _, _, h2⟩, _⟩, _⟩, _⟩
  rw [h1 rfl] at h2
  exact Bool.noConfusion h2

/-- Control: where the ministry exempted the child at the parents' request, the framework norm is defeated. -/
theorem no_collision_exempted (r : Reading) (p : Pupil) (h1 : p.parentsRequested = true)
    (h2 : p.ministryExempted = true) : ¬ Collide (frameworkAttendance r) hnkTransfer p :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, h1, h2⟩

/-- Control: while an objection suspends the measure (HNK čl. 75 st. 3) nothing collides. -/
theorem no_collision_suspended (r : Reading) (p : Pupil) (h : p.enforceable = false) :
    ¬ Collide (frameworkAttendance r) hnkTransfer p := by
  intro ⟨_, ⟨⟨_, _, _, h4, _⟩, _⟩, _⟩
  rw [h] at h4
  exact Bool.noConfusion h4

/-- Control: a transfer to a school that also serves the pupil's own area is no collision. -/
theorem compliant_same_area (r : Reading) (p : Pupil) (h : p.nearestOutsideArea = false) :
    ¬ Collide (frameworkAttendance r) hnkTransfer p := by
  intro ⟨_, _, ⟨s, hs, hn⟩⟩
  exact hn (Or.inr (Or.inr ⟨hs, h⟩))

end BihLaw.Findings.Bih1102
