import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0560, cross-check (MH-608)

Second formalization, written without reading `BihLaw.Findings.Bih0560` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
88/07):

* čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja,
  pedagogije, specijalne pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti
  imenovan istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja."
* čl. 37 st. 1 leaves to the cantons only the procedure of appointment ("po postupku koji se određuje zakonima
  … kantona"), not the qualifications.
* čl. 3: the competent education authorities of the cantons "obavezni su primjenjivati i poštivati principe i
  norme utvrđene ovim zakonom"; čl. 51: the cantons were to bring their laws into line within six months.

*Reading.* St. 2 sentence 1 is a duty on whoever appoints a director: only a person with higher education in one
of four fields. Sentence 2 ('Izuzetno') is an exception: a distinguished preschool teacher proven in practice.
The exception is encoded wider than written: every preschool teacher ("nastavnik predškolskog odgoja") falls
under it, without the evaluative 'istaknuti, u praksi dokazani'. A wider exception can only remove collisions, so
this costs nothing for a witness who is not a preschool teacher, and keeps an open term out of the module.

**Cantonal law.** Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije
Posavske 8/08, 10/16, 11/22, 6/26), čl. 67 (as replaced by 11/22): "Za ravnatelja predškolske ustanove može biti
imenovana osoba koja pored općih uvjeta utvrđenih Zakonom ima visoku stručnu spremu (VII/1) ili drugi ciklus
sveučilišnog studija stečen u skladu s bolonjskim procesom ili prvi ciklus na kojem se stječe najmanje 240 ECTS
bodova iz područja: predškolskog odgoja, razredna nastave, predmetne nastave, pedagogije, specijalne pedagogije ili
psihologije te najmanje 5 godina radnog staža u struci nakon stjecanja stručne spreme."

*Reading.* A permission to appoint a person meeting all of: the general conditions of the law, a degree of one of
the three kinds, in one of six fields, and at least five years of work in the profession after the degree. The
fields 'razredna nastava' and 'predmetna nastava' (teacher training for primary school) are not among the state's
four. Whether a first-cycle 240 ECTS degree is 'visoka stručna sprema' in the state's sense is left open: the
witness holds VII/1, which is.

**Priority.** A cantonal and a state law: different legal orders; neither text yields to the other.

**Conduct.** Whether the governing board appoints the candidate director.
-/

namespace BihLaw.Findings.Bih0560CrossCheck

open BihLaw

/-- Field of the candidate's degree. -/
inductive Field where
  | preschool
  | classTeaching
  | subjectTeaching
  | pedagogy
  | specialPedagogy
  | psychology
  | other
  deriving Repr, DecidableEq

/-- Kind of the candidate's degree (cantonal čl. 67). -/
inductive Degree where
  /-- "visoka stručna sprema (VII/1)" -/
  | vii1
  /-- "drugi ciklus sveučilišnog studija stečen u skladu s bolonjskim procesom" -/
  | secondCycle
  /-- "prvi ciklus na kojem se stječe najmanje 240 ECTS bodova" -/
  | firstCycle240
  /-- anything lower -/
  | lower
  deriving Repr, DecidableEq

/-- The appointment of the director of a preschool institution in Županija Posavska. -/
structure Situation where
  /-- the candidate meets the general conditions of the law ("općih uvjeta utvrđenih Zakonom") -/
  generalConditions : Bool
  degree : Degree
  field : Field
  /-- years of work in the profession after the degree ("radnog staža u struci nakon stjecanja stručne spreme") -/
  yearsInProfession : Nat
  /-- the candidate is a preschool teacher ("nastavnik predškolskog odgoja i obrazovanja") -/
  preschoolTeacher : Bool
  deriving Repr, DecidableEq

structure Conduct where
  appoints : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- The state's "visoka stručna sprema": VII/1 or a second Bologna cycle (a 240 ECTS first cycle is not counted,
which only narrows the state's admitted candidates where the witness does not lie). -/
def higherEducation (s : Situation) : Prop := s.degree = .vii1 ∨ s.degree = .secondCycle

/-- State čl. 37 st. 2 sentence 2: "Izuzetno, za direktora … može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja." Encoded wider: any preschool teacher. -/
def preschoolTeacherException : Exception Situation :=
  { source := okvirni "čl. 37 st. 2 sentence 2", holds := fun s => s.preschoolTeacher = true }

/-- State čl. 37 st. 2 sentence 1: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti
predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije." Condition: the appointment of a director
of a preschool institution (every situation of the type). Duty: appoint only a person with higher education in one
of the four fields. Exception: sentence 2. -/
def stateQualification : Norm Situation Conduct :=
  { source := okvirni "čl. 37 st. 2",
    scope := fun _ => True,
    exceptions := [preschoolTeacherException],
    deontic := .duty fun s c => c.appoints = true →
      higherEducation s ∧
        (s.field = .preschool ∨ s.field = .pedagogy ∨ s.field = .specialPedagogy ∨ s.field = .psychology) }

/-- Cantonal čl. 67: "Za ravnatelja predškolske ustanove može biti imenovana osoba koja pored općih uvjeta …
ima visoku stručnu spremu (VII/1) ili drugi ciklus … ili prvi ciklus … najmanje 240 ECTS bodova iz područja:
predškolskog odgoja, razredna nastave, predmetne nastave, pedagogije, specijalne pedagogije ili psihologije te
najmanje 5 godina radnog staža u struci". Conditions: all of them. Permission: appoint. -/
def cantonQualification : Norm Situation Conduct :=
  { source := zakon "čl. 67",
    scope := fun s => s.generalConditions = true ∧
      (s.degree = .vii1 ∨ s.degree = .secondCycle ∨ s.degree = .firstCycle240) ∧
      (s.field = .preschool ∨ s.field = .classTeaching ∨ s.field = .subjectTeaching ∨
        s.field = .pedagogy ∨ s.field = .specialPedagogy ∨ s.field = .psychology) ∧
      5 ≤ s.yearsInProfession,
    deontic := .permission fun _ c => c.appoints = true }

/-- A mathematics teacher with a VII/1 degree in subject teaching and eight years of teaching, not a preschool
teacher. -/
def witness : Situation :=
  { generalConditions := true, degree := .vii1, field := .subjectTeaching, yearsInProfession := 8,
    preschoolTeacher := false }

theorem state_applies : stateQualification.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [stateQualification, List.mem_singleton] at he
  subst he
  simp [preschoolTeacherException, witness]

theorem clash : Deontic.Clash cantonQualification.deontic stateQualification.deontic witness := by
  refine ⟨⟨true⟩, rfl, ?_⟩
  intro h
  rcases (h rfl).2 with h | h | h | h <;> exact absurd h (by decide)

theorem unsettled :
    ¬ Settled cantonQualification stateQualification ∧ ¬ Settled stateQualification cantonQualification :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the governing board of a preschool institution in Županija Posavska considers a teacher of
mathematics with a VII/1 degree in subject teaching, eight years of teaching and the general conditions, who has
never been a preschool teacher. Cantonal čl. 67 allows appointing the teacher director ('predmetna nastava' is one
of its fields); state čl. 37 st. 2 requires higher education in preschool education, pedagogy, special pedagogy or
psychology, and its exception for a preschool teacher does not reach the witness. Different legal orders, no
yielding clause: genuine. -/
theorem conflict : GenuineConflict cantonQualification stateQualification :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, Or.inr (Or.inr (Or.inl rfl)), by decide⟩,
      state_applies, clash⟩,
    unsettled⟩

/-- Control: a candidate in pedagogy meets both; no collision. -/
theorem no_collision_pedagogy :
    ¬ Collide cantonQualification stateQualification { witness with field := .pedagogy } := by
  intro ⟨_, _, c, hc, hd⟩
  exact hd fun _ => ⟨Or.inl rfl, Or.inr (Or.inl rfl)⟩

/-- Control: a preschool teacher falls under the state's exception; no collision. -/
theorem no_collision_preschool_teacher :
    ¬ Collide cantonQualification stateQualification { witness with preschoolTeacher := true } :=
  fun h => h.2.1.2 preschoolTeacherException (by simp [stateQualification]) rfl

end BihLaw.Findings.Bih0560CrossCheck
