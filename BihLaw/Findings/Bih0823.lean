import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0823: Moving a pupil of compulsory school age to another school: attending the particular school is compulsory, an exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 2, 3) vs Kanton Sarajevo lets the teachers' council impose on a pupil of grades V–IX the measure 'premještaj u drugu najbližu osnovnu školu na području općine, odnosno Kantona', which the nearest school must accept (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 94 st. 2 tač. f, st. 3, 4, čl. 95 st. 1)

Formalized in MH-813. The cantonal act is read as published in 27/24 (no amendment, corpus `meta.json`).

Okvirni zakon čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim
ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na
zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja
određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u
interesu djeteta.'

KS čl. 94 st. 1: measures for graver breaches, among them 'd) izazivanje, podstrekivanje ili učestvovanje u tuči'. st. 2
tač. f: 'mjera "premještaj u drugu najbližu osnovnu školu na području općine, odnosno Kantona"'. st. 3: 'Mjera premještanja
u drugu najbližu školu na području općine, odnosno Kantona, može se izreći dva puta samo za učenike od petog do devetog
razreda osnovne škole, isključivo nakon što su prethodno preduzete sve odgojno-obrazovne metode u korekciji ponašanja
učenika.' st. 4: the nearest school 'obavezna je primiti učenika' after the final decision. st. 6: measures are imposed
gradually, except for the breaches of st. 1 tač. b) to g) and j). st. 7: the transfer outlasts the school year. čl. 95
st. 1: 'izriče nastavničko vijeće posebnim rješenjem'; st. 2, 5: appeal to the school board, whose decision is final.

Modelling choices.
* Situation: a pupil of a regular public primary school, the school of the area where the pupil lives. Parallel (music,
  ballet) schools and centres, whose area is the whole Canton (KS čl. 62 st. 2), and pupils admitted from another area
  (čl. 62 st. 7) are outside it. Conduct: the school the pupil attends.
* **The reading decides** (`Reading`, as in BIH-0728 and BIH-0782). On `attendance` framework čl. 12 st. 2 binds through
  compulsory schooling: st. 2 speaks of attending ('Pohađanje'), st. 3 of an exemption 'od obaveze pohađanja', and st. 2
  closes the exceptions ('kao što je to predviđeno ovim zakonom'). On `enrolmentOnly` čl. 12 fixes the school at enrolment
  and leaves discipline to the cantons and the schools (čl. 38, 50, 55); then nothing collides (`no_conflict_enrolmentOnly`).
* A disciplinary transfer is not the exemption of st. 3, which the ministry grants on the parents' request to protect the
  child's rights. The exception is written without its open terms, which only narrows the framework norm.
* The breach is encoded as taking part in a fight (st. 1 tač. d), a ground exempt from gradual imposition (st. 6). The
  other grounds are left out, which only narrows the cantonal norm.
* That all educational methods were tried first (st. 3) is an open term: the act does not list the methods.
* The Ministry's closer rules (st. 9) are not in corpus: that they are met is a condition of the permission.
* If the nearest other school also serves the pupil's area the transfer honours čl. 12 (`compliant_same_area`).
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0823

/-- A pupil of the regular public primary school of the area where the pupil lives, in Kanton Sarajevo. -/
structure Pupil where
  /-- 'u dobi obaveznog pohađanja nastave'. -/
  compulsoryAge : Bool
  /-- Grade, 1 to 9. -/
  grade : Nat
  /-- 'izazivanje, podstrekivanje ili učestvovanje u tuči' (KS čl. 94 st. 1 tač. d). -/
  fight : Bool
  /-- How often the pupil was transferred by this measure before (KS čl. 94 st. 3, 'dva puta'). -/
  earlierTransfers : Nat
  /-- The teachers' council imposed the transfer by a special decision (KS čl. 95 st. 1). -/
  transferImposed : Bool
  /-- The decision is final: no appeal, or the school board refused it (KS čl. 94 st. 4, čl. 95 st. 2, 5). -/
  decisionFinal : Bool
  /-- The Ministry's closer rules on the measures are met (KS čl. 94 st. 9). -/
  ministryRulesMet : Bool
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
  /-- 'druga najbliža osnovna škola na području općine, odnosno Kantona'. -/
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

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24",
    article := article }

/-- KS čl. 94 st. 3. -/
def methodsExhausted : OpenTerm Pupil :=
  { term := "nakon što su prethodno preduzete sve odgojno-obrazovne metode u korekciji ponašanja učenika"
    source := ksSource "čl. 94 st. 3"
    decidedBy := "the teachers' council imposing the measure, on appeal the school board, under court review"
    why := "the law does not say which methods there are or when all of them have been tried" }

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

/-- KS čl. 94 st. 2 tač. f with st. 1, 3, 4, 9 and čl. 95 st. 1, 5: 'premještaj u drugu najbližu osnovnu školu na području
općine, odnosno Kantona'.

Conditions encoded: grades V to IX and at most one earlier transfer (st. 3); a fight (st. 1 tač. d); all methods tried
(st. 3, open term); imposed by the teachers' council; final; the Ministry's rules met; a pupil during schooling.
Allowed: attendance of the nearest other school. -/
def ksTransfer : Norm Pupil School :=
  ({ source := ksSource "čl. 94 st. 2"
     applies := fun p => 5 ≤ p.grade ∧ p.grade ≤ 9 ∧ p.earlierTransfers < 2 ∧ p.fight = true ∧
       methodsExhausted.Holds p ∧ p.transferImposed = true ∧ p.decisionFinal = true ∧ p.ministryRulesMet = true ∧
       p.atEnrolment = false
     allows := fun _ s => s = .nearestOther } : Permission Pupil School).toNorm

/-- Witness: a seventh-grader of public primary school A in Novo Sarajevo, whose area includes the pupil's home, takes
part in fights again after the school's educational methods. The teachers' council transfers the pupil to school B, the
nearest other school, whose area does not include the home; the school board refuses the parents' appeal. Nobody asked the
Ministry for an exemption. -/
def witness : Pupil :=
  { compulsoryAge := true, grade := 7, fight := true, earlierTransfers := 0, transferImposed := true,
    decisionFinal := true, ministryRulesMet := true, nearestOutsideArea := true, parentsRequested := false,
    ministryExempted := false, atEnrolment := false }

theorem framework_applies : (frameworkAttendance .attendance).applies witness := by
  refine ⟨⟨rfl, fun h => by cases h⟩, ?_⟩
  intro e he
  simp only [frameworkAttendance, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h.1

/-- If the teachers' council determines that all educational methods were tried (`h`), on the `attendance` reading both
norms govern the witness: the cantonal law lets the pupil be moved to school B, the framework requires attendance of a
school of the pupil's area, and no exemption was asked for or granted. Different legal orders, no deferring clause:
genuine. -/
theorem conflict (h : Determined [methodsExhausted] witness) :
    GenuineConflict (frameworkAttendance .attendance) ksTransfer :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl
      ⟨by decide, by decide, by decide, rfl, h _ (by simp), rfl, rfl, rfl, rfl⟩,
    ⟨.nearestOther, rfl, by
      intro hx
      rcases hx with hx | hx | hx
      · cases hx
      · cases hx
      · exact Bool.noConfusion hx.2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `enrolmentOnly` reading there is no conflict: the framework norm governs the enrolment, the measure a pupil
during schooling. -/
theorem no_conflict_enrolmentOnly : ¬ GenuineConflict (frameworkAttendance .enrolmentOnly) ksTransfer := by
  intro ⟨_, ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, _, _, _, _, _, _, _, h2⟩, _⟩, _⟩, _⟩
  rw [h1 rfl] at h2
  exact Bool.noConfusion h2

/-- Control: where the ministry exempted the child at the parents' request, the framework norm is defeated. -/
theorem no_collision_exempted (r : Reading) (p : Pupil) (h1 : p.parentsRequested = true)
    (h2 : p.ministryExempted = true) : ¬ Collide (frameworkAttendance r) ksTransfer p :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, h1, h2⟩

/-- Control: a pupil below grade V cannot receive the measure (čl. 94 st. 3). -/
theorem no_collision_below_grade_five (r : Reading) (p : Pupil) (h : p.grade < 5) :
    ¬ Collide (frameworkAttendance r) ksTransfer p := by
  intro ⟨_, ⟨⟨h5, _⟩, _⟩, _⟩
  exact Nat.not_le.mpr h h5

/-- Control: a transfer to a school that also serves the pupil's own area is no collision. -/
theorem compliant_same_area (r : Reading) (p : Pupil) (h : p.nearestOutsideArea = false) :
    ¬ Collide (frameworkAttendance r) ksTransfer p := by
  intro ⟨_, _, ⟨s, hs, hn⟩⟩
  exact hn (Or.inr (Or.inr ⟨hs, h⟩))

end BihLaw.Findings.Bih0823
