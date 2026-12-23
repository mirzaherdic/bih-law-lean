import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0659: Enrolment outside the catchment area: only by the competent ministry, in exceptional cases, where needed to protect the child's rights and in its best interest (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 2-3) vs Tuzlanski kanton lets the Ministry consent to protect the child's rights or where it finds the enrolment in the child's best interest, which includes the distance to the parents' workplace (Zakon o osnovnom odgoju i obrazovanju čl. 21 st. 4-6, as 5/25 worded them)

Formalized in MH-733.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 12 st. 1: 'Sve
javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom
području u kojem su nastanjeni.' st. 2: 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu
ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.' st. 3: 'Na zahtjev roditelja djeteta, nadležno
ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja određene škole iz ovog člana, ako je to
potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta.' čl. 1 st. 16: the
education authorities of the cantons and the schools apply 'principe i norme utvrđene ovim zakonom'.

Закон о основном одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, with its amendments
to 5/25, which wrote st. 4–6), čl. 21 st. 3: pupils are enrolled in the school of the area where they live. st. 4:
'Iznimno, s ciljem osiguranja najboljeg interesa djeteta, Ministarstvo može, na zahtjev roditelja, dati suglasnost za
upis djeteta u školu izvan školskog područja kojem dijete kao školski obveznik pripada, sukladno stavku (5) ovog
članka.' st. 5: 'Suglasnost iz stavka (4) ovog članka Ministarstvo može dati radi zaštite prava djeteta ili ako nađe da
je to u najboljem interesu djeteta, pod uvjetom da se obje škole nalaze na području Kantona i da škola za koju se
odobrava upis raspolaže prostornim i svim drugim kapacitetima za upis djeteta.' st. 6: 'Pod najboljim interesom djeteta
… podrazumijeva se boravak djeteta u produljenom boravku u okviru predškolske ustanove, udaljenost mjesta uposlenja
roditelja, …'.

Modelling choices.
* Situation: a child of compulsory school age living in the catchment area of a public primary school in Tuzlanski
  kanton, and the facts of TK st. 4–5: the parents' request, the Ministry's consent and its ground, where the schools
  are, and the other school's capacity.
* Conduct: the school the child is enrolled in and attends.
* The Ministry is the framework's 'nadležno ministarstvo', so its consent may be the framework's exemption. It is one
  only where st. 3's own conditions hold, because st. 2 recognises only an exemption 'kao što je to predviđeno ovim
  zakonom'. The two conditions are joined by 'i'; TK st. 5 joins its two by 'ili'.
* 'potrebno da bi se zaštitila prava djeteta' is an open term (`rightsNeed`). The theorem takes as hypothesis that it
  is **not** met in the witness: a case decided on the parents' workplace alone, which TK st. 6 names as enough.
  `no_collision_rights_need` shows that where it is met, the framework allows the same enrolment.
* 'u iznimnim slučajevima' is left out of the exemption, which only widens it and narrows the framework norm.
* What the Ministry found (`bestInterestFound`, `rightsGround`) is a decision in the case, a fact of the situation.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0659

/-- A child living in the catchment area of a public primary school in Tuzlanski kanton. -/
structure Child where
  compulsoryAge : Bool
  /-- The parents asked for enrolment in a school of another area. -/
  parentsRequested : Bool
  /-- The Ministry gave its consent to that enrolment (TK čl. 21 st. 4). -/
  ministryConsented : Bool
  /-- The Ministry gave it to protect the child's rights (TK st. 5, first ground). -/
  rightsGround : Bool
  /-- The Ministry found the enrolment in the child's best interest (TK st. 5, second ground; framework čl. 12 st. 3). -/
  bestInterestFound : Bool
  /-- Both schools are in the canton (TK st. 5). -/
  bothInCanton : Bool
  /-- The other school has room and all other capacities for the child (TK st. 5). -/
  capacity : Bool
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

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25",
    article := article }

/-- Framework čl. 12 st. 3, first of the two joined conditions. -/
def rightsNeed : OpenTerm Child :=
  { term := "potrebno da bi se zaštitila prava djeteta"
    source := frameworkSource "čl. 12 st. 3"
    decidedBy := "the competent ministry deciding the parents' request, under court review"
    why := "the law does not say which rights are meant or when leaving the area school is needed to protect them" }

/-- Framework čl. 12 st. 3: 'Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete
izuzeti od obaveze pohađanja određene škole …, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je
to najbolje u interesu djeteta.' -/
def exemption : Exception Child :=
  { source := frameworkSource "čl. 12 st. 3"
    holds := fun c => c.parentsRequested = true ∧ c.ministryConsented = true ∧ rightsNeed.Holds c ∧
      c.bestInterestFound = true }

/-- Framework čl. 12 st. 1 with st. 2: 'Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom
području u kojem su nastanjeni.'; 'Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili
je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.'

Conditions encoded: compulsory school age. Exception: st. 3. Compliant: the area school, or a private school. -/
def frameworkCatchment : Norm Child School :=
  { source := frameworkSource "čl. 12 st. 2"
    scope := fun c => c.compulsoryAge = true
    exceptions := [exemption]
    deontic := .duty fun _ s => s = .catchment ∨ s = .privateSchool }

/-- TK čl. 21 st. 4–5: 'Suglasnost … Ministarstvo može dati radi zaštite prava djeteta ili ako nađe da je to u najboljem
interesu djeteta, pod uvjetom da se obje škole nalaze na području Kantona i da škola za koju se odobrava upis raspolaže
prostornim i svim drugim kapacitetima za upis djeteta.'

Conditions encoded: compulsory school age ('školski obveznik'), the parents' request, the Ministry's consent on either
ground, both schools in the canton, capacity. Allowed: enrolment in the public school of another area. -/
def tkConsent : Norm Child School :=
  ({ source := tkSource "čl. 21 st. 5"
     applies := fun c => c.compulsoryAge = true ∧ c.parentsRequested = true ∧ c.ministryConsented = true ∧
       (c.rightsGround = true ∨ c.bestInterestFound = true) ∧ c.bothInCanton = true ∧ c.capacity = true
     allows := fun _ s => s = .otherPublic } : Permission Child School).toNorm

/-- Witness: a seven-year-old in Tuzla whose parents both work next to a public school of another area of the canton.
They ask, and the Ministry finds the enrolment there in the child's best interest because of the distance of their
workplace (TK st. 6) and consents. The other school has room. -/
def witness : Child :=
  { compulsoryAge := true, parentsRequested := true, ministryConsented := true, rightsGround := false,
    bestInterestFound := true, bothInCanton := true, capacity := true }

/-- If the enrolment is not needed to protect the child's rights in the witness (`h`, for the ministry to determine),
both norms govern: TK allows enrolment in the other school on the best-interest ground alone, and the framework, whose
exemption needs both conditions, still requires the area school. Different legal orders, no deferring clause: genuine. -/
theorem conflict (h : ¬ rightsNeed.Holds witness) : GenuineConflict frameworkCatchment tkConsent :=
  ⟨witness, ⟨⟨rfl, by
      intro e he
      simp only [frameworkCatchment, List.mem_singleton] at he
      subst he
      exact fun hx => h hx.2.2.1⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr rfl, rfl, rfl⟩,
    ⟨.otherPublic, rfl, by intro h; cases h with | inl h => cases h | inr h => cases h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the enrolment is needed to protect the child's rights, the consent is the framework's exemption. -/
theorem no_collision_rights_need (h : rightsNeed.Holds witness) :
    ¬ Collide frameworkCatchment tkConsent witness :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, rfl, rfl, h, rfl⟩

/-- Control: without the Ministry's consent the cantonal permission does not govern. -/
theorem no_collision_without_consent :
    ¬ Collide frameworkCatchment tkConsent { witness with ministryConsented := false } := by
  intro ⟨_, ⟨⟨_, _, h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0659
