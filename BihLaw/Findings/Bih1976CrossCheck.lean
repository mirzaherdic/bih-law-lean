import BihLaw.Defeasible

/-!
# BIH-1976, second formalization (MH-1764): where the daily copy of the register data is kept

Written without sight of the first module. Texts read in `corpus/`: Pravilnik o tehničkoj zaštiti objekata i prostora za smještaj i
čuvanje matičnih knjiga, spisa i matičnog registra (68/12, 59/13), whole; Zakon o matičnim knjigama (37/12, 80/14) čl. 1, 2, 7, 33,
34, 57–61, 79–85.

* **Rulebook**, čl. 10 st. 4: "Dnevna kopija zaštićenih podataka iz stava 1. ovog člana se mora nalaziti u drugom dijelu objekta u
  odnosu na prostor u kojem se nalazi server ili po mogućnosti u drugom objektu." The data of st. 1 are the second copy of the
  registers' originals and the matični registar, on the municipal server; čl. 11 st. 4 extends st. 4 to the cantonal ministry's copies.
* **Law**, čl. 58 st. 3: "Podaci na magnetnom ili drugom mediju ne smiju se čuvati u zgradi u kojoj se vrši obrada podataka koji su
  predmet upisa u matične knjige."

**'Objekat' is the building**: čl. 6 st. 1 of the rulebook writes "u objektu (zgradi)".

**'Po mogućnosti' is read against the conflict**: the same building is allowed only where another one is not possible. On the other
reading (a mere preference) it is allowed always, and the collision is wider.

**'Magnetni ili drugi medij'** may mean every carrier or only one apart from the server's own storage. The rulebook leaves the
carrier of the copy open, so it allows a tape or a disk too, and the collision stands on both readings (`conflict_if_detached_only`).

**No collision without processing in the building**: the law forbids only the building where the data are processed. A server in a
building without any processing is outside it (`no_collision_without_processing`).
-/

namespace BihLaw.Findings.Bih1976CrossCheck

/-- Who holds the server (rulebook čl. 10 st. 1; čl. 11 st. 1 and 4). -/
inductive Holder where
  | municipality
  | cantonalMinistry
  deriving DecidableEq

/-- Register data on a server, of which a daily copy is made (rulebook čl. 10 st. 1, 3). -/
structure ServerData where
  holder : Holder
  /-- data that are entered in the registers are processed in the building where the server is -/
  processedInServerBuilding : Bool
  /-- the holder can keep the copy in another building ('po mogućnosti') -/
  otherBuildingPossible : Bool

/-- Where the copy is kept. -/
inductive Place where
  | serverRoom
  | otherPartOfServerBuilding
  /-- another building, in which the data are or are not processed -/
  | otherBuilding (processedThere : Bool)
  deriving DecidableEq

/-- What the copy is stored on. -/
inductive Carrier where
  | detachedMedium
  | secondServer
  deriving DecidableEq

/-- How the daily copy is kept. -/
structure Keeping where
  place : Place
  carrier : Carrier
  deriving DecidableEq

/-- The place is in a building where data that are entered in the registers are processed. -/
def InProcessingBuilding (s : ServerData) : Place → Prop
  | .serverRoom => s.processedInServerBuilding = true
  | .otherPartOfServerBuilding => s.processedInServerBuilding = true
  | .otherBuilding p => p = true

/-- Čl. 10 st. 4 (with čl. 11 st. 4): both holders, no other condition. The carrier is not regulated. In force from 23 August 2012. -/
def otherPartWillDo : Norm ServerData Keeping :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw
        act := "Pravilnik o tehničkoj zaštiti objekata i prostora za smještaj i čuvanje matičnih knjiga, spisa i matičnog registra"
        gazette := "Službene novine Federacije BiH 68/12, 59/13"
        article := "čl. 10 st. 4" }
    enacted := 20120823
    scope := fun _ => True
    deontic := .permission fun s c =>
      (c.place = .otherPartOfServerBuilding ∧ s.otherBuildingPossible = false) ∨ ∃ p, c.place = .otherBuilding p }

/-- Čl. 58 st. 3: 'ne smiju se čuvati', whoever keeps the data; no exception in the law. In force from 11 May 2012. -/
def notWhereProcessed : Norm ServerData Keeping :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o matičnim knjigama"
        gazette := "Službene novine Federacije BiH 37/12, 80/14"
        article := "čl. 58 st. 3" }
    enacted := 20120511
    scope := fun _ => True
    deontic := .duty fun s c => ¬ InProcessingBuilding s c.place }

/-- The narrower reading of 'medij': only a carrier apart from a server. -/
def notWhereProcessedDetached : Norm ServerData Keeping :=
  { notWhereProcessed with
    deontic := .duty fun s c => c.carrier = .detachedMedium → ¬ InProcessingBuilding s c.place }

/-- They collide whenever the server's building is also where the data are processed and no other building is available. -/
theorem conflict_everywhere (s : ServerData) (hp : s.processedInServerBuilding = true)
    (ho : s.otherBuildingPossible = false) : GenuineConflictAt otherPartWillDo notWhereProcessed s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      ⟨.otherPartOfServerBuilding, .detachedMedium⟩, Or.inl ⟨rfl, ho⟩, fun h => h hp⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A municipality whose registrars work in the building with its server, and which has no other building for the copy. -/
def witness : ServerData :=
  { holder := .municipality, processedInServerBuilding := true, otherBuildingPossible := false }

/-- **Čl. 10 st. 4 of the rulebook against čl. 58 st. 3 of the law.** The witness is a municipality with its server and its registrars
in one building and no other building for the copy. The rulebook lets it keep the daily copy, on a tape or a disk, in another part of
that building; the law forbids keeping data on a medium anywhere in it. The rulebook is a bylaw issued under čl. 79 st. 1 tač. 4 of the
law, and neither text gives way. -/
theorem conflict : GenuineConflict otherPartWillDo notWhereProcessed :=
  ⟨witness, conflict_everywhere witness rfl rfl⟩

/-- The same on the narrower reading of 'medij'. -/
theorem conflict_if_detached_only : GenuineConflict otherPartWillDo notWhereProcessedDetached :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      ⟨.otherPartOfServerBuilding, .detachedMedium⟩, Or.inl ⟨rfl, rfl⟩, fun h => h rfl rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law applies: it is the higher norm. -/
theorem law_prevails : Prevails notWhereProcessed otherPartWillDo witness :=
  (superior_beats_posterior (a := notWhereProcessed) (b := otherPartWillDo) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl trivial)).2

/-! ## Control -/

/-- Where nothing is processed in the server's building, keeping the copy in another part of it breaks no rule of čl. 58 st. 3. -/
theorem no_collision_without_processing (s : ServerData) (hp : s.processedInServerBuilding = false) (k : Carrier) :
    ¬ InProcessingBuilding s (Keeping.mk .otherPartOfServerBuilding k).place := by
  simp [InProcessingBuilding, hp]

end BihLaw.Findings.Bih1976CrossCheck
