import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0262: director of a preschool institution in Unsko-sanski kanton: a VI or VII degree of a teaching, economic or legal orientation suffices (Zakon o predškolskom odgoju i obrazovanju čl. 65 st. 3) vs the director must hold a higher degree in preschool education, pedagogy, special pedagogy or psychology, exceptionally an outstanding preschool teacher (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37 st. 2)

Formalized in MH-633, in the shape of the certified BIH-0342 (Brčko) and BIH-0345 (RS) and of BIH-0560 (Županija
Posavska).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 2:
'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja.' čl. 3 binds the education authorities of the cantons and the registered
institutions to apply 'principe i norme utvrđene ovim zakonom'; čl. 1 st. 2: its principles, aims and standards 'ne
mogu se smanjivati'; čl. 51: the cantons had six months to harmonise their laws.

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26), čl. 65 st. 3: 'Za direktora
predškolske ustanove može biti imenovano lice koje, pored općih uvjeta, u pogledu stručne spreme ima VI ili VII stepen
stručne spreme odnosno I, II i III ciklus bolonjskog visokoobrazovnog procesa ili ekvivalent nastavničkog, ekonomskog
ili pravnog usmjerenja odnosno ispunjava uvjete stručne spreme stručnog saradnika iz oblasti pedagogije, specijalne
pedagogije ili psihologije i ima najmanje pet godina radnog iskustva u struci.' st. 6 (exceptionally an outstanding
preschool teacher) matches the framework's exception. st. 1 and čl. 64 st. 2 tač. f: the governing board appoints the
director of a public institution; st. 7: the founder appoints the director of a private one. čl. 42 st. 1 (the general
conditions) tač. c asks for 'odgovarajuću diplomu, odnosno stepen stručne spreme utvrđen ovim Zakonom ili Pedagoškim
standardima'; for a director the diploma this law fixes is the one of čl. 65 st. 3 itself, so (unlike čl. 48 st. 4 for
educators, BIH-0264) the general condition does not narrow st. 3 ('ili': the law's diploma suffices).

Modelling choices.
* Situation: a candidate for director of a preschool institution in the canton: the orientation of his degree
  (`Field`), whether it is of the level čl. 65 st. 3 names (`higher`: VI or VII, or a Bologna cycle), whether it is
  'visoka stručna sprema' in the framework's sense (`vss`), whether he is a preschool teacher, his years of work
  experience in his profession, the general conditions.
* Conduct: whether he is appointed director (`Bool`).
* 'u struci' is read as experience in the profession of the degree; the witness has worked his years as the secretary
  of a kindergarten, so they count on the narrower reading (experience in preschool institutions) too.
* The framework exception is written for every preschool teacher ('istaknuti, u praksi dokazani' dropped), which only
  narrows the framework norm.
* No open term: the general conditions, the field and the years are facts.
* Binding force: framework čl. 3, čl. 51, čl. 1 st. 2; the cantonal act refers to the framework itself (čl. 48 st. 1).
  Whether the State could bind the cantons in preschool education is a constitutional question this module does not
  decide; no clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0262

/-- Orientations of a degree the two articles name. -/
inductive Field where
  | preschool
  | teaching
  | economics
  | law
  | pedagogy
  | specialPedagogy
  | psychology
  | other
  deriving Repr, DecidableEq

/-- A candidate for director of a preschool institution in Unsko-sanski kanton. -/
structure Applicant where
  field : Field
  /-- 'VI ili VII stepen stručne spreme odnosno I, II i III ciklus bolonjskog … ili ekvivalent'. -/
  higher : Bool
  /-- 'visoka stručna sprema' (framework čl. 37 st. 2). -/
  vss : Bool
  /-- He is a preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years of work experience in his profession ('radnog iskustva u struci'). -/
  experienceYears : Nat
  /-- The general conditions ('pored općih uvjeta', čl. 42 st. 1). -/
  generalConditions : Bool
  deriving Repr

/-- The framework's four fields. -/
def Field.frameworkListed : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology => true
  | _ => false

/-- The orientations of čl. 65 st. 3: 'nastavničkog, ekonomskog ili pravnog usmjerenja odnosno … stručnog saradnika iz
oblasti pedagogije, specijalne pedagogije ili psihologije' (a preschool teacher's degree is of a teaching orientation). -/
def Field.cantonListed : Field → Bool
  | .other => false
  | _ => true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26",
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

/-- USK čl. 65 st. 3: 'Za direktora predškolske ustanove može biti imenovano lice koje, pored općih uvjeta, u pogledu
stručne spreme ima VI ili VII stepen stručne spreme … nastavničkog, ekonomskog ili pravnog usmjerenja odnosno ispunjava
uvjete stručne spreme stručnog saradnika iz oblasti pedagogije, specijalne pedagogije ili psihologije i ima najmanje
pet godina radnog iskustva u struci.'

Conditions encoded: the general conditions, a degree of the level and an orientation named, at least five years of
experience. Allowed: appointment. -/
def uskDirector : Norm Applicant Bool :=
  ({ source := uskSource "čl. 65 st. 3"
     applies := fun a => a.generalConditions = true ∧ a.higher = true ∧ a.field.cantonListed = true ∧
       5 ≤ a.experienceYears
     allows := fun _ c => c = true } : Permission Applicant Bool).toNorm

/-- Witness: in 2026 a graduate lawyer (VII degree, legal orientation), who meets the general conditions, has worked
six years as the secretary of a municipal kindergarten in Bihać and is not a preschool teacher, applies in the public
competition for director of a public kindergarten. -/
def witness : Applicant :=
  { field := .law, higher := true, vss := true, preschoolTeacher := false, experienceYears := 6,
    generalConditions := true }

theorem framework_applies : frameworkDirector.applies witness := by
  refine ⟨fun ⟨h, _⟩ => Bool.noConfusion h, ?_⟩
  intro e he
  simp only [frameworkDirector, List.mem_singleton] at he
  subst he
  simp [preschoolTeacherException, witness]

/-- Both norms govern the witness: the cantonal law allows the board to appoint a lawyer with five years'
experience; the framework requires higher education in preschool education, pedagogy, special pedagogy or psychology,
and he is no preschool teacher. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkDirector uskDirector :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same holds for a graduate pedagogue with a VI (viša) degree only: within the framework's fields, but not
'visoka stručna sprema'. -/
theorem conflict_viPedagogue :
    GenuineConflictAt frameworkDirector uskDirector { witness with field := .pedagogy, vss := false } :=
  ⟨⟨⟨fun ⟨_, h⟩ => Bool.noConfusion h, by
      intro e he
      simp only [frameworkDirector, List.mem_singleton] at he
      subst he
      simp [preschoolTeacherException, witness]⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a pedagogue with 'visoka stručna sprema' (within both lists) collides with nothing. -/
theorem no_collision_pedagogue :
    ¬ Collide frameworkDirector uskDirector { witness with field := .pedagogy } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨rfl, rfl⟩

/-- Control: a preschool teacher falls under the framework's exception. -/
theorem no_collision_preschoolTeacher :
    ¬ Collide frameworkDirector uskDirector { witness with preschoolTeacher := true } :=
  not_collide_of_defeated_left ⟨preschoolTeacherException, by simp [frameworkDirector], rfl⟩

end BihLaw.Findings.Bih0262
