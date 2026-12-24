import BihLaw.Defeasible

/-!
# BIH-0706, cross-check (MH-1115)

Second formalization, written without reading `BihLaw.Findings.Bih0706` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju/` (12/22 with the amendments up to 19/26 applied).

**State law.** čl. 10 st. 2: "Termin «univerzitet»: - ograničen je na visokoškolske ustanove koje se bave i nastavnim i
istraživačkim radom, koje nude akademske stepene sva tri ciklusa, sa ciljevima koji uključuju …; - odnosi se na
visokoškolsku ustanovu koja realizira najmanje pet različitih studijskih programa iz najmanje tri naučne oblasti –
prirodne nauke, tehničke nauke, biomedicina i zdravstvo, biotehničke nauke, društvene nauke i humanističke nauke." It
binds every institution in BiH (čl. 10 st. 1) and the cantonal laws (čl. 63 st. 1).

**Cantonal law.** čl. 14 st. 2 repeats that definition. čl. 14 st. 3: "Izuzetno od stava (1) ovog člana univerzitet u
polju umjetnosti može se osnovati ako ima sva tri nivoa studija iz najmanje tri oblasti umjetnosti."

**The collision.** An institution with all three cycles in three areas of art and no programme in a listed scientific
area: the canton lets it be founded as a university, the state law keeps the term from it.

**Readings.**

* The conduct is founding the institution as a university or not. The state article is a prohibition: the term is
  "ograničen" to institutions meeting both indents (they are cumulative, as the cantonal st. 2 joins them with "i").
* The list of scientific areas is closed and names no art. "Izuzetno" in st. 3 (it says "od stava (1)", though the
  conditions are in st. 2) shows the cantonal law takes the arts to be outside the list too.
* The number of programmes is kept apart from the areas: the witness has nine, so only the areas matter.
* čl. 63 st. 2 leaves to the cantons only what the state law does not regulate; it regulates the term.

**Priority.** Two legal orders and no clause giving way. The cantonal "izuzetno" is an exception to the cantonal law.

**Added after the comparison.** The framework law's own exclusion of theological institutions (čl. 65 st. 1: "Odredbe
ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije."), which the first module has and the
blind version of this one had missed. The witness is not theological; nothing else changed.
-/

namespace BihLaw.Findings.Bih0706CrossCheck

open BihLaw

/-- An institution about to be founded, with the study programmes it will carry out. -/
structure Institution where
  /-- founded in the canton (čl. 1 of the cantonal law) -/
  inCanton : Bool
  /-- a theological faculty, college or academy (čl. 154 of the cantonal, čl. 65 of the state law) -/
  theological : Bool
  /-- does both teaching and research -/
  teachingAndResearch : Bool
  /-- has the aims čl. 10 st. 2 lists -/
  statutoryAims : Bool
  /-- offers degrees of all three cycles -/
  allThreeCycles : Bool
  /-- different study programmes in the six listed scientific areas -/
  scientificProgrammes : Nat
  /-- how many of the six listed scientific areas they come from -/
  scientificAreas : Nat
  /-- in the field of the arts -/
  fieldOfArts : Bool
  /-- areas of art in which it has all three levels of study -/
  artAreasAllLevels : Nat
  deriving Repr, DecidableEq

inductive Conduct where
  | foundAsUniversity
  | notAsUniversity
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article }

/-- What čl. 10 st. 2 limits the term 'univerzitet' to. -/
def meetsStateTerm (s : Institution) : Prop :=
  s.teachingAndResearch = true ∧ s.allThreeCycles = true ∧ s.statutoryAims = true ∧
    5 ≤ s.scientificProgrammes ∧ 3 ≤ s.scientificAreas

/-- čl. 10 st. 2: no institution in BiH is a university unless it meets both indents. Exception: čl. 65 st. 1, theological
institutions. -/
def stateTerm : Norm Institution Conduct :=
  { source := stateSrc "čl. 10 st. 2",
    scope := fun _ => True,
    exceptions := [{ source := stateSrc "čl. 65 st. 1", holds := fun s => s.theological = true }],
    deontic := .duty fun s c => c = .foundAsUniversity → meetsStateTerm s }

/-- čl. 14 st. 3: a university in the field of the arts may be founded with all three levels of study in at least three
areas of art. Exception: čl. 154 st. 1, theological institutions. -/
def cantonArts : Norm Institution Conduct :=
  { source := cantonSrc "čl. 14 st. 3",
    scope := fun s => s.inCanton = true ∧ s.fieldOfArts = true ∧ s.allThreeCycles = true ∧ 3 ≤ s.artAreasAllLevels,
    exceptions := [{ source := cantonSrc "čl. 154 st. 1", holds := fun s => s.theological = true }],
    deontic := .permission fun _ c => c = .foundAsUniversity }

/-- A university of the arts in Zenica: all three cycles in music, drama and fine arts (nine programmes), teaching and
research, the statutory aims, and no programme in a listed scientific area. -/
def witness : Institution :=
  { inCanton := true, theological := false, teachingAndResearch := true, statutoryAims := true,
    allThreeCycles := true, scientificProgrammes := 0, scientificAreas := 0, fieldOfArts := true,
    artAreasAllLevels := 3 }

/-- The canton allows founding `witness` as a university; the state law does not let it be one. -/
theorem conflict : GenuineConflict stateTerm cantonArts := by
  refine ⟨witness, ⟨⟨trivial, by
      intro e he
      cases List.mem_singleton.1 he
      exact fun h => by cases h⟩, ⟨?_, ?_⟩, .foundAsUniversity, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨rfl, rfl, rfl, by decide⟩
  · intro e he
    cases List.mem_singleton.1 he
    exact fun h => by cases h
  · intro h
    exact absurd (h rfl).2.2.2.1 (by decide)

/-- Control: an arts university that also meets the state definition may be founded under both laws. -/
theorem no_clash_when_state_term_met (s : Institution) (h : meetsStateTerm s) :
    ¬ Deontic.Clash stateTerm.deontic cantonArts.deontic s := by
  intro ⟨_, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih0706CrossCheck
