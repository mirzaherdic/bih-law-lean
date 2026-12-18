import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0541: Who may carry out the programme for children before school: preschool programmes are carried out by educators and the listed specialists with higher education, persons of educational orientation with higher education taking part only as assistants (state Okvirni zakon čl. 29 st. 2, čl. 30) vs, where no educator can be engaged, a class teacher may carry it out (RS Zakon o predškolskom vaspitanju i obrazovanju čl. 30 st. 5)

Found and formalized in MH-581 (the class-teacher limb of RS čl. 30 st. 5, which BIH-0346 names as a second instance
and does not formalize).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 23: 'U
predškolskim ustanovama u Bosni i Hercegovini koriste se sljedeći programi: … e) programi za djecu pred polazak u
školu ako nisu obuhvaćena nekim oblikom predškolskog odgoja i obrazovanja …'. čl. 29 st. 2 (DIO ČETVRTI - STRUČNI
STANDARDI, POGLAVLJE I. PROFILI ZA OBAVLJANJE FUNKCIJE ODGAJATELJA): 'Različite programe predškolskog odgoja i
obrazovanja u javnom i privatnom sektoru realiziraju odgajatelji, specijalizirani stručnjaci različitih profila
(pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni radnici) s visokom stručnom spremom.' čl. 30:
'U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i srednjom stručnom spremom
vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera.' čl. 54 st. 2: educators with more than 20
years' service with lower qualifications 'mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju'; st. 3:
'Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne
vlasti.' čl. 1 st. 2: its standards 'ne mogu se smanjivati'; čl. 3 binds the RS education authorities and the
registered institutions.

Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26; 59/26 applied by hand,
it did not touch čl. 30), čl. 30 st. 1: the programme for children before school who are in no other form of preschool
education. st. 4: it is carried out by a person meeting the conditions for an educator, fit for work (a health
certificate not older than six months) and not convicted of the listed offences. st. 5: 'U slučaju kada ne postoji
mogućnost angažovanja vaspitača u skladu sa stavom 4. ovog člana, Program iz stava 1. ovog člana može da realizuje i
lice koje ispunjava uslove za obavljanje poslova stručnog saradnika u ustanovi, nastavnik razredne nastave ili uz
prethodnu saglasnost ministra i drugo lice osposobljeno za rad u vaspitno-obrazovnom procesu koje ispunjava uslove u
vezi sa radnim sposobnostima iz stava 4. ovog člana.' st. 7: such persons are engaged by contract.

Modelling choices.
* Situation: a person engaged to carry out the RS programme for children before school in a preschool institution
  (the programme of framework čl. 23 tač. e; RS čl. 3 st. 3 also lets schools and centres for social work run it,
  which the witness does not use): whether he is an educator or one of the specialists čl. 29 st. 2 lists, whether he
  has higher education, the facts of framework čl. 54 st. 2-3, and the conditions of RS st. 5 for a class teacher.
* Conduct: whether the person carries out the programme himself (`Bool`), rather than taking part as an assistant or
  volunteer beside someone who does (framework čl. 30).
* The framework norm, the reading BIH-0346 and BIH-0347 were certified on: čl. 29 st. 2 with čl. 30 states who
  carries out preschool programmes: educators and the listed specialists with higher education; others, also persons
  with higher education 'vaspitno-obrazovnog … smjera', take part only as assistants or volunteers. Written as a duty:
  carrying out the programme is compliant only for an educator or a listed specialist with higher education. A class
  teacher is neither an 'odgajatelj' nor one of the specialists the parenthesis lists; čl. 30 names exactly his case
  (higher education of educational orientation) and gives it the assistant's role.
* Framework čl. 54 st. 2 and st. 3 are `Exception`s; st. 3 is read, as in BIH-0347 and BIH-0346, as a transition for
  staff in post with unsuitable qualifications when the act entered into force in 2007 (`inPostAtEntry`).
* The RS norm: st. 5's second limb, 'nastavnik razredne nastave', where no educator can be engaged. The minister's
  consent is not encoded for it: 'uz prethodnu saglasnost ministra' opens the third limb, after 'ili', and governs
  'drugo lice' only. The fitness and no-conviction conditions ('koje ispunjava uslove u vezi sa radnim sposobnostima
  iz stava 4') follow 'drugo lice'; they are encoded for the class teacher too, which only narrows the permission.
  No open term: being a class teacher (a qualification in class teaching) is a fact.
* Binding force: framework čl. 3, čl. 51 (harmonisation within six months), čl. 1 st. 2. No provision in corpus ranks
  the framework law above entity law; whether the State could bind the entities in preschool education is a
  constitutional question this module does not decide. No clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0541

/-- A person engaged to carry out the programme for children before school in an RS preschool institution. -/
structure Person where
  /-- The programme runs in a preschool institution (framework čl. 23 tač. e, čl. 18 st. 1). -/
  inPreschoolInstitution : Bool
  /-- He is an educator, or a pedagogue, special pedagogue, speech therapist, psychologist, doctor or social worker. -/
  educatorOrListedSpecialist : Bool
  /-- He has higher education ('visoka stručna sprema'). -/
  higherEducation : Bool
  /-- An educator with more than 20 years' service (framework čl. 54 st. 2). -/
  over20YearsEducator : Bool
  /-- Employed with an unsuitable qualification when the framework law entered into force (čl. 54 st. 3). -/
  inPostAtEntry : Bool
  /-- No educator can be engaged under RS čl. 30 st. 4. -/
  noEducatorAvailable : Bool
  /-- He is a class teacher ('nastavnik razredne nastave'). -/
  classTeacher : Bool
  /-- Fit for work, shown by a health certificate not older than six months (RS čl. 30 st. 4). -/
  fitForWork : Bool
  /-- Not convicted of the offences RS čl. 30 st. 4 lists, and not in the register it names. -/
  noConviction : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26",
    article := article }

/-- Framework čl. 54 st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu
ostati u odgojno-obrazovnom procesu do odlaska u penziju.' (written for every educator with more than 20 years'
service, which only narrows the norm). -/
def longService : Exception Person :=
  { source := frameworkSource "čl. 54 st. 2"
    holds := fun p => p.over20YearsEducator = true }

/-- Framework čl. 54 st. 3, on the transitional reading (as BIH-0347). -/
def transition : Exception Person :=
  { source := frameworkSource "čl. 54 st. 3"
    holds := fun p => p.inPostAtEntry = true }

/-- Framework čl. 29 st. 2 with čl. 30: 'Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom
sektoru realiziraju odgajatelji, specijalizirani stručnjaci različitih profila (…) s visokom stručnom spremom.'; 'lica
s visokom, višom i srednjom stručnom spremom vaspitno-obrazovnog i medicinskog smjera' 'mogu učestvovati … u svojstvu
asistenta i volontera'.

Conditions encoded: a programme in a preschool institution, public or private. Exceptions: čl. 54 st. 2, st. 3.
Compliant: the person carries out the programme only if he is an educator or a listed specialist with higher
education. -/
def frameworkWho : Norm Person Bool :=
  { source := frameworkSource "čl. 29 st. 2"
    scope := fun p => p.inPreschoolInstitution = true
    exceptions := [longService, transition]
    deontic := .duty fun p carries =>
      carries = true → p.educatorOrListedSpecialist = true ∧ p.higherEducation = true }

/-- RS čl. 30 st. 5, second limb: 'U slučaju kada ne postoji mogućnost angažovanja vaspitača u skladu sa stavom 4.
ovog člana, Program iz stava 1. ovog člana može da realizuje i … nastavnik razredne nastave …'.

Conditions encoded: no educator can be engaged; the person is a class teacher; fit for work and not convicted (st. 4's
conditions, encoded although the words follow 'drugo lice'). Allowed: the person carries out the programme. -/
def rsClassTeacher : Norm Person Bool :=
  ({ source := rsSource "čl. 30 st. 5"
     applies := fun p => p.noEducatorAvailable = true ∧ p.classTeacher = true ∧
       p.fitForWork = true ∧ p.noConviction = true
     allows := fun _ carries => carries = true } : Permission Person Bool).toNorm

/-- Witness: an RS kindergarten selected to run the programme (RS čl. 31) cannot engage an educator in 2026. It engages
by contract (st. 7) a class teacher with a first-cycle degree in class teaching (higher education), fit for work and
never convicted, who carries out the programme alone. She was never employed in a preschool institution before. -/
def witness : Person :=
  { inPreschoolInstitution := true, educatorOrListedSpecialist := false, higherEducation := true,
    over20YearsEducator := false, inPostAtEntry := false, noEducatorAvailable := true, classTeacher := true,
    fitForWork := true, noConviction := true }

theorem framework_applies : frameworkWho.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkWho, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longService, transition, witness]

/-- In the witness both norms govern: the programme runs in a preschool institution, and the class teacher, who has
higher education but is neither an educator nor a listed specialist, carries it out; the RS law allows it, the
framework law lets her only assist (čl. 30). Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkWho rsClassTeacher :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨true, rfl, fun hc => Bool.noConfusion (hc rfl).1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if a class teacher counted as one of the framework's specialists ('specijalizirani stručnjaci različitih
profila', the parenthesis read as examples), her higher education would satisfy čl. 29 st. 2 and nothing collides. -/
theorem no_collision_if_listed :
    ¬ Collide frameworkWho rsClassTeacher { witness with educatorOrListedSpecialist := true } := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => ⟨rfl, rfl⟩

/-- Control: staff in post in 2007 fall under the transition of framework čl. 54 st. 3. -/
theorem no_collision_in_post :
    ¬ Collide frameworkWho rsClassTeacher { witness with inPostAtEntry := true } :=
  not_collide_of_defeated_left ⟨transition, by simp [frameworkWho], rfl⟩

end BihLaw.Findings.Bih0541
