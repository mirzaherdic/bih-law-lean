import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1145: director of a kindergarten in Hercegovačko-neretvanski kanton: viša education and the conditions for an educator or associate suffice (Zakon o predškolskom odgoju čl. 47 st. 1) vs higher (visoka) education in preschool education, pedagogy, special pedagogy or psychology, exceptionally an outstanding preschool teacher (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37 st. 2)

Formalized in MH-929, in the shape of the certified BIH-0262, BIH-0342, BIH-0345 and BIH-0560.

Zakon o predškolskom odgoju (Narodne novine Hercegovačko-neretvanske županije 5/00):
* čl. 47 st. 1: 'Za ravnatelja dječjeg vrtića može biti imenovana osoba koja pored općih uvjeta utvrđenih zakonom ispunjava i
  uvjete za odgojitelja ili stručnog suradnika i koja ima najmanje tri (3) godine rada u djelatnosti predškolskog odgoja ili
  ima najmanje pet (5) godina rada u društvenim djelatnostima i koja mora imati visoku ili višu stručnu spremu.' st. 3: the
  governing board appoints the director with the founder's consent.
* čl. 28 st. 1: 'odgovarajuću stručnu spremu i položen stručni ispit'; st. 2 item 1: 'odgojitelji s višom stručnom spremom za
  rad s djecom …'. čl. 35 st. 2–3 and čl. 37 st. 1: the professional examination follows an internship of about a year, which
  may be done as a volunteer.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 2:
'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja.' čl. 3 and čl. 51 bind the cantons.

Modelling choices.
* Situation: a candidate for director of a public kindergarten of the canton. Conduct: whether the candidate is appointed.
* 'visoka stručna sprema' does not include 'viša': framework čl. 30 lists 'visokom, višom i srednjom stručnom spremom' as
  three levels, and čl. 54 st. 1–2 sets educators 'sa višom i srednjom školskom spremom' apart from those with 'visoka'.
* **The framework's exception.** The twins write it for every preschool teacher. Here the usual candidate is one, so the
  exception is encoded by what its words need at the least: a preschool teacher who has worked as one after the internship
  ('u praksi dokazani'). 'Istaknuti' is dropped, which only widens the exception. Nobody can be proven in a practice they
  have not had, so no body's assessment is needed for the witness and there is no open term.
* A candidate with viša education who has worked as an educator and is not outstanding also falls under the framework's
  duty, but that depends on the assessment of 'istaknuti'; it is not claimed.
* 'uvjete za odgojitelja ili stručnog suradnika' is one fact of the candidate. Which education an associate needs is left to a
  Ministry regulation (čl. 28 st. 3) that is not in corpus; the main witness is an educator, whose level the law itself sets.
* The two alternatives on years of work are encoded as written, each beside the conditions for an educator or associate.
* Two legal orders and no clause of either yields (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1145

inductive Level where
  | visoka
  | visa
  | lower
  deriving Repr, DecidableEq

/-- A candidate for director of a public kindergarten of the canton. -/
structure Candidate where
  level : Level
  /-- The education is in preschool education, pedagogy, special pedagogy or psychology. -/
  frameworkField : Bool
  /-- 'općih uvjeta utvrđenih zakonom' -/
  generalConditions : Bool
  /-- Meets the conditions for an educator or an expert associate (čl. 28), the professional examination included. -/
  educatorOrAssociate : Bool
  /-- Is a preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years worked as a preschool teacher after the internship. -/
  yearsAsPreschoolTeacher : Nat
  /-- Years of work 'u djelatnosti predškolskog odgoja', the internship included. -/
  yearsPreschool : Nat
  /-- Years of work 'u društvenim djelatnostima'. -/
  yearsSocial : Nat
  deriving Repr

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article := "čl. 37 st. 2" }

/-- Framework čl. 37 st. 2 sentence 2: 'Izuzetno … istaknuti, u praksi dokazani nastavnik predškolskog odgoja i
obrazovanja.' Written for every preschool teacher with any practice after the internship. -/
def provenTeacherException : Exception Candidate :=
  { source := frameworkSource
    holds := fun a => a.preschoolTeacher = true ∧ 0 < a.yearsAsPreschoolTeacher }

/-- Framework čl. 37 st. 2 sentence 1: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti …'
Conditions encoded: a candidate without it. Compliant: no appointment. -/
def frameworkDirector : Norm Candidate Bool :=
  { source := frameworkSource
    scope := fun a => ¬ (a.level = .visoka ∧ a.frameworkField = true)
    exceptions := [provenTeacherException]
    deontic := .duty fun _ c => c = false }

/-- čl. 47 st. 1. Conditions encoded: the general conditions; those for an educator or associate; three years in preschool
education or five in social activities; visoka or viša education. Allowed: appointment. -/
def cantonDirector : Norm Candidate Bool :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o predškolskom odgoju",
        gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article := "čl. 47 st. 1" }
    scope := fun a => a.generalConditions = true ∧ a.educatorOrAssociate = true ∧
      (3 ≤ a.yearsPreschool ∨ 5 ≤ a.yearsSocial) ∧ (a.level = .visoka ∨ a.level = .visa)
    deontic := .permission fun _ c => c = true }

/-- Witness: in 2026 a person with viša education for educators, who did the internship as a volunteer in a kindergarten,
passed the professional examination and has since worked six years in the children's section of a public library, applies to
be director of a municipal kindergarten in Konjic. -/
def witness : Candidate :=
  { level := .visa, frameworkField := true, generalConditions := true, educatorOrAssociate := true,
    preschoolTeacher := true, yearsAsPreschoolTeacher := 0, yearsPreschool := 1, yearsSocial := 6 }

theorem framework_applies {a : Candidate} (hl : a.level ≠ .visoka)
    (he : ¬ (a.preschoolTeacher = true ∧ 0 < a.yearsAsPreschoolTeacher)) : frameworkDirector.applies a := by
  refine ⟨fun h => hl h.1, ?_⟩
  intro e hm
  simp only [frameworkDirector, List.mem_singleton] at hm
  subst hm
  exact he

theorem unsettled : ¬ Settled frameworkDirector cantonDirector ∧ ¬ Settled cantonDirector frameworkDirector :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The canton's law lets the board appoint the witness; the framework law requires visoka education, and the witness has
no practice as a preschool teacher that could be proven. -/
theorem conflict : GenuineConflict frameworkDirector cantonDirector :=
  ⟨witness, ⟨framework_applies (by decide) (by decide),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (by decide), Or.inr rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled⟩

/-- An associate with viša education and four years in a kindergarten, if the Ministry's regulation admits that level: no
preschool teacher at all, so outside the exception on every reading. -/
theorem conflict_associate :
    GenuineConflictAt frameworkDirector cantonDirector
      { witness with preschoolTeacher := false, yearsPreschool := 4, yearsSocial := 0 } :=
  ⟨⟨framework_applies (by decide) (by decide),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (by decide), Or.inr rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled⟩

/-- Control: visoka education in one of the four fields meets both. -/
theorem no_collision_visoka (a : Candidate) (hl : a.level = .visoka) (hf : a.frameworkField = true) :
    ¬ Collide frameworkDirector cantonDirector a :=
  fun h => h.1.1 ⟨hl, hf⟩

/-- Control: a preschool teacher with practice may fall under the framework's exception; nothing is claimed there. -/
theorem no_collision_proven (a : Candidate) (ht : a.preschoolTeacher = true) (hy : 0 < a.yearsAsPreschoolTeacher) :
    ¬ Collide frameworkDirector cantonDirector a :=
  not_collide_of_defeated_left ⟨provenTeacherException, by simp [frameworkDirector], ht, hy⟩

end BihLaw.Findings.Bih1145
