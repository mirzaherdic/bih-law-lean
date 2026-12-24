import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1191: Request for recognition of a foreign qualification in Zapadnohercegovački kanton after a change of name: the applicant must enclose a certified copy of the marriage certificate or another document proving the change (Zakon o priznavanju inozemnih obrazovnih kvalifikacija čl. 7 st. 1 tač. g) vs a party may not be required to obtain public documents on facts in official records (FBiH Zakon o upravnom postupku čl. 158 st. 4, čl. 14)

Formalized in MH-944; the shape of BIH-0947. Cantonal law ("REC"): Narodne novine Županije Zapadnohercegovačke 17/18. Federal laws:
Zakon o upravnom postupku ("ZUP", Službene novine Federacije BiH 2/98, 48/99, 61/22) and Zakon o matičnim knjigama ("MK", 37/12, 80/14).

* REC čl. 7 st. 1: 'Zahtjev za priznavanje se podnosi Ministarstvu, a uz navedeni zahtjev se prilaže: … g) ovjerena preslika vjenčanog
  lista ili drugog dokumenta kojim se dokazuje promjena imena i/ ili prezimena, ako je do promjene došlo'.
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne
  isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim
  činjenicama pribavljaju se po službenoj dužnosti.' (čl. 14 has the same duty to obtain.)

**The requirement.** 'Uz zahtjev se prilaže' is a requirement on the one who files the request (REC čl. 6), and REC has the Ministry
enforce it: the administrative check establishes 'je li uz podneseni zahtjev dostavljena sva potrebna i valjana dokumentacija' (čl. 8
st. 2), and the responsible person in the Ministry is fined for acting contrary to čl. 8 (čl. 18 st. 3). REC has no clause by which the
Ministry obtains the document. On the reading **not** taken, that the list only says what the file must hold in the end, a Ministry that
obtains the document itself honours both (`apart_if_anyone_may_supply`).

**The official record.** Marriages and changes of name are entered in the registers, which are 'osnovne službene evidencije o ličnim
stanjima građana' (MK čl. 2 st. 1 and 2, čl. 23 st. 1 tač. 1: the spouses' statements on their surname) kept by the administrative body
of the municipality or city (čl. 7 st. 1); extracts and certificates from them are 'javne isprave' (čl. 3 st. 1). MK čl. 6 st. 3 adds that
bodies deciding on a citizen's request 'dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti'. The doubt left
open in BIH-0947, whether such a record exists, does not arise for an entered marriage. A change of name made abroad and not entered here
stays outside the federal norm (`apart_without_record`).

**An applicant who holds the document.** The ZUP forbids requiring a party to *obtain* ('pribavljaju') it. Whether asking for a copy of
one the party already holds is caught is doubtful; that case is left out of the federal norm (`held`, `apart_if_held`).

**Priority.** Two legal orders. REC čl. 14 applies the ZUP 'ako ovim zakonom nije drugačije određeno', so REC does not give way; the ZUP gives
way only to a special *federal* law (čl. 2), written as `yields`, and cantonal rules of procedure must conform to it (čl. 1 st. 2).
-/

namespace BihLaw.Findings.Bih1191

/-- A request for recognition of a foreign qualification. -/
structure Request where
  /-- The applicant's name or surname has changed ('ako je do promjene došlo'). -/
  nameChanged : Bool
  /-- No document proving the change is enclosed. -/
  missing : Bool
  /-- An administrative body keeps an official record of the change (ZUP čl. 158 st. 4; MK čl. 2). -/
  officialRecord : Bool
  /-- The applicant already holds the document. -/
  held : Bool
  deriving Repr

/-- What the Ministry does about the missing document. -/
structure Handling where
  /-- Requires the applicant to supply it. -/
  requiresOfApplicant : Bool
  /-- Obtains it, or the data it shows, itself. -/
  obtainsItself : Bool
  deriving Repr

def recSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o priznavanju inozemnih obrazovnih kvalifikacija",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/18", article := "čl. 7 st. 1 tač. g" }

def zupSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 158 st. 4" }

/-- REC čl. 7 st. 1 tač. g with čl. 8 st. 2 (quoted above). Conditions: the name has changed and the proof is missing. Compliant: the
Ministry requires it of the applicant. -/
def enclosure : Norm Request Handling :=
  { source := recSource
    scope := fun q => q.nameChanged = true ∧ q.missing = true
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: the change is a fact in an official record, the document showing it is not before the
Ministry, and the party would have to obtain it. Gives way to a special federal law (čl. 2). Compliant: the Ministry does not require it of
the applicant and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSource
    scope := fun q => q.nameChanged = true ∧ q.officialRecord = true ∧ q.missing = true ∧ q.held = false
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfApplicant = false ∧ h.obtainsItself = true }

/-- Every change of name in an official record whose proof the applicant neither encloses nor holds. -/
theorem collide_of (q : Request) (hn : q.nameChanged = true) (hm : q.missing = true) (ho : q.officialRecord = true)
    (hh : q.held = false) : Collide enclosure exOfficio q :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hn, hm⟩, Norm.applies_of_no_exceptions rfl ⟨hn, ho, hm, hh⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩

def witness : Request := { nameChanged := true, missing := true, officialRecord := true, held := false }

/-- The witness in words: a person who took a spouse's surname at a marriage in Široki Brijeg in 2022, entered in the municipality's
register of marriages, asks for recognition of a diploma issued in Zagreb in the birth surname, and encloses no extract from the register,
having none. REC čl. 7 st. 1 tač. g, checked under čl. 8 st. 2, has the Ministry require a certified copy of the applicant; ZUP čl. 158
st. 4 forbids that and has the Ministry obtain the data. Two legal orders; REC does not give way, and the ZUP gives way only to a special
federal law. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- REC čl. 7 st. 1 tač. g under the reading **not** taken: met however the document comes into the file. -/
def enclosureByAnyone : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

/-- Under that reading a Ministry that obtains the document itself honours both. -/
theorem apart_if_anyone_may_supply (q : Request) : ¬ Collide enclosureByAnyone exOfficio q :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- Control: a change that no administrative body here has on record. -/
theorem apart_without_record (q : Request) (h : q.officialRecord = false) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

/-- Control: an applicant who already holds the document. -/
theorem apart_if_held (q : Request) (h : q.held = true) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.2.symm.trans h)

end BihLaw.Findings.Bih1191
