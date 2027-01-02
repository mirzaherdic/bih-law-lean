import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2860 (rejected): dogs and cats loose in a hunting ground: the user must remove them (FBiH Zakon o lovstvu čl. 22 st. 2, čl. 23 st. 3) vs collection by the hygiene service for a shelter and killing only in listed cases (state Zakon o zaštiti i dobrobiti životinja čl. 29 st. 1, čl. 14 st. 1)

Formalized in MH-2014. FBiH: Zakon o lovstvu (Službene novine Federacije BiH 4/06, 8/10, 81/14). State: Zakon o zaštiti i dobrobiti životinja
(Službeni glasnik BiH 25/09, 9/18).

* FBiH čl. 22 st. 2: 'Korisnik lovišta dužan je uklanjati pse i mačke koji se kreću bez kontrole po lovištu na udaljenosti većoj od 300 m od naseljenih objekata.'
* FBiH čl. 23 st. 3: 'Korisnik lovišta ima pravo i dužnost u lovištu ukloniti pse i mačke koji se kreću lovištem protivno odredbi stava 2. ovog člana bez nadoknade
  vlasniku psa ili mačke.'
* State čl. 29 st. 1: 'Napuštene i izgubljene životinje skupljaju zaposleni u higijenskom servisu … i predaju ih u skloništa za životinje.'
* State čl. 14 st. 1: 'Eutanazija životinja može se provesti ako: …' (incurable, very old, sick, dangerous, in agony); čl. 15 st. 1: only a veterinarian may kill.

**Reading.** 'Ukloniti' names a result, a hunting ground without the animal, and no means. The user who has the hygiene service collect it reaches that result, and the animal goes
to a shelter as the state law wants. Signs: the FBiH veterinary law calls the work of the hygiene service itself 'uklanjanje životinja, pasa lutalica' (46/00, čl. 2
tač. 20); the hunting law writes 'odstrjel' where it means shooting (čl. 14 st. 4, čl. 19, čl. 54) and uses 'ukloniti' for waste too (čl. 28 st. 2). The user is a legal
person (čl. 2 st. 4), and such persons may found a hygiene service (state čl. 2 tač. d, čl. 29 st. 4). An inference from the words, no clause.
The 'pravo' of čl. 23 st. 3 goes as far as the duty beside it: it lets the user have the animal removed and names no means the state law forbids. 'Bez nadoknade vlasniku' settles who bears the
loss, also of a dog not claimed from the shelter within eight days (state čl. 28 st. 2).

**The reading not taken**: 'ukloniti' means to kill. Then the duties collide for a healthy lost dog (`conflict_if_removal_means_killing`), unless state čl. 13 tač. a, which lets vertebrates be killed for
the natural balance under the hunting law, covered dogs.
-/

namespace BihLaw.Findings.Bih2860

/-- A dog or a cat in a hunting ground in the Federation. -/
structure Stray where
  /-- It moves without control, more than 300 m from inhabited buildings (or from its owner's dwelling or the herd). -/
  looseBeyond300 : Bool
  /-- 'napuštena' or 'izgubljena' (state čl. 2 tač. f, k). -/
  abandonedOrLost : Bool
  /-- One of the cases of state čl. 14 st. 1. -/
  groundForEuthanasia : Bool
  deriving Repr, DecidableEq

/-- What the user of the hunting ground does. -/
inductive Conduct where
  | leaveIt
  /-- Has the hygiene service collect it and hand it to a shelter. -/
  | hygieneService
  /-- Catches it with its own people and keeps or gives it away. -/
  | ownPeople
  | shoot
  deriving Repr, DecidableEq

inductive Reading where
  /-- The animal is no longer in the hunting ground, by whatever means. -/
  | result
  /-- The animal is killed. -/
  | killing
  deriving Repr, DecidableEq

def huntingSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu",
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article }

/-- FBiH čl. 22 st. 2 and the duty of čl. 23 st. 3 (quoted above). -/
def mustRemove (r : Reading) : Norm Stray Conduct :=
  { source := huntingSource "čl. 22 st. 2, čl. 23 st. 3"
    scope := fun s => s.looseBeyond300 = true
    deontic := .duty fun _ c => match r with
      | .result => c ≠ .leaveIt
      | .killing => c = .shoot }

/-- State čl. 29 st. 1 (quoted above), read strictly: abandoned and lost animals go to a shelter through the hygiene service, and in no other way. -/
def collectForShelter : Norm Stray Conduct :=
  { source := stateSource "čl. 29 st. 1"
    scope := fun s => s.abandonedOrLost = true
    deontic := .duty fun _ c => c = .hygieneService }

/-- State čl. 14 st. 1 with čl. 15 st. 1 (quoted above): without a listed ground the animal is not killed, and the user does not shoot it. -/
def noKilling : Norm Stray Conduct :=
  { source := stateSource "čl. 14 st. 1"
    scope := fun s => s.groundForEuthanasia = false
    deontic := .duty fun _ c => c ≠ .shoot }

/-- Having the hygiene service collect the animal honours the hunting law and both state rules, in every situation. -/
theorem one_conduct_honours_all (s : Stray) :
    Deontic.Clash (mustRemove .result).deontic collectForShelter.deontic s = False ∧
      Deontic.Clash (mustRemove .result).deontic noKilling.deontic s = False :=
  ⟨eq_false fun h => h .hygieneService ⟨fun e => Conduct.noConfusion e, rfl⟩,
   eq_false fun h => h .hygieneService ⟨fun e => Conduct.noConfusion e, fun e => Conduct.noConfusion e⟩⟩

/-- So the duty to remove conflicts with neither. -/
theorem not_genuine : ¬ GenuineConflict (mustRemove .result) collectForShelter ∧ ¬ GenuineConflict (mustRemove .result) noKilling :=
  ⟨fun ⟨s, h, _⟩ => (one_conduct_honours_all s).1 ▸ h.2.2, fun ⟨s, h, _⟩ => (one_conduct_honours_all s).2 ▸ h.2.2⟩

/-- A healthy lost dog, 500 m from the nearest house. -/
def witness : Stray := { looseBeyond300 := true, abandonedOrLost := true, groundForEuthanasia := false }

/-- Control: if 'ukloniti' meant to kill, the duty would collide with both state rules. -/
theorem conflict_if_removal_means_killing :
    GenuineConflict (mustRemove .killing) collectForShelter ∧ GenuineConflict (mustRemove .killing) noKilling :=
  ⟨⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, fun _ h => Conduct.noConfusion (h.1.symm.trans h.2)⟩,
      unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩,
    ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, fun _ h => h.2 h.1⟩,
      unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩⟩

end BihLaw.Findings.Bih2860
