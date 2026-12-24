import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0792, cross-check (MH-1137)

Second formalization, written without reading `BihLaw.Findings.Bih0792` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1137 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju/`.

**The texts.**

* Framework law čl. 10 st. 1: "Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole."; st. 2:
  "Termin «univerzitet»: - ograničen je na visokoškolske ustanove koje se bave i nastavnim i istraživačkim radom, koje
  nude akademske stepene sva tri ciklusa, sa ciljevima …; - odnosi se na visokoškolsku ustanovu koja realizira
  najmanje pet različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke,
  biomedicina i zdravstvo, biotehničke nauke, društvene nauke i humanističke nauke."
* Cantonal law čl. 10 (2): the same test for a 'sveučilište'; (3): "Izuzetno od stavka (1) ovog članka sveučilište u
  polju umjetnosti može se osnovati ako ima sve tri razine studija iz najmanje tri područja umjetnosti."

**Readings.**

* 'Sveučilište' and 'univerzitet' are one term in two of the official languages: (2) translates čl. 10 st. 2.
* Both dashes of st. 2 bind together. The list of six areas is closed; 'umjetnost' is not in it. Should somebody count
  the arts among the humanities, any number of art areas would be one listed area, not three: `artIsHumanities` leaves
  that classification open and the conflict is proved for either answer (`conflict_either_classification`).
* (3) says 'izuzetno od stavka (1)', where the test it departs from is in (2); read as an exception from (2), without
  which it would say nothing. It is an exception within the cantonal law and carves nothing out of the state law.
  The other elements of (2), teaching and research and the aims, are still asked of the arts university.
* Theological institutions are outside both laws (čl. 65; čl. 160). Cantonal čl. 15 st. 5 (co-founders of a public
  institution may agree which laws apply) is an exception of the cantonal norm.
-/

namespace BihLaw.Findings.Bih0792CrossCheck

open BihLaw

/-- The area a study programme belongs to: one of the six listed ones, or an area of art (numbered). -/
inductive Area where
  | prirodne
  | tehnicke
  | biomedicinaIZdravstvo
  | biotehnicke
  | drustvene
  | humanisticke
  | umjetnost (n : Nat)
  deriving DecidableEq, Repr

/-- The listed scientific areas. -/
def listed : List Area :=
  [.prirodne, .tehnicke, .biomedicinaIZdravstvo, .biotehnicke, .drustvene, .humanisticke]

/-- An institution about to be founded. -/
structure Institution where
  theological : Bool
  /-- "bave i nastavnim i istraživačkim radom", with the aims of čl. 10 st. 2 -/
  teachesAndResearchesWithAims : Bool
  /-- the areas of its different study programmes, one entry per programme -/
  programmes : List Area
  /-- areas in which it offers all three cycles -/
  threeCycleAreas : List Area
  /-- whether art counts as part of the humanities -/
  artIsHumanities : Bool
  underCantonalLaw : Bool
  /-- a public institution whose co-founders agreed on another law (cantonal čl. 15 st. 5) -/
  foundersChoseOtherLaw : Bool
  deriving DecidableEq, Repr

/-- The scientific area a programme counts for. -/
def Institution.classify (i : Institution) : Area → Area
  | .umjetnost n => if i.artIsHumanities then .humanisticke else .umjetnost n
  | a => a

/-- The programmes that count: those of a listed scientific area. -/
def Institution.counted (i : Institution) : List Area :=
  (i.programmes.map i.classify).filter (listed.contains ·)

/-- How many of the listed areas the programmes come from. -/
def Institution.areasCovered (i : Institution) : Nat :=
  (listed.filter (i.counted.contains ·)).length

/-- The areas of art in which all three levels of study are offered, each area once. -/
def Institution.artAreas (i : Institution) : List Area :=
  (i.threeCycleAreas.filter fun a => match a with | .umjetnost _ => true | _ => false).eraseDups

/-- Framework law čl. 10 st. 2, both dashes. -/
def MeetsTerm (i : Institution) : Prop :=
  i.teachesAndResearchesWithAims = true ∧ i.threeCycleAreas ≠ [] ∧ 5 ≤ i.counted.length ∧ 3 ≤ i.areasCovered

inductive FoundedAs where
  | univerzitet
  | other
  deriving DecidableEq, Repr

/-- Cantonal law čl. 15 st. 5. -/
def otherLawAgreed : Exception Institution where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 15 st. 5" }
  holds := fun i => i.foundersChoseOtherLaw = true

/-- Framework law čl. 10 st. 2: the term 'univerzitet' is limited to, and refers to, institutions meeting the test. -/
def term : Norm Institution FoundedAs where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 10 st. 2" }
  enacted := 20070815
  scope := fun i => i.theological = false
  deontic := .duty fun i c => c = .univerzitet → MeetsTerm i

/-- Cantonal law čl. 10 (3): a university in the field of art may be founded with all three levels of study in at
least three areas of art. -/
def artsUniversity : Norm Institution FoundedAs where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 10 st. 3" }
  enacted := 20090714
  scope := fun i => i.theological = false ∧ i.underCantonalLaw = true ∧ i.teachesAndResearchesWithAims = true ∧
    3 ≤ i.artAreas.length
  exceptions := [otherLawAgreed]
  deontic := .permission fun _ c => c = .univerzitet

/-- Nine programmes, three cycles in each of music, fine art and drama; `b`: whether art counts as humanities. -/
def witness (b : Bool) : Institution :=
  { theological := false, teachesAndResearchesWithAims := true
    programmes := [.umjetnost 0, .umjetnost 0, .umjetnost 0, .umjetnost 1, .umjetnost 1, .umjetnost 1,
      .umjetnost 2, .umjetnost 2, .umjetnost 2]
    threeCycleAreas := [.umjetnost 0, .umjetnost 1, .umjetnost 2]
    artIsHumanities := b, underCantonalLaw := true, foundersChoseOtherLaw := false }

/-- The collision at the witness, whichever way art is classified. -/
theorem conflict_either_classification (b : Bool) : GenuineConflictAt artsUniversity term (witness b) := by
  refine ⟨⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [artsUniversity, term]) (fun h => h) (fun h => h)⟩
  · refine ⟨⟨rfl, rfl, rfl, ?_⟩, by simp [artsUniversity, otherLawAgreed, witness]⟩
    cases b <;> decide
  · exact Norm.applies_of_no_exceptions rfl rfl
  · refine ⟨.univerzitet, rfl, fun h => ?_⟩
    have h3 := (h rfl).2.2.2
    revert h3
    cases b <;> decide

/-- An institution with first, second and third cycle programmes in music, fine art and drama, and no other, is founded
in the canton as a university. Cantonal čl. 10 (3) allows it; under čl. 10 st. 2 of the framework law it has
programmes from none (or, with art as humanities, one) of the listed areas, not three, and is no 'univerzitet'. Two
legal orders, no clause giving way: nothing reconciles them. -/
theorem conflict : GenuineConflict artsUniversity term :=
  ⟨witness false, conflict_either_classification false⟩

/-- Control: an arts university that also meets the framework law's test is no collision. -/
theorem no_collision_if_term_met (i : Institution) (h : MeetsTerm i) : ¬ Collide artsUniversity term i := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih0792CrossCheck
