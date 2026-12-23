import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0783: Leaving the catchment-area school: only by the competent ministry, in exceptional cases, where needed to protect the child's rights (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 2–3) vs Županija Zapadnohercegovačka lets the municipal/city body for education approve, on the parents' request 'iz opravdanih razloga', a first enrolment in or later transfer to a school outside the catchment area (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 45 st. 4–5)

Formalized in MH-798. The cantonal act is read in 20/17 with 11/24 applied (corpus `meta.json`).

Okvirni zakon čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim
ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na
zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja
određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u
interesu djeteta.'

Zakon o odgoju i obrazovanju u osnovnoj školi čl. 45 st. 4: 'Iz opravdanih razloga, na zahtjev roditelja/ skrbnika,
učeniku se može odobriti prvi upis ili kasniji prelazak u drugu školu koja ne obuhvaća upisno područje na kojem učenik
živi.' st. 5: 'Odluku o zahtjevu za prvi upis ili kasniji prelazak u drugu školu koja ne obuhvaća upisno područje na
kojem učenik živi donosi nadležno općinsko/gradsko tijelo za pitanja obrazovanja.'

Modelling choices.
* Situation: a child who lives in the enrolment area of a public primary school of the canton, and the facts of both
  articles. Conduct: the school the child is enrolled in and attends.
* The framework norm: st. 1 with st. 2, a duty to enrol in and attend the area school, a private school being the
  alternative st. 2 allows. St. 3 is its `Exception`, written as the ministry's exemption; its further conditions are
  dropped, which only narrows the framework norm.
* The municipal body's approval is not that exemption: st. 3 names 'nadležno ministarstvo', the cantonal act itself
  calls the canton's ministry 'Ministarstvo' (čl. 2 st. 3), and that Ministry takes no part in čl. 45 st. 4–5. Framework
  čl. 50 lets cantonal law regulate the competences of bodies in more detail, but čl. 12 st. 3 names the body itself.
* 'Iz opravdanih razloga' is an open term the municipal body determines; the cantonal permission needs it, so the
  theorem takes it as a hypothesis.
* The witness is a first enrolment, so the finding does not rest on the reading of čl. 12 that divides BIH-0728 and
  BIH-0782 (enrolment only, or attendance throughout).
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0783

/-- A child who lives in the enrolment area of a public primary school of the canton. -/
structure Child where
  /-- 'u dobi obaveznog pohađanja nastave'. -/
  compulsoryAge : Bool
  /-- The parents asked for a first enrolment in, or a later move to, a school of another area (ŽZH čl. 45 st. 4). -/
  parentsRequested : Bool
  /-- The competent municipal or city body for education approved the request (ŽZH čl. 45 st. 5). -/
  municipalApproval : Bool
  /-- The competent ministry exempted the child from attending the area school (framework čl. 12 st. 3). -/
  ministryExempted : Bool
  deriving Repr

/-- The school the child is enrolled in and attends. -/
inductive School where
  | area
  /-- A public school whose enrolment area does not include the child's home. -/
  | otherPublic
  | privateSchool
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

/-- ŽZH čl. 45 st. 4: 'Iz opravdanih razloga'. -/
def justifiedReasons : OpenTerm Child :=
  { term := "Iz opravdanih razloga"
    source := zzhSource "čl. 45 st. 4"
    decidedBy := "the competent municipal or city body for education (čl. 45 st. 5)"
    why := "the law gives no criteria for a justified reason" }

/-- Framework čl. 12 st. 3, written as the ministry's exemption. -/
def ministryExemption : Exception Child :=
  { source := frameworkSource "čl. 12 st. 3"
    holds := fun c => c.ministryExempted = true }

/-- Framework čl. 12 st. 2 with st. 1: 'Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom
području u kojem su nastanjeni.'; 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je
izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.'

Conditions encoded: compulsory school age (living in a public school's area: the situation type). Exception: st. 3.
Compliant: the area school, or a private school. -/
def frameworkArea : Norm Child School :=
  { source := frameworkSource "čl. 12 st. 2"
    scope := fun c => c.compulsoryAge = true
    exceptions := [ministryExemption]
    deontic := .duty fun _ s => s = .area ∨ s = .privateSchool }

/-- ŽZH čl. 45 st. 4 with st. 5: 'Iz opravdanih razloga, na zahtjev roditelja/ skrbnika, učeniku se može odobriti prvi
upis ili kasniji prelazak u drugu školu koja ne obuhvaća upisno područje na kojem učenik živi.'

Conditions encoded: justified reasons (open term); the parents' request; the municipal body's approval. Allowed:
enrolment in that other public school. -/
def zzhApproval : Norm Child School :=
  ({ source := zzhSource "čl. 45 st. 4"
     applies := fun c => justifiedReasons.Holds c ∧ c.parentsRequested = true ∧ c.municipalApproval = true
     allows := fun _ s => s = .otherPublic } : Permission Child School).toNorm

/-- Witness: parents in Široki Brijeg ask that their child, about to enter the first grade, be enrolled in the school of
another area, near the grandparents who look after the child. The city body approves. The Ministry has not exempted the
child and was not asked. -/
def witness : Child :=
  { compulsoryAge := true, parentsRequested := true, municipalApproval := true, ministryExempted := false }

theorem framework_applies : frameworkArea.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkArea, List.mem_singleton] at he
  subst he
  simp [ministryExemption, witness]

/-- If the city body determines the reasons to be justified (`h`), both norms govern the witness: the cantonal law allows
the enrolment outside the area on that body's approval, which the framework law does not allow without the ministry's
exemption. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : Determined [justifiedReasons] witness) : GenuineConflict frameworkArea zzhApproval :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨h _ (by simp), rfl, rfl⟩,
    ⟨.otherPublic, rfl, by intro h; cases h with | inl h => cases h | inr h => cases h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the ministry exempted the child, the framework norm is defeated. -/
theorem no_collision_exempted (c : Child) (h : c.ministryExempted = true) :
    ¬ Collide frameworkArea zzhApproval c :=
  not_collide_of_defeated_left ⟨ministryExemption, List.mem_singleton.mpr rfl, h⟩

/-- Control: without the municipal body's approval the cantonal permission does not govern. -/
theorem no_collision_without_approval (c : Child) (h : c.municipalApproval = false) :
    ¬ Collide frameworkArea zzhApproval c := by
  intro ⟨_, ⟨⟨_, _, h'⟩, _⟩, _⟩
  rw [h] at h'
  exact Bool.noConfusion h'

end BihLaw.Findings.Bih0783
