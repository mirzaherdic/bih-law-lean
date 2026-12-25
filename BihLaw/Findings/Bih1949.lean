import BihLaw.Defeasible

/-!
# BIH-1949 (rejected): access to the central register for federal bodies with registers of their own (FBiH rulebook on the electronic register base čl. 46 st. 2) and use of data from the Registar by administrative bodies (FBiH Zakon o matičnim knjigama čl. 68 st. 2)

Rejected in MH-1403. Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14); Pravilnik o organizaciji i funkcionisanju jedinstvene
strukture elektronske baze podataka matičnog registra u oblasti matičnih knjiga (31/22; the additions of 103/24 are not in the corpus).

* Law čl. 68 st. 2: 'Podatke iz Registra mogu koristi organi uprave i drugi organi kada rješavaju o pravima i dužnostima građana, a za čije rješavanje su
  potrebni podaci o činjenicama iz matičnih knjiga, …'.
* Law čl. 33 st. 1: 'Matični registar (u daljnjem tekstu: Registar) predstavlja posebnu elektronsku bazu podataka … koji se vodi u općini, odnosno gradu …'.
  St. 2: these registers are linked 'sa Jedinstvenim centralnim registrom koji se nalazi u Federalnom ministarstvu'.
* Law čl. 6 st. 3: bodies that decide on rights and duties 'dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti od organa uprave
  općine i grada nadležnog za matične knjige, a ti organi dužni su dati tražene podatke na osnovu podataka iz matičnih knjiga ili matičnog registra, što se
  vrši u skladu s odredbom člana 68. ovog zakona.'
* Rulebook čl. 46 st. 2: 'Federalni organi uprave pristup podacima iz JCR-a mogu imati ako u okviru svoje nadležnosti vode registre, odnosno evidencije za
  čije pravilno korištenje su potrebni podaci iz JCR-a.' Čl. 45: that access is by an electronic card.

**Reading followed.** 'Registar' in čl. 68 is the municipal register, as čl. 33 st. 1 defines it; the central register (JCR) has a name of its own. Čl. 6 st. 3
says how a deciding body uses it: the municipal body gives it the data. The rulebook limits the body's own access to the JCR by card and leaves that way open
(`not_genuine`).

**Reading not followed.** Čl. 68 st. 2 also gives every deciding body its own access to the central register: a genuine conflict
(`genuine_if_law_covers_central_register`).
-/

namespace BihLaw.Findings.Bih1949

open BihLaw

/-- A body that needs a fact from the registers. -/
structure Body where
  /-- a federal administrative body (rulebook čl. 41 tač. d) -/
  federal : Bool
  /-- it decides on rights and duties of citizens and needs the fact for that (law čl. 68 st. 2) -/
  decidesOnRights : Bool
  /-- it keeps registers or records that need data from the JCR (rulebook čl. 46 st. 2) -/
  keepsRecords : Bool
  deriving DecidableEq, Repr

/-- How it comes by the data. -/
inductive Way where
  /-- from the municipal or city body, which takes them from the books or its register (law čl. 6 st. 3) -/
  | fromMunicipality
  /-- by its own access to the JCR with the electronic card (rulebook čl. 45) -/
  | ownAccessToJCR
  deriving DecidableEq, Repr

def law : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama", gazette := "Službene novine Federacije BiH 37/12, 80/14",
    article := "čl. 68 st. 2" }

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o organizaciji i funkcionisanju jedinstvene strukture elektronske baze podataka matičnog registra u oblasti matičnih knjiga",
    gazette := "Službene novine Federacije BiH 31/22", article := "čl. 46 st. 2" }

/-- Law čl. 68 st. 2 with čl. 33 st. 1 and čl. 6 st. 3 (quoted above): a deciding body may use the data of the municipal register, given by its keeper. -/
def useOfRegistar : Norm Body Way :=
  { source := law
    scope := fun b => b.decidesOnRights = true
    deontic := .permission fun _ w => w = .fromMunicipality }

/-- Rulebook čl. 46 st. 2 (quoted above): a federal body has its own access to the JCR only if it keeps such records. -/
def accessToJCR : Norm Body Way :=
  { source := rulebook
    scope := fun b => b.federal = true
    deontic := .duty fun b w => w = .ownAccessToJCR → b.keepsRecords = true }

/-- **BIH-1949 is no conflict**: what the law allows is not what the rulebook limits. -/
theorem not_genuine : ¬ GenuineConflict useOfRegistar accessToJCR := by
  intro ⟨_, ⟨_, _, w, hw, hn⟩, _⟩
  have hw' : w = .fromMunicipality := hw
  exact hn fun h => by rw [hw'] at h; cases h

/-- Čl. 68 st. 2 read as covering the central register too (not followed). -/
def useOfAnyRegister : Norm Body Way :=
  { useOfRegistar with deontic := .permission fun _ _ => True }

/-- What the other reading gives. Witness: a federal body that decides on a citizen's request and keeps no such records. -/
theorem genuine_if_law_covers_central_register : GenuineConflict useOfAnyRegister accessToJCR :=
  ⟨⟨true, true, false⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .ownAccessToJCR, trivial,
      fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1949
