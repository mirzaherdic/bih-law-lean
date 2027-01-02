import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2873: emergency slaughter outside a slaughterhouse in a case the Council of Ministers has not named: allowed (FBiH Zakon o veterinarstvu čl. 75 st. 2) vs forbidden (state Zakon o veterinarstvu u BiH čl. 28)

Formalized in MH-2015. "ZVF": Zakon o veterinarstvu (Službene novine Federacije BiH 46/00). "ZVS": Zakon o veterinarstvu u Bosni i Hercegovini (Službeni glasnik BiH 34/02).

* ZVF čl. 75 st. 2: 'Iznimno od odredbe stava 1. ovog člana, klanje životinja dopušteno je i izvan klaonice samo u slučaju klanja iz nužde koje nije moguće obaviti u klaonici.'
* ZVS čl. 28: 'Klanje životinja … izvan registriranih objekata bit će dozvoljeni jedino u izuzetnim slučajevima koje propisuje Vijeće ministara, na prijedlog Ureda.' Fine: čl. 93 st. 1 tač. 22.

**What collides.** ZVF allows the slaughter itself ('dopušteno je'), on its own two conditions. ZVS forbids it until the Council has prescribed the case ('jedino'), whether or not it has prescribed
anything. A permission and a ban do not add up (`docs/method/conflicts--two-decisions.md`). ZVS čl. 99 orders the entities to align ZVF; that is no clause on which norm applies.

**What it rests on.** `councilCase` is a fact of the situation: whether a regulation of the Council names this case. Where it does, nothing collides (`no_collision_if_council_names_it`), so the conflict is only as
wide as what the Council left out. The theorem says nothing about how wide that is; the finding's `explanation` says what was found.

**Inside ZVF** st. 3 allows the slaughter of hoofed and cloven-hoofed animals with a disease only in a slaughterhouse. Whether that limits st. 2 is BIH-2774; the exception is written so that this finding does not depend on it, and
the witness is no such animal.

**The reading not taken**: ZVF čl. 75 st. 2 only lifts the ban of its own st. 1 and gives no permission against other laws. Then nothing collides (`no_collision_if_only_lifts_own_ban`).
-/

namespace BihLaw.Findings.Bih2873

/-- An animal for slaughter in the Federation that is to be slaughtered outside a slaughterhouse. -/
structure Case where
  /-- 'Klanje iz nužde' (ZVF čl. 75 st. 2). -/
  emergency : Bool
  /-- It cannot be done in a slaughterhouse (ZVF čl. 75 st. 2). -/
  slaughterhouseImpossible : Bool
  /-- A hoofed or cloven-hoofed animal ill with a disease for which slaughter is not forbidden (ZVF čl. 75 st. 3). -/
  sickHoofedAnimal : Bool
  /-- In premises registered under ZVS čl. 27. -/
  registeredPremises : Bool
  /-- A regulation of the Council of Ministers names this case (ZVS čl. 28). -/
  councilCase : Bool
  deriving Repr, DecidableEq

/-- Whether the animal is slaughtered there. -/
abbrev Slaughtered := Bool

def zvf (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu", gazette := "Službene novine Federacije BiH 46/00", article }

def zvs : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini", gazette := "Službeni glasnik BiH 34/02", article := "čl. 28 st. 1" }

/-- ZVF čl. 75 st. 2 (quoted above). Conditions encoded: an emergency, no way to do it in a slaughterhouse. Exception: st. 3. -/
def emergencyAllowed : Norm Case Slaughtered :=
  { source := zvf "čl. 75 st. 2"
    enacted := 20001110
    scope := fun s => s.emergency = true ∧ s.slaughterhouseImpossible = true
    exceptions := [{ source := zvf "čl. 75 st. 3", holds := fun s => s.sickHoofedAnimal = true }]
    deontic := .permission fun _ c => c = true }

/-- ZVS čl. 28 (quoted above). Condition encoded: outside registered premises. Exception: the cases the Council prescribes. -/
def onlyCouncilCases : Norm Case Slaughtered :=
  { source := zvs
    enacted := 20021130
    scope := fun s => s.registeredPremises = false
    exceptions := [{ source := zvs, holds := fun s => s.councilCase = true }]
    deontic := .duty fun _ c => c = false }

/-- Turkeys hurt when the roof of their house fell in. They cannot be brought to a slaughterhouse alive, and no regulation of the Council of Ministers names the case. -/
def witness : Case :=
  { emergency := true, slaughterhouseImpossible := true, sickHoofedAnimal := false, registeredPremises := false, councilCase := false }

theorem both_apply : emergencyAllowed.applies witness ∧ onlyCouncilCases.applies witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩⟩ <;> simp [emergencyAllowed, onlyCouncilCases, witness]

/-- The FBiH law allows the keeper to slaughter them on the farm; the state law forbids it. -/
theorem conflict : GenuineConflict emergencyAllowed onlyCouncilCases :=
  ⟨witness, ⟨both_apply.1, both_apply.2, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: where the Council has named the case nothing collides. -/
theorem no_collision_if_council_names_it (s : Case) (h : s.councilCase = true) : ¬ Collide emergencyAllowed onlyCouncilCases s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self _ _) h

/-- The reading not taken: st. 2 only says that the ban of st. 1 (slaughter only in approved premises) does not reach the case. -/
def ownBanLifted : Norm Case Slaughtered :=
  { source := zvf "čl. 75 st. 1, 2"
    enacted := 20001110
    scope := fun s => s.registeredPremises = false
    exceptions := [{ source := zvf "čl. 75 st. 2", holds := fun s => s.emergency = true ∧ s.slaughterhouseImpossible = true }]
    deontic := .duty fun _ c => c = false }

/-- Control: on that reading two bans stand side by side, and not slaughtering honours both. -/
theorem no_collision_if_only_lifts_own_ban (s : Case) : ¬ Collide ownBanLifted onlyCouncilCases s :=
  fun hc => hc.2.2 false ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2873
