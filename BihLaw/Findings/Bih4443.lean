import BihLaw.Defeasible

/-!
# BIH-4443: documents from official records with a claim for pay compensation during maternity leave in Kanton 10

The shape of BIH-1575 and BIH-4444.

* OD: Kanton 10, Odluka o pravu na naknadu umjesto plaće ženi-majci … (1/13, 6/15, 10/26). Točka VI st. 3: 'Uz zahtjev se prilaže slijedeća dokumentacija: a. Uvjerenje o državljanstvu,
  b. Izvod iz matične knjige rođenih za dijete, c. Prijava mjesta prebivališta-boravišta (izdana od MUP-a)'. St. 4, for a father: 'potrebno je dostaviti i sljedeću dokumentaciju: a. izvod iz
  matične knjige umrlih za majku, ili b. …'. Items d to f of st. 3 (employer, doctor, payslip) are left out.
* ZUP: FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22). Čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne
  isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.' Čl. 14 has
  the same duty to obtain.

**Both govern.** The canton's health insurance institute decides on the claim 'u prvom stupnju', and the Ministry on appeals (OD točka VI st. 1): it exercises a public power given to it by a
cantonal rule, and ZUP čl. 1 st. 1 and 3 binds the canton's bodies and institutions with public powers.

**The official records.** Births, deaths and citizenship: the registers are 'osnovne službene evidencije' kept by the municipality, extracts and certificates from them are public documents, and
whoever decides on a citizen's right 'dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti' (FBiH Zakon o matičnim knjigama čl. 2 st. 1, 3 st. 1, 6 st. 3, 7 st. 1). For the
residence the record stays a condition (`officialRecord`).

**The requirement.** The documents are enclosures of the applicant's own claim and no clause has the institute obtain them. On the reading not taken, that the list only says what the file must
hold, an institute that obtains the data itself honours both (`apart_if_anyone_may_supply`). Unlike the decision in BIH-4444, OD has no clause that applies the ZUP.

**Priority.** Two legal orders. The ZUP gives way only to a special *federal* law (čl. 2), written as `yields`; OD is a cantonal bylaw.
-/

namespace BihLaw.Findings.Bih4443

open BihLaw

/-- The documents of OD točka VI st. 3 a to c and st. 4 a. -/
inductive Document where
  | citizenship
  | childsBirthExtract
  | residence
  | mothersDeathExtract
  deriving Repr, DecidableEq

/-- A claim for the compensation, looked at for one of the documents. -/
structure Application where
  document : Document
  /-- The claimant is the father or adoptive father and the mother died (st. 4 a asks for the extract only then). -/
  motherDied : Bool
  /-- The document is not enclosed. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the fact. -/
  officialRecord : Bool
  /-- The claimant already holds the document. -/
  held : Bool
  deriving Repr

/-- What the institute does about the missing document. -/
structure Handling where
  requiresOfApplicant : Bool
  /-- Obtains it, or the data it shows, itself. -/
  obtainsItself : Bool
  deriving Repr

/-- OD točka VI st. 3 a to c, st. 4 a (quoted above). Conditions: one of these documents, the mother's death extract only for a father whose claim rests on her death; it is missing.
Compliant: the institute requires it of the applicant. -/
def enclosure : Norm Application Handling :=
  { source :=
      { jurisdiction := .canton "10", rank := .bylaw
        act := "Odluka o pravu na naknadu umjesto plaće ženi-majci, za vrijeme odsutnosti s posla radi trudnoće, porođaja i njege djeteta"
        gazette := "Narodne novine Hercegbosanske županije 1/13, 6/15, 10/26", article := "čl. VI st. 3" }
    enacted := 20151021
    scope := fun q => (q.document = .mothersDeathExtract → q.motherDied = true) ∧ q.missing = true
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: the fact is in an official record, the document is not before the institute, and the party would have to obtain it. Gives way to a special
federal law (čl. 2). Compliant: the institute does not require it and obtains the data itself. -/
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

/-- An employed mother in Livno claims the compensation. The birth is in the municipality's register; she encloses no extract and has none. -/
def witness : Application :=
  { document := .childsBirthExtract, motherDied := false, missing := true, officialRecord := true, held := false }

/-- OD točka VI st. 3 b has the institute take the extract from her; ZUP čl. 158 st. 4 forbids it to require the extract and has it obtain the data. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide ⟨fun h => Document.noConfusion h, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-- The same for a widower and the extract from the register of deaths (st. 4 a). -/
theorem conflict_widower : GenuineConflict enclosure exOfficio :=
  ⟨{ witness with document := .mothersDeathExtract, motherDied := true }, collide ⟨fun _ => rfl, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-! ## Other readings and controls -/

/-- OD točka VI st. 3 under the reading **not** taken: met however the document comes into the file. -/
def enclosureByAnyone : Norm Application Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

/-- Under that reading an institute that obtains the data itself honours both. -/
theorem apart_if_anyone_may_supply (q : Application) : ¬ Collide enclosureByAnyone exOfficio q :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- Control: a fact in no official record. -/
theorem apart_without_record (q : Application) (h : q.officialRecord = false) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Control: an applicant who already holds the document. -/
theorem apart_if_held (q : Application) (h : q.held = true) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans h)

end BihLaw.Findings.Bih4443
