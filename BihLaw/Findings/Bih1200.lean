import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1200: director of a preschool institution in Kanton Sarajevo: a degree of a humanities or social sciences faculty suffices (Zakon o predškolskom odgoju i obrazovanju čl. 48 st. 4) vs higher education in preschool education, pedagogy, special pedagogy or psychology, or exceptionally a distinguished preschool teacher (state Okvirni zakon čl. 37 st. 2)

Formalized in MH-959, the shape of the certified BIH-0262, BIH-0345 and BIH-0560; the open term as in BIH-0342.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 2:
'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja.' čl. 53 st. 2: the act applies to private institutions too.

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08, 21/09, 33/21,
31/22; amending laws applied by hand, MH-808; none touched the articles cited here), čl. 48 st. 4:
'Za direktora predškolske ustanove može biti imenovano lice koje, osim općih uslova, ima najmanje VII stepen stručne
spreme iz oblasti predškolskog odgoja i obrazovanja, fakultet humanističkog smjera ili fakultet društvenog smjera.'
st. 5: 'Lice koje se imenuje za direktora predškolske ustanove mora imati najmanje 5 godina radnog iskustva, a naročito
se ističe svojim radom u organizaciji odgojno-obrazovne djelatnosti, pedagoškoj teoriji i praksi. Potrebno radno iskustvo
podrazumijeva rad na poslovima odgoja i obrazovanja sa VII ili VI stepenom stručne spreme i položen stručni ispit za
obavljanje odgojno-obrazovnog rada.' st. 1–2: the governing board appoints, with the consent of the founder or, in a
public institution, of the Government.

Modelling choices.
* Situation: a candidate for director of a preschool institution of the canton, public or private (neither st. 4 nor
  the framework's st. 2 distinguishes). Conduct: whether the candidate is appointed.
* The three items of st. 4, joined by a comma and 'ili', are alternatives. Unlike BIH-1030's article, the sentence is
  grammatical so read.
* Pedagogy, special pedagogy and psychology may themselves be studied at such faculties; there the two norms agree. The
  cantonal words name the orientation of the faculty, not a field, so they reach every other field too (`otherSocial`).
* st. 5's experience is work in education generally, not in a preschool institution. The five years and the examination
  are facts; 'naročito se ističe svojim radom …' is an `OpenTerm`, and the theorem takes its determination as a
  hypothesis.
* The framework exception is written for **every** preschool teacher ('istaknuti, u praksi dokazani' dropped), which only
  narrows the framework norm.
* 'visoka stručna sprema' and 'VII stepen' are one flag (`vss`).
* Binding force: framework čl. 3 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'), čl. 51
  (cantonal laws to be aligned within six months). No provision in corpus ranks the framework law above cantonal law;
  whether the State could bind the cantons in preschool education is a constitutional question this module does not
  decide. No clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1200

/-- Fields of higher education. -/
inductive Field where
  | preschool
  | pedagogy
  | specialPedagogy
  | psychology
  /-- Another field of a humanities faculty ('fakultet humanističkog smjera'). -/
  | otherHumanities
  /-- Another field of a social sciences faculty ('fakultet društvenog smjera'), such as sociology. -/
  | otherSocial
  /-- A field of neither orientation. -/
  | other
  deriving Repr, DecidableEq

/-- A candidate for director of a preschool institution in Kanton Sarajevo. -/
structure Applicant where
  field : Field
  /-- VII degree ('visoka stručna sprema'). -/
  vss : Bool
  /-- A preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years of work in education with a VII or VI degree (KS čl. 48 st. 5). -/
  educationYears : Nat
  /-- The professional examination for educational work is passed (KS čl. 48 st. 5). -/
  professionalExam : Bool
  /-- The general conditions ('osim općih uslova'). -/
  generalConditions : Bool
  deriving Repr

/-- The framework's four fields. -/
def Field.frameworkListed : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology => true
  | _ => false

/-- The three alternatives of KS čl. 48 st. 4: preschool education, a humanities or a social sciences faculty. -/
def Field.cantonListed : Field → Bool
  | .other => false
  | _ => true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
    article := article }

/-- KS čl. 48 st. 5: 'naročito se ističe svojim radom u organizaciji odgojno-obrazovne djelatnosti, pedagoškoj teoriji i
praksi'. -/
def outstandingWork : OpenTerm Applicant :=
  { term := "naročito se ističe svojim radom u organizaciji odgojno-obrazovne djelatnosti, pedagoškoj teoriji i praksi"
    source := ksSource "čl. 48 st. 5"
    decidedBy := "the governing board that appoints the director, with the consent of the founder or the Government (čl. 48 st. 1–2)"
    why := "the law gives no criteria for outstanding work" }

/-- Framework čl. 37 st. 2 sentence 2: 'Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u
praksi dokazani nastavnik predškolskog odgoja i obrazovanja.' Written for every preschool teacher. -/
def preschoolTeacherException : Exception Applicant :=
  { source := frameworkSource "čl. 37 st. 2"
    holds := fun a => a.preschoolTeacher = true }

/-- Framework čl. 37 st. 2 sentence 1: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti
predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije.'

Conditions encoded: a candidate for director without 'visoka stručna sprema' in one of the four fields. Exception: a
preschool teacher. Compliant: no appointment. -/
def frameworkDirector : Norm Applicant Bool :=
  { source := frameworkSource "čl. 37 st. 2"
    scope := fun a => ¬ (a.field.frameworkListed = true ∧ a.vss = true)
    exceptions := [preschoolTeacherException]
    deontic := .duty fun _ c => c = false }

/-- KS čl. 48 st. 4 with st. 5: 'Za direktora predškolske ustanove može biti imenovano lice koje, osim općih uslova, ima
najmanje VII stepen stručne spreme iz oblasti predškolskog odgoja i obrazovanja, fakultet humanističkog smjera ili
fakultet društvenog smjera.'

Conditions encoded: the general conditions, the degree, one of the three alternatives; from st. 5 five years of work in
education, the professional examination and the open term. Allowed: appointment. -/
def ksDirector : Norm Applicant Bool :=
  ({ source := ksSource "čl. 48 st. 4"
     applies := fun a => a.generalConditions = true ∧ a.vss = true ∧ a.field.cantonListed = true ∧
       5 ≤ a.educationYears ∧ a.professionalExam = true ∧ outstandingWork.Holds a
     allows := fun _ c => c = true } : Permission Applicant Bool).toNorm

/-- Witness: in 2026 a graduate sociologist (VII, a social sciences faculty), who has taught sociology in a secondary
school for seven years, has passed the professional examination and was never a preschool teacher, applies in the
competition for director of a kindergarten in Sarajevo. -/
def witness : Applicant :=
  { field := .otherSocial, vss := true, preschoolTeacher := false, educationYears := 7, professionalExam := true,
    generalConditions := true }

theorem framework_applies : frameworkDirector.applies witness := by
  refine ⟨fun ⟨h, _⟩ => Bool.noConfusion h, ?_⟩
  intro e he
  simp only [frameworkDirector, List.mem_singleton] at he
  subst he
  simp [preschoolTeacherException, witness]

/-- If the governing board finds the candidate's work outstanding, both norms govern: the cantonal law allows the
appointment of a graduate of a social sciences faculty; the framework requires higher education in one of four fields,
sociology is none of them, and the candidate is no preschool teacher. Different legal orders and no deferring clause:
genuine. -/
theorem conflict (h : Determined [outstandingWork] witness) : GenuineConflict frameworkDirector ksDirector :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, rfl, by decide, rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with a VII degree in any of the framework's four fields nothing collides. -/
theorem no_collision_listed (a : Applicant) (hf : a.field.frameworkListed = true) (hv : a.vss = true) :
    ¬ Collide frameworkDirector ksDirector a :=
  fun ⟨⟨h, _⟩, _⟩ => h ⟨hf, hv⟩

/-- Control: a preschool teacher falls under the framework's exception. -/
theorem no_collision_preschoolTeacher :
    ¬ Collide frameworkDirector ksDirector { witness with preschoolTeacher := true } :=
  not_collide_of_defeated_left ⟨preschoolTeacherException, by simp [frameworkDirector], rfl⟩

end BihLaw.Findings.Bih1200
