import BihLaw.Findings.Bih3756

/-!
# BIH-3797: no peaceful assembly in a national or nature park unless it promotes nature protection or marks a historic date (RS Zakon o javnom okupljanju čl. 12 tač. v, čl. 13 st. 1 tač. v) vs assembly may be limited only to protect the safety of people and property (Ustav Republike Srpske čl. 30)

Formalized in MH-2658. BIH-3798 uses the types and the ban of this module.

**The law** (Službeni glasnik Republike Srpske 118/08):
* čl. 12: 'Izuzev prostora određenog aktom grada, odnosno opštine iz člana 3. stav 3. ovog zakona, mirno okupljanje ne može se održavati: … v) u nacionalnim parkovima i zaštićenim parkovima prirode, osim mirnih okupljanja koja imaju za cilj popularizaciju
  zaštite prirode i čovjekove okoline, kao i obilježavanje značajnih istorijskih datuma'. The places a town or municipality has set aside are written as an `Exception`.
* čl. 13 st. 1: 'Nadležni organ će rješenjem zabraniti održavanje mirnog okupljanja, ako: … v) je prijavljen na prostorima na kojima se u skladu sa ovim zakonom ne može održavati'. Čl. 31 st. 1 tač. b and čl. 32 fine the organiser who holds it there.
* Neither asks for a danger; danger to people and property is a separate ground (čl. 13 st. 1 tač. d). Čl. 12 names a danger or an obstruction where it means one (tač. a, g, d), and tač. v does not.

**The Constitution**, čl. 30: st. 1 'Građani imaju pravo na mirno okupljanje i javni protest.' St. 2 'Sloboda okupljanja može se zakonom ograničiti samo radi zaštite bezbjednosti ljudi i imovine.' St. 2 speaks to the legislator, but rights are exercised
directly on the basis of the Constitution (čl. 49 st. 1) and may not be limited (čl. 48 st. 1), so a limit for another end leaves the right of st. 1 standing. Čl. 49 st. 4 gives čl. 30 to everyone, not to citizens alone.

**Readings of st. 2** (`Reading`):
* `.safetyOnly`, the theorem's: the limit counts only where the assembly endangers the safety of people or property. That the park ban is not such a limit in a general form shows in its own exceptions: the same number of people may meet at the same place and
  hour for another purpose (`other_purposes_may`), and purpose says nothing about safety.
* `.widerAims`: other aims are enough, as the longer list of čl. 11 st. 2 of the European Convention (through čl. 49 st. 5 and 6) or the protection of the environment (Constitution čl. 35, 64). Then nothing collides (`no_collision_if_wider_aims`). Not taken:
  st. 2 says 'samo'; the Convention does not take away what the Constitution gives beyond it (Convention čl. 53, Constitution čl. 49 st. 3; decided so in MH-2479); čl. 35 and 64 name no limit on assembly.
* `.parkIsProperty`: the park is 'imovina' whose safety the ban protects. Then nothing collides either (`no_collision_if_park_is_property`). Not taken: the exceptions by purpose do not fit it, and an assembly on a car park endangers no thing.
These are inferences.

**Priority**: čl. 108 st. 1, 'Zakoni … moraju biti u saglasnosti sa Ustavom.' The Constitution is the norm to apply (`constitution_prevails`), which does not cure the law. The law stays in force until the Constitutional Court decides (čl. 120 st. 5).
-/

namespace BihLaw.Findings.Bih3797

open Bih3756 (ustavSource unsettled prevails)

inductive Place where
  | naturePark
  | nationalPark
  | elsewhere
  deriving Repr, DecidableEq

/-- What the assembly is for ('cilj'). -/
inductive Purpose where
  /-- 'popularizacija zaštite prirode i čovjekove okoline' -/
  | natureProtection
  /-- 'obilježavanje značajnih istorijskih datuma' -/
  | historicDate
  | other
  deriving Repr, DecidableEq

/-- An assembly reported to the police, in time and in due form. -/
structure Assembly where
  /-- 'mirno okupljanje' -/
  peaceful : Bool
  place : Place
  purpose : Purpose
  /-- on a place set aside by an act of the town or municipality (čl. 3 st. 3) -/
  municipalPlace : Bool
  /-- the assembly endangers the safety of people or property -/
  danger : Bool
  /-- a political activity of foreigners (European Convention čl. 16; used by BIH-3798) -/
  foreignPolitical : Bool
  deriving Repr

/-- Whether the assembly is held. -/
abbrev Held := Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju", gazette := "Službeni glasnik Republike Srpske 118/08", article }

/-- Čl. 12 tač. v with čl. 13 st. 1 tač. v (quoted above). Conditions: a peaceful assembly in a national park or a protected nature park, whose aim is neither the promotion of nature protection nor the marking of an important historic date.
Exception: a place set aside by the municipality. Compliant: the assembly is not held; the organiser may not hold it and the police ban it. -/
def ban : Norm Assembly Held :=
  { source := lawSource "čl. 12 tač. v, čl. 13 st. 1 tač. v"
    enacted := 20081224
    scope := fun s => s.peaceful = true ∧ (s.place = .naturePark ∨ s.place = .nationalPark) ∧ s.purpose ≠ .natureProtection ∧ s.purpose ≠ .historicDate
    exceptions := [{ source := lawSource "čl. 12, čl. 3 st. 3", holds := fun s => s.municipalPlace = true }]
    deontic := .duty fun _ c => c = false }

inductive Reading where
  | safetyOnly
  | widerAims
  | parkIsProperty
  deriving Repr, DecidableEq

/-- When st. 2 lets the law take the right away, on each reading. -/
def Reading.limited : Reading → Assembly → Prop
  | .safetyOnly, s => s.danger = true
  | .widerAims, _ => True
  | .parkIsProperty, s => s.danger = true ∨ s.place = .naturePark ∨ s.place = .nationalPark

/-- Constitution čl. 30 (quoted above). Condition: a peaceful assembly. Exception: a limit st. 2 admits. Allowed: to hold it. -/
def right (r : Reading) : Norm Assembly Held :=
  { source := ustavSource "čl. 30"
    scope := fun s => s.peaceful = true
    exceptions := [{ source := ustavSource "čl. 30 st. 2", holds := r.limited }]
    deontic := .permission fun _ c => c = true }

/-- Twenty residents of a village inside a national park, asking for a bus line, by day on the village car park. -/
def witness : Assembly := ⟨true, .nationalPark, .other, false, false, false⟩

theorem ban_applies : ban.applies witness := by
  refine ⟨⟨rfl, .inr rfl, fun h => Purpose.noConfusion h, fun h => Purpose.noConfusion h⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion h

theorem right_applies : (right .safetyOnly).applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion h

/-- The witness in words: twenty residents of a village inside a national park report in time that they will stand for an hour by day on the village car park, to ask for a bus line; the municipality has not set the place aside for assemblies. Nobody and
nothing is in danger. Čl. 12 tač. v forbids the assembly because of its aim, and the police must ban it. Čl. 30 of the Constitution gives the right to hold it and lets a law limit it only to protect the safety of people and property. -/
theorem conflict : GenuineConflict ban (right .safetyOnly) :=
  ⟨witness, ⟨ban_applies, right_applies, true, rfl, fun h => Bool.noConfusion h⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails : Prevails (right .safetyOnly) ban witness :=
  prevails rfl rfl rfl id id right_applies ban_applies

/-- The same people at the same place and hour may meet for either of the favoured purposes: only the purpose counts. -/
theorem other_purposes_may (s : Assembly) (p : Purpose) (h : p ≠ .other) : ¬ ban.applies { s with purpose := p } := by
  intro ha
  cases p with
  | natureProtection => exact ha.1.2.2.1 rfl
  | historicDate => exact ha.1.2.2.2 rfl
  | other => exact h rfl

/-- The ban does not depend on any danger. -/
theorem ban_whatever_the_danger (s : Assembly) (d : Bool) : ban.scope s ↔ ban.scope { s with danger := d } := Iff.rfl

/-! ## Controls -/

/-- Where the assembly endangers people or property the Constitution lets the law limit it, and nothing collides. -/
theorem no_collision_if_danger (s : Assembly) (h : s.danger = true) : ¬ Collide ban (right .safetyOnly) s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Nor if other aims, as nature protection, were enough. -/
theorem no_collision_if_wider_aims (s : Assembly) : ¬ Collide ban (right .widerAims) s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩

/-- Nor if the park were the property whose safety the ban protects. -/
theorem no_collision_if_park_is_property (s : Assembly) : ¬ Collide ban (right .parkIsProperty) s :=
  fun hc => not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, Or.inr hc.1.1.2.1⟩ hc

/-- Nor on a place the municipality has set aside. -/
theorem no_collision_on_municipal_place (r : Reading) (s : Assembly) (h : s.municipalPlace = true) : ¬ Collide ban (right r) s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih3797
