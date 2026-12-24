import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1630: a request for a removal permit without the copy of the cadastral plan: the body calls on the owner to
supply it and dismisses the request without it (Zeničko-dobojski kanton, Zakon o prostornom uređenju i građenju čl.
146 st. 3 tač. a, čl. 147 st. 3–4), and may not require it of the owner but obtains the data itself (FBiH Zakon o
upravnom postupku čl. 158 st. 4, čl. 14)

Zeničko-dobojski kanton: Zakon o prostornom uređenju i građenju (ZPU; Službene novine Zeničko-dobojskog kantona 17/23,
12/26; 17/23 in force 25. 11. 2023; not an official consolidated text). Federation: Zakon o upravnom postupku (ZUP;
Službene novine Federacije BiH 2/98, 48/99, 61/22, in the unofficial consolidation in `corpus/`). Formalized in
MH-1194; a twin of BIH-0852, BIH-0901 and BIH-0932.

* ZPU čl. 146 st. 3 tač. a: "Uz zahtjev za uklanjanje građevine vlasnik prilaže u papirnoj i/ili elektronskoj formi:
  a) kopiju katastarskog plana sa podacima o korisnicima predmetne i susjednih parcela,"
* ZPU čl. 147 st. 1: "U postupku izdavanja odobrenja za uklanjanje građevine primjenjuje se zakon kojim se reguliše
  upravni postupak."
* ZPU čl. 147 st. 3: "Kada nadležni organ utvrdi da nisu dostavljeni propisani dokumenti uz zahtjev za izdavanje
  odobrenja za uklanjanje, dužan je o tome pismeno obavijestiti podnosioca zahtjeva, najkasnije u roku od deset dana
  od dana podnošenja zahtjeva, te ga pozvati da zahtjev dopuni."
* ZPU čl. 147 st. 4: "Ukoliko podnosilac zahtjeva u ostavljenom roku ne postupi po zahtjevu iz stava (3) ovog člana
  ili ne obavijesti Ministarstvo, odnosno nadležnu gradsku/općinsku službu o nemogućnosti ispunjavanja potrebnih
  uslova u ostavljenom roku, Ministarstvo, odnosno nadležna gradska/općinska služba će zaključkom odbaciti zahtjev."
* ZPU čl. 75 st. 2 (urban planning consent): "Izuzetno od stava (1) ovog člana, umjesto dokumentacije koju izdaje ili
  o kojoj evidenciju vodi nadležan organ za vođenje postupka, zahtjev treba sadržavati dovoljno podataka na osnovu
  kojih je moguće potrebnu dokumentaciju pribaviti po službenoj dužnosti u papirnoj i/ili elektronskoj formi."
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
  druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**Both govern.** The removal permit is an administrative act (ZPU čl. 147 st. 2) of the Ministry or the city or
municipal service (čl. 146 st. 2), and ZUP čl. 1 st. 1 binds "organi uprave kantona, kao i gradske i općinske službe
za upravu" in every administrative matter.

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

**The ex officio clause of the other procedures.** Čl. 75 st. 2 (consent), 118 st. 3 (building permit), 134 st. 3 (use
permit) and 142 st. 3 (change of use) let the request give data instead of documents that the body conducting the
procedure itself issues or keeps records of. Čl. 146 and 147 have no such clause. Two readings (`Clause`), written as
an exception of the cantonal norms: `.asWritten`, on which the theorem rests, since each clause is an exception from
its own article's list ("Izuzetno od stava (1) ovog člana") and the act repeats it procedure by procedure;
`.byAnalogy`, by which it reaches the removal permit too. Then nothing collides where the deciding body itself keeps
the cadastre and the request gives the data (`no_collision_if_by_analogy`); but the cadastre is kept by the municipal
administration for geodetic affairs, by law an independent body (Zakon o premjeru i katastru nekretnina čl. 18 st. 3,
čl. 20), so where the Ministry or another service decides, the clash remains on that reading too
(`conflict_even_by_analogy`).

**Čl. 69 st. 2** leaves "pribavljanje podataka po službenoj dužnosti" in the electronic procedure to a federal
regulation that is not in `corpus/`. The article itself does not oblige the body to obtain the copy.

**Conduct** is what the body does about the missing document only: the other enclosures may be asked for under both
acts. "Zahtijevati" is read as covering the call to supply the document and the dismissal for want of it.

**Priority.** Two legal orders. ZPU čl. 147 st. 1 has no reservation for the act's own rules, but no words either by
which its st. 3 and 4, special rules for exactly this request, give way; as in BIH-1591 and BIH-0901 it is read as
applying the ZUP beside them, and `yields` is unset. On the other reading the pair would be settled for the ZUP
(`settled_if_reference_yields`). That the ZPU is later than the ZUP amendment of 2022 changes nothing: *lex posterior*
does not reach across legal orders. The ZUP gives way only to a special *federal* law (čl. 2: "samo izuzetno, posebnim
federalnim zakonom"; čl. 3), written as `yields`; cantonal rules must be "sukladna ovom zakonu" (čl. 1 st. 2). The
federal Zakon o prostornom planiranju (čl. 55 tač. 2) lists a cadastral extract for the building permits of the
federal Ministry only (čl. 40, 54), so it is no such law here. Nothing settles the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1630

open BihLaw

/-- An owner's request for a removal permit before the Ministry or the city or municipal service (čl. 146). -/
structure Request where
  /-- the copy of the cadastral plan with the data on the users of the parcels is not enclosed (čl. 146 st. 3 tač.
  a) -/
  copyMissing : Bool
  /-- administrative bodies keep an official record of the facts the document shows (ZUP čl. 158 st. 4, čl. 169 st.
  4) -/
  officialRecord : Bool
  /-- the term left to complete the request has passed and the copy is still missing (čl. 147 st. 4) -/
  termPassed : Bool
  /-- the owner told the body that they cannot meet the conditions in time (čl. 147 st. 4) -/
  inabilityNotified : Bool
  /-- the body conducting the procedure itself issues the copy or keeps the record (the condition of čl. 75 st. 2) -/
  deciderKeepsRecord : Bool
  /-- the request gives data from which the copy can be obtained ex officio (čl. 75 st. 2) -/
  dataGiven : Bool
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

/-- Whether the ex officio clause of čl. 75 st. 2, 118 st. 3, 134 st. 3 and 142 st. 3 reaches the removal permit. -/
inductive Clause where
  /-- only the procedures in whose articles it stands -/
  | asWritten
  /-- the removal permit too -/
  | byAnalogy
  deriving Repr, DecidableEq

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 75 st. 2 on the second reading: data in place of a document the deciding body itself issues or
records. -/
def exOfficioClause (r : Clause) : Exception Request :=
  { source := cantonSrc "čl. 75 st. 2", holds := fun q => q.deciderKeepsRecord = true ∧ q.dataGiven = true ∧ r = .byAnalogy }

/-- ZPU čl. 147 st. 3 with čl. 146 st. 3 tač. a (quoted above). Condition encoded: the prescribed copy is not
enclosed. Exception: the ex officio clause, by its reading. Compliant: the body calls on the owner to supply it. -/
def callUp (r : Clause) : Norm Request Handling :=
  { source := cantonSrc "čl. 147 st. 3",
    enacted := 20231125,
    scope := fun q => q.copyMissing = true,
    exceptions := [exOfficioClause r],
    deontic := .duty fun _ h => h.callsForCopy = true }

/-- ZPU čl. 147 st. 4 (quoted above). Conditions encoded: the copy is missing, the term has passed, and the owner has
not notified the body that they cannot meet the conditions. Exception: the ex officio clause, by its reading.
Compliant: the body dismisses the request. -/
def dismissal (r : Clause) : Norm Request Handling :=
  { source := cantonSrc "čl. 147 st. 4",
    enacted := 20231125,
    scope := fun q => q.copyMissing = true ∧ q.termPassed = true ∧ q.inabilityNotified = false,
    exceptions := [exOfficioClause r],
    deontic := .duty fun _ h => h.dismissesForWant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: the facts are in an official record of an administrative
body, the document showing them is not before the body, and no special federal law governs (čl. 2, `yields`).
Compliant: the body neither calls for the document nor dismisses the request for want of it, and obtains the data
itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSrc "čl. 158 st. 4",
    scope := fun q => q.officialRecord = true ∧ q.copyMissing = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun _ h => h.callsForCopy = false ∧ h.dismissesForWant = false ∧ h.obtainsItself = true }

/-- An owner in Zenica asks for a permit to remove an old house and gives the parcel number but no copy of the
cadastral plan; the deciding service does not itself keep the cadastre; the term passes without the copy or a
notice. -/
def witness : Request :=
  { copyMissing := true, officialRecord := true, termPassed := true, inabilityNotified := false,
    deciderKeepsRecord := false, dataGiven := true }

theorem not_excepted {r : Clause} {q : Request} (hx : ¬ (exOfficioClause r).holds q) :
    ∀ e ∈ [exOfficioClause r], ¬ e.holds q := by
  intro e he
  cases he with
  | head => exact hx
  | tail _ he => cases he

/-- The call collides with the ZUP on every request without the document, where the facts are in an official record. -/
theorem collide_callUp {r : Clause} (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true)
    (hx : ¬ (exOfficioClause r).holds q) :
    Collide (callUp r) exOfficio q := by
  refine ⟨⟨hm, not_excepted hx⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.1.symm.trans h1)

theorem collide_dismissal {r : Clause} (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true)
    (ht : q.termPassed = true) (hn : q.inabilityNotified = false)
    (hx : ¬ (exOfficioClause r).holds q) :
    Collide (dismissal r) exOfficio q := by
  refine ⟨⟨⟨hm, ht, hn⟩, not_excepted hx⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.2.1.symm.trans h1)

/-- The witness in words: an owner asks for a removal permit without the copy of the cadastral plan. ZPU čl. 147 st. 3
obliges the body to call on them to supply it; ZUP čl. 158 st. 4 forbids requiring a party to obtain a public document
on facts in official records and has the body obtain the data. Two legal orders; the cantonal norm does not give way,
and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict (callUp .asWritten) exOfficio :=
  ⟨witness, collide_callUp witness rfl rfl (fun h => Clause.noConfusion h.2.2),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The same request once the term has passed: ZPU čl. 147 st. 4 obliges the body to dismiss it, and the ZUP to obtain
the data and go on. -/
theorem conflict_dismissal : GenuineConflict (dismissal .asWritten) exOfficio :=
  ⟨witness, collide_dismissal witness rfl rfl rfl rfl (fun h => Clause.noConfusion h.2.2),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The reading not taken: if the clause reaches the removal permit, neither cantonal norm collides with the ZUP where the deciding
body itself keeps the record and the request gives the data. -/
theorem no_collision_if_by_analogy (q : Request) (hk : q.deciderKeepsRecord = true) (hd : q.dataGiven = true) :
    ¬ Collide (callUp .byAnalogy) exOfficio q ∧ ¬ Collide (dismissal .byAnalogy) exOfficio q :=
  ⟨not_collide_of_defeated_left ⟨_, List.Mem.head _, hk, hd, rfl⟩,
    not_collide_of_defeated_left ⟨_, List.Mem.head _, hk, hd, rfl⟩⟩

/-- Also on that reading the conflict stands where another body keeps the cadastre, as in the witness. -/
theorem conflict_even_by_analogy : GenuineConflict (callUp .byAnalogy) exOfficio :=
  ⟨witness, collide_callUp witness rfl rfl (fun h => Bool.noConfusion h.1),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The call under the reading **not** taken: čl. 147 st. 1, which applies the ZUP to the procedure, makes the act's
own rules give way to it. -/
def callUpYielding : Norm Request Handling :=
  { callUp .asWritten with yields := fun src => src.jurisdiction = .fbih ∧ src.act = "Zakon o upravnom postupku" }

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

/-- Control: if no administrative body kept an official record of the facts, the ZUP would forbid neither. -/
theorem no_collision_without_record (r : Clause) (q : Request) (h : q.officialRecord = false) :
    ¬ Collide (callUp r) exOfficio q ∧ ¬ Collide (dismissal r) exOfficio q :=
  ⟨fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1),
    fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1)⟩

end BihLaw.Findings.Bih1630
