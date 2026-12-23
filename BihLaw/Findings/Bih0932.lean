import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0932: a request for a building permit without the copy of the cadastral plan: the body tells the investor to complete it and refuses it without the copy (HNK Zakon o gradnji čl. 33, čl. 37 st. 2 and st. 5 tač. a), and may not require the copy of the investor but obtains the data itself (FBiH Zakon o upravnom postupku čl. 158 st. 4, čl. 14)

Hercegovačko-neretvanski kanton: Zakon o gradnji (ZG; Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25; the articles
used are text of 4/13). Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22, in the
unofficial consolidation in `corpus/`). Formalized in MH-894; the twin of BIH-0852 and BIH-0901.

* ZG čl. 33 st. 2 tač. b, and in the same words st. 3 tač. b (houses up to 200 m2): "[Zahtjevu za izdavanje odobrenja za gradnju
  prilaže se:] kopija katastarskog plana s jasno definiranom katastarskom česticom na kojoj će biti izgrađena građevina,"
* ZG čl. 37 st. 2: "Nadležno tijelo uprave … dužno je u roku od 15 dana od dana podnošenja zahtjeva podnosioca pisano izvijestiti
  ako ne ispunjava propisane uvjete za izdavanje odobrenja za gradnju, odnosno obavijestiti ga o potrebi dopune zahtjeva s
  traženim dokumentima."
* ZG čl. 37 st. 3: "Podnosilac zahtjeva dužan je upotpuniti zahtjev u ostavljenom roku, a najkasnije u roku od 15 dana od dana
  prijema pisane obavijesti."
* ZG čl. 37 st. 5 tač. a: "Zahtjev za odobrenje za gradnju odbit će se rješenjem ako: a) investitor u roku od 15 dana od
  zatražene dopune iz stavka 3. ovoga članka ne upotpuni zahtjev,"
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
  druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**Both govern.** The building permit is an administrative act (ZG čl. 37 st. 1), and ZUP čl. 1 st. 1 binds "organi uprave
kantona, kao i gradske i općinske službe za upravu" in every administrative matter.

**The document.** Under ZUP čl. 169 st. 1 and 3 documents issued on facts in an official record, whatever their name, have the
force of public documents, so a plan sheet is covered. That an administrative body keeps an official record of the facts the
copy shows is a condition of the federal norm (`officialRecord`; čl. 169 st. 4: a record established by law or other
regulation); the law on the cadastre is not in `corpus/` and is not relied on. The words "s jasno definiranom katastarskom
česticom" are read as describing the copy: the parcel is identified on it by the record's own data. If they asked the investor to
draw something no record holds, only that marking would be the investor's; the copy underneath would still be required of them.

**Conduct** is what the body does about the missing copy only; the other enclosures of čl. 33 may be asked for under both acts.
The notice of the "potreba dopune" is read as requiring the copy of the investor: čl. 33 lists it among the enclosures, čl. 37
st. 3 obliges the investor to complete the request, and st. 5 tač. a refuses it otherwise. The ZG has no clause by which the
body obtains the copy.

**Priority.** Two legal orders. ZG čl. 37 st. 6 applies the procedural regulations "ukoliko odredbama ovoga Zakona nije
drugačije utvrđeno", so the ZG does not give way where it regulates the point. The ZUP gives way only to a special *federal* law
(čl. 2: "samo izuzetno, posebnim federalnim zakonom"; čl. 3), written as `yields`; cantonal rules must be "sukladna ovom zakonu"
(čl. 1 st. 2). Nothing settles the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0932

open BihLaw

/-- An investor's request for a building permit before the competent body (ZG čl. 31–33). -/
structure Request where
  /-- the copy of the cadastral plan is not enclosed (čl. 33 st. 2 tač. b, st. 3 tač. b) -/
  copyMissing : Bool
  /-- administrative bodies keep an official record of the facts the copy shows (ZUP čl. 158 st. 4, čl. 169 st. 4) -/
  officialRecord : Bool
  /-- fifteen days from the body's call have passed and the copy is still missing (čl. 37 st. 5 tač. a) -/
  termPassed : Bool
  deriving Repr

/-- What the body does about the missing copy. -/
structure Handling where
  /-- tells the investor in writing that the request must be completed with the copy -/
  callsForCopy : Bool
  /-- refuses the request for want of the copy -/
  refusesForWant : Bool
  /-- obtains the data itself -/
  obtainsItself : Bool
  deriving Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZG čl. 37 st. 2 with čl. 33 st. 2 tač. b and st. 3 tač. b (quoted above). Condition encoded: the prescribed copy is not
enclosed. Compliant: the body calls on the investor to complete the request with it. -/
def callUp : Norm Request Handling :=
  { source := cantonSrc "čl. 37 st. 2",
    enacted := 20130515,
    scope := fun q => q.copyMissing = true,
    deontic := .duty fun _ h => h.callsForCopy = true }

/-- ZG čl. 37 st. 5 tač. a with st. 3 (quoted above). Conditions encoded: the copy is missing and the fifteen days have passed.
Compliant: the body refuses the request. -/
def refusal : Norm Request Handling :=
  { source := cantonSrc "čl. 37 st. 5 tač. a",
    enacted := 20130515,
    scope := fun q => q.copyMissing = true ∧ q.termPassed = true,
    deontic := .duty fun _ h => h.refusesForWant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: the facts are in an official record of an administrative body, and
the document showing them is not before the body. Gives way to a special federal law (čl. 2). Compliant: the body neither calls
for the copy nor refuses the request for want of it, and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSrc "čl. 158 st. 4",
    scope := fun q => q.officialRecord = true ∧ q.copyMissing = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun _ h => h.callsForCopy = false ∧ h.refusesForWant = false ∧ h.obtainsItself = true }

/-- An investor asks for a building permit for a house and encloses no copy of the cadastral plan; the term passes without it. -/
def witness : Request := { copyMissing := true, officialRecord := true, termPassed := true }

/-- The call collides with the ZUP on every request without the copy, where the cadastre is an official record. -/
theorem collide_callUp (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true) :
    Collide callUp exOfficio q := by
  refine ⟨Norm.applies_of_no_exceptions rfl hm, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.1.symm.trans h1)

theorem collide_refusal (q : Request) (hm : q.copyMissing = true) (ho : q.officialRecord = true)
    (ht : q.termPassed = true) : Collide refusal exOfficio q := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, ht⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.2.1.symm.trans h1)

/-- The witness in words: an investor asks the city service for a building permit for a house without the copy of the cadastral
plan. ZG čl. 37 st. 2 obliges the service to tell the investor that the request must be completed with it; ZUP čl. 158 st. 4
forbids requiring from a party a public document on facts in official records and has the service obtain the data. Two legal
orders; the cantonal norm does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict callUp exOfficio :=
  ⟨witness, collide_callUp witness rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The same request once the term has passed: ZG čl. 37 st. 5 tač. a has the service refuse it, and the ZUP has it obtain the
data and go on. -/
theorem conflict_refusal : GenuineConflict refusal exOfficio :=
  ⟨witness, collide_refusal witness rfl rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- Control: if no administrative body kept an official record of the facts, the ZUP would not forbid the call. -/
theorem no_collision_without_record (q : Request) (h : q.officialRecord = false) :
    ¬ Collide callUp exOfficio q ∧ ¬ Collide refusal exOfficio q :=
  ⟨fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1),
    fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1)⟩

end BihLaw.Findings.Bih0932
