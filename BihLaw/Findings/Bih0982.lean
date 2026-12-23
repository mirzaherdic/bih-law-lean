import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0982: who carries out the compulsory programme before school in Zeničko-dobojski kanton: exceptionally 'druga stručna lica' with the Ministry's consent, no level of education named (ZDK Zakon o predškolskom odgoju i obrazovanju čl. 29 st. 6) vs educators and listed specialists with higher education, others only as assistants (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 29 st. 2, čl. 30)

Formalized in MH-904, the shape of the certified BIH-0346 (Republika Srpska).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 23 tač. e: 'programi
za djecu pred polazak u školu ako nisu obuhvaćena nekim oblikom predškolskog odgoja i obrazovanja'. čl. 29 st. 2:
'Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju odgajatelji,
specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni
radnici) s visokom stručnom spremom.' čl. 30: 'U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s
visokom, višom i srednjom stručnom spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera.'
čl. 1 st. 2: its standards 'ne mogu se smanjivati'. čl. 54 st. 2–3: long service and the transition.

Zakon o predškolskom odgoju i obrazovanju (Službene novine Zeničko-dobojskog kantona 12/26), čl. 29 st. 1: the programme is for
children not covered by the comprehensive programme in the year before school. st. 3: it runs in a preschool institution;
st. 4–5: where that is not possible in primary schools, exceptionally in local-community premises. st. 6: 'Obavezni
program realizuju odgajatelji, a u iznimnim slučajevima realizatori ovog programa mogu biti i druga stručna lica uz
saglasnost Ministarstva.' čl. 37 st. 1 tač. e: a fee for 'realizatore vanjske saradnike'.

Modelling choices.
* **The open term.** 'druga stručna lica' is an `OpenTerm` the Ministry decides when it consents. The act does not define
  it, and points both ways. For a narrow reading: čl. 3 tač. k calls the educator a 'stručno lice kvalificirano …', and
  čl. 53 st. 1 calls even a class teacher on an educator's post a 'nestručna osoba'. For a wide one: st. 6 names no level,
  though čl. 42 names one for every post; 'druga' sets these persons apart from educators; and čl. 43 st. 1 counts
  persons with secondary education of educational orientation among those who take part in the programmes. If the Ministry
  takes only the framework's specialists with higher education, nothing collides (`no_collision_specialist`); the theorem
  takes the term as determined to cover the witness.
* 'u iznimnim slučajevima' is a second `OpenTerm`, for the same authority: the act gives no criteria in st. 6 (st. 9
  leaves conditions to the Ministry's Kriteriji, not in corpus).
* Situation: a person engaged to carry out the compulsory programme in a preschool institution. The programme in primary
  schools (st. 4) is not used: the framework speaks of programmes in preschool institutions (čl. 18 st. 1, čl. 23).
* Conduct: whether the person carries out the programme himself (`Bool`), rather than assisting someone who does.
* The framework norm is read as in BIH-0346: čl. 29 st. 2 with čl. 30 is a standard, not a description: 'realiziraju' is the
  indicative the act uses for rules, čl. 30 would otherwise be idle, and čl. 1 st. 2 forbids lowering the standards.
* Framework čl. 54 st. 2 and st. 3 are `Exception`s, st. 3 on the transitional reading (BIH-0347).
* Binding force: framework čl. 3, čl. 51, čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal law;
  whether the State could bind the cantons in preschool education is a constitutional question this module does not
  decide. No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0982

/-- A person engaged to carry out the compulsory programme before school in Zeničko-dobojski kanton. -/
structure Person where
  /-- The programme runs in a preschool institution (ZDK čl. 29 st. 3; framework čl. 18 st. 1, čl. 23 tač. e). -/
  inPreschoolInstitution : Bool
  /-- He is an educator. -/
  educator : Bool
  /-- He is a pedagogue, special pedagogue, speech therapist, psychologist, doctor or social worker. -/
  listedSpecialist : Bool
  /-- He has higher education ('visoka stručna sprema'). -/
  higherEducation : Bool
  /-- An educator with more than 20 years' service (framework čl. 54 st. 2). -/
  over20YearsEducator : Bool
  /-- Employed with an unsuitable qualification when the framework law entered into force (čl. 54 st. 3). -/
  inPostAtEntry : Bool
  /-- The Ministry consented (ZDK čl. 29 st. 6). -/
  ministryConsent : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26",
    article := article }

/-- Framework čl. 54 st. 2 (written for every educator with more than 20 years' service, which only narrows the
norm). -/
def longService : Exception Person :=
  { source := frameworkSource "čl. 54 st. 2"
    holds := fun p => p.over20YearsEducator = true }

/-- Framework čl. 54 st. 3, on the transitional reading (as BIH-0347). -/
def transition : Exception Person :=
  { source := frameworkSource "čl. 54 st. 3"
    holds := fun p => p.inPostAtEntry = true }

/-- Framework čl. 29 st. 2 with čl. 30: 'Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom
sektoru realiziraju odgajatelji, specijalizirani stručnjaci različitih profila (…) s visokom stručnom spremom.'; others
'mogu učestvovati … u svojstvu asistenta i volontera'.

Conditions encoded: a programme in a preschool institution, public or private. Exceptions: čl. 54 st. 2, st. 3.
Compliant: the person carries out the programme only if he is an educator or a listed specialist with higher
education. -/
def frameworkWho : Norm Person Bool :=
  { source := frameworkSource "čl. 29 st. 2"
    scope := fun p => p.inPreschoolInstitution = true
    exceptions := [longService, transition]
    deontic := .duty fun p carries =>
      carries = true → (p.educator = true ∨ p.listedSpecialist = true) ∧ p.higherEducation = true }

/-- ZDK čl. 29 st. 6: 'druga stručna lica'. -/
def otherExpert : OpenTerm Person :=
  { term := "druga stručna lica"
    source := zdkSource "čl. 29 st. 6"
    decidedBy := "the Ministry of education of the canton, when giving the consent st. 6 requires"
    why := "the act neither defines the term nor names a level or field of education for these persons" }

/-- ZDK čl. 29 st. 6: 'u iznimnim slučajevima'. -/
def exceptionalCase : OpenTerm Person :=
  { term := "u iznimnim slučajevima"
    source := zdkSource "čl. 29 st. 6"
    decidedBy := "the Ministry of education of the canton, when giving the consent st. 6 requires"
    why := "st. 6 gives no criteria for the exceptional case (the Kriteriji of st. 9 are not in corpus)" }

/-- ZDK čl. 29 st. 6: 'u iznimnim slučajevima realizatori ovog programa mogu biti i druga stručna lica uz saglasnost
Ministarstva.'

Conditions encoded: not an educator ('druga'), an expert person and an exceptional case (open terms), the Ministry's
consent. Allowed: the person carries out the programme. -/
def zdkOther : Norm Person Bool :=
  { source := zdkSource "čl. 29 st. 6"
    scope := fun p => p.educator = false ∧ otherExpert.Holds p ∧ exceptionalCase.Holds p ∧ p.ministryConsent = true
    deontic := .permission fun _ carries => carries = true }

/-- Witness: in autumn 2026 a kindergarten in Zeničko-dobojski kanton finds no free educator for the compulsory programme.
With the Ministry's consent it engages as external associate a person who finished a secondary pedagogical school, has no
higher education and never worked in a preschool institution, who carries out the programme alone. -/
def witness : Person :=
  { inPreschoolInstitution := true, educator := false, listedSpecialist := false, higherEducation := false,
    over20YearsEducator := false, inPostAtEntry := false, ministryConsent := true }

theorem framework_applies : frameworkWho.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkWho, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longService, transition, witness]

/-- If the Ministry has judged the case exceptional and the person an expert person, both norms govern the witness: the
cantonal law lets him carry out the programme, the framework law lets a person who is neither an educator nor a listed
specialist and has no higher education only assist. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : Determined [otherExpert, exceptionalCase] witness) : GenuineConflict frameworkWho zdkOther :=
  ⟨witness, ⟨framework_applies,
      Norm.applies_of_no_exceptions rfl ⟨rfl, h otherExpert (by simp), h exceptionalCase (by simp), rfl⟩,
      ⟨true, rfl, fun hc => Bool.noConfusion (hc rfl).2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: whatever the Ministry decides, a listed specialist with higher education collides with nothing. -/
theorem no_collision_specialist (p : Person) (hs : p.listedSpecialist = true) (hh : p.higherEducation = true) :
    ¬ Collide frameworkWho zdkOther p := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => ⟨Or.inr hs, hh⟩

/-- Control: staff in post in 2007 fall under the transition of framework čl. 54 st. 3. -/
theorem no_collision_in_post :
    ¬ Collide frameworkWho zdkOther { witness with inPostAtEntry := true } :=
  not_collide_of_defeated_left ⟨transition, by simp [frameworkWho], rfl⟩

end BihLaw.Findings.Bih0982
