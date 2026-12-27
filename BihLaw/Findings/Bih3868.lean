import BihLaw.Defeasible

/-!
# BIH-3868: two protective measures in one misdemeanour order: only one besides seizure (RS Zakon o prekršajima čl. 60 st. 4) vs a driving ban and a ban on attending sports events (čl. 148 st. 5)

Formalized in MH-2594. Act: Zakon o prekršajima Republike Srpske (63/14, 110/16, 100/17, 90/23), consolidated by hand in `corpus/`.

* Čl. 60 st. 4: 'Ovlašćeni organ može prekršajnim nalogom izreći samo jednu zaštitnu mjeru u najkraćem predviđenom trajanju, kao i zaštitnu mjeru oduzimanja predmeta.' Never amended.
* Čl. 148 st. 5: 'Prekršajnim nalogom uz kaznu se mogu izreći samo zaštitne mjere zabrane upravljanja motornim vozilom u najkraćem propisanom trajanju, zabrane prisustvovanja određenim sportskim priredbama u
  najkraćem propisanom trajanju i zaštitna mjera oduzimanja predmeta, kao i kazneni bodovi.' The ban on sports events was added by 90/23 čl. 3; before, the list held one measure besides seizure.
* Čl. 148 st. 6: 'Ako okrivljeni učini više prekršaja u sticaju, … a ako je za jedan ili više izvršenih prekršaja propisana zaštitna mjera, može izreći zaštitnu mjeru – oduzimanje predmeta, odnosno zabranu upravljanja
  motornim vozilom … i zabranu prisustvovanja određenim sportskim priredbama …' (the last part also 90/23 čl. 3).
* Čl. 58 st. 2: 'Zaštitne mjere mogu se propisati samo zakonom.'

**Several misdemeanours.** St. 6 allows both bans for concurrence only and is narrower than čl. 60 st. 4, so there it prevails: written as an exception of čl. 60 st. 4 (`no_collision_in_concurrence`). The witness is one
misdemeanour for which a law prescribes both bans. No such law is in `corpus/`; the case rests on what čl. 58 and 59 allow.

**Is čl. 148 st. 5 a permission or only a limit?** Read here as a permission to impose the measures it lists, joined by 'i' ('mogu se izreći'), and no others ('samo'). If it only limits the kind of measure, čl. 60 st. 4 limits the
number and both are kept (`no_conflict_if_only_a_limit`). The text leaves this open.

**Priority.** One act, no clause. An order always imposes a fine (čl. 148 st. 2 to 4, 149 st. 1 tač. 12), so 'uz kaznu' narrows nothing: both paragraphs govern every order. If the two bans together were compared
alone, čl. 148 st. 5 would be the special rule (`settled_if_two_bans_compared_alone`).

Left out: the duration (the shortest one in both paragraphs) and penalty points, which are no protective measure (čl. 36 st. 1).
-/

namespace BihLaw.Findings.Bih3868

/-- A case in which the authorised body issues a misdemeanour order, with its fine. -/
structure Case where
  /-- several misdemeanours in concurrence ('više prekršaja u sticaju') -/
  concurrence : Bool
  /-- a law prescribes the driving ban for what was done -/
  drivingPrescribed : Bool
  /-- a law prescribes the ban on attending sports events for it -/
  sportsPrescribed : Bool
  deriving Repr, DecidableEq

/-- The protective measures the order imposes. -/
structure Measures where
  driving : Bool
  sports : Bool
  seizure : Bool
  /-- number of other protective measures (čl. 59) -/
  others : Nat
  deriving Repr, DecidableEq

/-- Protective measures besides seizure. -/
def Measures.count (m : Measures) : Nat := m.driving.toNat + m.sports.toNat + m.others

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- Čl. 60 st. 4 (quoted above). Every order; exception: čl. 148 st. 6. Compliant: at most one protective measure besides seizure. -/
def onlyOne : Norm Case Measures :=
  { source := src "čl. 60 st. 4"
    scope := fun _ => True
    exceptions := [{ source := src "čl. 148 st. 6", holds := fun c => c.concurrence = true }]
    deontic := .duty fun _ m => m.count ≤ 1 }

/-- Čl. 148 st. 5 (quoted above). Every order. Allowed: the listed measures a law prescribes for the act, and no others. -/
def listed : Norm Case Measures :=
  { source := src "čl. 148 st. 5"
    scope := fun _ => True
    deontic := .permission fun c m =>
      (m.driving = true → c.drivingPrescribed = true) ∧ (m.sports = true → c.sportsPrescribed = true) ∧ m.others = 0 }

def witness : Case := { concurrence := false, drivingPrescribed := true, sportsPrescribed := true }

def bothBans : Measures := { driving := true, sports := true, seizure := false, others := 0 }

theorem onlyOne_applies {c : Case} (h : c.concurrence = false) : onlyOne.applies c := by
  refine ⟨trivial, fun e he h' => ?_⟩
  cases he with
  | head => exact Bool.noConfusion (h.symm.trans h')
  | tail _ he => cases he

theorem collide : Collide listed onlyOne witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, onlyOne_applies rfl,
   bothBans, ⟨fun _ => rfl, fun _ => rfl, rfl⟩, fun h => absurd (h : 2 ≤ 1) (by decide)⟩

/-- The witness in words: one misdemeanour for which a law prescribes both a driving ban and a ban on attending sports events. The authorised body issues an order with the fine and both bans. Čl. 148 st. 5 lists both among
what an order may carry; čl. 60 st. 4 allows one besides seizure. Same act, same conditions, no clause. -/
theorem conflict : GenuineConflict listed onlyOne :=
  ⟨witness, collide,
   unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- In concurrence čl. 148 st. 6 takes the case from čl. 60 st. 4. -/
theorem no_collision_in_concurrence (c : Case) (h : c.concurrence = true) : ¬ Collide listed onlyOne c :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- The other reading: čl. 148 st. 5 only limits the kind of measure. -/
def onlyKinds : Norm Case Measures := { listed with deontic := .duty fun _ m => m.others = 0 }

theorem no_conflict_if_only_a_limit : ¬ GenuineConflict onlyKinds onlyOne :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, false, false, 0⟩ ⟨rfl, Nat.le_refl 1⟩

/-- Čl. 148 st. 5 as it stood before 90/23, without the ban on sports events. -/
def listedBefore : Norm Case Measures :=
  { listed with deontic := .permission fun c m => (m.driving = true → c.drivingPrescribed = true) ∧ m.sports = false ∧ m.others = 0 }

/-- Before 90/23 the two paragraphs agreed. -/
theorem no_conflict_before_2023 : ¬ GenuineConflict listedBefore onlyOne := by
  intro ⟨_, ⟨_, _, m, ⟨_, hs, ho⟩, hn⟩, _⟩
  apply hn
  show m.driving.toNat + m.sports.toNat + m.others ≤ 1
  rw [hs, ho]
  cases m.driving <;> decide

/-- Čl. 148 st. 5 taken only for the cases in which both bans are prescribed. -/
def twoBansAlone : Norm Case Measures :=
  { listed with scope := fun c => c.drivingPrescribed = true ∧ c.sportsPrescribed = true }

/-- So compared it is the special rule and prevails. -/
theorem settled_if_two_bans_compared_alone : Settled twoBansAlone onlyOne :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, false, false⟩, trivial, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3868
