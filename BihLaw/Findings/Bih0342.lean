import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0342: qualifications of the director of a preschool institution in Brčko District: higher education in preschool education, pedagogy, special pedagogy or psychology, or else a distinguished preschool teacher (Okvirni zakon o predškolskom odgoju i obrazovanju u BiH čl. 37 st. 2) vs the Brčko law also admits higher education 'u oblasti … osnovnog i srednjeg obrazovanja' (Brčko Zakon o predškolskom vaspitanju i obrazovanju čl. 39 tač. a, as amended by 24/20)

Formalized in MH-527.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 2:
'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja.' čl. 3 binds the competent education authorities of Brčko District and
the registered institutions to apply 'principe i norme utvrđene ovim zakonom'; čl. 51 obliged the District to
harmonise its law within six months; čl. 53 st. 2 extends it to private institutions.

Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta
BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25; čl. 39 as replaced by 21/10 čl. 5 and
amended by 24/20 čl. 2, applied by hand, MH-424), čl. 39: 'Za direktora i pomoćnika direktora predškolske ustanove može
biti imenovana osoba koja pored općih uslova ispunjava i sljedeće posebne uslove: a) visoka stručna sprema u oblasti
predškolskog odgoja, osnovnog i srednjeg obrazovanja, pedagogije, specijalne pedagogije, psihologije ili
pedagogije-psihologije; b) najmanje pet godina radnog iskustva u struci nakon sticanja visoke stručne spreme; c)
izražene organizacione sposobnosti.' čl. 38 st. 2: the gradonačelnik appoints the director of a public institution, on
the proposal of the Odbor za zapošljavanje u obrazovnim institucijama; st. 6: the founder of a private one.

Modelling choices.
* Situation: a candidate for director of a preschool institution in Brčko District: the field of his 'visoka stručna
  sprema' (`Field`; `vss` whether he has it), whether he is a preschool teacher, his years of experience in his
  profession after it, the general conditions.
* Conduct: whether he is appointed director (`Bool`).
* Reading of 'visoka stručna sprema u oblasti … osnovnog i srednjeg obrazovanja' (24/20): a degree that qualifies for
  teaching in primary or secondary school, such as class teaching ('razredna nastava'). The list names pedagogy,
  special pedagogy, psychology and pedagogy-psychology separately, so the words 24/20 added must reach further than
  them, or the amendment would add nothing.
* 'pedagogije-psihologije' (39/08) is within the framework's 'pedagogije … ili psihologije' (`frameworkListed`).
* The framework exception is written for **every** preschool teacher ('istaknuti, u praksi dokazani' dropped), which
  only narrows the framework norm.
* 'izražene organizacione sposobnosti' is an open term, decided by the gradonačelnik on the Odbor's proposal (by the
  founder for a private institution); the conflict holds if it is determined to be met in the witness
  (`Determined [organisationalAbility] witness`).
* Binding force: framework čl. 3, čl. 51; Statut Brčko distrikta čl. 1 st. 4 ('Zakoni i odluke svih vlasti Distrikta
  moraju biti u skladu s važećim zakonima i odlukama institucija Bosne i Hercegovine'). *Lex superior* would name the
  framework norm to apply but would not settle the collision; whether the State could legislate on preschool education
  at all is a constitutional question this module does not decide. No clause of either act yields to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0342

/-- Fields of 'visoka stručna sprema' the two articles name. -/
inductive Field where
  | preschool
  | pedagogy
  | specialPedagogy
  | psychology
  | pedagogyPsychology
  /-- A degree qualifying for teaching in primary or secondary school (class or subject teaching). -/
  | primarySecondaryEducation
  | other
  deriving Repr, DecidableEq

/-- A candidate for director of a preschool institution in Brčko District. -/
structure Applicant where
  field : Field
  /-- He holds 'visoka stručna sprema' in that field. -/
  vss : Bool
  /-- He is a preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years of experience in his profession after obtaining 'visoka stručna sprema'. -/
  experienceYears : Nat
  /-- The general conditions ('općih uslova'). -/
  generalConditions : Bool
  deriving Repr

/-- The framework's four fields; pedagogy-psychology is pedagogy and psychology. -/
def Field.frameworkListed : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology | .pedagogyPsychology => true
  | _ => false

/-- The fields of Brčko čl. 39 tač. a. -/
def Field.brckoListed : Field → Bool
  | .other => false
  | _ => true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25",
    article := article }

/-- Brčko čl. 39 tač. c: 'izražene organizacione sposobnosti'. -/
def organisationalAbility : OpenTerm Applicant :=
  { term := "izražene organizacione sposobnosti"
    source := brckoSource "čl. 39 tač. c"
    decidedBy := "the gradonačelnik on the proposal of the Odbor za zapošljavanje u obrazovnim institucijama (čl. 38 st. 2); the founder of a private institution (čl. 38 st. 6)"
    why := "the law gives no criteria for organisational ability" }

/-- Framework čl. 37 st. 2 sentence 2: 'Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u
praksi dokazani nastavnik predškolskog odgoja i obrazovanja.' Written for every preschool teacher. -/
def distinguishedPreschoolTeacher : Exception Applicant :=
  { source := frameworkSource "čl. 37 st. 2"
    holds := fun a => a.preschoolTeacher = true }

/-- Framework čl. 37 st. 2 sentence 1: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti
predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije.'

Conditions encoded: a candidate for director without 'visoka stručna sprema' in one of the listed fields. Exception: a
preschool teacher. Compliant: he is not appointed. -/
def frameworkDirector : Norm Applicant Bool :=
  { source := frameworkSource "čl. 37 st. 2"
    scope := fun a => ¬ (a.field.frameworkListed = true ∧ a.vss = true)
    exceptions := [distinguishedPreschoolTeacher]
    deontic := .duty fun _ c => c = false }

/-- Brčko čl. 39: 'Za direktora … može biti imenovana osoba koja pored općih uslova ispunjava i sljedeće posebne
uslove: a) visoka stručna sprema u oblasti predškolskog odgoja, osnovnog i srednjeg obrazovanja, pedagogije, …; b)
najmanje pet godina radnog iskustva u struci nakon sticanja visoke stručne spreme; c) izražene organizacione
sposobnosti.'

Conditions encoded: the general conditions, 'visoka stručna sprema' in a listed field, at least five years of
experience after it, and the open term of tač. c. Allowed: appointment. -/
def brckoDirector : Norm Applicant Bool :=
  ({ source := brckoSource "čl. 39 tač. a"
     applies := fun a => a.generalConditions = true ∧ a.field.brckoListed = true ∧ a.vss = true ∧
       5 ≤ a.experienceYears ∧ organisationalAbility.Holds a
     allows := fun _ c => c = true } : Permission Applicant Bool).toNorm

/-- Witness: a graduate class teacher ('profesor razredne nastave', visoka stručna sprema qualifying her to teach in
primary school), not a preschool teacher, with eight years of teaching after graduating, applies to be director of
a preschool institution of the District. -/
def witness : Applicant :=
  { field := .primarySecondaryEducation, vss := true, preschoolTeacher := false, experienceYears := 8,
    generalConditions := true }

theorem framework_applies : frameworkDirector.applies witness := by
  refine ⟨fun ⟨h, _⟩ => Bool.noConfusion h, ?_⟩
  intro e he
  simp only [frameworkDirector, List.mem_singleton] at he
  subst he
  simp [distinguishedPreschoolTeacher, witness]

/-- If the appointing body finds her organisational ability marked, both norms govern: the Brčko law allows her
appointment, the framework requires higher education in preschool education, pedagogy, special pedagogy or
psychology, and she is no preschool teacher. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : Determined [organisationalAbility] witness) :
    GenuineConflict frameworkDirector brckoDirector :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, h _ (List.mem_singleton.mpr rfl)⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a pedagogue (within both lists) collides with nothing. -/
theorem no_collision_pedagogue :
    ¬ Collide frameworkDirector brckoDirector { witness with field := .pedagogy } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0342
