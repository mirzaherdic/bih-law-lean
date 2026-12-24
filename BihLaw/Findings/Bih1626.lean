import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1626: a request for a removal permit without the copy of the up-to-date cadastral plan: the service calls on the
owner to supply it and dismisses the request without it (Županija Posavska, Zakon o prostornom uređenju i građenju čl.
153 st. 3, čl. 154 st. 3–4), and may not require it of the owner but obtains the data itself (FBiH Zakon o upravnom
postupku čl. 158 st. 4, čl. 14)

Županija Posavska: Zakon o prostornom uređenju i građenju Županije Posavske (ZPU; Narodne novine Županije Posavske
6/16, 10/19, 9/24; in force 26. 7. 2016; not an official consolidated text). Federation: Zakon o upravnom postupku
(ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22, in the unofficial consolidation in `corpus/`). Formalized in
MH-1194; a twin of BIH-0852, BIH-0901 and BIH-0932.

* ZPU čl. 153 st. 3, first indent: "Uz zahtjev za uklanjanje građevine vlasnik prilaže: – preslik ažurnog katastarskog
  plana sa podacima o korisnicima predmetne i susjednih parcela,"
* ZPU čl. 154 st. 1: "U postupku izdavanja odobrenja za uklanjanje građevine primjenjuje se Zakon o upravnom
  postupku."
* ZPU čl. 154 st. 3: "Kada nadležna gradska/općinska služba utvrdi da nisu dostavljeni propisani dokumenti uz zahtjev
  za izdavanje odobrenja za uklanjanje, dužan je o tome pismeno izvijestiti podnositelja zahtjeva, najkasnije u roku
  od 8 dana od dana podnošenja zahtjeva, te ga pozvati da zahtjev dopuni."
* ZPU čl. 154 st. 4: "Ukoliko podnositelj zahtjeva u ostavljenom roku, a najkasnije u roku od 15 dana od dana prijema
  pismene obavijesti ne ispuni sve uvjete ili pismeno ne obavijesti nadležnu gradsku/općinsku službu o nemogućnosti
  ispunjavanja potrebnih uvjeta u zadanom roku, nadležna gradska/općinska služba će zaključkom odbaciti zahtjev."
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
  druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**Both govern.** The removal permit is an administrative act of the city or municipal service (ZPU čl. 153 st. 2, čl.
154 st. 2), and ZUP čl. 1 st. 1 binds "gradske i općinske službe za upravu" in every administrative matter. The ZPU
has no clause by which the service obtains the copy.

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

**A photocopy the owner already has.** The ZUP forbids requiring parties "da pribavljaju" the document. An owner who
holds an up-to-date copy obtains nothing, so the federal norm has the condition that they do not (`ownerHoldsCopy`;
`no_collision_if_held`). The usual owner does not: the plan must be up to date and come with the data on the users of
the neighbouring parcels, which are in the cadastral operat and not on the plan sheet, so they come from the cadastral
body.

**Conduct** is what the body does about the missing document only: the other enclosures may be asked for under both
acts. "Zahtijevati" is read as covering the call to supply the document and the dismissal for want of it.

**Priority.** Two legal orders. ZPU čl. 154 st. 1 has no reservation for the act's own rules, but no words either by
which its st. 3 and 4, special rules for exactly this request, give way; as in BIH-1591 and BIH-0901 it is read as
applying the ZUP beside them, and `yields` is unset. On the other reading the pair would be settled for the ZUP
(`settled_if_reference_yields`). The ZUP gives way only to a special *federal* law (čl. 2: "samo izuzetno, posebnim
federalnim zakonom"; čl. 3), written as `yields`; cantonal rules must be "sukladna ovom zakonu" (čl. 1 st. 2). The
federal Zakon o prostornom planiranju (čl. 55 tač. 2) lists a cadastral extract for the building permits of the
federal Ministry only (čl. 40, 54), so it is no such law here. Nothing settles the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1626

open BihLaw

/-- An owner's request for a removal permit before the city or municipal service (čl. 153). -/
structure Request where
  /-- the copy of the up-to-date cadastral plan with the users' data is not enclosed (čl. 153 st. 3) -/
  copyMissing : Bool
  /-- administrative bodies keep an official record of the facts the document shows (ZUP čl. 158 st. 4, čl. 169 st.
  4) -/
  officialRecord : Bool
  /-- the term left to complete the request has passed and the copy is still missing (čl. 154 st. 4) -/
  termPassed : Bool
  /-- the owner told the service in writing that they cannot meet the conditions in time (čl. 154 st. 4) -/
  inabilityNotified : Bool
  /-- the owner already holds an up-to-date copy with the users' data and would not have to obtain it -/
  ownerHoldsCopy : Bool
  deriving Repr

/-- What the body does about the missing document. -/
structure Handling where
  /-- calls on the owner to supply it -/
  callsForCopy : Bool
  /-- dismisses the request for want of it -/
  dismissesForWant : Bool
  /-- obtains the data itself -/
  obtainsItself : Bool
  deriving Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 154 st. 3 with čl. 153 st. 3 (quoted above). Condition encoded: the prescribed copy is not enclosed.
Compliant: the service calls on the owner to supply it. -/
def callUp : Norm Request Handling :=
  { source := cantonSrc "čl. 154 st. 3",
    enacted := 20160726,
    scope := fun q => q.copyMissing = true,
    deontic := .duty fun _ h => h.callsForCopy = true }

/-- ZPU čl. 154 st. 4 (quoted above). Conditions encoded: the copy is missing, the term has passed, and the owner has
not notified the service in writing that they cannot meet the conditions. Compliant: the service dismisses the
request. -/
def dismissal : Norm Request Handling :=
  { source := cantonSrc "čl. 154 st. 4",
    enacted := 20160726,
    scope := fun q => q.copyMissing = true ∧ q.termPassed = true ∧ q.inabilityNotified = false,
    deontic := .duty fun _ h => h.dismissesForWant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: the facts are in an official record of an administrative
body, the document showing them is not before the body, and the owner does not already hold it, so that it would have
to be obtained ('da pribavljaju'), and no special federal law governs (čl. 2, `yields`). Compliant: the body neither
calls for the document nor dismisses the request for want of it, and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSrc "čl. 158 st. 4",
    scope := fun q => q.officialRecord = true ∧ q.copyMissing = true ∧ q.ownerHoldsCopy = false,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun _ h => h.callsForCopy = false ∧ h.dismissesForWant = false ∧ h.obtainsItself = true }

/-- An owner in Orašje asks for a permit to remove an old house, holds no up-to-date copy of the plan and encloses
none; the term passes without the copy or a notice. -/
def witness : Request :=
  { copyMissing := true, officialRecord := true, termPassed := true, inabilityNotified := false,
    ownerHoldsCopy := false }

/-- The call collides with the ZUP on every request without the document, where the facts are in an official record. -/
theorem collide_callUp (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true) (hh : q.ownerHoldsCopy = false) :
    Collide callUp exOfficio q := by
  refine ⟨Norm.applies_of_no_exceptions rfl hm, Norm.applies_of_no_exceptions rfl ⟨ho, hm, hh⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.1.symm.trans h1)

theorem collide_dismissal (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true)
    (ht : q.termPassed = true) (hn : q.inabilityNotified = false) (hh : q.ownerHoldsCopy = false) :
    Collide dismissal exOfficio q := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, ht, hn⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm, hh⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.2.1.symm.trans h1)

/-- The witness in words: an owner asks for a removal permit without the copy of the plan, which they do not hold. ZPU
čl. 154 st. 3 obliges the body to call on them to supply it; ZUP čl. 158 st. 4 forbids requiring a party to obtain a
public document on facts in official records and has the body obtain the data. Two legal orders; the cantonal norm
does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict callUp exOfficio :=
  ⟨witness, collide_callUp witness rfl rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The same request once the term has passed: ZPU čl. 154 st. 4 obliges the service to dismiss it, and the ZUP to
obtain the data and go on. -/
theorem conflict_dismissal : GenuineConflict dismissal exOfficio :=
  ⟨witness, collide_dismissal witness rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The call under the reading **not** taken: čl. 154 st. 1, which applies the ZUP to the procedure, makes the act's
own rules give way to it. -/
def callUpYielding : Norm Request Handling :=
  { callUp with yields := fun src => src.jurisdiction = .fbih ∧ src.act = "Zakon o upravnom postupku" }

/-- Under that reading the ZUP prevails by an express clause and there is no defect. -/
theorem settled_if_reference_yields : Settled exOfficio callUpYielding := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 ⟨rfl, rfl⟩
  | express =>
    cases hp with
    | inl h => exact Jurisdiction.noConfusion h.1
    | inr h => exact h.1

/-- Control: an owner who already holds the copy has nothing to obtain, and the ZUP does not forbid asking for it. -/
theorem no_collision_if_held (q : Request) (h : q.ownerHoldsCopy = true) :
    ¬ Collide callUp exOfficio q :=
  fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.2.2)

/-- Control: if no administrative body kept an official record of the facts, the ZUP would forbid neither. -/
theorem no_collision_without_record (q : Request) (h : q.officialRecord = false) :
    ¬ Collide callUp exOfficio q ∧ ¬ Collide dismissal exOfficio q :=
  ⟨fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1),
    fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1)⟩

end BihLaw.Findings.Bih1626
