import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0560: qualifications of the director of a preschool institution in Županija Posavska: higher education in preschool education, pedagogy, special pedagogy or psychology, or else a distinguished preschool teacher (Okvirni zakon o predškolskom odgoju i obrazovanju u BiH čl. 37 st. 2) vs the cantonal law also admits a graduate in class teaching or in subject teaching (Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj čl. 67, as replaced by 11/22)

Formalized in MH-602.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 2:
'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja.' čl. 3 binds the education authorities of the cantons and the registered
institutions to apply 'principe i norme utvrđene ovim zakonom'; čl. 51 obliged the cantons to harmonise their laws
within six months; čl. 53 st. 2 extends the act to private institutions. Text: 88/07 as published (no amending law
known).

Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije Posavske 8/08, 10/16, 11/22,
6/26; amending laws applied by hand, MH-528), čl. 67 (replaced whole by 11/22 čl. 1, in force 21. 7. 2022; 6/26 did not
touch it): 'Za ravnatelja predškolske ustanove može biti imenovana osoba koja pored općih uvjeta utvrđenih Zakonom ima
visoku stručnu spremu (VII/1) ili drugi ciklus sveučilišnog studija stečen u skladu s bolonjskim procesom ili prvi
ciklus na kojem se stječe najmanje 240 ECTS bodova iz područja: predškolskog odgoja, razredna nastave, predmetne
nastave, pedagogije, specijalne pedagogije ili psihologije te najmanje 5 godina radnog staža u struci nakon stjecanja
stručne spreme.' čl. 64 tač. e and čl. 66 st. 2: the governing board (Upravno vijeće) appoints the director, with the
founder's prior consent. čl. 3 repeats the framework's binding clause for the cantonal act itself.

Modelling choices.
* Situation: a candidate for director of a preschool institution in Županija Posavska: the field of his higher
  education (`Field`), whether he holds it at the level čl. 67 names (`vss`: VII/1, a second Bologna cycle, or a first
  cycle of at least 240 ECTS, read as the framework's 'visoka stručna sprema'), whether he is a preschool teacher, his
  years of service in his profession after the degree, the general conditions.
* Conduct: whether he is appointed director (`Bool`).
* 'predmetne nastave' and 'razredna nastave' are teaching qualifications for primary and secondary school; neither is
  'predškolskog odgoja', 'pedagogije', 'specijalne pedagogije' or 'psihologije' of the framework (`frameworkListed`).
  The witness, a subject teacher, does not depend on how class teaching is read.
* Whether a first Bologna cycle of 240 ECTS is 'visoka stručna sprema' does not matter for the witness, who holds
  VII/1; the module encodes one `vss` flag for both acts alike.
* The framework exception is written for **every** preschool teacher ('istaknuti, u praksi dokazani' dropped), which
  only narrows the framework norm.
* No open term: the general conditions, the field and the years of service are facts.
* Binding force: framework čl. 3, čl. 51, čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal
  law; whether the State could bind the cantons in preschool education is a constitutional question this module does
  not decide. No clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0560

/-- Fields of higher education the two articles name. -/
inductive Field where
  | preschool
  | classTeaching
  | subjectTeaching
  | pedagogy
  | specialPedagogy
  | psychology
  | other
  deriving Repr, DecidableEq

/-- A candidate for director of a preschool institution in Županija Posavska. -/
structure Applicant where
  field : Field
  /-- He holds higher education at the level čl. 67 names ('visoka stručna sprema'). -/
  vss : Bool
  /-- He is a preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years of service in his profession after the degree. -/
  serviceYears : Nat
  /-- The general conditions ('općih uvjeta utvrđenih Zakonom'). -/
  generalConditions : Bool
  deriving Repr

/-- The framework's four fields. -/
def Field.frameworkListed : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology => true
  | _ => false

/-- The six fields of ŽP čl. 67. -/
def Field.cantonListed : Field → Bool
  | .other => false
  | _ => true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26",
    article := article }

/-- Framework čl. 37 st. 2 sentence 2: 'Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u
praksi dokazani nastavnik predškolskog odgoja i obrazovanja.' Written for every preschool teacher. -/
def preschoolTeacherException : Exception Applicant :=
  { source := frameworkSource "čl. 37 st. 2"
    holds := fun a => a.preschoolTeacher = true }

/-- Framework čl. 37 st. 2 sentence 1: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti
predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije.'

Conditions encoded: a candidate for director without 'visoka stručna sprema' in one of the four fields. Exception: a
preschool teacher. Compliant: he is not appointed. -/
def frameworkDirector : Norm Applicant Bool :=
  { source := frameworkSource "čl. 37 st. 2"
    scope := fun a => ¬ (a.field.frameworkListed = true ∧ a.vss = true)
    exceptions := [preschoolTeacherException]
    deontic := .duty fun _ c => c = false }

/-- ŽP čl. 67: 'Za ravnatelja predškolske ustanove može biti imenovana osoba koja pored općih uvjeta utvrđenih Zakonom
ima visoku stručnu spremu (VII/1) … iz područja: predškolskog odgoja, razredna nastave, predmetne nastave,
pedagogije, specijalne pedagogije ili psihologije te najmanje 5 godina radnog staža u struci nakon stjecanja stručne
spreme.'

Conditions encoded: the general conditions, higher education in a listed field, at least five years of service after
it. Allowed: appointment. -/
def cantonDirector : Norm Applicant Bool :=
  ({ source := cantonSource "čl. 67"
     applies := fun a => a.generalConditions = true ∧ a.field.cantonListed = true ∧ a.vss = true ∧
       5 ≤ a.serviceYears
     allows := fun _ c => c = true } : Permission Applicant Bool).toNorm

/-- Witness: in 2026 a graduate teacher of mathematics (VII/1, subject teaching), who meets the general conditions,
has taught in a primary school for seven years after graduating and is not a preschool teacher, applies to be director
of a municipal kindergarten in Orašje. -/
def witness : Applicant :=
  { field := .subjectTeaching, vss := true, preschoolTeacher := false, serviceYears := 7,
    generalConditions := true }

theorem framework_applies : frameworkDirector.applies witness := by
  refine ⟨fun ⟨h, _⟩ => Bool.noConfusion h, ?_⟩
  intro e he
  simp only [frameworkDirector, List.mem_singleton] at he
  subst he
  simp [preschoolTeacherException, witness]

/-- Both norms govern the witness: the cantonal law allows the appointment of a subject teacher with five years of
service; the framework requires higher education in preschool education, pedagogy, special pedagogy or psychology,
and he is no preschool teacher. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkDirector cantonDirector :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same holds for a graduate class teacher ('razredna nastava'). -/
theorem conflict_classTeacher :
    GenuineConflictAt frameworkDirector cantonDirector { witness with field := .classTeaching } :=
  ⟨⟨⟨fun ⟨h, _⟩ => Bool.noConfusion h, by
      intro e he
      simp only [frameworkDirector, List.mem_singleton] at he
      subst he
      simp [preschoolTeacherException, witness]⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a pedagogue (within both lists) collides with nothing. -/
theorem no_collision_pedagogue :
    ¬ Collide frameworkDirector cantonDirector { witness with field := .pedagogy } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨rfl, rfl⟩

/-- Control: a preschool teacher falls under the framework's exception. -/
theorem no_collision_preschoolTeacher :
    ¬ Collide frameworkDirector cantonDirector { witness with preschoolTeacher := true } :=
  not_collide_of_defeated_left ⟨preschoolTeacherException, by simp [frameworkDirector], rfl⟩

end BihLaw.Findings.Bih0560
