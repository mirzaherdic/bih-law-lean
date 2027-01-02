import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2858: slaughter without a veterinary examination: allowed for sheep, goats and poultry for the own household and in an emergency (FBiH Zakon o veterinarstvu čl. 73 st. 1, čl. 72 st. 1) vs forbidden (state Zakon o zaštiti i dobrobiti životinja čl. 17 st. 5)

Formalized in MH-2014. FBiH: Zakon o veterinarstvu (Službene novine Federacije BiH 46/00). State: Zakon o zaštiti i dobrobiti životinja
(Službeni glasnik BiH 25/09, 9/18).

* FBiH čl. 73 st. 1: 'Veterinarsko-zdravstvenom pregledu iz člana 72. ovog zakona ne podliježe klanje ovaca, koza, peradi, kunića i uzgojene divljači kada
  te životinje ne pokazuju znakove poremećenog zdravlja i kada je meso … namijenjeno potrošnji u vlastitom domaćinstvu.'
* FBiH čl. 72 st. 1: 'Životinje za klanje podliježu obaveznom veterinarskozdravstvenom pregledu prije klanja, osim u slučaju klanja iz nužde.'
* State čl. 17 st. 5: 'Životinja se ne može zaklati ako nije izvršen veterinarski pregled prije klanja i ako nije omamljena na propisan i stručan način.'

**The readings `conflict` rests on.**
1. `Join.both`: st. 5 asks for the examination and for stunning; each alone missing bars the slaughter. Grammar also allows that it bars only slaughter
   with both missing. Against that: stunning is asked for anyway (čl. 16 st. 1, čl. 17 st. 1 tač. d), so st. 5 would then ask for an examination only
   where an exception from stunning applies. An inference. On the other reading a stunned animal needs no examination
   (`no_collision_if_only_both_missing`).
2. `Place.anywhere`: st. 5 reaches slaughter outside a slaughterhouse. 'U klaonici' stands in the opening of st. 1, which st. 5 does not repeat, and
   st. 5 says 'životinja', without limit. An inference from the words: the article may be about slaughterhouses as a whole. Then household slaughter
   does not meet it (`no_collision_household_if_slaughterhouse_only`); emergency slaughter in a slaughterhouse still does (`conflict_emergency`, for both
   readings of the place). FBiH čl. 72 st. 2 shows there is such slaughter: it names 'klanje iz nužde koje se obavlja izvan klaonice' apart.

**Permission.** The FBiH provisions free these slaughters from the examination; stunning is left as the state law wants it. They order nobody to omit the
examination, so this is a permission against a ban, not two duties. For emergency slaughter čl. 74 st. 2 asks for a veterinary referral to the
slaughterhouse; the witness is one where the animal was not examined before slaughter.

**Priority.** Two legal orders (`unsettled_of_order_ne`); no provision here yields to other laws.
-/

namespace BihLaw.Findings.Bih2858

inductive Species where
  | sheep
  | goat
  | poultry
  | rabbit
  | farmedGame
  | cattle
  | pig
  | equine
  deriving Repr, DecidableEq

/-- An animal about to be slaughtered in the Federation. -/
structure Slaughter where
  species : Species
  /-- It shows signs of disturbed health. -/
  signsOfIllness : Bool
  /-- The meat is for the own household. -/
  ownHousehold : Bool
  /-- 'klanje iz nužde'. -/
  emergency : Bool
  inSlaughterhouse : Bool
  deriving Repr, DecidableEq

/-- What is done before the animal is bled. -/
structure Conduct where
  examined : Bool
  stunned : Bool
  deriving Repr, DecidableEq

/-- How the two conditions of čl. 17 st. 5 are joined. -/
inductive Join where
  /-- Either one missing bars the slaughter. -/
  | both
  /-- Only slaughter with both missing is barred. -/
  | onlyBothMissing
  deriving Repr, DecidableEq

inductive Place where
  | anywhere
  | slaughterhouseOnly
  deriving Repr, DecidableEq

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu", gazette := "Službene novine Federacije BiH 46/00", article }

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article := "čl. 17 st. 5" }

/-- 'ovaca, koza, peradi, kunića i uzgojene divljači'. -/
def SmallStock (x : Species) : Prop :=
  x = .sheep ∨ x = .goat ∨ x = .poultry ∨ x = .rabbit ∨ x = .farmedGame

/-- FBiH čl. 73 st. 1 (quoted above). Conditions: one of the named species, no signs of disturbed health, meat for the own household. Allows slaughter of a
stunned animal whether examined or not. -/
def householdExempt : Norm Slaughter Conduct :=
  { source := fbihSource "čl. 73 st. 1"
    scope := fun s => SmallStock s.species ∧ s.signsOfIllness = false ∧ s.ownHousehold = true
    deontic := .permission fun _ c => c.stunned = true }

/-- FBiH čl. 72 st. 1, 'osim u slučaju klanja iz nužde'. Condition: emergency slaughter. Allows the same. -/
def emergencyExempt : Norm Slaughter Conduct :=
  { source := fbihSource "čl. 72 st. 1"
    scope := fun s => s.emergency = true
    deontic := .permission fun _ c => c.stunned = true }

/-- State čl. 17 st. 5 (quoted above), by the reading of its two conditions and of its place. -/
def examineFirst (j : Join) (p : Place) : Norm Slaughter Conduct :=
  { source := stateSource
    scope := fun s => p = .slaughterhouseOnly → s.inSlaughterhouse = true
    deontic := .duty fun _ c => match j with
      | .both => c.examined = true ∧ c.stunned = true
      | .onlyBothMissing => c.examined = true ∨ c.stunned = true }

/-- A household slaughters a healthy sheep at home for its own use. -/
def homeSheep : Slaughter :=
  { species := .sheep, signsOfIllness := false, ownHousehold := true, emergency := false, inSlaughterhouse := false }

/-- An injured cow is slaughtered in an emergency in a slaughterhouse, with no examination before. -/
def injuredCow : Slaughter :=
  { species := .cattle, signsOfIllness := true, ownHousehold := false, emergency := true, inSlaughterhouse := true }

def stunnedNotExamined : Conduct := { examined := false, stunned := true }

/-- Emergency slaughter in a slaughterhouse collides on both readings of the place. -/
theorem conflict_emergency (p : Place) : GenuineConflict emergencyExempt (examineFirst .both p) :=
  ⟨injuredCow,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (fun _ => rfl), stunnedNotExamined, rfl,
      fun h => Bool.noConfusion h.1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- In `homeSheep` and `injuredCow` the FBiH law lets the animal be slaughtered, stunned, without an examination; čl. 17 st. 5 of the state law says it
cannot be. Rests on `Join.both` and, for the household, on `Place.anywhere`. -/
theorem conflict :
    GenuineConflict householdExempt (examineFirst .both .anywhere) ∧ GenuineConflict emergencyExempt (examineFirst .both .anywhere) :=
  ⟨⟨homeSheep,
      ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Place.noConfusion h),
        stunnedNotExamined, rfl, fun h => Bool.noConfusion h.1⟩,
      unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩,
    conflict_emergency .anywhere⟩

/-! ## Controls -/

/-- If čl. 17 st. 5 bars only slaughter with both missing, a stunned animal may be slaughtered without an examination under both laws. -/
theorem no_collision_if_only_both_missing (p : Place) (s : Slaughter) :
    ¬ Collide householdExempt (examineFirst .onlyBothMissing p) s ∧ ¬ Collide emergencyExempt (examineFirst .onlyBothMissing p) s :=
  ⟨fun ⟨_, _, _, ha, hn⟩ => hn (Or.inr ha), fun ⟨_, _, _, ha, hn⟩ => hn (Or.inr ha)⟩

/-- If čl. 17 st. 5 speaks only of slaughterhouses, slaughter at home does not meet it. -/
theorem no_collision_household_if_slaughterhouse_only (j : Join) (s : Slaughter) (h : s.inSlaughterhouse = false) :
    ¬ Collide householdExempt (examineFirst j .slaughterhouseOnly) s :=
  fun hc => Bool.noConfusion (h.symm.trans (hc.2.1.1 rfl))

end BihLaw.Findings.Bih2858
