import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0932, cross-check (MH-1196)

Second formalization, written without reading `BihLaw.Findings.Bih0932` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**Canton.** Zakon o gradnji (4/13, 16/25):

* čl. 33 st. 2: "Zahtjevu za izdavanje odobrenja za gradnju prilaže se: … b) kopija katastarskog plana s jasno
  definiranom katastarskom česticom na kojoj će biti izgrađena građevina"; st. 3 tač. b the same for a house of up to
  200 m2 for the investor's own needs.
* čl. 37 st. 2: the body "dužno je u roku od 15 dana od dana podnošenja zahtjeva podnosioca pisano izvijestiti ako ne
  ispunjava propisane uvjete za izdavanje odobrenja za gradnju, odnosno obavijestiti ga o potrebi dopune zahtjeva s
  traženim dokumentima"; st. 3: "Podnosilac zahtjeva dužan je upotpuniti zahtjev u ostavljenom roku"; st. 5 tač. a:
  the request is refused if the investor does not complete it.
* čl. 37 st. 6: "… primjenjuju se propisi o upravnom postupku, ukoliko odredbama ovoga Zakona nije drugačije
  utvrđeno." The act gives itself precedence; it yields to nothing.
* čl. 30: works that need no permit, and works the act does not apply to.

**Federation.** Zakon o upravnom postupku (2/98, 48/99, 61/22):

* čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja
  i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode
  službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti."
* čl. 14: "Organ je dužan po službenoj dužnosti pribavljati podatke o činjenicama o kojima se vodi službena evidencija."
* čl. 1 st. 1–2, čl. 2: it binds cantonal and municipal bodies; departures only by a special federal law.

**The copy is such a document.** Zakon o premjeru i katastru nekretnina (Službeni list SRBiH 22/84 …; Službene novine
FBiH 61/22), čl. 96: "Izvodi, uvjerenja, kopije i drugi podaci iz katastra nekretnina imaju značaj javne isprave";
čl. 18: the cadastre is kept by administrative bodies; čl. 169: the municipal body issues the copy on request. Where
the land cadastre is still kept, Zakon o premjeru i katastru zemljišta (14/78 …) čl. 9–11 say the same.
-/

namespace BihLaw.Findings.Bih0932CrossCheck

open BihLaw

/-- A request for a building permit in Hercegovačko-neretvanski kanton. -/
structure Request where
  /-- the works need a permit under the act (not among those of čl. 30) -/
  permitNeeded : Bool
  /-- čl. 33 st. 3 (a house of up to 200 m2 for own needs) instead of st. 2; both lists name the copy -/
  ownHouse : Bool
  /-- a copy of the cadastral plan with the parcel is attached -/
  copyAttached : Bool
  /-- administrative bodies keep the parcel in the cadastre, so the copy is a public document on a fact of which they
  keep official records -/
  parcelInCadastre : Bool

/-- What the body does about the copy. -/
structure Handling where
  /-- it asks the investor to supply the copy -/
  asksInvestor : Bool
  /-- it obtains the cadastral data itself -/
  obtainsExOfficio : Bool

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o gradnji"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Canton čl. 37 st. 2 with čl. 33 st. 2 tač. b and st. 3 tač. b: a request without the copy is incomplete, and the
body must tell the investor to complete it with that document. -/
def askForCopy : Norm Request Handling :=
  { source := hnk "čl. 37 st. 2"
    scope := fun r => r.permitNeeded = true ∧ r.copyAttached = false
    deontic := .duty fun _ h => h.asksInvestor = true }

/-- ZUP čl. 158 st. 4 with čl. 14: the body may not ask a party for a public document on a fact in official records;
it obtains the data itself. The scope is a fact in the records the party has not already documented. -/
def noAsking : Norm Request Handling :=
  { source := zup "čl. 158 st. 4"
    scope := fun r => r.parcelInCadastre = true ∧ r.copyAttached = false
    deontic := .duty fun _ h => h.asksInvestor = false ∧ h.obtainsExOfficio = true }

/-- An investor asks for a permit for a building on a parcel in the cadastre and attaches everything but the copy of
the cadastral plan. -/
def witness : Request :=
  { permitNeeded := true, ownHouse := false, copyAttached := false, parcelInCadastre := true }

/-- For the request of `witness` the cantonal law has the body call on the investor to supply the copy (and refuse
the request if it is not supplied); the ZUP forbids asking for it. Two legal orders; neither norm yields. -/
theorem conflict : GenuineConflict askForCopy noAsking := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [askForCopy, noAsking, hnk, zup]) (fun h => h) (fun h => h)⟩
  intro h ⟨h1, h2, _⟩
  simp only at h1 h2
  rw [h1] at h2
  cases h2

/-- Control: a request with the copy attached is outside both norms. -/
theorem complete_outside (r : Request) (h : r.copyAttached = true) : ¬ askForCopy.applies r := by
  intro ⟨⟨_, hc⟩, _⟩
  rw [h] at hc
  cases hc

end BihLaw.Findings.Bih0932CrossCheck
