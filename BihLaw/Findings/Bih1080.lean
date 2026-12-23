import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1080: director of a preschool institution in Srednjobosanski kanton: a degree in 'other social sciences' suffices (Zakon o predškolskom odgoju i obrazovanju čl. 57 st. 2) vs a degree in preschool education, pedagogy, special pedagogy or psychology, or exceptionally an outstanding preschool teacher (Okvirni zakon o predškolskom odgoju i obrazovanju u BiH čl. 37 st. 2)

Formalized in MH-922, on the shape of the certified BIH-0560.

Texts read: Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07, no
amending law known), 'framework'; Zakon o predškolskom odgoju i obrazovanju (Službene novine Srednjobosanskog kantona
10/17 with 11/21 applied in MH-767, not an official consolidated text), 'SBK'.

Modelling choices.
* Situation: a candidate for director of a preschool institution of the canton. Conduct: whether he is appointed (`Bool`).
* 'ili drugih društvenih nauka' adds fields to the four named before it: 'drugih' says other than those. It is not read
  as 'sciences akin to the four'; the words set no such limit. Sociology, the witness's field, is a social science on any
  classification, so no open term is needed.
* 'visoko obrazovanje' (SBK) and 'visoku stručnu spremu' (framework) are one flag, `higherEducation`; the witness holds
  a four-year degree (VII), which is both.
* The framework's 'Izuzetno' sentence is an `Exception` written for **every** preschool teacher ('istaknuti, u praksi
  dokazani' dropped), which only narrows the framework norm. The SBK article repeats that sentence; its second limb
  agrees with the framework and is not modelled.
* SBK čl. 75 st. 4 keeps a director in post when the act entered into force until the end of the term; it concerns no new
  appointment, and the witness is one.
* Binding force: framework čl. 3 binds the cantons' education authorities and the registered institutions to 'principe i
  norme utvrđene ovim zakonom'; čl. 51 obliged the cantons to align their laws within six months. No provision in corpus
  ranks the framework law above cantonal law; whether the State could bind the cantons in preschool education is a
  constitutional question this module does not decide.
  No clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1080

/-- Fields of higher education the two articles name. -/
inductive Field where
  | preschool
  | pedagogy
  | specialPedagogy
  | psychology
  /-- 'drugih društvenih nauka' (SBK čl. 57 st. 2). -/
  | otherSocialScience
  /-- Any field neither article names. -/
  | unlisted
  deriving Repr, DecidableEq

/-- A candidate for director of a preschool institution in Srednjobosanski kanton. -/
structure Applicant where
  field : Field
  /-- Higher education ('visoko obrazovanje', 'visoka stručna sprema') in `field`. -/
  higherEducation : Bool
  /-- A preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years of experience 'na odgojno-obrazovnim poslovima nakon diplomiranja'. -/
  educationalYears : Nat
  /-- The general conditions ('općih uvjeta predviđenih zakonom'). -/
  generalConditions : Bool
  deriving Repr

/-- The framework's four fields. -/
def Field.frameworkListed : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology => true
  | _ => false

/-- The fields of SBK čl. 57 st. 2: the same four and the other social sciences. -/
def Field.cantonListed : Field → Bool
  | .unlisted => false
  | _ => true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21",
    article := article }

/-- Framework čl. 37 st. 2 sentence 2: 'Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u
praksi dokazani nastavnik predškolskog odgoja i obrazovanja.' Written for every preschool teacher. -/
def preschoolTeacherException : Exception Applicant :=
  { source := frameworkSource "čl. 37 st. 2"
    holds := fun a => a.preschoolTeacher = true }

/-- Framework čl. 37 st. 2 sentence 1: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti
predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije.'

Conditions encoded: a candidate without higher education in one of the four fields. Exception: a preschool teacher.
Compliant: he is not appointed. -/
def frameworkDirector : Norm Applicant Bool :=
  { source := frameworkSource "čl. 37 st. 2"
    scope := fun a => ¬ (a.field.frameworkListed = true ∧ a.higherEducation = true)
    exceptions := [preschoolTeacherException]
    deontic := .duty fun _ c => c = false }

/-- SBK čl. 57 st. 2: 'Direktorom predškolske ustanove može biti imenovano lice koje, osim općih uvjeta predviđenih
zakonom, ima visoko obrazovanje iz oblasti predškolskoga odgoja, pedagogije, specijalne pedagogije, psihologije ili
drugih društvenih nauka, te najmanje pet godina radnoga iskustva na odgojno-obrazovnim poslovima nakon diplomiranja …'

Conditions encoded: the general conditions, higher education in a listed field, at least five years of educational work
after the degree. Allowed: appointment. -/
def cantonDirector : Norm Applicant Bool :=
  ({ source := cantonSource "čl. 57 st. 2"
     applies := fun a => a.generalConditions = true ∧ a.field.cantonListed = true ∧ a.higherEducation = true ∧
       5 ≤ a.educationalYears
     allows := fun _ c => c = true } : Permission Applicant Bool).toNorm

/-- Witness: in 2026 a graduate in sociology (VII), who meets the general conditions, has taught in a secondary school
for five years since graduating and was never a preschool teacher, applies to be director of a public kindergarten in
Travnik. -/
def witness : Applicant :=
  { field := .otherSocialScience, higherEducation := true, preschoolTeacher := false, educationalYears := 5,
    generalConditions := true }

theorem framework_applies : frameworkDirector.applies witness := by
  refine ⟨fun ⟨h, _⟩ => Bool.noConfusion h, ?_⟩
  intro e he
  simp only [frameworkDirector, List.mem_singleton] at he
  subst he
  simp [preschoolTeacherException, witness]

/-- Both norms govern the witness: the cantonal law allows the appointment of a sociologist with five years of
educational work; the framework requires a degree in one of its four fields, and he is no preschool teacher. Different
legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkDirector cantonDirector :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a candidate with a degree in one of the framework's four fields collides with nothing. -/
theorem no_collision_listed (a : Applicant) (hf : a.field.frameworkListed = true) (hd : a.higherEducation = true) :
    ¬ Collide frameworkDirector cantonDirector a := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨hf, hd⟩

/-- Control: a preschool teacher falls under the framework's exception. -/
theorem no_collision_preschoolTeacher (a : Applicant) (h : a.preschoolTeacher = true) :
    ¬ Collide frameworkDirector cantonDirector a :=
  not_collide_of_defeated_left ⟨preschoolTeacherException, by simp [frameworkDirector], h⟩

end BihLaw.Findings.Bih1080
