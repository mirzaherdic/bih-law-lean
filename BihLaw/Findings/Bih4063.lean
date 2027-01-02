import BihLaw.Defeasible

/-!
# BIH-4063 (rejected): a vehicle hits game on a motorway because of a hunt, the driver being careful: the road manager is not liable (RS Zakon o lovstvu čl. 66 st. 6) vs the motorway manager is liable (čl. 66 st. 10)

Decided in MH-3547: no genuine conflict. RS Zakon o lovstvu (Službeni glasnik Republike Srpske 63/24).

* St. 6: 'Корисник ловишта је дужан надокнадити штету уколико се утврди да је штета настала као посљедица спровођења лова и узнемиравања дивљачи,
  у ком случају нема одговорности возача моторног возила и управљача јавног пута.' St. 7 is its exception (the road manager failed to mark the road).
* St. 10: 'За штету насталу налетом моторног возила на дивљач на ауто-путу, уколико се утврди да је возач управљао моторним возилом у складу са
  прописима … и постојећим саобраћајним знацима, одговоран је управљач ауто-пута.'

**The reading taken**, as in BIH-4062: the clause of st. 6 says that in the case of damage from a hunt there is no liability of the manager of a public
road. A motorway is a public road in this act (čl. 20 st. 1: 'јавних путева (ауто-пут, магистрални, регионални пут, …)'), so the clause reaches its
manager and is an exception of st. 10 (`not_genuine`). St. 10 keeps every accident on a motorway that no hunt caused, where it displaces st. 8.

**Readings not taken.** St. 10 as the motorway's version of st. 8, for accidents without a hunt: no collision either (`apart_if_version_of_st8`). St. 10
as the whole rule for motorways, hunt or not (it leaves out the words of st. 8 on the hunt): then it is an exception of st. 6, and again nothing
collides (`apart_if_motorway_regime`), though another person pays. Only the two side by side, neither limiting the other, collide (`conflict_side_by_side`).
-/

namespace BihLaw.Findings.Bih4063

/-- Damage from a motor vehicle hitting game on a public road. -/
structure Accident where
  motorway : Bool
  /-- the driver kept the traffic rules and the existing signs (st. 10) -/
  lawfulDriving : Bool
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

def st7 : Exception Accident := { source := src "čl. 66 st. 7", holds := fun a => a.managerFailed = true }

/-- St. 6 (quoted above), with st. 7 as its exception. -/
def userLiable : Norm Accident Liable :=
  { source := src "čl. 66 st. 6"
    scope := fun a => a.causedByHunt = true
    exceptions := [st7]
    deontic := .duty fun _ l => l.user = true ∧ l.driver = false ∧ l.manager = false }

/-- St. 10 by its own words alone. -/
def motorwayManagerAlone : Norm Accident Liable :=
  { source := src "čl. 66 st. 10"
    scope := fun a => a.motorway = true ∧ a.lawfulDriving = true
    deontic := .duty fun _ l => l.manager = true }

/-- St. 10 with the clause of st. 6: 'у ком случају нема одговорности … управљача јавног пута'. -/
def motorwayManagerLiable : Norm Accident Liable :=
  { motorwayManagerAlone with
    exceptions := [{ source := src "čl. 66 st. 6", holds := fun a => a.causedByHunt = true }] }

theorem not_genuine : ¬ GenuineConflict userLiable motorwayManagerLiable :=
  fun ⟨_, ⟨h6, h10, _⟩, _⟩ => h10.2 _ (List.Mem.head _) h6.1

/-! ## Controls -/

/-- A hunt beside a motorway drives a boar onto it; a careful driver hits it. -/
def witness : Accident := { motorway := true, lawfulDriving := true, causedByHunt := true, managerFailed := false }

theorem conflict_side_by_side : GenuineConflict userLiable motorwayManagerAlone := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, fun _ h => Bool.noConfusion (h.1.2.2.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with motorway := false }) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with causedByHunt := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro e he h
  cases he with
  | head => exact Bool.noConfusion h
  | tail _ h' => cases h'

theorem apart_if_version_of_st8 (a : Accident) :
    ¬ Collide userLiable
      { motorwayManagerAlone with scope := fun a => a.motorway = true ∧ a.lawfulDriving = true ∧ a.causedByHunt = false } a :=
  fun ⟨h6, h10, _⟩ => Bool.noConfusion (h10.1.2.2.symm.trans h6.1)

theorem apart_if_motorway_regime (a : Accident) :
    ¬ Collide
      { userLiable with
        exceptions := [{ source := src "čl. 66 st. 10", holds := fun a => a.motorway = true ∧ a.lawfulDriving = true }, st7] }
      motorwayManagerAlone a :=
  fun ⟨h6, h10, _⟩ => h6.2 _ (List.Mem.head _) h10.1

end BihLaw.Findings.Bih4063
