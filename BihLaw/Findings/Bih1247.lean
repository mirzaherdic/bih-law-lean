import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1247: Request for recognition of a foreign school document in Kanton 10: the Ministry may ask the applicant for a birth certificate or a certificate of citizenship (Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava čl. 8 st. 2) vs a party may not be required to obtain public documents on facts in official records (FBiH Zakon o upravnom postupku čl. 158 st. 4, čl. 14)

Formalized in MH-964; the shape of BIH-1191, with a permission in place of its duty. Cantonal law ("REC"): Narodne novine Hercegbosanske
županije 11/06 with 5/09 applied (paragraphs counted by position). Federal laws: Zakon o upravnom postupku ("ZUP", Službene novine
Federacije BiH 2/98, 48/99, 61/22) and Zakon o matičnim knjigama ("MK", 37/12, 80/14).

* REC čl. 8 st. 2: 'Ministarstvo u postupku nostrifikacije i ekvivalencije može, ukoliko ocijeni za potrebito, od podnositelja zahtjeva
  tražiti obrazovnu ispravu o prethodno završenom razredu, odnosno obrazovanju, kao i druge relevantne dokaze važne za vođenje i okončanje
  postupka (rodni list, uvjerenje o državljanstvu i slično).'
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne
  isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim
  činjenicama pribavljaju se po službenoj dužnosti.' (čl. 14 has the same duty to obtain.)

**Both govern.** The Ministry decides on recognition in an administrative procedure (REC čl. 18, 19; ZUP čl. 1 st. 1).

**The official record.** Births and citizenship are entered in the 'matična knjiga rođenih' and the 'matična knjiga državljana', which are
'osnovne službene evidencije o ličnim stanjima građana' (MK čl. 2 st. 1) kept by the municipality or city (čl. 7 st. 1); extracts and
certificates from them are 'javne isprave' (čl. 3 st. 1). MK čl. 6 st. 3 adds that bodies deciding on a citizen's request 'dužni su dokaz o
tim činjenicama i podacima pribaviti po službenoj dužnosti'. A person born abroad and not entered here stays outside the federal norm
(`apart_without_record`), and so do foreign school documents, which REC čl. 8 lets the Ministry ask for as well.

**What the permission allows.** 'Od podnositelja zahtjeva tražiti' a named certificate is to require it of the applicant: the Ministry asks
because it finds the proof needed, and without it the request fails. The assessment ('ukoliko ocijeni za potrebito') is a fact of the
procedure, the Ministry having made it (`assessedNeeded`), not a term the theorem decides. The ZUP forbids requiring a party to *obtain*
('pribavljaju') a document; asking for one the applicant already holds may not be caught, and is left out of the federal norm (`held`,
`apart_if_held`). On the reading **not** taken, that 'tražiti' only covers such documents, nothing collides (`apart_if_only_held`); the text
draws no such line.

**Shape.** A permission against a prohibition: the Ministry honours both by not using the permission and obtaining the data itself
(`both_can_be_met`).

**Priority.** Two legal orders. REC čl. 19 applies the ZUP 'ako ovim Zakonom nije drugačije određeno', so REC does not give way; the ZUP gives
way only to a special *federal* law (čl. 2), written as `yields`, and cantonal rules of procedure must conform to it (čl. 1 st. 2). REC čl. 19
cites the ZUP of 2/98 and 48/99, before 61/22 wrote čl. 158 st. 4; the ZUP binds the cantonal bodies of its own force (čl. 1 st. 1), so the
finding does not depend on that citation being a dynamic one.
-/

namespace BihLaw.Findings.Bih1247

/-- A request for recognition, and one certificate (of birth or of citizenship) that is not in the file. -/
structure Request where
  /-- The Ministry has found the certificate needed ('ukoliko ocijeni za potrebito'). -/
  assessedNeeded : Bool
  /-- The certificate is not enclosed. -/
  missing : Bool
  /-- An administrative body keeps an official record of the fact (ZUP čl. 158 st. 4; MK čl. 2). -/
  officialRecord : Bool
  /-- The applicant already holds the certificate. -/
  held : Bool
  deriving Repr

/-- What the Ministry does about it. -/
structure Handling where
  /-- Requires the applicant to supply it. -/
  requiresOfApplicant : Bool
  /-- Obtains it, or the data it shows, itself. -/
  obtainsItself : Bool
  deriving Repr

def recSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava",
    gazette := "Narodne novine Hercegbosanske županije 11/06, 5/09", article := "čl. 8 st. 2" }

def zupSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 158 st. 4" }

/-- REC čl. 8 st. 2 (quoted above). Conditions: the certificate is missing and the Ministry has found it needed. Allowed: requiring it of
the applicant. -/
def mayAsk : Norm Request Handling :=
  { source := recSource
    scope := fun q => q.assessedNeeded = true ∧ q.missing = true
    deontic := .permission fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: the fact is in an official record, the certificate is not before the Ministry, and the
party would have to obtain it. Gives way to a special federal law (čl. 2). Compliant: the Ministry does not require it of the applicant and,
if it needs the fact, obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSource
    scope := fun q => q.officialRecord = true ∧ q.missing = true ∧ q.held = false
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun q h => h.requiresOfApplicant = false ∧ (q.assessedNeeded = true → h.obtainsItself = true) }

/-- Every certificate on a fact in an official record that the Ministry finds needed and the applicant neither encloses nor holds. -/
theorem collide_of (q : Request) (hn : q.assessedNeeded = true) (hm : q.missing = true) (ho : q.officialRecord = true)
    (hh : q.held = false) : Collide mayAsk exOfficio q :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hn, hm⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm, hh⟩,
    { requiresOfApplicant := true, obtainsItself := false }, rfl, fun h => Bool.noConfusion h.1⟩

def witness : Request := { assessedNeeded := true, missing := true, officialRecord := true, held := false }

/-- The witness in words: a citizen born in Livno and entered in its register of births finished secondary school in Split and asks for
recognition of the document. The Ministry finds a birth certificate needed; the applicant has none. REC čl. 8 st. 2 lets the Ministry ask
the applicant for it; ZUP čl. 158 st. 4 forbids that and has the Ministry obtain the data. Two legal orders; REC does not give way, and the
ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict mayAsk exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The Ministry can honour both: it obtains the data itself and asks the applicant for nothing. -/
theorem both_can_be_met (q : Request) :
    ∃ h : Handling, h.requiresOfApplicant = false ∧ (q.assessedNeeded = true → h.obtainsItself = true) :=
  ⟨{ requiresOfApplicant := false, obtainsItself := true }, rfl, fun _ => rfl⟩

/-- REC čl. 8 st. 2 under the reading **not** taken: only certificates the applicant already holds. -/
def mayAskForHeld : Norm Request Handling :=
  { mayAsk with scope := fun q => q.assessedNeeded = true ∧ q.missing = true ∧ q.held = true }

theorem apart_if_only_held (q : Request) : ¬ Collide mayAskForHeld exOfficio q :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans ha.1.2.2)

/-- Control: a fact no administrative body here has on record (a person born abroad and not entered here). -/
theorem apart_without_record (q : Request) (h : q.officialRecord = false) : ¬ Collide mayAsk exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Control: an applicant who already holds the certificate. -/
theorem apart_if_held (q : Request) (h : q.held = true) : ¬ Collide mayAsk exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans h)

end BihLaw.Findings.Bih1247
