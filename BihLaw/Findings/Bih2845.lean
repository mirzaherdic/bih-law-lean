import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2845: fine on a legal person that keeps an animal, for an act contrary to čl. 4: 30 to 10.000 KM (čl. 41 tač. b) vs 200 to 200.000 KM (čl. 42 st. 1 tač. b)

State Zakon o zaštiti i dobrobiti životinja (Službeni glasnik BiH 25/09, 9/18; 9/18 changed only čl. 9 and 43). Formalized in MH-2011.

* Čl. 41: 'Novčanom kaznom u iznosu od 30,00 KM do 10.000,00 KM kaznit će se za prekršaj imalac životinje ako: … b) obavlja radnje u
  suprotnosti s članom 4. ovog zakona'.
* Čl. 42 st. 1: 'Novčanom kaznom u iznosu od 200,00 KM do 200.000,00 KM kaznit će se za prekršaj pravno lice ako: … b) obavlja radnje u
  suprotnosti s članom 4. ovog zakona'.
* Čl. 2 tač. e: 'imalac ili vlasnik životinje je fizičko ili pravno lice koje je vlasnik životinje, ili bilo koje drugo lice koje je stalno
  ili povremeno: 1) vlasnik životinje; 2) odgovorno ili zaduženo za životinju; …'.

Modelling choices.
* Situation: a person did an act that čl. 4 forbids. Conduct: the fine imposed on that person, in KM.
* As in BIH-0096, one range is written as the permission to impose any amount in it and the other as the duty to stay within it: two
  duties would meet from 200 to 10.000 KM.
* One misdemeanour: both points punish the breach of the same article by the same act of the same person, so čl. 21 of the state Zakon o
  prekršajima ('više prekršaja') has nothing to join. If there were two, nothing would collide (`no_collision_if_two`).
* The conditions cross: an individual who keeps an animal, and a legal person that keeps none (an organiser of fights with the animals of
  others).

What the result rests on.
* The definition puts legal persons under čl. 41, and only čl. 41 fines breaches of čl. 5 and 24, duties that farms and zoos owe. Against
  that, its range is the one čl. 19 st. 2 and 3 of the Zakon o prekršajima allow for a natural person (30 to 10.000 KM), and čl. 42 fines legal
  persons by name. If čl. 41 speaks of individuals only, or gives way to čl. 42 for legal persons, nothing collides
  (`no_conflict_if_individuals_only`, `no_conflict_if_42_excepts`).
* *Lex specialis* turns on the group compared. Among keepers alone čl. 42 is narrower (`settled_among_keepers`), among legal persons
  alone čl. 41 is (`settled_among_legal_persons`); each article as written crosses with the other.
-/

namespace BihLaw.Findings.Bih2845

/-- A person whose act is to be punished. -/
structure Offender where
  /-- A legal person; otherwise an individual. -/
  legalPerson : Bool
  /-- Owner of, or responsible for, the animal (čl. 2 tač. e). -/
  keeper : Bool
  /-- The act is one čl. 4 forbids. -/
  against4 : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def zdz (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article }

/-- Čl. 42 st. 1 tač. b (quoted above). Conditions: a legal person, an act contrary to čl. 4. Allowed: any fine from 200 to 200.000 KM. -/
def range42 : Norm Offender FineKM :=
  { source := zdz "čl. 42 st. 1 tač. b"
    enacted := 20090408
    scope := fun s => s.legalPerson = true ∧ s.against4 = true
    deontic := .permission fun _ c => 200 ≤ c ∧ c ≤ 200000 }

/-- Čl. 41 tač. b with čl. 2 tač. e (quoted above). Conditions: the keeper, an individual or a legal person, and an act contrary to čl. 4.
Compliant: a fine from 30 to 10.000 KM. -/
def range41 : Norm Offender FineKM :=
  { source := zdz "čl. 41 tač. b, čl. 2 tač. e"
    enacted := 20090408
    scope := fun s => s.keeper = true ∧ s.against4 = true
    deontic := .duty fun _ c => 30 ≤ c ∧ c ≤ 10000 }

/-- Witness: a company stages fights with the dogs it owns (čl. 4 tač. f). -/
def witness : Offender := { legalPerson := true, keeper := true, against4 := true }

/-- An individual who does so with their own dogs: čl. 41 only. -/
def individual : Offender := { witness with legalPerson := false }

/-- A company that stages fights with dogs of others, for which it is not responsible: čl. 42 only. -/
def organiser : Offender := { witness with keeper := false }

theorem collide : Collide range42 range41 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨50000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- The witness in words: a company stages fights with dogs it owns. As a legal person it may be fined 50.000 KM (čl. 42 st. 1 tač. b); as the
owner of the animals it may be fined at most 10.000 KM for the same act (čl. 41 tač. b). The amount lies above a ceiling, so mitigating
circumstances do not matter. One act, no clause, and the conditions cross. -/
theorem conflict : GenuineConflict range42 range41 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := organiser) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := individual) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Čl. 41, were 'imalac životinje' there an individual only. -/
def range41Individuals : Norm Offender FineKM :=
  { range41 with scope := fun s => s.keeper = true ∧ s.against4 = true ∧ s.legalPerson = false }

theorem no_conflict_if_individuals_only : ¬ GenuineConflict range42 range41Individuals := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact Bool.noConfusion (ha.1.1.symm.trans hb.1.2.2)

/-- Čl. 41, were čl. 42 st. 1 to take legal persons out of it for the acts both articles list. -/
def range41Yielding : Norm Offender FineKM :=
  { range41 with exceptions := [{ source := zdz "čl. 42 st. 1", holds := fun s => s.legalPerson = true }] }

theorem no_conflict_if_42_excepts : ¬ GenuineConflict range42 range41Yielding := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact hb.2 _ (List.mem_singleton.2 rfl) ha.1.1

/-- The two ranges compared for keepers alone. -/
def range42Keepers : Norm Offender FineKM :=
  { range42 with scope := fun s => s.legalPerson = true ∧ s.keeper = true ∧ s.against4 = true }

theorem settled_among_keepers : Settled range42Keepers range41 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨individual, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two ranges compared for legal persons alone. -/
def range41LegalPersons : Norm Offender FineKM :=
  { range41 with scope := fun s => s.legalPerson = true ∧ s.keeper = true ∧ s.against4 = true }

theorem settled_among_legal_persons : Settled range41LegalPersons range42 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2⟩, ⟨organiser, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Which article a fine is fixed under, were they two misdemeanours (state Zakon o prekršajima čl. 21 st. 1: 'novčana kazna bit će utvrđena
za svaki pojedini prekršaj'). -/
inductive Offence where
  | under41
  | under42
  deriving DecidableEq, Repr

structure Fixing where
  offence : Offence
  amount : FineKM
  deriving DecidableEq, Repr

def range42IfTwo : Norm Offender Fixing :=
  { source := range42.source
    enacted := range42.enacted
    scope := range42.scope
    deontic := .permission fun _ f => f.offence = .under42 ∧ 200 ≤ f.amount ∧ f.amount ≤ 200000 }

def range41IfTwo : Norm Offender Fixing :=
  { source := range41.source
    enacted := range41.enacted
    scope := range41.scope
    deontic := .duty fun _ f => f.offence = .under41 → 30 ≤ f.amount ∧ f.amount ≤ 10000 }

theorem no_collision_if_two (s : Offender) : ¬ Collide range42IfTwo range41IfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Offence.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2845
