import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2859 (rejected): strays when there is a danger of infectious disease: removal (FBiH Zakon o veterinarstvu čl. 40 st. 1 tač. 16) vs collection for a shelter and eight days for the owner (state Zakon o zaštiti i dobrobiti životinja čl. 29 st. 1, čl. 28 st. 2)

Formalized in MH-2015. "ZVF": Zakon o veterinarstvu (Službene novine Federacije BiH 46/00). "ZDŽ": Zakon o zaštiti i dobrobiti životinja (Službeni glasnik BiH 25/09, 9/18).

* ZVF čl. 40 st. 1 tač. 16: the inspector orders 'kontumaciju i neškodljivo uklanjanje pasa i mačaka lutalica'.
* ZDŽ čl. 29 st. 1: 'Napuštene i izgubljene životinje skupljaju zaposleni u higijenskom servisu … i predaju ih u skloništa za životinje.'
* ZDŽ čl. 28 st. 2: 'Imalac životinje ima pravo zahtijevati povrat životinje koja je nađena i smještena u sklonište osam dana od dana smještanja u sklonište'.

**Reading.** 'Uklanjanje' of a stray names a result, a street without the animal, and not its death. Signs in ZVF itself:
* čl. 2 tač. 20 calls the work of the hygiene service 'uklanjanje životinja, pasa lutalica, lešina životinja, …', living strays beside carcasses;
* where čl. 40 means killing it says so: tač. 8 'ubijanje i eutanaziju … klanje', and only for the sick and the suspected animal; tač. 7 'odstrel';
* the definition of 'neškodljivo uklanjanje' (čl. 2 tač. 15: burial, burning, processing) lists carcasses, condemned goods and waste, no living animal, so it does not fit a stray.
The hygiene service that takes the stray to a shelter carries out the order and keeps čl. 29; the animal stays there, so the owner's eight days run.
An inference from the words, no clause. Decided as BIH-2860 (the same word in the hunting law).

**The reading not taken**: 'neškodljivo uklanjanje' as defined in tač. 15, so that the stray is destroyed. Then the duties collide for a healthy
stray (`conflict_if_removal_means_destruction`). For a sick one ZDŽ čl. 14 st. 1 tač. c allows euthanasia; the case is left out of the witness.
-/

namespace BihLaw.Findings.Bih2859

/-- A dog or cat without an owner beside it, in the Federation. -/
structure Stray where
  /-- An infectious disease of ZVF čl. 8 or 9 is established, or threatens directly (čl. 40 st. 1, 2). -/
  diseaseDanger : Bool
  /-- The inspector has ordered the measure of tač. 16. -/
  ordered : Bool
  /-- 'Napuštena' or 'izgubljena' (ZDŽ čl. 2 tač. f, k). -/
  abandonedOrLost : Bool
  /-- A case of ZDŽ čl. 14 st. 1. -/
  groundForEuthanasia : Bool
  deriving Repr, DecidableEq

/-- What is done with the animal. -/
inductive Conduct where
  | leaveIt
  /-- The hygiene service collects it and hands it to a shelter, where it is kept for the owner for eight days. -/
  | shelter
  /-- The hygiene service collects it and it is killed and destroyed at once. -/
  | destroy
  deriving Repr, DecidableEq

inductive Reading where
  /-- The stray is no longer at large. -/
  | result
  /-- The stray is destroyed (ZVF čl. 2 tač. 15 applied to a living animal). -/
  | destruction
  deriving Repr, DecidableEq

def zvf (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu", gazette := "Službene novine Federacije BiH 46/00", article }

def zdz (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja", gazette := "Službeni glasnik BiH 25/09, 9/18", article }

/-- ZVF čl. 40 st. 1 tač. 16 (quoted above). Conditions encoded: the disease or its direct danger, and the order. -/
def removal (r : Reading) : Norm Stray Conduct :=
  { source := zvf "čl. 40 st. 1 tač. 16"
    enacted := 20001110
    scope := fun s => s.diseaseDanger = true ∧ s.ordered = true
    deontic := .duty fun _ c => match r with
      | .result => c ≠ .leaveIt
      | .destruction => c = .destroy }

/-- ZDŽ čl. 29 st. 1 (quoted above): abandoned and lost animals go to a shelter. A ground for euthanasia is an exception (čl. 14 st. 1, čl. 27 st. 3). -/
def collection : Norm Stray Conduct :=
  { source := zdz "čl. 29 st. 1"
    enacted := 20090408
    scope := fun s => s.abandonedOrLost = true
    exceptions := [{ source := zdz "čl. 14 st. 1", holds := fun s => s.groundForEuthanasia = true }]
    deontic := .duty fun _ c => c = .shelter }

/-- ZDŽ čl. 28 st. 2 (quoted above): the animal found is kept so that the owner can claim it. -/
def ownersEightDays : Norm Stray Conduct :=
  { source := zdz "čl. 28 st. 2"
    enacted := 20090408
    scope := fun s => s.abandonedOrLost = true
    exceptions := [{ source := zdz "čl. 14 st. 1", holds := fun s => s.groundForEuthanasia = true }]
    deontic := .duty fun _ c => c ≠ .destroy }

/-- Taking the stray to a shelter honours the order and both rules of the state law, in every situation. -/
theorem no_collision (s : Stray) : ¬ Collide (removal .result) collection s ∧ ¬ Collide (removal .result) ownersEightDays s :=
  ⟨fun h => h.2.2 .shelter ⟨fun e => Conduct.noConfusion e, rfl⟩,
    fun h => h.2.2 .shelter ⟨fun e => Conduct.noConfusion e, fun e => Conduct.noConfusion e⟩⟩

/-- **The rejection.** -/
theorem not_genuine : ¬ GenuineConflict (removal .result) collection ∧ ¬ GenuineConflict (removal .result) ownersEightDays :=
  ⟨fun ⟨s, h, _⟩ => (no_collision s).1 h, fun ⟨s, h, _⟩ => (no_collision s).2 h⟩

/-- A healthy lost dog in an area threatened by rabies; the inspector has ordered the removal of strays. -/
def witness : Stray := { diseaseDanger := true, ordered := true, abandonedOrLost := true, groundForEuthanasia := false }

theorem state_rules_apply : collection.applies witness ∧ ownersEightDays.applies witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩⟩ <;> simp [collection, ownersEightDays, witness]

/-- Control, the reading not taken: were the stray to be destroyed, the order would collide with both rules. -/
theorem conflict_if_removal_means_destruction :
    GenuineConflict (removal .destruction) collection ∧ GenuineConflict (removal .destruction) ownersEightDays :=
  ⟨⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, state_rules_apply.1, fun _ h => Conduct.noConfusion (h.1.symm.trans h.2)⟩,
      unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩,
    ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, state_rules_apply.2, fun _ h => h.2 h.1⟩,
      unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩⟩

end BihLaw.Findings.Bih2859
