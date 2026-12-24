import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0815, cross-check (MH-1142)

Second formalization, written without reading `BihLaw.Findings.Bih0815` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1142 and the text in `corpus/` of the Zakon o građenju of Županija
Zapadnohercegovačka (7/24, 23/25, "ZG").

**One object under both.** Čl. 44 st. 1 tač. i has "montažne objekte do 20 m²" without regard to how long they stand, and
st. 4 says that buildings of st. 1 may be "privremenog karaktera". Čl. 55 st. 1 has "privremeni montažni objekti" without
regard to size. A temporary montage object of up to 20 m² is both.

**No clause orders them.** Čl. 43 st. 1 and čl. 57 let čl. 44 stand as the exception to *their* rule that building needs a
permit; čl. 55 st. 2 states its own rule ("samo na temelju građevne dozvole za privremene građevine") and excepts
nothing. Čl. 55 st. 4 applies the act's other provisions only "u postupku izdavanja građevne dozvole". Neither set of
conditions lies within the other: čl. 44 also covers lasting objects, čl. 55 also larger ones.
-/

namespace BihLaw.Findings.Bih0815CrossCheck

open BihLaw

inductive ObjectKind where
  /-- "montažni objekt" -/
  | montazni
  /-- "kiosk gotove konstrukcije", where it is not taken for a montage object -/
  | kiosk
  | drugi
  deriving DecidableEq, Repr

structure Situation where
  kind : ObjectKind
  /-- area in dm² (20 m² = 2000 dm²) -/
  areaDm2 : Nat
  /-- the object is of a temporary character ("privremeni") -/
  temporary : Bool
  /-- a building "za potrebe sajmova i javnih manifestacija" -/
  forFairOrEvent : Bool
  /-- a temporary building for the needs of a building site (čl. 54) -/
  forBuildingSite : Bool
  /-- it serves to prevent or protect against a great natural disaster or war destruction (čl. 45 st. 1) -/
  againstDisaster : Bool
  /-- the investor has a final location permit ("pravomoćna lokacijska dozvola"); issuing it takes the proof of the right
  to build (čl. 44 st. 3, 4) -/
  finalLocationPermit : Bool
  deriving DecidableEq, Repr

/-- The investor sets the object up, with or without a building permit for temporary buildings, or does not. -/
inductive Conduct where
  | setUpWithoutPermit
  | setUpWithPermit
  | notSetUp
  deriving DecidableEq, Repr

def zg (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o građenju"
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

/-- ZG čl. 44 st. 1: "Građevna dozvola nije potrebna: … i) za montažne objekte do 20 m² i kioske gotove konstrukcije do
20 m²"; st. 2: "Za građevine i zahvate iz stavka (1) ovog članka investitor može pristupiti građenju na temelju
pravomoćne lokacijske dozvole." -/
def noPermitNeeded : Norm Situation Conduct :=
  { source := zg "čl. 44 st. 1 tač. i, st. 2"
    enacted := 20240330
    scope := fun s =>
      (s.kind = .montazni ∨ s.kind = .kiosk) ∧ s.areaDm2 ≤ 2000 ∧ s.finalLocationPermit = true
    deontic := .permission fun _ _ => True }

/-- ZG čl. 45 st. 1: in great natural disasters or war destruction "bez građevne dozvole mogu se graditi one građevine koje
služe sprječavanju ili zaštiti od djelovanja tih događaja, odnosno uklanjanju štetnih posljedica". -/
def disaster : Exception Situation :=
  { source := zg "čl. 45 st. 1", holds := fun s => s.againstDisaster = true }

/-- ZG čl. 54 st. 1: "Privremene građevine i pripremni radovi za potrebe gradilišta izvode se na temelju građevne ili
načelne građevne dozvole složene građevine" (st. 2 has its own permit). Temporary site buildings follow čl. 54. -/
def buildingSite : Exception Situation :=
  { source := zg "čl. 54 st. 1, 2", holds := fun s => s.forBuildingSite = true }

/-- ZG čl. 55 st. 1: "Objekti za koje se izdaje privremena građevna dozvola su građevine za potrebe sajmova i javnih
manifestacija i privremeni montažni objekti"; st. 2: "Objekti iz stavka (1) ovog članka mogu se postavljati samo na
temelju građevne dozvole za privremene građevine." The Ministry issues it (čl. 47 st. 2: "… kao i za privremene građevine
iz članka 55. ovog Zakona"). A kiosk is not named, so one that is no montage object is covered only at a fair or event. -/
def onlyWithPermit : Norm Situation Conduct :=
  { source := zg "čl. 55 st. 1, 2"
    enacted := 20240330
    scope := fun s => s.forFairOrEvent = true ∨ (s.kind = .montazni ∧ s.temporary = true)
    exceptions := [disaster, buildingSite]
    deontic := .duty fun _ c => c ≠ .setUpWithoutPermit }

/-- A temporary montage sales stand of 15 m², outside any fair or building site, with a final location permit. -/
def witness : Situation :=
  { kind := .montazni, areaDm2 := 1500, temporary := true, forFairOrEvent := false, forBuildingSite := false
    againstDisaster := false, finalLocationPermit := true }

/-- The conditions cross: a lasting montage object of 15 m² falls only under čl. 44, a temporary one of 50 m² only under
čl. 55. Two provisions of one act, neither special to the other. -/
theorem unsettled : ¬ Settled noPermitNeeded onlyWithPermit ∧ ¬ Settled onlyWithPermit noPermitNeeded :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with temporary := false })
      (by simp [noPermitNeeded, witness]) (by simp [onlyWithPermit, witness]))
    (not_moreSpecific_of (t := { witness with areaDm2 := 5000 })
      (by simp [onlyWithPermit, witness]) (by simp [noPermitNeeded, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Every temporary montage object of up to 20 m² with a final location permit, outside a building site and a disaster. -/
theorem conflict_at {s : Situation} (hk : s.kind = .montazni) (ha : s.areaDm2 ≤ 2000) (ht : s.temporary = true)
    (hl : s.finalLocationPermit = true) (hd : s.againstDisaster = false) (hg : s.forBuildingSite = false) :
    GenuineConflictAt noPermitNeeded onlyWithPermit s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl hk, ha, hl⟩, ⟨Or.inr ⟨hk, ht⟩, ?_⟩,
    .setUpWithoutPermit, trivial, fun h => h rfl⟩, unsettled⟩
  intro e he
  simp [onlyWithPermit] at he
  rcases he with he | he <;> subst he <;> simp [disaster, buildingSite, hd, hg]

/-- Witness: the 15 m² temporary montage stand. Čl. 44 lets the investor build it on the location permit without a building
permit; čl. 55 st. 2 lets it be set up only with the building permit for temporary buildings. -/
theorem conflict : GenuineConflict noPermitNeeded onlyWithPermit :=
  ⟨witness, conflict_at rfl (by decide) rfl rfl rfl rfl⟩

/-- Control: a kiosk that is no montage object and serves no fair or event is not covered by čl. 55. -/
theorem kiosk_outside {s : Situation} (hk : s.kind = .kiosk) (hf : s.forFairOrEvent = false) :
    ¬ Collide noPermitNeeded onlyWithPermit s := by
  intro ⟨_, ⟨hs, _⟩, _⟩
  simp [onlyWithPermit, hk, hf] at hs

end BihLaw.Findings.Bih0815CrossCheck
