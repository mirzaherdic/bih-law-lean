import BihLaw.Defeasible

/-!
# BIH-4062 (rejected): a driver who breaks the traffic rules hits game driven onto the road by a hunt: the driver is liable (RS Zakon o lovstvu čl. 66 st. 5) vs the user pays and the driver is not liable (čl. 66 st. 6)

Decided in MH-3547: no genuine conflict. RS Zakon o lovstvu (Službeni glasnik Republike Srpske 63/24).

* St. 5: 'За штету насталу налетом моторног возила на дивљач одговоран је возач уколико се утврди да је управљао моторним возилом супротно одредбама
  прописа којима је уређена безбједност саобраћаја на путевима и постојећим саобраћајним знацима …'
* St. 6: 'Корисник ловишта је дужан надокнадити штету уколико се утврди да је штета настала као посљедица спровођења лова и узнемиравања дивљачи,
  у ком случају нема одговорности возача моторног возила и управљача јавног пута.'
* St. 7: where the road manager also failed to mark the road, manager and user pay half each; an exception of st. 6.

**The reading taken.** St. 6 names one case (damage that is a consequence of a hunt) and says that *in that case* there is no liability of the driver.
The one liability of the driver this article lays down is that of st. 5, for driving against the rules. So the clause is an exception of st. 5
(`not_genuine`). St. 5 keeps every accident not caused by a hunt (`st5_keeps_its_field`). No 'osim' stands in st. 5, so this is a reading of the words of st. 6.

**The reading not taken.** St. 5 and 6 side by side, the clause of st. 6 not reaching the driver of st. 5: then the conditions cross and the conflict
is genuine (`conflict_side_by_side`). If instead the breach takes the damage out of 'posljedica sprovođenja lova', nothing collides either
(`apart_if_breach_breaks_causation`).
-/

namespace BihLaw.Findings.Bih4062

/-- Damage from a motor vehicle hitting game. -/
structure Accident where
  /-- driving against the traffic rules and the existing signs is established (st. 5) -/
  unlawfulDriving : Bool
  /-- the damage is established to be a consequence of a hunt and of disturbing the game (st. 6) -/
  causedByHunt : Bool
  /-- the road manager did not act according to st. 1 and 3 (st. 7) -/
  managerFailed : Bool
  deriving Repr

/-- Who is held liable. -/
structure Liable where
  driver : Bool
  user : Bool
  manager : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о ловству"
    gazette := "Službeni glasnik Republike Srpske 63/24", article }

/-- St. 5 by its own words alone. -/
def driverLiableAlone : Norm Accident Liable :=
  { source := src "čl. 66 st. 5"
    scope := fun a => a.unlawfulDriving = true
    deontic := .duty fun _ l => l.driver = true }

/-- St. 5 with the clause of st. 6: 'у ком случају нема одговорности возача моторног возила'. -/
def driverLiable : Norm Accident Liable :=
  { driverLiableAlone with
    exceptions := [{ source := src "čl. 66 st. 6", holds := fun a => a.causedByHunt = true }] }

/-- St. 6 (quoted above), with st. 7 as its exception. -/
def userLiable : Norm Accident Liable :=
  { source := src "čl. 66 st. 6"
    scope := fun a => a.causedByHunt = true
    exceptions := [{ source := src "čl. 66 st. 7", holds := fun a => a.managerFailed = true }]
    deontic := .duty fun _ l => l.user = true ∧ l.driver = false ∧ l.manager = false }

theorem not_genuine : ¬ GenuineConflict driverLiable userLiable :=
  fun ⟨_, ⟨h5, h6, _⟩, _⟩ => h5.2 _ (List.Mem.head _) h6.1

theorem st5_keeps_its_field (a : Accident) (hu : a.unlawfulDriving = true) (hh : a.causedByHunt = false) :
    driverLiable.applies a := by
  refine ⟨hu, fun e he h => ?_⟩
  cases he with
  | head => exact Bool.noConfusion (hh.symm.trans h)
  | tail _ h' => cases h'

/-! ## Controls -/

/-- A hunt drives a boar onto a marked road; a speeding driver hits it. -/
def witness : Accident := { unlawfulDriving := true, causedByHunt := true, managerFailed := false }

theorem conflict_side_by_side : GenuineConflict driverLiableAlone userLiable := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, fun _ h => Bool.noConfusion (h.1.symm.trans h.2.2.1)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with causedByHunt := false }) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { witness with unlawfulDriving := false }) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro e he h
  cases he with
  | head => exact Bool.noConfusion h
  | tail _ h' => cases h'

theorem apart_if_breach_breaks_causation (a : Accident) (hc : a.unlawfulDriving = true → a.causedByHunt = false) :
    ¬ Collide driverLiableAlone userLiable a :=
  fun ⟨h5, h6, _⟩ => Bool.noConfusion ((hc h5.1).symm.trans h6.1)

end BihLaw.Findings.Bih4062
