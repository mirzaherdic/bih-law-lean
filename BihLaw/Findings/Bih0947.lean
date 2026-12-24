import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0947: a request for legalisation without the copy of the cadastral plan or the possession sheet: the applicant must supply them (TK Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina čl. 7 st. 1, čl. 5 st. 2), and the body may not require them but obtains the data itself (FBiH Zakon o upravnom postupku čl. 158 st. 4, čl. 14)

Tuzlanski kanton: Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina (LEG; Službene novine Tuzlanskog
kantona 3/26, official consolidated text). Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98,
48/99, 61/22, in the unofficial consolidation in `corpus/`). Formalized in MH-902; the twin of BIH-0852 and BIH-0901.

* LEG čl. 7 st. 1: "Uz zahtjev za legalizaciju prilaže se: - kopija katastarskog plana, - posjedovni list."
* LEG čl. 5 st. 2: "Dokumenti koji se prilažu uz zahtjev za legalizaciju, predviđeni člankom 7. ovog zakona, mogu se naknadno
  priložiti, najkasnije u roku od 6 mjeseci od dana podnošenja zahtjeva."
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge
  javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije.
  Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**The requirement.** Unlike the laws of BIH-0852 and BIH-0901, LEG has no call to complete the request of its own. What it has is a
requirement on the applicant: the documents are enclosures of the applicant's request, čl. 5 st. 2 sets the last day by which the
applicant may still enclose them, and čl. 7 st. 3 names the owner as the one who encloses ("vlasnik … je obvezan podnijeti zahtjev …,
uz koji prilaže i sljedeću dokumentaciju", 'i' adding to st. 1). A request without them is incomplete, and the body must then set the
applicant a term to complete it (ZUP čl. 67 st. 1, applied by LEG čl. 13 st. 3). So the body that applies čl. 7 st. 1 requires the
documents of the applicant. LEG has no clause by which it obtains them.

**Reading not taken.** 'Prilaže se' is passive; read as satisfied by whoever puts the documents in the file, čl. 7 st. 1 is honoured by a
body that obtains them itself, and nothing collides (`apart_if_anyone_may_supply`).

**The documents.** Under ZUP čl. 169 st. 1 and 3 documents issued on facts in an official record, whatever their name, have the force of
public documents. That an administrative body keeps an official record of the facts the document shows is a condition of the
federal norm (`officialRecord`; čl. 169 st. 4: a record established by law or other regulation). Read in MH-1202, the cross-check: the Zakon o
premjeru i katastru zemljišta has the municipal administrative body keep the land cadastre (čl. 9 st. 2, 10 st. 1, 55 st. 1) and
issue from it a 'kopiju plana, prepis podataka iz katastarskog operata ili drugu ispravu' (čl. 11 st. 1).

**Buildings built by 1 June 1974** have their own list (čl. 7 st. 5, 'Iznimno'), which is an exception here; it asks for a copy of the
cadastral plan too, with the building drawn in, and is not modelled.

**Priority.** Two legal orders. The ZUP gives way only to a special *federal* law (čl. 2), written as `yields`. LEG čl. 13 st. 3 applies the
ZUP in the procedure and does not say that LEG gives way; read as if it did, the pair is settled for the ZUP
(`settled_if_13_yields`).
-/

namespace BihLaw.Findings.Bih0947

open BihLaw

/-- The two documents of čl. 7 st. 1. -/
inductive Document where
  | cadastralPlanCopy
  | possessionSheet
  deriving DecidableEq, Repr

/-- A request for legalisation, looked at for one of the two documents. -/
structure Request where
  document : Document
  /-- the document is not in the file -/
  missing : Bool
  /-- administrative bodies keep an official record of the facts it shows (ZUP čl. 158 st. 4, čl. 169 st. 4) -/
  officialRecord : Bool
  /-- the building was built by 1 June 1974 (LEG čl. 7 st. 5) -/
  builtBy1974 : Bool
  deriving Repr

/-- What the body does about the missing document. -/
structure Handling where
  /-- requires the applicant to supply it -/
  requiresOfApplicant : Bool
  /-- obtains it, or the data it shows, itself -/
  obtainsItself : Bool
  deriving Repr

def legSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
    gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- LEG čl. 7 st. 1 with čl. 5 st. 2 (quoted above). Condition encoded: a prescribed enclosure is missing. Exception: the buildings of
čl. 7 st. 5. Compliant: the body requires it of the applicant. -/
def enclosure : Norm Request Handling :=
  { source := legSrc "čl. 7 st. 1",
    scope := fun q => q.missing = true,
    exceptions := [{ source := legSrc "čl. 7 st. 5", holds := fun q => q.builtBy1974 = true }],
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: the facts are in an official record of an administrative body, and the
document showing them is not before the body. Gives way to a special federal law (čl. 2). Compliant: the body does not require it of
the applicant, and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSrc "čl. 158 st. 4",
    scope := fun q => q.officialRecord = true ∧ q.missing = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun _ h => h.requiresOfApplicant = false ∧ h.obtainsItself = true }

theorem enclosure_applies (q : Request) (hm : q.missing = true) (h74 : q.builtBy1974 = false) : enclosure.applies q := by
  refine ⟨hm, ?_⟩
  intro e he
  simp only [enclosure, List.mem_singleton] at he
  subst he
  intro h
  exact Bool.noConfusion (h74.symm.trans h)

/-- The two duties collide on either document, where the facts are in an official record. -/
theorem collide_of (q : Request) (hm : q.missing = true) (ho : q.officialRecord = true) (h74 : q.builtBy1974 = false) :
    Collide enclosure exOfficio q := by
  refine ⟨enclosure_applies q hm h74, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.1.symm.trans h1)

/-- A house built in the 1990s; the request encloses no possession sheet. -/
def witness : Request := { document := .possessionSheet, missing := true, officialRecord := true, builtBy1974 := false }

/-- The witness in words: the owner of a house built without a permit asks the municipal service for legalisation without the
possession sheet, the extract stating who is recorded as possessor. LEG čl. 7 st. 1 makes it an enclosure the applicant must supply,
within six months at the latest; ZUP čl. 158 st. 4 forbids requiring from a party a public document on facts in official records and
has the service obtain the data. Two legal orders; the cantonal norm does not give way, and the ZUP gives way only to a special
federal law. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- Čl. 7 st. 1 under the reading **not** taken: met however the document comes into the file. -/
def enclosureByAnyone : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

/-- Under that reading a body that obtains the document itself honours both. -/
theorem apart_if_anyone_may_supply (q : Request) : ¬ Collide enclosureByAnyone exOfficio q :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- Čl. 7 st. 1 under another reading **not** taken: čl. 13 st. 3 makes LEG give way to the ZUP. -/
def enclosureYielding : Norm Request Handling :=
  { enclosure with yields := fun src => src.act = "Zakon o upravnom postupku" }

/-- Under that reading the ZUP prevails by an express clause and there is no defect. -/
theorem settled_if_13_yields : Settled exOfficio enclosureYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact Jurisdiction.noConfusion h.1
    | inr h => exact h.1

/-- Control: if no administrative body kept an official record of the facts, the ZUP would not forbid the requirement. -/
theorem apart_without_record (q : Request) (h : q.officialRecord = false) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

end BihLaw.Findings.Bih0947
