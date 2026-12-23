import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0983: carers (njegovatelji) with secondary medical education in Zeničko-dobojski kanton carry out the comprehensive development programme and educational work (Zakon o predškolskom odgoju i obrazovanju čl. 28 st. 4, čl. 41 st. 1, čl. 42 st. 4) vs programmes are carried out by educators and specialists with higher education, medical staff with secondary school giving care or taking part as assistants (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 29 st. 2–3, čl. 30)

Formalized in MH-905.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 29 st. 2:
'Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju odgajatelji,
specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni
radnici) s visokom stručnom spremom.' st. 3: 'Njegu i brigu o zaštiti i unapređenju zdravlja djece u dobi od šest
mjeseci do polaska u školu realiziraju medicinski radnici sa završenim fakultetom, visokom ili srednjom medicinskom
školom.' čl. 30: 'U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i srednjom stručnom
spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera.' čl. 54 st. 2–3: educators with more
than 20 years' service, and the transition for staff in post. čl. 1 st. 2: its standards 'ne mogu se smanjivati'; čl. 3
binds the cantons' education authorities and the institutions; čl. 51: the cantons' laws are to be aligned with it.

Zakon o predškolskom odgoju i obrazovanju (Službene novine Zeničko-dobojskog kantona 12/26, not amended), čl. 28 st. 3:
the comprehensive programme is made up of 'program njege i odgojno-obrazovnog rada' for children under three and three
programmes 'odgojno-obrazovnog rada' for the fourth to sixth year of life. st. 4: 'Cjeloviti razvojni program realizuju
njegovatelji i odgajatelji.' čl. 41 st. 1: 'Odgojno-obrazovni rad u predškolskoj ustanovi obavljaju odgajatelji,
njegovatelji i stručni saradnici.' st. 2: 'Primarni zadatak odgajatelja, njegovatelja i stručnih saradnika je odgoj,
obrazovanje, njega i zaštita djece …'. čl. 42 st. 1: for the work of čl. 41 'odgojno-obrazovni radnici … trebaju imati
stručnu spremu i utvrđenu zdravstvenu sposobnost'. st. 4: 'Posao njegovatelja mogu obavljati lica sa najmanje srednjom
stručnom spremom medicinskog ili pedijatrijskog smjera/medicinskog usmjerenja.' čl. 3 tač. l: 'Njegovatelj … je lice
kvalificirano da se bavi njegom i zaštitom djece predškolske dobi.'

Modelling choices.
* Situation: a person employed in a preschool institution of the canton for the comprehensive programme.
* Conduct: whether the person gives care, and whether they carry out educational work themselves rather than assisting.
* **What the canton gives the carer decides it** (`CarerPart`). `.educationalWork` (the reading taken): čl. 41 st. 1
  names 'odgojno-obrazovni rad' itself, not care, as what carers do, st. 2 makes 'odgoj, obrazovanje' their primary task
  as the educators', čl. 42 counts them among the 'odgojno-obrazovni radnici', and čl. 28 st. 4 has them carry out a
  programme three of whose four parts are educational work only. `.careOnly`: from the definition in čl. 3 tač. l, each
  carries out their own part and the carer's is care; then framework čl. 29 st. 3 is met and nothing collides
  (`no_collision_careOnly`). A definition by qualification does not take back the work čl. 41 st. 1 assigns.
* The framework norm: čl. 29 st. 2 with čl. 30, as in the certified BIH-0346 and BIH-0542. St. 3 opens care and health to
  medical staff with secondary school, so care never fails the norm.
* Binding force and priority: framework čl. 3, čl. 51, čl. 1 st. 2. The norms belong to different legal orders and no
  clause orders them (`unsettled_of_order_ne`); whether the State could bind the cantons in preschool education is a
  constitutional question this module does not decide (as BIH-0346, BIH-0562).
-/

namespace BihLaw.Findings.Bih0983

/-- A person employed in a preschool institution of the canton for the comprehensive development programme. -/
structure Person where
  /-- The work is done in a public or private preschool institution (framework čl. 18 st. 1, čl. 53 st. 2; ZDK čl. 3
  tač. b, čl. 85 st. 1). -/
  inPreschoolInstitution : Bool
  /-- They work in the comprehensive development programme (ZDK čl. 28). -/
  comprehensiveProgramme : Bool
  /-- Employed as a carer ('njegovatelj'). -/
  carer : Bool
  /-- At least secondary education of a medical or paediatric orientation (ZDK čl. 42 st. 4). -/
  medicalSecondaryOrMore : Bool
  /-- Established fitness for work (ZDK čl. 42 st. 1). -/
  healthFitness : Bool
  /-- An educator, or a pedagogue, special pedagogue, speech therapist, psychologist, doctor or social worker. -/
  educatorOrListedSpecialist : Bool
  /-- Higher education ('visoka stručna sprema'). -/
  higherEducation : Bool
  /-- An educator with more than 20 years' service (framework čl. 54 st. 2). -/
  over20YearsEducator : Bool
  /-- Employed with an unsuitable qualification when the framework law entered into force (čl. 54 st. 3). -/
  inPostAtEntry : Bool
  deriving Repr

/-- What the person does. -/
structure Work where
  /-- Care and health protection of the children. -/
  care : Bool
  /-- Carries out educational work themselves, not as an assistant or volunteer. -/
  educationalWork : Bool
  deriving Repr

/-- Two readings of the part ZDK čl. 28 st. 4 and čl. 41 st. 1 give the carer. -/
inductive CarerPart where
  /-- Educational work as well as care. -/
  | educationalWork
  /-- Care only (from čl. 3 tač. l). -/
  | careOnly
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
Compliant: the person carries out educational work only if they are an educator or a listed specialist with higher
education; care is left free (čl. 29 st. 3). -/
def frameworkWho : Norm Person Work :=
  { source := frameworkSource "čl. 29 st. 2"
    scope := fun p => p.inPreschoolInstitution = true
    exceptions := [longService, transition]
    deontic := .duty fun p w =>
      w.educationalWork = true → p.educatorOrListedSpecialist = true ∧ p.higherEducation = true }

/-- ZDK čl. 41 st. 1 with čl. 28 st. 4 and čl. 42 st. 1 and 4 (quoted above).

Conditions encoded: a preschool institution; the comprehensive programme; a carer; at least secondary education of a
medical or paediatric orientation; fitness for work. Allowed: care, and on the reading taken educational work too. -/
def cantonCarer (r : CarerPart) : Norm Person Work :=
  ({ source := cantonSource "čl. 41 st. 1"
     applies := fun p => p.inPreschoolInstitution = true ∧ p.comprehensiveProgramme = true ∧ p.carer = true ∧
       p.medicalSecondaryOrMore = true ∧ p.healthFitness = true
     allows := fun _ w => w.educationalWork = true → r = .educationalWork } : Permission Person Work).toNorm

/-- Witness: after the law of 12/26 a kindergarten in Zenica employs as a carer a nurse with a completed secondary
medical school, fit for work and never employed in a preschool institution before; the nurse leads the educational
activities of a group on their own. -/
def witness : Person :=
  { inPreschoolInstitution := true, comprehensiveProgramme := true, carer := true, medicalSecondaryOrMore := true,
    healthFitness := true, educatorOrListedSpecialist := false, higherEducation := false,
    over20YearsEducator := false, inPostAtEntry := false }

theorem framework_applies : frameworkWho.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkWho, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longService, transition, witness]

/-- In the witness both norms govern: the cantonal law has the carer do educational work, the framework law lets a
person with a secondary medical school give care or assist, not carry out the programme. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkWho (cantonCarer .educationalWork) :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
    ⟨⟨true, true⟩, fun _ => rfl, fun hc => Bool.noConfusion (hc rfl).1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If the canton gives the carer only the care part, nothing collides, whoever the carer is. -/
theorem no_collision_careOnly (p : Person) : ¬ Collide frameworkWho (cantonCarer .careOnly) p := by
  intro ⟨_, _, _, ha, hn⟩
  exact hn fun he => CarerPart.noConfusion (ha he)

/-- Control: a carer who holds an educator's higher education collides with nothing. -/
theorem no_collision_educator :
    ¬ Collide frameworkWho (cantonCarer .educationalWork)
      { witness with educatorOrListedSpecialist := true, higherEducation := true } := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0983
