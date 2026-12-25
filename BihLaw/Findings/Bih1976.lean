import BihLaw.Defeasible

/-!
# BIH-1976: the daily copy of the electronic register data may stay in another part of the server's building (FBiH Pravilnik o tehničkoj zaštiti čl. 10 st. 4); data on a medium may not be kept in the building where they are processed (Zakon o matičnim knjigama čl. 58 st. 3)

Formalized in MH-1423. Pravilnik o tehničkoj zaštiti objekata i prostora za smještaj i čuvanje matičnih knjiga, spisa i matičnog registra
(Službene novine Federacije BiH 68/12, 59/13; čl. 10 not amended), issued under čl. 79 st. 1 tač. 4) of the Zakon o matičnim knjigama (ZMK;
37/12, 80/14).

* Rulebook čl. 10 st. 3: 'Obavezno je kreirati dnevnu zaštitu podataka iz stava 1. ovog člana.' St. 1: the second copy of the registers and the
  municipal register (matični registar), on the server of the municipality or city.
* Rulebook čl. 10 st. 4: 'Dnevna kopija zaštićenih podataka iz stava 1. ovog člana se mora nalaziti u drugom dijelu objekta u odnosu na prostor u
  kojem se nalazi server ili po mogućnosti u drugom objektu.'
* ZMK čl. 58 st. 3: 'Podaci na magnetnom ili drugom mediju ne smiju se čuvati u zgradi u kojoj se vrši obrada podataka koji su predmet upisa u
  matične knjige.'

**What the rulebook allows.** 'ili po mogućnosti' leaves the choice: another part of the same building is enough. That choice is the permission. The
finding is not a clash of two duties: a copy in a third building meets both (`both_met_elsewhere`).

**What the law forbids.** Čl. 58 st. 2 lets the electronic original stay in the building, only not in the room of the written one. St. 3 is
therefore read narrowly, as not reaching the working data on the server; a daily copy, which has to lie apart from the server, is on
another medium. A reading of st. 3 for portable media only still covers a copy on tape or disk (the permission does not depend on the carrier).

**The building of processing.** Taken narrowly: where the registrar enters the data. Rulebook čl. 9 st. 1 speaks of 'računarski sistemi (računarska,
serverska i komunikacijska oprema) na kojima se vrši obrada i distribucija podataka', so the server's building is one too; then the two
collide in every municipality (`conflict_everywhere_if_server_processes`).

**Priority.** The ranks differ and the law has no clause giving way to the rulebook, so nothing settles the pair.

**Not claimed**: the cantonal ministry, to which rulebook čl. 11 st. 4 extends the same rule, and where it is less clear that data are processed.
-/

namespace BihLaw.Findings.Bih1976

open BihLaw

/-- What is kept. -/
inductive Holding where
  /-- the working data on the municipal server -/
  | workingData
  /-- the daily copy of rulebook čl. 10 st. 3 -/
  | dailyCopy
  /-- register data on some other medium -/
  | otherMedium
  deriving DecidableEq, Repr

/-- A place inside a building; both by number. -/
structure Location where
  building : Nat
  part : Nat
  deriving DecidableEq, Repr

/-- Register data kept by a municipality or city. -/
structure Keeping where
  holding : Holding
  /-- where the server stands -/
  server : Location
  /-- building in which the registrar enters the data -/
  officeBuilding : Nat
  deriving Repr

/-- Rulebook čl. 10 st. 4 with st. 1 and 3 (quoted above). Condition encoded: the daily copy of the server's data. Allows: any place in another part of
the server's building, or in another building. -/
def otherPartIsEnough : Norm Keeping Location :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o tehničkoj zaštiti objekata i prostora za smještaj i čuvanje matičnih knjiga, spisa i matičnog registra",
        gazette := "Službene novine Federacije BiH 68/12, 59/13", article := "čl. 10 st. 4" }
    enacted := 20120823
    scope := fun k => k.holding = .dailyCopy
    deontic := .permission fun k l => l.building ≠ k.server.building ∨ l.part ≠ k.server.part }

/-- ZMK čl. 58 st. 3 (quoted above). Condition encoded: data on a medium, other than the working data on the server (st. 2). Compliant: kept outside the
building where the data are processed. -/
def outsideProcessingBuilding : Norm Keeping Location :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
        gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 58 st. 3" }
    enacted := 20120511
    scope := fun k => k.holding ≠ .workingData
    deontic := .duty fun k l => l.building ≠ k.officeBuilding }

/-- The two collide wherever the server and the registrar's office share a building. -/
theorem collide (k : Keeping) (hc : k.holding = .dailyCopy) (hb : k.server.building = k.officeBuilding) :
    Collide otherPartIsEnough outsideProcessingBuilding k :=
  ⟨Norm.applies_of_no_exceptions rfl hc,
    Norm.applies_of_no_exceptions rfl (show k.holding ≠ .workingData by rw [hc]; decide),
    ⟨k.server.building, k.server.part + 1⟩, Or.inr (Nat.succ_ne_self _), fun h => h hb⟩

/-- Server in the basement (part 0) of the town hall (1), registrar on its ground floor. -/
def townHall : Keeping := { holding := .dailyCopy, server := ⟨1, 0⟩, officeBuilding := 1 }

/-- The witness in words: a municipality has its server and the registrar's office in the town hall and keeps the daily copy in another part of the town
hall. The rulebook is content with that; the law forbids keeping the copy in the building where the register data are processed. -/
theorem conflict : GenuineConflict otherPartIsEnough outsideProcessingBuilding :=
  ⟨townHall, collide townHall rfl rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails_by_rank : PrevailsBy .superior outsideProcessingBuilding otherPartIsEnough :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Limit of the finding: a third building is allowed by the one and meets the other. -/
theorem both_met_elsewhere (k : Keeping) :
    ∃ l : Location, (l.building ≠ k.server.building ∨ l.part ≠ k.server.part) ∧ l.building ≠ k.officeBuilding :=
  ⟨⟨k.server.building + k.officeBuilding + 1, 0⟩,
    Or.inl (show k.server.building + k.officeBuilding + 1 ≠ k.server.building by omega),
    show k.server.building + k.officeBuilding + 1 ≠ k.officeBuilding by omega⟩

/-- Čl. 58 st. 3 where the server's building counts as one of processing too (rulebook čl. 9 st. 1). -/
def outsideServerBuildingToo : Norm Keeping Location :=
  { outsideProcessingBuilding with
    deontic := .duty fun k l => l.building ≠ k.officeBuilding ∧ l.building ≠ k.server.building }

/-- Then every daily copy is a case of the conflict, wherever the registrar sits. -/
theorem conflict_everywhere_if_server_processes (k : Keeping) (hc : k.holding = .dailyCopy) :
    GenuineConflictAt otherPartIsEnough outsideServerBuildingToo k :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hc,
      Norm.applies_of_no_exceptions rfl (show k.holding ≠ .workingData by rw [hc]; decide),
      ⟨k.server.building, k.server.part + 1⟩, Or.inr (Nat.succ_ne_self _), fun h => h.2 rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1976
