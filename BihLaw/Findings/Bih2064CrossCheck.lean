import BihLaw.Defeasible

/-!
# BIH-2064, cross-check (MH-1824)

Second formalization, written without reading `BihLaw.Findings.Bih2064` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1824 and the text in `corpus/`.

FBiH Zakon o građevinskom zemljištu:

* Čl. 7 st. 1: "Gradsko građevinsko zemljište u privatnom vlasništvu je u prometu." St. 2: "Gradskim građevinskim zemljištem u
  privatnoj svojini raspolažu vlasnici, samo uz ograničenja i pod uvjetima propisanim drugim relevantnim zakonima."
* Čl. 41 st. 1: "Pravo svojine na gradskom građevinskom zemljištu može se prenijeti, otuđiti, naslijediti ili opteretiti samo
  zajedno sa zgradom."
* Private town building land is, by čl. 4 st. 2, land under and serving a building, "te zemljište iz člana 96."; čl. 96 st. 1:
  "zemljištu koje nije privedeno namjeni u skladu sa prostornim planom". So private land without a building exists.

**Readings.**

1. Čl. 7 st. 2 gives way to *other* laws ('drugim relevantnim zakonima'), so not to čl. 41 of the same law: no `yields`.
2. Čl. 41 st. 1 is read as its words stand: all town building land, built or not. If it only keeps an existing building and
   its land together (it stands after čl. 39 and 40, on the land of building owners, and st. 2 speaks of 'zemljištu pod
   zgradom'), it is a special rule for built land and prevails there; nothing collides on empty land:
   `settled_if_built_land_only`, `no_collision_if_built_land_only`.
3. Čl. 41 is about private ownership: only that is inherited, and state land is disposed of under čl. 6 and 11. If it reached
   state land too, čl. 7 would be the narrower norm: `settled_if_state_land_too`.
-/

namespace BihLaw.Findings.Bih2064CrossCheck

open BihLaw

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)"
    article }

/-- A piece of town building land (čl. 2 st. 1). -/
structure Situation where
  /-- 'u privatnoj svojini' (čl. 4); otherwise state-owned -/
  privatelyOwned : Bool
  /-- 'izgrađeno'; false for land of čl. 96 not brought to its planned use -/
  hasBuilding : Bool
  deriving DecidableEq, Repr

/-- The verbs of čl. 41 st. 1. -/
inductive Act where
  | transfer | alienate | inherit | encumber
  deriving DecidableEq, Repr

/-- A change in the ownership of the land. -/
structure Conduct where
  act : Act
  /-- 'zajedno sa zgradom' -/
  togetherWithBuilding : Bool
  /-- the limits and conditions of the other relevant laws are met -/
  otherLawsMet : Bool
  deriving DecidableEq, Repr

/-- Čl. 7 st. 1 and 2: private town building land. The owner may dispose of it (inheriting is no disposal), within the limits
of other laws. -/
def ownerDisposes : Norm Situation Conduct where
  source := zakon "čl. 7 st. 1 i 2"
  enacted := 20051130
  scope s := s.privatelyOwned = true
  deontic := .permission fun _ c => c.act ≠ .inherit ∧ c.otherLawsMet = true

/-- Čl. 41 st. 1: (private) ownership of town building land, built or not. Only together with a building. -/
def onlyWithBuilding : Norm Situation Conduct where
  source := zakon "čl. 41 st. 1"
  enacted := 20051130
  scope s := s.privatelyOwned = true
  deontic := .duty fun s c => c.togetherWithBuilding = true ∧ s.hasBuilding = true

/-- Private land of čl. 96, without a building. -/
def witness : Situation := ⟨true, false⟩

/-- An owner sells an empty plot that came back into private ownership under čl. 96, meeting every other law. Čl. 7 allows
it; čl. 41 lets ownership pass only with a building, and there is none. Both govern the same land, in one act, and neither
gives way to the other. -/
theorem conflict : GenuineConflict ownerDisposes onlyWithBuilding := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.alienate, false, true⟩, ⟨by decide, rfl⟩, ?_⟩, ?_⟩
  · intro h
    cases h.1
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 41 st. 1 read as a rule for built land only. -/
def onlyWithBuildingBuilt : Norm Situation Conduct :=
  { onlyWithBuilding with scope := fun s => s.privatelyOwned = true ∧ s.hasBuilding = true }

/-- On that reading čl. 41 is the special rule and prevails on built land. -/
theorem settled_if_built_land_only : Settled onlyWithBuildingBuilt ownerDisposes :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, witness, rfl, fun h => by cases h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On that reading nothing collides on empty land. -/
theorem no_collision_if_built_land_only : ¬ Collide ownerDisposes onlyWithBuildingBuilt witness := by
  intro h
  cases h.2.1.1.2

/-- Čl. 41 st. 1 read to reach state-owned land too. -/
def onlyWithBuildingAll : Norm Situation Conduct :=
  { onlyWithBuilding with scope := fun _ => True }

/-- On that reading čl. 7 is the special rule. -/
theorem settled_if_state_land_too : Settled ownerDisposes onlyWithBuildingAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, false⟩, trivial, fun h => by cases h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2064CrossCheck
