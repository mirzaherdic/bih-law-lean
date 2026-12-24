import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0739, cross-check (MH-1124)

Second formalization, written without reading `BihLaw.Findings.Bih0739` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1124 and the text in `corpus/`: OZVO = Okvirni zakon o
visokom obrazovanju u BiH (59/07, 59/09), ZVO = Закон о високом образовању of Bosansko-podrinjski kanton Goražde (3/26).

**The state's term.** OZVO čl. 10 st. 1: "Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole."
St. 2: "Termin «univerzitet»: - ograničen je na visokoškolske ustanove koje se bave i nastavnim i istraživačkim radom, koje
nude akademske stepene sva tri ciklusa, sa ciljevima …; - odnosi se na visokoškolsku ustanovu koja realizira najmanje pet
različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i
zdravstvo, biotehničke nauke, društvene nauke i humanističke nauke." Both items describe one term and are read together.
A definition that limits who may be a university forbids setting up as one an institution outside it.

**The canton's exception.** ZVO čl. 12 st. 2 repeats both items and adds: "осим универзитета у области умјетности, који се
може основати ако нуди академске степене сва три циклуса." OZVO has no such exception. The arts are not on its
list of areas; even if they counted among 'humanističke nauke', a university of the arts alone would have one area
of three (`arts_as_humanities`).
-/

namespace BihLaw.Findings.Bih0739CrossCheck

open BihLaw

/-- The area of a study programme: the six of OZVO čl. 10 st. 2, and the arts, which are not listed. -/
inductive Area where
  | natural | technical | biomedicine | biotechnical | social | humanities
  | arts
  deriving DecidableEq, Repr

/-- The six listed areas. -/
def listed : List Area := [.natural, .technical, .biomedicine, .biotechnical, .social, .humanities]

/-- An institution somebody wants to found. -/
structure Situation where
  /-- its seat is in Bosansko-podrinjski kanton Goražde -/
  inCanton : Bool
  /-- "teološki fakulteti, visoke teološke škole i akademije" (OZVO čl. 65) -/
  theological : Bool
  /-- teaching and research, with the aims both laws list -/
  teachingAndResearch : Bool
  /-- "академске степене сва три циклуса" -/
  allThreeCycles : Bool
  /-- the founding conditions of ZVO that do not depend on the form (čl. 17–24) are met -/
  foundingConditions : Bool
  /-- the area of each of its different study programmes -/
  programmes : List Area
  deriving DecidableEq, Repr

/-- "у области умјетности": every programme is in the arts. -/
def Situation.InArts (s : Situation) : Prop := s.programmes ≠ [] ∧ ∀ a ∈ s.programmes, a = .arts

/-- As what the institution is founded. -/
inductive Conduct where
  | asUniversity
  | asCollege
  | notFounded
  deriving DecidableEq, Repr

/-- The listed areas in which the institution has a programme. -/
def areas (ps : List Area) : List Area := listed.filter (fun a => ps.contains a)

/-- OZVO čl. 10 st. 2, second item: five programmes from the listed areas, in at least three of them. -/
def Broad (ps : List Area) : Prop :=
  5 ≤ (ps.filter (fun a => listed.contains a)).length ∧ 3 ≤ (areas ps).length

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- OZVO čl. 10 st. 2 (quoted above). Condition: any higher education institution in BiH but the theological ones (čl. 65
st. 1). Only one that meets both items may be a university. -/
def universityTerm : Norm Situation Conduct :=
  { source := ozvo "čl. 10 st. 2"
    scope := fun s => s.theological = false
    deontic := .duty fun s c =>
      c = .asUniversity → s.teachingAndResearch = true ∧ s.allThreeCycles = true ∧ Broad s.programmes }

/-- ZVO čl. 12 st. 2, last clause (quoted above). Conditions: in the canton, in the field of arts, all three cycles,
and the canton's other founding conditions. -/
def artsUniversity : Norm Situation Conduct :=
  { source := zvo "čl. 12 st. 2"
    scope := fun s => s.inCanton = true ∧ s.InArts ∧ s.allThreeCycles = true ∧ s.foundingConditions = true
    deontic := .permission fun _ c => c = .asUniversity }

/-- An institution of the arts alone has no programme in a listed area. -/
theorem not_broad_of_arts {s : Situation} (h : s.InArts) : ¬ Broad s.programmes := by
  intro hb
  have : s.programmes.filter (fun a => listed.contains a) = [] := by
    rw [List.filter_eq_nil_iff]
    intro a ha
    rw [h.2 a ha]
    decide
  rw [Broad, this] at hb
  exact absurd hb.1 (by decide)

/-- Wherever the canton's exception applies, outside theology, using it breaks the state's limit. -/
theorem collides (s : Situation) (h : artsUniversity.scope s) (ht : s.theological = false) :
    Collide artsUniversity universityTerm s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ht, .asUniversity, rfl,
    fun hc => not_broad_of_arts h.2.1 (hc rfl).2.2⟩

/-- An arts university in Goražde with six programmes (music, painting, sculpture, acting, film, design), teaching and
research and all three cycles. -/
def witness : Situation :=
  { inCanton := true, theological := false, teachingAndResearch := true, allThreeCycles := true
    foundingConditions := true, programmes := List.replicate 6 .arts }

/-- The witness may be founded as a university under the canton's law and may not be one under the state law, only for
want of programmes in three listed areas. Two legal orders, neither norm yields (OZVO čl. 63 st. 1): genuine. -/
theorem conflict : GenuineConflict artsUniversity universityTerm :=
  ⟨witness, collides witness ⟨rfl, ⟨by decide, by decide⟩, rfl, rfl⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: counting the arts among the humanities does not help, six programmes are then in one area. -/
theorem arts_as_humanities : ¬ Broad (List.replicate 6 .humanities) := by
  unfold Broad
  decide

/-- Control: the state's threshold can be met. -/
theorem broad_example : Broad [.natural, .technical, .social, .social, .humanities] := by
  unfold Broad
  decide

end BihLaw.Findings.Bih0739CrossCheck
