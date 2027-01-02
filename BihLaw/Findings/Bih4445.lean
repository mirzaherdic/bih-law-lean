import BihLaw.Defeasible

/-!
# BIH-4445: documents from official records with a request for health insurance of a person over 65 in Kanton 10

The shape of BIH-1575 and BIH-4444.

* N: Kanton 10, Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi (10/25, 2/26). Čl. 3 st. 2: 'Uz
  zahtjev, potrebno je dostaviti sljedeću dokumentaciju: … - Izvadak iz matične knjige rođenih, - Uvjerenje o prebivalištu izdano od mjerodavne CIPS- ove
  službe ne starije od tri mjeseca, - Uvjerenje da nema registriran obrt koje izdaje mjerodavna općinska služba ne starije od tri mjeseca, … - Uvjerenje
  područnog ureda Zavoda za zdravstveno osiguranje … da nitko od članova obitelji … nije zdravstveno osiguran po drugoj osnovi.' The identity card (shown
  only), the applicant's statement and the household list are left out: they are no certificates from an official record the applicant has to obtain.
* ZUP: FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22). Čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da
  pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.' Čl. 14 has the same duty to obtain.

**Both govern.** The centre for social work or the municipal service conducts an 'upravni postupak' on the right (N čl. 2 st. 1); ZUP čl. 1 st. 1 and 3 binds
both.

**The official records.** Births: the registers are 'osnovne službene evidencije' of the municipality, extracts are public documents, and whoever decides on a
citizen's right obtains the proof 'po službenoj dužnosti' (FBiH Zakon o matičnim knjigama čl. 2 st. 1, 3 st. 1, 6 st. 3, 7 st. 1). For the other papers the
record stays a condition (`officialRecord`).

**The requirement.** The papers are enclosures of the applicant's own request. Where N wants the body to complete a file itself it says so: čl. 17 st. 1, the
review of earlier users, 'po službenoj dužnosti izvršiti dopunu predmeta potrebnim dokumentima'. Čl. 16 st. 4 lets the body obtain 'i druge dokaze', so
others than those listed. This is an inference; on the reading not taken, that the list only says what the file must hold, a body that obtains the data
honours both (`apart_if_anyone_may_supply`).

**N čl. 2 st. 2** applies the ZUP 'ako ovim naputkom nije drukčije određeno'. A bylaw cannot make the law step back: the ZUP gives way only to a special
*federal* law (čl. 2), written as `yields`. If it did step back, the pair would be settled for N (`settled_if_zup_steps_back`).
-/

namespace BihLaw.Findings.Bih4445

open BihLaw

/-- The certificates and extracts of N čl. 3 st. 2. -/
inductive Document where
  | birthExtract
  | residence
  | noCraftBusiness
  | familyInsurance
  deriving Repr, DecidableEq

/-- A request of a person over 65, looked at for one of the documents. -/
structure Application where
  document : Document
  /-- Completed years of age. -/
  age : Nat
  /-- The document is not enclosed. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the fact. -/
  officialRecord : Bool
  /-- The applicant already holds the document. -/
  held : Bool
  deriving Repr

/-- What the body does about the missing document. -/
structure Handling where
  requiresOfApplicant : Bool
  /-- Obtains it, or the data it shows, itself. -/
  obtainsItself : Bool
  deriving Repr

def instructionTitle : String :=
  "Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi u Hercegbosanskoj županiji"

/-- N čl. 3 st. 2 (quoted above). Conditions: a request in category I ('osobe iznad 65 godina starosti', čl. 1), a listed document is missing. Whether a person
of exactly 65 is meant is left aside. Compliant: the body requires it of the applicant. -/
def enclosure : Norm Application Handling :=
  { source :=
      { jurisdiction := .canton "10", rank := .bylaw, act := instructionTitle
        gazette := "Narodne novine Hercegbosanske županije 10/25, 2/26", article := "čl. 3 st. 2" }
    enacted := 20251127
    scope := fun q => 65 < q.age ∧ q.missing = true
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: the fact is in an official record, the document is not before the body, and the party would have to
obtain it. Gives way to a special federal law (čl. 2). Compliant: the body does not require it and obtains the data itself. -/
def exOfficio : Norm Application Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 158 st. 4" }
    scope := fun q => q.officialRecord = true ∧ q.missing = true ∧ q.held = false
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfApplicant = false ∧ h.obtainsItself = true }

/-- The two collide wherever both govern, whichever of the documents is missing. -/
theorem collide {q : Application} (ha : enclosure.scope q) (hb : exOfficio.scope q) : Collide enclosure exOfficio q :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩

theorem unsettled : ¬ Settled enclosure exOfficio ∧ ¬ Settled exOfficio enclosure :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)

/-- A person of 70 in Livno asks for the insurance. The birth is in the municipality's register; no extract is enclosed and the person has none. -/
def witness : Application :=
  { document := .birthExtract, age := 70, missing := true, officialRecord := true, held := false }

/-- N čl. 3 st. 2 has the body take the extract from the applicant; ZUP čl. 158 st. 4 forbids it to require the extract and has it obtain the data. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide ⟨by decide, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-! ## Other readings and controls -/

/-- N čl. 3 st. 2 under the reading **not** taken: met however the document comes into the file. -/
def enclosureByAnyone : Norm Application Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

/-- Under that reading a body that obtains the data itself honours both. -/
theorem apart_if_anyone_may_supply (q : Application) : ¬ Collide enclosureByAnyone exOfficio q :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- The ZUP if N čl. 2 st. 2 could make it step back. -/
def exOfficioSteppingBack : Norm Application Handling :=
  { exOfficio with yields := fun src => src.act = instructionTitle }

/-- Then the pair would be settled for the instruction. -/
theorem settled_if_zup_steps_back : Settled enclosure exOfficioSteppingBack := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control: a fact in no official record. -/
theorem apart_without_record (q : Application) (h : q.officialRecord = false) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Control: an applicant who already holds the document. -/
theorem apart_if_held (q : Application) (h : q.held = true) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans h)

end BihLaw.Findings.Bih4445
