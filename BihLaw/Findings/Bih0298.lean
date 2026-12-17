import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0298: Leaving the catchment-area school: only by the competent ministry, in exceptional cases, where needed to protect the child's rights (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1-3) vs RS lets the local self-government service consent at the parents' request whenever another school is nearer or better connected (RS Zakon o osnovnom vaspitanju i obrazovanju čl. 32 st. 5)

Formalized in MH-547.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 12 st. 1: 'Sve
javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom
području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu
školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na zahtjev roditelja djeteta,
nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja određene škole iz ovog člana,
ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta.' čl. 1 st. 16:
the competent education authorities of Republika Srpska and the schools 'obavezni su primjenjivati i poštivati
principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: entity laws are to be harmonised with it.

Zakon o osnovnom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 81/22, 59/26; 59/26 applied by hand, it
changed none of the cited articles), čl. 32 st. 1: 'Sve škole sa statusom javne ustanove imaju upisno područje koje
utvrđuje ministar, na prijedlog jedinice lokalne samouprave.' st. 5: 'U slučaju da je škola čijem upisnom području
dijete ne pripada teritorijalno bliža ili saobraćajno i komunikaciono bolje povezana sa mjestom stanovanja djeteta,
nadležna služba jedinice lokalne samouprave u saradnji sa školama može, na zahtjev roditelja, dati saglasnost da dijete
bude upisano u školu kojoj ne pripada po upisnom području.' st. 6: for a school in another unit, the unit of the
child's registered residence consents.

Modelling choices.
* Situation: a child of compulsory school age in Republika Srpska who lives in the catchment area of a public primary
  school, and the facts of RS st. 5 and framework st. 3: whether a public school of another area is nearer or better
  connected, whether the parents asked, whether the competent local service (st. 5, or the unit of residence under
  st. 6) consented, and whether the competent ministry exempted the child.
* Conduct: the school the child is enrolled in and attends: the catchment-area school, another public school, or a
  private school.
* The framework norm: st. 1 with st. 2, a duty to enrol in and attend the catchment-area school, a private school
  being the alternative st. 2 allows. St. 3 is its `Exception`, written as the ministry's exemption (its conditions,
  the parents' request, 'iznimnim slučajevima', 'potrebno da bi se zaštitila prava djeteta' and the child's best
  interest, dropped, which only widens the exception and narrows the norm). The open terms of st. 3 are the
  ministry's to decide; the witness has no exemption, so the theorem rests on none of them.
* The RS norm: st. 5 as a permission to enrol the child in a public school of another area. The local service's
  consent is not the framework's exemption: st. 3 names 'nadležno ministarstvo', and the RS ministry (st. 1, 3: it
  draws the areas) takes no part in st. 5.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. No provision in corpus ranks the framework law above
  entity law; whether the State could bind the entities in education is a constitutional question this module does not
  decide. No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0298

/-- A child of compulsory school age in Republika Srpska, living in the catchment area of a public primary school. -/
structure Child where
  compulsoryAge : Bool
  /-- A public school of another catchment area is nearer to, or better connected with, the child's home. -/
  otherSchoolNearer : Bool
  /-- The parents asked for enrolment in that school. -/
  parentsRequested : Bool
  /-- The competent local self-government service consented (RS čl. 32 st. 5, 6). -/
  localConsent : Bool
  /-- The competent ministry exempted the child from attending the catchment-area school (framework čl. 12 st. 3). -/
  ministryExempted : Bool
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

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o osnovnom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 81/22, 59/26",
    article := article }

/-- Framework čl. 12 st. 3, written as the ministry's exemption. -/
def ministryExemption : Exception Child :=
  { source := frameworkSource "čl. 12 st. 3"
    holds := fun c => c.ministryExempted = true }

/-- Framework čl. 12 st. 1 with st. 2: 'Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom
području u kojem su nastanjeni.'; 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili
je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.'

Conditions encoded: a child of compulsory school age living in a public school's catchment area. Exception: st. 3.
Compliant: the catchment-area school, or a private school. -/
def frameworkCatchment : Norm Child School :=
  { source := frameworkSource "čl. 12 st. 1"
    scope := fun c => c.compulsoryAge = true
    exceptions := [ministryExemption]
    deontic := .duty fun _ s => s = .catchment ∨ s = .privateSchool }

/-- RS čl. 32 st. 5: '… nadležna služba jedinice lokalne samouprave u saradnji sa školama može, na zahtjev roditelja,
dati saglasnost da dijete bude upisano u školu kojoj ne pripada po upisnom području.'

Conditions encoded: a child of compulsory school age; a school of another area nearer or better connected; the
parents' request; the local service's consent. Allowed: enrolment in that public school. -/
def rsConsent : Norm Child School :=
  ({ source := rsSource "čl. 32 st. 5"
     applies := fun c => c.compulsoryAge = true ∧ c.otherSchoolNearer = true ∧ c.parentsRequested = true ∧
       c.localConsent = true
     allows := fun _ s => s = .otherPublic } : Permission Child School).toNorm

/-- Witness: a seven-year-old in Bijeljina lives at the edge of a catchment area; the public school of the next area
is one kilometre away, the child's own school three. The parents ask, and the municipal service consents to enrolment
in the nearer school. The ministry has not exempted the child. -/
def witness : Child :=
  { compulsoryAge := true, otherSchoolNearer := true, parentsRequested := true, localConsent := true,
    ministryExempted := false }

theorem framework_applies : frameworkCatchment.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkCatchment, List.mem_singleton] at he
  subst he
  simp [ministryExemption, witness]

/-- In the witness both norms govern: the child is of compulsory school age and lives in the catchment area, and no
ministry exempted the child; the RS law allows enrolment in the nearer public school of another area on the local
service's consent, which the framework law does not allow. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkCatchment rsConsent :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨.otherPublic, rfl, by intro h; cases h with | inl h => cases h | inr h => cases h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the ministry exempted the child, the framework norm is defeated. -/
theorem no_collision_exempted :
    ¬ Collide frameworkCatchment rsConsent { witness with ministryExempted := true } :=
  not_collide_of_defeated_left ⟨ministryExemption, List.mem_singleton.mpr rfl, rfl⟩

/-- Control: without the local service's consent the RS norm does not govern. -/
theorem no_collision_without_consent :
    ¬ Collide frameworkCatchment rsConsent { witness with localConsent := false } := by
  intro ⟨_, ⟨⟨_, _, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0298
