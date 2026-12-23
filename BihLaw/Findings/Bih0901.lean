import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0901: a request for a location permit without the extract from the cadastral plan: the body notifies the applicant that the request must be completed (Kanton 10 Zakon o prostornom uređenju čl. 65 st. 1 tač. c, st. 2), and may not require the extract of the applicant but obtains the data itself (FBiH Zakon o upravnom postupku čl. 158 st. 4, čl. 14)

Kanton 10: Zakon o prostornom uređenju (ZPU; Narodne novine Hercegbosanske županije 12/14, as published). Federation: Zakon o
upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22, in the unofficial consolidation in `corpus/`).
Formalized in MH-838; the twin of BIH-0852.

* ZPU čl. 65 st. 1: "Zahtjev za izdavanje lokacijske dozvole sadrži: … c) izvod iz katastarskog plana i situacijski snimak
  terena/grafički prikaz, s brojevima parcele/parcela i podacima o postojećoj građevini, …"
* ZPU čl. 65 st. 2: "Mjerodavni organi uprave iz članka 66. ovog Zakona dužni su u roku od 15 dana od dana primitka zahtjeva
  pisanom obavijesti izvijestiti podnositelja zahtjeva o potrebi dopune istog."
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
  druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**Both govern.** The location permit is an administrative act (ZPU čl. 62 st. 1) of the Ministry or the municipal service
(čl. 66), decided under the ZUP and the ZPU (čl. 69 st. 1); ZUP čl. 1 st. 1 binds "organi uprave kantona, kao i gradske i
općinske službe za upravu".

**The document.** Under ZUP čl. 169 st. 1 and 3 documents issued on facts in an official record, whatever their name, have the
force of public documents, so an extract issued as a plan sheet is covered. That an administrative body keeps an official
record of the facts the extract shows is a condition of the federal norm (`officialRecord`; čl. 169 st. 4: a record
established by law or other regulation). The ZPU knows a "katastar zemljišta" (čl. 96) and a municipal service "mjerodavne za
geodetske poslove i katastar" (čl. 34 st. 3); the law on the cadastre is not in `corpus/` and is not relied on.

**Conduct** is what the body does about the missing extract only. The survey sheet of tač. c, the proof of title and the
preliminary design may be asked for under both acts. A written notice that the request "needs completing" by the extract is
read as requiring it of the applicant: st. 1 makes it part of the request, and the ZPU has no clause by which the body
obtains it.

**Priority.** Two legal orders. ZPU čl. 69 st. 1 applies the ZUP "i ovog Zakona" side by side and does not say that the ZPU
gives way; read as if it did, the pair would be settled for the ZUP (`settled_if_69_yields`). The ZUP gives way only to a
special *federal* law (čl. 2: "samo izuzetno, posebnim federalnim zakonom"), written as `yields`. Nothing settles the pair
(`unsettled_of_order_ne`).

The request for location information (čl. 80 st. 2 tač. a) encloses the same extract, but the ZPU has no call to complete it;
the theorem does not cover it.
-/

namespace BihLaw.Findings.Bih0901

open BihLaw

/-- A request for a location permit before the Ministry or the municipal service (čl. 64, 66). -/
structure Request where
  /-- the extract from the cadastral plan is not in the request (čl. 65 st. 1 tač. c) -/
  extractMissing : Bool
  /-- administrative bodies keep an official record of the facts the extract shows (ZUP čl. 158 st. 4, čl. 169 st. 4) -/
  officialRecord : Bool
  deriving Repr

/-- What the body does about the missing extract. -/
structure Handling where
  /-- notifies the applicant in writing, within 15 days, that the request must be completed with the extract -/
  callsForExtract : Bool
  /-- obtains the data itself -/
  obtainsItself : Bool
  deriving Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegbosanske županije 12/14", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 65 st. 2 with st. 1 tač. c (quoted above). Condition encoded: a prescribed part of the request, the extract, is
missing. Compliant: the body notifies the applicant that the request must be completed with it. -/
def callUp : Norm Request Handling :=
  { source := cantonSrc "čl. 65 st. 2",
    enacted := 20140802,
    scope := fun q => q.extractMissing = true,
    deontic := .duty fun _ h => h.callsForExtract = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: the facts are in an official record of an administrative body, and
the document showing them is not before the body. Gives way to a special federal law (čl. 2). Compliant: the body does not
call for the extract, and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSrc "čl. 158 st. 4",
    scope := fun q => q.officialRecord = true ∧ q.extractMissing = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun _ h => h.callsForExtract = false ∧ h.obtainsItself = true }

/-- An owner asks the municipal service for a location permit for a house and encloses no cadastral extract. -/
def witness : Request := { extractMissing := true, officialRecord := true }

/-- The two duties collide on every request without the extract, where the cadastre is an official record. -/
theorem collide_of (q : Request) (hm : q.extractMissing = true) (ho : q.officialRecord = true) :
    Collide callUp exOfficio q := by
  refine ⟨Norm.applies_of_no_exceptions rfl hm, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro h ⟨h1, h2⟩
  exact Bool.noConfusion (h2.1.symm.trans h1)

/-- The witness in words: an owner asks the municipal service for a location permit without the extract from the cadastral
plan. ZPU čl. 65 st. 2 obliges the service to notify the owner that the request must be completed with it; ZUP čl. 158 st. 4
forbids requiring from a party a public document on facts in official records and has the service obtain the data. Two legal
orders; the cantonal norm does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict callUp exOfficio :=
  ⟨witness, collide_of witness rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- Čl. 65 st. 2 under the reading **not** taken: čl. 69 st. 1 makes the ZPU give way to the ZUP. -/
def callUpYielding : Norm Request Handling :=
  { callUp with yields := fun src => src.act = "Zakon o upravnom postupku" }

/-- Under that reading the ZUP prevails by an express clause and there is no defect. -/
theorem settled_if_69_yields : Settled exOfficio callUpYielding := by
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

/-- Control: if no administrative body kept an official record of the facts, the ZUP would not forbid the call. -/
theorem no_collision_without_record (q : Request) (h : q.officialRecord = false) : ¬ Collide callUp exOfficio q :=
  fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.1)

end BihLaw.Findings.Bih0901
