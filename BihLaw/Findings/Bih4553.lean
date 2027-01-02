import BihLaw.Defeasible

/-!
# BIH-4553: request to recognise a foreign school certificate in Kanton Sarajevo: the applicant encloses an extract from the register of births (Pravilnik 10/25 čl. 7 st. 1 tač. d) vs it may not be asked of a party and the body obtains the data (FBiH Zakon o upravnom postupku čl. 158 st. 4)

Formalized in MH-3828, on the shape of BIH-1191 and BIH-1979.

* Rulebook (Službene novine Kantona Sarajevo 10/25, 29/26) čl. 7 st. 1: 'Podnosilac zahtjeva uz zahtjev za nostrifikaciju odnosno
  ekvivalenciju inostrane svjedodžbe, prilaže: … d) izvod iz matične knjige rođenih;'. St. 4 applies the ZUP (2/98, 48/99, 61/22). Čl. 8 st. 1: the
  time to decide runs from an 'uredan' request.
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne
  isprave o činjenicama o kojima organi uprave i institucije … vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj
  dužnosti.' The same duty to obtain the data: čl. 14.
* Zakon o matičnim knjigama (37/12, 80/14) čl. 2 st. 1: the registers are 'osnovne službene evidencije'; čl. 3 st. 1: extracts are public
  documents; čl. 7 st. 1: municipalities and cities keep them; čl. 6 st. 3: bodies deciding on a citizen's request obtain the proof themselves.

**Readings.** (1) 'Prilaže' puts the extract on the applicant; no provision has the Ministry complete the file. If it might, nothing would
collide (`apart_if_ministry_may_supply`). (2) The reference to the ZUP in čl. 7 st. 4 orders nothing between the two: the ZUP binds the
Ministry of its own force (čl. 1 st. 1), and st. 1 tač. d would be left without effect for everyone born here.

**Priority.** Two legal orders, and the ZUP gives way only to a special federal law (čl. 2), so nothing settles the pair.
-/

namespace BihLaw.Findings.Bih4553

open BihLaw

/-- A request before the Ministry with no extract from the register of births in the file. -/
structure Request where
  /-- recognition of a foreign school certificate (rulebook čl. 1, 5) that is subject to it (not one of čl. 10: former SFRJ, until 6. 4. 1992) -/
  recognition : Bool
  /-- in another matter: birth data are needed for the decision -/
  otherNeedsBirthData : Bool
  /-- the birth is entered in a register kept by a municipality or city in the Federation -/
  federationRegister : Bool
  /-- the applicant already has the extract and need not obtain it -/
  holdsExtract : Bool
  deriving Repr

/-- What the Ministry does about the missing extract. -/
structure Handling where
  requiresOfApplicant : Bool
  obtainsItself : Bool
  deriving Repr

/-- Rulebook čl. 7 st. 1 tač. d (quoted above). Condition: a request for recognition. Compliant: the extract is required of the applicant. -/
def enclosure : Norm Request Handling :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .bylaw,
        act := "Pravilnik o nostrifikaciji i ekvivalenciji inostranih svjedodžbi/obrazovnih isprava u osnovnoj i srednjoj školi",
        gazette := "Službene novine Kantona Sarajevo 10/25, 29/26", article := "čl. 7 st. 1 tač. d" }
    enacted := 20250314
    scope := fun r => r.recognition = true
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: a body decides in the administrative procedure (every situation); the birth data are needed
(for recognition the rulebook itself asks for them); an official record of them is kept in the Federation; the party would have to obtain the
document ('da pribavljaju'). Compliant: not asked of the party, and obtained by the body. Čl. 2: gives way to a special federal law. -/
def noDemand : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 158 st. 4" }
    scope := fun r => (r.recognition = true ∨ r.otherNeedsBirthData = true) ∧ r.federationRegister = true ∧ r.holdsExtract = false
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfApplicant = false ∧ h.obtainsItself = true }

/-- A citizen born in Sarajevo who finished the eighth grade in Vienna and has no extract. -/
def witness : Request :=
  { recognition := true, otherNeedsBirthData := false, federationRegister := true, holdsExtract := false }

/-- The witness in words: a citizen whose birth is entered in a municipal register in Sarajevo asks the Ministry to recognise a certificate of the
eighth grade from Vienna and encloses no extract. The rulebook makes the Ministry require it of the applicant; the ZUP forbids that and makes
the Ministry obtain the data from the municipality. -/
theorem conflict : GenuineConflict enclosure noDemand :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.2.1.symm.trans h.1)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- Control: a birth on record only abroad is outside the federal ban. -/
theorem apart_without_record (r : Request) (h : r.federationRegister = false) : ¬ Collide enclosure noDemand r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

/-- Control: an applicant who already has the extract obtains nothing. -/
theorem apart_if_held (r : Request) (h : r.holdsExtract = true) : ¬ Collide enclosure noDemand r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.2)

/-- The rulebook under the reading **not** taken: the list names what the file must hold, whoever supplies it. -/
def enclosureFromAnyone : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

theorem apart_if_ministry_may_supply (r : Request) : ¬ Collide enclosureFromAnyone noDemand r :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

end BihLaw.Findings.Bih4553
