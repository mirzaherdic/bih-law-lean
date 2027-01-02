import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2862 (rejected): hunting with trained birds of prey and with dogs (FBiH Zakon o lovstvu čl. 57 st. 6, čl. 14 st. 1) vs ban on setting one animal on another (state Zakon o zaštiti i dobrobiti životinja čl. 4 tač. f)

Formalized in MH-2014. FBiH: Zakon o lovstvu (Službene novine Federacije BiH 4/06, 8/10, 81/14). State: Zakon o zaštiti i dobrobiti životinja
(Službeni glasnik BiH 25/09, 9/18).

* FBiH čl. 57 st. 6: 'Izuzetno od odredaba stava 1. ovog člana, licu koje ima položen sokolarski ispit dopušten je lov divljači pticama grabljivicama koje su za to posebno
  školovane.' Čl. 14 st. 1: 'korištenje određenih pasmina radno ispitanih lovačkih pasa'; čl. 54 st. 4 lets wild boar be hunted with dogs.
* State čl. 4: 'Posebno je zabranjeno: … f) provjeravati oštrinu životinje na drugoj životinji, huškati jednu životinju na drugu, te priređivati borbe životinja'.
* State čl. 13 tač. a: killing a vertebrate is allowed if it is 'potrebno radi održavanja prirodne ravnoteže u lovištu, u skladu sa Zakonom o lovstvu ("Službene novine
  Federacije BiH", br. 4/06 …)'. State čl. 22: 'Posebnim propisima … regulirat će se broj i način lova, vrste divljih životinja koje se mogu loviti'.

**Reading.** The state law leaves the manner of hunting to the special rules on hunting (čl. 22) and lets game be killed in accordance with the Zakon o lovstvu, which it names with its
gazette (čl. 13 tač. a). That law, in the text the state legislator named, already allowed hunting with trained birds of prey (čl. 57 st. 6 and the words 'lovljenje pticama grabljivicama' of čl. 5
were not changed later) and with dogs. So a hunt according to that law is taken out of čl. 4 tač. f: an `Exception`. An inference, no clause 'osim': čl. 22 speaks of a ministry's
regulations, and čl. 13 tač. a of killing for the natural balance. On the second: hunting keeps the numbers set by the plans (ZL čl. 1 st. 2, čl. 9 st. 3, čl. 14 st. 1, čl. 48). Where the state law limits a means
of hunting itself, it says 'u lovu' (čl. 4 tač. j, live bait); tač. f does not. 'Huškati' also stands between testing an animal's sharpness and staging fights, which points to cruelty for
its own sake; the rejection does not rest on that.

**The reading not taken**: tač. f alone. Then a falcon flown at a hare is an animal set on another, and the pair collides (`conflict_without_reference`). Setting a dog or a bird on an animal outside a
lawful hunt stays forbidden (`ban_stands_outside_hunting`).

BIH-2861 is not decided by this: čl. 13 tač. a and 22 speak of killing and of the manner of hunting, not of raising game, which čl. 23 regulates itself.
-/

namespace BihLaw.Findings.Bih2862

inductive Helper where
  /-- A bird of prey trained for hunting. -/
  | falcon
  /-- A hunting dog of a permitted breed, tested for work. -/
  | huntingDog
  /-- Any other animal. -/
  | other
  deriving Repr, DecidableEq

/-- A person in the Federation with an animal that can be set on another. -/
structure Encounter where
  helper : Helper
  /-- The falconry examination (for dogs: the hunting examination) is passed. -/
  examPassed : Bool
  /-- A hunt in a hunting ground according to the Zakon o lovstvu: open season, plan, permit, and for dogs a species that may be hunted with them. -/
  lawfulHunt : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | setOnAnimal
  | refrain
  deriving Repr, DecidableEq

def huntingSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu",
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article }

/-- FBiH čl. 57 st. 6 (quoted above). Conditions: a trained bird of prey, the falconry examination, and the law's other rules on hunting, which st. 6 does not lift. -/
def falconry : Norm Encounter Conduct :=
  { source := huntingSource "čl. 57 st. 6"
    scope := fun s => s.helper = .falcon ∧ s.examPassed = true ∧ s.lawfulHunt = true
    deontic := .permission fun _ _ => True }

/-- FBiH čl. 14 st. 1 with čl. 54 st. 4 (quoted above). Conditions: a tested hunting dog in a lawful hunt by a person with the hunting examination. -/
def huntingWithDogs : Norm Encounter Conduct :=
  { source := huntingSource "čl. 14 st. 1"
    scope := fun s => s.helper = .huntingDog ∧ s.examPassed = true ∧ s.lawfulHunt = true
    deontic := .permission fun _ _ => True }

/-- State čl. 13 tač. a and čl. 22 (quoted above): killing game according to the Zakon o lovstvu, and the manner of hunting, are left to the hunting rules. -/
def huntingRules : Exception Encounter := { source := stateSource "čl. 13 tač. a, čl. 22", holds := fun s => s.lawfulHunt = true }

/-- State čl. 4 tač. f (quoted above), its words alone. -/
def settingBanAlone : Norm Encounter Conduct :=
  { source := stateSource "čl. 4 tač. f"
    scope := fun _ => True
    deontic := .duty fun _ c => c = .refrain }

/-- State čl. 4 tač. f read with čl. 13 tač. a and čl. 22. -/
def settingBan : Norm Encounter Conduct := { settingBanAlone with exceptions := [huntingRules] }

theorem defeated_in_lawful_hunt {s : Encounter} (h : s.lawfulHunt = true) : settingBan.Defeated s :=
  ⟨huntingRules, List.mem_singleton.2 rfl, h⟩

/-- Wherever the hunting law allows the hunt with a bird or a dog, the state ban does not reach it. -/
theorem not_genuine : ¬ GenuineConflict falconry settingBan ∧ ¬ GenuineConflict huntingWithDogs settingBan :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr (defeated_in_lawful_hunt h.1.1.1.2.2)) h,
   fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr (defeated_in_lawful_hunt h.1.1.1.2.2)) h⟩

/-! ## Controls -/

/-- A licensed falconer flies a goshawk at a hare in season. -/
def falconer : Encounter := { helper := .falcon, examPassed := true, lawfulHunt := true }

/-- Hunters drive wild boar with tested dogs. -/
def boarHunt : Encounter := { helper := .huntingDog, examPassed := true, lawfulHunt := true }

/-- Without čl. 13 tač. a and čl. 22 both permissions would collide with the ban. -/
theorem conflict_without_reference : GenuineConflict falconry settingBanAlone ∧ GenuineConflict huntingWithDogs settingBanAlone :=
  ⟨⟨falconer, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, .setOnAnimal, trivial, fun h => Conduct.noConfusion h⟩,
      unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩,
    ⟨boarHunt, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, .setOnAnimal, trivial, fun h => Conduct.noConfusion h⟩,
      unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩⟩

/-- Outside a lawful hunt the ban applies as it stands. -/
theorem ban_stands_outside_hunting (s : Encounter) (h : s.lawfulHunt = false) : settingBan.applies s := by
  refine ⟨trivial, ?_⟩
  intro e he hs
  cases List.mem_singleton.1 he
  exact Bool.noConfusion (h.symm.trans hs)

end BihLaw.Findings.Bih2862
