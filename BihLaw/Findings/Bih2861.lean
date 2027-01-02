import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2861: raising game for meat, restocking and hunting: allowed in a game farm (FBiH Zakon o lovstvu čl. 34a) vs forbidden outside zoos and rescue of species (state Zakon o zaštiti i dobrobiti životinja čl. 23)

Formalized in MH-2014. FBiH: Zakon o lovstvu (Službene novine Federacije BiH 4/06, 8/10, 81/14). State: Zakon o zaštiti i dobrobiti životinja
(Službeni glasnik BiH 25/09, 9/18).

* FBiH čl. 34a st. 1 (put in by 81/14 čl. 16): 'Uzgajalište divljači je ograđeni dio lovišta … na kojima se mogu uzgajati pojedine vrste divljači za
  proizvodnju većeg broja kvalitetne i zdrave divljači namijenjene za reprodukciju, potrebe naseljavanja i povećanja brojnosti u lovištima, lov i
  proizvodnju mesa.' St. 4: it is established 'u skladu sa važećom lovno-privrednom osnovom i godišnjim planom gazdovanja lovištem'.
* FBiH čl. 2 st. 2: 'Divljač … su određene vrste životinja koje slobodno žive u prirodi'.
* State čl. 23: 'Zabranjeno je uzgajati divlje životinje, osim u slučaju: a) uzgoja u zoološkim vrtovima; b) radi spašavanja pojedinih životinjskih vrsta.'
  A legal person is fined 200 to 200.000 KM (čl. 42 st. 1 tač. k).

**The readings `conflict` rests on.**
1. `Wild.bySpecies`: game raised behind a fence is still a 'divlja životinja'. The state law does not define the term, but it calls a raised animal so: 'uzgojenu ili
   othranjenu divlju životinju' (čl. 4 tač. c); and a ban on raising wild animals would forbid nothing if raising made them tame. An inference. If a raised animal were no
   longer wild, nothing would collide (`no_collision_if_raised_is_not_wild`).
2. State čl. 22 does not carve raising out. It leaves to 'posebnim propisima koje donosi nadležno ministarstvo (za zaštitu okoliša)' the number and manner of
   hunting, the species and 'druge aktivnosti vezane za zaštitu i dobrobit divljih životinjskih vrsta'. Raising for shooting and meat is not protection, čl. 34a
   is no regulation of a ministry, and the next article, čl. 23, regulates raising itself with two exceptions. An inference; on the other reading nothing collides
   (`no_collision_if_art22_covers_raising`).
Čl. 13 tač. a, which names the hunting law, is about killing for the natural balance, not about raising.

**Priority.** Two legal orders, so neither the later nor the special rule settles it (`unsettled_of_order_ne`); neither article yields to other laws.
-/

namespace BihLaw.Findings.Bih2861

/-- What the game is raised for. -/
inductive Purpose where
  | reproduction
  | restocking
  | hunting
  | meat
  /-- Saving an animal species (state čl. 23 tač. b). -/
  | savingSpecies
  deriving Repr, DecidableEq

/-- Game an operator in the Federation wants to raise. -/
structure Raising where
  purpose : Purpose
  /-- An 'uzgajalište divljači' of čl. 34a: fenced, of the area it asks for, established under the hunting plans (and with the permit of st. 3 where needed). -/
  gameFarm : Bool
  /-- In a zoo (state čl. 23 tač. a). -/
  zoo : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | raise
  | doNotRaise
  deriving Repr, DecidableEq

/-- What 'divlje životinje' means for game raised by man. -/
inductive Wild where
  /-- Animals of a species that lives free in nature. -/
  | bySpecies
  /-- Only animals that themselves live free. -/
  | onlyFreeLiving
  deriving Repr, DecidableEq

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu",
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article := "čl. 34a st. 1" }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article }

/-- FBiH čl. 34a st. 1 (quoted above). Conditions: a lawfully established game farm and one of the listed purposes. -/
def mayRaise : Norm Raising Conduct :=
  { source := fbihSource
    scope := fun s => s.gameFarm = true ∧
      (s.purpose = .reproduction ∨ s.purpose = .restocking ∨ s.purpose = .hunting ∨ s.purpose = .meat)
    deontic := .permission fun _ _ => True }

/-- State čl. 23 tač. a. -/
def inZoo : Exception Raising := { source := stateSource "čl. 23 tač. a", holds := fun s => s.zoo = true }

/-- State čl. 23 tač. b. -/
def toSaveSpecies : Exception Raising := { source := stateSource "čl. 23 tač. b", holds := fun s => s.purpose = .savingSpecies }

/-- State čl. 23 (quoted above). Condition: the raised game is a wild animal. Exceptions: tač. a and b. -/
def raisingBan (w : Wild) : Norm Raising Conduct :=
  { source := stateSource "čl. 23"
    scope := fun _ => w = .bySpecies
    exceptions := [inZoo, toSaveSpecies]
    deontic := .duty fun _ c => c = .doNotRaise }

/-- The user of a hunting ground raises wild boar for meat in a game farm established under its plans. -/
def witness : Raising := { purpose := .meat, gameFarm := true, zoo := false }

theorem ban_applies : (raisingBan .bySpecies).applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he hs
  simp only [raisingBan, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true hs
  · exact Purpose.noConfusion hs

/-- In `witness` čl. 34a allows the raising; čl. 23 of the state law forbids it, for it is neither in a zoo nor to save a species. Rests on `Wild.bySpecies`. -/
theorem conflict : GenuineConflict mayRaise (raisingBan .bySpecies) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr (Or.inr rfl))⟩, ban_applies, .raise, trivial, fun h => Conduct.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- If only animals that live free are wild, the ban does not meet game in a farm. -/
theorem no_collision_if_raised_is_not_wild (s : Raising) : ¬ Collide mayRaise (raisingBan .onlyFreeLiving) s :=
  fun hc => Wild.noConfusion hc.2.1.1

/-- The reading not taken: čl. 22 leaves the raising of game in a game farm to the special rules on hunting. -/
def leftToHuntingRules : Exception Raising := { source := stateSource "čl. 22", holds := fun s => s.gameFarm = true }

/-- On that reading nothing collides. -/
theorem no_collision_if_art22_covers_raising (s : Raising) :
    ¬ Collide mayRaise { raisingBan .bySpecies with exceptions := [inZoo, toSaveSpecies, leftToHuntingRules] } s :=
  fun hc => hc.2.1.2 leftToHuntingRules (by simp) hc.1.1.1

end BihLaw.Findings.Bih2861
