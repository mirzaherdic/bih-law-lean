import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0782: Moving a pupil of compulsory school age to another school: attending the particular school is compulsory, an exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Županija Zapadnohercegovačka lets the teachers' council impose 'premještaj … u drugu školu' as a pedagogical measure in any grade, the school board deciding the appeal finally (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 71 st. 3, 8, 9)

Formalized in MH-798. The cantonal act is read in 20/17 with 11/24 applied (corpus `meta.json`).

Okvirni zakon čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim
ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na
zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja
određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u
interesu djeteta.'

Zakon o odgoju i obrazovanju u osnovnoj školi čl. 71 st. 3: 'Zbog povreda dužnosti, neispunjavanja obveza i nasilničkog
ponašanja učeniku se izriču pedagoške mjere: opomena, ukor, strogi ukor i premještaj, koji uključuje premještaj u drugi
odjel i/ili u drugu školu. … strogi ukor i premještaj izriče učiteljsko vijeće.' st. 5: the minister's rulebook sets the
manner, procedure and grounds. st. 6, 7, 10: the parents may appeal; on a transfer the school board decides finally.
st. 8: the council designates the school, 'koja mora biti na području iste jedinice lokalne samouprave'. st. 9: the
measures 'odnose se na tekuću školsku godinu', except a transfer imposed for violence, on which the pupil 'trajno gubi
pravo odgoja i obrazovanja … u toj školi'.

Modelling choices.
* Situation: a pupil of a public primary school of the canton, the school of the area where the pupil lives, and the
  facts of both articles. Conduct: the school the pupil attends.
* **The reading decides** (`Reading`, as in BIH-0728). On `attendance` framework čl. 12 st. 2 binds through compulsory
  schooling: st. 2 speaks of attending ('Pohađanje'), st. 3 of an exemption 'od obaveze pohađanja', and st. 2 closes the
  exceptions ('kao što je to predviđeno ovim zakonom'). On `enrolmentOnly` čl. 12 fixes the school at enrolment and
  leaves discipline to the cantons and the schools (čl. 38, 50); then nothing collides (`no_conflict_enrolmentOnly`).
* A disciplinary transfer is not the exemption of st. 3, which the ministry grants on the parents' request to protect
  the child's rights. The exception is written without its open terms, which only narrows the framework norm.
* The grounds of čl. 71 st. 3 are an open term the teachers' council determines. The rulebook of st. 5 is not in corpus:
  that its grounds and procedure are met is a condition of the permission (`rulebookMet`), true in the witness.
* Unlike the BPK measure of BIH-0728, it reaches every grade, needs no milder measure first by the act's own words, and
  the Ministry has no part in it.
* If the designated school serves the pupil's own area the transfer honours čl. 12 (`compliant_same_area`).
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0782

/-- A pupil of the public primary school of the area where the pupil lives, in Županija Zapadnohercegovačka. -/
structure Pupil where
  /-- 'u dobi obaveznog pohađanja nastave'. -/
  compulsoryAge : Bool
  /-- The teachers' council imposed a transfer to another school (ŽZH čl. 71 st. 3). -/
  transferImposed : Bool
  /-- The grounds and procedure of the minister's rulebook are met (ŽZH čl. 71 st. 5). -/
  rulebookMet : Bool
  /-- No appeal was filed, or the school board refused it (ŽZH čl. 71 st. 6, 7, 10). -/
  appealsClosed : Bool
  /-- The designated school lies in the same unit of local self-government (ŽZH čl. 71 st. 8). -/
  sameMunicipality : Bool
  /-- It is still the school year in which the measure was imposed (ŽZH čl. 71 st. 9). -/
  sameSchoolYear : Bool
  /-- The measure was imposed for violence towards another (ŽZH čl. 71 st. 9). -/
  forViolence : Bool
  /-- The designated school lies outside the enrolment area where the pupil lives. -/
  designatedOutsideArea : Bool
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
  /-- The school the teachers' council designated (ŽZH čl. 71 st. 8). -/
  | designated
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

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24",
    article := article }

/-- ŽZH čl. 71 st. 3. -/
def breach : OpenTerm Pupil :=
  { term := "Zbog povreda dužnosti, neispunjavanja obveza i nasilničkog ponašanja"
    source := zzhSource "čl. 71 st. 3"
    decidedBy := "the teachers' council imposing the measure, on appeal the school board"
    why := "the law does not say which conduct is grave enough for a transfer; it leaves the grounds to a rulebook (st. 5)" }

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
      s = .area ∨ s = .privateSchool ∨ (s = .designated ∧ p.designatedOutsideArea = false) }

/-- ŽZH čl. 71 st. 3, 5 to 10: '… učeniku se izriču pedagoške mjere: … premještaj, koji uključuje premještaj u drugi
odjel i/ili u drugu školu'; 'učiteljsko vijeće određuje školu u koju se učenik premješta, a koja mora biti na području
iste jedinice lokalne samouprave'.

Conditions encoded: a ground of st. 3; the transfer imposed; the rulebook met (st. 5); appeals closed (st. 6, 7, 10);
the designated school in the same municipality (st. 8); the same school year, or violence (st. 9); a pupil during
schooling. Allowed: attendance of the designated school. -/
def zzhTransfer : Norm Pupil School :=
  ({ source := zzhSource "čl. 71 st. 3"
     applies := fun p => breach.Holds p ∧ p.transferImposed = true ∧ p.rulebookMet = true ∧ p.appealsClosed = true ∧
       p.sameMunicipality = true ∧ (p.sameSchoolYear = true ∨ p.forViolence = true) ∧ p.atEnrolment = false
     allows := fun _ s => s = .designated } : Permission Pupil School).toNorm

/-- Witness: a seventh-grader of public school A in Posušje, whose area includes the pupil's home, assaults another
pupil. The teachers' council transfers the pupil to school B of the same municipality, whose area does not include the
home; the school board refuses the parents' appeal. Nobody asked the Ministry for an exemption. -/
def witness : Pupil :=
  { compulsoryAge := true, transferImposed := true, rulebookMet := true, appealsClosed := true,
    sameMunicipality := true, sameSchoolYear := true, forViolence := true, designatedOutsideArea := true,
    parentsRequested := false, ministryExempted := false, atEnrolment := false }

theorem framework_applies : (frameworkAttendance .attendance).applies witness := by
  refine ⟨⟨rfl, fun h => by cases h⟩, ?_⟩
  intro e he
  simp only [frameworkAttendance, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h.1

/-- If the teachers' council determines that the pupil's conduct is a ground of čl. 71 st. 3 (`h`), on the `attendance`
reading both norms govern the witness: the cantonal law lets the pupil be moved to school B, the framework requires
attendance of a school of the pupil's area, and no exemption was asked for or granted. Different legal orders, no
deferring clause: genuine. -/
theorem conflict (h : Determined [breach] witness) :
    GenuineConflict (frameworkAttendance .attendance) zzhTransfer :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨h _ (by simp), rfl, rfl, rfl, rfl, Or.inl rfl, rfl⟩,
    ⟨.designated, rfl, by
      intro hx
      rcases hx with hx | hx | hx
      · cases hx
      · cases hx
      · exact Bool.noConfusion hx.2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `enrolmentOnly` reading there is no conflict: the framework norm governs the enrolment, the measure a pupil
during schooling. -/
theorem no_conflict_enrolmentOnly : ¬ GenuineConflict (frameworkAttendance .enrolmentOnly) zzhTransfer := by
  intro ⟨_, ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, _, _, _, _, _, h2⟩, _⟩, _⟩, _⟩
  rw [h1 rfl] at h2
  exact Bool.noConfusion h2

/-- Control: where the ministry exempted the child at the parents' request, the framework norm is defeated. -/
theorem no_collision_exempted (r : Reading) (p : Pupil) (h1 : p.parentsRequested = true)
    (h2 : p.ministryExempted = true) : ¬ Collide (frameworkAttendance r) zzhTransfer p :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, h1, h2⟩

/-- Control: a transfer to a school within the pupil's own enrolment area is no collision. -/
theorem compliant_same_area (r : Reading) (p : Pupil) (h : p.designatedOutsideArea = false) :
    ¬ Collide (frameworkAttendance r) zzhTransfer p := by
  intro ⟨_, _, ⟨s, hs, hn⟩⟩
  exact hn (Or.inr (Or.inr ⟨hs, h⟩))

end BihLaw.Findings.Bih0782
