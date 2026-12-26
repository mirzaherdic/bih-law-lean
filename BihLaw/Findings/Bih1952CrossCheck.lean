import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1952, cross-check (MH-1752)

Second formalization, written without reading `BihLaw.Findings.Bih1952` or the finding's explanation (`docs/method/cross-check.md`), from the
claim in MH-1752 and the text in `corpus/fbih/zakon-o-drzavljanstvu-federacije-bosne-i-hercegovine/` (34/16).

**The texts.**

* Čl. 25 st. 1: 'Državljanstvo Federacije prestaje danom uručenja (dostave) rješenja o prestanku državljanstva Federacije licu na koje se
  rješenje odnosi.' St. 2: where the person's residence is unknown or cannot be established, on the day the decision is published.
* Čl. 36 st. 1: '… rješenja o prestanku državljanstva Federacije prema čl. 20. i 21. ovog zakona moraju se dostaviti Ministarstvu civilnih poslova
  u roku 21 dan od dana donošenja rješenja. Ta rješenja stupaju na snagu 60 dana nakon što se dostave Ministarstvu civilnih poslova.' St. 2: a
  decision the Ministry finds contrary to the law of BiH goes back to the Federal Ministry.
* Čl. 39 st. 4: the end of citizenship by release (čl. 16 tač. b) is entered 'kada se rješenje o prestanku državljanstva uruči (dostavi) stranci
  prema članu 25. ovog zakona'.

**Readings.**

* *What čl. 36 says of the day citizenship ends.* A decision that has not entered into force has no effect, so citizenship cannot have ended
  under it. This is an inference from 'stupaju na snagu'; it fits st. 2, whose review would come too late otherwise.
* *Nothing makes the Ministry wait with the service.* Neither the act nor the rulebook (85/16) čl. 69 and 70 on release does; the rulebook orders
  service after the entry into force only for decisions on acquisition (čl. 60 st. 2). Served later, the decision meets both articles
  (`no_collision_if_served_later`): the collision is of the decisions served earlier.
* *Priority.* No clause orders the articles. Čl. 25 st. 1 covers every ground and only served decisions; čl. 36 st. 1 covers release only, served or
  not, also where the residence is unknown. The conditions cross. If only served decisions are looked at, čl. 36 is the narrower one
  (`settled_if_only_served`), but čl. 39 st. 4 answers that: it names release and sends it to čl. 25. So the act itself does not
  read čl. 36 as taking release out of čl. 25 (`conflict_release`: čl. 25 as čl. 39 st. 4 applies it to release).
-/

namespace BihLaw.Findings.Bih1952CrossCheck

open BihLaw

/-- The ground on which the decision ends citizenship (čl. 16, 18, 20, 21, 23, 24). -/
inductive Ground where
  | renunciation
  /-- čl. 20 -/
  | release
  /-- čl. 21 -/
  | releaseOfChild
  | deprivation
  | agreement
  deriving DecidableEq

def Ground.IsRelease (g : Ground) : Prop := g = .release ∨ g = .releaseOfChild

/-- A decision ending citizenship. Days are counted from any fixed day. -/
structure Decision where
  ground : Ground
  /-- the day it was served on the person -/
  served : Option Nat
  /-- the day it was delivered to the Ministry of Civil Affairs -/
  toMinistry : Option Nat
  /-- the residence is unknown or cannot be established (čl. 25 st. 2) -/
  residenceUnknown : Bool
  /-- the Ministry found it contrary to the law of BiH and returned it (čl. 36 st. 2) -/
  returned : Bool

/-- The day from which the authorities treat the citizenship as ended. -/
abbrev EndDay := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def endsWhenServed (d : Decision) (c : EndDay) : Prop := d.served = some c

/-- čl. 25 st. 1. Conditions: a decision ending citizenship on any ground, served on the person; not the case of st. 2. -/
def service : Norm Decision EndDay :=
  { source := src "čl. 25 st. 1"
    scope := fun d => d.served.isSome = true ∧ d.residenceUnknown = false
    deontic := .duty endsWhenServed }

/-- čl. 36 st. 2: a returned decision is considered again and does not enter into force by the lapse of the 60 days. -/
def returnedCase : Exception Decision :=
  { source := src "čl. 36 st. 2", holds := fun d => d.returned = true }

/-- čl. 36 st. 1. Conditions: a decision under čl. 20 or 21, delivered to the Ministry. It is in force 60 days after that, not before. -/
def entryIntoForce : Norm Decision EndDay :=
  { source := src "čl. 36 st. 1"
    scope := fun d => d.ground.IsRelease ∧ d.toMinistry.isSome = true
    exceptions := [returnedCase]
    deontic := .duty fun d c => ∀ m, d.toMinistry = some m → m + 60 ≤ c }

/-- An adult resident of the Federation is released; the decision reaches the Ministry on day 5 and the person on day 10. -/
def witness : Decision := ⟨.release, some 10, some 5, false, false⟩

theorem not_returned {d : Decision} (h : d.returned = false) : ∀ e ∈ entryIntoForce.exceptions, ¬ e.holds d := by
  intro e he hh
  cases List.mem_singleton.mp he
  have hh : d.returned = true := hh
  rw [h] at hh
  cases hh

theorem clash : ∀ c : EndDay, ¬ (endsWhenServed witness c ∧ ∀ m, witness.toMinistry = some m → m + 60 ≤ c) := by
  intro c ⟨h, h'⟩
  have h1 : some 10 = some c := h
  have h2 := h' 5 rfl
  injection h1 with h1
  rw [← h1] at h2
  exact absurd h2 (by decide)

/-- The witness is a served decision, so citizenship ends on day 10 (čl. 25 st. 1). It is a release delivered to the Ministry on day 5, so it is
not in force before day 65 (čl. 36 st. 1). No day meets both. -/
theorem conflict : GenuineConflict service entryIntoForce :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨Or.inl rfl, rfl⟩, not_returned rfl⟩, clash⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.renunciation, some 10, none, false, false⟩) ⟨rfl, rfl⟩ (by intro h; cases h.2))
      (not_moreSpecific_of (t := ⟨.release, none, some 5, false, false⟩) ⟨Or.inl rfl, rfl⟩ (by intro h; cases h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 25 st. 1 as čl. 39 st. 4 applies it to release: 'kada se rješenje … uruči (dostavi) stranci prema članu 25.' Here only decisions
delivered to the Ministry are looked at, so that neither norm is narrower for a reason the articles do not give. -/
def releaseServed : Norm Decision EndDay :=
  { source := src "čl. 39 st. 4, čl. 25 st. 1"
    scope := fun d => d.ground.IsRelease ∧ d.toMinistry.isSome = true ∧ d.served.isSome = true
    deontic := .duty endsWhenServed }

/-- čl. 36 st. 1 for the same decisions. -/
def releaseInForce : Norm Decision EndDay :=
  { entryIntoForce with scope := fun d => d.ground.IsRelease ∧ d.toMinistry.isSome = true ∧ d.served.isSome = true }

/-- With release alone compared, the conditions are equal and nothing orders the articles. -/
theorem conflict_release : GenuineConflict releaseServed releaseInForce :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, ⟨⟨Or.inl rfl, rfl, rfl⟩, not_returned rfl⟩, clash⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other reading: among served decisions of persons with a known residence, čl. 36 is strictly narrower and would prevail. Čl. 39 st. 4
speaks against it. -/
theorem settled_if_only_served :
    Settled
      { entryIntoForce with
        scope := fun d => d.ground.IsRelease ∧ d.toMinistry.isSome = true ∧ d.served.isSome = true ∧ d.residenceUnknown = false }
      service :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2, ⟨.renunciation, some 10, none, false, false⟩, ⟨rfl, rfl⟩, by intro h; cases h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: a decision served once the 60 days have passed meets both articles. -/
theorem no_collision_if_served_later (d : Decision) (s m : Nat) (hs : d.served = some s) (hm : d.toMinistry = some m)
    (h : m + 60 ≤ s) : ¬ Collide service entryIntoForce d :=
  fun hc => hc.2.2 s ⟨hs, by intro m' hm'; rw [hm] at hm'; injection hm' with e; omega⟩

/-- Control: čl. 36 does not reach a renunciation. -/
theorem no_collision_renunciation (d : Decision) (h : d.ground = .renunciation) : ¬ Collide service entryIntoForce d := by
  intro hc
  rcases hc.2.1.1.1 with h' | h' <;> rw [h] at h' <;> cases h'

end BihLaw.Findings.Bih1952CrossCheck
