import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0862: Moving a pupil of compulsory school age to another school: attending the particular school is compulsory, an exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Kanton 10 lets the school impose 'premještaj u drugu školu' as a pedagogical-disciplinary measure in any grade, the Ministry deciding an appeal finally and designating a school that must take the pupil (Zakon o osnovnom školstvu čl. 58 st. 2, 5, 6)

Formalized in MH-3027. The cantonal act is read in 12/04 with 12/08 applied (corpus `meta.json`).

Okvirni zakon čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim
ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na
zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja
određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u
interesu djeteta.'

Zakon o osnovnom školstvu čl. 58 st. 2: 'Zbog neprimjerenog ponašanja učeniku se mogu izricati pedagoško-stegovne mjere:
opomena, ukor, strogi ukor i premještaj u drugu školu.' st. 3: the conditions, manner and procedure are in the school's
statute (not in corpus). st. 5: 'Protiv izrečene mjere premještaja u drugu školu nezadovoljna stranka ima pravo žalbe
Ministarstvu. … U slučaju kada Ministarstvo potvrdi mjeru premještaja, odredit će školu u koju se učenik premješta, a ta
škola mora primiti učenika.' st. 6: 'Odluka Ministarstva po žalbi je konačna.' čl. 42 st. 4, 5: a move to a school of
another area on the parents' request, in exceptional circumstances, is decided by the Ministry.

Modelling choices (as in BIH-0728, BIH-0782 and BIH-0823, whose framework norm is the same).
* Situation: a pupil of the public primary school of the area where the pupil lives. Conduct: the school attended.
* **The reading decides** (`Reading`). `attendance`: čl. 12 st. 2 binds through compulsory schooling. St. 1 already deals
  with enrolment, so st. 2 on attending ('Pohađanje') would otherwise add nothing; st. 3 exempts 'od obaveze pohađanja';
  st. 2 closes the exceptions with 'kao što je to predviđeno ovim zakonom'. `enrolmentOnly`: čl. 12 fixes the school at
  enrolment and leaves discipline to the cantons; then nothing collides (`no_conflict_enrolmentOnly`).
* The Ministry's confirmation on appeal is not the exemption of framework čl. 12 st. 3: nobody asked for one, and it
  upholds a sanction instead of protecting the child's rights. If it counted as one, nothing would collide
  (`no_collision_exempted`). The exception is written without its open terms, which only narrows the framework norm.
* 'neprimjereno ponašanje' is an open term. That the statute's conditions are met is a condition of the permission.
* The Ministry designates the receiving school only when it confirms the measure. `conflict` takes that case;
  `conflict_without_appeal` takes the measure nobody appealed, where the act does not say who names the school.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0862

/-- A pupil of the public primary school of the area where the pupil lives, in Kanton 10. -/
structure Pupil where
  /-- 'u dobi obaveznog pohađanja nastave'. -/
  compulsoryAge : Bool
  /-- The school imposed 'premještaj u drugu školu' (čl. 58 st. 2). -/
  transferImposed : Bool
  /-- The conditions and procedure of the school's statute were observed (čl. 58 st. 3). -/
  statuteMet : Bool
  /-- The dissatisfied party appealed to the Ministry (čl. 58 st. 5). -/
  appealed : Bool
  /-- The Ministry confirmed the measure and designated the receiving school (čl. 58 st. 5, 6). -/
  ministryConfirmed : Bool
  /-- The receiving school lies outside the enrolment area where the pupil lives. -/
  receivingOutsideArea : Bool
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
  /-- The other public school to which the pupil is moved. -/
  | receiving
  | privateSchool
  deriving Repr, DecidableEq

/-- The two readings of framework čl. 12 st. 1, 2. -/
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

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08",
    article := article }

/-- Kanton 10 čl. 58 st. 2. -/
def improperConduct : OpenTerm Pupil :=
  { term := "Zbog neprimjerenog ponašanja"
    source := k10Source "čl. 58 st. 2"
    decidedBy := "the school imposing the measure, on appeal the Ministry"
    why := "the law does not say which conduct is improper or grave enough for a transfer; it leaves the conditions to the school's statute (st. 3)" }

/-- Framework čl. 12 st. 3: 'Na zahtjev roditelja djeteta, nadležno ministarstvo može … dijete izuzeti od obaveze
pohađanja određene škole …'. -/
def exemption : Exception Pupil :=
  { source := frameworkSource "čl. 12 st. 3"
    holds := fun p => p.parentsRequested = true ∧ p.ministryExempted = true }

/-- Framework čl. 12 st. 2 with st. 1: 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu
ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.'

Conditions encoded: compulsory school age; on the `enrolmentOnly` reading also that the enrolment is at issue.
Exception: st. 3. Compliant: a school that serves the area where the pupil lives, or a private school. -/
def frameworkAttendance (r : Reading) : Norm Pupil School :=
  { source := frameworkSource "čl. 12 st. 2"
    scope := fun p => p.compulsoryAge = true ∧ (r = .enrolmentOnly → p.atEnrolment = true)
    exceptions := [exemption]
    deontic := .duty fun p s =>
      s = .area ∨ s = .privateSchool ∨ (s = .receiving ∧ p.receivingOutsideArea = false) }

/-- Kanton 10 čl. 58 st. 2, 3, 5 and 6: 'Zbog neprimjerenog ponašanja učeniku se mogu izricati pedagoško-stegovne mjere:
… premještaj u drugu školu.'

Conditions encoded: improper conduct; the transfer imposed under the statute; no appeal, or the Ministry confirmed the
measure; a pupil during schooling. Allowed: attendance of the receiving school. -/
def k10Transfer : Norm Pupil School :=
  ({ source := k10Source "čl. 58 st. 2, 5, 6"
     applies := fun p => improperConduct.Holds p ∧ p.transferImposed = true ∧ p.statuteMet = true ∧
       (p.appealed = false ∨ p.ministryConfirmed = true) ∧ p.atEnrolment = false
     allows := fun _ s => s = .receiving } : Permission Pupil School).toNorm

/-- Witness: a seventh-grader of public school A in Livno, in whose area the pupil lives, assaults another pupil. The
school imposes the transfer, the parents appeal, and the Ministry confirms the measure and designates school B in
Tomislavgrad, whose enrolment area is another. Nobody asked for an exemption. -/
def witness : Pupil :=
  { compulsoryAge := true, transferImposed := true, statuteMet := true, appealed := true, ministryConfirmed := true,
    receivingOutsideArea := true, parentsRequested := false, ministryExempted := false, atEnrolment := false }

/-- The same pupil where nobody appealed, so that no ministry acted at all. -/
def witnessNoAppeal : Pupil := { witness with appealed := false, ministryConfirmed := false }

theorem framework_applies {p : Pupil} (hage : p.compulsoryAge = true) (hreq : p.parentsRequested = false) :
    (frameworkAttendance .attendance).applies p := by
  refine ⟨⟨hage, fun h => by cases h⟩, ?_⟩
  intro e he
  simp only [frameworkAttendance, List.mem_singleton] at he
  subst he
  intro h
  exact Bool.noConfusion (hreq.symm.trans h.1)

theorem receiving_not_compliant {p : Pupil} (h : p.receivingOutsideArea = true) :
    ¬ (School.receiving = .area ∨ School.receiving = .privateSchool ∨
      (School.receiving = .receiving ∧ p.receivingOutsideArea = false)) := by
  intro hx
  rcases hx with hx | hx | hx
  · cases hx
  · cases hx
  · rw [h] at hx
    exact Bool.noConfusion hx.2

/-- If the conduct is determined to be improper (`h`), on the `attendance` reading both norms govern the witness: Kanton
10 lets the pupil be moved to school B, the framework requires attendance of the school of the pupil's area, and no
exemption was asked for or granted. Different legal orders, no deferring clause: genuine. -/
theorem conflict (h : Determined [improperConduct] witness) :
    GenuineConflict (frameworkAttendance .attendance) k10Transfer :=
  ⟨witness, ⟨framework_applies rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨h _ (by simp), rfl, rfl, Or.inr rfl, rfl⟩,
    ⟨.receiving, rfl, receiving_not_compliant rfl⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same where the parents did not appeal: the measure takes effect with no part for the Ministry. -/
theorem conflict_without_appeal (h : Determined [improperConduct] witnessNoAppeal) :
    GenuineConflict (frameworkAttendance .attendance) k10Transfer :=
  ⟨witnessNoAppeal, ⟨framework_applies rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨h _ (by simp), rfl, rfl, Or.inl rfl, rfl⟩,
    ⟨.receiving, rfl, receiving_not_compliant rfl⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `enrolmentOnly` reading there is no conflict: the framework norm governs the enrolment, the measure a pupil
during schooling. -/
theorem no_conflict_enrolmentOnly : ¬ GenuineConflict (frameworkAttendance .enrolmentOnly) k10Transfer := by
  intro ⟨_, ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, _, _, _, h2⟩, _⟩, _⟩, _⟩
  rw [h1 rfl] at h2
  exact Bool.noConfusion h2

/-- Control: with an exemption granted on the parents' request the framework norm is defeated. So nothing would collide
either if the Ministry's confirmation on the parents' appeal counted as that exemption. -/
theorem no_collision_exempted (r : Reading) :
    ¬ Collide (frameworkAttendance r) k10Transfer
      { witness with parentsRequested := true, ministryExempted := true } :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, rfl, rfl⟩

/-- Control: a receiving school that serves the area where the pupil lives honours both. -/
theorem compliant_same_area (r : Reading) :
    ¬ Collide (frameworkAttendance r) k10Transfer { witness with receivingOutsideArea := false } := by
  intro ⟨_, _, ⟨s, hs, hn⟩⟩
  exact hn (Or.inr (Or.inr ⟨hs, rfl⟩))

/-- Control: while an appeal the Ministry has not decided, or has upheld, the measure allows nothing. -/
theorem no_collision_not_confirmed (r : Reading) :
    ¬ Collide (frameworkAttendance r) k10Transfer { witness with ministryConfirmed := false } := by
  intro ⟨_, ⟨⟨_, _, _, h, _⟩, _⟩, _⟩
  revert h; decide

end BihLaw.Findings.Bih0862
