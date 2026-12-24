import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1110, cross-check (MH-1230)

Second formalization, written without reading `BihLaw.Findings.Bih1110` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1230 and the text in `corpus/`: OZSSO = Okvirni zakon o srednjem
stručnom obrazovanju i obuci u BiH (63/08), ZSOO = Zakon o srednjoškolskom odgoju i obrazovanju of
Hercegovačko-neretvanski kanton (8/00, 4/04, 5/04, 8/06; unofficial consolidation of the Ministry).

**The state's rule.** OZSSO čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog
ispita/mature." It has no exception. St. 3 leaves to the competent authorities the "Pravila i procedure ocjenjivanja i
ispitivanja", that is how pupils are examined, not whether. Čl. 2 tač. b: the institutions are the "srednja tehnička i
stručna škola, umjetnička škola, škole posebne namjene i druge vrste škola"; a gymnasium's general education is outside.
Čl. 24: the laws of the cantons "bit će usaglašeni sa odredbama ovog zakona, najkasnije u roku od 6 mjeseci".

**The canton's rule.** ZSOO čl. 82 st. 1: "Maturu polaže učenik gimnazije, a završni ispit polaže učenik stručne i
srednje umjetničke škole." St. 2: "Učenici koji su tokom cjelokupnog srednjoškolskog obrazovanja imali uspjeh odličan (5)
oslobođeni su polaganja mature, odnosno završnog ispita." One condition: excellent success in every year (čl. 78 st. 3:
an average of at least 4,50). Neither conduct nor a final paper is asked for.

**Readings.** 'Oslobođeni su' is a permission: the pupil may finish school without the exam, and may sit it. 'Završavaju
se polaganjem' is a duty: the education is not finished without sitting the exam. St. 4 of čl. 82 (the Ministry regulates
the conditions, manner and procedure of the exam) does not limit the release of st. 2.
-/

namespace BihLaw.Findings.Bih1110CrossCheck

open BihLaw

/-- The kinds of secondary school (ZSOO čl. 12; OZSSO čl. 2 tač. b). -/
inductive School where
  | gimnazija
  /-- technical, industrial, craft and other vocational schools (ZSOO čl. 14 st. 4), those for special needs included -/
  | strucna
  | umjetnicka
  deriving DecidableEq, Repr

/-- A pupil who has passed the last year of a secondary school. -/
structure Situation where
  inCanton : Bool
  school : School
  /-- the general success of each year, 1 to 5 (ZSOO čl. 78 st. 3) -/
  success : List Nat
  deriving DecidableEq, Repr

/-- How the pupil's education is concluded. -/
inductive Conduct where
  | withExam
  | withoutExam
  deriving DecidableEq, Repr

/-- OZSSO čl. 11 st. 2 with čl. 2 tač. b (quoted above); in force from the eighth day after 5 August 2008 (čl. 25).
Condition: education in a vocational, technical or art school, anywhere in BiH. -/
def stateDuty : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini"
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 11 st. 2; čl. 2 tač. b; čl. 24" }
    enacted := 20080813
    scope := fun s => s.school ≠ .gimnazija
    deontic := .duty fun _ c => c = .withExam }

/-- ZSOO čl. 82 st. 2 with st. 1 (quoted above). Conditions: a pupil of a secondary school of the canton, with excellent (5)
success in all the years. The day the act entered into force is not in the corpus (`enacted` left out); between two legal
orders no rule uses it. -/
def cantonRelease : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
        act := "Zakon o srednjoškolskom odgoju i obrazovanju"
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06"
        article := "čl. 82 st. 2; čl. 82 st. 1" }
    scope := fun s => s.inCanton = true ∧ s.success ≠ [] ∧ ∀ g ∈ s.success, g = 5
    deontic := .permission fun _ _ => True }

/-- The two collide for every excellent pupil of a vocational or art school of the canton. -/
theorem collides (s : Situation) (hv : s.school ≠ .gimnazija) (hs : cantonRelease.scope s) :
    Collide cantonRelease stateDuty s :=
  ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hv,
    .withoutExam, trivial, fun h => by cases h⟩

/-- A pupil of a four-year technical school in Mostar, excellent in every year. -/
def witness : Situation := { inCanton := true, school := .strucna, success := [5, 5, 5, 5] }

/-- The pupil may finish the technical school without the final exam (ZSOO), while the education ends only by sitting it
(OZSSO). Two legal orders, the canton bound to align its law (OZSSO čl. 24), and neither text gives way: genuine. -/
theorem conflict : GenuineConflict cantonRelease stateDuty :=
  ⟨witness, collides witness (by decide) ⟨rfl, by decide, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a gymnasium pupil's release from the matura does not meet the state norm. -/
theorem no_collide_gymnasium (s : Situation) (h : s.school = .gimnazija) : ¬ Collide cantonRelease stateDuty s :=
  fun hc => hc.2.1.1 h

/-- Control: a pupil with one year below excellent is not released, and nothing collides. -/
theorem no_collide_not_excellent (s : Situation) (h : 4 ∈ s.success) : ¬ Collide cantonRelease stateDuty s :=
  fun hc => absurd (hc.1.1.2.2 4 h) (by decide)

end BihLaw.Findings.Bih1110CrossCheck
