import BihLaw.Definitions

/-!
# BIH-2768: 'ribolovne vode' in the FBiH Zakon o slatkovodnom ribarstvu: waters where fish live (čl. 2) against all fresh waters but four groups (čl. 3 st. 1)

`definition_defect`, failure `unsatisfiable`. Formalized in MH-1990 from Službene novine Federacije BiH 64/04, 27/10, 10/25 (amendments applied in corpus/; none touched čl. 2 or 3).

**The text.**
* čl. 2 st. 1: 'U ovom zakonu u upotrebi su pojmovi sa slijedećim značenjem:'
  * 'ribolovne vode su vode rijeka, rječica, potoka, prirodnih i vještačkih jezera, bara, kanala i druge vode u kojima žive ribe;'
  * 'ribnjaci, ograđeni dijelovi ribolovne vode i kavezi su uređeni prostori … i ne smatraju se ribolovnom vodom u smislu ovog zakona;'
* čl. 3 st. 1: 'Ribolovne vode su sve slatke vode, osim voda: u posebno zaštićenim dijelovima prirode proglašenim na osnovu posebnog zakona; u ribnjacima; u akumulacijama, jezerima ili tekućim vodama iz kojih se
  zahvata voda za piće za koju su na osnovu posebnog zakona donesene odluke o zaštiti izvorišta; u akumulacijama, jezerima ili tekućim vodama koje su rezervisane za javno vodosnabdijevanje.'

**The reading it rests on** (`Role.equal`): čl. 3 st. 1 is a definition of its own beside čl. 2. It has the form of one ('Ribolovne vode su'), starts from another class ('sve slatke vode', with or without fish), and its 'osim' limits that
class, not čl. 2. Then a river with fish in a protected part of nature is a fishing water by čl. 2 and none by čl. 3, and no meaning satisfies both.

**The other reading** (`Role.exception`): the four groups are exceptions to čl. 2. Then the term has one meaning (`exception_satisfiable`, `exception_determined`). Nothing in the act says so, but the article that opens the chapter on fishing
waters may be meant as the exact rule; on that reading 'sve slatke vode' adds nothing for a water without fish. No words decide, so the finding stays a candidate.

**The third text.** The item on ponds and cages takes them out of the term expressly. It is in the set as an exception to the first item of the same article, on both readings; the witness is neither.

**Not used**: a fresh water without fish. Whether 'u kojima žive ribe' belongs to 'druge vode' alone or to the whole list does not matter for a river where fish live.
-/

namespace BihLaw.Findings.Bih2768

open BihLaw BihLaw.Definitions

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o slatkovodnom ribarstvu",
    gazette := "Službene novine Federacije BiH 64/04, 27/10, 10/25", article }

inductive Term where
  | ribolovneVode
  deriving DecidableEq, Repr

/-- A body of water, or a part of one. -/
structure Water where
  /-- 'u kojima žive ribe' -/
  fishLive : Bool
  /-- 'slatke vode' -/
  fresh : Bool
  /-- a pond ('ribnjak') -/
  pond : Bool
  /-- a fenced part of a fishing water, or a cage, for breeding fish -/
  cage : Bool
  /-- in a specially protected part of nature proclaimed under a special law -/
  protectedNature : Bool
  /-- drinking water is taken from it and a decision protects the source -/
  protectedSource : Bool
  /-- reserved for public water supply -/
  reservedSupply : Bool
  deriving DecidableEq, Repr

/-- The four groups of čl. 3 st. 1. -/
def fourGroups (x : Water) : Bool := x.protectedNature || x.pond || x.protectedSource || x.reservedSupply

/-- What čl. 2 itself takes out: ponds, fenced parts and cages. -/
def breeding (x : Water) : Bool := x.pond || x.cage

/-- What čl. 3 st. 1 is beside čl. 2. -/
inductive Role where
  | equal
  | exception
  deriving DecidableEq, Repr

/-- čl. 2, sixth item (quoted above), less what the item on ponds and cages takes out. -/
def article2 (r : Role) : Definition Term Water :=
  { term := .ribolovneVode, source := zakon "čl. 2", scope := "U ovom zakonu u upotrebi su pojmovi sa slijedećim značenjem",
    quote := "ribolovne vode su vode rijeka, rječica, potoka, prirodnih i vještačkih jezera, bara, kanala i druge vode u kojima žive ribe",
    meaning := fun _ x => match r with
      | .equal => x.fishLive && !breeding x
      | .exception => x.fishLive && !breeding x && !fourGroups x }

/-- čl. 2, item on ponds and cages: they are no fishing water; of other waters it says nothing. -/
def article2Ponds : Definition Term Water :=
  { term := .ribolovneVode, source := zakon "čl. 2", scope := "u smislu ovog zakona",
    quote := "ribnjaci, ograđeni dijelovi ribolovne vode i kavezi su uređeni prostori na poljoprivrednom ili drugom zemljištu ili ribolovnoj vodi namijenjeni za gajenje i proizvodnju riba, riblje mlađi i oplođene ikre, koji ispunjavaju propisane uslove i ne smatraju se ribolovnom vodom u smislu ovog zakona",
    meaning := fun m x => m .ribolovneVode x && !breeding x }

/-- čl. 3 st. 1 (quoted above). As a definition: every fresh water outside the four groups, and no other. As an exception: the four groups are out, and of other waters it says nothing. -/
def article3 (r : Role) : Definition Term Water :=
  { term := .ribolovneVode, source := zakon "čl. 3 st. 1", scope := "",
    quote := "Ribolovne vode su sve slatke vode, osim voda:",
    meaning := fun m x => match r with
      | .equal => x.fresh && !fourGroups x
      | .exception => m .ribolovneVode x && !fourGroups x }

def fishingWaters (r : Role) : DefinitionSet Term Water :=
  { defs := [article2 r, article2Ponds, article3 r],
    defined := by intro t; cases t; exact ⟨article2 r, by simp, rfl⟩,
    readings := [
      { words := "Ribolovne vode su sve slatke vode, osim voda:",
        source := zakon "čl. 3 st. 1",
        taken := match r with
          | .equal => "a definition of its own, beside čl. 2"
          | .exception => "the exceptions to čl. 2",
        why := "it is worded as a definition and starts from another class than čl. 2; the act does not say how the two stand to each other, and as an exception it leaves the term one meaning" }] }

/-- A trout river in a national park: fish live in it, it is fresh, and it is no pond, no cage and no source of drinking water. -/
def parkRiver : Water :=
  { fishLive := true, fresh := true, pond := false, cage := false, protectedNature := true, protectedSource := false, reservedSupply := false }

/-- The witness in words: the trout river in a national park. Čl. 2 makes it a fishing water, since fish live in it; čl. 3 st. 1 does not, since it lies in a specially protected part of nature. No meaning of 'ribolovne vode' agrees with both. -/
theorem defect : DefinitionUnsatisfiable (fishingWaters .equal) := by
  apply unsatisfiable_of
  intro m hm
  have e₁ : m .ribolovneVode parkRiver = true := congrFun (hm (article2 .equal) (by simp [fishingWaters])) parkRiver
  have e₂ : m .ribolovneVode parkRiver = false := congrFun (hm (article3 .equal) (by simp [fishingWaters])) parkRiver
  rw [e₁] at e₂
  exact Bool.noConfusion e₂

/-! ## The other reading -/

def meaning : Term → Water → Bool
  | .ribolovneVode => fun x => x.fishLive && !breeding x && !fourGroups x

/-- With the four groups as exceptions to čl. 2 the term has a meaning … -/
theorem exception_satisfiable : ¬ DefinitionUnsatisfiable (fishingWaters .exception) :=
  not_unsatisfiable_of_satisfied (m := meaning) (by
    intro d hd
    simp only [fishingWaters, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl
    · rfl
    · funext x
      show (x.fishLive && !breeding x && !fourGroups x) = ((x.fishLive && !breeding x && !fourGroups x) && !breeding x)
      cases x.fishLive <;> cases breeding x <;> cases fourGroups x <;> rfl
    · funext x
      show (x.fishLive && !breeding x && !fourGroups x) = ((x.fishLive && !breeding x && !fourGroups x) && !fourGroups x)
      cases x.fishLive <;> cases breeding x <;> cases fourGroups x <;> rfl)

/-- … and only one. -/
theorem exception_determined : (fishingWaters .exception).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  exact (h₁ (article2 .exception) (by simp [fishingWaters])).trans (h₂ (article2 .exception) (by simp [fishingWaters])).symm

/-- On that reading the river in the park is no fishing water. -/
theorem park_river_out : meaning .ribolovneVode parkRiver = false := rfl

end BihLaw.Findings.Bih2768
