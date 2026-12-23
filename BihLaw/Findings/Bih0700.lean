import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0700: excellent pupils of technical, vocational and art schools exempt from the matura or final exam (ZDK Zakon o srednjoj školi čl. 63 st. 2, čl. 67 st. 2, čl. 57 st. 2) vs secondary vocational education and training ends by taking the final exam/matura (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 11 st. 2)

Formalized in MH-747.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 11 st. 2:
'Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature.' st. 3: 'Pravila i procedure
ocjenjivanja i ispitivanja određuju nadležne obrazovne vlasti u skladu sa standardima …'. čl. 2 tač. b: the institutions
are secondary schools organised 'kao srednja tehnička i stručna škola, umjetnička škola, škole posebne namjene i druge
vrste škola'. čl. 24: the cantons' laws 'bit će usaglašeni sa odredbama ovog zakona, najkasnije u roku od 6 mjeseci'.

Zakon o srednjoj školi (Službene novine Zeničko-dobojskog kantona 9/17): čl. 63 st. 1, čl. 67 st. 1, čl. 57 st. 1: at the
end of a technical and related school and of an art school the matura is taken, at the end of a vocational school the
final exam. čl. 63 st. 2: 'Od polaganja mature se oslobađaju učenici koji su sve razrede u tehničkoj i srodnoj školi
završili s odličnim uspjehom i imaju primjerno vladanje.' čl. 67 st. 2 (final exam, vocational school) and čl. 57 st. 2
(matura, art school) say the same. čl. 100 st. 2: 'Učeniku koji je oslobođen polaganja mature, odnosno završnog ispita
izdaje se diploma sa napomenom da je oslobođen.' čl. 5 st. 2 copies the framework's list of schools.

Modelling choices.
* Situation: a pupil completing a secondary school of the canton: the kind of school, excellent success in every grade,
  exemplary behaviour.
* Conduct: how the pupil completes (`Completion`): by taking the exam, or exempted from it.
* The framework norm is a duty in every school of čl. 2 tač. b; gymnasium pupils are outside it. 'Završavaju se
  polaganjem' is read as a requirement (as in the certified BIH-0559). čl. 11 st. 3 leaves to the authorities the rules
  and procedures of examining; an exemption removes the exam st. 2 requires, so st. 3 is not encoded as an exception.
* The three cantonal paragraphs are one family of permissions (`exemption`), by kind of school; `conflict` takes the
  technical school, `conflict_vocational` and `conflict_art` the other two. The religious school (čl. 76 st. 2) is left
  out: whether it is a school of čl. 2 tač. b is unclear.
* Binding force: 63/08 čl. 24. Whether the State could bind the cantons in secondary education is a constitutional
  question this module does not decide. No clause of either act yields to the other.
-/

namespace BihLaw.Findings.Bih0700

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

/-- A pupil completing a secondary school of Zeničko-dobojski kanton. -/
structure Pupil where
  school : School
  /-- Every grade was finished with excellent success ('sve razrede … završili s odličnim uspjehom'). -/
  allGradesExcellent : Bool
  /-- 'imaju primjerno vladanje' -/
  exemplaryBehaviour : Bool
  deriving Repr

/-- How the pupil completes secondary education. -/
inductive Completion where
  /-- The pupil takes the matura or final exam. -/
  | byExam
  /-- The pupil is exempted and gets the diploma with a note of it (ZDK čl. 100 st. 2). -/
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

/-- The paragraph that exempts the pupils of each kind of school. -/
def exemptionArticle : School → String
  | .technical => "čl. 63 st. 2"
  | .vocational => "čl. 67 st. 2"
  | .art => "čl. 57 st. 2"
  | .gymnasium => "čl. 54 st. 2"

/-- ZDK čl. 63 st. 2, čl. 67 st. 2, čl. 57 st. 2 (and čl. 54 st. 2 for the gymnasium): 'Od polaganja mature [završnog
ispita] se oslobađaju učenici koji su sve razrede u … školi završili s odličnim uspjehom i imaju primjerno vladanje.'

Conditions encoded: a pupil of that kind of school; every grade excellent; exemplary behaviour. Allowed: completion
without the exam. -/
def exemption (k : School) : Norm Pupil Completion :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Zeničko-dobojskog kantona 9/17",
        article := exemptionArticle k }
    scope := fun p => p.school = k ∧ p.allGradesExcellent = true ∧ p.exemplaryBehaviour = true
    deontic := .permission fun _ c => c = .exempted }

/-- Witness: a pupil of a school of kind `k` with excellent success in every grade and exemplary behaviour. -/
def witness (k : School) : Pupil := { school := k, allGradesExcellent := true, exemplaryBehaviour := true }

theorem conflict_of_vet {k : School} (hk : k.isVet = true) : GenuineConflict framework (exemption k) :=
  ⟨witness k, ⟨Norm.applies_of_no_exceptions rfl hk, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      ⟨.exempted, rfl, fun h => Completion.noConfusion h⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A pupil of a four-year technical school in Zenica, excellent in all four grades and of exemplary behaviour, may
complete without the matura (ZDK čl. 63 st. 2); the framework has vocational education end by taking it. The permission
allows what the duty forbids. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict framework (exemption .technical) := conflict_of_vet rfl

/-- The same for the final exam of a vocational school (ZDK čl. 67 st. 2). -/
theorem conflict_vocational : GenuineConflict framework (exemption .vocational) := conflict_of_vet rfl

/-- The same for the matura of an art school (ZDK čl. 57 st. 2). -/
theorem conflict_art : GenuineConflict framework (exemption .art) := conflict_of_vet rfl

/-- Control: the framework law does not reach gymnasium pupils. -/
theorem no_collision_gymnasium (p : Pupil) : ¬ Collide framework (exemption .gymnasium) p := by
  intro ⟨⟨h, _⟩, ⟨⟨hk, _⟩, _⟩, _⟩
  simp only [framework, hk] at h
  exact Bool.noConfusion h

/-- Control: a pupil with one grade below excellent is not exempted. -/
theorem no_collision_not_excellent (k : School) :
    ¬ Collide framework (exemption k) { witness k with allGradesExcellent := false } := by
  intro ⟨_, ⟨⟨_, h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0700
