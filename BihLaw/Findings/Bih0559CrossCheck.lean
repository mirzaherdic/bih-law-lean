import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0559, cross-check (MH-608)

Second formalization, written without reading `BihLaw.Findings.Bih0559` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o srednjem školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21,
11/22, 7/24), čl. 66:

* st. 1: "Na kraju srednjoškolskog obrazovanja učenik polaže maturu ili završni ispit."
* st. 2: "Maturu polaže učenik gimnazije."
* st. 3: "Završni ispit polaže učenik strukovne škole i umjetničke škole."
* st. 4: "Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh i završni mu je rad
  ocijenjen ocjenom odličan (5), oslobađa se polaganja mature, odnosno završnog ispita."

Čl. 13 lists the kinds of secondary school (gimnazije, strukovne škole, umjetničke škole, vjerske škole, škole
za učenike sa specijalnim potrebama, škole za obrazovanje odraslih); čl. 15 st. 3: "Strukovne škole su srednje
tehničke škole, srednje stručne škole, umjetničke škole, stručno-zanatske škole, škole posebne namjene i druge
vrste škola …".

*Reading.* St. 4 exempts the pupil it describes from the final exam of st. 3; read with st. 1 and čl. 67 st. 2
(a certificate of the final exam is issued at the end of school) the pupil completes vocational or art school
without sitting the final exam. Encoded as a permission: completion without the final exam. Its two conditions
are joined by 'i': excellent success in every year **and** a final paper ("završni rad") graded 5.

**State law.** Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik
BiH 63/08):

* čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature."
* čl. 2 tač. b: the institution of secondary vocational education and training "je srednja škola organizirana
  kao srednja tehnička i stručna škola, umjetnička škola, škole posebne namjene i druge vrste škola koje
  ispunjavaju uslove za obavljanje djelatnosti obrazovanja …".
* čl. 24: the laws of "kantonima u Federaciji BiH … kojima se uređuje organizacije srednjeg stručnog obrazovanja
  i osposobljavanja bit će usaglašeni sa odredbama ovog zakona".

*Reading.* Čl. 11 st. 2 makes sitting the final exam/matura the way secondary vocational education ends, for
every pupil of a school of čl. 2 tač. b, with no exception in the act. Encoded as a duty: completion only by
sitting the exam. Čl. 11 st. 3 leaves "pravila i procedure ocjenjivanja i ispitivanja" to the competent
authorities; read as the rules on how pupils are assessed and examined, not a power to dispense with the exam
st. 2 requires. A canton's strukovna or umjetnička škola is a school of čl. 2 tač. b (a gimnazija is not, so
the matura half of st. 4 is outside the state act).

**Priority.** A cantonal and a state law: different legal orders; neither text yields to the other (the
cantonal law's čl. 1 st. 2 names only the Okvirni zakon o osnovnom i srednjem obrazovanju).

**Conduct.** Whether the pupil completes secondary school without sitting the final exam.
-/

namespace BihLaw.Findings.Bih0559CrossCheck

open BihLaw

/-- Kind of secondary school (cantonal law čl. 13). -/
inductive SchoolKind where
  | gimnazija
  | strukovna
  | umjetnicka
  | other
  deriving Repr, DecidableEq

/-- A pupil finishing secondary school in Županija Posavska. -/
structure Situation where
  school : SchoolKind
  /-- excellent success throughout secondary education ("tijekom cijelog srednjoškolskog obrazovanja postigao
  odličan uspjeh") -/
  excellentThroughout : Bool
  /-- final paper graded excellent (5) ("završni mu je rad ocijenjen ocjenom odličan (5)") -/
  finalPaperExcellent : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the pupil completes secondary school without sitting the final exam/matura -/
  completesWithoutExam : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o srednjem školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 7/24", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article }

/-- A school of state čl. 2 tač. b (a vocational or art school; the cantonal strukovne škole of čl. 15 st. 3
include the art schools). -/
def vetSchool (s : Situation) : Prop := s.school = .strukovna ∨ s.school = .umjetnicka

/-- Cantonal čl. 66 st. 4 with st. 3: "Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao
odličan uspjeh i završni mu je rad ocijenjen ocjenom odličan (5), oslobađa se polaganja … završnog ispita".
Conditions: a pupil of a vocational or art school (st. 3), excellent success throughout, and a final paper graded
5. Permission: complete without the final exam. -/
def cantonExempt : Norm Situation Conduct :=
  { source := zakon "čl. 66 st. 4",
    scope := fun s => vetSchool s ∧ s.excellentThroughout = true ∧ s.finalPaperExcellent = true,
    deontic := .permission fun _ c => c.completesWithoutExam = true }

/-- State čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature."
Condition: a pupil of a secondary vocational education and training institution (čl. 2 tač. b). Duty: completion
only by sitting the final exam/matura. -/
def stateExam : Norm Situation Conduct :=
  { source := okvirni "čl. 11 st. 2",
    scope := fun s => vetSchool s,
    deontic := .duty fun _ c => c.completesWithoutExam = false }

/-- An excellent pupil of a cantonal secondary technical school whose final paper is graded 5. -/
def witness : Situation :=
  { school := .strukovna, excellentThroughout := true, finalPaperExcellent := true }

theorem clash (s : Situation) : Deontic.Clash cantonExempt.deontic stateExam.deontic s :=
  ⟨⟨true⟩, rfl, Bool.noConfusion⟩

theorem unsettled : ¬ Settled cantonExempt stateExam ∧ ¬ Settled stateExam cantonExempt :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a pupil of a secondary technical school in Županija Posavska with excellent success in every
year and a final paper graded excellent (5). The cantonal law exempts the pupil from the final exam (čl. 66
st. 4); the state framework law has secondary vocational education end by sitting the final exam (čl. 11 st. 2)
and the school is a vocational institution of its čl. 2 tač. b. Different legal orders, no yielding clause:
genuine. -/
theorem conflict : GenuineConflict cantonExempt stateExam :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl (Or.inl rfl), clash witness⟩,
    unsettled⟩

/-- Control: a gymnasium pupil's exemption from the matura is outside the state VET act; no collision. -/
theorem no_collision_gimnazija :
    ¬ Collide cantonExempt stateExam { witness with school := .gimnazija } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  rcases h with h | h <;> exact absurd h (by decide)

/-- Control: a pupil whose final paper is not graded 5 is not exempt; no collision. -/
theorem no_collision_paper :
    ¬ Collide cantonExempt stateExam { witness with finalPaperExcellent := false } := by
  intro ⟨⟨⟨_, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0559CrossCheck
