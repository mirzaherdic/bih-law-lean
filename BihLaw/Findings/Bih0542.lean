import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0542: Who may lead a group in a specialised development programme: preschool programmes are carried out by educators and the listed specialists with higher education, persons with secondary education taking part only as assistants (state Okvirni zakon čl. 29 st. 2, čl. 30) vs specialised programmes may be run for groups led by 'obučena fizička lica', with no level of education named (RS Zakon o predškolskom vaspitanju i obrazovanju čl. 28 st. 3)

Found and formalized in MH-581 (BIH-0346 names RS čl. 28 st. 3 as the same pattern and does not draft it).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 23: 'U
predškolskim ustanovama u Bosni i Hercegovini koriste se sljedeći programi: … b) specijalizirani razvojni programi
…'. čl. 29 st. 2 (DIO ČETVRTI - STRUČNI STANDARDI, POGLAVLJE I. PROFILI ZA OBAVLJANJE FUNKCIJE ODGAJATELJA):
'Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju odgajatelji,
specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni
radnici) s visokom stručnom spremom.' čl. 30: 'U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s
visokom, višom i srednjom stručnom spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i
volontera.' čl. 54 st. 2-3 as in BIH-0346. čl. 1 st. 2: its standards 'ne mogu se smanjivati'; čl. 3 binds the RS
education authorities and the registered institutions.

Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26; 59/26 applied by hand,
it did not touch čl. 28), čl. 28 (GLAVA IV - ORGANIZACIJA I RAD PREDŠKOLSKE USTANOVE) st. 1: 'U ustanovi mogu se
ostvariti specijalizovani razvojni programi za nadarenu djecu, prema interesovanjima, potrebama i sposobnostima
djeteta.' st. 2: 'Za realizaciju programa iz stava 1. ovog člana mogu se angažovati stručnjaci iz različitih oblasti,
što se određuje na osnovu konkretnih potreba.' st. 3: 'Specijalizovani razvojni programi mogu biti programi za
vaspitne grupe koje vode obučena fizička lica ili pravna lica registrovana za obavljanje djelatnosti u oblasti
vaspitanja, kao što su: jezički, muzički, plesno-ritmički, dramski, umjetnički, sportski i rekreativni, informatički i
drugi programi.' st. 4: the person engaged may not have been convicted of the listed offences or be in the register.

Modelling choices.
* Situation: a natural person engaged to lead a group in a specialised development programme in an RS preschool
  institution (framework čl. 23 tač. b; the RS law's 'ustanova' also covers schools and centres for social work,
  čl. 3 st. 3, which the witness does not use): whether he is an educator or a listed specialist, whether he has
  higher education, the facts of framework čl. 54 st. 2-3, and RS čl. 28's conditions.
* Conduct: whether the person leads the group himself (`Bool`), rather than assisting someone who does.
* The framework norm: as in BIH-0346 and BIH-0541 (certified reading of čl. 29 st. 2 with čl. 30), a duty that only an
  educator or a listed specialist with higher education carries out a programme; 'različite programe' covers the
  specialised programmes of čl. 23 tač. b. A person with secondary education fails it on any reading of the
  parenthesis, since čl. 29 st. 2 asks for 'visokom stručnom spremom' of every specialist.
* The RS norm: st. 3 with st. 1 and st. 4, a permission to run a specialised programme for a group led by a trained
  natural person. 'vode' (lead the group) is read as carrying out the programme for it. 'obučena' is an `OpenTerm`: the
  law names no training, level or certificate; the institution that engages the person judges it (st. 2, 'određuje se
  na osnovu konkretnih potreba'). The theorem takes it as determined in the witness. The legal persons of st. 3 are
  not used.
* Binding force and priority: as in BIH-0346; different legal orders, no clause orders the norms
  (`unsettled_of_order_ne`); the State-competence doubt is not decided.
-/

namespace BihLaw.Findings.Bih0542

/-- A natural person engaged to lead a group in a specialised development programme in an RS preschool institution. -/
structure Person where
  /-- The programme runs in a preschool institution (framework čl. 23, čl. 18 st. 1). -/
  inPreschoolInstitution : Bool
  /-- The programme is a specialised development programme for gifted children (RS čl. 28 st. 1; framework čl. 23
  tač. b). -/
  specialisedProgramme : Bool
  /-- He is an educator, or a pedagogue, special pedagogue, speech therapist, psychologist, doctor or social worker. -/
  educatorOrListedSpecialist : Bool
  /-- He has higher education ('visoka stručna sprema'). -/
  higherEducation : Bool
  /-- An educator with more than 20 years' service (framework čl. 54 st. 2). -/
  over20YearsEducator : Bool
  /-- Employed with an unsuitable qualification when the framework law entered into force (čl. 54 st. 3). -/
  inPostAtEntry : Bool
  /-- Not convicted of the offences RS čl. 28 st. 4 lists, and not in the register it names. -/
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
Compliant: the person carries out (leads) the programme only if he is an educator or a listed specialist with higher
education. -/
def frameworkWho : Norm Person Bool :=
  { source := frameworkSource "čl. 29 st. 2"
    scope := fun p => p.inPreschoolInstitution = true
    exceptions := [longService, transition]
    deontic := .duty fun p leads =>
      leads = true → p.educatorOrListedSpecialist = true ∧ p.higherEducation = true }

/-- RS čl. 28 st. 3: 'obučena fizička lica'. -/
def trained : OpenTerm Person :=
  { term := "obučena fizička lica"
    source := rsSource "čl. 28 st. 3"
    decidedBy := "the institution that engages the person for the specialised programme (čl. 28 st. 2: 'određuje se na osnovu konkretnih potreba')"
    why := "the law names no training, level of education or certificate for the persons who lead the groups" }

/-- RS čl. 28 st. 3 with st. 1 and st. 4: 'Specijalizovani razvojni programi mogu biti programi za vaspitne grupe koje
vode obučena fizička lica …'; st. 1 'U ustanovi mogu se ostvariti specijalizovani razvojni programi za nadarenu djecu
…'; st. 4 'Lice angažovano za realizaciju specijalizovanog programa ne može biti pravosnažnom presudom osuđivano …'.

Conditions encoded: a specialised development programme; the person is trained (open term); not convicted. Allowed:
the person leads the group. -/
def rsTrained : Norm Person Bool :=
  ({ source := rsSource "čl. 28 st. 3"
     applies := fun p => p.specialisedProgramme = true ∧ trained.Holds p ∧ p.noConviction = true
     allows := fun _ leads => leads = true } : Permission Person Bool).toNorm

/-- Witness: an RS kindergarten runs a dance-and-rhythm programme for gifted children (a 'plesno-ritmički' programme of
st. 3) in 2026 and engages a dance instructor who completed a secondary ballet school and a dance trainer's course,
never convicted, to lead the group alone. She holds neither an educator's nor a listed specialist's qualification and
has no higher education, and was never employed in a preschool institution before. -/
def witness : Person :=
  { inPreschoolInstitution := true, specialisedProgramme := true, educatorOrListedSpecialist := false,
    higherEducation := false, over20YearsEducator := false, inPostAtEntry := false, noConviction := true }

theorem framework_applies : frameworkWho.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkWho, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longService, transition, witness]

/-- In the witness both norms govern, once the institution has judged the instructor trained: the specialised
programme runs in a preschool institution, and the instructor, with secondary education only, leads the group; the RS
law allows it, the framework law lets such a person at most assist. Different legal orders and no deferring clause:
genuine. -/
theorem conflict (h : trained.Holds witness) : GenuineConflict frameworkWho rsTrained :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, h, rfl⟩,
    ⟨true, rfl, fun hc => Bool.noConfusion (hc rfl).1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a listed specialist with higher education (a psychologist leading the group) collides with nothing. -/
theorem no_collision_specialist :
    ¬ Collide frameworkWho rsTrained
      { witness with educatorOrListedSpecialist := true, higherEducation := true } := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => ⟨rfl, rfl⟩

/-- Control: staff in post in 2007 fall under the transition of framework čl. 54 st. 3. -/
theorem no_collision_in_post :
    ¬ Collide frameworkWho rsTrained { witness with inPostAtEntry := true } :=
  not_collide_of_defeated_left ⟨transition, by simp [frameworkWho], rfl⟩

end BihLaw.Findings.Bih0542
