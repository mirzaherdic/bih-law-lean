import BihLaw.Defeasible

/-!
# BIH-2100, cross-check (MH-1845)

Written from the claim and the text in `corpus/` alone. Porodični zakon Federacije Bosne i Hercegovine (Službene novine
Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19): čl. 271 st. 1 lets a child of 14 whom the court finds able to
understand take procedural acts independently as a party; čl. 72 st. 3 lets a minor file the action to establish
maternity or paternity if the minor acquired legal capacity before majority.

Readings, stated:

* **Filing the action is a 'parnična radnja'.** Čl. 271 st. 1 names no act it leaves out. The civil procedure law, which
  čl. 268 st. 2 applies, begins the procedure with the action (čl. 53 st. 1) and counts 'podnošenje ili povlačenje tužbe'
  among the 'radnje u postupku' (čl. 294 st. 1). The other reading (only acts in a lawsuit someone else began, for which
  'preuzimaju parnicu' in čl. 271 st. 3 can be cited) is `FilingRead.running`: nothing collides on it.
* **Čl. 72 st. 3 is a limit**: 'može … ako' after st. 2, which gives the action of a minor to others 'u njegovo ime'. If a
  minor without capacity could file too, st. 3 would say nothing. Read as a mere permission it collides with nothing
  (`no_conflict_if_no_limit`).
* **'Poslovna sposobnost' in čl. 72 st. 3 is the full one** of čl. 157 st. 1 and 3 (marriage before majority; a court
  decision for a parent over 16). The act calls what every minor of 14 has 'ograničena poslovna sposobnost' (st. 5).
-/

namespace BihLaw.Findings.Bih2100CrossCheck

open BihLaw

/-- What the dispute is about. -/
inductive Matter where
  /-- čl. 72 st. 1: 'radi utvrđivanja materinstva' -/
  | establishMaternity
  /-- čl. 72 st. 1: 'radi utvrđivanja … očinstva' -/
  | establishPaternity
  /-- another dispute that the family law governs (čl. 268 st. 1, 272 st. 2), as with which parent the child lives -/
  | otherFamily
  /-- a dispute the family law does not govern -/
  | outside
  deriving DecidableEq, Repr

/-- A person who wants to sue, being the child in the relation of parent and child or a person of limited capacity. -/
structure Claimant where
  /-- 'dijete' -/
  child : Bool
  /-- completed years ('navršilo 14 godina'; majority at 18, čl. 157 st. 2) -/
  age : Nat
  /-- 'steklo poslovnu sposobnost prije punoljetstva': by marriage or by court decision (čl. 157 st. 1, 3, 4) -/
  capacityBeforeMajority : Bool
  /-- 'osoba kojoj je ograničena poslovna sposobnost' (an adult, čl. 192 st. 2) -/
  capacityLimited : Bool
  matter : Matter
  deriving DecidableEq

/-- Who files the action. -/
inductive Filing where
  /-- the person, independently -/
  | self
  /-- the mother or the guardian 'u njegovo ime' (čl. 72 st. 2) -/
  | inTheirName
  /-- nobody -/
  | none
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Porodični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)"
    article := article }

/-- Čl. 271 st. 1: the court's finding on the person. -/
def able : OpenTerm Claimant :=
  { term := "za koje sud utvrdi da su sposobni shvatiti značenje i pravne posljedice svojih radnji"
    source := src "čl. 271 st. 1"
    decidedBy := "the court conducting the procedure"
    why := "a finding on the maturity of the person, for which the law gives no measure but the age of 14" }

/-- What 'parnične radnje' covers. -/
inductive FilingRead where
  /-- every procedural act, the action that begins the procedure included -/
  | every
  /-- only acts in a lawsuit already running -/
  | running
  deriving DecidableEq, Repr

/-- Čl. 271 st. 1: 'Dijete koje je navršilo 14 godina i osoba kojoj je ograničena poslovna sposobnost, za koje sud utvrdi
da su sposobni shvatiti značenje i pravne posljedice svojih radnji, mogu kao stranka ili učesnik u postupku samostalno
poduzimati parnične radnje.' Its Part governs the family disputes of čl. 268 st. 1. The child is a party in the disputes
of čl. 296. -/
def actsAlone (r : FilingRead) : Norm Claimant Filing :=
  { source := src "čl. 271 st. 1"
    enacted := 20050628
    scope := fun s => ((s.child = true ∧ 14 ≤ s.age) ∨ s.capacityLimited = true) ∧ s.matter ≠ .outside ∧ able.Holds s
    deontic := .permission fun _ c => r = .every ∧ c = .self }

/-- Čl. 72 st. 3: 'Maloljetno dijete može podnijeti tužbu iz stava 1. ovog člana ako je steklo poslovnu sposobnost prije
punoljetstva.' St. 1: 'Dijete može podići tužbu radi utvrđivanja materinstva i očinstva.' The rule is about every minor
child and that action; the capacity is what it asks for the minor's own filing. -/
def filingLimit : Norm Claimant Filing :=
  { source := src "čl. 72 st. 3"
    enacted := 20050628
    scope := fun s => s.child = true ∧ s.age < 18 ∧ (s.matter = .establishMaternity ∨ s.matter = .establishPaternity)
    deontic := .duty fun s c => c = .self → s.capacityBeforeMajority = true }

/-- A child of 15, unmarried and no parent, who wants to sue to establish paternity. -/
def witness : Claimant :=
  { child := true, age := 15, capacityBeforeMajority := false, capacityLimited := false, matter := .establishPaternity }

/-- The same child in a dispute on with which parent the child lives: only čl. 271 speaks. -/
def otherDispute : Claimant := { witness with matter := .otherFamily }

/-- A child of 12: only čl. 72 st. 3 speaks. -/
def younger : Claimant := { witness with age := 12 }

/-- Every minor without capacity whom both articles govern is a case of the collision, for maternity as for paternity. -/
theorem collide {s : Claimant} (ha : (actsAlone .every).scope s) (hb : filingLimit.scope s)
    (hc : s.capacityBeforeMajority = false) : Collide (actsAlone .every) filingLimit s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    .self, ⟨rfl, rfl⟩, fun h => by rw [h rfl] at hc; cases hc⟩

/-- Neither article is the special one: čl. 271 reaches the other family disputes, čl. 72 st. 3 the children under 14. -/
theorem unsettled (h : able.Holds otherDispute) :
    ¬ Settled (actsAlone .every) filingLimit ∧ ¬ Settled filingLimit (actsAlone .every) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := otherDispute) ⟨Or.inl ⟨rfl, by decide⟩, by decide, h⟩
      (fun hb => by rcases hb.2.2 with h | h <;> cases h))
    (not_moreSpecific_of (t := younger) ⟨rfl, by decide, Or.inr rfl⟩
      (fun ha => by rcases ha.1 with h | h
                    · exact absurd h.2 (by decide)
                    · cases h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **Witness** `witness`: the child has turned 14, so if the court finds the child able to understand (open term),
čl. 271 st. 1 lets the child take procedural acts, the action included, alone; the child is a minor who has not acquired
legal capacity, so čl. 72 st. 3 does not let the child file this very action. -/
theorem conflict (h : Determined [able] witness) (h' : Determined [able] otherDispute) :
    GenuineConflict (actsAlone .every) filingLimit :=
  ⟨witness, collide ⟨Or.inl ⟨rfl, by decide⟩, by decide, h _ (by simp)⟩ ⟨rfl, by decide, Or.inr rfl⟩ rfl,
    unsettled (h' _ (by simp))⟩

/-- Control: if 'parnične radnje' are only those in a lawsuit already running, nothing collides. -/
theorem no_conflict_if_running : ¬ GenuineConflict (actsAlone .running) filingLimit := by
  intro ⟨_, ⟨_, _, _, h, _⟩, _⟩
  cases h.1

/-- Čl. 72 st. 3 read as a permission only, which says nothing of the other minors. -/
def filingPermission : Norm Claimant Filing :=
  { filingLimit with
    scope := fun s => filingLimit.scope s ∧ s.capacityBeforeMajority = true
    deontic := .permission fun _ c => c = .self }

/-- Control: on that reading nothing collides either. -/
theorem no_conflict_if_no_limit (r : FilingRead) : ¬ GenuineConflict (actsAlone r) filingPermission :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h

/-- Control: a minor who acquired capacity (by marriage, or as a parent over 16) may file under both articles. -/
theorem no_collision_with_capacity {s : Claimant} (hc : s.capacityBeforeMajority = true) (r : FilingRead) :
    ¬ Collide (actsAlone r) filingLimit s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => hc

end BihLaw.Findings.Bih2100CrossCheck
