import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1030: director of a preschool institution in Bosansko-podrinjski kanton Goražde: a degree of a humanities or social sciences faculty suffices (Zakon o predškolskom odgoju i obrazovanju čl. 57 st. 2, as replaced by 7/14) vs higher education in preschool education, pedagogy, special pedagogy or psychology, or exceptionally a distinguished preschool teacher (state Okvirni zakon čl. 37 st. 2)

Formalized in MH-914, the shape of the certified BIH-0262, BIH-0345 and BIH-0560; the open term as in BIH-0342.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 2:
'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja.' čl. 3 binds the cantons' education authorities and the registered
institutions ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'); čl. 51: cantonal laws to
be aligned within six months.

Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 15/09, 7/14; 7/14 applied by hand in MH-759), čl. 57 (replaced whole by 7/14 čl. 5) st. 2: 'Za
direktora predškolske ustanove može biti imenovana osoba koja osim općih uvjeta, ima najmanje VII stupanj stručne spreme,
odnosno II ili III ciklus bolonjskog visokoobrazovnog procesa i ispunjava uvjete iz oblasti predškolskog odgoja i
obrazovanja, fakultet humanističkog smijera ili fakultet društvenog smjera.' st. 3: 'Osoba koja se imenuje za direktora
predškolske ustanove mora imati najmanje 5 godina radnog iskustva nakon sticanja odgovarajuće stručne spreme, a naročito
se ističe svojim radom u organizaciji odgojno-obrazovne djelatnosti, pedagoškoj teoriji i praksi i ima položen stručni
ispit za obavljanje odgojno-obrazovnog rada.' čl. 58 st. 3–4: the governing board appoints the director with the founder's
prior consent. čl. 47 st. 2 (7/14): expert associates ('pedagozi, psiholozi, specijalni pedagozi, socijalni radnici,
defektolozi, liječnici') have a VII degree 'odgovarajućeg smjera'; čl. 49 st. 1: they too pass the professional
examination.

Modelling choices.
* Situation: a candidate for director of a public preschool institution of the canton. Conduct: whether he is appointed.
* **The sentence of st. 2 is ungrammatical, and its reading is explicit** (`Reading`). `.alternatives`: the three items
  joined by commas and 'ili' are alternatives. `.cumulative`: the 'uvjeti iz oblasti predškolskog odgoja i obrazovanja'
  (qualified for professional work in a preschool institution, čl. 47) are asked beside a humanities or social sciences
  faculty. The witness, a social worker employed as an expert associate, collides on both (`conflict`,
  `conflict_cumulative`). Only if those words meant a degree **in** preschool education, asked of every candidate
  (`.preschoolDegree`), would there be no collision (`no_collision_preschoolDegree`); the two faculties the sentence names
  would then say nothing, so that reading is not taken.
* st. 3's 'naročito se ističe svojim radom …' is an `OpenTerm`, judged by the governing board; the theorem takes its
  determination as a hypothesis. The five years and the examination are facts.
* The framework exception is written for **every** preschool teacher ('istaknuti, u praksi dokazani' dropped), which only
  narrows the framework norm.
* 'visoka stručna sprema' and 'VII stupanj, odnosno II ili III ciklus' are one flag (`vss`): the witness holds VII.
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether the
  State could bind the cantons in preschool education is a constitutional question this module does not decide. No clause
  of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1030

/-- Fields of higher education. -/
inductive Field where
  | preschool
  | pedagogy
  | specialPedagogy
  | psychology
  | socialWork
  /-- Another field of a humanities faculty ('fakultet humanističkog smijera'). -/
  | otherHumanities
  /-- Another field of a social sciences faculty ('fakultet društvenog smjera'). -/
  | otherSocial
  /-- A field of neither orientation. -/
  | other
  deriving Repr, DecidableEq

/-- A candidate for director of a public preschool institution in Bosansko-podrinjski kanton Goražde. -/
structure Applicant where
  field : Field
  /-- VII degree, or a second or third Bologna cycle ('visoka stručna sprema'). -/
  vss : Bool
  /-- He is qualified for professional work in a preschool institution, as an educator or an expert associate
  (čl. 47 st. 1–2). -/
  preschoolConditions : Bool
  /-- He is a preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years of work experience after the degree (čl. 57 st. 3). -/
  experienceYears : Nat
  /-- He has passed the professional examination for educational work (čl. 57 st. 3). -/
  professionalExam : Bool
  /-- The general conditions ('osim općih uvjeta'). -/
  generalConditions : Bool
  deriving Repr

/-- The framework's four fields. -/
def Field.frameworkListed : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology => true
  | _ => false

/-- A faculty of a humanities or social sciences orientation. -/
def Field.humanitiesOrSocial : Field → Bool
  | .other => false
  | _ => true

/-- The readings of BPK čl. 57 st. 2 (see the module's head). -/
inductive Reading where
  | alternatives
  | cumulative
  | preschoolDegree
  deriving Repr, DecidableEq

/-- What čl. 57 st. 2 asks of the candidate's field, on each reading. -/
def fieldCondition : Reading → Applicant → Prop
  | .alternatives, a => a.preschoolConditions = true ∨ a.field.humanitiesOrSocial = true
  | .cumulative, a => a.preschoolConditions = true ∧ a.field.humanitiesOrSocial = true
  | .preschoolDegree, a => a.field = .preschool

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14",
    article := article }

/-- BPK čl. 57 st. 3: 'naročito se ističe svojim radom u organizaciji odgojno-obrazovne djelatnosti, pedagoškoj teoriji
i praksi'. -/
def outstandingWork : OpenTerm Applicant :=
  { term := "naročito se ističe svojim radom u organizaciji odgojno-obrazovne djelatnosti, pedagoškoj teoriji i praksi"
    source := bpkSource "čl. 57 st. 3"
    decidedBy := "the governing board that appoints the director, with the founder's consent (čl. 58 st. 3–4)"
    why := "the law gives no criteria for outstanding work" }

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

/-- BPK čl. 57 st. 2 with st. 3: 'Za direktora predškolske ustanove može biti imenovana osoba koja osim općih uvjeta, ima
najmanje VII stupanj stručne spreme, odnosno II ili III ciklus bolonjskog visokoobrazovnog procesa i ispunjava uvjete iz
oblasti predškolskog odgoja i obrazovanja, fakultet humanističkog smijera ili fakultet društvenog smjera.'

Conditions encoded: the general conditions, the degree, the field on the reading `r`; from st. 3 five years of
experience after the degree, the professional examination and the open term. Allowed: appointment. -/
def bpkDirector (r : Reading) : Norm Applicant Bool :=
  ({ source := bpkSource "čl. 57 st. 2"
     applies := fun a => a.generalConditions = true ∧ a.vss = true ∧ fieldCondition r a ∧
       5 ≤ a.experienceYears ∧ a.professionalExam = true ∧ outstandingWork.Holds a
     allows := fun _ c => c = true } : Permission Applicant Bool).toNorm

/-- Witness: in 2026 a graduate social worker (VII, a social sciences faculty), for seven years an expert associate of
the public kindergarten in Goražde (čl. 47 st. 2), with the professional examination passed, never a preschool teacher,
applies in the competition for its director. -/
def witness : Applicant :=
  { field := .socialWork, vss := true, preschoolConditions := true, preschoolTeacher := false, experienceYears := 7,
    professionalExam := true, generalConditions := true }

theorem framework_applies : frameworkDirector.applies witness := by
  refine ⟨fun ⟨h, _⟩ => Bool.noConfusion h, ?_⟩
  intro e he
  simp only [frameworkDirector, List.mem_singleton] at he
  subst he
  simp [preschoolTeacherException, witness]

/-- If the governing board finds the candidate's work outstanding, both norms govern: the cantonal law allows the
appointment of a graduate of a social sciences faculty; the framework requires higher education in one of four fields,
social work is none of them, and he is no preschool teacher. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : Determined [outstandingWork] witness) :
    GenuineConflict frameworkDirector (bpkDirector .alternatives) :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, Or.inl rfl, by decide, rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same witness on the cumulative reading: he is qualified for professional work in a preschool institution **and**
holds a degree of a social sciences faculty. -/
theorem conflict_cumulative (h : Determined [outstandingWork] witness) :
    GenuineConflict frameworkDirector (bpkDirector .cumulative) :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, ⟨rfl, rfl⟩, by decide, rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If st. 2 asked every candidate for a degree in preschool education, no candidate it admits would fall under the
framework's prohibition. -/
theorem no_collision_preschoolDegree (a : Applicant) :
    ¬ Collide frameworkDirector (bpkDirector .preschoolDegree) a := by
  intro ⟨⟨h, _⟩, ⟨⟨_, hv, hf, _⟩, _⟩, _⟩
  have hf' : a.field = .preschool := hf
  exact h ⟨by rw [hf']; rfl, hv⟩

/-- Control: a pedagogue (within the framework's list) collides with nothing. -/
theorem no_collision_pedagogue (r : Reading) :
    ¬ Collide frameworkDirector (bpkDirector r) { witness with field := .pedagogy } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨rfl, rfl⟩

/-- Control: a preschool teacher falls under the framework's exception. -/
theorem no_collision_preschoolTeacher (r : Reading) :
    ¬ Collide frameworkDirector (bpkDirector r) { witness with preschoolTeacher := true } :=
  not_collide_of_defeated_left ⟨preschoolTeacherException, by simp [frameworkDirector], rfl⟩

end BihLaw.Findings.Bih1030
