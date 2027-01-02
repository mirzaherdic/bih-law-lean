import BihLaw.Defeasible

/-!
# BIH-4061: a vehicle hits game, no hunt, a careful driver, a critical section the road manager left unmarked: the road manager is liable (RS Zakon o lovstvu čl. 66 st. 4) vs the Republic and the hunting ground user pay half each (čl. 66 st. 8)

Formalized in MH-3547. RS Zakon o lovstvu (Službeni glasnik Republike Srpske 63/24), one act of one date.

* St. 4: 'Уколико управљач јавног пута не поступи у складу са ст. 1. и 3. овог члана, одговоран је за причињену штету у случају да штета није настала
  као посљедица спровођења лова и узнемиравања дивљачи.' St. 1 binds the user of the hunting ground (information and a request for signs); the road
  manager's own duty is in st. 3: to mark the critical area on the basis of that information and request.
* St. 8: 'Уколико се утврди да је возач управљао моторним возилом у складу са прописима … и постојећим саобраћајним знацима, а корисник ловишта није
  спроводио лов, насталу штету плаћа Република из буџета у висини 50% и корисник ловишта у висини 50% процјене штете.'
* St. 10: on a motorway, with a careful driver, its manager is liable. Written as an exception of st. 8.

**'Odgovoran je' and 'plaća' are one thing here**: st. 7 has the road manager who failed in the same duties 'pay' half, and st. 9 speaks of the user's
'одговорност за накнаду штете'. So st. 4 is not read as a mere claim of the payers against the road manager afterwards; no paragraph gives one.

**Priority.** St. 4 also covers a careless driver, st. 8 also a marked road: the conditions cross (`conflict`). Two other readings, and no words decide:
* st. 8 is for the case where nobody failed, so the road manager's failure takes the case out of it (`apart_if_nobody_at_fault`). The text does not say
  so, though st. 7 names that failure where it is to count;
* st. 5 alone governs the careless driver, so that st. 4 is left with the careful one; if the two paragraphs also mean the same by 'no hunt', st. 4 is
  the narrower rule and prevails (`settled_if_driver_alone_answers`). St. 5 does not exclude the road manager, while st. 6 excludes in words whom it means to exclude.
-/

namespace BihLaw.Findings.Bih4061

/-- Damage from a motor vehicle hitting game on a public road. -/
structure Accident where
  /-- the road manager had the user's information and request and did not mark the critical area (st. 1, 3) -/
  managerFailed : Bool
  /-- the user of the hunting ground was carrying out a hunt (st. 8) -/
  huntCarriedOut : Bool
  /-- the damage is a consequence of carrying out a hunt and disturbing the game (st. 4) -/
  causedByHunt : Bool
  /-- the driver kept the traffic rules and the existing signs -/
  lawfulDriving : Bool
  motorway : Bool
  deriving Repr

/-- Who bears the assessed damage, in per cent. It is paid once. -/
structure Shares where
  manager : Nat
  republic : Nat
  user : Nat
  driver : Nat
  once : manager + republic + user + driver = 100

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о ловству"
    gazette := "Službeni glasnik Republike Srpske 63/24", article }

/-- St. 4 (quoted above). Conditions: the road manager failed; the damage is no consequence of a hunt. Compliant: the road manager bears a part at
least, which is less than 'одговоран је за причињену штету' asks. -/
def managerLiable : Norm Accident Shares :=
  { source := src "čl. 66 st. 4"
    scope := fun a => a.managerFailed = true ∧ a.causedByHunt = false
    deontic := .duty fun _ p => 0 < p.manager }

/-- St. 10: the motorway has its own rule for the careful driver. -/
def motorwayRule : Exception Accident :=
  { source := src "čl. 66 st. 10", holds := fun a => a.motorway = true ∧ a.lawfulDriving = true }

/-- St. 8 (quoted above). Conditions: lawful driving; the user carried out no hunt. Compliant: the Republic and the user pay 50% each. -/
def publicShares : Norm Accident Shares :=
  { source := src "čl. 66 st. 8"
    scope := fun a => a.lawfulDriving = true ∧ a.huntCarriedOut = false
    exceptions := [motorwayRule]
    deontic := .duty fun _ p => p.republic = 50 ∧ p.user = 50 }

def witness : Accident :=
  { managerFailed := true, huntCarriedOut := false, causedByHunt := false, lawfulDriving := true, motorway := false }

theorem collide : Collide managerLiable publicShares witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he h
    cases he with
    | head => exact Bool.noConfusion h.1
    | tail _ h' => cases h'
  · intro p ⟨hm, hr, hu⟩
    have hm' : 0 < p.manager := hm
    have := p.once
    omega

/-- The witness in words: the user told the manager of a regional road where deer cross and asked for signs; none were put up. With no hunt anywhere, a
driver who keeps every rule hits a deer. St. 4 puts the damage on the road manager, st. 8 puts all of it on the Republic and the user. -/
theorem conflict : GenuineConflict managerLiable publicShares :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with lawfulDriving := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with managerFailed := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- St. 8 if it were only for accidents in which nobody failed. -/
def publicSharesNobodyAtFault : Norm Accident Shares :=
  { publicShares with
    exceptions := [motorwayRule, { source := src "čl. 66 st. 4", holds := fun a => a.managerFailed = true }] }

theorem apart_if_nobody_at_fault (a : Accident) : ¬ Collide managerLiable publicSharesNobodyAtFault a :=
  fun ⟨h4, h8, _⟩ => h8.2 _ (List.Mem.tail _ (List.Mem.head _)) h4.1.1

/-- St. 4 if st. 5 alone governed the careless driver. -/
def managerLiableCarefulDriver : Norm Accident Shares :=
  { managerLiable with scope := fun a => a.managerFailed = true ∧ a.causedByHunt = false ∧ a.lawfulDriving = true }

/-- St. 8 with 'није спроводио лов' read as in st. 4: the damage does not come from a hunt. -/
def publicSharesNotFromHunt : Norm Accident Shares :=
  { publicShares with scope := fun a => a.lawfulDriving = true ∧ a.causedByHunt = false }

theorem settled_if_driver_alone_answers : Settled managerLiableCarefulDriver publicSharesNotFromHunt :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2, h.2.1⟩, { witness with managerFailed := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4061
