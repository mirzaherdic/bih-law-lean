import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1062: Moving a pupil of compulsory school age to another school: attending the particular school is compulsory, an exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Srednjobosanski kanton allows, as an educational-disciplinary measure, 'premještaj u drugu najbližu osnovnu školu na području iste općine', which that school must accept (Zakon o osnovnoj školi čl. 55 st. 1, 2)

Formalized in MH-918. The cantonal act is read in 11/01 with 17/04 applied (corpus `meta.json`); čl. 6–12 and 92–99 are
missing from the source, so nothing here rests on a rule being absent.

Okvirni zakon čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim
ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na
zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja
određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u
interesu djeteta.'

SBK čl. 55 st. 1: 'Učeniku koji se neprimjereno odnosi prema učenju, nastavnicima, drugim učenicima, slobodnim
aktivnostima te školskoj imovini, mogu se izreći odgojno-disciplinske mjere.' st. 2, last item: 'premještaj u drugu
najbližu osnovnu školu na području iste općine, koja je obavezna primiti takvog učenika, izuzev škola čiji osnivač nije
Kanton.' st. 3: the measure holds for the school year in which it is imposed. st. 4: the parents' appeal under the
school's general act. st. 5: the breaches and the procedure are in the school's rules. čl. 83 st. 2: the teachers'
council 'razmatra odgojno-disciplinske mjere i donosi odgovarajuće odluke'.

Modelling choices.
* Situation: a pupil of the public primary school of the area where the pupil lives. Conduct: the school the pupil
  attends in the school year for which the measure holds (st. 3).
* **The reading decides** (`Reading`, as in BIH-0728, BIH-0782 and BIH-0823). On `attendance` framework čl. 12 st. 2 binds
  through compulsory schooling: it speaks of attending ('Pohađanje'), st. 3 of an exemption 'od obaveze pohađanja', and
  st. 2 closes the exceptions ('kao što je to predviđeno ovim zakonom', the framework law). On `enrolmentOnly` čl. 12
  fixes the school at enrolment and leaves discipline to the cantons and the schools (čl. 38, 50, 55); then nothing
  collides (`no_conflict_enrolmentOnly`).
* A disciplinary transfer is not the exemption of st. 3, which the ministry grants on the parents' request to protect the
  child's rights. The exception is written without its open terms, which only narrows the framework norm.
* 'neprimjereno odnosi' is an open term the school determines.
* The act sets no grade and no order of measures. The school's rules (st. 5) are not in corpus: that they are met is a
  condition of the permission, as is that the decision is final (st. 4).
* The receiving school is one the Canton founded, in the same municipality. If it also serves the pupil's area the
  transfer honours čl. 12 (`compliant_same_area`).
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1062

/-- A pupil of the public primary school of the area where the pupil lives, in Srednjobosanski kanton. -/
structure Pupil where
  /-- 'u dobi obaveznog pohađanja nastave'. -/
  compulsoryAge : Bool
  /-- The transfer was imposed under SBK čl. 55 st. 2. -/
  transferImposed : Bool
  /-- The decision is final: no appeal, or the appeal was refused (SBK čl. 55 st. 4). -/
  decisionFinal : Bool
  /-- The school's rules on breaches and procedure are met (SBK čl. 55 st. 5). -/
  schoolRulesMet : Bool
  /-- The nearest other school lies in the same municipality. -/
  sameMunicipality : Bool
  /-- The Canton founded the nearest other school. -/
  foundedByCanton : Bool
  /-- The nearest other school lies outside the enrolment area where the pupil lives. -/
  otherOutsideArea : Bool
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
  /-- 'druga najbliža osnovna škola na području iste općine'. -/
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

def sbkSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04",
    article := article }

/-- SBK čl. 55 st. 1. -/
def improperConduct : OpenTerm Pupil :=
  { term := "neprimjereno odnosi prema učenju, nastavnicima, drugim učenicima, slobodnim aktivnostima te školskoj imovini"
    source := sbkSource "čl. 55 st. 1"
    decidedBy := "the teachers' council of the school (čl. 83 st. 2), on appeal the body the school's general act names"
    why := "the law does not say which conduct is improper; the school's rules specify the breaches (st. 5)" }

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
      s = .area ∨ s = .privateSchool ∨ (s = .nearestOther ∧ p.otherOutsideArea = false) }

/-- SBK čl. 55 st. 2, last item, with st. 1, 4 and 5: 'premještaj u drugu najbližu osnovnu školu na području iste općine,
koja je obavezna primiti takvog učenika, izuzev škola čiji osnivač nije Kanton.'

Conditions encoded: improper conduct (open term); the measure imposed, final and in line with the school's rules; the
receiving school in the same municipality and founded by the Canton; a pupil during schooling. Allowed: attendance of
the nearest other school. -/
def sbkTransfer : Norm Pupil School :=
  ({ source := sbkSource "čl. 55 st. 2"
     applies := fun p => improperConduct.Holds p ∧ p.transferImposed = true ∧ p.decisionFinal = true ∧
       p.schoolRulesMet = true ∧ p.sameMunicipality = true ∧ p.foundedByCanton = true ∧ p.atEnrolment = false
     allows := fun _ s => s = .nearestOther } : Permission Pupil School).toNorm

/-- Witness: a seventh-grader of public school A in Bugojno, living in A's area, repeatedly damages school property. The
teachers' council moves the pupil to public school B, the nearest other school of the municipality, founded by the Canton,
whose area does not include the pupil's home. The decision is final. Nobody asked the Ministry for an exemption. -/
def witness : Pupil :=
  { compulsoryAge := true, transferImposed := true, decisionFinal := true, schoolRulesMet := true,
    sameMunicipality := true, foundedByCanton := true, otherOutsideArea := true, parentsRequested := false,
    ministryExempted := false, atEnrolment := false }

theorem framework_applies : (frameworkAttendance .attendance).applies witness := by
  refine ⟨⟨rfl, fun h => by cases h⟩, ?_⟩
  intro e he
  simp only [frameworkAttendance, List.mem_singleton] at he
  subst he
  simp [exemption, witness]

/-- If the school determines the conduct to be improper (`h`), on the `attendance` reading both norms govern the witness:
the cantonal law lets the pupil be moved to school B, the framework requires attendance of a school of the pupil's area,
and no exemption was asked for or granted. Different legal orders, no deferring clause: genuine. -/
theorem conflict (h : Determined [improperConduct] witness) :
    GenuineConflict (frameworkAttendance .attendance) sbkTransfer :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨h _ (by simp), rfl, rfl, rfl, rfl, rfl, rfl⟩,
    ⟨.nearestOther, rfl, by
      intro hx
      rcases hx with hx | hx | hx
      · cases hx
      · cases hx
      · exact Bool.noConfusion hx.2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `enrolmentOnly` reading there is no conflict: the framework norm governs the enrolment, the measure a pupil
during schooling. -/
theorem no_conflict_enrolmentOnly : ¬ GenuineConflict (frameworkAttendance .enrolmentOnly) sbkTransfer := by
  intro ⟨_, ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, _, _, _, _, _, h2⟩, _⟩, _⟩, _⟩
  rw [h1 rfl] at h2
  exact Bool.noConfusion h2

/-- Control: where the ministry exempted the pupil at the parents' request, the framework norm is defeated. -/
theorem no_collision_exempted (r : Reading) (p : Pupil) (h1 : p.parentsRequested = true)
    (h2 : p.ministryExempted = true) : ¬ Collide (frameworkAttendance r) sbkTransfer p :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, h1, h2⟩

/-- Control: a transfer to a school that also serves the pupil's own area is no collision. -/
theorem compliant_same_area (r : Reading) (p : Pupil) (h : p.otherOutsideArea = false) :
    ¬ Collide (frameworkAttendance r) sbkTransfer p := by
  intro ⟨_, _, s, hs, hn⟩
  exact hn (Or.inr (Or.inr ⟨hs, h⟩))

end BihLaw.Findings.Bih1062
