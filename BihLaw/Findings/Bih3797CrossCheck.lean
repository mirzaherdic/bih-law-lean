import BihLaw.Defeasible

/-!
# BIH-3797 (cross-check, MH-2729)

A peaceful assembly in a national or nature park of Republika Srpska is forbidden unless it has one of two aims (čl. 12
tač. v, čl. 13 st. 1 tač. v); the Constitution of Republika Srpska čl. 30 gives the freedom of assembly and lets a law
limit it only to protect the safety of people and property.

Second formalization, written from the claim and the corpus text before the first module was opened. The method's module
`docs/method/conflicts.md` was read first, as the issue type requires; its general rules on such pairs shaped the model.
-/

namespace BihLaw.Findings.Bih3797CrossCheck

/-- What an assembly is for, as far as čl. 12 tač. v asks. -/
inductive Aim where
  /-- 'popularizaciju zaštite prirode i čovjekove okoline' -/
  | nature
  /-- 'obilježavanje značajnih istorijskih datuma' -/
  | historicDate
  /-- a political opinion or demand -/
  | political
  | other
  deriving DecidableEq

/-- An assembly. -/
structure Assembly where
  /-- An organised, peaceful gathering of several people to express convictions or interests in public (čl. 8 st. 1),
  in a place suitable for it (čl. 2, 3). -/
  peaceful : Bool
  /-- What the assembly is for. -/
  aim : Aim
  /-- It is reported (čl. 9) for a place in a national park or a protected nature park. -/
  inPark : Bool
  /-- The place is one the city or municipality determined for assemblies (čl. 3 st. 3; opening words of čl. 12). -/
  designated : Bool
  /-- It endangers the safety of people or property there, the park's own property included. -/
  endangersSafety : Bool
  /-- Whole hours from the report to the reported beginning. -/
  hoursBefore : Nat

/-- What is done: the assembly is held, and the competent body bans it. -/
structure Conduct where
  held : Bool
  ban : Bool

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službeni glasnik Republike Srpske 118/08", article }

def ustav (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
    article }

/-- Čl. 12: 'Izuzev prostora određenog aktom grada, odnosno opštine iz člana 3. stav 3. ovog zakona, mirno okupljanje ne može
se održavati: … v) u nacionalnim parkovima i zaštićenim parkovima prirode, osim mirnih okupljanja koja imaju za cilj
popularizaciju zaštite prirode i čovjekove okoline, kao i obilježavanje značajnih istorijskih datuma'. Both aims are
read as free. -/
def ParkBan (s : Assembly) : Prop :=
  s.peaceful = true ∧ s.inPark = true ∧ s.aim ≠ .nature ∧ s.aim ≠ .historicDate

/-- The opening words of čl. 12 as an exception. -/
def designatedPlace : Exception Assembly :=
  { source := law "čl. 12 (with čl. 3 st. 3)", holds := fun s => s.designated = true }

/-- The ban on the assembly itself, čl. 12 tač. v: it 'ne može se održavati' there. Breach is a misdemeanour (čl. 31
st. 1 tač. b). -/
def parkBan : Norm Assembly Conduct :=
  { source := law "čl. 12 tač. v"
    enacted := 20081224
    scope := ParkBan
    exceptions := [designatedPlace]
    deontic := .duty fun _ c => c.held = false }

/-- Čl. 13 st. 1 tač. v: 'Nadležni organ će rješenjem zabraniti održavanje mirnog okupljanja, ako: … v) je prijavljen na
prostorima na kojima se u skladu sa ovim zakonom ne može održavati', by a decision made at least 24 hours before the
reported beginning (st. 2). -/
def banOrder : Norm Assembly Conduct :=
  { source := law "čl. 13 st. 1 tač. v"
    enacted := 20081224
    scope := fun s => ParkBan s ∧ 24 ≤ s.hoursBefore
    exceptions := [designatedPlace]
    deontic := .duty fun _ c => c.ban = true }

/-- Čl. 30 st. 2: 'Sloboda okupljanja može se zakonom ograničiti samo radi zaštite bezbjednosti ljudi i imovine.' Read: a
limit is open to the law where the assembly endangers people or property, and only there. Čl. 48 st. 1 allows no
other limit. -/
def safetyLimit : Exception Assembly :=
  { source := ustav "čl. 30 st. 2", holds := fun s => s.endangersSafety = true }

/-- Čl. 30 st. 1: 'Građani imaju pravo na mirno okupljanje i javni protest.' By čl. 49 st. 4 it holds for everyone, by
st. 1 directly. The right to hold a peaceful assembly, in a place accessible to the public. -/
def freedom : Norm Assembly Conduct :=
  { source := ustav "čl. 30 st. 1, 2"
    scope := fun s => s.peaceful = true
    exceptions := [safetyLimit]
    deontic := .permission fun _ c => c.held = true }

/-- The same article as a limit on the authorities: no ban outside st. 2. -/
def noBan : Norm Assembly Conduct :=
  { freedom with deontic := .duty fun _ c => c.ban = false }

/-- A small protest for a political demand on a public meadow of a national park, reported ten days ahead. The
municipality has not listed the place. Nobody and nothing is in danger. -/
def witness : Assembly :=
  { peaceful := true, aim := .political, inPark := true, designated := false, endangersSafety := false
    hoursBefore := 240 }

theorem parkBan_applies : parkBan.applies witness := by
  constructor
  · exact ⟨rfl, rfl, by decide, by decide⟩
  · intro e he
    simp only [parkBan, List.mem_singleton] at he
    subst he
    simp [designatedPlace, witness]

theorem banOrder_applies : banOrder.applies witness :=
  ⟨⟨parkBan_applies.1, by decide⟩, parkBan_applies.2⟩

theorem freedom_applies : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_singleton] at he
  subst he
  simp [safetyLimit, witness]

/-- The witness is held in a national park for a political demand, which is neither of the two free aims, so čl. 12
tač. v forbids it. It is peaceful and endangers neither people nor property, so čl. 30 of the Constitution allows it.
A law against the Constitution of the same legal order: the rank says which to apply and settles nothing. -/
theorem conflict : GenuineConflict freedom parkBan :=
  ⟨witness, ⟨freedom_applies, parkBan_applies, ⟨true, false⟩, rfl, Bool.noConfusion⟩,
    unsettled_of_rank_ne (by decide) id id⟩

/-- The same for the police: the law orders a ban that čl. 30 leaves no room for. -/
theorem conflict_authority : GenuineConflict banOrder noBan :=
  ⟨witness, ⟨banOrder_applies, freedom_applies, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_rank_ne (by decide) id id⟩

/-- Control: where an assembly endangers people or property, nothing collides. -/
theorem no_collision_if_danger (s : Assembly) (h : s.endangersSafety = true) : ¬ Collide freedom parkBan s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- A reading not taken: closing parks to assemblies in general is itself a limit 'radi zaštite … imovine', with no
danger needed in the case. Against it: čl. 12 tač. v opens the same park, for any number of people, to two aims, so it
does not turn on safety; čl. 5 of the law names its purposes and safety is not among them. -/
def freedomIfParkIsSafety : Norm Assembly Conduct :=
  { freedom with exceptions := [safetyLimit, { source := ustav "čl. 30 st. 2", holds := ParkBan }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_park_is_safety : ¬ GenuineConflict freedomIfParkIsSafety parkBan :=
  fun ⟨_, hc, _⟩ => hc.1.2 _ (List.Mem.tail _ (List.Mem.head _)) hc.2.1.1

/-- A second reading not taken: čl. 49 st. 5 and 6 ('ostvarivaće se u skladu sa odgovarajućim odredbama članova 8. do 11.
Evropske konvencije') add the wider aims of Convention čl. 11 st. 2 to čl. 30 st. 2. `widerAim s`: such an aim, with
necessity, bears the ban in `s`. Against it: Convention čl. 53 takes nothing from what a constitution gives. -/
def freedomWithConventionLimits (widerAim : Assembly → Prop) : Norm Assembly Conduct :=
  { freedom with exceptions := [safetyLimit, { source := ustav "čl. 49 st. 5, 6", holds := widerAim }] }

/-- Control: on that reading nothing collides where such an aim bears the ban. -/
theorem no_collision_if_convention_limits (widerAim : Assembly → Prop) (s : Assembly) (h : widerAim s) :
    ¬ Collide (freedomWithConventionLimits widerAim) parkBan s :=
  not_collide_of_defeated_left ⟨_, List.Mem.tail _ (List.Mem.head _), h⟩

end BihLaw.Findings.Bih3797CrossCheck
