import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2744 (rejected): a water permit for up to 15 years (čl. 117 st. 1) and the time for ending the activity of at most five years (čl. 108 tač. 5)

Decided in MH-1975. FBiH Zakon o vodama, Službene novine Federacije BiH 70/06 (no amendment found).

**The text.**
* čl. 108: 'Vodni akt sadrži naročito: … 3. vremensko važenje akta; 4. rok za početak aktivnosti iz akta koji se izdaje, koji može biti najviše tri godine; 5. rok za završetak aktivnosti
  iz akta koji se izdaje, koji može biti najviše pet godina;'
* čl. 107 st. 1: water acts are the prior water consent, the water consent and the water permit.
* čl. 117 st. 1: 'Vodna dozvola izdaje se na određeno vrijeme, a najduže do 15 godina.' čl. 129 st. 1: acts are issued for the time set by this act, st. 2: a permit 'na period duži od pet
  godina' is reviewed every five years.

**Why it is no finding, on either reading of tač. 5.**
* Tač. 3 names the validity of the act and tač. 5 another time. Read so, a permit for 15 years can carry a time of five years for completing what is to be completed: `not_genuine`.
* If the activity of a permit is the lasting use itself, so that tač. 5 limits the permit to five years, it does collide with čl. 117 (`collide_if_activity_is_use`). But čl. 117 is on the permit
  alone and tač. 5 on all three water acts. Every case of the first is a case of the second and not the other way, so čl. 117 is the special rule and prevails: `settled_if_activity_is_use`.
  Tač. 5 keeps the two consents. Čl. 129 st. 2 confirms it: it reckons with permits of more than five years.
-/

namespace BihLaw.Findings.Bih2744

open BihLaw

/-- čl. 107 st. 1. -/
inductive WaterAct where
  | priorConsent
  | consent
  | permit
  deriving DecidableEq, Repr

/-- The times an act is issued with, in years. -/
structure Times where
  validity : Nat
  activityEnds : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vodama",
    gazette := "Službene novine Federacije BiH 70/06", article }

/-- čl. 117 st. 1 (quoted above): the permit may be issued for up to 15 years. What else it carries is not said here. -/
def fifteenYears : Norm WaterAct Nat :=
  { source := src "čl. 117 st. 1"
    scope := fun a => a = .permit
    deontic := .permission fun _ validity => validity ≤ 15 }

/-- čl. 108 tač. 5, as a time beside the validity of tač. 3: an act of any validity complies if it can carry a time of at most five years for ending the activity. -/
def activityTime : Norm WaterAct Nat :=
  { source := src "čl. 108 tač. 5"
    scope := fun _ => True
    deontic := .duty fun _ validity => ∃ t : Times, t.validity = validity ∧ t.activityEnds ≤ 5 }

/-- Two different times: the permit for 15 years carries both. -/
theorem not_genuine : ¬ GenuineConflict fifteenYears activityTime :=
  fun ⟨_, h, _⟩ => h.2.2.elim fun v hv => hv.2 ⟨⟨v, 5⟩, rfl, Nat.le_refl 5⟩

/-! ## The other reading -/

/-- čl. 108 tač. 5 if the activity is the lasting use the act allows, so that the act is valid no longer than it: at most five years. -/
def useTime : Norm WaterAct Nat :=
  { activityTime with deontic := .duty fun _ validity => validity ≤ 5 }

/-- A waterworks with a permit for 15 years. -/
theorem collide_if_activity_is_use : Collide fifteenYears useTime .permit :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, 15, Nat.le_refl 15,
    (by decide : ¬ (15 ≤ 5))⟩

/-- The rule on the permit is the special one. -/
theorem settled_if_activity_is_use : Settled fifteenYears useTime :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, .consent, trivial, fun h => WaterAct.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_if_activity_is_use : ¬ GenuineConflict fifteenYears useTime :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_if_activity_is_use) h

end BihLaw.Findings.Bih2744
