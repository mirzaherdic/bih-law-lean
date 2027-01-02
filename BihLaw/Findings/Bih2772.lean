import BihLaw.Defeasible

/-!
# BIH-2772 (rejected): research fishing in a natural spawning ground: with a permit (čl. 31 st. 1) against the ban on every kind of fishing (čl. 36 st. 2)

FBiH Zakon o slatkovodnom ribarstvu (Službene novine Federacije BiH 64/04, 27/10, 10/25; no amendment touched čl. 2, 30, 31 or 36). Formalized in MH-1990.

* Čl. 31 st. 1: 'Ribolov za naučno-istraživačke svrhe na ribolovnim vodama može se obavljati na osnovu dozvole koju izdaje Federalno ministarstvo, na osnovu zahtjeva i predočenog istraživačkog programa.' St. 2: the permit names 'na kojim
  vodama se vrši ribolov' and 'u kojim slučajevima, odnosno pod kojim uslovima'.
* Čl. 36 st. 2: 'U prirodnim ribljim mrjestilištima zabranjene su sve vrste ribolova, osim sanacionog ribolova predviđenim ribarskom osnovom koji se obavlja radi razvoja plemenitih vrsta ribe, riblje mlađi i ikre.'
* Čl. 30 st. 1, 2: 'sanacioni ribolov', also with a permit of the Federal Ministry.

**Why there is no conflict** (`not_genuine`): the ban is a limit on the power to fish with a permit, on the four conditions of `docs/method/conflicts.md`, "A ban on using a power the same act gives".
1. One act, and the ban names what the permit allows: čl. 31 calls research fishing 'ribolov', čl. 36 bans 'sve vrste ribolova'.
2. Every kind of fishing needs a permit (čl. 16, 19, 30 to 32). A ban that gave way to permits would forbid nothing new in a spawning ground.
3. The ban is for a place and for all kinds, and leaves no purpose out.
4. It writes the exception it wants: 'osim sanacionog ribolova', which also runs on a permit of the same Ministry and stands in the article before čl. 31. Research fishing is not named beside it.
So the Ministry names other waters in a research permit (čl. 31 st. 2). An inference from the act's words, no clause.

Controls: side by side, neither limiting the other, the conditions cross and the conflict would be genuine (`conflict_if_side_by_side`). If research fishing were no 'ribolov' at all, since čl. 2 knows only commercial and sport fishing, nothing
collides either (`no_collision_if_no_fishing`).
-/

namespace BihLaw.Findings.Bih2772

/-- Someone wants to fish in a water. -/
structure Outing where
  fishingWater : Bool
  /-- 'prirodno riblje mrjestilište' -/
  spawningGround : Bool
  /-- for scientific research -/
  research : Bool
  /-- with the Federal Ministry's permit for research fishing, which covers this water -/
  permit : Bool
  /-- 'sanacioni ribolov' foreseen in the fishing plan and done to develop noble species, fry and roe -/
  sanacioni : Bool
  deriving Repr

inductive Conduct where
  | fish
  | abstain
  deriving Repr, DecidableEq

def zsr (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o slatkovodnom ribarstvu",
    gazette := "Službene novine Federacije BiH 64/04, 27/10, 10/25", article }

/-- Čl. 36 st. 2 as a limit of the permission. -/
def spawningLimit : Exception Outing :=
  { source := zsr "čl. 36 st. 2", holds := fun s => s.spawningGround = true ∧ s.sanacioni = false }

/-- Čl. 31 st. 1 by its own words (quoted above). Conditions: a fishing water, research, the permit. Allowed: fishing. -/
def permissionAlone : Norm Outing Conduct :=
  { source := zsr "čl. 31 st. 1"
    enacted := 20041128
    scope := fun s => s.fishingWater = true ∧ s.research = true ∧ s.permit = true
    deontic := .permission fun _ c => c = .fish }

/-- Čl. 31 st. 1, limited by čl. 36 st. 2. -/
def permission : Norm Outing Conduct := { permissionAlone with exceptions := [spawningLimit] }

/-- Čl. 36 st. 2 (quoted above). Condition: a natural spawning ground; its own exception: 'sanacioni' fishing. Compliant: no fishing. -/
def ban : Norm Outing Conduct :=
  { source := zsr "čl. 36 st. 2"
    enacted := 20041128
    scope := fun s => s.spawningGround = true
    exceptions := [{ source := zsr "čl. 36 st. 2", holds := fun s => s.sanacioni = true }]
    deontic := .duty fun _ c => c ≠ .fish }

/-- Wherever the ban governs, the permission does not. -/
theorem no_collision (s : Outing) : ¬ Collide permission ban s := by
  intro ⟨hp, hb, _⟩
  have hs : s.sanacioni = false := Bool.eq_false_iff.2 (hb.2 _ (List.mem_singleton.2 rfl))
  exact hp.2 spawningLimit (List.mem_singleton.2 rfl) ⟨hb.1, hs⟩

/-- **The rejection.** -/
theorem not_genuine : ¬ GenuineConflict permission ban :=
  fun ⟨s, h⟩ => no_collision s h.1

/-! ## Controls -/

/-- An institute with a permit that covers a river stretch which is a natural spawning ground. -/
def institute : Outing := { fishingWater := true, spawningGround := true, research := true, permit := true, sanacioni := false }

/-- The permission keeps its other cases: the same institute on an ordinary stretch. -/
theorem permission_elsewhere : permission.applies { institute with spawningGround := false } := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion h.1

/-- Side by side, neither limiting the other, the two would be in genuine conflict. -/
theorem conflict_if_side_by_side : GenuineConflict permissionAlone ban := by
  refine ⟨institute, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨rfl, ?_⟩, .fish, rfl, fun h => h rfl⟩, ?_⟩
  · intro e he h
    rw [List.mem_singleton.1 he] at h
    exact Bool.noConfusion h
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { institute with spawningGround := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { institute with research := false }) rfl (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The ban, were 'ribolov' only commercial and sport fishing (čl. 2). -/
def banWithoutResearch : Norm Outing Conduct := { ban with scope := fun s => s.spawningGround = true ∧ s.research = false }

theorem no_collision_if_no_fishing (s : Outing) : ¬ Collide permissionAlone banWithoutResearch s :=
  fun ⟨hp, hb, _⟩ => Bool.noConfusion (hp.1.2.1.symm.trans hb.1.2)

end BihLaw.Findings.Bih2772
