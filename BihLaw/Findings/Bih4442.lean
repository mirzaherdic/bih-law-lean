import BihLaw.Defeasible

/-!
# BIH-4442: documents from official records with a request for the child allowance of Kanton 10

Formalized in MH-3765; the shape of BIH-1575 and BIH-4444.

* OD: Kanton 10, Odluka o dječjem doplatku (10/26). Čl. 7 st. 4: 'Osnovnom dokumentacijom, koja se obvezno prilaže uz zahtjev za priznavanje prava na dječji
  doplatak, dokazuje se ispunjavanje osnovnih uvjeta … b) Izvadak iz matične knjige rođenih za svako dijete; c) Uvjerenje o državljanstvu korisnika; d)
  Uvjerenje o mjestu prebivališta-boravišta izdano od nadležnog ministarstva unutarnjih poslova …; e) [the same for the child]'. St. 9: 'mora biti u originalu
  ili ovjerenoj preslici'. Items a and f to i are left out.
* ZUP: FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22). Čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da
  pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.' Čl. 14 has the same duty to obtain.

**Both govern.** The cantonal health insurance institute decides by a ruling open to appeal to the ministry (OD čl. 7 st. 1). ZUP čl. 1 st. 3 binds
'ustanove i druga pravna lica kad u obavljanju javnih ovlasti … koje su im povjerene zakonom ili propisom gradskog ili općinskog vijeća rješavaju u upravnim
stvarima'. The power over this allowance is given by a decision of the canton's Assembly, which these words do not name; but OD čl. 7 st. 6 applies the ZUP
to the procedure in any case.

**OD čl. 7 st. 6** applies the ZUP 'ako Odlukom nije drukčije određeno'. ZUP čl. 2 leaves other rules of procedure to a 'posebnim federalnim zakonom' only, and
čl. 1 st. 2 wants the cantons' additional rules 'sukladna ovom zakonu'. So the clause cannot displace the ZUP where the ZUP binds by its own force. The reading
not taken, that the ZUP reaches the institute only through st. 6 and with its reservation, settles the pair for OD (`settled_if_zup_applies_only_by_reference`).

**The official records.** Births and citizenship: the registers are 'osnovne službene evidencije' kept by the municipality, extracts and certificates from them
are public documents, and 'organi uprave i drugi organi ili pravna lica' that decide on a citizen's right 'dužni su dokaz o tim činjenicama i podacima
pribaviti po službenoj dužnosti' (FBiH Zakon o matičnim knjigama čl. 2 st. 1, 3 st. 1, 6 st. 3, 7 st. 1). Residence: the cantonal ministry of the
interior keeps the record (state Zakon o prebivalištu i boravištu čl. 5 st. 1, 11 st. 3).

**The requirement.** The documents are enclosures of the applicant's own request, 'obvezno', and no clause has the institute obtain them. On the reading not
taken, that the list only says what the file must hold, an institute that obtains the data itself honours both (`apart_if_anyone_may_supply`).

**Priority.** Two legal orders. The ZUP gives way only to a special *federal* law (čl. 2), written as `yields`; OD is a cantonal bylaw.
-/

namespace BihLaw.Findings.Bih4442

open BihLaw

/-- The documents of OD čl. 7 st. 4 b to e. -/
inductive Document where
  | childsBirthExtract
  | applicantsCitizenship
  | applicantsResidence
  | childsResidence
  deriving Repr, DecidableEq

/-- OD čl. 7 st. 7: 'S iznimkom dokaza o rođenju i identitetu djeteta i dokazu o državljanstvu korisnika', the basic documents are enclosed again. -/
def Document.AskedAgain : Document → Prop
  | .childsBirthExtract => False
  | .applicantsCitizenship => False
  | .applicantsResidence => True
  | .childsResidence => True

/-- A request for the allowance, looked at for one of the documents. -/
structure Application where
  document : Document
  /-- A renewed request (st. 7), not the first one. -/
  renewed : Bool
  /-- The document is not enclosed. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the fact. -/
  officialRecord : Bool
  /-- The applicant already holds the document. -/
  held : Bool
  deriving Repr

/-- What the institute does about the missing document. -/
structure Handling where
  requiresOfApplicant : Bool
  /-- Obtains it, or the data it shows, itself. -/
  obtainsItself : Bool
  deriving Repr

/-- OD čl. 7 st. 4 b to e, 7 (quoted above). Conditions: one of these documents, at a renewed request only one that is asked again; it is missing.
Compliant: the institute requires it of the applicant. -/
def enclosure : Norm Application Handling :=
  { source :=
      { jurisdiction := .canton "10", rank := .bylaw, act := "Odluka o dječjem doplatku"
        gazette := "Narodne novine Hercegbosanske županije 10/26", article := "čl. 7 st. 4" }
    enacted := 20260818
    scope := fun q => (q.renewed = true → q.document.AskedAgain) ∧ q.missing = true
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: the fact is in an official record, the document is not before the institute, and the party would have to
obtain it. Gives way to a special federal law (čl. 2). Compliant: the institute does not require it and obtains the data itself. -/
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

/-- A parent in Livno asks for the allowance for the first time. The birth is in the municipality's register; no extract is enclosed and the parent has none. -/
def witness : Application :=
  { document := .childsBirthExtract, renewed := false, missing := true, officialRecord := true, held := false }

/-- OD čl. 7 st. 4 b has the institute take the extract from the parent; ZUP čl. 158 st. 4 forbids it to require the extract and has it obtain the data. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide ⟨fun h => Bool.noConfusion h, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-- The same for the certificate of the parent's residence, also at a renewed request (st. 7). -/
theorem conflict_residence_renewed : GenuineConflict enclosure exOfficio :=
  ⟨{ witness with document := .applicantsResidence, renewed := true }, collide ⟨fun _ => trivial, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-! ## Other readings and controls -/

/-- OD čl. 7 st. 4 under the reading **not** taken: met however the document comes into the file. -/
def enclosureByAnyone : Norm Application Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

/-- Under that reading an institute that obtains the data itself honours both. -/
theorem apart_if_anyone_may_supply (q : Application) : ¬ Collide enclosureByAnyone exOfficio q :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- The ZUP if it reached the institute only through OD čl. 7 st. 6, 'ako Odlukom nije drukčije određeno'. -/
def exOfficioByReference : Norm Application Handling :=
  { exOfficio with yields := fun src => src.act = "Odluka o dječjem doplatku" }

/-- Then OD prevails by an express clause and the pair is settled. -/
theorem settled_if_zup_applies_only_by_reference : Settled enclosure exOfficioByReference := by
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

end BihLaw.Findings.Bih4442
