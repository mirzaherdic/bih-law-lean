import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2857: circus with animals: may be held with the canton's consent (FBiH Zakon o veterinarstvu čl. 29 st. 1) vs ban on keeping and using animals in circuses (state Zakon o zaštiti i dobrobiti životinja čl. 4 tač. cc)

Formalized in MH-2014. FBiH: Zakon o veterinarstvu (Službene novine Federacije BiH 46/00). State: Zakon o zaštiti i dobrobiti životinja
(Službeni glasnik BiH 25/09, 9/18).

* FBiH čl. 29 st. 1: 'Izložbe, sportska natjecanja i druge priredbe sa životinjama (putujući zoološki vrtovi, cirkusi i sl.), te trgovina … može se
  održavati samo na osnovu prethodne veterinarsko-zdravstvene saglasnosti kantonalnog ministarstva.'
* State čl. 4: 'Posebno je zabranjeno: … cc) držanje životinja u cirkusima, te njihovo korištenje u cirkusnim predstavama s drugim životinjama'.
  No exception. A legal person is fined 200 to 200.000 KM (čl. 42 st. 1 tač. b).

**The reading it rests on** (`Reading.permits`). Čl. 29 says on what basis a circus with animals may be held, and names circuses. Its penal provision calls
the consent a permit too: 'nema prethodne saglasnosti i dozvole kantonalnog ministarstva za održavanje … priredbi sa životinjama' (čl. 144 st. 1 tač. 8).
An inference: the consent is 'veterinarsko-zdravstvena'. If čl. 29 were only a health condition that says nothing on whether circuses are allowed, a
circus that keeps no animals honours both (`no_conflict_if_condition_only`).

**'S drugim životinjama'** may limit the use in shows; the keeping is banned without it. The witness has several animals in one show, so nothing turns on it.

**Priority.** Two legal orders (`unsettled_of_order_ne`); neither article yields to other laws. State čl. 25 st. 3 lets exhibitions ('izložbe') be held with
the entity's consent; it does not name circuses, and čl. 2 tač. t sets them apart from zoos.
-/

namespace BihLaw.Findings.Bih2857

/-- The kinds of event čl. 29 names. -/
inductive Kind where
  | exhibition
  | sportsCompetition
  | travellingZoo
  | circus
  deriving Repr, DecidableEq

/-- An event with animals planned in a canton of the Federation. -/
structure Event where
  kind : Kind
  /-- The cantonal ministry gave its prior veterinary-health consent. -/
  consent : Bool
  /-- Several animals appear together. -/
  severalAnimals : Bool
  deriving Repr, DecidableEq

/-- What the organiser does. -/
inductive Conduct where
  /-- Holds the event, keeping animals for it and using them in it. -/
  | holdWithAnimals
  /-- Does not hold it with animals. -/
  | withoutAnimals
  deriving Repr, DecidableEq

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu",
    gazette := "Službene novine Federacije BiH 46/00", article := "čl. 29 st. 1" }

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article := "čl. 4 tač. cc" }

/-- FBiH čl. 29 st. 1 (quoted above), read as a permission. Condition: the prior consent. -/
def mayHold : Norm Event Conduct :=
  { source := fbihSource
    scope := fun s => s.consent = true
    deontic := .permission fun _ _ => True }

/-- State čl. 4 tač. cc (quoted above). Condition: a circus. Compliant: no animals kept or used in it. -/
def circusBan : Norm Event Conduct :=
  { source := stateSource
    scope := fun s => s.kind = .circus
    deontic := .duty fun _ c => c = .withoutAnimals }

/-- A travelling circus with several animals in its show, which has the cantonal ministry's consent. -/
def witness : Event := { kind := .circus, consent := true, severalAnimals := true }

/-- In `witness` čl. 29 lets the circus hold its show with animals, and čl. 4 tač. cc of the state law forbids keeping them and using them in it. -/
theorem conflict : GenuineConflict mayHold circusBan :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .holdWithAnimals, trivial, fun h => Conduct.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- The reading not taken: čl. 29 only forbids an event with animals that has no consent. -/
def consentNeeded : Norm Event Conduct :=
  { source := fbihSource
    scope := fun _ => True
    deontic := .duty fun s c => c = .holdWithAnimals → s.consent = true }

/-- On that reading a circus without animals honours both laws. -/
theorem no_conflict_if_condition_only : ¬ GenuineConflict consentNeeded circusBan :=
  fun ⟨_, h, _⟩ => h.2.2 .withoutAnimals ⟨fun e => Conduct.noConfusion e, rfl⟩

/-- The other events of čl. 29 do not meet tač. cc. -/
theorem no_collision_other_event (s : Event) (h : s.kind ≠ .circus) : ¬ Collide mayHold circusBan s :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih2857
