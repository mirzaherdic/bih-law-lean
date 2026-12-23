import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0671: Director of a preschool institution: a degree in preschool education, pedagogy, special pedagogy or psychology, or exceptionally an outstanding preschool teacher (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37 st. 2) vs Tuzlanski kanton also admits a degree in the social sciences (Zakon o predškolskom odgoju i obrazovanju čl. 67 st. 1)

Formalized in MH-733.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 2:
'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja.' čl. 3 binds the education authorities of the cantons and the registered
institutions to apply 'principe i norme utvrđene ovim zakonom'; čl. 51: the cantons 'obavezni su donijeti svoje zakone i
uskladiti ih s ovim zakonom'; čl. 53 st. 2: the act covers private institutions.

Закон о предшколском одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25,
18/25), čl. 67 st. 1: 'За директора предшколске установе може бити именовано лице које, поред општих услова предвиђених
законом, има високу стручну спрему (ВСС) или завршен први циклус високог образовања по болоњском систему студирања у
најмање četverogodišnjem trajanju koji se vrednuje sa 240 ECTS bodova из области предшколског одгоја, педагогије,
специјалне педагогије, психологије или друштвених наука и најмање пет година искуства у струци након стицања
одговарајуће стручне спреме, те да се истиче организационим способностима.' čl. 68 st. 1: at most two consecutive terms
in one public institution; st. 2: grounds on which a person 'ne može biti imenovana'.

Modelling choices.
* Situation: a candidate for director of a preschool institution in Tuzlanski kanton: the field of the degree, whether it
  is at the level čl. 67 names, whether the candidate is a preschool teacher, years of experience after the degree, the
  general conditions, the bars of čl. 68.
* Conduct: whether the candidate is appointed director (`Bool`).
* Whether a first Bologna cycle of 240 ECTS is 'visoka stručna sprema' does not matter for the witness, who holds VSS;
  one flag (`vss`) stands for the level in both acts.
* 'друштвених наука' is listed next to pedagogy and psychology, so it adds other fields; the witness is a sociologist,
  whose field is on no reading 'predškolski odgoj', 'pedagogija', 'specijalna pedagogija' or 'psihologija'.
* The framework exception is written for **every** preschool teacher ('istaknuti, u praksi dokazani' dropped), which only
  narrows the framework norm.
* 'да се истиче организационим способностима' is an open term of the cantonal norm (`organisational`): the theorem takes
  it as determined in the witness.
* Binding force: framework čl. 3 and čl. 51. Whether the State could bind the cantons in preschool education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0671

/-- Fields of higher education the two articles name. -/
inductive Field where
  | preschool
  | pedagogy
  | specialPedagogy
  | psychology
  /-- Another social science ('друштвених наука'): sociology, law, economics. -/
  | socialSciences
  | other
  deriving Repr, DecidableEq

/-- A candidate for director of a preschool institution in Tuzlanski kanton. -/
structure Applicant where
  field : Field
  /-- Higher education at the level čl. 67 st. 1 names ('visoka stručna sprema'). -/
  vss : Bool
  /-- A preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years of experience in the profession after the degree. -/
  experienceYears : Nat
  /-- The general conditions ('општих услова предвиђених законом'). -/
  generalConditions : Bool
  /-- A bar of TK čl. 68: a ground of st. 2, or two consecutive terms already served there (st. 1). -/
  barred : Bool
  deriving Repr

/-- The framework's four fields. -/
def Field.frameworkListed : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology => true
  | _ => false

/-- The five fields of TK čl. 67 st. 1. -/
def Field.cantonListed : Field → Bool
  | .other => false
  | _ => true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о предшколском одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25",
    article := article }

/-- TK čl. 67 st. 1, last condition. -/
def organisational : OpenTerm Applicant :=
  { term := "да се истиче организационим способностима"
    source := tkSource "čl. 67 st. 1"
    decidedBy := "the governing board choosing the director (čl. 66 st. 6), the founder for a private institution (st. 7)"
    why := "the law gives no measure of outstanding organisational ability" }

/-- Framework čl. 37 st. 2 sentence 2: 'Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u
praksi dokazani nastavnik predškolskog odgoja i obrazovanja.' Written for every preschool teacher. -/
def preschoolTeacherException : Exception Applicant :=
  { source := frameworkSource "čl. 37 st. 2"
    holds := fun a => a.preschoolTeacher = true }

/-- Framework čl. 37 st. 2 sentence 1: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti
predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije.'

Conditions encoded: a candidate without 'visoka stručna sprema' in one of the four fields. Exception: a preschool
teacher. Compliant: no appointment. -/
def frameworkDirector : Norm Applicant Bool :=
  { source := frameworkSource "čl. 37 st. 2"
    scope := fun a => ¬ (a.field.frameworkListed = true ∧ a.vss = true)
    exceptions := [preschoolTeacherException]
    deontic := .duty fun _ c => c = false }

/-- TK čl. 68: 'исто лице може бити поново именовано, а највише два пута узастопно у истој предшколској установи' (st. 1);
'Za ravnatelja predškolske ustanove ne može biti imenovana osoba: …' (st. 2). -/
def bars : Exception Applicant :=
  { source := tkSource "čl. 68"
    holds := fun a => a.barred = true }

/-- TK čl. 67 st. 1: 'За директора предшколске установе може бити именовано лице које, поред општих услова предвиђених
законом, има високу стручну спрему (ВСС) … из области предшколског одгоја, педагогије, специјалне педагогије,
психологије или друштвених наука и најмање пет година искуства у струци …, те да се истиче организационим
способностима.'

Conditions encoded: the general conditions, higher education in a listed field, five years of experience after it, the
open term. Exception: the bars of čl. 68. Allowed: appointment. -/
def tkDirector : Norm Applicant Bool :=
  { source := tkSource "čl. 67 st. 1"
    scope := fun a => a.generalConditions = true ∧ a.field.cantonListed = true ∧ a.vss = true ∧
      5 ≤ a.experienceYears ∧ organisational.Holds a
    exceptions := [bars]
    deontic := .permission fun _ c => c = true }

/-- Witness: a graduate sociologist (VSS) with seven years of experience in the profession after the degree, not a
preschool teacher, who meets the general conditions and is under no bar, applies to be director of a public kindergarten
in Tuzla. -/
def witness : Applicant :=
  { field := .socialSciences, vss := true, preschoolTeacher := false, experienceYears := 7,
    generalConditions := true, barred := false }

theorem framework_applies : frameworkDirector.applies witness := by
  refine ⟨fun ⟨h, _⟩ => Bool.noConfusion h, ?_⟩
  intro e he
  simp only [frameworkDirector, List.mem_singleton] at he
  subst he
  simp [preschoolTeacherException, witness]

/-- If the governing board finds that the witness has outstanding organisational abilities, both norms govern: TK allows
the appointment of a sociologist; the framework requires a degree in preschool education, pedagogy, special pedagogy or
psychology, and the witness is no preschool teacher. Different legal orders, no deferring clause: genuine. -/
theorem conflict (h : Determined [organisational] witness) : GenuineConflict frameworkDirector tkDirector :=
  ⟨witness, ⟨framework_applies,
    ⟨⟨rfl, rfl, rfl, by decide, h organisational (List.mem_singleton.mpr rfl)⟩, by
      intro e he
      simp only [tkDirector, List.mem_singleton] at he
      subst he
      simp [bars, witness]⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a pedagogue (within both lists) collides with nothing. -/
theorem no_collision_pedagogue :
    ¬ Collide frameworkDirector tkDirector { witness with field := .pedagogy } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨rfl, rfl⟩

/-- Control: a preschool teacher falls under the framework's exception. -/
theorem no_collision_preschoolTeacher :
    ¬ Collide frameworkDirector tkDirector { witness with preschoolTeacher := true } :=
  not_collide_of_defeated_left ⟨preschoolTeacherException, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0671
