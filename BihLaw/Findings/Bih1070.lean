import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1070: pupils with excellent success in every grade of a four-year secondary school are exempt from the matura or final exam (SBK Zakon o srednjoj školi čl. 75 st. 4) vs secondary vocational education and training ends by taking the final exam/matura (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 11 st. 2)

Formalized in MH-920; the shape of the certified BIH-0559.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 11 st. 2:
'Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature.' st. 3: 'Pravila i procedure
ocjenjivanja i ispitivanja određuju nadležne obrazovne vlasti u skladu sa standardima …'. čl. 2 tač. b: the institutions
are secondary schools organised 'kao srednja tehnička i stručna škola, umjetnička škola, škole posebne namjene i druge
vrste škola'. čl. 24: the cantons' laws 'bit će usaglašeni sa odredbama ovog zakona, najkasnije u roku od 6 mjeseci'.

Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; the amending law 15/12 is not in corpus):
* čl. 75 st. 4: 'Učenici koji su postigli odličan uspjeh u svim razredima srednje četverogodišnje škole oslobođeni su
  polaganja mature ili završnog ispita.'
* čl. 42 st. 1: at the end of secondary education the matura is taken, in a vocational school the final exam. Čl. 75 st. 4 is
  the special rule against it.
* Four-year schools: the technical and related school (čl. 45 st. 1), the vocational school where its programme lasts four
  years (čl. 46 st. 1, 'od jedne do četiri godine'), the art school ('najmanje, četverogodišnjem', čl. 52 st. 1), the
  gymnasium (čl. 44 st. 2).

Modelling choices.
* Situation: a pupil completing a secondary school of the canton: its kind, the years the programme lasts, excellent success in
  every grade. Conduct: completing by the exam, or exempted from it.
* The framework norm is a duty in every school of čl. 2 tač. b; gymnasium pupils are outside it. 'Završavaju se polaganjem' is
  read as a requirement. Čl. 11 st. 3 leaves to the authorities the rules and procedures of examining; an exemption removes the
  exam st. 2 requires, so st. 3 is not encoded as an exception. Both as in BIH-0559.
* Binding force: 63/08 čl. 24. Whether the State could bind the cantons in secondary education is a constitutional question this
  module does not decide. No clause of either act yields to the other.
-/

namespace BihLaw.Findings.Bih1070

/-- The kinds of school modelled. -/
inductive School where
  /-- tehnička i srodna škola -/
  | technical
  /-- stručna škola -/
  | vocational
  /-- umjetnička škola -/
  | art
  /-- gimnazija -/
  | gymnasium
  deriving Repr, DecidableEq

/-- A school of framework čl. 2 tač. b. -/
def School.isVet : School → Bool
  | .gymnasium => false
  | _ => true

/-- A pupil completing a secondary school of Srednjobosanski kanton. -/
structure Pupil where
  school : School
  /-- How long the programme lasts, in years. -/
  years : Nat
  /-- 'odličan uspjeh u svim razredima' -/
  allGradesExcellent : Bool
  deriving Repr

/-- How the pupil completes secondary education. -/
inductive Completion where
  /-- The pupil takes the matura or final exam. -/
  | byExam
  /-- The pupil is exempted from it. -/
  | exempted
  deriving Repr, DecidableEq

/-- 63/08 čl. 11 st. 2: 'Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature.'

Conditions encoded: a pupil of a school of čl. 2 tač. b. Compliant: completion by taking the exam. -/
def framework : Norm Pupil Completion :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08",
        article := "čl. 11 st. 2" }
    scope := fun p => p.school.isVet = true
    deontic := .duty fun _ c => c = .byExam }

/-- SBK čl. 75 st. 4: 'Učenici koji su postigli odličan uspjeh u svim razredima srednje četverogodišnje škole oslobođeni su
polaganja mature ili završnog ispita.'

Conditions encoded: a four-year school of any kind, excellent success in every grade. Allowed: completion without the exam. -/
def exemption : Norm Pupil Completion :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04",
        article := "čl. 75 st. 4" }
    scope := fun p => p.years = 4 ∧ p.allGradesExcellent = true
    deontic := .permission fun _ c => c = .exempted }

/-- Every excellent pupil of a four-year school of čl. 2 tač. b is a case of the collision. -/
theorem collide_of (p : Pupil) (hv : p.school.isVet = true) (hy : p.years = 4) (he : p.allGradesExcellent = true) :
    Collide framework exemption p :=
  ⟨Norm.applies_of_no_exceptions rfl hv, Norm.applies_of_no_exceptions rfl ⟨hy, he⟩,
    ⟨.exempted, rfl, Completion.noConfusion⟩⟩

/-- A pupil of a four-year technical school in Travnik with excellent success in all four grades. -/
def witness : Pupil := { school := .technical, years := 4, allGradesExcellent := true }

/-- The witness in words: the pupil finishes the fourth grade in June 2027. Čl. 75 st. 4 lets the pupil complete without the
matura; the framework law has vocational education end by taking it. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict framework exemption :=
  ⟨witness, collide_of witness rfl rfl rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a gymnasium is outside the framework law. -/
theorem no_collision_gymnasium (p : Pupil) (h : p.school = .gymnasium) : ¬ Collide framework exemption p := by
  intro ⟨⟨hs, _⟩, _⟩
  have hs' : p.school.isVet = true := hs
  rw [h] at hs'
  exact Bool.noConfusion hs'

/-- Control: a three-year vocational school is outside čl. 75 st. 4. -/
theorem no_collision_threeYear (p : Pupil) (h : p.years = 3) : ¬ Collide framework exemption p := by
  intro ⟨_, ⟨hs, _⟩, _⟩
  have hs' : p.years = 4 := hs.1
  omega

/-- Control: a pupil without excellent success in every grade takes the exam under both. -/
theorem no_collision_notExcellent (p : Pupil) (h : p.allGradesExcellent = false) : ¬ Collide framework exemption p :=
  fun ⟨_, ⟨hs, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hs.2)

end BihLaw.Findings.Bih1070
