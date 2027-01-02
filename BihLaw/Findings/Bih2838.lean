import BihLaw.Defeasible

/-!
# BIH-2838 (rejected): semi-automatic weapon for reared feathered game (FBiH Zakon o lovstvu čl. 54 st. 3, 5) vs the ban on semi-automatic weapons with more than two rounds (FBiH Zakon o zaštiti prirode čl. 119 st. 2)

Formalized in MH-2007 from Službene novine Federacije BiH 4/06, 8/10, 81/14 and 66/13, 10/25. No collision: `not_genuine`.

* **What čl. 54 st. 5 does.** 'Odredbe stava 3. ovog člana ne odnose se na lov pernate divljači koja se umjetno uzgaja …': it takes this hunt out of the ban of st. 3. It names no
  weapon as allowed and grants nothing, unlike čl. 59 and čl. 29 st. 2 ('može odobriti'). It is written as an exception of st. 3. The hunting law then says
  nothing in st. 3 on the weapon, and what another law forbids stays forbidden: a shotgun with two rounds keeps both laws. This is an
  inference from the words, no clause (the same as for a waiver of an act's own duty, BIH-3289).
* **Čl. 57 st. 1 al. 5** forbids 'poluautomatskim lovačkim oružjem sa više od pet metka'. That a ban starts at six rounds does not allow three to five: two bans with
  different limits can both be kept.
* **Čl. 54 st. 1** ('dozvoljen je samo lovačkom puškom … i puškom sačmaricom') is a limit on the means, no right to every shotgun (BIH-2919).
* **The reading not taken** (`genuine_if_free_permission`): if st. 5 granted a right to use such a weapon, that right would be the special and earlier rule, the ban of čl. 119
  the later and wider one, and the conflict genuine.
* Reared birds are wild species under nature law čl. 70 st. 1 ('te njihovi uzgojeni primjerci'); the result does not depend on it.
-/

namespace BihLaw.Findings.Bih2838

open BihLaw

/-- A hunter shoots a bird or another animal. -/
structure Hunt where
  game : Bool
  /-- Feathered game artificially reared, on an area meant for the rearing. -/
  rearedBird : Bool
  /-- It averts an immediate danger to life, health or property (nature law čl. 7). -/
  averts : Bool
  deriving Repr

/-- The weapon used. All are smooth-bore hunting guns with hunting cartridges. -/
structure Weapon where
  semiAutomatic : Bool
  /-- Rounds the gun can hold. -/
  rounds : Nat
  deriving DecidableEq, Repr

def huntingSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu"
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article := article }

def natureSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article := "čl. 119 st. 2" }

/-- Čl. 54 st. 3: 'Zabranjen je lov divljači … lovačkom puškom sa glatkim cijevima, koja je izgrađena tako da sadrži više od dva metka istog kalibra, te poluautomatskim i
automatskim oružjem …', with st. 5 as its exception. Conditions encoded: hunting game. -/
def hunting : Norm Hunt Weapon :=
  { source := huntingSrc "čl. 54 st. 3"
    enacted := 20060209
    scope := fun s => s.game = true
    exceptions := [{ source := huntingSrc "čl. 54 st. 5", holds := fun s => s.rearedBird = true }]
    deontic := .duty fun _ w => w.semiAutomatic = false ∧ w.rounds ≤ 2 }

/-- Čl. 57 st. 1 al. 5: 'Divljač je zabranjeno … loviti: … poluautomatskim lovačkim oružjem sa više od pet metka'. -/
def huntingFive : Norm Hunt Weapon :=
  { source := huntingSrc "čl. 57 st. 1 al. 5"
    enacted := 20060209
    scope := fun s => s.game = true
    deontic := .duty fun _ w => w.semiAutomatic = true → w.rounds ≤ 5 }

/-- Čl. 119 st. 2: 'Zabranjena je upotreba svih sredstava za hvatanje i ubijanje divljih vrsta životinja …, a posebno: … poluautomatsko ili automatsko oružje sa okvirom koji
može sadržavati više od dva punjenja'. Conditions encoded: game, which is always of a wild species. Exception: čl. 7. -/
def nature : Norm Hunt Weapon :=
  { source := natureSrc
    enacted := 20130905
    scope := fun s => s.game = true
    exceptions := [{ source := { natureSrc with article := "čl. 7" }, holds := fun s => s.averts = true }]
    deontic := .duty fun _ w => w.semiAutomatic = true → w.rounds ≤ 2 }

/-- A two-round shotgun that is not semi-automatic keeps both laws. -/
theorem not_genuine : ¬ GenuineConflict hunting nature :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨false, 2⟩ ⟨⟨rfl, Nat.le_refl 2⟩, fun h => Bool.noConfusion h⟩

theorem not_genuine_five : ¬ GenuineConflict huntingFive nature :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨false, 2⟩ ⟨fun h => Bool.noConfusion h, fun h => Bool.noConfusion h⟩

/-- For reared birds st. 3 says nothing at all: only the other bans remain. -/
theorem silent_for_reared (s : Hunt) (h : s.rearedBird = true) : ¬ hunting.applies s :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_self .., h⟩

/-- The reading not taken: st. 5 as a right to use such a weapon, up to the five rounds of čl. 57. -/
def freePermission : Norm Hunt Weapon :=
  { source := huntingSrc "čl. 54 st. 5"
    enacted := 20060209
    scope := fun s => s.game = true ∧ s.rearedBird = true
    deontic := .permission fun _ w => w.semiAutomatic = true → w.rounds ≤ 5 }

/-- A hunter shoots reared pheasants at a rearing ground. -/
def pheasants : Hunt := { game := true, rearedBird := true, averts := false }

/-- Control: read so, a semi-automatic shotgun with four rounds is allowed and forbidden, and the priority rules point opposite ways. -/
theorem genuine_if_free_permission : GenuineConflict freePermission nature :=
  ⟨pheasants, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨rfl, fun e he => by
      simp only [nature, List.mem_cons, List.not_mem_nil, or_false] at he
      subst he
      exact Bool.noConfusion⟩,
    ⟨true, 4⟩, fun _ => by decide, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.1, { pheasants with rearedBird := false }, rfl, fun h => Bool.noConfusion h.2⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2838
