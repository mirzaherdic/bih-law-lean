import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0852: a request for a removal permit without the copy of the cadastral plan: the service calls on the owner to supply it and dismisses the request without it (KS Zakon o prostornom uređenju čl. 127 st. 3 tač. a, čl. 128 st. 4–5), and may not require it of the owner but obtains the data itself (FBiH Zakon o upravnom postupku čl. 158 st. 4, čl. 14)

Kanton Sarajevo: Zakon o prostornom uređenju Kantona Sarajevo (ZPU; Službene novine Kantona Sarajevo 24/17, 1/18, not an
official consolidated text). Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22,
in the unofficial consolidation in `corpus/`). Formalized in MH-821.

* ZPU čl. 127 st. 3: "Uz zahtjev za uklanjanje građevine vlasnik prilaže: a) kopiju katastarskog plana sa podacima o
  korisnicima predmetne i susjednih parcela; …"
* ZPU čl. 128 st. 4: "Kada općinska služba nadležna za poslove prostornog uređenja utvrdi da nisu dostavljeni propisani
  dokumenti uz zahtjev za donošenje odobrenja za uklanjanje, dužna je o tome pismeno izvijestiti podnosioca zahtjeva, … te ga
  pozvati da zahtjev dopuni."
* ZPU čl. 128 st. 5: "Ukoliko podnosilac zahtjeva u ostavljenom roku, … ne ispuni sve uvjete ili pismeno ne obavijesti
  općinsku službu … o nemogućnosti ispunjavanja potrebnih uvjeta u zadanom roku, nadležna općinska služba će zaključkom
  odbaciti zahtjev."
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
  druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**Both govern.** The removal permit is an administrative act of the municipal service (ZPU čl. 128 st. 2), and ZUP čl. 1 st. 1
binds "gradske i općinske službe za upravu" in every administrative matter.

**The copy as a public document.** ZUP čl. 169 st. 1 and 3: bodies issue "uvjerenja, odnosno druge isprave" on the facts of
which they keep official records, and these "imaju značaj javne isprave"; so it does not matter that the copy is a plan sheet
and not called a certificate. That the cadastre is such a record (čl. 169 st. 4: one established by law or other regulation) is
a condition of the federal norm here (`officialRecord`), a fact of the situation. The ZPU calls the cadastre a public record
("iz javnih evidencija o nekretninama (katastar nekretnina, zemljišne knjige)", čl. 41 st. 3). The federal law on the cadastre
is not in `corpus/` and is not relied on.

**The Centar.** ZPU čl. 132 st. 1 obliges the body to form a Centar, which obtains "saglasnosti, uvjerenja i drugih akata po
službenoj dužnosti" (st. 2), and čl. 134 st. 1 tač. e names removal permits among its procedures. Two readings (`CentarReading`),
written as an exception of the cantonal norms:
* `.asListed`, on which the theorem rests: čl. 134 st. 2–6 say for each procedure what the Centar obtains. For the use permit
  st. 5 names "kopiju katastarskog plana"; for the removal permit st. 6 names only the consents "iz člana 127. stav (3) tačka
  d)". The copy of tač. a is left to the owner.
* `.everything`: st. 1 lets the Centar obtain every act in those procedures, the copy too, and čl. 127–128 then ask nothing of
  the owner in that respect. `no_collision_if_centar_obtains` proves that nothing collides then where a Centar is formed.

**Conduct** is what the service does about the missing copy only: other documents of čl. 127 st. 3 (the removal project, the
fee) may be asked for under both acts. "Zahtijevati" is read as covering the call to supply the copy and the dismissal for want
of it.

**Priority.** Two legal orders. ZPU čl. 176 applies the procedural regulations "ukoliko ovim zakonom nije drugačije
utvrđeno", so the ZPU does not give way where it regulates the point. The ZUP gives way only to a special *federal* law (čl. 2:
"samo izuzetno, posebnim federalnim zakonom"; čl. 3), written as `yields`; cantonal rules must be "sukladna ovom zakonu"
(čl. 1 st. 2). Nothing settles the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0852

open BihLaw

/-- An owner's request for a removal permit before the municipal service. -/
structure Request where
  /-- the copy of the cadastral plan with the data on the users of the parcels is not enclosed (čl. 127 st. 3 tač. a) -/
  copyMissing : Bool
  /-- administrative bodies keep an official record of the facts the copy shows (ZUP čl. 158 st. 4, čl. 169 st. 4) -/
  officialRecord : Bool
  /-- the term left to complete the request has passed and the copy is still missing (čl. 128 st. 5) -/
  termPassed : Bool
  /-- the owner told the service in writing that they cannot meet the conditions in time (čl. 128 st. 5) -/
  inabilityNotified : Bool
  /-- the body has formed its Centar (čl. 132) -/
  centarFormed : Bool
  deriving Repr

/-- What the service does about the missing copy. -/
structure Handling where
  /-- calls on the owner to supply the copy -/
  callsForCopy : Bool
  /-- dismisses the request for want of the copy -/
  dismissesForWant : Bool
  /-- obtains the data itself -/
  obtainsItself : Bool
  deriving Repr

/-- What the Centar obtains ex officio in the removal procedure (čl. 134). -/
inductive CentarReading where
  /-- what st. 6 lists: the consents of čl. 127 st. 3 tač. d -/
  | asListed
  /-- every act, by st. 1 tač. e -/
  | everything
  deriving Repr, DecidableEq

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 132 st. 2 and čl. 134 st. 1 tač. e: where a Centar is formed and obtains every act, the copy is not the owner's to
supply. -/
def centarObtains (r : CentarReading) : Exception Request :=
  { source := cantonSrc "čl. 134 st. 1 tač. e", holds := fun q => q.centarFormed = true ∧ r = .everything }

/-- ZPU čl. 128 st. 4 with čl. 127 st. 3 tač. a (quoted above). Condition encoded: the prescribed copy is not enclosed.
Exception: the Centar, by its reading. Compliant: the service calls on the owner to supply it. -/
def callUp (r : CentarReading) : Norm Request Handling :=
  { source := cantonSrc "čl. 128 st. 4",
    enacted := 20170630,
    scope := fun q => q.copyMissing = true,
    exceptions := [centarObtains r],
    deontic := .duty fun _ h => h.callsForCopy = true }

/-- ZPU čl. 128 st. 5 (quoted above). Conditions encoded: the copy is missing, the term has passed, and the owner has not
notified the service in writing that they cannot meet the conditions. Exception: the Centar, by its reading. Compliant: the
service dismisses the request. -/
def dismissal (r : CentarReading) : Norm Request Handling :=
  { source := cantonSrc "čl. 128 st. 5",
    enacted := 20170630,
    scope := fun q => q.copyMissing = true ∧ q.termPassed = true ∧ q.inabilityNotified = false,
    exceptions := [centarObtains r],
    deontic := .duty fun _ h => h.dismissesForWant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: the facts are in an official record of an administrative body, and
the document showing them is not before the service. Gives way to a special federal law (čl. 2). Compliant: the service neither
calls for the copy nor dismisses the request for want of it, and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSrc "čl. 158 st. 4",
    scope := fun q => q.officialRecord = true ∧ q.copyMissing = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun _ h => h.callsForCopy = false ∧ h.dismissesForWant = false ∧ h.obtainsItself = true }

/-- An owner asks for a permit to remove an old house and encloses no copy of the cadastral plan; the term to complete the
request passes without the copy or a notice; the municipality has its Centar, as čl. 132 requires. -/
def witness : Request :=
  { copyMissing := true, officialRecord := true, termPassed := true, inabilityNotified := false, centarFormed := true }

theorem not_excepted (q : Request) : ∀ e ∈ [centarObtains .asListed], ¬ e.holds q := by
  intro e he h
  cases he with
  | head => exact CentarReading.noConfusion h.2
  | tail _ he => cases he

/-- The call-up collides with the ZUP on every request without the copy, where the cadastre is an official record. -/
theorem collide_callUp (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true) :
    Collide (callUp .asListed) exOfficio q := by
  refine ⟨⟨hm, not_excepted q⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.1.symm.trans h1)

theorem collide_dismissal (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true)
    (ht : q.termPassed = true) (hn : q.inabilityNotified = false) :
    Collide (dismissal .asListed) exOfficio q := by
  refine ⟨⟨⟨hm, ht, hn⟩, not_excepted q⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.2.1.symm.trans h1)

/-- The witness in words: the owner of an old house asks the municipal service for a removal permit without the copy of the
cadastral plan. ZPU čl. 128 st. 4 obliges the service to call on the owner to supply it; ZUP čl. 158 st. 4 forbids requiring
from a party a public document on facts in official records and has the service obtain the data. Two legal orders; the
cantonal norm does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict (callUp .asListed) exOfficio :=
  ⟨witness, collide_callUp witness rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The same request once the term has passed: ZPU čl. 128 st. 5 obliges the service to dismiss it, and the ZUP to obtain the
data and go on. -/
theorem conflict_dismissal : GenuineConflict (dismissal .asListed) exOfficio :=
  ⟨witness, collide_dismissal witness rfl rfl rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The reading not taken: where a Centar is formed and obtains every act of the removal procedure, neither cantonal norm
collides with the ZUP. -/
theorem no_collision_if_centar_obtains (q : Request) (hc : q.centarFormed = true) :
    ¬ Collide (callUp .everything) exOfficio q ∧ ¬ Collide (dismissal .everything) exOfficio q :=
  ⟨not_collide_of_defeated_left ⟨_, List.Mem.head _, hc, rfl⟩,
    not_collide_of_defeated_left ⟨_, List.Mem.head _, hc, rfl⟩⟩

/-- Control: if no administrative body kept an official record of the facts, the ZUP would not forbid the call. -/
theorem no_collision_without_record (r : CentarReading) (q : Request) (h : q.officialRecord = false) :
    ¬ Collide (callUp r) exOfficio q :=
  fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1)

end BihLaw.Findings.Bih0852
