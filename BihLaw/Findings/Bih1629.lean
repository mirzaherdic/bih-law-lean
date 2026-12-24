import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1629: a request for a permit to reconstruct a building without the cadastral extract (possession sheet): the
body calls on the investor to supply it and refuses the request without it (Unsko-sanski kanton, Zakon o prostornom
uređenju i građenju čl. 142 st. 2, st. 3 tač. c, čl. 110 st. 4–5), and may not require it of the investor but obtains
the data itself (FBiH Zakon o upravnom postupku čl. 158 st. 4, čl. 14)

Unsko-sanski kanton: Zakon o prostornom uređenju i građenju (ZPU; Službeni glasnik Unsko-sanskog kantona 8/25 –
prečišćeni tekst, 8/26; the law, 10/11, in force 5. 7. 2011; not an official consolidated text as it stands).
Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22, in the unofficial
consolidation in `corpus/`). Formalized in MH-1194; a twin of BIH-0852, BIH-0901 and BIH-0932.

* ZPU čl. 142 st. 2: "U postupku izdavanja odobrenja za rekonstrukciju postojeće građevine primjenjuju se odredbe ovog
  Zakona koje regulišu postupak izdavanja odobrenja za građenje."
* ZPU čl. 142 st. 3 tač. c: "Uz zahtjev u papirnoj i/ili elektronskoj formi za rekonstrukciju postojeće građevine
  prilaže se: … c) izvod iz katastarskog plana - posjedovni list,"
* ZPU čl. 110 st. 4: "Kada organ uprave nadležan za poslove građenja utvrdi da nisu dostavljeni propisani dokumenti uz
  zahtjev za izdavanje odobrenja za građenje, dužan je o tome pisano obavijestiti investitora u roku od 8 dana od dana
  podnošenja zahtjeva, te ga pozvati da zahtjev dopuni."
* ZPU čl. 110 st. 5: "Ukoliko investitor u ostavljenom roku, a najkasnije u roku od 15 dana od dana prijema pisane
  obavijesti ne otkloni nedostatke ili pisano ne obavijesti organ uprave nadležan za poslove građenja o nemogućnosti
  ispunjavanja potrebnih uslova u zadanom roku, nadležni organ rješenjem će odbiti zahtjev za izdavanje odobrenja za
  građenje."
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
  druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**Both govern.** The body decides on the request by a decision under the ZUP (ZPU čl. 110 st. 1, 3), and ZUP čl. 1 st.
1 binds "organi uprave kantona, kao i gradske i općinske službe za upravu" in every administrative matter.

**The document and the record.** That an administrative body keeps an official record of the facts the document shows
is a condition of the federal norm (`officialRecord`; ZUP čl. 169 st. 4: a record established by law or other
regulation). The two FBiH cadastre laws, in `corpus/` since MH-1464 and MH-1470, meet it where a survey and cadastre
exist: the municipal administrative body keeps the plans and the operat (Zakon o premjeru i katastru nekretnina čl. 17
st. 2, čl. 18 st. 3, čl. 20, 85; Zakon o premjeru i katastru zemljišta čl. 6 st. 2, čl. 8 st. 2, čl. 9 st. 2) and
records the users of the parcels in the operat (čl. 88 and 91 of the first, čl. 26 and 51 of the second). "Izvodi,
uvjerenja, kopije i drugi podaci iz katastra nekretnina imaju značaj javne isprave" (čl. 96 of the first; for the land
cadastre ZUP čl. 169 st. 1 and 3, with čl. 11 st. 1 of the second), so a plan sheet is covered though it is not called
a certificate. The condition is kept because neither law's text in `corpus/` has every amendment and whether the
parcel is recorded is a fact of the case.

**From čl. 110 to the reconstruction.** An investor who means to reconstruct must obtain a building permit (čl. 142
st. 1), and the rules on its procedure apply (st. 2). So the "propisani dokumenti" of čl. 110 st. 4 are, for a
reconstruction, those of čl. 142 st. 3. The situation type is requests for reconstruction; the list for a new building
(čl. 109 st. 2) has no cadastral extract.

**Čl. 62d st. 2** leaves "pribavljanje podataka po službenoj dužnosti" in the electronic procedure to a federal
regulation that is not in `corpus/`. The article itself does not oblige the body to obtain the extract.

**Conduct** is what the body does about the missing document only: the other enclosures may be asked for under both
acts. "Zahtijevati" is read as covering the call to supply the document and the refusal for want of it.

**Priority.** Two legal orders. ZPU čl. 110 st. 1 applies the ZUP "ako ovim Zakonom nije drugačije utvrđeno", so the
ZPU does not give way where it regulates the point. The ZUP gives way only to a special *federal* law (čl. 2: "samo
izuzetno, posebnim federalnim zakonom"; čl. 3), written as `yields`; cantonal rules must be "sukladna ovom zakonu"
(čl. 1 st. 2). The federal Zakon o prostornom planiranju (čl. 55 tač. 2) lists a cadastral extract for the building
permits of the federal Ministry only (čl. 40, 54), so it is no such law here. Nothing settles the pair
(`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1629

open BihLaw

/-- An investor's request for a permit to reconstruct an existing building (čl. 142). -/
structure Request where
  /-- the cadastral extract (possession sheet) is not enclosed (čl. 142 st. 3 tač. c) -/
  copyMissing : Bool
  /-- administrative bodies keep an official record of the facts the document shows (ZUP čl. 158 st. 4, čl. 169 st.
  4) -/
  officialRecord : Bool
  /-- the term left to complete the request has passed and the extract is still missing (čl. 110 st. 5) -/
  termPassed : Bool
  /-- the investor told the body in writing that they cannot meet the conditions in time (čl. 110 st. 5) -/
  inabilityNotified : Bool
  deriving Repr

/-- What the body does about the missing document. -/
structure Handling where
  /-- calls on the investor to supply it -/
  callsForCopy : Bool
  /-- refuses the request for want of it -/
  refusesForWant : Bool
  /-- obtains the data itself -/
  obtainsItself : Bool
  deriving Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 110 st. 4 with čl. 142 st. 2 and st. 3 tač. c (quoted above). Condition encoded: the prescribed extract is
not enclosed. Compliant: the body calls on the investor to supply it. -/
def callUp : Norm Request Handling :=
  { source := cantonSrc "čl. 110 st. 4",
    enacted := 20110705,
    scope := fun q => q.copyMissing = true,
    deontic := .duty fun _ h => h.callsForCopy = true }

/-- ZPU čl. 110 st. 5 with čl. 142 st. 2 (quoted above). Conditions encoded: the extract is missing, the term has
passed, and the investor has not notified the body in writing that they cannot meet the conditions. Compliant: the
body refuses the request. -/
def refusal : Norm Request Handling :=
  { source := cantonSrc "čl. 110 st. 5",
    enacted := 20110705,
    scope := fun q => q.copyMissing = true ∧ q.termPassed = true ∧ q.inabilityNotified = false,
    deontic := .duty fun _ h => h.refusesForWant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: the facts are in an official record of an administrative
body, the document showing them is not before the body, and no special federal law governs (čl. 2, `yields`).
Compliant: the body neither calls for the document nor refuses the request for want of it, and obtains the data
itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSrc "čl. 158 st. 4",
    scope := fun q => q.officialRecord = true ∧ q.copyMissing = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun _ h => h.callsForCopy = false ∧ h.refusesForWant = false ∧ h.obtainsItself = true }

/-- An investor in Bihać asks for a permit to reconstruct a house and encloses no possession sheet; the term passes
without it or a notice. -/
def witness : Request :=
  { copyMissing := true, officialRecord := true, termPassed := true, inabilityNotified := false }

/-- The call collides with the ZUP on every request without the document, where the facts are in an official record. -/
theorem collide_callUp (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true) :
    Collide callUp exOfficio q := by
  refine ⟨Norm.applies_of_no_exceptions rfl hm, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.1.symm.trans h1)

theorem collide_refusal (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true)
    (ht : q.termPassed = true) (hn : q.inabilityNotified = false) :
    Collide refusal exOfficio q := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, ht, hn⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.2.1.symm.trans h1)

/-- The witness in words: an investor asks for a permit to reconstruct a house without the possession sheet. ZPU čl.
110 st. 4 obliges the body to call on them to supply it; ZUP čl. 158 st. 4 forbids requiring a party to obtain a
public document on facts in official records and has the body obtain the data. Two legal orders; the cantonal norm
does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict callUp exOfficio :=
  ⟨witness, collide_callUp witness rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The same request once the term has passed: ZPU čl. 110 st. 5 obliges the body to refuse it, and the ZUP to obtain
the data and go on. -/
theorem conflict_refusal : GenuineConflict refusal exOfficio :=
  ⟨witness, collide_refusal witness rfl rfl rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- Control: if no administrative body kept an official record of the facts, the ZUP would forbid neither. -/
theorem no_collision_without_record (q : Request) (h : q.officialRecord = false) :
    ¬ Collide callUp exOfficio q ∧ ¬ Collide refusal exOfficio q :=
  ⟨fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1),
    fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1)⟩

end BihLaw.Findings.Bih1629
