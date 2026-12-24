import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0984: specialised preschool programmes in Zeničko-dobojski kanton carried out by associates (saradnici) and carers (njegovatelji), who may have secondary education (Zakon o predškolskom odgoju i obrazovanju čl. 31 st. 4, čl. 42 st. 4, čl. 43 st. 1) vs programmes are carried out by educators and specialists with higher education, persons with lower education only as assistants or volunteers (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 29 st. 2, čl. 30)

Formalized in MH-905; the shape of the certified BIH-0542.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 29 st. 2:
'Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju odgajatelji,
specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni
radnici) s visokom stručnom spremom.' čl. 23 tač. b: 'specijalizirani razvojni programi' are among the programmes
of preschool institutions. čl. 30: 'U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i srednjom stručnom
spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera.' čl. 54 st. 2–3: educators with more
than 20 years' service, and the transition for staff in post. čl. 1 st. 2: its standards 'ne mogu se smanjivati'; čl. 3
binds the cantons' education authorities and the institutions; čl. 51: the cantons' laws are to be aligned with it.

Zakon o predškolskom odgoju i obrazovanju (Službene novine Zeničko-dobojskog kantona 12/26, not amended), čl. 31 st. 4:
'Specijalizirane razvojne programe realizuju radnici iz člana 3. tačaka k), l), n), o) predškolske ustanove koji imaju
dodatnu edukaciju iz oblasti koje obuhvata specijalizirani razvojni program za koji se traži saglasnost Ministarstva.'
st. 3: 'Saglasnost za specijalizirani razvojni program daje Ministarstvo …'. čl. 3: k) educator, l) carer, n) expert
associate, o) 'Saradnik je kvalificirano lice angažovano u odgojno-obrazovnom procesu pod stručnim nadzorom
odgajatelja.' čl. 42 st. 4: a carer needs 'najmanje srednjom stručnom spremom medicinskog ili pedijatrijskog smjera'.
čl. 43 st. 1: 'U realizaciji programa odgojno-obrazovnog rada uz odgajatelja može učestvovati i osoba s visokom, višom i
srednjom stručnom spremom odgojno-obrazovnog i medicinskog smjera u svojstvu saradnika i volontera …'.

Modelling choices.
* Situation: a worker of the institution engaged in a specialised development programme.
* Conduct: whether the worker carries out the programme themself (`Bool`), rather than taking part as an assistant.
* The associate's supervision. An associate works 'pod stručnim nadzorom odgajatelja', which is kept as a condition. It
  does not turn the work into assistance: čl. 31 st. 4 uses 'realizuju', the verb of framework čl. 29 st. 2, for
  associates and educators alike, while čl. 43 st. 1 says 'učestvovati … uz odgajatelja' and čl. 32 st. 3 'realizuju ih
  odgajatelji uz pomoć stručnih saradnika' where the act means help. On the other reading (`Role.assistsOnly`: the
  associate is the framework's assistant under another name) the associate collides with nothing
  (`no_collision_assistsOnly`), but the carer, named beside the associate and under no supervision, still does
  (`conflict_carer`).
* 'dodatnu edukaciju' is an `OpenTerm`: no level, length or certificate is named, and the Ministry judges it when it
  consents to the programme.
* The framework norm: as in BIH-0542; 'različite programe' covers the specialised programmes of čl. 23 tač. b.
* Binding force and priority: framework čl. 3, čl. 51, čl. 1 st. 2. The norms belong to different legal orders and no
  clause orders them (`unsettled_of_order_ne`); whether the State could bind the cantons in preschool education is a
  constitutional question this module does not decide (as BIH-0346, BIH-0562).
-/

namespace BihLaw.Findings.Bih0984

/-- The workers with possibly secondary education among those ZDK čl. 31 st. 4 names. -/
inductive Post where
  /-- 'saradnik' (čl. 3 tač. o). -/
  | associate
  /-- 'njegovatelj' (čl. 3 tač. l). -/
  | carer
  deriving Repr, DecidableEq

/-- A worker engaged in a specialised development programme. -/
structure Person where
  /-- The work is done in a public or private preschool institution (framework čl. 18 st. 1, čl. 53 st. 2; ZDK čl. 3
  tač. b, čl. 85 st. 1). -/
  inPreschoolInstitution : Bool
  /-- A specialised development programme (ZDK čl. 31 st. 1–2; framework čl. 23 tač. b). -/
  specialisedProgramme : Bool
  /-- The Ministry has consented to the programme (ZDK čl. 31 st. 3). -/
  ministryConsent : Bool
  post : Post
  /-- The education ZDK asks for the post: at least secondary, of an educational or medical orientation for an associate
  (čl. 43 st. 1), of a medical or paediatric orientation for a carer (čl. 42 st. 4). -/
  qualifiedForPost : Bool
  /-- Established fitness for work (ZDK čl. 42 st. 1; condition added in the cross-check, MH-1204). -/
  healthFitness : Bool
  /-- Works under an educator's professional supervision (ZDK čl. 3 tač. o). -/
  supervisedByEducator : Bool
  /-- An educator, or a pedagogue, special pedagogue, speech therapist, psychologist, doctor or social worker. -/
  educatorOrListedSpecialist : Bool
  /-- Higher education ('visoka stručna sprema'). -/
  higherEducation : Bool
  /-- An educator with more than 20 years' service (framework čl. 54 st. 2). -/
  over20YearsEducator : Bool
  /-- Employed with an unsuitable qualification when the framework law entered into force (čl. 54 st. 3). -/
  inPostAtEntry : Bool
  deriving Repr

/-- Two readings of the associate's part under ZDK čl. 31 st. 4. -/
inductive Role where
  /-- The associate carries out the programme, as the text says. -/
  | carriesOut
  /-- The associate only assists the supervising educator. -/
  | assistsOnly
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26",
    article := article }

/-- ZDK čl. 31 st. 4: 'dodatnu edukaciju iz oblasti koje obuhvata specijalizirani razvojni program'. -/
def additionalTraining : OpenTerm Person :=
  { term := "dodatnu edukaciju iz oblasti koje obuhvata specijalizirani razvojni program"
    source := cantonSource "čl. 31 st. 4"
    decidedBy := "the Ministry of the canton, when it consents to the specialised programme (čl. 31 st. 3)"
    why := "the law names no level, length or certificate of the additional training" }

/-- Framework čl. 54 st. 2 (written for every educator with more than 20 years' service, which only narrows the
norm). -/
def longService : Exception Person :=
  { source := frameworkSource "čl. 54 st. 2"
    holds := fun p => p.over20YearsEducator = true }

/-- Framework čl. 54 st. 3, on the transitional reading (as BIH-0347, BIH-0542). -/
def transition : Exception Person :=
  { source := frameworkSource "čl. 54 st. 3"
    holds := fun p => p.inPostAtEntry = true }

/-- Framework čl. 29 st. 2 with čl. 30 (quoted above).

Conditions encoded: a programme in a preschool institution, public or private. Exceptions: čl. 54 st. 2, st. 3.
Compliant: the person carries out the programme only if they are an educator or a listed specialist with higher
education. -/
def frameworkWho : Norm Person Bool :=
  { source := frameworkSource "čl. 29 st. 2"
    scope := fun p => p.inPreschoolInstitution = true
    exceptions := [longService, transition]
    deontic := .duty fun p carries =>
      carries = true → p.educatorOrListedSpecialist = true ∧ p.higherEducation = true }

/-- ZDK čl. 31 st. 4 with st. 3, čl. 3 tač. l and o, čl. 42 st. 4 and čl. 43 st. 1 (quoted above).

Conditions encoded: a preschool institution; a specialised programme with the Ministry's consent; the worker has the
education of the post and is fit for work; an associate works under an educator's supervision; additional training (open term). Allowed: the
worker carries out the programme (an associate only on the reading `carriesOut`). -/
def cantonWorker (r : Role) : Norm Person Bool :=
  ({ source := cantonSource "čl. 31 st. 4"
     applies := fun p => p.inPreschoolInstitution = true ∧ p.specialisedProgramme = true ∧ p.ministryConsent = true ∧
       p.qualifiedForPost = true ∧ p.healthFitness = true ∧
       (p.post = .associate → p.supervisedByEducator = true) ∧ additionalTraining.Holds p
     allows := fun p carries => carries = true → p.post = .associate → r = .carriesOut } :
    Permission Person Bool).toNorm

/-- Witness: a kindergarten in Kakanj runs a dance programme with the Ministry's consent. An associate with a completed
secondary school of an educational orientation and a dance course, never employed in a preschool institution before,
carries it out under an educator's professional supervision. -/
def witness : Person :=
  { inPreschoolInstitution := true, specialisedProgramme := true, ministryConsent := true, post := .associate,
    qualifiedForPost := true, healthFitness := true, supervisedByEducator := true,
    educatorOrListedSpecialist := false, higherEducation := false, over20YearsEducator := false, inPostAtEntry := false }

/-- Second witness: the same programme carried out by a carer with a secondary medical school and a dance course, whom
no educator supervises. -/
def carerWitness : Person := { witness with post := .carer, supervisedByEducator := false }

theorem framework_applies : frameworkWho.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkWho, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longService, transition, witness]

theorem framework_applies_carer : frameworkWho.applies carerWitness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkWho, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longService, transition, witness, carerWitness]

/-- Once the Ministry has judged the training sufficient, both norms govern: the cantonal law has the associate carry
out the programme, the framework law lets a person with secondary education at most assist. Different legal orders and
no deferring clause: genuine. -/
theorem conflict (h : additionalTraining.Holds witness) :
    GenuineConflict frameworkWho (cantonWorker .carriesOut) :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, fun _ => rfl, h⟩,
    ⟨true, fun _ _ => rfl, fun hc => Bool.noConfusion (hc rfl).1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The carer's case collides on either reading of the associate's part. -/
theorem conflict_carer (r : Role) (h : additionalTraining.Holds carerWitness) :
    GenuineConflict frameworkWho (cantonWorker r) :=
  ⟨carerWitness, ⟨framework_applies_carer,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, fun hp => Post.noConfusion hp, h⟩,
    ⟨true, fun _ hp => Post.noConfusion hp, fun hc => Bool.noConfusion (hc rfl).1⟩⟩,
    unsettled_of_order_ne (by cases r <;> decide) (fun h => h) (fun h => h)⟩

/-- If an associate only assists the supervising educator, no associate's case collides. -/
theorem no_collision_assistsOnly (p : Person) (hp : p.post = .associate) :
    ¬ Collide frameworkWho (cantonWorker .assistsOnly) p := by
  intro ⟨_, _, _, ha, hn⟩
  exact hn fun hc => Role.noConfusion (ha hc hp)

/-- Control: a worker who is a listed specialist with higher education collides with nothing. -/
theorem no_collision_specialist :
    ¬ Collide frameworkWho (cantonWorker .carriesOut)
      { witness with educatorOrListedSpecialist := true, higherEducation := true } := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0984
