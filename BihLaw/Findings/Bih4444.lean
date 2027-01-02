import BihLaw.Defeasible

/-!
# BIH-4444: documents from official records with a claim for the aid to an unemployed mother in Kanton 10

The shape of BIH-1575.

* OD: Kanton 10, Odluka o pravu na novčanu pomoć neuposlenoj rodilji (6/23). Čl. 6 st. 4: 'Uz zahtjev se prilaže slijedeća dokumentacija: a) Uvjerenje o
  državljanstvu, b) Izvod iz matične knjige rođenih za dijete, c) Prijava mjesta prebivališta-boravišta (izdana od MUP-a), d) Dokaz da se neuposlena
  rodilja nalazi na evidenciji neuposlenih osoba nadležne službe za upošljavanje, ili dokaz daje rodilja na redovnom školovanju, ili ovjerena izjava daje
  osoba neuposlena ako se ne vodi kod nadležne službe'. Items e to g (employer, father, guardian) are left out.
* ZUP: FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22). Čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da
  pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.' Čl. 14 has the same duty to obtain.

**Both govern.** A centre for social work or a municipal service decides on the claim by a ruling open to appeal (OD čl. 6 st. 1); ZUP čl. 1 st. 1 and 3 binds
both, and OD čl. 6 st. 2 itself applies the ZUP.

**The official records.** Births and citizenship: the registers are 'osnovne službene evidencije' kept by the municipality, extracts and certificates from
them are public documents, and whoever decides on a citizen's right 'dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti' (FBiH Zakon
o matičnim knjigama čl. 2 st. 1, 3 st. 1, 6 st. 3, 7 st. 1). Unemployed persons: the cantonal employment service keeps the records (Kanton 10 law 1/13 čl. 13)
and gives the canton's bodies data from them on request (čl. 14).

**The requirement.** The documents are enclosures of the applicant's own claim and no clause has the body obtain them. On the reading not taken, that the list
only says what the file must hold, a body that obtains the data itself honours both (`apart_if_anyone_may_supply`).

**OD čl. 6 st. 2** ('primjenjuju se odredbe Zakona o upravnom postupku, te drugi relevantni federalni i županijski propisi') stands beside st. 4 and does not say
that st. 4 gives way; it is read as repeating that the ZUP applies. If it made OD yield, the pair would be settled for the ZUP
(`settled_if_clause_yields`).

**Priority.** Two legal orders. The ZUP gives way only to a special *federal* law (čl. 2), written as `yields`; OD is a cantonal bylaw.
-/

namespace BihLaw.Findings.Bih4444

open BihLaw

/-- The documents of OD čl. 6 st. 4 a to d, the last only as the proof from the employment service. -/
inductive Document where
  | citizenship
  | childsBirthExtract
  | residence
  | employmentService
  deriving Repr, DecidableEq

/-- An unemployed mother's claim, looked at for one of the documents. -/
structure Application where
  document : Document
  /-- She is on the records of the employment service (item d asks for its proof only then). -/
  registeredUnemployed : Bool
  /-- The document is not enclosed. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the fact. -/
  officialRecord : Bool
  /-- She already holds the document. -/
  held : Bool
  deriving Repr

/-- What the body does about the missing document. -/
structure Handling where
  requiresOfApplicant : Bool
  /-- Obtains it, or the data it shows, itself. -/
  obtainsItself : Bool
  deriving Repr

/-- OD čl. 6 st. 4 a to d (quoted above). Conditions: one of these documents, that of the employment service for a registered mother; it is missing.
Compliant: the body requires it of the applicant. -/
def enclosure : Norm Application Handling :=
  { source :=
      { jurisdiction := .canton "10", rank := .bylaw, act := "Odluka o pravu na novčanu pomoć neuposlenoj rodilji"
        gazette := "Narodne novine Hercegbosanske županije 6/23", article := "čl. 6 st. 4" }
    enacted := 20230802
    scope := fun q => (q.document = .employmentService → q.registeredUnemployed = true) ∧ q.missing = true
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

/-- The two collide wherever both govern. -/
theorem collide {q : Application} (ha : enclosure.scope q) (hb : exOfficio.scope q) : Collide enclosure exOfficio q :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩

theorem unsettled : ¬ Settled enclosure exOfficio ∧ ¬ Settled exOfficio enclosure :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)

/-- An unemployed mother in Livno claims the aid. The birth is in the municipality's register; she encloses no extract and has none. -/
def witness : Application :=
  { document := .childsBirthExtract, registeredUnemployed := true, missing := true, officialRecord := true, held := false }

/-- OD čl. 6 st. 4 b has the body take the extract from her; ZUP čl. 158 st. 4 forbids it to require the extract and has it obtain the data. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide ⟨fun h => Document.noConfusion h, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-- The same for the proof that she is on the records of the employment service (item d). -/
theorem conflict_employment_service : GenuineConflict enclosure exOfficio :=
  ⟨{ witness with document := .employmentService }, collide ⟨fun _ => rfl, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-! ## Other readings and controls -/

/-- OD čl. 6 st. 4 under the reading **not** taken: met however the document comes into the file. -/
def enclosureByAnyone : Norm Application Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

/-- Under that reading a body that obtains the data itself honours both. -/
theorem apart_if_anyone_may_supply (q : Application) : ¬ Collide enclosureByAnyone exOfficio q :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- OD čl. 6 st. 4 if st. 2 made it give way to the ZUP. -/
def enclosureYielding : Norm Application Handling :=
  { enclosure with yields := fun src => src.act = "Zakon o upravnom postupku" }

/-- Then the ZUP prevails by an express clause and the pair is settled. -/
theorem settled_if_clause_yields : Settled exOfficio enclosureYielding := by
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
    · exact Jurisdiction.noConfusion h.1
    · exact h.1

/-- Control: a fact in no official record. -/
theorem apart_without_record (q : Application) (h : q.officialRecord = false) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Control: an applicant who already holds the document. -/
theorem apart_if_held (q : Application) (h : q.held = true) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans h)

end BihLaw.Findings.Bih4444
