import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0822: Leaving the catchment-area school: attendance at the area school is compulsory, an exemption only by the competent ministry, on the parents' request, in exceptional cases where needed to protect the child's rights (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Kanton Sarajevo lets a public school enrol a pupil resident in another catchment area 'samo uz prethodnu saglasnost Ministarstva', with no condition on the reason (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 62 st. 7)

Formalized in MH-812.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 12 st. 1: 'Sve
javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom
području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu
ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na zahtjev roditelja djeteta, nadležno
ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja određene škole iz ovog člana, ako je to
potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta.' čl. 1 st. 16: the
education authorities of the cantons and the schools 'obavezni su primjenjivati i poštivati principe i norme utvrđene
ovim zakonom'.

Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 27/24),
čl. 62 st. 1: 'Školsko područje za osnovnu školu je prostorno područje s kojeg se učenici upisuju u određenu školu na
osnovu prebivališta.' st. 7: 'U školu kao javnu ustanovu može se upisati i učenik koji ima prebivalište na području druge
općine/školskog područja na teritoriji Kantona, odnosno na teritoriji BiH, samo uz prethodnu saglasnost Ministarstva, pri
čemu prednost upisa imaju učenici koji pripadaju školskom području škole.'

Modelling choices.
* Situation: a child who lives (and has its registered residence) in the catchment area of a public primary school in
  Kanton Sarajevo, and the facts of KS st. 7 and framework st. 3: the parents' request, the Ministry's prior consent,
  room in the other school after the pupils of its own area.
* Conduct: the school the child is enrolled in and attends: the area school, another public school, or a private one.
* The framework norm: st. 1 with st. 2, a duty to attend the area school, a private school being the alternative of
  st. 2. St. 3 is its `Exception` with all its conditions, since st. 2 recognises only an exemption 'kao što je to
  predviđeno ovim zakonom'. The same ministry gives the KS consent and the framework's exemption, so the consent counts
  as the exemption wherever those conditions are met.
* The three assessments of st. 3 ('u iznimnim slučajevima', the need to protect the child's rights, the child's best
  interest) are open terms. The theorem takes as hypothesis that they are **not all** met in the witness, a case decided
  on the parents' convenience. `no_collision_exempted` shows that where all are met there is no collision.
* The cantonal norm: st. 7 as a permission. It names no ground for the consent. That the Ministry may apply the
  framework's test on its own does not narrow what the law allows. The priority of the area's own pupils is a condition
  (`roomLeft`). St. 7 names no request of the parents; the witness has one.
* Not modelled: parallel schools and centres (KS čl. 62 st. 2, their area is the whole canton) and pupils living outside
  the canton.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0822

/-- A child living in the catchment area of a public primary school in Kanton Sarajevo. -/
structure Child where
  compulsoryAge : Bool
  /-- The parents asked for enrolment in a public school of another area. -/
  parentsRequested : Bool
  /-- The Ministry gave its prior consent to that enrolment (KS čl. 62 st. 7). -/
  ministryConsented : Bool
  /-- The other school has room after the pupils of its own area (KS čl. 62 st. 7). -/
  roomLeft : Bool
  deriving Repr

/-- The school the child is enrolled in and attends. -/
inductive School where
  | catchment
  | otherPublic
  | privateSchool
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

/-- Framework čl. 12 st. 3. -/
def exceptionalCase : OpenTerm Child :=
  { term := "u iznimnim slučajevima"
    source := frameworkSource "čl. 12 st. 3"
    decidedBy := "the competent ministry deciding the parents' request, under court review"
    why := "the law gives no criterion for an exceptional case" }

/-- Framework čl. 12 st. 3, first of the two joined conditions. -/
def rightsNeed : OpenTerm Child :=
  { term := "potrebno da bi se zaštitila prava djeteta"
    source := frameworkSource "čl. 12 st. 3"
    decidedBy := "the competent ministry deciding the parents' request, under court review"
    why := "the law does not say which rights are meant or when leaving the area school is needed to protect them" }

/-- Framework čl. 12 st. 3, second of the two joined conditions. -/
def bestInterest : OpenTerm Child :=
  { term := "najbolje u interesu djeteta"
    source := frameworkSource "čl. 12 st. 3"
    decidedBy := "the competent ministry deciding the parents' request, under court review"
    why := "what is best for the child is an assessment of the single case" }

/-- The assessments framework čl. 12 st. 3 asks for, all of them. -/
def exemptionTest (c : Child) : Prop :=
  exceptionalCase.Holds c ∧ rightsNeed.Holds c ∧ bestInterest.Holds c

/-- Framework čl. 12 st. 3: 'Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete
izuzeti od obaveze pohađanja određene škole …, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je
to najbolje u interesu djeteta.' -/
def exemption : Exception Child :=
  { source := frameworkSource "čl. 12 st. 3"
    holds := fun c => c.parentsRequested = true ∧ c.ministryConsented = true ∧ exemptionTest c }

/-- Framework čl. 12 st. 1 with st. 2: 'Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom
području u kojem su nastanjeni.'; 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili
je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.'

Conditions encoded: compulsory school age. Exception: st. 3. Compliant: the area school, or a private school. -/
def frameworkCatchment : Norm Child School :=
  { source := frameworkSource "čl. 12 st. 2"
    scope := fun c => c.compulsoryAge = true
    exceptions := [exemption]
    deontic := .duty fun _ s => s = .catchment ∨ s = .privateSchool }

/-- KS čl. 62 st. 7: 'U školu kao javnu ustanovu može se upisati i učenik koji ima prebivalište na području druge
općine/školskog područja na teritoriji Kantona …, samo uz prethodnu saglasnost Ministarstva, pri čemu prednost upisa
imaju učenici koji pripadaju školskom području škole.'

Conditions encoded: a child of compulsory school age, the Ministry's prior consent, room left after the area's own
pupils. Allowed: enrolment in the public school of another area. -/
def ksConsent : Norm Child School :=
  ({ source := ksSource "čl. 62 st. 7"
     applies := fun c => c.compulsoryAge = true ∧ c.ministryConsented = true ∧ c.roomLeft = true
     allows := fun _ s => s = .otherPublic } : Permission Child School).toNorm

/-- Witness: a first-grader lives in the area of a public primary school in Novi Grad. The parents ask for enrolment in a
public school in Centar, near their workplace; nothing threatens the child's rights at the area school. The Ministry
consents, and the school in Centar has room after its own pupils. -/
def witness : Child :=
  { compulsoryAge := true, parentsRequested := true, ministryConsented := true, roomLeft := true }

/-- If the framework's test for an exemption is not met in the witness (`h`, for the ministry to determine), both norms
govern: Kanton Sarajevo allows the enrolment in the other school on the Ministry's consent alone, and the framework still
requires the area school. Different legal orders, no deferring clause: genuine. -/
theorem conflict (h : ¬ exemptionTest witness) : GenuineConflict frameworkCatchment ksConsent :=
  ⟨witness, ⟨⟨rfl, by
      intro e he
      simp only [frameworkCatchment, List.mem_singleton] at he
      subst he
      exact fun hx => h hx.2.2⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨.otherPublic, rfl, by intro h; cases h with | inl h => cases h | inr h => cases h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the framework's test is met, the Ministry's consent is the framework's exemption. -/
theorem no_collision_exempted (h : exemptionTest witness) :
    ¬ Collide frameworkCatchment ksConsent witness :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, rfl, rfl, h⟩

/-- Control: without the Ministry's consent the cantonal permission does not govern. -/
theorem no_collision_without_consent :
    ¬ Collide frameworkCatchment ksConsent { witness with ministryConsented := false } := by
  intro ⟨_, ⟨⟨_, h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0822
