import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2847 (rejected): who lays down the conditions for zoos: the Veterinary Office (čl. 25 st. 4) vs the ministry on its proposal (čl. 40 tač. f)

State Zakon o zaštiti i dobrobiti životinja (Službeni glasnik BiH 25/09, 9/18). Formalized in MH-2011.

* Čl. 25 st. 4: 'Uslove za osnivanje i rad zoološkog vrta, te uslove za održavanje izložbi životinja propisuje Ured.'
* Čl. 40: 'Nadležno ministarstvo, na prijedlog Ureda, donosi sljedeće podzakonske akte: … f) Odluku o uslovima i načinu držanja životinja u
  zoološkim vrtovima i prodavnicama kućnih ljubimaca'.
* Čl. 24 lists what 'Imaoci životinja u zoološkim vrtovima' must provide for the animals (space, food, care); čl. 25 st. 1: 'Zoološki vrt može se
  osnovati ako su pored općih uslova ispunjeni i uslovi iz člana 24.'

**Why there is no genuine conflict.** Situation: a matter of zoos, exhibitions or pet shops is to be regulated. Conduct: who adopts the rule.
* Two subjects (`Reading.apart`): the founding and work of the zoo as an institution (čl. 25), and the keeping of the animals (čl. 24, čl. 40
  tač. f). No matter is under both.
* One subject (`Reading.keepingIsWork`): keeping animals is part of the work of a zoo, and a condition of its founding (čl. 25 st. 1). Then
  the ministry's rule on keeping is strictly narrower than the Office's on everything about zoos, and prevails in the one act (`settled`).

Both are inferences. Control: tač. f also names pet shops. Compared whole with them it crosses with čl. 25 st. 4, and on the second reading the
conflict would be genuine (`conflict_if_compared_whole`). Not taken: zoos and pet shops are different facilities, regulated apart (čl. 9 st. 7
and čl. 40 tač. m for the shops), so the two are compared one by one.
-/

namespace BihLaw.Findings.Bih2847

/-- The matter to be regulated. -/
inductive Matter where
  /-- Founding of the zoo and its work apart from the keeping of animals. -/
  | foundingAndWork
  | keepingInZoo
  | exhibition
  | keepingInPetShop
  deriving Repr, DecidableEq

inductive Adopter where
  | office
  | ministry
  deriving Repr, DecidableEq

/-- Whether the 'rad' of a zoo (čl. 25 st. 4) includes the keeping of its animals. -/
inductive Reading where
  | apart
  | keepingIsWork
  deriving Repr, DecidableEq

def zdz (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article }

/-- Čl. 25 st. 4 (quoted above). Conditions: founding and work of a zoo (with the keeping, on the second reading) or an exhibition.
Compliant: the Office adopts. -/
def officePrescribes (r : Reading) : Norm Matter Adopter :=
  { source := zdz "čl. 25 st. 4"
    enacted := 20090408
    scope := fun m => m = .foundingAndWork ∨ m = .exhibition ∨ (m = .keepingInZoo ∧ r = .keepingIsWork)
    deontic := .duty fun _ a => a = .office }

/-- Čl. 40 tač. f (quoted above), as to zoos. Condition: the keeping of animals in a zoo. Compliant: the ministry adopts. -/
def ministryDecides : Norm Matter Adopter :=
  { source := zdz "čl. 40 tač. f"
    enacted := 20090408
    scope := fun m => m = .keepingInZoo
    deontic := .duty fun _ a => a = .ministry }

theorem no_collision_apart (m : Matter) : ¬ Collide ministryDecides (officePrescribes .apart) m := by
  intro ⟨ha, hb, _⟩
  rcases hb.1 with h | h | h
  · exact Matter.noConfusion (ha.1.symm.trans h)
  · exact Matter.noConfusion (ha.1.symm.trans h)
  · exact Reading.noConfusion h.2

/-- On the second reading the two do collide … -/
theorem collide_keeping_is_work : Collide ministryDecides (officePrescribes .keepingIsWork) .keepingInZoo := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr ⟨rfl, rfl⟩)), ?_⟩
  intro _ ⟨h1, h2⟩
  exact Adopter.noConfusion (h1.symm.trans h2)

/-- … and čl. 40 tač. f, the narrower rule, prevails. -/
theorem settled : Settled ministryDecides (officePrescribes .keepingIsWork) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr (Or.inr ⟨h, rfl⟩), ⟨.foundingAndWork, Or.inl rfl, fun h => Matter.noConfusion h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On either reading there is no genuine conflict. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict ministryDecides (officePrescribes r) := by
  intro ⟨m, h⟩
  cases r with
  | apart => exact no_collision_apart m h.1
  | keepingIsWork => exact not_genuine_of_settled (Or.inl settled) h

/-! ## Control -/

/-- Čl. 40 tač. f compared whole, zoos and pet shops together. -/
def ministryWhole : Norm Matter Adopter :=
  { ministryDecides with scope := fun m => m = .keepingInZoo ∨ m = .keepingInPetShop }

theorem conflict_if_compared_whole : GenuineConflict ministryWhole (officePrescribes .keepingIsWork) := by
  refine ⟨.keepingInZoo, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl),
    Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr ⟨rfl, rfl⟩)), ?_⟩, ?_⟩
  · intro _ ⟨h1, h2⟩
    exact Adopter.noConfusion (h1.symm.trans h2)
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := .keepingInPetShop) (Or.inr rfl) ?_)
      (not_moreSpecific_of (t := .foundingAndWork) (Or.inl rfl) ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      rcases h with h | h | h
      · exact Matter.noConfusion h
      · exact Matter.noConfusion h
      · exact Matter.noConfusion h.1
    · intro h
      rcases h with h | h
      · exact Matter.noConfusion h
      · exact Matter.noConfusion h

end BihLaw.Findings.Bih2847
