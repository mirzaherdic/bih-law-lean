import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0756, cross-check (MH-1129)

Second formalization, written without reading `BihLaw.Findings.Bih0756` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1129 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (59/07 with 59/09 applied by the project)
and `corpus/canton-srednjobosanski/zakon-o-visokom-obrazovanju/` (4/13, never amended as far as the corpus shows).

**The texts.**

* Framework law čl. 10 st. 1: "Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole."; st. 2:
  "Termin «univerzitet»: - ograničen je na visokoškolske ustanove koje se bave i nastavnim i istraživačkim radom, koje
  nude akademske stepene sva tri ciklusa, sa ciljevima koji uključuju …; - odnosi se na visokoškolsku ustanovu koja
  realizira najmanje pet različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke
  nauke, biomedicina i zdravstvo, biotehničke nauke, društvene nauke i humanističke nauke."
* Framework law čl. 63 st. 1: "… kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona …"; čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije."
* Cantonal law čl. 11 st. 2 repeats the framework law's test; st. 3: "Iznimno od stava (2) ovoga člana, univerzitet u
  polju umjetnosti može se osnovati ako ima sve tri nivoa studija iz najmanje triju područja umjetnosti."; čl. 158
  excludes theological institutions as čl. 65 does.

**Readings.**

* The two dashes of čl. 10 st. 2 are cumulative: both describe the one term. An institution failing either is not a
  'univerzitet'. The six areas are a closed list (no 'i druge'); art is not one of them, and the act elsewhere
  sets art beside science (čl. 4 st. 2 "naučnog istraživanja, odnosno umjetničkog stvaralaštva", čl. 29, 31). The
  cantonal law reads it so too: it needs an exception ("Iznimno") for art.
* The cantonal exception displaces the cantonal st. 2 only; it cannot carve anything out of the state law, so it is no
  `Exception` of the state norm. The permission is written narrowly: teaching, research and the aims of st. 2 are
  still asked of the arts university, though st. 3 does not say so.
* Čl. 3 st. 1 ("u skladu s Okvirnim zakonom") and čl. 162 (the framework law applies "na pitanja koja nisu uređena
  ovim zakonom") are no clauses by which čl. 11 st. 3 gives way: the first states the law's aim, the second is for
  matters the cantonal law leaves unregulated. `yields` stays unset.

**The witness.** An academy-like institution in Travnik teaches and researches, offers all three cycles in music, fine
art and drama (three areas of art, six programmes) and nothing in the six listed areas. The cantonal law lets it
be founded as a 'univerzitet'; the framework law keeps that term from it.
-/

namespace BihLaw.Findings.Bih0756CrossCheck

open BihLaw

/-- A higher education institution to be founded in the canton. -/
structure Institution where
  /-- a theological faculty, school or academy (framework law čl. 65, cantonal law čl. 158) -/
  theological : Bool
  /-- "koje se bave i nastavnim i istraživačkim radom" -/
  teachingAndResearch : Bool
  /-- the aims listed in the first dash of čl. 10 st. 2 (čl. 11 st. 2 of the cantonal law) -/
  statutoryAims : Bool
  /-- "akademske stepene sva tri ciklusa" / "sve tri nivoa studija" -/
  allThreeCycles : Bool
  /-- "univerzitet u polju umjetnosti" -/
  inFieldOfArts : Bool
  /-- areas of art in which all three levels are offered -/
  artAreas : Nat
  /-- different study programmes in the six listed scientific areas -/
  listedProgrammes : Nat
  /-- how many of the six listed scientific areas those programmes come from -/
  listedAreas : Nat
  deriving DecidableEq, Repr

/-- As what the institution is founded. -/
inductive FoundedAs where
  | univerzitet
  | notAsUniverzitet
  deriving DecidableEq, Repr

/-- Čl. 10 st. 2 of the framework law, both dashes. -/
def FrameworkUniversity (i : Institution) : Prop :=
  i.teachingAndResearch = true ∧ i.statutoryAims = true ∧ i.allThreeCycles = true ∧
    5 ≤ i.listedProgrammes ∧ 3 ≤ i.listedAreas

/-- Framework law čl. 10 st. 2 ("Termin «univerzitet» ograničen je na … odnosi se na …"), for every institution of
higher education but the theological ones (čl. 65): founded as a 'univerzitet' only if it meets the test. -/
def frameworkTerm : Norm Institution FoundedAs where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 10 st. 2" }
  scope := fun i => i.theological = false
  deontic := .duty fun i c => c = .univerzitet → FrameworkUniversity i

/-- Cantonal law čl. 11 st. 3: "univerzitet u polju umjetnosti može se osnovati ako ima sve tri nivoa studija iz
najmanje triju područja umjetnosti", with the unexcepted parts of st. 2 kept and theological ones out (čl. 158). -/
def artsUniversity : Norm Institution FoundedAs where
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Službene novine Srednjobosanskog kantona 4/13", article := "čl. 11 st. 3" }
  scope := fun i => i.theological = false ∧ i.teachingAndResearch = true ∧ i.statutoryAims = true ∧
    i.inFieldOfArts = true ∧ i.allThreeCycles = true ∧ 3 ≤ i.artAreas
  deontic := .permission fun _ c => c = .univerzitet

/-- Three areas of art at all three levels, nothing in the listed scientific areas. -/
def witness : Institution :=
  { theological := false, teachingAndResearch := true, statutoryAims := true, allThreeCycles := true
    inFieldOfArts := true, artAreas := 3, listedProgrammes := 0, listedAreas := 0 }

/-- The arts institution of the witness may be founded as a 'univerzitet' under cantonal čl. 11 st. 3, and may not
bear that term under čl. 10 st. 2 of the framework law, which binds the canton (čl. 63 st. 1). Two legal orders and
no clause giving way: no reconciling rule decides it. -/
theorem conflict : GenuineConflict artsUniversity frameworkTerm := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [artsUniversity, frameworkTerm])
    (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [artsUniversity, witness])
  · exact Norm.applies_of_no_exceptions rfl rfl
  · exact ⟨.univerzitet, rfl, fun h => by simpa [FrameworkUniversity, witness] using h rfl⟩

/-- Control: an arts university that also meets the framework law's test is no case of the conflict. -/
theorem no_collision_if_framework_test_met (i : Institution) (h : FrameworkUniversity i) :
    ¬ Collide artsUniversity frameworkTerm i := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih0756CrossCheck
