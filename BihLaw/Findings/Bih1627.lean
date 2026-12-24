import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1627: a request for an urban planning consent without the extract from the cadastral plan: the body tells the
applicant to complete the request and dismisses it after 30 days (Srednjobosanski kanton, Zakon o prostornom uređenju
čl. 65 st. 1 tač. c, st. 3–4), and may not require the extract of the applicant but obtains the data itself (FBiH
Zakon o upravnom postupku čl. 158 st. 4, čl. 14)

Srednjobosanski kanton: Zakon o prostornom uređenju (ZPU; Službene novine Srednjobosanskog kantona 11/14, 1/25; not an
official consolidated text; the day issue 11/14 appeared is not printed on it, so `enacted` is left out). Federation:
Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22, in the unofficial consolidation in
`corpus/`). Formalized in MH-1194; a twin of BIH-0852, BIH-0901 and BIH-0932.

* ZPU čl. 65 st. 1 tač. c: "Zahtjev za izdavanje urbanističke saglasnosti sadrži: … c) izvod iz katastarskog plana, s
  brojevima parcele ili podacima o postojećoj građevini;"
* ZPU čl. 65 st. 3: "Organi uprave iz stava (1) člana 64. ovoga člana obavezni su, u roku od 15 dana nakon prijema
  zahtjeva iz stava (1) ovoga člana, izvijestiti podnosioca zahtjeva o osnovanosti zahtjeva i potrebi njegove dopune."
* ZPU čl. 65 st. 4: "Ako podnosilac zahtjeva ne dopuni zahtjev u roku od 30 dana, rješenjem će se odbaciti zahtjev za
  izdavanje urbanističke saglasnosti."
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
  druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**Both govern.** The consent is an administrative act (ZPU čl. 62 st. 1) of the Ministry or the municipal service (čl.
64 st. 1, čl. 67 st. 1), and ZUP čl. 1 st. 1 binds "organi uprave kantona, kao i gradske i općinske službe za upravu"
in every administrative matter.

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

**"Ili podacima o postojećoj građevini"** (tač. c). Two readings (`PointC`), written as an exception of the cantonal
norms. `.describes`, on which the theorem rests: the words, in the instrumental after "s", say what the extract shows,
the parcel numbers or the existing building; the extract itself is always part of the request. (Kanton 10 has the same
words with "i", BIH-0901.) `.alternative`: data on an existing building may stand in place of the extract. The
conflict does not depend on the choice: for a new house there is no existing building, so on the second reading too
the extract is missing and called for (`conflict_even_if_alternative`).

**The notice.** Informing the applicant of the "potreba njegove dopune" is read as requiring the extract of them: st.
1 makes it part of the request, and st. 4 dismisses the request if the applicant does not complete it. The body
obtains ex officio only the consents and conditions of čl. 69 st. 1 tač. c (čl. 69 st. 3), not the extract.

**Conduct** is what the body does about the missing document only: the other enclosures may be asked for under both
acts. "Zahtijevati" is read as covering the call to supply the document and the dismissal for want of it.

**Priority.** Two legal orders. ZPU čl. 70 st. 1 applies the ZUP "ako ovim zakonom nije drugačije određeno", so the
ZPU does not give way where it regulates the point. The ZUP gives way only to a special *federal* law (čl. 2: "samo
izuzetno, posebnim federalnim zakonom"; čl. 3), written as `yields`; cantonal rules must be "sukladna ovom zakonu"
(čl. 1 st. 2). The federal Zakon o prostornom planiranju (čl. 55 tač. 2) lists a cadastral extract for the building
permits of the federal Ministry only (čl. 40, 54), so it is no such law here. Nothing settles the pair
(`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1627

open BihLaw

/-- A request of an investor or land owner for an urban planning consent before the Ministry or the municipal service
(čl. 64). -/
structure Request where
  /-- the extract from the cadastral plan is not in the request (čl. 65 st. 1 tač. c) -/
  copyMissing : Bool
  /-- administrative bodies keep an official record of the facts the document shows (ZUP čl. 158 st. 4, čl. 169 st.
  4) -/
  officialRecord : Bool
  /-- the 30 days to complete the request have passed and the extract is still missing (čl. 65 st. 4) -/
  termPassed : Bool
  /-- the request gives data on an existing building (čl. 65 st. 1 tač. c) -/
  buildingDataGiven : Bool
  deriving Repr

/-- What the body does about the missing document. -/
structure Handling where
  /-- calls on the applicant to supply it -/
  callsForCopy : Bool
  /-- dismisses the request for want of it -/
  dismissesForWant : Bool
  /-- obtains the data itself -/
  obtainsItself : Bool
  deriving Repr

/-- What "ili podacima o postojećoj građevini" in čl. 65 st. 1 tač. c says. -/
inductive PointC where
  /-- what the extract shows -/
  | describes
  /-- what may be given in place of the extract -/
  | alternative
  deriving Repr, DecidableEq

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o prostornom uređenju",
    gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 65 st. 1 tač. c on the second reading: data on an existing building stand in place of the extract. -/
def dataInstead (r : PointC) : Exception Request :=
  { source := cantonSrc "čl. 65 st. 1 tač. c", holds := fun q => q.buildingDataGiven = true ∧ r = .alternative }

/-- ZPU čl. 65 st. 3 with st. 1 tač. c (quoted above). Condition encoded: a prescribed part of the request, the
extract, is missing. Exception: tač. c, by its reading. Compliant: the body tells the applicant that the request must
be completed with it. -/
def callUp (r : PointC) : Norm Request Handling :=
  { source := cantonSrc "čl. 65 st. 3",
    scope := fun q => q.copyMissing = true,
    exceptions := [dataInstead r],
    deontic := .duty fun _ h => h.callsForCopy = true }

/-- ZPU čl. 65 st. 4 (quoted above). Conditions encoded: the extract is missing and the 30 days have passed.
Exception: tač. c, by its reading. Compliant: the body dismisses the request. -/
def dismissal (r : PointC) : Norm Request Handling :=
  { source := cantonSrc "čl. 65 st. 4",
    scope := fun q => q.copyMissing = true ∧ q.termPassed = true,
    exceptions := [dataInstead r],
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

/-- An investor in Travnik asks for an urban planning consent for a new house and gives no extract from the cadastral
plan; the 30 days pass without it. -/
def witness : Request :=
  { copyMissing := true, officialRecord := true, termPassed := true, buildingDataGiven := false }

theorem not_excepted {r : PointC} {q : Request} (hx : ¬ (dataInstead r).holds q) :
    ∀ e ∈ [dataInstead r], ¬ e.holds q := by
  intro e he
  cases he with
  | head => exact hx
  | tail _ he => cases he

/-- The call collides with the ZUP on every request without the document, where the facts are in an official record. -/
theorem collide_callUp {r : PointC} (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true)
    (hx : ¬ (dataInstead r).holds q) :
    Collide (callUp r) exOfficio q := by
  refine ⟨⟨hm, not_excepted hx⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.1.symm.trans h1)

theorem collide_dismissal {r : PointC} (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true)
    (ht : q.termPassed = true)
    (hx : ¬ (dataInstead r).holds q) :
    Collide (dismissal r) exOfficio q := by
  refine ⟨⟨⟨hm, ht⟩, not_excepted hx⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.2.1.symm.trans h1)

/-- The witness in words: an investor asks for an urban planning consent for a new house without the extract from the
cadastral plan. ZPU čl. 65 st. 3 obliges the body to call on them to supply it; ZUP čl. 158 st. 4 forbids requiring a
party to obtain a public document on facts in official records and has the body obtain the data. Two legal orders; the
cantonal norm does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict (callUp .describes) exOfficio :=
  ⟨witness, collide_callUp witness rfl rfl (fun h => PointC.noConfusion h.2),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The same request once the 30 days have passed: ZPU čl. 65 st. 4 has the body dismiss it, and the ZUP has it obtain
the data and go on. -/
theorem conflict_dismissal : GenuineConflict (dismissal .describes) exOfficio :=
  ⟨witness, collide_dismissal witness rfl rfl rfl (fun h => PointC.noConfusion h.2),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- Also if data on an existing building could stand in place of the extract, the conflict stands: the witness has no such building. -/
theorem conflict_even_if_alternative : GenuineConflict (callUp .alternative) exOfficio :=
  ⟨witness, collide_callUp witness rfl rfl (fun h => Bool.noConfusion h.1),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- Under that reading a request with data on an existing building needs no extract, and nothing collides. -/
theorem no_collision_with_building_data (q : Request) (h : q.buildingDataGiven = true) :
    ¬ Collide (callUp .alternative) exOfficio q :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h, rfl⟩

/-- Control: if no administrative body kept an official record of the facts, the ZUP would forbid neither. -/
theorem no_collision_without_record (r : PointC) (q : Request) (h : q.officialRecord = false) :
    ¬ Collide (callUp r) exOfficio q ∧ ¬ Collide (dismissal r) exOfficio q :=
  ⟨fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1),
    fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1)⟩

end BihLaw.Findings.Bih1627
